# iOS and iPadOS

Xcode 27.3 and the iPhoneOS SDK are present. The default developer directory points to Command Line Tools. Use a shell-local selection.

```sh
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
mkdir -p build/ios
./Play*command --editor
```

Install matching 4.5.1 export templates via Manage Export Templates. On this Mac the templates are installed. Run `./build-mobile.sh ios` to regenerate the unsigned debug project and compile it for generic iOS 15+ devices. This regenerates build/ios and clears the UNSIGNED team placeholder and unused privacy strings. Keep customizations outside the generated folder. The build product lives at build/Derived/Build/Products/Debug-iphoneos/EternalHearts.app. It cannot be installed without signing. In Project → Export → iOS set the Apple team and a unique bundle ID. Select project-only export into build/ios. Open the generated Xcode project, configure signing for the intended team and run on a paired iPhone and iPad. Check safe areas, landscape orientation, keyboard dismissal, background saves and audio interruptions. No signing identity or provisioning profile is included.

[Godot 4.5 iOS export guide](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_ios.html)
