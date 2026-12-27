#!/usr/bin/env python3
"""Apply a map exported by tools/map_editor.html (v3, variable size, dark overlay layer) to LOVE YOU v0.10.

Usage:
  python tools/apply_map.py love_you_level_09_24x13.json [--level 9] [--dry-run] [--project PATH]
  python tools/apply_map.py map.txt --level 10 --dry-run
  python tools/apply_map.py --export-current out.json [--level 11]

- Map size is free: 8..256 cols × 6..256 rows (taken from JSON rows).
- Replaces LEVELS[i], LEVEL_CHECKPOINTS[i] (1..4 cells), LEVEL_DARK[i] (per-cell dark overlay) for that level.
- Dark zone is now an overlay layer: JSON v3 has "dark_rows" (same dims as rows, '0'/'1' strings).
  Old JSON v2 fields dark_enabled/dark_x0/dark_x1 are auto-converted to a full-width column block overlay.
- Level is 1-based on the command line and in JSON ("level": N); default = JSON level or last level (11).
- Allowed tiles: . # G O H P T B N M L ^, the new V vertical orange launcher, and W telescope (decoration).
- Backs up love_you.gd to tools/backups/ before writing.
"""
import argparse, json, re, shutil, sys, time
from pathlib import Path

MAX_W, MAX_H = 256, 256
MIN_W, MIN_H = 8, 6
MAX_CP = 4
ALLOWED = set(".#GOHPVTBNML^Wv<>")


def die(msg):
    print("ERROR: " + msg)
    sys.exit(2)


def _skip_string(s, i):
    """i points at opening quote; return index just after closing quote."""
    i += 1
    while i < len(s):
        if s[i] == "\\":
            i += 2
        elif s[i] == '"':
            return i + 1
        else:
            i += 1
    return i


def _bracket_end(s, start):
    """start points at '['; return index of matching ']'."""
    depth = 0
    i = start
    while i < len(s):
        c = s[i]
        if c == '"':
            i = _skip_string(s, i)
            continue
        if c == "[":
            depth += 1
        elif c == "]":
            depth -= 1
            if depth == 0:
                return i
        i += 1
    die("unbalanced brackets")


def _split_top_items(inner):
    items = []
    i = 0
    n = len(inner)
    while i < n:
        while i < n and inner[i] in " \t\r\n,":
            i += 1
        if i >= n:
            break
        if inner[i] != "[":
            die("bad array item near: " + repr(inner[i:i + 30]))
        j = _bracket_end(inner, i)
        items.append(inner[i:j + 1])
        i = j + 1
    return items


def _parse_dark_entries(s):
    key = "const LEVEL_DARK: Array = "
    kpos = s.index(key)
    a = kpos + len(key)
    e = _bracket_end(s, a)
    inner = s[a + 1:e]
    out = []
    for it in _split_top_items(inner):
        rows = re.findall(r'"([01]*)"', it)
        out.append(rows)
    return out, kpos, e


def read_tables(s):
    a = s.index("var LEVELS: Array = [")
    b = s.index("const LEVEL_CHECKPOINTS", a)
    ms = list(re.finditer(r"\t\[\n((?:\t\t\"[^\n]*\",\n)+)\t\],\n", s[a:b]))
    if not ms:
        die("cannot parse LEVELS blocks")
    levels = [[ln.strip().strip(",").strip('"') for ln in m.group(1).splitlines()] for m in ms]
    cpb = re.search(r"const LEVEL_CHECKPOINTS: Array = \[\n(.*?)\n\]", s, re.S)
    if not cpb:
        die("cannot parse LEVEL_CHECKPOINTS")
    cps = [[[int(x), int(y)] for x, y in re.findall(r"Vector2i\((\d+), *(\d+)\)", ln)] for ln in cpb.group(1).split("\n")]
    dark, da, de = _parse_dark_entries(s)
    N = len(levels)
    if not (len(cps) == N and len(dark) == N):
        die(f"array length mismatch: LEVELS={len(levels)} CHECKPOINTS={len(cps)} DARK={len(dark)}")
    for i in range(N):
        w, h = len(levels[i][0]), len(levels[i])
        if dark[i]:
            if len(dark[i]) != h or any(len(r) != w or set(r) - {"0", "1"} for r in dark[i]):
                die(f"LEVEL_DARK[{i}] mask does not match its map ({w}×{h})")
    return N, levels, cps, dark


def dark_norm(raw_rows, w, h):
    """Return a full w×h 0/1 overlay for a raw LEVEL_DARK entry ([] → all zeros)."""
    if not raw_rows:
        return ["0" * w for _ in range(h)]
    if len(raw_rows) != h or any(len(r) != w for r in raw_rows):
        die(f"dark overlay dimensions do not match map {w}×{h}")
    return list(raw_rows)


def _format_dark(entries):
    lines = ["const LEVEL_DARK: Array = ["]
    for e in entries:
        if not e:
            lines.append("\t[],")
        else:
            lines.append("\t[")
            lines += ['\t\t"%s",' % r for r in e]
            lines.append("\t],")
    lines.append("]")
    return "\n".join(lines)


def validate(obj):
    rows = obj.get("rows")
    if not isinstance(rows, list):
        die("rows must be a list of strings")
    H = len(rows)
    if not (MIN_H <= H <= MAX_H):
        die(f"height {H} out of range {MIN_H}..{MAX_H}")
    if not rows or not isinstance(rows[0], str) or not (MIN_W <= len(rows[0]) <= MAX_W):
        die(f"width must be {MIN_W}..{MAX_W}")
    W = len(rows[0])
    for i, r in enumerate(rows):
        if not isinstance(r, str) or len(r) != W:
            die(f"row {i+1}: length must be {W}")
        bad = sorted(set(r) - ALLOWED)
        if bad:
            die(f"row {i+1}: unknown chars {bad}")
    flat = "".join(rows)
    if flat.count("P") != 1:
        die(f"need exactly 1 P (WH start), got {flat.count('P')}")
    # v0.15: the final mountain has NO BL — the telescope W replaces him as the goal/anchor.
    # T may be 0 only when at least one W telescope is present (levels with BL still require exactly 1 T).
    if flat.count("T") == 0 and flat.count("W") >= 1:
        pass
    elif flat.count("T") != 1:
        die(f"need exactly 1 T (BL goal), or 0 T + a W telescope for the final chapter; got T={flat.count('T')} W={flat.count('W')}")
    cps = obj.get("checkpoints", [])
    if not isinstance(cps, list) or not (1 <= len(cps) <= MAX_CP):
        die(f"checkpoints must be 1..{MAX_CP} [x,y] cells")
    for i, c in enumerate(cps):
        if not (isinstance(c, list) and len(c) == 2 and all(isinstance(v, int) for v in c)):
            die(f"checkpoint {i+1}: bad [x,y]")
        if not (0 <= c[0] < W and 0 <= c[1] < H):
            die(f"checkpoint {i+1} out of bounds ({c[0]},{c[1]}) for {W}×{H}")
        if rows[c[1]][c[0]] in "#OGHV":
            print(f"WARN: checkpoint {i+1} is on a solid/glass cell ({c[0]},{c[1]}) — respawn may be awkward")
    if len({tuple(c) for c in cps}) != len(cps):
        die("checkpoints must be different cells")
    for yy, rr in enumerate(rows):
        for xx, ch in enumerate(rr):
            if ch == "W":
                below = rows[yy + 1][xx] if yy + 1 < H else ""
                if below not in "#OGHV":
                    print(f"WARN: W telescope at ({xx},{yy}) has no floor/solid tile below — place it in the empty cell just above the floor so WH can reach it")
    # dark overlay: new dark_rows; else legacy column range; else zeros
    if "dark_rows" in obj:
        dr = obj["dark_rows"]
        if not (isinstance(dr, list) and len(dr) == H and all(isinstance(r, str) and len(r) == W and not (set(r) - {"0", "1"}) for r in dr)):
            die(f"dark_rows must be {H} strings of {W} chars containing only 0/1")
        dark_rows = list(dr)
    elif any(k in obj for k in ("dark_enabled", "dark_x0", "dark_x1")):
        on = obj.get("dark_enabled", True) is not False
        d0, d1 = obj.get("dark_x0", 0), obj.get("dark_x1", 0)
        if on:
            if not (isinstance(d0, int) and isinstance(d1, int) and 0 <= d0 <= d1 < W):
                die(f"bad legacy dark_x0/dark_x1 for width {W}")
            dark_rows = ["0" * d0 + "1" * (d1 - d0 + 1) + "0" * (W - 1 - d1) for _ in range(H)]
        else:
            dark_rows = ["0" * W for _ in range(H)]
    else:
        dark_rows = ["0" * W for _ in range(H)]
    return rows, [[int(c[0]), int(c[1])] for c in cps], dark_rows


def replace_level(s, idx, rows):
    a = s.index("var LEVELS: Array = [")
    b = s.index("const LEVEL_CHECKPOINTS", a)
    blk = s[a:b]
    ms = list(re.finditer(r"(\t\[\n)((?:\t\t\"[^\n]*\",\n)+)(\t\],\n)", blk))
    if idx >= len(ms):
        die(f"level index {idx} out of range ({len(ms)} levels)")
    m = ms[idx]
    newblk = blk[:m.start()] + m.group(1) + "".join('\t\t"%s",\n' % r for r in rows) + m.group(3) + blk[m.end():]
    return s[:a] + newblk + s[b:]


def replace_cps(s, idx, cps):
    m = re.search(r"(const LEVEL_CHECKPOINTS: Array = \[\n)(.*?)(\n\])", s, re.S)
    if not m:
        die("cannot find LEVEL_CHECKPOINTS")
    lines = m.group(2).split("\n")
    if idx >= len(lines):
        die("level index out of range for checkpoints")
    lines[idx] = "\t[" + ", ".join(f"Vector2i({x}, {y})" for x, y in cps) + "],"
    return s[:m.start(2)] + "\n".join(lines) + s[m.end(2):]


def replace_dark(s, idx, dark_rows):
    raw, a, e = _parse_dark_entries(s)
    if idx >= len(raw):
        die("level index out of range for dark")
    has = any("1" in r for r in dark_rows)
    raw[idx] = list(dark_rows) if has else []
    return s[:a] + _format_dark(raw) + s[e + 1:]


def export_current(s, idx, outpath):
    N, levels, cps, dark = read_tables(s)
    if idx < 0 or idx >= N:
        die(f"level {idx+1} out of range 1..{N}")
    rows = levels[idx]
    w, h = len(rows[0]), len(rows)
    dark_rows = dark_norm(dark[idx], w, h)
    dcount = sum(r.count("1") for r in dark_rows)
    obj = {"version": 3, "level": idx + 1, "rows": rows, "cols": w, "rows_count": h,
           "checkpoints": cps[idx], "dark_rows": dark_rows}
    Path(outpath).write_text(json.dumps(obj, ensure_ascii=False, indent=1), encoding="utf-8")
    flat = "".join(rows)
    print(f"exported level {idx+1} → {outpath}  ({w}×{h}, P/T={flat.count('P')}/{flat.count('T')}, cps={len(cps[idx])}, V={flat.count('V')}, dark_cells={dcount})")
    return obj


def usage_and_exit():
    print(__doc__)
    sys.exit(2)


def main():
    ap = argparse.ArgumentParser(add_help=True)
    ap.add_argument("mapfile", nargs="?")
    ap.add_argument("--level", type=int, default=None, help="1-based level number (default: JSON level or last level)")
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--project", default=str(Path(__file__).resolve().parent.parent))
    ap.add_argument("--export-current", metavar="OUT_JSON", nargs="?")
    args = ap.parse_args()
    project = Path(args.project).resolve()
    gd = project / "scripts" / "love" / "love_you.gd"
    if not gd.exists():
        die(f"love_you.gd not found: {gd}")
    s = gd.read_text(encoding="utf-8")
    N, levels, cps_table, dark_table = read_tables(s)

    if args.export_current is not None:
        if not args.export_current:
            usage_and_exit()
        idx = (args.level - 1) if args.level is not None else (N - 1)
        export_current(s, idx, args.export_current)
        return

    if not args.mapfile:
        usage_and_exit()
    raw = Path(args.mapfile).read_text(encoding="utf-8-sig")
    try:
        obj = json.loads(raw)
        js = True
    except Exception:
        lines = [l.rstrip("\r") for l in raw.replace("\r", "").splitlines() if l.strip()]
        if not lines:
            die("empty text map")
        obj = {"rows": lines}
        js = False
    if not isinstance(obj, dict) or not isinstance(obj.get("rows"), list):
        die("file is not a map_editor JSON (or plain rows text)")
    if args.level is not None:
        lvl = args.level
    elif isinstance(obj.get("level"), int):
        lvl = obj["level"]
    else:
        lvl = N
    if not (1 <= lvl <= N):
        die(f"level {lvl} out of range 1..{N}")
    idx = lvl - 1
    # fill missing metadata from current level for text maps / old JSON without metadata
    if "checkpoints" not in obj:
        obj["checkpoints"] = cps_table[idx]
    if js:
        if "dark_rows" not in obj and not any(k in obj for k in ("dark_enabled", "dark_x0", "dark_x1")):
            obj["dark_rows"] = ["0" * len(obj["rows"][0]) for _ in obj["rows"]]
    else:
        w = len(obj["rows"][0]) if obj["rows"] else 0
        oldrows = dark_table[idx]
        try:
            oldfull = dark_norm(oldrows, w, len(obj["rows"])) if oldrows else None
        except SystemExit:
            oldfull = None
        obj["dark_rows"] = oldfull if oldfull else ["0" * w for _ in obj["rows"]]
    rows, cps, dark_rows = validate(obj)
    W, H = len(rows[0]), len(rows)
    ns = replace_level(s, idx, rows)
    ns = replace_cps(ns, idx, cps)
    ns = replace_dark(ns, idx, dark_rows)
    flat = "".join(rows)
    dcount = sum(r.count("1") for r in dark_rows)
    print(f"validated level {lvl}/{N}: {W}×{H}  P={flat.count('P')} T={flat.count('T')} O={flat.count('O')} H={flat.count('H')} V={flat.count('V')} W={flat.count('W')} G={flat.count('G')} L={flat.count('L')} ^={flat.count('^')} B={flat.count('B')} N={flat.count('N')} M={flat.count('M')}  dark_cells={dcount}  cps={cps}")
    if ns == s:
        print("no changes (map already identical)")
        return
    if args.dry_run:
        print("dry-run: would update level %d in love_you.gd (no files changed)" % lvl)
        return
    N2, levels2, cps2, dark2 = read_tables(ns)
    if N2 != N or levels2[idx] != rows or cps2[idx] != cps or dark_norm(dark2[idx], W, H) != dark_rows:
        die("internal round-trip check failed — aborting without writing")
    bdir = project / "tools" / "backups"
    bdir.mkdir(parents=True, exist_ok=True)
    bak = bdir / ("love_you.gd.bak_" + time.strftime("%Y%m%d_%H%M%S"))
    shutil.copy2(gd, bak)
    gd.write_text(ns, encoding="utf-8")
    print(f"applied → {gd}  (backup: {bak})")
    print("next: open Godot and press F5; or run: godot --headless --path <project> --script res://tests/love_mech_test.gd")


if __name__ == "__main__":
    main()
