# DevSee

*See what devs build.*

DevSee is a Flutter community prototype for developers, students, and makers. Explore what others are building, follow a project's DevLog, and share a photo, a code snippet, or a question about your own work.

**v0.1.0 is a visual prototype.** It opens with fictional, local data. Posts, reactions, project updates, and preferences live in memory for the current session. The demo runs without an account, backend, or environment variables.

**[Try the Web demo](https://gabriel-silira.github.io/DevSee-App/)** · **[Download the Android APK](https://github.com/gabriel-silira/DevSee-App/releases/download/v0.1.0/DevSee-v0.1.0-android-arm64.apk)** (Android 7.0+, ARM64)

Go through or skip onboarding, then select **Continue in Demo Mode**.

## Screenshots

These captures come from the Flutter Web build with the bundled demo data.

| Mobile feed · 390 px | Explore · 1280 px |
| --- | --- |
| ![Mobile Home feed showing a rover project and the bottom navigation](media/screenshots/home-mobile.png) | ![Explore showing featured projects and suggested developers on desktop](media/screenshots/explore-desktop.png) |

![MyGarden project details and part of its DevLog timeline in a desktop browser](media/screenshots/mygarden-devlog-desktop.png)

## What you can try

- **Feed and posts.** Switch between For You and Following. Like, save, and comment on posts, follow authors, or copy a code snippet. Create a Moment, Code post, Project Update, or Discussion with a live preview.
- **Discovery.** Explore projects, developers, and technologies. Search the local catalog and combine filters.
- **Projects and DevLogs.** Browse project lists and timelines, follow projects, create a project, edit projects created in the session, and add DevLogs to projects owned by the demo profile.
- **Profiles and notifications.** Edit the demo profile, browse other profiles, open the activity behind a notification, and mark notifications as read. Settings includes examples of visibility, blocking, and reporting controls.

Try **Explore → MyGarden → View DevLogs** to see how a sample project documents its progress.

## Languages

The interface starts in **English (`en`)**. Select **Português (Brasil) (`pt-BR`)** under **Profile → Settings → Language**. Navigation and interface labels update in place, and session data stays available. Fictional posts retain their original language.

## Run locally

Install Flutter and have a browser available. The reference toolchain is Flutter 3.47.9 and Dart 3.13.7. Run these commands from the project root.

```sh
cd devsee_app
flutter pub get
flutter gen-l10n
flutter run -d web-server --no-web-resources-cdn --web-hostname=127.0.0.1 --web-port=8655
```

Open [the local demo](http://127.0.0.1:8655), go through or skip onboarding, and select **Continue in Demo Mode**. Leave the sign-in fields blank.

From `devsee_app`, run the checks and build the static Web output.

```sh
flutter analyze
flutter test
flutter build web --no-web-resources-cdn
```

The Web build is written to `devsee_app/build/web`. For the release build result and test scope, see the [release notes](docs/RELEASE_NOTES_V0.1.md).

## Stack

Flutter and Dart, Material 3, declarative routing with the Flutter Router API, and an in-memory demo repository. Flutter's ARB localization and `intl` provide translated interface text and formatting. Sora, Inter, and JetBrains Mono are bundled with their font licenses.

## Roadmap

Future work includes a broader device and accessibility test matrix, online accounts and persistent data, then community moderation and a limited beta. These are proposed milestones. [Full roadmap](docs/ROADMAP.md)

[Changelog](CHANGELOG.md) · [Roadmap](docs/ROADMAP.md)
