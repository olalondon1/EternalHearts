# Test record • 2026-12-22

macOS 27.3, Apple M1, Godot 4.5.1 stable. The expanded verify.gd run printed PLAYTHROUGH PASS both headless and rendered at 1024×768 through OpenGL Compatibility. Earlier rendered traversals passed at 1152×648 and 960×540. A rendering pass caught misplaced labels, corrected before subsequent checks.

Covered startup and menu signals, creation, wedding timeline, synthetic focus loss, resume, joystick events, collision, furniture, clothing, photograph, phone, memory screen, walking to the door, five distinct choice keys and idempotent trust deltas, one full visitor dialogue path, pulse combat, gentle mode, both evidence outcomes, ending reload, two-slot isolation and malformed primary recovery. The runner emits button signals directly. It does not test every physical hit target. Headless tests mute audio after a WAV shutdown warning. Rendered testing kept audio enabled and the final log had no warnings.

Android debug export failed for missing templates, Java SDK configuration and Android SDK tools. iOS project export failed for missing ios.zip. No device performance measurements or release artefacts.

## Manual checks still required

- Start in airplane mode on phone and tablet, create all three slots and verify overwriting one preserves the others.
- Use two fingers to move and pulse. Check every corner of the screen for clipping, including with software keyboard open.
- Suspend during each conversation, terminate and reopen. Verify no double-counting and test low-storage errors.
- Lose the fight, retry, test reduced motion and listen for audio interruptions. Profile frame time, memory and battery over repeated chapters.

## Version 0.2 • 2026-12-22

The mobile build results below supersede the 0.1 failures.

- Godot 4.5.1 headless and rendered 1280×720 regression runs printed PLAYTHROUGH PASS with no script errors. The 1024×768 rendered pass also exercised the garden. Reviewed rendered dance and flower controls. Coverage now includes both guest interactions, three dance results, the kept phone promise and garden navigation. Missed-promise dialogue still needs a dedicated branch test.
- Android ARM64 debug APK built with local Temurin 17 and Android Build Tools 35.0.0. apksigner verified v2 and v3. aapt reported package org.eternalhearts.beyonddestiny, version 0.2.0, code 2, minimum API 24, target API 35. No device listed by adb. Gameplay on Android unverified.
- iOS project export succeeded. Xcode 27.3 built Debug for generic iOS hardware with deployment target 15.0 and signing disabled. Removed unused empty privacy descriptions and rebuilt successfully. No simulator runtime/device test or signed IPA.
- macOS debug app passed codesign verification and launched using Metal-backed OpenGL on Apple M1. Smoke run exited after 120 frames. No notarization or store submission.

## Version 0.3 • 2026-12-22

- Baseline passed. Initial schema validation rejected numeric version values after JSON parsing. Explicit version comparisons fixed the failure. Headless and rendered 1024×768 tests then passed with the complete suite. Also inspected 1152×648 snapshots of the room, evidence panel, contacts and both roof layers.
- Tests exercised version 1 migration on an isolated synthetic save, invalid nested data rejection, backup recovery, separate trust, Amara’s assistance, kept and missed promises, the wrong melody and successful retry, both memory perspectives and both disclosure decisions. A separate early run passed the direct route without opening the music box.
- Walked the Elian route using simulated movement through the mirror pool, reloaded in life 98, met the other self, found room 714, returned and selected the third response. Tested the Nadia route with both standard responses and checked the hidden response was unavailable without the exchange.
- Android version 0.3.0 code 3 exported ARM64. Verified v2 and v3 signatures and confirmed both new gameplay scripts in the APK. Xcode generic iOS Debug build succeeded unsigned. No Android device or available iOS simulator was detected. No mobile gameplay or performance claim.
- Mac app signed locally and passed codesign verification. One 120-frame smoke run reported an ObjectDB leak during automatic exit. A second verbose run showed no leak. The rendered suite ran with audio and exited without warnings.
