# New Age gameplay mods

## Make a campaign

Press **N** at the title screen. **A**, **B** and **C** cycle the original climate, rival and initiative choices. **Enter** continues straight to character creation.

| Key | What you can change | Key | What you can change |
| --- | --- | --- | --- |
| 1 | Starting money, supplies, debt and origin rewards | 6 | Income, prices, fares and legal fees |
| 2 | All six founder attributes | 7 | Rent, upgrades, rations, fuel and flags |
| 3 | XP gain, level thresholds and class costs | 8 | News, public interest, bills and the Court |
| 4 | Recruiting capacity, juice shares and succession | 9 | CCS escalation, attacks and raids |
| 5 | Healing, medical support, hospitalization and bills | 0 | Detection, surprise attacks, armor and damage |
| L | Starting laws | P | Initial support for each issue |
| S | Founder skills | G | Gear at the first safehouse |

Select a row by letter or click. **[** and **]** change pages. Type a number, use **+** and **−** for single steps, or press **Left** and **Right** for steps of ten. **R** restores a value. **Enter** applies it and **Esc** cancels. In a list, **Enter** goes back. Green values and counts mark changes from the standard game. Starting laws cycle through five levels and back to the selected climate.

- To keep a setup for future games, press **O → G** at the title, make your changes and press **Enter** to save. Defaults belong to this browser profile and game address.
- **N** starts with those defaults. Changes there affect only the campaign you start. **Esc** cancels setup. **R**, then **Y** resets the whole draft to standard values.
- **E** exports the current setup as JSON. **I** opens a preset. After validation, **Y** replaces your draft, including any selections you already made.
- A saved campaign keeps its own numeric rules. Starting choices become part of the world, people and inventory. Older saves use standard rules even if you have changed the defaults. Older builds may discard custom rules when they save a campaign again.

## Share a preset

Try [Head Start](head_start.json). It starts you with $1,500, stored supplies, higher Heart, a faster learning rate and a different healthcare law. You can import the file directly in the game. No rebuild is needed.

You can also write a small UTF-8 JSON file. This one doubles training XP and removes ticket fares.

```json
{
  "format": 1,
  "rules": {
    "skillXpPercent": 200,
    "intercityTicketPrice": 0
  }
}
```

Include `format` and `rules`. Omitted rules take their standard values. Keys are case-sensitive. The game rejects unknown keys, invalid IDs, fractions and out-of-range values before replacing your draft. The [campaign rule reference](RULES.md) lists every numeric key, its limits, standard value and effect. You can also see these in the game or export a full preset.

| Field | Accepted values |
| --- | --- |
| `rules.politicalClimate` | 0 for standard, 1 for the extreme starting climate |
| `rules.opposition` | 0 for no CCS, 1 for gradual escalation, 2 for immediate full strength |
| `rules.initiative` | 0 for squad first, 1 for alternating turns |
| `laws` | [Law IDs](../lib/politics/laws.dart) mapped to `archConservative`, `conservative`, `moderate`, `liberal` or `eliteLiberal` |
| `opinion` | [Issue IDs](../lib/politics/views.dart) from `View.issues` mapped to 0–100 |
| `skills` | [Skill IDs](../lib/creature/skills.dart) mapped to 0–20 before origin bonuses |
| `supplies` | [Item IDs](../assets/xml/) mapped to quantities of 1–99. Add ammunition separately. Omit money and placeholder items. |

The four optional maps apply once. Specified laws and issue support override the chosen starting climate. The birthday savings choice gives at least the configured amount and never takes away starting cash. The gang origin brings up to five members alongside the founder. Modded prices can make buying and reselling profitable.

## Change the shared game data

The following XML files load at startup for **all campaigns using that build**. Edit the source files, rebuild the web game, then reload. Changes to base prices apply before campaign multipliers. Existing leases and accrued medical bills keep their stored amounts.

| File | How it works |
| --- | --- |
| [economy.xml](../assets/xml/economy.xml) | Ten upgrades, three lease types, fuel, medical treatment and masks. Set a base `value` and optionally a `law` with price overrides for its alignment levels. Omitted levels use the base. Prices range from 0 to 999999, except leases from 2 to 199999. |
| [juice_ranks.xml](../assets/xml/juice_ranks.xml) | Set rank thresholds, recruitment slots, attribute multipliers and titles by alignment. Keep all ten rows in order. Levels −2, 1 and 7 must begin at −50, 0 and 1000 juice. |
| [site_news.xml](../assets/xml/site_news.xml) | Each row replaces one [site type](../lib/location/location_type.dart). Use `focus` for the headline, space-separated `issues` for opinion effects and `censorshipIssues` for extra effects under strict censorship. Set `priority` or the more specific `actionPriority` to 0–1000 percent. A row with only an ID clears that site's special coverage. |
| [news_weights.xml](../assets/xml/news_weights.xml) | Set `points` from 0 to 20000 per [action](../lib/newspaper/news_story.dart) before location and fame modifiers. Optional `limit` from 1 to 20000 caps repeat scoring. Zero points leaves other consequences intact. |

For example, replace the generator's existing row in `economy.xml` with this one to lower its price when pollution laws reach the most liberal level.

```xml
<price idname="generator" value="3000" law="pollution" eliteLiberal="1250"/>
```

Missing or malformed files fall back independently to built-in values. A bad rank table falls back as a whole. Other tables skip invalid entries and keep standard behavior for omitted IDs. The game logs warnings during startup.

For development, follow the [build instructions](../README.md#contributing). After changing the save model run `dart run build_runner build`. After editing [rule definitions](../lib/gamestate/game_rules.dart), run `dart run tool/write_rule_reference.dart` to refresh the reference. Run `flutter test` with the original XML to check that the shipped data still matches the built-in defaults. Tests that assert the stock balance can fail intentionally with customized XML.
