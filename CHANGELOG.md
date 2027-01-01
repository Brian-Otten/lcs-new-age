# Terra Vitae on New Age changelog

## 3.0.2 on New Age, Update 3 · January 2, 2027

### Guard dogs and genetic monsters

- Dogs and genetic monsters use adult attributes at their original ages. New animals start with Hand-to-Hand and Dodge, capped by their abilities. Existing recruits keep their trained skills.
- Animals can wear armor and use nine natural attacks. They can counter a badly missed melee attack while above 70 blood. A flaming rabbit can bite in melee or set a site on fire with its breath.
- Purple gorillas have a 20% chance to stun on a damaging hit. Mad cows bypass 30% of armor. Giant mosquitoes recover 25% of the blood a living target actually loses.
- Loading an older campaign returns weapons and ammo carried by animals to the squad or storage. The game recognizes old rabbit and mosquito attacks and uses original names to identify other variants when possible. An unidentifiable renamed monster gets Mutated Fangs.

### Gameplay options and display

- **N → O → 3** opens Growth and economy for a new campaign. **G** includes current Juice and blood loss when scaling XP. **H** lets the active squad use new levels immediately during a raid and its escape. Both settings start off.
- **N → O → 5** keeps Juice and combat rewards. The global Juice cap is gone. Older saves keep current Juice and other rules. Each activity uses its own limit.
- **O → I → F** cycles between 100%, 150%, 200%, 250% and Fit to Window. Your choice is saved separately from font size.
- **V** at the title shows these changes. **P** opens the previous notes.

Export a backup before updating. An older build cannot read saves that use the new growth switches. Keep the same browser profile and address to continue an existing campaign.

## 3.0.2 on New Age, Update 2 · January 1, 2027

- Campaign messages wrap at word boundaries, including across color changes. Opening movie announcements separate the producer, plot, inspiration and budget into paragraphs.
- Choose **A–F**, **Y**, **W**, **K** and **M** at the **N** prompt for each new campaign. Earlier defaults for these ten choices are ignored. Continuing a saved game skips the prompt.
- Open the five gameplay sections from **N → O** or **O → G**. Use **5** for Juice and combat rewards, **5 → X** for advanced Juice settings, **T** to find a rule and **V** to review changes. Each save keeps its campaign rules.
- Apply Juice gains and losses once before recruiter shares. Respect activity limits and loss floors, including when a single award would cross them. Rank thresholds remain fixed.
- Open at a New Age-style title menu. Choose **N** for a new campaign, **C** to continue or **L** to switch between saves. Set future campaign defaults under **O → G**.
- Show attribute and skill changes, penalties and starting rewards under every childhood choice. Click either the story or the reward lines.
- Open the map editor and Terra Vitae XML patch library from Options. Browser patches keep separate campaigns for each active set.
- Keep progress across all secret mission skills when saving. After exploring all three secret bases and completing four distinct mission types, eligible teams can discover the finale. The Terra Vitae leader joins the team even when another scientist leads it.
- Track successive Terra Vitae leaders correctly. Charge the displayed $10,000 for restoring headquarters and keep review lists open when returning from a detail page.
- Correct film casting, credits, training and political effects. Withdrawing a sleeper leaves released films intact.
- Resolve civil wars even when newspapers are skipped. Preserve site upgrades during political renames and retire former presidents when governments change.
- Divide 100% of the map among newly initialized armies. Respect friendly starting cities and the documented constitutional platforms. Existing wars retain their saved territory.
- Fix wilderness rescues with full squads, traps, siege reports, studio visits and stale vehicles in pursuits. Successful defenses award 25 or 50 points up to 1,000. Existing higher totals are retained.

Export a backup before switching builds. Older builds can discard extended mission counters when saving. Progress lost in a previous save cannot be reconstructed.

## 3.0.2 on New Age, Update 1 · January 1, 2027

This update applies fixes from the New Age fork to the playable Terra Vitae campaign. The underlying mod remains SlatersQuest’s Terra Vitae 3.0.2.

### Controls and saves

- Click highlighted choices in setup, headquarters, equipment, travel, conversations and publishing. Keyboard shortcuts still work throughout the game.
- Cancel equipment quantities and backup restore prompts with Escape. Paging and selection now follow the visible entries in more menus.
- If a browser save fails, press **R** to retry or **E** when available to export the pending campaign. A stale tab cannot overwrite a newer save. The backup manager also lets you download damaged data for manual repair.
- Keep the president and CEO separate across reloads and preserve explored supervillain bases. Legacy identity recovery requires an identifiable saved record.

### Campaign fixes

- Keep detained members in custody when disbanding. Preserve pending charges through retrials and explain when a sleeper judge blocks testimony.
- Prevent duplicate casualties, resolve missing drivers and check for a mobile carrier before rescuing an immobilized prisoner.
- Avoid overlapping siege forces and endless placement attempts on cramped maps. Repair the White House entrance stairs and improve connections between prison floors.
- Correct pawn valuations in monthly reports, inventory transfers, travel reservations, and the timing of leap-day birthdays.

### Compatibility

The campaign keeps save format 40705, the stock browser profile, civil-war rules, progression rates and constitutional thresholds. Before upgrading, save and quit with **X** at headquarters and export a backup with **ManageSaves.cmd**. Close the old server before launching **Play.cmd** from a freshly extracted folder. Use the same browser profile to continue.

The [audit of 312 New Age PRs](docs/NEW_AGE_AUDIT.tsv) lists 135 adapted changes, 99 already covered, 66 with different Terra Vitae rules or data, and 12 that needed no work. Some changes share an implementation.

## 3.0.2 on New Age · Initial Dart release

[Build e60be9d2](https://github.com/Brian-Otten/lcs-new-age/commit/e60be9d2f53393b7ff01d22960048c1d9862297f) introduced the Dart campaign, offline browser client, backup manager and standalone map editor in this release series.
