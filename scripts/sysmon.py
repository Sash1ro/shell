#!/usr/bin/env python3
"""
Quickshell system monitor daemon.
Reads /proc/* directly — no subprocess overhead.
Outputs one JSON line every INTERVAL seconds.
"""
import json, time, os, re, sys, socket, struct, fcntl

INTERVAL = 2  # seconds

class SysMonitor:

    def __init__(self):
        self._prev_cpu  = None
        self._prev_net  = {}

        # Static info — read once
        self._hostname  = self._read('/proc/sys/kernel/hostname').strip()
        self._username  = os.getenv('USER') or os.getenv('LOGNAME') or ''
        self._kernel    = os.uname().release
        self._os_name   = self._parse_os_release()
        self._cores     = os.cpu_count() or 0

    # ── helpers ──────────────────────────────────────────────────────────

    def _read(self, path, default=''):
        try:
            with open(path) as f:
                return f.read()
        except OSError:
            return default

    def _parse_os_release(self):
        for line in self._read('/etc/os-release').splitlines():
            if line.startswith('PRETTY_NAME='):
                return line.split('=', 1)[1].strip('"\'')
        return 'Linux'

    def _iface_ip(self, iface):
        """Get IPv4 address of an interface via ioctl (no subprocess)."""
        SIOCGIFADDR = 0x8915
        try:
            s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
            res = fcntl.ioctl(s.fileno(), SIOCGIFADDR,
                              struct.pack('256s', iface[:15].encode()))
            return socket.inet_ntoa(res[20:24])
        except OSError:
            return ''

    # ── collectors ───────────────────────────────────────────────────────

    def collect_cpu(self):
        line   = self._read('/proc/stat').split('\n')[0]
        fields = list(map(int, line.split()[1:]))
        idle   = fields[3] + (fields[4] if len(fields) > 4 else 0)  # idle + iowait
        total  = sum(fields)

        usage = 0
        if self._prev_cpu:
            d_idle  = idle  - self._prev_cpu['idle']
            d_total = total - self._prev_cpu['total']
            if d_total > 0:
                usage = round(100 * (1 - d_idle / d_total))
        self._prev_cpu = {'idle': idle, 'total': total}

        # Temperature — pick highest thermal zone
        temps = []
        try:
            for zone in os.listdir('/sys/class/thermal/'):
                if zone.startswith('thermal_zone'):
                    raw = self._read(f'/sys/class/thermal/{zone}/temp')
                    if raw.strip():
                        temps.append(int(raw) / 1000)
        except OSError:
            pass

        governor = self._read(
            '/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor', 'unknown'
        ).strip()

        return {
            'usage':       usage,
            'temperature': round(max(temps)) if temps else 0,
            'cores':       self._cores,
            'governor':    governor,
        }

    def collect_mem(self):
        mem = {}
        for line in self._read('/proc/meminfo').splitlines():
            parts = line.split()
            if len(parts) >= 2:
                mem[parts[0].rstrip(':')] = int(parts[1])  # kB

        total      = mem.get('MemTotal', 0)
        available  = mem.get('MemAvailable', 0)
        used       = total - available
        cached     = mem.get('Cached', 0) + mem.get('SReclaimable', 0)
        swap_total = mem.get('SwapTotal', 0)
        swap_used  = swap_total - mem.get('SwapFree', 0)

        return {
            'total_mb':      total     // 1024,
            'used_mb':       used      // 1024,
            'available_mb':  available // 1024,
            'cached_mb':     cached    // 1024,
            'used_percent':  round(100 * used / total)      if total      else 0,
            'swap_total_mb': swap_total // 1024,
            'swap_used_mb':  swap_used  // 1024,
            'swap_percent':  round(100 * swap_used / swap_total) if swap_total else 0,
        }

    def collect_sys(self):
        raw   = self._read('/proc/uptime').split()
        secs  = int(float(raw[0])) if raw else 0
        days  = secs // 86400
        hours = (secs % 86400) // 3600
        mins  = (secs % 3600)  // 60
        parts = []
        if days:  parts.append(f'{days}d')
        if hours: parts.append(f'{hours}h')
        parts.append(f'{mins}m')

        return {
            'hostname': self._hostname,
            'username': self._username,
            'kernel':   self._kernel,
            'os':       self._os_name,
            'uptime':   ' '.join(parts),
            'uptime_seconds': secs,
        }

    def collect_disk(self):
        import shutil
        mounts, seen = [], set()
        for line in self._read('/proc/mounts').splitlines():
            parts = line.split()
            if len(parts) < 2: continue
            dev, mount = parts[0], parts[1]
            if not dev.startswith('/dev/'): continue
            if mount in seen: continue
            seen.add(mount)
            try:
                u = shutil.disk_usage(mount)
                mounts.append({
                    'mount':        mount,
                    'total_gb':     round(u.total / 1e9, 1),
                    'used_gb':      round(u.used  / 1e9, 1),
                    'free_gb':      round(u.free  / 1e9, 1),
                    'used_percent': round(100 * u.used / u.total) if u.total else 0,
                })
            except OSError:
                pass
        return mounts

    def collect_net(self):
        # Detect default interface from routing table
        iface = ''
        for line in self._read('/proc/net/route').splitlines()[1:]:
            cols = line.split()
            if len(cols) >= 2 and cols[1] == '00000000':
                iface = cols[0]
                break

        dl = ul = 0
        if iface:
            for line in self._read('/proc/net/dev').splitlines():
                if iface + ':' in line:
                    cols = re.split(r'[:\s]+', line.strip())
                    try:
                        rx, tx = int(cols[1]), int(cols[9])
                        now    = time.monotonic()
                        prev   = self._prev_net.get(iface)
                        if prev:
                            dt = now - prev['ts']
                            if dt > 0:
                                dl = max(0, (rx - prev['rx']) / 1024 / dt)
                                ul = max(0, (tx - prev['tx']) / 1024 / dt)
                        self._prev_net[iface] = {'rx': rx, 'tx': tx, 'ts': now}
                    except (IndexError, ValueError):
                        pass
                    break

        return {
            'iface':         iface,
            'ip':            self._iface_ip(iface) if iface else '',
            'download_kbps': round(dl, 1),
            'upload_kbps':   round(ul, 1),
        }

    def collect_battery(self):
        ps = '/sys/class/power_supply'
        try:
            bats = [d for d in os.listdir(ps) if re.match(r'BAT|battery', d, re.I)]
        except OSError:
            return {'present': False}
        if not bats:
            return {'present': False}

        b = f'{ps}/{bats[0]}'
        rb = lambda name: self._read(f'{b}/{name}', '0').strip()

        status   = rb('status')
        capacity = int(rb('capacity') or 0)
        e_now    = int(rb('energy_now')  or rb('charge_now')  or 0)
        e_full   = int(rb('energy_full') or rb('charge_full') or 0)
        p_now    = int(rb('power_now')   or rb('current_now') or 0)

        charging = status == 'Charging'
        full     = status == 'Full'
        time_left = 'Full' if full else ''
        if p_now > 0 and not full:
            energy = (e_full - e_now) if charging else e_now
            hrs    = energy / p_now
            time_left = f'{int(hrs)}h {int((hrs % 1) * 60)}m'

        return {
            'present':     True,
            'percentage':  capacity,
            'status':      status,
            'is_charging': charging,
            'is_full':     full,
            'time_left':   time_left,
        }

    def collect_gpu(self):
        # NVIDIA
        try:
            import subprocess
            out = subprocess.check_output(
                ['nvidia-smi',
                 '--query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total',
                 '--format=csv,noheader,nounits'],
                timeout=1, text=True
            )
            p = [int(x.strip()) for x in out.strip().split(',')]
            return {
                'vendor': 'nvidia', 'usage': p[0], 'temperature': p[1],
                'vram_used_mb':  p[2], 'vram_total_mb': p[3],
                'vram_percent': round(100 * p[2] / p[3]) if p[3] else 0,
            }
        except Exception:
            pass

        # AMD (sysfs)
        try:
            cards = sorted(d for d in os.listdir('/sys/class/drm/')
                           if re.match(r'card\d+$', d))
            for card in cards:
                d = f'/sys/class/drm/{card}/device'
                if not os.path.exists(f'{d}/gpu_busy_percent'):
                    continue
                usage      = int(self._read(f'{d}/gpu_busy_percent', '0').strip() or 0)
                vram_used  = int(self._read(f'{d}/mem_info_vram_used',  '0').strip())
                vram_total = int(self._read(f'{d}/mem_info_vram_total', '0').strip())
                temp = 0
                try:
                    for hw in os.listdir(f'{d}/hwmon/'):
                        raw = self._read(f'{d}/hwmon/{hw}/temp1_input')
                        if raw.strip():
                            temp = round(int(raw) / 1000)
                            break
                except OSError:
                    pass
                return {
                    'vendor': 'amd', 'usage': usage, 'temperature': temp,
                    'vram_used_mb':  vram_used  // (1024 * 1024),
                    'vram_total_mb': vram_total // (1024 * 1024),
                    'vram_percent': round(100 * vram_used / vram_total) if vram_total else 0,
                }
        except OSError:
            pass

        return {'vendor': 'none', 'usage': 0, 'temperature': 0,
                'vram_used_mb': 0, 'vram_total_mb': 0, 'vram_percent': 0}

    # ── main loop ────────────────────────────────────────────────────────

    def collect(self):
        return {
            'cpu':     self.collect_cpu(),
            'mem':     self.collect_mem(),
            'sys':     self.collect_sys(),
            'disk':    self.collect_disk(),
            'net':     self.collect_net(),
            'battery': self.collect_battery(),
            'gpu':     self.collect_gpu(),
        }


if __name__ == '__main__':
    mon = SysMonitor()
    while True:
        try:
            print(json.dumps(mon.collect()), flush=True)
        except Exception as e:
            print(json.dumps({'error': str(e)}), flush=True)
        time.sleep(INTERVAL)