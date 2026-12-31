# Integration record

This local development branch started at [New Age 1.5.6](https://github.com/Brian-Otten/lcs-new-age/commit/a1a2112). The comparison point for the other work session is [Brian-Otten’s merge of PR 120](https://github.com/Brian-Otten/lcs-new-age/commit/d4c40310092ca77658b33d1cfdeab0a34e2d9341). PR numbers below refer to that fork. Later upstream PR numbers differ.

The branch uses selected changes from the first 120 PRs, including storage recovery, rendering, editor tooling, performance, data integrity and fault handling. The default edition runs the supplied Terra Vitae simulation. New Age’s Dart campaign remains available separately with `-Preview`.

## What is separate

- The workspace checkout is an independent Git repository. The development branch is `terra-vitae`. No publication or upstream merge is part of this local build.
- The stock preview uses `lcs_terra_vitae_preview` for campaigns and a matching prefix for preferences. Named packs add a separate suffix. Offline caches include the service worker scope.
- Terra Vitae uses `lcs_terra_vitae_302` with a separate record per pack. Optional overlays go through the Terra Vitae validator. Stock XML, maps and music retain the hashes recorded by the import.
- Windows release builds, the standalone editor and browser tests have local launchers. See [the README](../README.md) for reproduction commands and [modding](MODDING.md) for content packs.

## How the game was integrated

The user supplied [SlatersQuest’s Terra Vitae 3.0.2 distribution](https://dffd.bay12games.com/file.php?id=8634). Commit `4a94f45` imports the source and 127 assets. All 82 simulation translation units from `terra/src/Makefile.am` build together. Only the terminal, audio, time waits, filesystem boundary and selected technical fixes need platform-specific code.

The shared console and editor changes below run directly in the target edition. Offline caching is shared. The save and pack designs were adapted to Terra Vitae’s binary layout and XML tables. PRs specific to the New Age Dart campaign, including changes to squad logic and inventories, remain confined to the comparison build. The number of imported PRs is not a count of fixes to the C++ simulation. See [runtime verification](RUNTIME.md) for Terra Vitae checks.

## Integrated changes

The table lists **63 PRs**. Git cherry-pick trailers retain full revision IDs for the imported commits. Multiple revisions are shown together when a PR needed follow-up fixes.

| PR | Change | Source | Local |
| ---: | --- | --- | --- |
| [#7](https://github.com/Brian-Otten/lcs-new-age/pull/7) | Limit the iOS keyboard focus area to keep the console visible | `d478b15` `629e133` | `62a076b` `b2500f8` |
| [#8](https://github.com/Brian-Otten/lcs-new-age/pull/8) | Coalesce console text into foreground runs | `b4b1ecc` | `40df0b6` |
| [#9](https://github.com/Brian-Otten/lcs-new-age/pull/9) | Protect newer saves when retrying partial legacy imports | `f458e45` | `7ada5c6` |
| [#10](https://github.com/Brian-Otten/lcs-new-age/pull/10) | Site references | `24b86fa` | `d277622` |
| [#11](https://github.com/Brian-Otten/lcs-new-age/pull/11) | Mouse hover | `775140a` `ac53516` `95ab97d` | `c3ca919` `410832a` `13dd40a` |
| [#12](https://github.com/Brian-Otten/lcs-new-age/pull/12) | Map captions | `45eb89b` | `b125f3e` |
| [#13](https://github.com/Brian-Otten/lcs-new-age/pull/13) | Bulk pawn sales | `704bcde` | `29e9040` |
| [#16](https://github.com/Brian-Otten/lcs-new-age/pull/16) | Lifetime totals | `f739995` | `74afb4c` |
| [#17](https://github.com/Brian-Otten/lcs-new-age/pull/17) | Damaged save export | `d89429d` | `2c98f4c` |
| [#18](https://github.com/Brian-Otten/lcs-new-age/pull/18) | Title screen reads | `ef87f00` | `f115ac9` |
| [#19](https://github.com/Brian-Otten/lcs-new-age/pull/19) | Save imports | `b055a90` | `9f58a57` |
| [#20](https://github.com/Brian-Otten/lcs-new-age/pull/20) | Block graphics | `090fd1f` | `b255029` |
| [#23](https://github.com/Brian-Otten/lcs-new-age/pull/23) | Medic selection | `58db159` | `6e491f4` |
| [#24](https://github.com/Brian-Otten/lcs-new-age/pull/24) | Rent collection | `b23c241` | `eae931a` |
| [#25](https://github.com/Brian-Otten/lcs-new-age/pull/25) | Siege movement | `7509e65` | `0ec9844` |
| [#26](https://github.com/Brian-Otten/lcs-new-age/pull/26) | Equipment transfers | `94c163f` | `d9aef15` |
| [#27](https://github.com/Brian-Otten/lcs-new-age/pull/27) | Shop shortcuts | `4adac19` | `7491e90` |
| [#28](https://github.com/Brian-Otten/lcs-new-age/pull/28) | More Bases | `9947be5` | `e5ab974` |
| [#29](https://github.com/Brian-Otten/lcs-new-age/pull/29) | Paging labels | `5e542dc` | `c46a062` |
| [#31](https://github.com/Brian-Otten/lcs-new-age/pull/31) | Keyboard input | `5d996cd` | `f766b37` |
| [#32](https://github.com/Brian-Otten/lcs-new-age/pull/32) | Unknown save version | `2c8038f` | `4a603b5` |
| [#39](https://github.com/Brian-Otten/lcs-new-age/pull/39) | Choose a workplace in one pass over city sites | `44f74fd` | `2b11d75` |
| [#40](https://github.com/Brian-Otten/lcs-new-age/pull/40) | Reuse eligible attributes when distributing character points | `cd00e5d` | `4e52f77` |
| [#41](https://github.com/Brian-Otten/lcs-new-age/pull/41) | Preserve unsorted roster order and sort location ties by name | `62b9795` | `03ece0b` |
| [#43](https://github.com/Brian-Otten/lcs-new-age/pull/43) | Make the equipment row reachable on the last squad review page | `5f1cbfb` | `3e13002` |
| [#44](https://github.com/Brian-Otten/lcs-new-age/pull/44) | Restrict sleeper shortcuts to the agents and activities on screen | `88a4a69` | `371c831` |
| [#45](https://github.com/Brian-Otten/lcs-new-age/pull/45) | Use the same eligibility checks for profile shortcuts and buttons | `d19432a` | `0852849` |
| [#48](https://github.com/Brian-Otten/lcs-new-age/pull/48) | Resolve default armor without building the upgrade list | `0d98703` | `1957cdc` |
| [#52](https://github.com/Brian-Otten/lcs-new-age/pull/52) | Compute public support once per law during voting | `c4a9c60` | `94bc142` |
| [#53](https://github.com/Brian-Otten/lcs-new-age/pull/53) | Clip overlapping chase cars at the left edge of the road | `447908d` | `8c965bc` |
| [#58](https://github.com/Brian-Otten/lcs-new-age/pull/58) | Rebuild the roster after a member leaves during review | `c1947b1` `cf62d85` | `0b69042` `3810299` |
| [#59](https://github.com/Brian-Otten/lcs-new-age/pull/59) | Scan weighted choices in order without repeated indexing | `d08b369` | `73a7981` |
| [#60](https://github.com/Brian-Otten/lcs-new-age/pull/60) | Restore cash on first load and preserve item factory quantities | `a8dd1e3` | `213770f` |
| [#61](https://github.com/Brian-Otten/lcs-new-age/pull/61) | Check ammunition compatibility without scanning the catalog | `544125c` | `bf7d636` |
| [#62](https://github.com/Brian-Otten/lcs-new-age/pull/62) | Preserve equipment when showing a date’s profile | `49b3b3e` | `a20b23a` |
| [#63](https://github.com/Brian-Otten/lcs-new-age/pull/63) | Collect pending incident charges without sorting every participant | `82e2f25` | `4111e16` |
| [#64](https://github.com/Brian-Otten/lcs-new-age/pull/64) | Reuse voter weights by issue and party within a presidential election | `d63ea57` | `18dc37d` |
| [#66](https://github.com/Brian-Otten/lcs-new-age/pull/66) | Clear defeated squads without modifying the list being traversed | `b9f458f` | `c00f4ee` |
| [#68](https://github.com/Brian-Otten/lcs-new-age/pull/68) | Inspect squad candidates without moving them into a temporary squad | `14decfa` `b6ffe25` | `13e3f6b` `6ab8f14` |
| [#70](https://github.com/Brian-Otten/lcs-new-age/pull/70) | Keep the selected roster member when sorting during a move | `8768c90` | `3810299` |
| [#75](https://github.com/Brian-Otten/lcs-new-age/pull/75) | Clear blood and line of sight when switching sites | `0702b16` | `d36e864` |
| [#76](https://github.com/Brian-Otten/lcs-new-age/pull/76) | Limit minimap visibility updates to the old and new sight areas | `fe18cbd` | `95b03c9` |
| [#79](https://github.com/Brian-Otten/lcs-new-age/pull/79) | Index class locations once before checking prospective students | `a7323c9` | `24398bb` |
| [#80](https://github.com/Brian-Otten/lcs-new-age/pull/80) | Find the car for sale in one fleet pass | `de44edd` | `4e49928` |
| [#86](https://github.com/Brian-Otten/lcs-new-age/pull/86) | Clip long labels and mouse regions at the console edges | `2be4fdf` | `4bb191f` |
| [#87](https://github.com/Brian-Otten/lcs-new-age/pull/87) | Read vehicle preferences once when drawing the fleet | `0ef9c8a` | `af835e6` |
| [#89](https://github.com/Brian-Otten/lcs-new-age/pull/89) | Share purchase checks with the safehouse upgrade menu | `c1b74fb` | `f8533da` |
| [#90](https://github.com/Brian-Otten/lcs-new-age/pull/90) | Propagate site access from newly opened tiles | `50fe924` | `2517e75` |
| [#91](https://github.com/Brian-Otten/lcs-new-age/pull/91) | Restore the original map when undoing an overlapping rotation | `5110830` | `adace46` |
| [#92](https://github.com/Brian-Otten/lcs-new-age/pull/92) | Switch the map canvas between painting, preview and pan controls | `57dd1b5` | `ec733f7` |
| [#93](https://github.com/Brian-Otten/lcs-new-age/pull/93) | Handle a confession after the recruiter has left | `dc4914c` | `6c6e49e` |
| [#96](https://github.com/Brian-Otten/lcs-new-age/pull/96) | Keep newspaper text within ad margins and finish long lines | `1845670` | `4a21e0b` |
| [#100](https://github.com/Brian-Otten/lcs-new-age/pull/100) | Group residents once during daily siege checks | `59a8338` | `005321c` |
| [#101](https://github.com/Brian-Otten/lcs-new-age/pull/101) | Index direct reports once when checking dispersal | `de5328a` | `f2323c6` |
| [#106](https://github.com/Brian-Otten/lcs-new-age/pull/106) | Validate map layers before replacing unsaved edits | `039c8fe` | `ae0857a` |
| [#107](https://github.com/Brian-Otten/lcs-new-age/pull/107) | Use the in-game entrance in White House map previews | `d96ab0f` `4c95d89` | `5efd70e` `cd2c214` |
| [#108](https://github.com/Brian-Otten/lcs-new-age/pull/108) | Prevent painting hidden specials onto opaque map tiles | `c513e2d` | `93a6566` |
| [#112](https://github.com/Brian-Otten/lcs-new-age/pull/112) | Find eligible CCS attack locations in one pass per city | `4daa22a` | `fdcfc34` |
| [#113](https://github.com/Brian-Otten/lcs-new-age/pull/113) | Rank newspaper stories once before assigning pages | `6268e2d` | `95332b0` |
| [#114](https://github.com/Brian-Otten/lcs-new-age/pull/114) | Stop looking through districts after the first match | `1aa419b` | `3dc6597` |
| [#118](https://github.com/Brian-Otten/lcs-new-age/pull/118) | Consolidate inventory by type before comparing individual stacks | `490b259` | `c786746` |
| [#119](https://github.com/Brian-Otten/lcs-new-age/pull/119) | Compare damaged clothing in consistent limb order | `6d64b70` | `f11dd5a` |
| [#120](https://github.com/Brian-Otten/lcs-new-age/pull/120) | Keep ammunition transfers within the source and capacity limits | `5832e67` | `717a8e4` |

### Integration notes

- PR 58’s follow-up moved the page initializer above the temporary roster. That ordering was preserved when resolving the overlap with PR 70, which removed the old position variable.
- PR 106’s import guarantees are implemented in the shared map reader, with ZIP support, tests for invalid files and preservation of unsaved edits, and support for blank upper floors. Its partial-grid test fixtures were adapted to complete 70 by 23 maps.
- PR 120 keeps PR 61’s direct ammunition compatibility check. Transfers also respect the amount actually available and the existing capacity.

### Held for gameplay review

The remaining PRs were left out of this technical selection. They include changes to combat, resource use, laws, movement, rewards, and campaign outcomes. Review each against the original Terra Vitae behavior before considering it for the target edition.

#1, #2, #3, #4, #5, #6, #14, #15, #21, #22, #30, #33, #34, #35, #36, #37, #38, #42, #46, #47, #49, #50, #51, #54, #55, #56, #57, #65, #67, #69, #71, #72, #73, #74, #77, #78, #81, #82, #83, #84, #85, #88, #94, #95, #97, #98, #99, #102, #103, #104, #105, #109, #110, #111, #115, #116, #117.
