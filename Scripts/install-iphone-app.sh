#!/bin/zsh
# Build the signed iPhone app and install it over the existing copy, which keeps its data.
set -euo pipefail

cd "${0:A:h}/.."

configuration=${1:?usage: install-iphone-app.sh Development|Release}
bundle_id=com.unidentifiedstealthstartup.ResetRadar
derived_data=.build/derived-data/iphone-install
app="$derived_data/Build/Products/$configuration-iphoneos/ResetRadar.app"
profiles="$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles"
run=(python3 -I Scripts/run-with-timeout.py "${COMMAND_TIMEOUT_SECONDS:-600}" --)

device=${DEVICE:-}
if [[ -z $device ]]; then
  devices=$($run xcrun devicectl list devices --hide-headers --hide-default-columns --columns Identifier \
    --filter "properties.hardware.productFamily = 'iPhone' AND properties.hardware.fidelity = 'physical'")
  device=$(print -r -- "$devices" | awk '/\(UDID\)/ { print $1; exit }')
fi
[[ -n $device ]] || { print -u2 "iPhone install: no paired iPhone. Connect it and trust this Mac."; exit 1; }

workdir=$(mktemp -d /private/tmp/reset-radar-iphone-install.XXXXXX)
built=
cleanup() {
  local old
  if [[ -z $built ]]; then
    for old in "$workdir"/*.mobileprovision(N); do mv -n "$old" "$profiles/"; done
  fi
  rm -rf "$workdir"
}
trap cleanup EXIT
trap 'exit 130' INT TERM HUP

# Xcode reuses a free seven-day profile until it expires, so set aside this app's profiles that are
# over a day old to get a full week. A failed build puts them back.
for profile in "$profiles"/*.mobileprovision(Nmh+24); do
  app_id=$(security cms -D -i "$profile" 2>/dev/null \
    | plutil -extract Entitlements.application-identifier raw - 2>/dev/null) || continue
  case "${app_id#*.}" in
    "$bundle_id"|"$bundle_id".*) mv "$profile" "$workdir/" ;;
  esac
done

# Development is unsigned by default for simulators, so signing is enabled here for this build only.
$run xcodebuild -quiet build -project ResetRadar.xcodeproj -scheme ResetRadar -configuration "$configuration" \
  -destination "platform=iOS,id=$device" -derivedDataPath "$derived_data" \
  -allowProvisioningUpdates -allowProvisioningDeviceRegistration -xcconfig Config/Build/Local.xcconfig \
  CODE_SIGNING_ALLOWED=YES CODE_SIGNING_REQUIRED=YES CODE_SIGN_IDENTITY='Apple Development'
codesign --verify --deep --strict "$app"
built=1
python3 -I Scripts/check-app-icons.py --ios-app "$app"

$run xcrun devicectl device install app --device "$device" "$app" >/dev/null
print "Installed the $configuration build of Reset Radar on the iPhone."
$run xcrun devicectl device process launch --terminate-existing --device "$device" "$bundle_id" >/dev/null || {
  print -u2 "Installed, but it did not open. Unlock the iPhone; if the developer is untrusted, allow it in"
  print -u2 "Settings > General > VPN & Device Management. Then open the app."
  exit 1
}
