# New Age gameplay mods

| What you want to do | Where to start |
| --- | --- |
| Tweak a campaign | **N → T** to find a major rule or **N → V** to review changes |
| Tune individual costs, odds and rewards | [Edit gameplay.ini](#advanced-settings) and reopen **N** |
| Keep settings for future campaigns | **O → G** to [save defaults](#make-a-campaign), **E** or **I** there to [share a preset](#share-a-preset) |
| Try a sample mod | **M → S → 1 → Enter** and then **N** |
| Write a mod | **M → X** for the files, then use the [XML guide](#write-an-xml-mod), [rule limits](RULES.md) and [ID reference](#id-reference) |
| Change law effects | [Law conditions](#law-effects-during-play) |
| Make a map | **O → E** for the [map editor](#make-a-map-mod) |

## Load XML without rebuilding

Press **M** at the title screen, or **O → M** in Options. **I** opens one or more local XML files. **P** reads XML text you copied to the clipboard. Press **Enter** to check all enabled files, save the list and apply it immediately. **Esc** discards your draft. Return to the title to change the files again.

Try **M → S → 1 → Enter** for [Neighborhood Exchange](neighborhood.xml). After enabling it, a generator costs $500 and tenement rent starts at $100 with the standard campaign multipliers. Look for Used Records at the pawnshop. The new record is also available under **N → G** as starting equipment.

| Key | Action |
| --- | --- |
| 1–9, arrows or click | Select a file. Page with **[** and **]**. |
| T or Space | Enable or disable the selection |
| U and D | Move it earlier or later in the list |
| V | Check its records and see which other enabled files change them |
| E | Export a copy of the selected XML |
| S | Add an example to the draft. Pick 1 for Neighborhood Exchange, 2 for Street Music, 3 for The Bike Shop or 4 for Rose City. |
| X | Download the XML kit with all original tables, four examples and both guides |
| K | Back up or restore the complete mod list, including disabled files, load order and unsaved draft changes |
| R | Remove the installed copy |
| B | Disable every file, keeping the library |
| C | Clear the entire library after confirmation |

The library stores up to 64 UTF-8 XML files and 2 MB of source in this browser profile and game address or this desktop installation. Keep your original files. After editing a file, import it again and confirm the update. A plain file uses its filename without the extension as its ID, normalized to lowercase. A wrapped mod uses its own ID even after renaming the file.

Enabled XML applies to new and existing campaigns. The save records mod IDs and revisions. If the set changes, you can confirm a new balance before continuing. If the campaign uses a missing custom item, vehicle, armor upgrade or creature, enable the file it needs first. You can still export the save. Share the required XML alongside your save or JSON preset.

To edit an example, stage it with **S** and export a copy with **E**. Open the copy in a text editor, change a value and save. Use **I**, confirm the replacement and press **Enter**. To keep both versions, give your copy a different `id` and filename first.

To move a library to another browser or computer, use **K → E**. On the other installation use **M → K → I** and choose the JSON backup. Confirm, review the draft, then press **Enter**. Esc discards the restored draft. A library backup contains XML files and their settings only. Transfer campaign saves and gameplay presets separately.

## Write an XML mod

You can import any standard table in [assets/xml](../assets/xml) on its own. Small files can include just the records you want to change. To combine several tables, wrap them with a unique, stable mod ID.

```xml
<mod id="local-transport" name="Local Transport" version="1">
  <vehicles>
    <vehicletype idname="VAN"><price>850</price></vehicletype>
  </vehicles>
  <economy>
    <price idname="diesel" value="200"/>
  </economy>
</mod>
```

Most rows match by `idname`. Shop roots match by `name` and ranks match by `level`. Later files take precedence. Item, creature and vehicle fields merge by default. Providing a repeated field, such as a weapon's attacks, replaces that list. Use `mode="replace"` on a row to rebuild it from the type's defaults. Prices, site news, news weights and shops replace the matching row by default. Use `mode="merge"` on a shop to append departments or items. Use a bundled SVG filename for a flag. Keep XML free of document type declarations, external files and namespaces.

You can import related files together. For example, a store can sell an item defined by another enabled mod. If the resulting tables are invalid, the game keeps the previous setup and returns to your draft. Fix the file and reimport it, or disable dependent files together.

## Encounters and site loot

[Street Music](street_music.xml) introduces a busker and concert flyers, then puts both in public parks. Defining a new creature or item makes it available. To make it appear during play, give it a place in an encounter, a store, an origin or a loot table.

- [encounters.xml](../assets/xml/encounters.xml) has a pool per site, plus `default`, `alarm.default`, individual `alarm.SITE` pools, `fireResponse` and `ccsBase`. Look up [site IDs](../assets/xml/sites.xml) by the `idname` rather than the displayed name. Use `mode="merge"` to append rules to a pool. Omitting the mode replaces that pool.
- Each `spawn` names a creature `type` and a relative `weight`. An optional `securityWeight` applies at high security. Later matches override the same creature. Zero removes it. Use `add="true"` to increase its weight instead. `base` inherits a pool. Set `min`, `max` or `publicMax` from 1 to 10 for group size.
- In `when`, separate conditions with spaces. All must match. Prefix a condition with `!` to invert it. Supported names include `public`, `restricted`, `security`, `alarm`, `guarded`, `fire`, `lcs`, `ccsControlled`, `ccs`, `ccsActive`, `localCCS`, `outsideBase`, `mutantsPossible`, `mutantsCommon`, `unionWorkers`, `nonUnionWorkers`, `nineteenEightyFour`, `deathSquadsActive` and `gangUnitsActive`. Match a law and stance with a dot, for example `labor.liberal`.
- [site_loot.xml](../assets/xml/site_loot.xml) rolls each `drop` in order. `oneIn="4"` is a 25% chance if earlier rolls failed. Omit it for a guaranteed find. Use `item` for a single ID or `choose` for a space-separated list. Repeating an ID increases its odds. `quantity` defaults to 1. `mode="merge"` puts new drops first. The default replaces the matching table.
- A loot table can fall back to another table with `base`. For a shared die roll, set `draw` on the table and `slot` on each conditional drop. `independent="true"` gives a special find priority while still rolling the usual find. `trimByGunLaw="true"` removes up to four entries from the end of a list as gun control increases.
- For clothing and weapons, `damagedOneIn` and `loadedOneIn` default to 3 and 2. Zero disables the roll. A weapon with `<found_loaded>true</found_loaded>` always starts loaded when found if it uses ammunition.

## Sieges and reinforcements

[siege_units.xml](../assets/xml/siege_units.xml) selects groups for besieged safehouses (`siege.police` and the other siege types), defending forces at specific sites (such as `site.armyBase`), heavy units (`heavy`) and attempts to break out (`sortie.police` through `sortie.bombers` and the camp's `sortie.sweep`). Other sites use `default`. New units must use a supported site or group ID.

```xml
<siegeUnits>
  <unit idname="siege.police" min="2" max="4" variant="besieger">
    <spawn type="CREATURE_COP" weight="3"/>
    <spawn type="CREATURE_SWAT" weight="1" when="!deathSquads"/>
    <spawn type="CREATURE_DEATHSQUAD" when="deathSquads"/>
  </unit>
  <unit idname="site.armyBase" mode="merge" firstOneIn="5"/>
</siegeUnits>
```

Each unit replaces its group. Use `mode="merge"` to preserve existing attributes and append spawns. The `default` group sets the normal size. Set `min` and `max` from 1 to 10. The two late military sorties also allow 11 for the original armored vanguard. During a camp sweep, remaining spaces can fill with liberal bystanders.

`when` accepts space-separated conditions, all of which must hold. Use `police`, `nationalGuard`, `tanks` or `bombers` for escalation, `ccs` for site control and `gangUnits` or `deathSquads` for policing laws. Prefix a condition with `!` to invert it. Every combination needs a valid spawn. `first` can specify a lead creature instead of the usual draw, with optional `firstCount` and `firstOneIn`. `variant` applies a character variant to the group.

**F → Siege encounters** adjusts group scaling, injuries, starvation, blackouts, interviews, assaults and escape. **F → Raid frequency and heat** controls police pursuit, debt collection and faction raids. Turning off an interval prevents new rolls for that event. A raid already on its way still arrives.

## Detection and disguises

Use **N → 4** for overall stealth and disguise difficulty. To adjust the effects of clothing condition, time, blood and individual outfits or the XP for evading observers, use the `[detection]` section in `gameplay.ini`. In the menu, type the digits and press **S** to switch signs.

In [creatures.xml](../assets/xml/creatures.xml), `seethroughstealth` and `seethroughdisguise` set each observer's base difficulty. Both accept 0–100 and default to 5. For example, this mod lets the squad wear overalls in a bank vault and makes guards easier to sneak past.

```xml
<mod id="maintenance-pass">
  <creatures>
    <creaturetype idname="CREATURE_SECURITYGUARD"><seethroughstealth>6</seethroughstealth></creaturetype>
  </creatures>
  <disguises>
    <code idname="bank" mode="merge">
      <match clothes="CLOTHING_OVERALLS" when="restricted" quality="inconspicuous"/>
    </code>
  </disguises>
</mod>
```

[disguises.xml](../assets/xml/disguises.xml) has a code for every site and siege. Replacement is the default. Use `mode="merge"` to append tests or change flags, or `base="template.public"` to inherit a code before applying your own tests. Name reusable codes `template.myName`. A code can include up to eight levels and 128 tests, including inherited tests. `private="true"` makes a whole site off limits to the public. `alarm="true"` makes a trespassing warning in a restricted room raise the alarm immediately.

- The last matching test wins. A normal visit runs `default`, then the site. Sieges run only `siege.TYPE`. Both then run `overrides`, followed by `exceptions` if still trespassing. Clothing marked `alarming` and disallowed visible armor trigger an alarming rating before these tests. Clothing damage applies afterward.
- Each `match` requires a `quality` of `inconspicuous`, `unusual`, `disturbing`, `authorityFigure`, `trespassing` or `alarming`. Match any space-separated `clothes` ID or any `|`-separated culture in `cultures`. Omit both to match everyone. Exclude specific items with `except`.
- All space-separated `when` conditions must hold. Use `!` to negate a condition. Choose from `restricted`, `security` (high security), `fire`, `lcs`, `ccs`, `police` (first escalation stage), `nineteenEightyFour`, `deathSquads`, `indecent`, `unequipped`. In the special `traits` code use `tag add="POLICE"` with the same filters to grant a temporary clothing culture during the check.

## Creature roles and jobs

These fields go inside a `creaturetype` in [creatures.xml](../assets/xml/creatures.xml). Each field replaces its own list. Use `none` to remove a field's previous effects.

```xml
<creatures>
  <creaturetype idname="CREATURE_BANK_TELLER">
    <workplaces>bank insuranceOffice</workplaces>
    <roles>majorEnemy</roles>
    <freeable_when>labor=archConservative</freeable_when>
    <death_opinion>corporateCulture=3 ceoSalary=1</death_opinion>
  </creaturetype>
</creatures>
```

- `workplaces` lists possible [site type IDs](../assets/xml/sites.xml) in the current city. A matching encounter site takes priority. Otherwise each matching local site gets an equal chance. If none qualify, the encounter district is used.
- `roles` can include `lawEnforcement`, `majorEnemy`, `alwaysEnemy`, `ccsMember`, `ruralMobFavorite` and `freeable`. An unconditional `freeable` role takes precedence over `freeable_when`, which checks a [law](#laws) against one alignment.
- `death_opinion` gives the [public opinion IDs](#issues) affected by this character's death and their base changes from −100 to 100.

### Character variants

A creature's `<variant>busker</variant>` runs the named definition in [variants.xml](../assets/xml/variants.xml) after the base attributes, skills and equipment are rolled. See [Street Music](street_music.xml) for an example. Use `<variant>none</variant>` to disable a built-in variant. A `variant` row in the `variants` table replaces its previous actions. Use `mode="merge"` to append more actions.

```xml
<variants>
  <variant idname="busker">
    <select>
      <case when="site=publicPark !alarm">
        <name text="Park Musician"/>
        <skill type="music" value="10"/>
      </case>
      <case><name text="Touring Musician"/></case>
    </select>
  </variant>
</variants>
```

- Actions run in order. `<use variant="civilian"/>` reuses a named group. `civilian` is also used by the `CIVILIAN` weapon choice. `besieger` equips ordinary attackers in a siege.
- `if` runs its contents when all space-separated `when` conditions hold. `select` runs the first matching `case`. Either `if` or `case` may have `oneIn="3"` for a one-in-three chance after checking conditions. An unconditional case is the fallback.
- Test `siteMode`, `alarm`, `security`, `siege`, `disguise`, `lcs`, `ccs`, `unarmed`, `fahrenheit451` or `animalsArePeople`. Match IDs with `site=bank`, `alignment=liberal`, `ccsState=active`, `clothes=CLOTHING_CLOTHES`, `weapon=WEAPON_GUITAR` or a law and level such as `gunControl=moderate`. Prefix a condition with `!` to invert it.
- `roll` chooses a random `case` with relative `weight`, default 1. With `law="gunControl"` or another law, set one weight or five space-separated weights ordered from arch-conservative to elite liberal. `ccsWindow` draws from that many weighted slots starting at the current CCS stage. A roll beyond the last slot uses the last available outcome.
- `weapon`, `clothes` and `crime` use `type` for an ID or space-separated random alternatives. Weapons accept `ammo` and `reload`. Clothing accepts an `armor` ID. `disarm` clears the equipped weapon.
- `skill` and `attribute` use `type` and a fixed `value` or inclusive `min` and `max`. Attributes accept `add="true"` for changes. `money` uses the same fixed or ranged values. `infiltration` uses percentage `min`, `max` and optional `step`.
- `name` chooses from `text="First|Second"` and accepts `append="true"`. `identity` generates a proper name with a `title` and optional `gender`. `alignment` sets a `type`, optionally performing full conversion with `convert="true"`. `body` chooses one of the existing [body types](#body-types).

### Encounter backgrounds

[backgrounds.xml](../assets/xml/backgrounds.xml) lets someone keep their encounter label, starting gear, gender and juice while taking their occupation, attributes, skills, alignment and variant from another creature. Prisoners use this to retain their background after recruitment.

```xml
<backgrounds>
  <background idname="CREATURE_PRISONER" replaceConservative="moderate liberal">
    <pick type="CREATURE_THIEF" oneIn="4"/>
    <pick type="CREATURE_BUM CREATURE_HSDROPOUT"/>
  </background>
</backgrounds>
```

Each row replaces the previous background. Picks run in order until one succeeds. A pick without `oneIn` always succeeds and must be last. Space-separated types are equally likely. With no successful pick, the original type stays. Resolution stops after one level. Optional `replaceConservative` chooses from `moderate` and `liberal` after the variant runs, before site alienation. An empty `<background idname="CREATURE_PRISONER"/>` removes both changes.

## Law effects during play

[world_conditions.xml](../assets/xml/world_conditions.xml) defines the law checks shared by encounters, jobs, speech, news and other systems. They update as laws change. To choose the starting laws for a single campaign, use **N → L**. To change when the game treats a condition as true, replace the relevant row.

```xml
<worldConditions>
  <condition idname="gangUnitsActive">
    <law idname="policeReform" max="moderate"/>
  </condition>
  <condition idname="deathSquadsActive" value="false"/>
  <condition idname="mutantsPossible" match="any">
    <law idname="pollution" max="conservative"/>
    <law idname="nuclearPower" max="conservative"/>
  </condition>
</worldConditions>
```

- Use `value="true"` or `value="false"` to force a condition. Otherwise provide one or more distinct [laws](#laws) with an inclusive `min`, `max` or both. The default `match="all"` requires every check. Use `match="any"` to accept one or more matches. A single `<law idname="*" max="archConservative"/>` checks every law.
- Matching IDs replace the original row. Only the 12 condition IDs in the stock file have game effects. Related conditions are independent. If you expand `mutantsCommon`, consider expanding `mutantsPossible` as well. If you disable both `unionWorkers` and `nonUnionWorkers`, check the affected encounter pools.

## Cities and locations

Try [Rose City](rose_city.xml). Open **N → W** after applying it, cycle to Portland and pick the community internet café. The example uses Seattle as a template, edits two districts and adds one. Its changes to warehouses and cafés apply in all cities.

- [world.xml](../assets/xml/world.xml) builds new campaigns in file order. Give a city a unique `idname` of up to six characters, a `name` and a `description`. Optional `hospital` and `hospitalShort` label the university hospital. Use `base="SEA"` to inherit Seattle's districts, or define the districts yourself.
- A district matches by `id` within its city. Set `name`, `short`, optional `outOfTown="true"` and a space-separated `sites` list. Setting `sites` replaces the whole list. Repeated sites are allowed. Use `enabled="false"` on a city or district to omit it. Use `mode="replace"` on a city to start its definition over.
- Each city needs a starting base, `homelessEncampment`, `policeStation`, `universityHospital`, `courthouse` and `prison`. The world needs a `whiteHouse`, `ceoHouse` and at least one CCS base. Limits are 24 cities, 24 districts per city, 48 sites per district and 1000 sites overall.
- [sites.xml](../assets/xml/sites.xml) controls each site type. Set `startingBase` for initial LCS control or `ccsBase` to assign it to the CCS when active. The number of target bases follows the actual world. `claimable` lets the LCS take an unaligned site after a major incident. `ccsCanCapture` permits a CCS takeover after a lost siege. `upgradable` enables investment.
- Set `security` to 0, 1 or 2. `reopenOneIn` sets the chance of high security when a site reopens (0 disables it). `securityDays` sets the timer and `securityDecayOneIn` controls the daily chance to tick down. `reportsCrime` controls whether the site reports potential crimes. `crimeResponse` and `closedDays` affect the response to a lesser incident.
- `protection` sets protection against heat from 0 to 95. `frontProtection` is the minimum for a discreet site or one with a business front. `discreet` hides a new site and `front` gives it a permanent business front.
- `name` and `shortName` override generated labels. `mapped` starts a site with floor plans. `map` selects a bundled layout from `Bank`, `BarAndGrill`, `BombShelter`, `Bunker`, `Church`, `Courthouse`, `NuclearPlant` or `WhiteHouse`. Use `map=""` for procedural generation. Saved tile changes use coordinates from the previous layout, so change maps before starting a campaign.

- `scatterLoot` controls loose loot on the floor, with `lootOneIn` setting the chance per eligible tile. The contents come from the site loot tables. `graffiti` sets a target for graffiti near walls. `graffitiFloors` controls how many floors are eligible and `graffitiRestricted` allows restricted areas. A map without enough eligible walls can have fewer tags.

Existing saves keep their generated cities, locations, ownership, names and current timers. Live site properties such as protection and future security changes follow the enabled XML.

## Make a map mod

1. Press **O → E** at the title screen. Pick a site, edit a layout, import a previous XML map or select its CSV layers together. Use **Validate map** to find missing objectives and unreachable specials.
2. Click the download icon and choose **Install in XML Mods**. Confirm to put the map last in the load order and enable it. Editing the same site again offers to replace the previous map mod. **M** at the title lets you disable it or change its priority.
3. Use **Playable XML mod** to save a file for sharing, or **Copy XML to clipboard** and **M → P**. The standalone map editor also exports XML. The editor exports one map and its site binding. Keep a separate copy of other tables if you open a larger mod in the editor.

The exported file contains a `maps` table and a `sites` patch. A `map` uses a unique `idname`. Set the `map` attribute on one or more site types to that ID. A custom map takes precedence over a bundled map of the same name. The optional `template` on a site is the base filename for the old CSV workflow.

The optional entrance attributes `x` and `y` are zero-based interior coordinates, defaulting to 35 and 1. `floor` starts at 1. Define 1–10 `floor` elements from the ground up. Each must contain `tiles` and `specials` with 23 rows of 70 comma-separated [numeric IDs](#map-tiles). Preserve line breaks. The loader checks dimensions, IDs, stairs between floors, an open entrance and a path to an exit. Passable map edges count as exits.

## Founder stories

Try [The Bike Shop](bike_shop.xml). It adds a sixth answer to the career question and a new question about a van or tailoring supplies. Look in [origins.xml](../assets/xml/origins.xml) for all ten original questions and the effects of their answers.

The `origins` table matches each `question` by `idname` and its `answer` children by `id`. A text-only patch keeps the original effects. Providing effects replaces that answer's effects. To replace a whole question, use `mode="replace"`. To skip a question or answer, set `enabled="false"` on it. New IDs append to the list. Each enabled question needs one to six answers. Use up to 76 characters for the prompt, answer text and summary.

| Effect | What it does |
| --- | --- |
| `birth` | Set a calendar date with `year`, `month` and `day` |
| `skill`, `attribute` | Change the named stat with a signed `by` amount |
| `career` | Set the founder's creature `type` |
| `clothing`, `weapon` | Equip a `type` with optional `armor` or `magazines` |
| `vehicle`, `supply` | Give a car with optional `heat` or a safehouse item with optional `quantity` |
| `savings`, `cash`, `juice` | Set a cash floor, add cash or set juice. Use `value` or reference a numeric `rule`. |
| `map` | Reveal a zero-based district number with an optional site type to exclude |
| `contact` | Place a sleeper of the given `type` at a `workplace` |
| `recruits` | Add allies after all questions. The starting squad has room for five companions. |

With **N → Q** or **O → G → Q**, choose any answers you want to apply automatically. Questions left open use the ordinary choice or random mode. A preset can store `"answers": {"birthday": "c", "career": "d"}` to start with birthday savings and the manifesto.

## New-game rules and scenarios in XML

[gameplay.xml](../assets/xml/gameplay.xml) gives the numeric defaults for new games. Supply just the keys you want to change from the [rule reference](RULES.md). [scenarios.xml](../assets/xml/scenarios.xml) adds editable starting points under **N → D**. The special `default` scenario opens automatically unless you saved personal settings for the enabled mod list.

```xml
<mod id="evening-classes" name="Evening Classes">
  <gameplay>
    <rule idname="classFee" value="10"/>
  </gameplay>
  <scenarios>
    <scenario idname="default" vehicle="VAN" maps="district">
      <rule idname="startingCash" value="525"/>
    </scenario>
    <scenario idname="volunteer" name="Volunteer tutor"
              description="Teach in New York and start with a small emergency fund."
              city="NYC" base="warehouse" upgrades="generator cameras">
      <rule idname="startingCash" value="250"/>
      <law idname="healthcare" value="liberal"/>
      <opinion idname="healthcare" value="60"/>
      <skill idname="teaching" value="6"/>
      <supply idname="CLOTHING_CLOTHES" value="3"/>
      <answer idname="birth" value="a"/>
    </scenario>
  </scenarios>
</mod>
```

Each scenario starts from `gameplay` and adds its own fields. In this example both starts get cheaper classes. Only the default gets a van. Later files merge a scenario by ID, matching its entries by tag and `idname`. Set `mode="replace"` to discard the previous scenario definition. The field names, limits and IDs follow the [preset reference](#share-a-preset).

## Classes and recruitment

[courses.xml](../assets/xml/courses.xml) contains the ordered subjects for `takeClass`, `teachLiberalArts`, `teachCovert` and `teachFighting`. Add or edit a subject by skill ID. Use `mode="replace"` on a course to supply its entire list. Each course needs at least one subject. For a paid class, optional `text` replaces the skill description in the menu and can use up to 45 characters.

```xml
<courses>
  <course idname="takeClass">
    <skill idname="stealth" text="Move quietly and avoid attention."/>
  </course>
  <course idname="teachCovert" mode="replace">
    <skill idname="stealth"/>
    <skill idname="disguise"/>
  </course>
</courses>
```

Use **N → 3** for [skill growth](#skill-growth). The `[training]` section of `gameplay.ini` sets teaching costs, workload, practice and class XP, and the class level limit. Students with a saved assignment to a discontinued class stop taking it without paying. The `[people]` and `[outreach]` sections cover recruitment requirements and searches.

On a creature type, `<recruit_activity_difficulty>3</recruit_activity_difficulty>` makes that profession a recruitment target. Use 1 for the easiest search, 9 for the hardest or 0 to remove it from the list. [Street Music](street_music.xml) demonstrates this with a recruitable busker and new Street Smarts classes.

## Fundraising and daily life

[fundraising.xml](../assets/xml/fundraising.xml) configures six jobs. The job preview, automatic selection, skill training and payout all use the same skills. Repeat a skill to weight it more and train it more often. Each job allows up to four distinct skills and eight entries in total. The following example makes live music pay 25% more, gives Music twice the weight of Street Smarts and removes the penalty for performing without an instrument.

```xml
<fundraising>
  <activity idname="sellMusic" skills="music music streetSmarts"
            pay="125" noInstrument="100"/>
</fundraising>
```

- `pay`, `noInstrument`, `mood` and `drugLaw` use percentages. A value of 100 leaves the amount unchanged. The five `mood` rates run from low to high public mood. `thresholds` defaults to `10 35 65 90`. Crossing above each number moves to the next rate. The five `drugLaw` rates run from arch-conservative to elite liberal.
- `professional="true"` multiplies earnings by one plus the professionalism of the worker's clothes. `influence` selects a skill for background influence. Use `none` to turn the check off.
- **F** sets individual activity rates, training and risk, including patrols, mural work, aging, regrouping and the difficulty of treating wounds. Individual clothing, art and music rates multiply the shared arts rate in **6**. For a setting labeled “one in”, 1 means every time. A permitted 0 turns off the check. **7** controls the monthly rent day.

## Pursuits, driving and crashes

Use `[pursuits]` and `[collisions]` in `gameplay.ini` to change the number of pursuers, road hazards, handling, evasive driving, injury chances and foot pursuit. Driving and chase balance is saved with each campaign.

[pursuits.xml](../assets/xml/pursuits.xml) controls what arrives. `default` handles activities and sites with no specific entry. `ccs` is an interception in a city with an active enemy base. Any site ID can have its own entry. The example below sends private security in one or two vans after a bank visit.

```xml
<pursuits>
  <pursuit idname="bank" type="CREATURE_SECURITYGUARD" vehicles="VAN"
           min="2" max="6" divisor="4" fleet="1 1 1-2 2" riders="3" surrender="true"/>
</pursuits>
```

- `type` is a creature ID. The optional `deathSquads` and `gangUnits` substitutions apply in that order if active. `vehicles` lists one or more vehicle IDs separated by spaces. The pursuit uses one model chosen from the list. If omitted, `surrender` defaults to false.
- The group starts at `min` plus a random number from zero through crime severity divided by `divisor`, rounded down. The result is capped at `max` and then adjusted by the campaign setting. A pursuit has 1–10 members, up to 12 for a CCS interception.
- The first `fleet` slot gives the car count for one pursuer, the second for two, and so on. The last slot repeats for larger groups. Use a single number or a range. There must be a driver for each car, and at most four cars. Omitted fleets use the default entry's list. `riders` is the preferred passenger count per car, excluding the driver. Spare passengers share the available cars.

## Safes, armories and checkpoints

[site_rewards.xml](../assets/xml/site_rewards.xml) controls named safes and the armory. Each `cache` has independent `find` rolls in order. A cache or security post replaces its row unless you specify `mode="merge"` to append entries. For example, add a one-in-four chance of a stack of three records to the corporate safe.

```xml
<siteRewards>
  <cache idname="corporateSafe" mode="merge">
    <find item="LOOT_CORPFILES" quantity="3" oneIn="4" message="A hidden compartment holds three more files."/>
  </cache>
</siteRewards>
```

- A find has a required `message` and an optional `second` line. Use an `item` ID, `cash` amount, or just a message. The latter counts as a find. `lots` multiplies cash by a random integer from one to the given number. Use `quantity` for one stack and `loaded="false"` for unloaded weapons. For spare ammunition, `magazines` scales with the weapon’s capacity and `ammo` adds individual rounds. Each accepts 0–9999.
- Set `min` to repeat the drop. When `max` exceeds it, `repeatOneIn` can stop the run early. Use `site` or `except` to restrict the drop by site ID. The two campaign flags for one-time trophies are `once="deagle"` and `once="m249"`. The latter now grants the M250 in the original game data. Reuse a flag only when you want to share that reward slot.
- A cache's `juice` and `cap` set the squad reward. Its `crime` is the local pursuit score. Use `[objectives]` in `gameplay.ini` to scale these gains and control the vault, equipment damage and detainee releases. The original safe alarms, legal charges and news events still apply.
- [security_posts.xml](../assets/xml/security_posts.xml) controls checkpoint staff. A post uses a site ID or `default`. The two reinforcement groups `armory` and `trap` handle an armory with loot and an empty one. Add a site suffix to specialize either. Each `guard` names a creature `type`, with optional `min`, `max` and one `when` filter (`ccs`, `lcs`, `security`, `!security`, `gangUnits`, `deathSquads`). Use at most ten guards in a post.

## Nursing home visits

[patient_visits.xml](../assets/xml/patient_visits.xml) contains each encounter and its skill check. [residents.xml](../assets/xml/residents.xml) assigns weighted encounters to each personality. The room determines the personality. Each visit uses its current weights. This example adds a music interaction and makes it more common for lonely residents.

```xml
<mod id="music-visit">
  <patientVisits>
    <visit idname="singAlong" skill="music" difficulty="7" juice="8"
           description="%FIRST% asks about the old piano."
           success="%HELPER% joins %FIRST% in a sing-along."
           failure="The piano is out of tune."/>
  </patientVisits>
  <residents>
    <personality idname="lonely"><case idname="singAlong" weight="8"/></personality>
  </residents>
</mod>
```

Use `%FIRSTLAST%`, `%FIRST%`, `%HE%`, `%HIS%`, `%HIM%` or `%HELPER%` in visit text. Each line has room for 78 characters after names are filled in. A personality's `defaultWeight` applies to every visit without an explicit case. Weight zero removes a visit. Leave at least one choice. **F → Juries, care and claims** sets experience and opinion changes.

## Charges, trials and prison

Use **N → 4** to adjust charge heat, prison time and capital sentencing. The `[sentencing]`, `[courts]`, `[defense]` and `[prisons]` sections in `gameplay.ini` cover face coverings, charge caps, public opinion, defense skill weights, leniency, prison events, escape chances and death row timing. Existing sentences still follow the game's commutation rules.

[crimes.xml](../assets/xml/crimes.xml) sets names, heat and penalties by offense. Use existing IDs so saves can continue tracking the same charges. This file raises the maximum sentence for theft to eight months and changes penalties for drug distribution only under a moderate drug law.

```xml
<crimes>
  <crime idname="theft" heat="2" months="1" roll="8"/>
  <crime idname="drugDistribution">
    <at idname="drugs.moderate" heat="0" months="1" roll="0"/>
  </crime>
</crimes>
```

- `wanted` is the record label, `charge` the phrase used by the judge. `heat` also affects the minimum heat from a record and the strength of the case. A positive `token` is a unique position in the pool of minor charges used when an arrest has no charge. Leave at least one.
- `months` is the fixed part of the sentence. `roll` adds a random number from 0 to one less than the specified value. Zero gives no extra time. Roll once and multiply by the number of counts up to the cap. A zero-month charge with no extra time can still generate heat.
- `life` gives the number of life terms per count. If positive, choose at most one condition. `timeOneIn="2"` gives a one-in-two chance of months instead. `lifeRoll="4"` gives life if a 0–3 roll is at most the count. `stackOnly="true"` adds life terms only when a previous charge in this verdict already imposed life. This preserves the stock treatment of treason, which alone carries no fixed term. `capital="true"` makes a charge eligible for a death sentence where legal. Under the harshest law every charge is eligible.
- Use `at` for exceptions keyed by `law.level`, using one law per crime. Unspecified attributes inherit from the base crime. A patch merges fields, including matching exceptions, unless `mode="replace"` is set on the crime. Replacing a crime requires both names, heat and months. The original XML order controls sentencing rolls.

## Advanced settings

Open `gameplay.ini` in a text editor. With the local or portable launcher, use the file beside **Play New Age.cmd**. For a self-hosted web build, edit the file in the deployed web root (usually `build/web/`). A native desktop build checks beside the executable and then in its working directory. The source template is `web/gameplay.ini`.

1. Find the setting in its section. The comments give its effect, range and standard value.
2. Remove the leading `;` from the assignment and change the number. For example, these two edits give the gang leader two recruits and reduce the daily cost of classes to 10.

```ini
[start]
gangSize = 2

[training]
classFee = 10
```

3. Save as UTF-8. Return to the title and reopen **N** or **O → G**. The bottom of the screen shows how many overrides are active. No rebuild or browser refresh is needed. Offline play uses the last copy retrieved by the game.
4. To undo an edit, put `;` back in front of that line. A missing file or one with every assignment commented out leaves the selected preset intact.

Use whole numbers. Keep the section headers, write each key once and use `;` or `#` for comments. Key and section names ignore case. An invalid entry skips the entire file and displays the offending line number. The [rule reference](RULES.md) lists which settings belong to the menu.

Active settings apply to **all new campaigns** on this installation, including imported presets, scenarios and XML defaults. Resetting the menu keeps file overrides. **O → G** saves the underlying choices separately so you can switch overrides off later. **E** exports the effective values, including active overrides. Continuing a saved game keeps the rules saved with that campaign.

### Skill growth

Open **N → 3** for Growth and economy, or **O → G → 3** to edit defaults for future campaigns. Select **G** or **H** to open its settings page. Press **Space** or click the switch, then press **Enter** to apply or **Esc** to cancel. Both switches start **Off** and work independently. Existing saves keep their campaign rules.

- **G — Attribute-based skill XP** uses the skill's current governing attribute, including the effects of Juice, age, injuries and blood loss. Multiply each XP award by that score and divide by 6. Drop fractions, then apply **A — Skill experience**. Each step gives at least 1 XP for a positive award. For example, at the standard rate, 10 base Firearms XP gives 20 XP at Agility 12. If blood loss lowers Agility to 6, the next identical award gives 10 XP. Recovery raises the rate again.
- **H — Instant raid level-ups** lets the active squad spend XP immediately on site and during the escape. Each level counts on the next roll. A single award can buy several levels, and the remainder carries over until the skill reaches its governing attribute cap. With standard costs, 225 XP from level zero gives two levels and 15 XP toward the third. With this switch off, the same award banks 150 XP for later. Training at base and enemy progression keep their usual timing.

For XML or JSON presets, use `attributeSkillXp` and `raidSkillUps`. Set either to `1` for on or `0` for off.

### Natural attacks

In [variants.xml](../assets/xml/variants.xml), set `naturalWeapon` on a body to a weapon ID from [weapons.xml](../assets/xml/weapons.xml). Use one ID per body type. Animal recruits and opponents use this mapping on creation and load. Natural weapons must work without ammunition and cannot be thrown. An animal can wear armor and counter with an available melee attack.

| Body | Weapon | Damage | Attacks | Successive penalty | Accuracy |
| --- | --- | ---: | ---: | ---: | ---: |
| dog | Savage Bite | 35 | 2 | 4 | +2 |
| monster | Mutated Fangs | 50 | 3 | 4 | +0 |
| warpedBear | Rending Claws | 65 | 3 | 5 | +0 |
| purpleGorilla | Crushing Fists | 55 | 3 | 3 | +0 |
| pinkElephant | Trample | 100 | 2 | 6 | -2 |
| madCow | Horn Gore | 80 | 2 | 4 | +0 |
| sixLeggedPig | Frenzied Mauling | 35 | 5 | 3 | +0 |
| giantMosquito | Proboscis | 60 | 2 | 3 | +2 |
| flamingRabbit | Fire Breath | 150 | 2 | 4 | +0 |

Fire Breath is ranged with a 10% ignition chance per action. A forced melee attack uses a single 30-damage bite instead.

Optional integer percentages on each physical `<attack>` range from 0 to 100 and default to 0.

* `stun_chance` gives each damaging hit a chance to stun for one round. Repeated hits do not stack or shorten an existing stun.
* `armor_penetration` bypasses a percentage of combined natural and worn armor for this hit. Armor wear is calculated independently.
* `blood_drain_percent` restores a percentage of immediate blood loss, rounded down, up to maximum blood. Overkill, tanks, corpses and subsequent bleeding give no credit. Wounds remain.

### Animal starting skills

Creatures marked as animals roll only the skills listed in their `<skills>` block in [creatures.xml](../assets/xml/creatures.xml). Each roll is limited by its governing attribute. Unlisted skills start at zero. Animals skip the age-based random skill pool. This applies to every faction and only runs at creation.

### Juice and ranks

Open **N → 5** to edit Juice and combat rewards for a new campaign. Use **O → G → 5** to save defaults for future games. The ten controls cover gains, losses, attribute bonuses and penalties, recruitment slots, and five combat rewards.

Set **Juice gain** to 200% to turn a 10-point award into 20 before caps. The standard 20% recruiter share passes 4 points up the chain, then 1. Each step rounds to the nearest whole point, with halves rounded away from zero. The gain multiplier applies once. Initial Juice, explicit origin assignments and alignment resets bypass award scaling.

At a rank with a 20% attribute bonus, setting **Juice attribute bonuses** to 150% gives a 30% bonus. Setting it to 0 removes the bonus. Penalties have a separate control. These settings affect allies and opponents alike. Liberal Wisdom and conservative Heart keep their usual exemptions.

Rank thresholds come directly from the [rank table](../assets/xml/juice_ranks.xml). The retired rank percentage no longer applies. If you adjusted settings that moved from `gameplay.ini` to category 5, enter them in **O → G → 5**. The remaining advanced [Juice settings](RULES.md#juice-and-ranks) still use the `[juice]` section.

## Make a campaign

Press **N** at the title screen. **A**, **B** and **C** cycle the original climate, rival and initiative choices. **Enter** continues straight to character creation.

| Key | What you can change | Key | What you can change |
| --- | --- | --- | --- |
| 1 | Cash, debt, rations, recognition and approval | 2 | All six founder attributes |
| 3 | [Skill growth](#skill-growth), recruitment, healing, prices, rent and medical bills | 4 | Stealth, disguises, heat, prison time and capital sentencing |
| 5 | Juice gains, losses, attributes, recruitment and combat rewards | | |
| D | Choose an editable scenario | R | Reset the draft |
| I | Import a preset | E | Export a preset |
| L | Starting laws | P | Initial support for each issue |
| S | Founder skills | G | Gear at the first safehouse |
| Q | Childhood answers | W | Home, maps, transport and upgrades |

**T** finds a menu rule by name, help text, group or ID. Type several words to narrow the results, then click a result or press **Enter** and choose its letter. **V** lists menu rules that differ from standard. In the finder **Tab** switches between changes and all matching rules. The first three options cycle their values. **Esc** returns to setup.

Select a row by letter or click. **[** and **]** change pages. Type a number, use **+** and **−** for single steps, or press **Left** and **Right** for steps of ten. **R** restores a value. **Enter** applies it and **Esc** cancels. In a list, **Enter** goes back. Green values and counts mark changes from the standard game. Starting laws cycle through five levels and back to the selected climate.

- To keep a setup for future games, press **O → G** at the title, make your changes and press **Enter** to save. Defaults belong to this browser profile, game address and ordered list of enabled mod IDs. A content-only mod with no set of saved preferences can reuse your unmodded defaults.
- **D** selects a scenario and **Y** confirms it. Choosing **Current XML defaults** loads the initial values from the enabled files even if you have saved other preferences.
- **N** starts with those defaults. Changes there affect only the campaign you start. **Esc** cancels setup. **R**, then **Y** resets the whole draft to standard values.
- **E** exports the current setup as JSON. **I** opens a preset. After validation, **Y** replaces your draft, including any selections you already made.
- A saved campaign keeps its own numeric rules. Starting choices become part of the world, people and inventory. Older saves use standard rules even if you have changed the defaults. Older builds may discard custom rules when they save a campaign again.

## Share a preset

Save the following as `head_start.json` and use **N → I** to try it. Head Start gives you $1,500, supplies, higher Heart, a faster learning rate and a different healthcare law.

```json
{
  "format": 1,
  "rules": {
    "startingCash": 1500,
    "startingRations": 35,
    "startingDiesel": 9,
    "startingFame": 12,
    "founderHeart": 12,
    "gangSize": 2,
    "skillXpPercent": 150,
    "classFee": 10
  },
  "laws": { "healthcare": "liberal" },
  "opinion": { "healthcare": 73 },
  "skills": { "throwing": 4 },
  "supplies": { "CLOTHING_CLOTHES": 3 }
}
```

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
| `laws` | [Law IDs](#laws) mapped to `archConservative`, `conservative`, `moderate`, `liberal` or `eliteLiberal` |
| `opinion` | [Issue IDs](#issues) from `View.issues` mapped to 0–100 |
| `skills` | [Skill IDs](#skills) mapped to 0–20 before origin bonuses |
| `supplies` | [Item IDs](../assets/xml/) mapped to quantities of 1–99. Add ammunition separately. Omit money and placeholder items. |
| `answers` | [Origin question IDs](../assets/xml/origins.xml) mapped to enabled answer IDs |
| `city` and `base` | A city code and an available starting site type. Omit for the first available. **E** during creation can still change city. |
| `maps` | `normal`, `district`, `city` or `world`. Adds to any maps from XML and origin choices. |
| `vehicle` | [Vehicle ID](../assets/xml/vehicles.xml) for an extra vehicle at the first base |
| `upgrades` | A list of [upgrade IDs](#safehouse-upgrades) installed free at the first base, even at a camp. Choose at most one of `aaGun` and `solarPanels`. |

The optional maps apply once. Specified laws and issue support override the chosen starting climate. The birthday savings choice gives at least the configured amount and never takes away starting cash. The gang origin brings up to five members alongside the founder. Modded prices can make buying and reselling profitable.

## Change the shared game data

Use **M** to load overrides at runtime. The files below contain the shipped defaults. Changes to base prices apply before campaign multipliers. Existing leases and accrued medical bills keep their stored amounts.

| File | How it works |
| --- | --- |
| [economy.xml](../assets/xml/economy.xml) | Ten upgrades, three lease types, fuel, medical treatment and masks. Set a base `value` and optionally a `law` with price overrides for its alignment levels. Omitted levels use the base. Prices range from 0 to 999999, except leases from 2 to 199999. |
| [juice_ranks.xml](../assets/xml/juice_ranks.xml) | Set rank thresholds, recruitment slots, attribute multipliers and titles by alignment. Keep all ten rows in order. Levels −2, 1 and 7 must begin at −50, 0 and 1000 juice. |
| [site_news.xml](../assets/xml/site_news.xml) | Each row replaces one [site type](../assets/xml/sites.xml). Use `focus` for the headline, space-separated `issues` for opinion effects and `censorshipIssues` for extra effects under strict censorship. Set `priority` or the more specific `actionPriority` to 0–1000 percent. A row with only an ID clears that site's special coverage. |
| [news_weights.xml](../assets/xml/news_weights.xml) | Set `points` from 0 to 20000 per [action](../assets/xml/news_weights.xml) before location and fame modifiers. Optional `limit` from 1 to 20000 caps repeat scoring. Zero points leaves other consequences intact. |

For example, replace the generator's existing row in `economy.xml` with this one to lower its price when pollution laws reach the most liberal level.

```xml
<price idname="generator" value="3000" law="pollution" eliteLiberal="1250"/>
```

These four bundled files have independent fallbacks at startup. A bad rank table falls back as a whole. For runtime mods, failed validation leaves the previous library active. Look for an error message, correct the source and reimport it.

## ID reference

IDs are case-sensitive. Use the `idname` in [sites.xml](../assets/xml/sites.xml) for locations, [creatures.xml](../assets/xml/creatures.xml) for encounter types and [crimes.xml](../assets/xml/crimes.xml) for offenses. Find equipment IDs in [weapons](../assets/xml/weapons.xml), [ammo](../assets/xml/ammo.xml), [clothing](../assets/xml/clothing.xml), [loot](../assets/xml/loot.xml) and [flags](../assets/xml/flags.xml). Custom IDs can come from any enabled file.

### Laws

The levels in order are `archConservative`, `conservative`, `moderate`, `liberal` and `eliteLiberal`.

`abortion`, `animalRights`, `civilRights`, `corporate`, `deathPenalty`, `drugs`, `elections`, `flagBurning`, `freeSpeech`, `genderEquality`, `gunControl`, `healthcare`, `housing`, `immigration`, `labor`, `lgbtRights`, `military`, `nuclearPower`, `policeReform`, `pollution`, `prisons`, `privacy`, `retirement`, `taxes`, `torture`

### Issues

`amRadio`, `animalResearch`, `cableNews`, `ceoSalary`, `civilRights`, `corporateCulture`, `deathPenalty`, `drugs`, `freeSpeech`, `genetics`, `gunControl`, `healthcare`, `housing`, `immigration`, `intelligence`, `justices`, `lgbtRights`, `military`, `nuclearPower`, `policeBehavior`, `pollution`, `prisons`, `retirement`, `sweatshops`, `taxes`, `torture`, `womensRights`

### Skills

`art`, `business`, `computers`, `disguise`, `dodge`, `driving`, `firearms`, `firstAid`, `heavyWeapons`, `law`, `martialArts`, `music`, `persuasion`, `psychology`, `religion`, `science`, `security`, `seduction`, `stealth`, `streetSmarts`, `tailoring`, `teaching`, `throwing`, `writing`

### Safehouse upgrades

`aaGun`, `bollards`, `boobyTraps`, `businessFront`, `cameras`, `fortify`, `generator`, `hackerDen`, `solarPanels`, `videoRoom`

### Body types

`dog`, `flamingRabbit`, `giantMosquito`, `madCow`, `monster`, `pinkElephant`, `purpleGorilla`, `sixLeggedPig`, `tank`, `warpedBear`

### Map tiles

| ID | Meaning | ID | Meaning |
| --- | --- | --- | --- |
| 0 or 1 | Floor | 6 | Locked door |
| 2 | Wall | 7 | Restricted floor |
| 3 | Exit | 8 | Chain-link fence |
| 4 | Grass | 9 | Locked door with alarm |
| 5 | Door | 10 | Metal wall |
| | | 11 | Locked metal door |

### Map specials

| ID | Special | ID | Special | ID | Special |
| --- | --- | --- | --- | --- | --- |
| 0 | `none` | 15 | `ceoOffice` | 30 | `signTwo` |
| 1 | `cagedRabbits` | 16 | `corporateFiles` | 31 | `signThree` |
| 2 | `cagedMonsters` | 17 | `radioBroadcastStudio` | 32 | `securityCheckpoint` |
| 3 | `policeStationLockup` | 18 | `cableBroadcastStudio` | 33 | `securityMetalDetectors` |
| 4 | `courthouseLockup` | 19 | `apartmentLandlord` | 34 | `securitySecondVisit` |
| 5 | `courthouseJuryRoom` | 20 | `signOne` | 35 | `bankVault` |
| 6 | `prisonControl` | 21 | `table` | 36 | `bankTeller` |
| 7 | `prisonControlLow` | 22 | `computer` | 37 | `bankMoney` |
| 8 | `prisonControlMedium` | 23 | `parkBench` | 38 | `ccsBoss` |
| 9 | `prisonControlHigh` | 24 | `stairsUp` | 39 | `ovalOfficeNW` |
| 10 | `intelSupercomputer` | 25 | `stairsDown` | 40 | `ovalOfficeNE` |
| 11 | `sweatshopEquipment` | 26 | `clubBouncer` | 41 | `ovalOfficeSW` |
| 12 | `polluterEquipment` | 27 | `clubBouncerSecondVisit` | 42 | `ovalOfficeSE` |
| 13 | `nuclearControlRoom` | 28 | `armory` |  |  |
| 14 | `ceoSafe` | 29 | `displayCase` |  |  |

## Working on the game source

The project README includes the build instructions. After changing the save model run `dart run build_runner build`. After editing `lib/gamestate/game_rules.dart` or `lib/gamestate/gameplay_ini.dart`, run `dart run tool/write_rule_reference.dart --ini` to refresh the reference and overwrite the source template. Include `--xml` to regenerate `assets/xml/gameplay.xml`. Run `flutter test` with the original XML to check that the shipped data still matches the built-in defaults. Tests that assert the stock balance can fail intentionally with customized XML.
