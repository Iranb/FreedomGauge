#!/bin/bash
set -eu
cd "$(dirname "$0")"
root=$(mktemp -d)
case "${1:-en}" in
  en) name=FreedomGauge; lang=en; archive=FreedomGauge.zip; flags=() ;;
  zh) name=自由刻度; lang=zh_CN; archive=FreedomGauge-zh.zip; flags=(-D CHINESE) ;;
  *) echo 'Usage: bash build.sh [en|zh]' >&2; exit 2 ;;
esac
app="$root/$name.app"
ext="$app/Contents/PlugIns/FreedomWidget.appex"
mkdir -p "$app/Contents/MacOS" "$ext/Contents/MacOS"
python3 - "$app" "$ext" "$root" "$name" "$lang" <<'PY'
import plistlib,sys
for i,path in enumerate(sys.argv[1:3]):
 d=dict(CFBundleIdentifier="local.hyq.FreedomPlan"+(".widget" if i else ""),CFBundleName=sys.argv[4],CFBundleDisplayName=sys.argv[4],CFBundleExecutable=["Freedom","FreedomWidget"][i],DTPlatformName="macosx",DTSDKName="macosx15.2",CFBundleVersion="10",CFBundleShortVersionString="3.4.1",CFBundlePackageType=["APPL","XPC!"][i],LSMinimumSystemVersion="15.0",CFBundleSupportedPlatforms=["MacOSX"],CFBundleDevelopmentRegion=sys.argv[5],CFBundleInfoDictionaryVersion="6.0")
 if i:d["NSExtension"]=dict(NSExtensionPointIdentifier="com.apple.widgetkit-extension")
 else:d["CFBundleURLTypes"]=[dict(CFBundleURLSchemes=["hyqfreedom"])]
 plistlib.dump(d,open(path+"/Contents/Info.plist","wb"))
plistlib.dump({"com.apple.security.app-sandbox":True,"com.apple.security.temporary-exception.files.home-relative-path.read-only":["/Library/Application Support/local.hyq.FreedomPlan/"]},open(sys.argv[3]+"/rights.plist","wb"))
PY
swiftc ${flags[@]+"${flags[@]}"} -target arm64-apple-macosx15.0 Sources/Model.swift Sources/Face.swift Sources/Widget.swift -application-extension -Xlinker -e -Xlinker _NSExtensionMain -o "$ext/Contents/MacOS/FreedomWidget"
swiftc ${flags[@]+"${flags[@]}"} -target arm64-apple-macosx15.0 Sources/Model.swift Sources/Face.swift Sources/App.swift -o "$app/Contents/MacOS/Freedom"
codesign -fs - --entitlements "$root/rights.plist" "$ext"
codesign -fs - "$app"
codesign --verify --deep --strict "$app"
ditto --norsrc -c -k --keepParent "$app" "$archive"
echo "$app"
