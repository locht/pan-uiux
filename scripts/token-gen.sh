#!/usr/bin/env bash
# pan-uiux: token-gen.sh — sinh design tokens từ brand color
# Usage: token-gen.sh <hex-color> [--name <token-name>] [--format all|css|tailwind|compose|ios]
#   vd: token-gen.sh #3b82f6 --name primary
#       token-gen.sh #ff6600 --format css
# Yêu cầu: python3 (color math). Không cần network.
set -u

COLOR="${1:-}"
NAME="primary"; FORMAT="all"
while [ $# -gt 0 ]; do
  case "$1" in
    --name) NAME="$2"; shift 2;;
    --format) FORMAT="$2"; shift 2;;
    *) shift;;
  esac
done

[ -z "$COLOR" ] && { echo "Usage: $0 <hex-color> [--name <name>] [--format all|css|tailwind|compose|ios]" >&2; exit 2; }
command -v python3 >/dev/null 2>&1 || { echo "❌ Cần python3 để tính màu" >&2; exit 2; }

python3 - "$COLOR" "$NAME" "$FORMAT" <<'PYEOF'
import sys, colorsys, re

color, name, fmt = sys.argv[1], sys.argv[2], sys.argv[3]
m = re.match(r'^#?([0-9a-fA-F]{6}|[0-9a-fA-F]{3})$', color.strip())
if not m:
    print(f"❌ Hex không hợp lệ: {color} (cần #rrggbb)", file=sys.stderr); sys.exit(2)
h = m.group(1)
if len(h) == 3: h = ''.join(c*2 for c in h)
r, g, b = int(h[0:2],16)/255, int(h[2:4],16)/255, int(h[4:6],16)/255
hh, ll, ss = colorsys.rgb_to_hls(r, g, b)

def hx(rv, gv, bv):
    return '#%02x%02x%02x' % (round(rv*255), round(gv*255), round(bv*255))

def scale(l, s=None, h_=None):
    s = ss if s is None else s
    return colorsys.hls_to_rgb(hh if h_ is None else h_, l, s)

# tonal scale: 50→950 (light→dark), giữ hue, giảm sat nhẹ ở 2 đầu
steps = [("50",.97,.5),("100",.94,.55),("200",.88,.65),("300",.80,.75),
         ("400",.70,.9),("500",ll,.95),("600",max(.05,ll-.12),.9),
         ("700",max(.03,ll-.24),.8),("800",max(.02,ll-.38),.65),("900",max(.01,ll-.52),.5),("950",max(.005,ll-.68),.35)]
tones = []
for label, l, smul in steps:
    s = min(1.0, ss*smul)
    rv, gv, bv = scale(l, s)
    tones.append((label, hx(rv,gv,bv)))

# dark-mode primary: sáng hơn (dùng tone 300-400)
dark_primary = dict(tones).get("300", tones[4][1])
light_primary = dict(tones)["500"]

N = name
out = []
if fmt in ("all","css"):
    out.append("/* tokens.css — light + dark */\n:root {")
    out.append(f"  --color-{N}-50:  {dict(tones)['50']};")
    out.append(f"  --color-{N}-100: {dict(tones)['100']};")
    out.append(f"  --color-{N}-200: {dict(tones)['200']};")
    out.append(f"  --color-{N}-300: {dict(tones)['300']};")
    out.append(f"  --color-{N}-400: {dict(tones)['400']};")
    out.append(f"  --color-{N}-500: {dict(tones)['500']}; /* brand */")
    out.append(f"  --color-{N}-600: {dict(tones)['600']};")
    out.append(f"  --color-{N}-700: {dict(tones)['700']};")
    out.append(f"  --color-{N}-800: {dict(tones)['800']};")
    out.append(f"  --color-{N}-900: {dict(tones)['900']};")
    out.append(f"  --color-{N}-950: {dict(tones)['950']};")
    out.append(f"  --color-{N}: var(--color-{N}-500); /* semantic */")
    out.append("}")
    out.append("\n[data-theme=\"dark\"] {")
    out.append(f"  --color-{N}: {dark_primary}; /* sáng hơn cho dark bg */")
    out.append("}")
if fmt in ("all","tailwind"):
    out.append("\n/* tailwind.config.js — extend theme */")
    out.append("colors: {")
    for label, hv in tones:
        out.append(f"  {N}-{label}: '{hv}',")
    out.append(f"  {N}: {{ DEFAULT: '{light_primary}', dark: '{dark_primary}' }},")
    out.append("},")
if fmt in ("all","compose"):
    out.append("\n/* Compose — Color.kt extensions (Material You friendly) */")
    out.append("// val Primary = Color(0xFF%s)" % light_primary[1:].upper())
    out.append("// val PrimaryDark = Color(0xFF%s)" % dark_primary[1:].upper())
    out.append("// Tonal palette: 50=%s 100=%s 200=%s 300=%s 400=%s" % tuple(dict(tones)[k] for k in ('50','100','200','300','400')))
    out.append("//              500=%s 600=%s 700=%s 800=%s 900=%s 950=%s" % tuple(dict(tones)[k] for k in ('500','600','700','800','900','950')))
    out.append("// Gợi ý: dynamicColorScheme(seed = Primary) trên API 31+")
if fmt in ("all","ios"):
    out.append("\n/* iOS — Assets.xcassets Color Set " + N + " */")
    out.append("// Any Appearance: " + light_primary)
    out.append("// Dark Appearance: " + dark_primary)
    out.append("// Dùng: Color(\"" + N + "\") — semantic, tự adapt dark mode")
    out.append("// Dynamic Type: font size qua text styles, không hardcode")

print("\n".join(out))
print("\n/* nguồn: %s → hsl(%.0f, %.0f%%, %.0f%%) | light=%s dark=%s */" % (color, hh*360, ss*100, ll*100, light_primary, dark_primary), file=sys.stderr)
PYEOF
