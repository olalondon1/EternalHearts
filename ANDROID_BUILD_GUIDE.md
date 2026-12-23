# Android debug build

Version 0.3 exports successfully. On this Mac run `./build-mobile.sh android` for the debug APK and signature check. The local SDK and JDK paths in Godot Editor Settings point to .tools/sdk and .tools/jdk/Contents/Home. No device was attached during QA.

For a fresh workstation follow these steps. Install matching 4.5.1 templates via Godot Editor → Manage Export Templates. Install OpenJDK 17 and Android Studio. In SDK Manager install command-line tools, then run the following against your Android SDK.

```sh
sdkmanager "platform-tools" "build-tools;35.0.0" "platforms;android-35" "cmdline-tools;latest" "cmake;3.10.2.4988404" "ndk;28.1.13356709"
```

Set Java SDK Path and Android SDK Path under Editor Settings → Export → Android. Review package ID and debug keystore locally. From the project root run `mkdir -p build/android`, then `./Play*command --headless --export-debug Android`. Install with `adb install -r build/android/EternalHearts.apk` on an authorised test device. Check cold start, multitouch, sleep recovery and offline save loading. Never commit signing keys.

[Godot 4.5 Android export guide](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_android.html)
