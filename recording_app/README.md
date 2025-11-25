# Recording App Setup Guide

Since this project was generated in an environment without the Flutter toolchain, it contains the **source code** and **configuration files** but might miss some auto-generated platform files (like Gradle wrappers, Xcode projects, etc.) if you try to run it directly.

## How to Run

1.  **Create a clean Flutter project:**
    Run the following command in your terminal to create the standard infrastructure:
    ```bash
    flutter create recording_app
    ```

2.  **Replace Source Files:**
    Copy the contents of this generated folder into the newly created `recording_app` folder, overwriting any existing files.
    - `lib/` -> `recording_app/lib/`
    - `pubspec.yaml` -> `recording_app/pubspec.yaml`
    - `android/app/src/main/kotlin/` -> `recording_app/android/app/src/main/kotlin/`
    - `android/app/src/main/AndroidManifest.xml` -> `recording_app/android/app/src/main/AndroidManifest.xml`

3.  **Android Configuration:**
    Ensure your `android/app/build.gradle` defines `minSdkVersion 24` (or higher, 29 for internal audio best support) and `compileSdkVersion 34`.

4.  **Install Dependencies:**
    ```bash
    cd recording_app
    flutter pub get
    ```

5.  **Generate Code (Riverpod):**
    This project uses code generation. You must run:
    ```bash
    dart run build_runner build
    ```

6.  **Run:**
    Connect an Android device and run:
    ```bash
    flutter run
    ```

## Key Features
- **Internal Audio Recording:** Uses Android `AudioPlaybackCapture` (Android 10+).
- **Mic Recording:** Standard `AudioRecord`.
- **Editing:** FFmpeg integration for cutting audio.
- **Whisper:** Integration with OpenAI Whisper API for transcription.
