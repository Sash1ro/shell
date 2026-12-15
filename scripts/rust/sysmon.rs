use std::collections::HashSet;
use std::env;
use std::ffi::{CStr, CString};
use std::fs;
use std::io::{self, BufWriter, Write};
use std::mem::{self, MaybeUninit};
use std::os::raw::{c_char, c_int, c_uint, c_ulong, c_void};
use std::thread;
use std::time::{Duration, Instant};

const INTERVAL_SECS: u64 = 2;

#[repr(C)]
struct UtsName {
    sysname: [c_char; 65],
    nodename: [c_char; 65],
    release: [c_char; 65],
    version: [c_char; 65],
    machine: [c_char; 65],
    domainname: [c_char; 65],
}

#[repr(C)]
struct StatVfs {
    f_bsize: c_ulong,
    f_frsize: c_ulong,
    f_blocks: u64,
    f_bfree: u64,
    f_bavail: u64,
    f_files: u64,
    f_ffree: u64,
    f_favail: u64,
    f_fsid: c_ulong,
    f_flag: c_ulong,
    f_namemax: c_ulong,
    __f_spare: [c_int; 6],
}

#[repr(C)]
struct IfReq {
    ifr_name: [u8; 16],
    ifr_data: [u8; 24],
}

#[repr(C)]
#[derive(Default)]
struct NvmlUtilization {
    gpu: c_uint,
    memory: c_uint,
}

#[repr(C)]
#[derive(Default)]
struct NvmlMemory {
    total: u64,
    free: u64,
    used: u64,
}

unsafe extern "C" {
    fn uname(buf: *mut UtsName) -> c_int;
    fn statvfs(path: *const c_char, buf: *mut StatVfs) -> c_int;
    fn socket(domain: c_int, ty: c_int, protocol: c_int) -> c_int;
    fn ioctl(fd: c_int, request: c_ulong, ...) -> c_int;
    fn close(fd: c_int) -> c_int;
    fn sysconf(name: c_int) -> libc_long;
    fn dlopen(filename: *const c_char, flags: c_int) -> *mut c_void;
    fn dlsym(handle: *mut c_void, symbol: *const c_char) -> *mut c_void;
}

#[allow(non_camel_case_types)]
type libc_long = isize;

struct Nvml {
    device: *mut c_void,
    get_util: unsafe extern "C" fn(*mut c_void, *mut NvmlUtilization) -> c_int,
    get_temp: unsafe extern "C" fn(*mut c_void, c_uint, *mut c_uint) -> c_int,
    get_mem: unsafe extern "C" fn(*mut c_void, *mut NvmlMemory) -> c_int,
}

impl Nvml {
    fn load() -> Option<Self> {
        unsafe {
            let lib_name = CString::new("libnvidia-ml.so.1").ok()?;
            let handle = dlopen(lib_name.as_ptr(), 1 /* RTLD_LAZY */);
            if handle.is_null() {
                return None;
            }
            let init_sym = CString::new("nvmlInit_v2").ok()?;
            let get_handle_sym = CString::new("nvmlDeviceGetHandleByIndex_v2").ok()?;
            let get_util_sym = CString::new("nvmlDeviceGetUtilizationRates").ok()?;
            let get_temp_sym = CString::new("nvmlDeviceGetTemperature").ok()?;
            let get_mem_sym = CString::new("nvmlDeviceGetMemoryInfo").ok()?;

            let init_fn = dlsym(handle, init_sym.as_ptr());
            let get_handle_fn = dlsym(handle, get_handle_sym.as_ptr());
            let get_util_fn = dlsym(handle, get_util_sym.as_ptr());
            let get_temp_fn = dlsym(handle, get_temp_sym.as_ptr());
            let get_mem_fn = dlsym(handle, get_mem_sym.as_ptr());

            if init_fn.is_null()
                || get_handle_fn.is_null()
                || get_util_fn.is_null()
                || get_temp_fn.is_null()
                || get_mem_fn.is_null()
            {
                return None;
            }

            let init: unsafe extern "C" fn() -> c_int = mem::transmute(init_fn);
            if init() != 0 {
                return None;
            }

            let get_handle: unsafe extern "C" fn(c_uint, *mut *mut c_void) -> c_int =
                mem::transmute(get_handle_fn);
            let mut device: *mut c_void = std::ptr::null_mut();
            if get_handle(0, &mut device) != 0 || device.is_null() {
                return None;
            }

            Some(Self {
                device,
                get_util: mem::transmute(get_util_fn),
                get_temp: mem::transmute(get_temp_fn),
                get_mem: mem::transmute(get_mem_fn),
            })
        }
    }

    fn query(&self) -> (u32, u32, u64, u64) {
        unsafe {
            let mut util = NvmlUtilization::default();
            let mut temp: c_uint = 0;
            let mut mem = NvmlMemory::default();
            (self.get_util)(self.device, &mut util);
            (self.get_temp)(self.device, 0 /* NVML_TEMPERATURE_GPU */, &mut temp);
            (self.get_mem)(self.device, &mut mem);
            (
                util.gpu,
                temp,
                mem.used / (1024 * 1024),
                mem.total / (1024 * 1024),
            )
        }
    }
}

fn json_escape(s: &str) -> String {
    let mut out = String::with_capacity(s.len() + 2);
    out.push('"');
    for ch in s.chars() {
        match ch {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            c if (c as u32) < 0x20 => {
                use std::fmt::Write;
                let _ = write!(out, "\\u{:04x}", c as u32);
            }
            c => out.push(c),
        }
    }
    out.push('"');
    out
}

fn read_trimmed(path: &str) -> String {
    fs::read_to_string(path)
        .map(|s| s.trim().to_string())
        .unwrap_or_default()
}

fn parse_os_release() -> String {
    if let Ok(content) = fs::read_to_string("/etc/os-release") {
        for line in content.lines() {
            if let Some(rest) = line.strip_prefix("PRETTY_NAME=") {
                return rest.trim_matches(&['"', '\''][..]).to_string();
            }
        }
    }
    "Linux".to_string()
}

fn get_kernel() -> String {
    unsafe {
        let mut buf = MaybeUninit::<UtsName>::uninit();
        if uname(buf.as_mut_ptr()) == 0 {
            let buf = buf.assume_init();
            return CStr::from_ptr(buf.release.as_ptr())
                .to_string_lossy()
                .into_owned();
        }
    }
    String::new()
}

fn get_cores() -> usize {
    unsafe {
        let n = sysconf(84 /* _SC_NPROCESSORS_ONLN */);
        if n > 0 { n as usize } else { 0 }
    }
}

fn iface_ip(iface: &str) -> String {
    if iface.is_empty() {
        return String::new();
    }
    unsafe {
        let fd = socket(2 /* AF_INET */, 2 /* SOCK_DGRAM */, 0);
        if fd < 0 {
            return String::new();
        }
        let mut req: IfReq = mem::zeroed();
        let bytes = iface.as_bytes();
        let len = bytes.len().min(15);
        req.ifr_name[..len].copy_from_slice(&bytes[..len]);

        let ok = ioctl(fd, 0x8915 /* SIOCGIFADDR */, &mut req) == 0;
        close(fd);
        if !ok {
            return String::new();
        }
        format!(
            "{}.{}.{}.{}",
            req.ifr_data[4], req.ifr_data[5], req.ifr_data[6], req.ifr_data[7]
        )
    }
}

struct SysMonitor {
    hostname: String,
    username: String,
    kernel: String,
    os_name: String,
    cores: usize,
    prev_cpu: Option<(u64, u64)>,
    prev_net: Option<(String, u64, u64, Instant)>,
    nvml: Option<Nvml>,
}

impl SysMonitor {
    fn new() -> Self {
        let hostname = read_trimmed("/proc/sys/kernel/hostname");
        let username = env::var("USER")
            .or_else(|_| env::var("LOGNAME"))
            .unwrap_or_default();
        Self {
            hostname,
            username,
            kernel: get_kernel(),
            os_name: parse_os_release(),
            cores: get_cores(),
            prev_cpu: None,
            prev_net: None,
            nvml: Nvml::load(),
        }
    }

    fn collect_cpu(&mut self) -> String {
        let mut usage: i64 = 0;
        if let Ok(stat) = fs::read_to_string("/proc/stat") {
            if let Some(first) = stat.lines().next() {
                let fields: Vec<u64> = first
                    .split_whitespace()
                    .skip(1)
                    .filter_map(|v| v.parse().ok())
                    .collect();
                if fields.len() >= 4 {
                    let idle = fields[3] + fields.get(4).copied().unwrap_or(0);
                    let total: u64 = fields.iter().sum();
                    if let Some((p_idle, p_total)) = self.prev_cpu {
                        let d_idle = idle.saturating_sub(p_idle);
                        let d_total = total.saturating_sub(p_total);
                        if d_total > 0 {
                            usage = ((1.0 - (d_idle as f64 / d_total as f64)) * 100.0).round() as i64;
                        }
                    }
                    self.prev_cpu = Some((idle, total));
                }
            }
        }

        let mut max_temp: f64 = 0.0;
        if let Ok(entries) = fs::read_dir("/sys/class/thermal") {
            for entry in entries.flatten() {
                let name = entry.file_name();
                if name.to_string_lossy().starts_with("thermal_zone") {
                    let temp_path = entry.path().join("temp");
                    if let Ok(raw) = fs::read_to_string(temp_path) {
                        if let Ok(val) = raw.trim().parse::<f64>() {
                            let c = val / 1000.0;
                            if c > max_temp {
                                max_temp = c;
                            }
                        }
                    }
                }
            }
        }

        let gov = read_trimmed("/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor");
        let governor = if gov.is_empty() { "unknown" } else { &gov };

        format!(
            r#"{{"usage":{},"temperature":{},"cores":{},"governor":{}}}"#,
            usage,
            max_temp.round() as i64,
            self.cores,
            json_escape(governor)
        )
    }

    fn collect_mem(&self) -> String {
        let mut total = 0u64;
        let mut available = 0u64;
        let mut cached = 0u64;
        let mut sreclaim = 0u64;
        let mut swap_total = 0u64;
        let mut swap_free = 0u64;

        if let Ok(content) = fs::read_to_string("/proc/meminfo") {
            for line in content.lines() {
                let mut it = line.split_whitespace();
                let key = it.next().unwrap_or("");
                let val: u64 = it.next().and_then(|v| v.parse().ok()).unwrap_or(0);
                match key {
                    "MemTotal:" => total = val,
                    "MemAvailable:" => available = val,
                    "Cached:" => cached = val,
                    "SReclaimable:" => sreclaim = val,
                    "SwapTotal:" => swap_total = val,
                    "SwapFree:" => swap_free = val,
                    _ => {}
                }
            }
        }

        let used = total.saturating_sub(available);
        let swap_used = swap_total.saturating_sub(swap_free);
        let used_pct = if total > 0 { ((used as f64 / total as f64) * 100.0).round() as u64 } else { 0 };
        let swap_pct = if swap_total > 0 { ((swap_used as f64 / swap_total as f64) * 100.0).round() as u64 } else { 0 };

        format!(
            r#"{{"total_mb":{},"used_mb":{},"available_mb":{},"cached_mb":{},"used_percent":{},"swap_total_mb":{},"swap_used_mb":{},"swap_percent":{}}}"#,
            total / 1024,
            used / 1024,
            available / 1024,
            (cached + sreclaim) / 1024,
            used_pct,
            swap_total / 1024,
            swap_used / 1024,
            swap_pct
        )
    }

    fn collect_sys(&self) -> String {
        let secs: u64 = fs::read_to_string("/proc/uptime")
            .ok()
            .and_then(|s| s.split_whitespace().next()?.parse::<f64>().ok())
            .map(|f| f as u64)
            .unwrap_or(0);

        let days = secs / 86400;
        let hours = (secs % 86400) / 3600;
        let mins = (secs % 3600) / 60;
        let mut parts = Vec::with_capacity(3);
        if days > 0 {
            parts.push(format!("{}d", days));
        }
        if hours > 0 {
            parts.push(format!("{}h", hours));
        }
        parts.push(format!("{}m", mins));

        format!(
            r#"{{"hostname":{},"username":{},"kernel":{},"os":{},"uptime":{},"uptime_seconds":{}}}"#,
            json_escape(&self.hostname),
            json_escape(&self.username),
            json_escape(&self.kernel),
            json_escape(&self.os_name),
            json_escape(&parts.join(" ")),
            secs
        )
    }

    fn collect_disk(&self) -> String {
        let mut out = String::from("[");
        let mut seen = HashSet::new();
        let mut first = true;

        if let Ok(mounts) = fs::read_to_string("/proc/mounts") {
            for line in mounts.lines() {
                let mut it = line.split_whitespace();
                let dev = it.next().unwrap_or("");
                let mount = it.next().unwrap_or("");
                if !dev.starts_with("/dev/") || mount.is_empty() || !seen.insert(mount.to_string()) {
                    continue;
                }
                if let Ok(c_mount) = CString::new(mount) {
                    unsafe {
                        let mut st = MaybeUninit::<StatVfs>::uninit();
                        if statvfs(c_mount.as_ptr(), st.as_mut_ptr()) == 0 {
                            let st = st.assume_init();
                            let total = st.f_blocks * st.f_frsize;
                            let free = st.f_bavail * st.f_frsize;
                            let used = total.saturating_sub(st.f_bfree * st.f_frsize);
                            let pct = if total > 0 {
                                ((used as f64 / total as f64) * 100.0).round() as u64
                            } else {
                                0
                            };
                            if !first {
                                out.push(',');
                            }
                            first = false;
                            use std::fmt::Write;
                            let _ = write!(
                                out,
                                r#"{{"mount":{},"total_gb":{:.1},"used_gb":{:.1},"free_gb":{:.1},"used_percent":{}}}"#,
                                json_escape(mount),
                                total as f64 / 1e9,
                                used as f64 / 1e9,
                                free as f64 / 1e9,
                                pct
                            );
                        }
                    }
                }
            }
        }
        out.push(']');
        out
    }

    fn collect_net(&mut self) -> String {
        let mut iface = String::new();
        if let Ok(route) = fs::read_to_string("/proc/net/route") {
            for line in route.lines().skip(1) {
                let mut cols = line.split_whitespace();
                let name = cols.next().unwrap_or("");
                let dest = cols.next().unwrap_or("");
                if dest == "00000000" {
                    iface = name.to_string();
                    break;
                }
            }
        }

        let mut dl = 0.0f64;
        let mut ul = 0.0f64;

        if !iface.is_empty() {
            if let Ok(dev) = fs::read_to_string("/proc/net/dev") {
                let prefix = format!("{}:", iface);
                for line in dev.lines() {
                    let trimmed = line.trim();
                    if let Some(rest) = trimmed.strip_prefix(&prefix) {
                        let cols: Vec<u64> = rest
                            .split_whitespace()
                            .filter_map(|v| v.parse().ok())
                            .collect();
                        if cols.len() >= 9 {
                            let rx = cols[0];
                            let tx = cols[8];
                            let now = Instant::now();
                            if let Some((ref p_if, p_rx, p_tx, p_ts)) = self.prev_net {
                                if p_if == &iface {
                                    let dt = now.duration_since(p_ts).as_secs_f64();
                                    if dt > 0.0 {
                                        dl = (rx.saturating_sub(p_rx) as f64) / 1024.0 / dt;
                                        ul = (tx.saturating_sub(p_tx) as f64) / 1024.0 / dt;
                                    }
                                }
                            }
                            self.prev_net = Some((iface.clone(), rx, tx, now));
                        }
                        break;
                    }
                }
            }
        }

        let ip = iface_ip(&iface);
        format!(
            r#"{{"iface":{},"ip":{},"download_kbps":{:.1},"upload_kbps":{:.1}}}"#,
            json_escape(&iface),
            json_escape(&ip),
            dl,
            ul
        )
    }

    fn collect_battery(&self) -> String {
        let ps = "/sys/class/power_supply";
        let bat_dir = fs::read_dir(ps).ok().and_then(|entries| {
            entries.flatten().find_map(|e| {
                let name = e.file_name().to_string_lossy().into_owned();
                let lower = name.to_ascii_lowercase();
                if lower.starts_with("bat") || lower.contains("battery") {
                    Some(e.path())
                } else {
                    None
                }
            })
        });

        let Some(b) = bat_dir else {
            return r#"{"present":false}"#.to_string();
        };

        let rb = |name: &str| -> String {
            fs::read_to_string(b.join(name))
                .map(|s| s.trim().to_string())
                .unwrap_or_default()
        };

        let status = rb("status");
        let capacity: i64 = rb("capacity").parse().unwrap_or(0);
        let e_now: f64 = rb("energy_now").parse().or_else(|_| rb("charge_now").parse()).unwrap_or(0.0);
        let e_full: f64 = rb("energy_full").parse().or_else(|_| rb("charge_full").parse()).unwrap_or(0.0);
        let p_now: f64 = rb("power_now").parse().or_else(|_| rb("current_now").parse()).unwrap_or(0.0);

        let charging = status == "Charging";
        let full = status == "Full";
        let mut time_left = if full { "Full".to_string() } else { String::new() };

        if p_now > 0.0 && !full {
            let energy = if charging { (e_full - e_now).max(0.0) } else { e_now };
            let hrs = energy / p_now;
            let h = hrs as u64;
            let m = ((hrs - h as f64) * 60.0) as u64;
            time_left = format!("{}h {}m", h, m);
        }

        format!(
            r#"{{"present":true,"percentage":{},"status":{},"is_charging":{},"is_full":{},"time_left":{}}}"#,
            capacity,
            json_escape(&status),
            charging,
            full,
            json_escape(&time_left)
        )
    }

    fn collect_gpu(&self) -> String {
        if let Some(ref nvml) = self.nvml {
            let (usage, temp, used_mb, total_mb) = nvml.query();
            let pct = if total_mb > 0 {
                ((used_mb as f64 / total_mb as f64) * 100.0).round() as u64
            } else {
                0
            };
            return format!(
                r#"{{"vendor":"nvidia","usage":{},"temperature":{},"vram_used_mb":{},"vram_total_mb":{},"vram_percent":{}}}"#,
                usage, temp, used_mb, total_mb, pct
            );
        }

        if let Ok(entries) = fs::read_dir("/sys/class/drm") {
            let mut cards: Vec<_> = entries
                .flatten()
                .filter_map(|e| {
                    let name = e.file_name().to_string_lossy().into_owned();
                    if name.starts_with("card") && name[4..].chars().all(|c| c.is_ascii_digit()) && name.len() > 4 {
                        Some(e.path().join("device"))
                    } else {
                        None
                    }
                })
                .collect();
            cards.sort();

            for d in cards {
                let busy_path = d.join("gpu_busy_percent");
                if !busy_path.exists() {
                    continue;
                }
                let usage: u64 = fs::read_to_string(busy_path)
                    .ok()
                    .and_then(|s| s.trim().parse().ok())
                    .unwrap_or(0);
                let vram_used: u64 = fs::read_to_string(d.join("mem_info_vram_used"))
                    .ok()
                    .and_then(|s| s.trim().parse().ok())
                    .unwrap_or(0);
                let vram_total: u64 = fs::read_to_string(d.join("mem_info_vram_total"))
                    .ok()
                    .and_then(|s| s.trim().parse().ok())
                    .unwrap_or(0);

                let mut temp = 0i64;
                if let Ok(hwmon) = fs::read_dir(d.join("hwmon")) {
                    for hw in hwmon.flatten() {
                        if let Ok(raw) = fs::read_to_string(hw.path().join("temp1_input")) {
                            if let Ok(v) = raw.trim().parse::<f64>() {
                                temp = (v / 1000.0).round() as i64;
                                break;
                            }
                        }
                    }
                }

                let pct = if vram_total > 0 {
                    ((vram_used as f64 / vram_total as f64) * 100.0).round() as u64
                } else {
                    0
                };

                return format!(
                    r#"{{"vendor":"amd","usage":{},"temperature":{},"vram_used_mb":{},"vram_total_mb":{},"vram_percent":{}}}"#,
                    usage,
                    temp,
                    vram_used / (1024 * 1024),
                    vram_total / (1024 * 1024),
                    pct
                );
            }
        }

        r#"{"vendor":"none","usage":0,"temperature":0,"vram_used_mb":0,"vram_total_mb":0,"vram_percent":0}"#.to_string()
    }

    fn collect_line(&mut self) -> String {
        format!(
            r#"{{"cpu":{},"mem":{},"sys":{},"disk":{},"net":{},"battery":{},"gpu":{}}}"#,
            self.collect_cpu(),
            self.collect_mem(),
            self.collect_sys(),
            self.collect_disk(),
            self.collect_net(),
            self.collect_battery(),
            self.collect_gpu()
        )
    }
}

fn main() {
    let mut mon = SysMonitor::new();
    let stdout = io::stdout();
    let mut out = BufWriter::new(stdout.lock());

    loop {
        let line = mon.collect_line();
        if writeln!(out, "{}", line).is_err() || out.flush().is_err() {
            break;
        }
        thread::sleep(Duration::from_secs(INTERVAL_SECS));
    }
}