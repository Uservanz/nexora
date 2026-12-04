# NEXORA — Flutter starter

NEXORA is a free Android learning-assistant app starter built with Flutter.

## Included in this first stage
- Material 3 dashboard and bottom navigation
- Home, AI Tutor placeholder, Scan placeholder, Library placeholder, Custom settings
- Dark/light mode switch
- Accent color customization
- Subject shortcuts and quick actions

## Build an APK using a phone (cloud build)
This repository includes a GitHub Actions workflow. You do not need to install Flutter or Android Studio on your phone.

1. Sign in to GitHub in your phone browser and create a **new public repository** named `nexora`.
2. Extract this ZIP on your phone using your file manager or ZArchiver.
3. In the new GitHub repository, use **Add file → Upload files** and upload the extracted project files and folders, including the hidden `.github` folder. If the mobile site does not show hidden folders, switch the browser to Desktop site.
4. Commit the uploaded files.
5. Open the repository's **Actions** tab.
6. Select **Build NEXORA Android APK**, tap **Run workflow**, then confirm.
7. When the run finishes successfully, open it and download the artifact named **NEXORA-Android-APK**.
8. Extract the downloaded artifact ZIP. It contains `app-debug.apk`. Tap it to install. Android may ask permission to install apps from that browser/file manager.

The GitHub workflow runs Flutter in the cloud, generates the Android platform folder, checks the Dart code, and builds a debug APK. GitHub's free usage limits apply.

## Local build (optional)
```bash
flutter pub get
flutter run
flutter build apk --debug
```

## Current limitations
This is the first-stage UI/navigation foundation, not a finished AI tutor. The AI chat backend, real camera scanning/OCR, PDF import, voice features, account sync, and permanent settings still need implementation. No AI can guarantee 100% error-free answers. Future AI features should explain steps and show reliable sources where possible.

## Privacy and cost
The current app has no account system and sends no study content to a server. AI features will require an AI service/backend. "Free to users" is a product goal, but AI inference and hosting may have usage costs; a genuinely unlimited free AI service cannot be promised.
