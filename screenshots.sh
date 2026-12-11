#!/bin/sh
# Screenshot each demo, and wiscalc.com, in light and dark, cropped to its chart or result, as an 800x500 JPEG.
# Usage: ./screenshots.sh [output dir, default images]. macOS: uses Google Chrome and sips.
set -e
out=${1:-images}
chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
tmp=$(mktemp -d)
# name:window width:crop left:crop top:crop width:crop height (16:10), in CSS pixels
for entry in \
    chart2text:900:10:505:880:550 \
    segreg:1280:400:262:800:500 \
    compound-calc:1280:366:240:832:520 \
    hownow:1280:400:262:800:500 \
    SocialSecurityCalculator:1280:392:248:880:550 \
    scroll-safe-slider:1280:88:380:1104:690 \
    wiscalc:1280:40:100:1200:750; do
    IFS=: read -r name width left top cropw croph <<END
$entry
END
    case $name in
    wiscalc) url=https://www.wiscalc.com/ ;;
    *) url=https://cmcnulty.github.io/$name/ ;;
    esac
    for scheme in light:1 dark:0; do
        mode=${scheme%%:*}
        "$chrome" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
            --blink-settings=preferredColorScheme=${scheme##*:} --window-size="$width,1100" \
            --virtual-time-budget=5000 --screenshot="$tmp/$name-$mode.png" "$url" 2>/dev/null
        sips -c "$croph" "$cropw" --cropOffset "$top" "$left" "$tmp/$name-$mode.png" --out "$tmp/crop.png" >/dev/null
        sips -Z 800 -s format jpeg -s formatOptions 80 "$tmp/crop.png" --out "$out/$name-$mode.jpg" >/dev/null
    done
done
rm -rf "$tmp"
