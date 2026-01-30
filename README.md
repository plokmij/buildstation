# BuildStation

A CLI and interactive TUI for managing Android/Flutter builds, deploying to devices, and serving artifacts — all from one terminal.

## Features

- **Multi-project management** — clone, track, and build multiple Flutter/Android projects
- **Interactive TUI** — real-time build monitoring with streaming logs
- **Build APK & AAB** — debug and release modes with build history
- **ADB deployment** — install and launch on connected Android devices
- **GitHub Actions integration** — trigger workflows and monitor runs
- **Artifact server** — HTTP server to browse and download build outputs
- **Environment management** — check tool versions, clear Gradle cache

## TUI

```
┌─────────────────────────────────────────────────┐
│ Build Station                                   │
├──────────────┬──────────────────────────────────┤
│ Projects     │ Build                            │
│──────────────│──────────────────────────────────│
│ > my-app     │ Project: my-app                  │
│   tracker    │ Type:    APK (debug)             │
│   weather    │ Branch:  main                    │
│              │ Status:  Idle                    │
│              │                                  │
│              │ Last: ✓ 45s                      │
│              ├──────────────────────────────────│
│              │ Build Logs                       │
│              │                                  │
│              │ [Live streaming build output]    │
│              │                                  │
├──────────────┴──────────────────────────────────┤
│ [B]uild [D]eploy [A]ctions [S]erve [R]efresh [Q]uit │
└─────────────────────────────────────────────────┘
```

**Keyboard controls:** `↑/↓` navigate projects, `B` build, `D` deploy, `A` actions, `S` toggle server, `R` refresh (git pull), `Q` quit.

## CLI Commands

```
buildstation                        # Launch interactive TUI
buildstation setup                  # First-time setup wizard
buildstation add <github-url>       # Clone and register a project
buildstation list                   # List registered projects
buildstation build <project>        # Build a project
  --apk / --aab / --all            #   Output format
  --release                        #   Release mode (default: debug)
buildstation run <project> [-d id]  # Install & launch on device
buildstation actions <project> trigger|status  # GitHub Actions
buildstation serve [-p port]        # Start artifact HTTP server (default: 8080)
buildstation env                    # Show environment info
buildstation cache clear            # Clear Gradle cache
```

## Installation

**Prerequisites:** Dart 3.0+, Flutter SDK, Git, ADB (for device deployment), GitHub CLI (for Actions integration)

```bash
git clone https://github.com/plokmij/buildstation.git
cd buildstation
dart compile exe bin/buildstation.dart -o buildstation
sudo mv buildstation /usr/local/bin/
```

## Linux Server Setup

BuildStation works well as a dedicated build server:

```bash
# 1. Install prerequisites
sudo apt install -y git adb
# Install Flutter SDK: https://docs.flutter.dev/get-started/install/linux
# Install Dart SDK (included with Flutter)
# Install GitHub CLI: https://cli.github.com/

# 2. Clone and compile
git clone https://github.com/plokmij/buildstation.git
cd buildstation
dart compile exe bin/buildstation.dart -o buildstation
sudo mv buildstation /usr/local/bin/

# 3. Initial setup
buildstation setup

# 4. Add projects
buildstation add https://github.com/your-org/your-app.git

# 5. Start the artifact server (accessible on your network)
buildstation serve -p 8080
```

Configuration is stored in `~/.buildstation/config.yaml`. Projects are cloned to `~/.buildstation/projects/`.

## Project Structure

```
bin/
  buildstation.dart           # Entry point
lib/src/
  cli/
    cli_runner.dart           # Command dispatcher
    commands/                 # CLI command implementations
  tui/
    tui_app.dart              # Interactive TUI
    views/                    # TUI view components
  services/
    config_service.dart       # YAML config management
    build_service.dart        # Flutter build orchestration
    github_service.dart       # Git/GitHub operations
    adb_service.dart          # Android device management
    artifact_server.dart      # HTTP file server
    environment_service.dart  # System info & cache
  models/                     # Data models (Project, BuildResult, etc.)
```

## Tech Stack

- **Dart** with `dart_console` for TUI rendering
- **Shelf** for the HTTP artifact server
- Integrates with Flutter CLI, Git, ADB, and GitHub CLI

## License

MIT
