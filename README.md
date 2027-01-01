# Liberal Crime Squad: New Age

**This is an AI-made branch of Liberal Crime Squad: New Age.** We use OpenAI Codex to write fixes and regression tests for this independent fork. Ashley S. Fox and the New Age contributors created the game this branch builds on.

## What's changed on main

Our focus is on keeping long campaigns playable.

- **Saves** — If a campaign fails to load, you can still export it from the save manager. Importing a backup asks for confirmation before replacing existing progress.
- **Combat and chases** — A fighter who takes out an earlier target in the turn order no longer gets a second turn. If a driver goes down, a capable passenger can take over before the next maneuver.
- **Controls** — You can click more of the choices in shops, squad menus and the save manager. The console also recognizes Page Up, Page Down and the number pad's Enter key.

## Run locally

With Flutter and Chrome installed, run these commands from the repository root on the `main` branch.

```sh
flutter pub get
dart run build_runner build
flutter run -d chrome
```

## Reporting a bug

Please include the branch and commit you played, your browser or operating system, and the steps that triggered the problem. For a campaign bug, the in-game date and what your squad was doing can help us reproduce it.

See `AUTHORS.md` for credits and `LICENSE` for the license terms.
