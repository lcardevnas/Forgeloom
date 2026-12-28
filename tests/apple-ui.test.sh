#!/usr/bin/env bash
# The scripts of the professional-apple-ui skill: styles, theme, mockups and the screenshot tour.
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
# A copy with the symlinks resolved, as in an installed plugin: build_presets.py writes next to itself.
cp -RL "$ROOT/plugins/ios-swift" "$WORK/plugin"
SKILL="$WORK/plugin/skills/professional-apple-ui"; PY="$SKILL/scripts"
STYLES="$WORK/plugin/knowledge/design-system/styles"
cd "$WORK" || exit 1

# ── Presets ───────────────────────────────────────────────────────────────────
IDS="$(jq -r '.styles[].id' "$STYLES/styles.json")"
same "the README's 10 styles" 10 "$(echo "$IDS" | wc -l | tr -d ' ')"
# shellcheck disable=SC2046
t "every generated style passes the contrast check" 0 python3 "$PY/check_style.py" "$STYLES/styles.json" $(echo "$IDS" | grep -vx mint-studio)
t "mint-studio fails where its notes say" 1 python3 "$PY/check_style.py" "$STYLES/styles.json" mint-studio
same "mint-studio: five known pairs" 5 "$(echo "$OUT" | wc -l | tr -d ' ')"
t "build_presets.py runs" 0 python3 "$PY/build_presets.py"
t "committed styles match the generator" 0 diff -r "$ROOT/knowledge/ios-swift/design-system/styles" "$STYLES"
t "committed gallery matches the generator" 0 diff "$ROOT/plugins/ios-swift/skills/professional-apple-ui/assets/style-gallery.html" "$SKILL/assets/style-gallery.html"

# ── A custom style, from brand color to theme and mockup ──────────────────────
for brand in '#7FB8E6' '#F2CF63' '#101010' '#FF0000'; do
  python3 "$PY/make_style.py" --id custom --name Custom --brand "$brand" --font serif > style.json
  t "make_style.py $brand is readable" 0 python3 "$PY/check_style.py" style.json
done
for platform in macos ios both; do
  t "make_theme.py $platform" 0 python3 "$PY/make_theme.py" style.json "out/$platform.swift" --platform "$platform"
done
OUT="$(cat out/macos.swift)"; NAME="macos theme"; has "import AppKit"; lacks "UIKit"; has "headingDesign: Font.Design = .serif"
OUT="$(cat out/ios.swift)";   NAME="ios theme";   has "import UIKit"; lacks "AppKit"
for token in $(jq -r '.light | keys[]' style.json); do has "static var $token: Color"; done
t "unknown style" 1 python3 "$PY/make_theme.py" nope out/x.swift; has "Unknown style: nope"
for platform in macos ios; do
  t "mockup starter $platform" 0 python3 "$PY/mockup_kit.py" starter indigo-ink "mock/$platform.html" --platform "$platform" --title "My Screen"
  OUT="$(cat "mock/$platform.html")"; has "My Screen"; has "</html>"
done

# ── Screenshot tour, with fake Xcode tools ────────────────────────────────────
mkdir -p bin app/scripts; cp "$SKILL/assets/tour/screenshot-tour.sh" app/scripts/
cat > bin/xcodebuild <<'FAKE'
#!/usr/bin/env bash
echo "sections=$TEST_RUNNER_TOUR_SECTIONS $*"
FAKE
cat > bin/xcrun <<'FAKE'
#!/usr/bin/env bash
while [ "$1" != "--output-path" ]; do shift; done
echo '[{"attachments":[{"exportedFileName":"A1.png","suggestedHumanReadableName":"home-light_0_ABC.png"}]}]' > "$2/manifest.json"
: > "$2/A1.png"
FAKE
chmod +x bin/*
PATH="$WORK/bin:$PATH" t "screenshot tour" 0 bash app/scripts/screenshot-tour.sh -m light,ax home settings
shots="app/$OUT"
t "the screenshot gets its attachment's name" 0 test -f "$shots/home-light.png"
OUT="$(cat "$shots/xcodebuild.log")"; NAME="tour arguments"
has "sections=home,settings "; has "/testTourLight"; has "/testTourLargestText"; lacks "/testTourDark"
PATH="$WORK/bin:$PATH" t "unknown tour mode" 1 bash app/scripts/screenshot-tour.sh -m sepia
