# Publishing the browser games

[Play both games](https://brian-otten.github.io/lcs-new-age/) · [Deployment history and manual rebuild](https://github.com/Brian-Otten/lcs-new-age/actions/workflows/pages.yml)

Create a draft release in Brian-Otten/lcs-new-age. Attach the complete playable ZIP, wait for the upload to finish, then publish as a stable release. Keep the existing naming and folder conventions.

| Game | Tag prefix | One playable attachment | Folder inside the packaged project |
| --- | --- | --- | --- |
| New Age | `new-age-` | `New-Age-*.zip` | `build/web/` |
| Terra Vitae | `terra-vitae-` | `Terra-Vitae-*.zip` | `build/terra-web/` |

Keep the project credits and licenses in the ZIP alongside the build folders. Terra Vitae also needs its save manager and simulation files. Additional attachments like checksum files are fine.

The release notification workflow belongs on both game branches. Its completion starts **Publish playable releases** on main. The hourly check at minute 23 UTC also catches missed events, older tags and replaced uploads. It skips deployment if the selected assets match [the live manifest](https://brian-otten.github.io/lcs-new-age/releases.json). For an immediate rebuild, select **Run workflow** on main.

The builder chooses each game's latest stable release independently by publication time. It verifies the SHA-256 digests and offline manifests, adjusts subpaths and cache scopes, then publishes one Pages artifact. If validation fails, the previous site stays live. Inspect the failed run, correct the attachment and run the workflow again.

Pages uses GitHub Actions with the github-pages environment. The old gh-pages branch is a snapshot. Edit the launcher in this directory on main and run the workflow to publish design changes. Keep the existing game URLs so returning players retain access to browser saves.
