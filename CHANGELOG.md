# Terra Vitae on New Age changelog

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

[Build e60be9d2](https://github.com/Brian-Otten/lcs-new-age/releases/tag/terra-vitae-3.0.2-new-age-e60be9d2) introduced the Dart campaign, offline browser client, backup manager and standalone map editor in this release series.
