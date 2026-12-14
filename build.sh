#!/bin/bash
set -eu
cd "$(dirname "$0")"
root=$(mktemp -d)
app="$root/自由刻度.app"
ext="$app/Contents/PlugIns/FreedomWidget.appex"
mkdir -p "$app/Contents/MacOS" "$ext/Contents/MacOS"
python3 - "$app" "$ext" "$root" <<'PY'
import plistlib,sys
for i,path in enumerate(sys.argv[1:3]):
 d=dict(CFBundleIdentifier="local.hyq.FreedomPlan"+(".widget" if i else ""),CFBundleName="自由刻度",CFBundleDisplayName="自由刻度",CFBundleExecutable=["Freedom","FreedomWidget"][i],DTPlatformName="macosx",DTSDKName="macosx15.2",CFBundleVersion="8",CFBundleShortVersionString="3.3",CFBundlePackageType=["APPL","XPC!"][i],LSMinimumSystemVersion="15.0",CFBundleSupportedPlatforms=["MacOSX"],CFBundleDevelopmentRegion="zh_CN",CFBundleInfoDictionaryVersion="6.0")
 if i:d["NSExtension"]=dict(NSExtensionPointIdentifier="com.apple.widgetkit-extension")
 else:d["CFBundleURLTypes"]=[dict(CFBundleURLSchemes=["hyqfreedom"])]
 plistlib.dump(d,open(path+"/Contents/Info.plist","wb"))
plistlib.dump({"com.apple.security.app-sandbox":True,"com.apple.security.temporary-exception.files.home-relative-path.read-only":["/Library/Application Support/local.hyq.FreedomPlan/"]},open(sys.argv[3]+"/rights.plist","wb"))
PY
swiftc -target arm64-apple-macosx15.0 Sources/Model.swift Sources/Face.swift Sources/Widget.swift -application-extension -Xlinker -e -Xlinker _NSExtensionMain -o "$ext/Contents/MacOS/FreedomWidget"
swiftc -target arm64-apple-macosx15.0 Sources/Model.swift Sources/Face.swift Sources/App.swift -o "$app/Contents/MacOS/Freedom"
codesign -fs - --entitlements "$root/rights.plist" "$ext"
codesign -fs - "$app"
codesign --verify --deep --strict "$app"
ditto --norsrc -c -k --keepParent "$app" FreedomGauge.zip
echo "$app"
