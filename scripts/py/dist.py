#!/usr/bin/env python3
"""
Find the Papirus folder color closest to a given hex color.

Usage:
  dist.py --closest HEX [--kl 2] [--top N] [--only c1,c2,...]
  dist.py HEX1 HEX2 [--kl 1]
"""
import argparse
import math
import sys

# D65 reference white
XN, YN, ZN = 95.047, 100.000, 108.883
EPS = 216 / 24389   # 0.008856...
KAPPA = 24389 / 27  # 903.29...

# Main folder color of each Papirus variant (papirus-folders -l).
# Double-check: adwaita, yaru, nordic, palebrown (see note below).
PAPIRUS_COLORS = {
    "adwaita":    "#93C0EA",
    "black":      "#4F4F4F",
    "blue":       "#5294E2",
    "bluegrey":   "#607D8B",
    "breeze":     "#57B8EC",
    "brown":      "#AE8E6C",
    "carmine":    "#A30002",
    "cyan":       "#00BCD4",
    "darkcyan":   "#45ABB7",
    "deeporange": "#EB6637",
    "green":      "#87B158",
    "grey":       "#8E8E8E",
    "indigo":     "#5C6BC0",
    "magenta":    "#CA71DF",
    "nordic":     "#81A1C1",
    "orange":     "#EE923A",
    "palebrown":  "#D1BFAE",
    "paleorange": "#EECA8F",
    "pink":       "#F06292",
    "red":        "#E25252",
    "teal":       "#16A085",
    "violet":     "#7E57C2",
    "white":      "#E4E4E4",
    "yaru":       "#676767",
    "yellow":     "#F9BD30",
}


# ---------- conversions ----------

def hex_to_rgb(h):
    h = h.strip().lstrip("#")
    if len(h) == 3:
        h = "".join(c * 2 for c in h)
    if len(h) == 8:          # drop alpha (RRGGBBAA)
        h = h[:6]
    if len(h) != 6:
        raise ValueError(f"invalid hex color: {h!r}")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def rgb_to_xyz(r, g, b):
    def lin(c):
        c /= 255.0
        return ((c + 0.055) / 1.055) ** 2.4 if c > 0.04045 else c / 12.92

    rl, gl, bl = (lin(c) * 100.0 for c in (r, g, b))
    x = rl * 0.4124564 + gl * 0.3575761 + bl * 0.1804375
    y = rl * 0.2126729 + gl * 0.7151522 + bl * 0.0721750
    z = rl * 0.0193339 + gl * 0.1191920 + bl * 0.9503041
    return x, y, z


def xyz_to_lab(x, y, z):
    def f(t):
        return t ** (1 / 3) if t > EPS else (KAPPA * t + 16) / 116

    fx, fy, fz = f(x / XN), f(y / YN), f(z / ZN)
    return 116.0 * fy - 16.0, 500.0 * (fx - fy), 200.0 * (fy - fz)


def hex_to_lab(h):
    return xyz_to_lab(*rgb_to_xyz(*hex_to_rgb(h)))


# ---------- CIEDE2000 ----------

def ciede2000(lab1, lab2, kl=1.0, kc=1.0, kh=1.0):
    L1, a1, b1 = lab1
    L2, a2, b2 = lab2

    C1, C2 = math.hypot(a1, b1), math.hypot(a2, b2)
    Cbar7 = ((C1 + C2) / 2) ** 7
    G = 0.5 * (1 - math.sqrt(Cbar7 / (Cbar7 + 25 ** 7)))

    a1p, a2p = (1 + G) * a1, (1 + G) * a2
    C1p, C2p = math.hypot(a1p, b1), math.hypot(a2p, b2)
    h1p = math.degrees(math.atan2(b1, a1p)) % 360
    h2p = math.degrees(math.atan2(b2, a2p)) % 360

    dLp = L2 - L1
    dCp = C2p - C1p

    if C1p * C2p == 0:
        dhp = 0.0
    else:
        dhp = h2p - h1p
        if dhp > 180:
            dhp -= 360
        elif dhp < -180:
            dhp += 360
    dHp = 2 * math.sqrt(C1p * C2p) * math.sin(math.radians(dhp / 2))

    Lbp = (L1 + L2) / 2
    Cbp = (C1p + C2p) / 2

    if C1p * C2p == 0:
        hbp = h1p + h2p
    elif abs(h1p - h2p) <= 180:
        hbp = (h1p + h2p) / 2
    elif h1p + h2p < 360:
        hbp = (h1p + h2p + 360) / 2
    else:
        hbp = (h1p + h2p - 360) / 2

    T = (1
         - 0.17 * math.cos(math.radians(hbp - 30))
         + 0.24 * math.cos(math.radians(2 * hbp))
         + 0.32 * math.cos(math.radians(3 * hbp + 6))
         - 0.20 * math.cos(math.radians(4 * hbp - 63)))

    d_theta = 30 * math.exp(-(((hbp - 275) / 25) ** 2))
    Cbp7 = Cbp ** 7
    Rc = 2 * math.sqrt(Cbp7 / (Cbp7 + 25 ** 7))
    Sl = 1 + (0.015 * (Lbp - 50) ** 2) / math.sqrt(20 + (Lbp - 50) ** 2)
    Sc = 1 + 0.045 * Cbp
    Sh = 1 + 0.015 * Cbp * T
    Rt = -math.sin(math.radians(2 * d_theta)) * Rc

    l = dLp / (kl * Sl)
    c = dCp / (kc * Sc)
    h = dHp / (kh * Sh)
    return math.sqrt(l * l + c * c + h * h + Rt * c * h)


def delta_e(hex1, hex2, kl=1.0):
    return ciede2000(hex_to_lab(hex1), hex_to_lab(hex2), kl=kl)


# ---------- ranking ----------

def rank_papirus(base_hex, kl=2.0, only=None):
    base_lab = hex_to_lab(base_hex)
    names = PAPIRUS_COLORS
    if only:
        names = {n: v for n, v in PAPIRUS_COLORS.items() if n in only}
        if not names:
            raise ValueError("none of the --only colors are known")
    scores = [(ciede2000(base_lab, hex_to_lab(v), kl=kl), n) for n, v in names.items()]
    scores.sort()
    return scores


def main():
    p = argparse.ArgumentParser(description="Closest Papirus folder color (CIEDE2000).")
    p.add_argument("colors", nargs="*", help="HEX1 HEX2 to print their distance")
    p.add_argument("--closest", metavar="HEX", help="print the closest Papirus color")
    p.add_argument("--kl", type=float, default=None,
                   help="lightness weight divisor (default: 2 for --closest, 1 for pairs)")
    p.add_argument("--top", type=int, default=0, help="show the N best matches with scores")
    p.add_argument("--only", default="", help="comma-separated list of allowed colors")
    args = p.parse_args()

    try:
        if args.closest:
            kl = 2.0 if args.kl is None else args.kl
            only = {c.strip() for c in args.only.split(",") if c.strip()} or None
            ranked = rank_papirus(args.closest, kl=kl, only=only)
            if args.top > 0:
                for score, name in ranked[:args.top]:
                    print(f"{name:<11} {PAPIRUS_COLORS[name]}  ΔE00={score:6.2f}")
            else:
                print(ranked[0][1])
        elif len(args.colors) == 2:
            kl = 1.0 if args.kl is None else args.kl
            print(f"{delta_e(args.colors[0], args.colors[1], kl=kl):.4f}")
        else:
            p.print_usage(sys.stderr)
            sys.exit(1)
    except ValueError as e:
        sys.stderr.write(f"dist.py: {e}\n")
        sys.exit(1)


if __name__ == "__main__":
    main()
