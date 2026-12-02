#!/usr/bin/env python3

import sys
import time
import urllib.request
import urllib.error
from pathlib import Path

# Simple Icons CDN
BASE_URL = "https://cdn.jsdelivr.net/npm/simple-icons@v16/icons"

# Local cache
OUTPUT_DIR = Path.home() / ".cache/quickshell/distro-icons"

# Download configuration
MAX_RETRIES = 4
REQUEST_DELAY = 0.5
TIMEOUT = 20

# Distribution-specific fallback mappings
FALLBACK_MAP = {
    # Arch-based
    "cachyos": "archlinux",
    "endeavouros": "archlinux",
    "arcolinux": "archlinux",
    "garuda": "archlinux",
    "artix": "archlinux",
    "archcraft": "archlinux",

    # Debian/Ubuntu-based
    "linuxmint": "ubuntu",
    "pop": "ubuntu",
    "elementary": "ubuntu",
    "zorin": "ubuntu",
    "kali": "debian",
    "parrot": "debian",
    "mx": "debian",

    # Fedora-based
    "nobara": "fedora",
    "ultramarine": "fedora",

    # openSUSE
    "opensuse-tumbleweed": "opensuse",
    "opensuse-leap": "opensuse",

    # Red Hat-based
    "rocky": "redhat",
    "almalinux": "redhat",
    "alma": "redhat",
    "ol": "redhat",
}

# Parent distribution fallbacks
PARENT_MAP = {
    "arch": "archlinux",
    "debian": "debian",
    "ubuntu": "ubuntu",
    "fedora": "fedora",
    "suse": "opensuse",
    "gentoo": "gentoo",
    "rhel": "redhat",
    "centos": "redhat",
}


def log(message):
    print(message, file=sys.stderr)


def read_os_release():
    """Read Linux distribution information."""
    data = {}

    with open("/etc/os-release", encoding="utf-8") as file:
        for line in file:
            line = line.strip()

            if not line or line.startswith("#") or "=" not in line:
                continue

            key, value = line.split("=", 1)
            data[key] = value.strip().strip('"').strip("'")

    return data


def get_candidates(os_info):
    """Build ordered icon slug candidates."""
    distro_id = os_info.get("ID", "").lower()
    id_like = os_info.get("ID_LIKE", "").lower().split()

    candidates = [distro_id]

    # Try distribution aliases.
    if distro_id in FALLBACK_MAP:
        candidates.append(FALLBACK_MAP[distro_id])

    # Try parent distributions.
    for parent in id_like:
        candidates.append(parent)

        if parent in PARENT_MAP:
            candidates.append(PARENT_MAP[parent])

        if parent in FALLBACK_MAP:
            candidates.append(FALLBACK_MAP[parent])

    # Remove empty values and duplicates.
    return list(dict.fromkeys(filter(None, candidates)))


def is_valid_svg(content):
    """Check that the response contains an SVG document."""
    return b"<svg" in content[:4096]


def download_icon(slug, destination):
    """Download an icon with retry and rate-limit handling."""
    url = f"{BASE_URL}/{slug}.svg"

    for attempt in range(MAX_RETRIES):
        request = urllib.request.Request(
            url,
            headers={
                "User-Agent": "Quickshell-DistroIcon/1.0"
            }
        )

        try:
            with urllib.request.urlopen(request, timeout=TIMEOUT) as response:
                content = response.read()

            if not is_valid_svg(content):
                log(f"[INVALID] {slug}")
                return False

            # Atomic write to avoid corrupted cache files.
            temporary = destination.with_suffix(".tmp")
            temporary.write_bytes(content)
            temporary.replace(destination)

            log(f"[OK] Downloaded {slug}")
            return True

        except urllib.error.HTTPError as error:
            if error.code == 404:
                log(f"[404] Icon unavailable: {slug}")
                return False

            if error.code == 429:
                retry_after = error.headers.get("Retry-After")

                try:
                    wait = float(retry_after)
                except (TypeError, ValueError):
                    wait = 2 ** (attempt + 1)

            else:
                wait = 2 ** (attempt + 1)

            log(f"[HTTP {error.code}] Retrying {slug} in {wait}s")

        except (urllib.error.URLError, TimeoutError, OSError) as error:
            wait = 2 ** (attempt + 1)
            log(f"[ERROR] {slug}: {error}")

        time.sleep(wait)

    return False


def main():
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    try:
        os_info = read_os_release()
    except OSError as error:
        log(f"[ERROR] Cannot read /etc/os-release: {error}")
        return 1

    distro_id = os_info.get("ID", "").lower()

    if not distro_id:
        log("[ERROR] Unknown Linux distribution")
        return 1

    destination = OUTPUT_DIR / f"{distro_id}.svg"

    log(f"[DETECTED] {distro_id}")

    # Use cached icon if available.
    if destination.exists() and destination.stat().st_size > 0:
        log(f"[CACHE] {destination}")
        print(destination, flush=True)
        return 0

    candidates = get_candidates(os_info)

    log(f"[CANDIDATES] {', '.join(candidates)}")

    # Try each candidate until an icon is found.
    for index, slug in enumerate(candidates):
        log(f"[TRY] {slug}")

        if download_icon(slug, destination):
            print(destination, flush=True)
            return 0

        if index < len(candidates) - 1:
            time.sleep(REQUEST_DELAY)

    log(f"[FAILED] No icon found for {distro_id}")
    return 1


if __name__ == "__main__":
    sys.exit(main())
