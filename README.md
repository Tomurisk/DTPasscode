# DTPasscode

A lightweight jailbreak tweak for iOS that allows you to unlock your device or bring up the passcode screen by double-tapping anywhere on the Lock Screen, while hiding the default unlock prompt text.

## Features

* **Slow Double-Tap to Unlock:** Double-tap anywhere on the Lock Screen (`CSMainPageView`) to trigger the unlock flow or bring up the passcode view without needing to swipe up or press the Home button.
* **Custom Forgiving Gesture Recognizer:** Uses a custom `SlowDoubleTapGestureRecognizer` with a generous **0.8-second** tap interval and a **45pt** radius, making one-handed use effortless.
* **Swipe Protection:** Automatically ignores touches that move more than **15pt**, ensuring normal scrolling, notifications, and swipe gestures remain unaffected.
* **Clean Lock Screen UI:** Automatically hides the `"Swipe up to unlock"` / `"Press home to unlock"` (`SBUICallToActionLabel`) text for a cleaner, minimal aesthetic.
* **Non-Intrusive:** Designed to work alongside existing Lock Screen gestures without blocking or delaying touches.

## Compatibility

* Built for modern iOS Lock Screen architecture (`CoverSheet` / `CSMainPageView`).
* Supports both Face ID and Touch ID devices.
* Compatible with rootless and rootful jailbreaks (compile using Theos).

## Building from Source

Ensure you have [Theos](https://theos.dev) installed and properly configured on your system.

1. Clone the repository:
   ```bash
   git clone https://github.com
   cd DTPasscode
   ```

2. Build and package the tweak:
   ```bash
   make package
   ```
   *(For rootless jailbreaks, run `make package THEOS_PACKAGE_SCHEME=rootless`)*

3. Install the generated `.deb` file from the `./packages` directory onto your iOS device using your preferred package manager (Sileo, Zebra, Filza, etc.) and respring.

## How It Works

* Hooks `CSMainPageView` to attach a custom `UIGestureRecognizer` directly to the Lock Screen window.
* Invokes `[SBLockScreenManager lockScreenViewControllerRequestsUnlock]` (with a fallback to `unlockUIFromSource:withOptions:`) upon recognizing a valid double-tap while the device is locked.
* Hooks `SBUICallToActionLabel` (`didMoveToWindow` and `layoutSubviews`) to keep the unlock instruction label hidden at all times.

## License

This project is dedicated to the public domain under the [CC0 1.0 Universal](LICENSE) license. You can copy, modify, distribute, and perform the work, even for commercial purposes, all without asking permission.
