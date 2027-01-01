# New Age comparison build

The `terra-vitae` branch includes an optional New Age campaign for comparing gameplay with Terra Vitae. This AI-made fork builds on New Age by Ashley S. Fox and its contributors. See [the full credits](../AUTHORS.md).

## Run the preview

From the repository root on `terra-vitae`, run the following command in PowerShell with the [build tools](BUILD.md) installed.

```powershell
.\play.ps1 -Preview
```

Omit `-Preview` to play Terra Vitae. The two campaigns store their saves separately. See [comparison packs](NEW_AGE_PACKS.md) for custom content.

## Build for the web

Run these commands from the repository root. Adjust the base path to match your hosting directory, keeping both slashes. For a site at the domain root, omit `--base-href /lcs-new-age/`.

```sh
flutter pub get
dart run build_runner build
flutter build web --source-maps --base-href /lcs-new-age/
dart tool/inject_service_worker.dart
```

Regenerate the offline manifest after each web build. To test an offline launch, use the same base path as the build, or `/` for the domain root.

```sh
cd tool/offline_test
npm ci
npx playwright install chromium
node test_offline.mjs ../../build/web /lcs-new-age/
```
