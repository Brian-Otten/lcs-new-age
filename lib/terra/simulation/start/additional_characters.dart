// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension StartAdditionalCharactersRules on TerraSimulation {
  Future<int> mtAddCharacterThread(
    Creature? contact,
    String name,
    int thread,
  ) async {
    final subject = Creature(this);
    if (name.compareTo("Second") == 0) {
      await makeCreature(subject, CREATURE_COLLEGESTUDENT);
      if (contact!.genderConservative == GENDER_FEMALE) {
        subject.genderConservative = subject.genderLiberal = GENDER_MALE;
      } else {
        subject.genderConservative = subject.genderLiberal = GENDER_FEMALE;
      }
      subject.align = ALIGN_LIBERAL;
      final newweapon = Weapon(
        this,
        weaponTypes[weaponTypeIndex("WEAPON_SEMIPISTOL_9MM")],
        1,
      );
      final newclip = Clip(this, clipTypes[clipTypeIndex("CLIP_9")], 4);
      subject.giveWeapon(newweapon, null);
      subject.takeClips(newclip, 4);
      subject.location = subject.base = findSiteIndexInCity(
        SITE_RESIDENTIAL_APARTMENT,
        SITE_CITY_SEATTLE,
      );
      locations[subject.location].renting = 200;
      ledger.addFunds(200 + 400, INCOME_DONATIONS);
      subject.hireId = contact.id;
      subject.flag |= CREATUREFLAG_LOVESLAVE;
      pool.add(subject);
      subject.nameCreature();
    } else if (name.compareTo("Test Super") == 0) {
      await makeCreature(subject, CREATURE_SUPERHERO);
      subject.align = ALIGN_LIBERAL;
      subject.location = subject.base = contact!.location;
      subject.hireId = contact.id;
      pool.add(subject);
      subject.nameCreature();
    } else if (name.compareTo("Test Assassin") == 0) {
      await makeCreature(subject, CREATURE_AGENCYASSASSIN);
      subject.align = ALIGN_LIBERAL;
      subject.location = subject.base = contact!.location;
      subject.hireId = contact.id;
      pool.add(subject);
      subject.nameCreature();
    } else if (name.compareTo("Make Director") == 0) {
      await makeCreature(subject, CREATURE_DIRECTOR);
      subject.align = ALIGN_LIBERAL;
      for (int l = 0; l.toUnsigned(32) < locations.length; l++) {
        if (locations[l].type == SITE_MEDIA_MOVIES) {
          subject.location = subject.base = l;
          break;
        }
      }
      subject.flag |= CREATUREFLAG_SLEEPER;
      subject.flag |= CREATUREFLAG_BRAINWASHED;
      subject.hireId = contact!.id;
      pool.add(subject);
      subject.nameCreature();
      subject.infiltration = float32(0.00999999977 * thread.toDouble());
    } else if (name.compareTo("Make Star") == 0) {
      await makeCreature(subject, CREATURE_ACTOR);
      subject.align = ALIGN_LIBERAL;
      for (int l = 0; l.toUnsigned(32) < locations.length; l++) {
        if (locations[l].type == SITE_MEDIA_MOVIES) {
          subject.location = subject.base = l;
          break;
        }
      }
      subject.flag |= CREATUREFLAG_SLEEPER;
      subject.flag |= CREATUREFLAG_BRAINWASHED;
      subject.hireId = contact!.id;
      pool.add(subject);
      subject.nameCreature();
      subject.infiltration = float32(0.00999999977 * thread.toDouble());
    } else if (name.compareTo("Make Mary Sue") == 0) {
      await makeCreature(subject, CREATURE_AGENT);
      subject.align = ALIGN_LIBERAL;
      subject.location = subject.base = contact!.location;
      subject.hireId = contact.id;
      subject.juice = 1000;
      pool.add(subject);
      subject.nameCreature();
      for (int i = 0; i < ATTNUM; i++) {
        subject.setAttribute(i, 10);
      }
      for (int i = 0; i < SKILLNUM; i++) {
        subject.setSkill(i, 20);
      }
      subject.genderLiberal = subject.genderConservative = GENDER_MALE;
      subject.name.setText("Mary Sue");
      subject.properName.setText("Mary Sue");
    } else if (name.compareTo("Test TV Leader") == 0) {
      await makeCreature(subject, CREATURE_TERRAVITAE_LEADER);
      subject.align = ALIGN_LIBERAL;
      subject.location = subject.base = contact!.location;
      subject.hireId = contact.id;
      pool.add(subject);
      subject.nameCreature();
    } else {
      erase();
      addText(name);
      addText(" not found!");
      await readKey();
    }
    return subject.id;
  }

  Future<int> coHMakeCharacterStats(
    Creature? subject,
    String origin,
    String archetype,
    String primaryPowerset,
    String secondaryPowerset,
    String alignment,
  ) async {
    final skilllist = List<int>.filled(34, 0);
    final typeskills = List<int>.filled(34, 0);
    final attributelist = List<int>.filled(7, 0);
    final scorelist = List<int>.filled(34, 0);
    int i = 0;
    int j = 0;
    int jmax = 0;
    int score = 0;
    final currentPowerset = FixedText(200);
    for (i = 0; i < SKILLNUM; i++) {
      skilllist[i] = 0;
      typeskills[i] = 0;
    }
    for (i = 0; i < ATTNUM; i++) {
      attributelist[i] = 0;
    }
    if (origin.contains("Magic")) {
      skilllist[SKILL_MUSIC] = 4;
      skilllist[SKILL_RELIGION] = 4;
    }
    if (origin.contains("Mutant")) {
      skilllist[SKILL_DISGUISE] = 4;
      skilllist[SKILL_SCIENCE] = 4;
    }
    if (origin.contains("Natural")) {
      skilllist[SKILL_STEALTH] = 4;
      skilllist[SKILL_STREETSENSE] = 4;
    }
    if (origin.contains("Science")) {
      skilllist[SKILL_COMPUTERS] = 4;
      skilllist[SKILL_SCIENCE] = 4;
    }
    if (origin.contains("Technology")) {
      skilllist[SKILL_COMPUTERS] = 4;
      skilllist[SKILL_SECURITY] = 4;
    }
    if (archetype.contains("Blaster")) {
      attributelist[ATTRIBUTE_AGILITY] = 7;
      attributelist[ATTRIBUTE_STRENGTH] = 7;
    }
    if (archetype.contains("Brute")) {
      attributelist[ATTRIBUTE_HEALTH] = 5;
      attributelist[ATTRIBUTE_STRENGTH] = 6;
      attributelist[ATTRIBUTE_CHARISMA] = 2;
    }
    if (archetype.contains("Controller")) {
      attributelist[ATTRIBUTE_CHARISMA] = 7;
      attributelist[ATTRIBUTE_INTELLIGENCE] = 4;
    }
    if (archetype.contains("Corruptor")) {
      attributelist[ATTRIBUTE_AGILITY] = 4;
      attributelist[ATTRIBUTE_INTELLIGENCE] = 5;
    }
    if (archetype.contains("Defender")) {
      attributelist[ATTRIBUTE_AGILITY] = 3;
      attributelist[ATTRIBUTE_INTELLIGENCE] = 7;
    }
    if (archetype.contains("Dominator")) {
      attributelist[ATTRIBUTE_AGILITY] = 3;
      attributelist[ATTRIBUTE_STRENGTH] = 3;
      attributelist[ATTRIBUTE_CHARISMA] = 7;
    }
    if (archetype.contains("Mastermind")) {
      attributelist[ATTRIBUTE_HEALTH] = 5;
      attributelist[ATTRIBUTE_INTELLIGENCE] = 5;
      attributelist[ATTRIBUTE_CHARISMA] = 7;
    }
    if (archetype.contains("Scrapper")) {
      attributelist[ATTRIBUTE_HEALTH] = 4;
      attributelist[ATTRIBUTE_STRENGTH] = 7;
    }
    if (archetype.contains("Stalker")) {
      attributelist[ATTRIBUTE_HEALTH] = 4;
      attributelist[ATTRIBUTE_STRENGTH] = 7;
    }
    if (archetype.contains("Tanker")) {
      attributelist[ATTRIBUTE_HEALTH] = 7;
      attributelist[ATTRIBUTE_STRENGTH] = 4;
      attributelist[ATTRIBUTE_CHARISMA] = 2;
    }
    // Will need a separate for loop if ever include powers that are attribute-driven instead of skill-driven
    i = 0;
    j = 0;
    for (; i < 2; i++) {
      currentPowerset.setText("");
      if (i == 0) {
        currentPowerset.append(primaryPowerset);
      } else {
        currentPowerset.append(secondaryPowerset);
      }
      if (currentPowerset.toString().compareTo("Beast Mastery") == 0) {
        scorelist[0] = SKILL_SCIENCE;
        scorelist[1] = SKILL_PERSUASION;
        jmax = 2;
      } else if (currentPowerset.toString().compareTo("Dark Armor") == 0) {
        scorelist[0] = SKILL_DODGE;
        scorelist[1] = SKILL_STEALTH;
        jmax = 2;
      } else if (currentPowerset.toString().compareTo("Dual Blades") == 0) {
        scorelist[0] = SKILL_SWORD;
        jmax = 1;
      } else if (currentPowerset.toString().compareTo("Electrical Blast") ==
          0) {
        scorelist[0] = SKILL_POWERS;
        jmax = 1;
      } else if (currentPowerset.toString().compareTo("Fire Manipulation") ==
          0) {
        scorelist[0] = SKILL_HEAVYWEAPONS;
        scorelist[0] = SKILL_POWERS;
        jmax = 2;
      } else if (currentPowerset.toString().compareTo("Traps") == 0) {
        scorelist[0] = SKILL_SECURITY;
        scorelist[1] = SKILL_STREETSENSE;
        jmax = 2;
      } else {
        jmax = 0;
      }
      for (j = 0; j < jmax; j++) {
        if (jmax == 0) {
          score = 4 + 2 * (i == 0 ? 1 : 0);
        } else {
          score = 4 + 2 * (i == 0 ? 1 : 0) - jmax;
        }
        if (skilllist[scorelist[j]] == 0) {
          skilllist[scorelist[j]] = score;
        } else if (skilllist[scorelist[j]] < score - 2) {
          skilllist[scorelist[j]] = score;
        } else if (skilllist[scorelist[j]] < score) {
          skilllist[scorelist[j]] = score + 1;
        } else if (skilllist[scorelist[j]] == score) {
          skilllist[scorelist[j]] = score + 2;
        } else if (skilllist[scorelist[j]] <= score + 2) {
          skilllist[scorelist[j]]++;
        } else {
          skilllist[scorelist[j]] += 2;
        }
      }
    }
    if (alignment.contains("Hero")) {
      attributelist[ATTRIBUTE_HEART] = 7 + rng.draw(6);
      attributelist[ATTRIBUTE_WISDOM] = 1;
    }
    if (alignment.contains("Vigilante")) {
      attributelist[ATTRIBUTE_HEART] = 5 + rng.draw(4);
      attributelist[ATTRIBUTE_WISDOM] = 5 + rng.draw(4);
    }
    if (alignment.contains("Villain")) {
      attributelist[ATTRIBUTE_HEART] = 1 + rng.draw(4);
      attributelist[ATTRIBUTE_WISDOM] = 7 + rng.draw(6);
    }
    if (alignment.contains("Rogue")) {
      attributelist[ATTRIBUTE_HEART] = 1 + rng.draw(8);
      attributelist[ATTRIBUTE_WISDOM] = 1 + rng.draw(8);
    }
    // Bring skills together!
    for (i = 0; i < SKILLNUM; i++) {
      skilllist[i] += typeskills[i];
      await mtSetupRequisiteSkill(subject, i, skilllist[i]);
    }
    for (i = 0; i < ATTNUM; i++) {
      mtSetupRequisiteAttribute(subject, i, attributelist[i]);
    }
    return subject!.id;
  }

  Future<int> createSignificantOther(
    Creature? contact,
    int maritalstatus,
    int attractiveness,
  ) async {
    int i = 0;
    int j = 0;
    int creaturetype = 0;
    final subject = Creature(this);
    final firstName = FixedText(100);
    final lastName = FixedText(100);
    switch (contact!.type) {
      case CREATURE_COLLEGESTUDENT:
      case CREATURE_GRADUATESTUDENT:
      default:
        switch (rng.draw(14)) {
          case 0:
            creaturetype = CREATURE_ATHLETE;
          case 1:
            creaturetype = CREATURE_TEACHER;
          case 2:
            creaturetype = CREATURE_YOGAINSTRUCTOR;
          case 3:
            creaturetype = CREATURE_MUSICIAN;
          case 4:
            creaturetype = CREATURE_COLLEGESTUDENT;
          case 5:
            creaturetype = CREATURE_GRADUATESTUDENT;
          case 6:
            creaturetype = CREATURE_CHEERLEADER;
          default:
            creaturetype = contact.type;
        }
    }
    await makeCreature(subject, creaturetype);
    if (contact.genderLiberal == GENDER_MALE) {
      subject.genderConservative = subject.genderLiberal = GENDER_FEMALE;
    } else {
      subject.genderConservative = subject.genderLiberal = GENDER_MALE;
    }
    if (attractiveness == 1) {
      await mtMakeCharacterStats(subject, "", 0, 0, 0, "", 1, "tba", "Consort");
    } else {
      await mtMakeCharacterStats(subject, "", 0, 0, 0, "", 0, "tbd", "Consort");
    }
    subject.align = ALIGN_LIBERAL;
    subject.age = contact.age + rng.draw(contact.age ~/ 5) - contact.age ~/ 10;
    subject.juice += rng.draw(contact.juice);
    for (i = 0; i < ATTNUM; i++) {
      mtSetupRequisiteAttribute(subject, i, contact.getAttribute(i, false) - 4);
    }
    for (i = 0; i < SKILLNUM; i++) {
      await mtSetupRequisiteSkill(subject, i, rng.draw(contact.getSkill(i)));
    }
    if (subject.isArmed() && subject.getSkill(SKILL_PISTOL) > 0) {
      final newweapon = Weapon(
        this,
        weaponTypes[weaponTypeIndex("WEAPON_SEMIPISTOL_9MM")],
        1,
      );
      final newclip = Clip(this, clipTypes[clipTypeIndex("CLIP_9")], 4);
      subject.giveWeapon(newweapon, null);
      subject.takeClips(newclip, 4);
    } else if (subject.isArmed() && subject.getSkill(SKILL_KNIFE) > 0) {
      final newweapon = Weapon(
        this,
        weaponTypes[weaponTypeIndex("WEAPON_DAGGER")],
        1,
      );
      subject.giveWeapon(newweapon, null);
    }
    pool.add(subject);
    subject.location = subject.base = contact.location;
    subject.hireId = contact.id;
    subject.flag |= CREATUREFLAG_LOVESLAVE;
    await uniqueCreatures.initialize();
    subject.nameCreature();
    // 25% chance of having same name as spouse
    if (maritalstatus == 1 && rng.draw(4) > 0) {
      // Get the subject's first name
      for (i = 0; i < 100; i++) {
        firstName[i] = subject.properName[i];
        if (firstName[i] == Key.space) {
          firstName[i + 1] = 0;
          break;
        }
      }
      // Skip the contact's first name
      for (i = 0; i < 100; i++) {
        if (contact.properName[i] == Key.space) {
          i++;
          break;
        }
      }
      // Get the contact's last name
      for (j = 0; i < 100; i++, j++) {
        lastName[j] = contact.properName[i];
        if (contact.properName[i] == 0) {
          break;
        }
      }
      subject.properName.setText(formatText("%s%s", [firstName, lastName]));
    }
    return subject.id;
  }

  Future<Creature?> makeRecruiterCharacter(
    int isfounder,
    int sex,
    int home,
    Creature? contact,
    int type,
    String weapons,
    int upperXPValue,
    int cha,
    int con,
    int intelligence,
    int diplomacy,
    int seduction,
    int psychology,
    int followers,
  ) async {
    final subject = Creature(this);
    int i = 0;
    await makeCreature(subject, type);
    if (sex >= 0) {
      subject.genderConservative = subject.genderLiberal = sex;
    }
    subject.align = contact!.align;
    if (home >= 0) {
      subject.location = subject.base = home;
    }
    if (locations[subject.location].renting == RENTING_NOCONTROL) {
      if (locations[subject.location].type ==
          SITE_RESIDENTIAL_APARTMENT_UPSCALE) {
        locations[subject.location].renting = 500;
        ledger.addFunds(500, INCOME_DONATIONS);
      }
      if (locations[subject.location].type == SITE_RESIDENTIAL_APARTMENT) {
        locations[subject.location].renting = 200;
        ledger.addFunds(500, INCOME_DONATIONS);
      }
      if (locations[subject.location].type == SITE_RESIDENTIAL_TENEMENT) {
        locations[subject.location].renting = 100;
        ledger.addFunds(500, INCOME_DONATIONS);
      } else {
        locations[subject.location].renting = RENTING_PERMANENT;
      }
    }
    subject.juice += upperXPValue;
    if (isfounder == 1) {
      subject.hireId = -1;
    } else {
      subject.hireId = contact.id;
      if (isfounder == -1) {
        subject.flag |= CREATUREFLAG_LOVESLAVE;
      }
    }
    if (diplomacy < 0) {
      await mtSetupRequisiteSkill(subject, SKILL_PERSUASION, 1 + rng.draw(4));
    } else if (diplomacy > 0) {
      await mtSetupRequisiteSkill(subject, SKILL_PERSUASION, diplomacy);
    }
    if (seduction < 0) {
      await mtSetupRequisiteSkill(subject, SKILL_SEDUCTION, 1 + rng.draw(4));
    } else if (seduction > 0) {
      await mtSetupRequisiteSkill(subject, SKILL_SEDUCTION, seduction);
    }
    if (psychology < 0) {
      await mtSetupRequisiteSkill(subject, SKILL_PSYCHOLOGY, 1 + rng.draw(4));
    } else if (psychology > 0) {
      await mtSetupRequisiteSkill(subject, SKILL_PSYCHOLOGY, psychology);
    }
    if (cha < 0) {
      mtSetupRequisiteAttribute(subject, ATTRIBUTE_CHARISMA, 1 + rng.draw(6));
    } else if (cha > 0) {
      mtSetupRequisiteAttribute(subject, ATTRIBUTE_CHARISMA, cha);
    }
    if (con < 0) {
      mtSetupRequisiteAttribute(subject, ATTRIBUTE_HEALTH, 1 + rng.draw(6));
    } else if (con > 0) {
      mtSetupRequisiteAttribute(subject, ATTRIBUTE_HEALTH, con);
    }
    if (intelligence < 0) {
      mtSetupRequisiteAttribute(
        subject,
        ATTRIBUTE_INTELLIGENCE,
        1 + rng.draw(6),
      );
    } else if (intelligence > 0) {
      mtSetupRequisiteAttribute(subject, ATTRIBUTE_INTELLIGENCE, intelligence);
    }
    if (weapons.contains("Pistol")) {
      for (i = 0; i * i < subject.juice; i++) {}
      await mtSetupRequisiteSkill(subject, SKILL_PISTOL, i);
      await mtSetupRequisiteSkill(subject, SKILL_TEACHING, i ~/ 2);
      ledger.addFunds(i * 100, INCOME_DONATIONS);
      if (!subject.isArmed()) {
        // The original constructs both items without equipping them.
        Weapon(this, weaponTypes[weaponTypeIndex("WEAPON_SEMIPISTOL_9MM")], 1);
        Clip(this, clipTypes[clipTypeIndex("CLIP_9")], 4);
      }
    }
    for (i = 0; i < followers; i++) {
      await makeRecruiterCharacter(
        0,
        sex,
        home,
        subject,
        type,
        weapons,
        rng.draw(upperXPValue),
        (cha > 0 ? 1 : 0) * -1,
        (con > 0 ? 1 : 0) * -1,
        (intelligence > 0 ? 1 : 0) * -1,
        (diplomacy > 0 ? 1 : 0) * -1,
        (seduction > 0 ? 1 : 0) * -1,
        (psychology > 0 ? 1 : 0) * -1,
        0,
      );
      subject.juice += rng.draw(i * 25);
      subject.juice = (1000 > subject.juice ? subject.juice : 1000).toSigned(
        16,
      );
    }
    subject.nameCreature();
    pool.add(subject);
    return subject;
  }

  Future<int> mtMakeCharacterStats(
    Creature? subject,
    String groups,
    int spouseattractiveness,
    int skill,
    int grace,
    String weapons,
    int attractiveness,
    String bodyType,
    String characterType,
  ) async {
    final skilllist = List<int>.filled(34, 0);
    final typeskills = List<int>.filled(34, 0);
    final attributelist = List<int>.filled(7, 0);
    int i = 0;
    int minjuice = 0;
    int randomjuice = 0;
    int juicestat = 0;
    for (i = 0; i < SKILLNUM; i++) {
      skilllist[i] = 0;
      typeskills[i] = 0;
    }
    for (i = 0; i < ATTNUM; i++) {
      attributelist[i] = 0;
    }
    // Skills (note the non-stacking nature)
    if (groups.contains(String.fromCharCode(upperB))) {
      skilllist[SKILL_TEACHING] = skill;
      skilllist[SKILL_RELIGION] = skill;
    }
    if (groups.contains(String.fromCharCode(upperC))) {
      skilllist[SKILL_BUSINESS] = skill;
      skilllist[SKILL_SECURITY] = skill;
    }
    if (groups.contains(String.fromCharCode(upperD))) {
      skilllist[SKILL_DISGUISE] = skill;
      skilllist[SKILL_RELIGION] = skill;
    }
    if (groups.contains(String.fromCharCode(upperE))) {
      skilllist[SKILL_ART] = skill;
      skilllist[SKILL_WRITING] = skill;
    }
    if (groups.contains(String.fromCharCode(upperH))) {
      skilllist[SKILL_SCIENCE] = skill;
      skilllist[SKILL_TEACHING] = skill;
    }
    if (groups.contains(String.fromCharCode(upperM))) {
      skilllist[SKILL_SECURITY] = skill;
      skilllist[SKILL_STREETSENSE] = skill;
    }
    if (groups.contains(String.fromCharCode(upperP))) {
      skilllist[SKILL_DRIVING] = skill;
      skilllist[SKILL_LAW] = skill;
    }
    if (groups.contains(String.fromCharCode(upperR))) {
      skilllist[SKILL_DISGUISE] = skill;
      skilllist[SKILL_STEALTH] = skill;
    }
    if (groups.contains(String.fromCharCode(upperT))) {
      skilllist[SKILL_COMPUTERS] = skill;
      skilllist[SKILL_PSYCHOLOGY] = skill;
    }
    if (groups.contains(String.fromCharCode(upperV))) {
      skilllist[SKILL_STEALTH] = skill;
      skilllist[SKILL_STREETSENSE] = skill;
    }
    if (groups.contains(String.fromCharCode(Key.x))) {
      skilllist[SKILL_DRIVING] = skill;
      skilllist[SKILL_FIRSTAID] = skill;
    }
    // Combat skill
    skilllist[SKILL_DODGE] = skill;
    skilllist[SKILL_FIRSTAID] = skill ~/ 2;
    // Mates
    skilllist[SKILL_SEDUCTION] += spouseattractiveness;
    // Weapons
    if (weapons.contains(String.fromCharCode(upperL))) {
      skilllist[SKILL_HEAVYWEAPONS] = skill;
    }
    if (weapons.contains(String.fromCharCode(upperM))) {
      skilllist[SKILL_HEAVYWEAPONS] = skill;
      skilllist[SKILL_SWORD] = skill;
    }
    if (weapons.contains(String.fromCharCode(upperB))) {
      skilllist[SKILL_SMG] = skill;
    }
    if (weapons.contains(String.fromCharCode(upperE))) {
      skilllist[SKILL_THROWING] = skill;
    }
    if (weapons.contains(String.fromCharCode(upperU))) {
      skilllist[SKILL_SMG] = skill;
    }
    if (weapons.contains(String.fromCharCode(upperR))) {
      skilllist[SKILL_RIFLE] = skill;
    }
    if (weapons.contains(String.fromCharCode(upperP))) {
      skilllist[SKILL_PISTOL] = skill;
    }
    if (weapons.contains(String.fromCharCode(upperS))) {
      skilllist[SKILL_SHOTGUN] = skill;
    }
    if (weapons.contains(String.fromCharCode(upperA))) {
      skilllist[SKILL_RIFLE] = skill;
      skilllist[SKILL_SWORD] = skill;
    }
    if (weapons.contains(String.fromCharCode(upperW))) {
      skilllist[SKILL_AXE] = skill;
      skilllist[SKILL_SWORD] = skill;
    }
    if (weapons.contains(String.fromCharCode(upperC))) {
      skilllist[SKILL_CLUB] = skill;
    }
    if (weapons.contains(String.fromCharCode(upperF))) {
      skilllist[SKILL_HANDTOHAND] = skill;
      skilllist[SKILL_FIRSTAID] = skill;
    }
    if (weapons.contains(String.fromCharCode(upperK))) {
      skilllist[SKILL_KNIFE] = skill;
    }
    // Personal attractiveness
    skilllist[SKILL_SEDUCTION] = 0 < skilllist[SKILL_SEDUCTION] + attractiveness
        ? skilllist[SKILL_SEDUCTION] + attractiveness
        : 0;
    // Body type
    if (bodyType.contains(String.fromCharCode(upperA))) {
      if (skill > 1) {
        skilllist[SKILL_DODGE]++;
      }
      if (skill > 0) {
        skilllist[SKILL_HANDTOHAND]++;
      }
      if (skill > 2) {
        skilllist[SKILL_STEALTH]++;
      }
    }
    if (bodyType.contains(String.fromCharCode(upperC))) {
      skilllist[SKILL_SEDUCTION]++;
    }
    if (bodyType.contains(String.fromCharCode(upperM))) {
      if (skill > 0) {
        skilllist[SKILL_CLUB]++;
      }
      if (skill > 1) {
        skilllist[SKILL_HANDTOHAND]++;
      }
    }
    if (bodyType.contains(String.fromCharCode(upperN)) && skill > 1) {
      skilllist[SKILL_PERSUASION]++;
    }
    if (bodyType.contains(String.fromCharCode(upperO)) && skill > 1) {
      skilllist[SKILL_BUSINESS] += 1 + (attractiveness > -1 ? 1 : 0);
    }
    if (bodyType.contains(String.fromCharCode(upperS)) && skill > 1) {
      skilllist[SKILL_STEALTH]++;
    }
    if (bodyType.contains(String.fromCharCode(upperT))) {
      if (subject!.genderConservative == GENDER_MALE) {
        skilllist[SKILL_TAILORING]++;
      } else if (subject.genderConservative == GENDER_FEMALE) {
        skilllist[SKILL_TEACHING]++;
      }
    }
    if (bodyType.contains("tba")) {
      skilllist[SKILL_SEDUCTION]++;
    }
    // Character type
    // Multiple types don't stack, hence the extra typeskills[] list.
    if (characterType.contains("PC")) {
      typeskills[SKILL_PERSUASION] = 1;
      typeskills[SKILL_SEDUCTION] = 1;
      typeskills[SKILL_TEACHING] = 2;
    }
    if (characterType.contains("Adversary")) {
      typeskills[SKILL_PERSUASION] = typeskills[SKILL_PERSUASION] < 1
          ? 1
          : typeskills[SKILL_PERSUASION];
      typeskills[SKILL_SECURITY] = typeskills[SKILL_SECURITY] < 1
          ? 1
          : typeskills[SKILL_SECURITY];
      typeskills[SKILL_SEDUCTION] = typeskills[SKILL_SEDUCTION] < 1
          ? 1
          : typeskills[SKILL_SEDUCTION];
      typeskills[SKILL_TEACHING] = typeskills[SKILL_TEACHING] < 1
          ? 1
          : typeskills[SKILL_TEACHING];
    }
    if (characterType.contains("Consort")) {
      typeskills[SKILL_FIRSTAID] = typeskills[SKILL_FIRSTAID] < 1
          ? 1
          : typeskills[SKILL_FIRSTAID];
      typeskills[SKILL_TAILORING] = typeskills[SKILL_TAILORING] < 1
          ? 1
          : typeskills[SKILL_TAILORING];
      typeskills[SKILL_SEDUCTION] = math.max(
        typeskills[SKILL_SEDUCTION],
        1 + attractiveness,
      );
    }
    if (characterType.contains("Dream")) {
      typeskills[SKILL_SEDUCTION] = typeskills[SKILL_SEDUCTION] < 2
          ? 2
          : typeskills[SKILL_SEDUCTION];
      if (skilllist[SKILL_AXE] != 0) {
        typeskills[SKILL_AXE] = typeskills[SKILL_AXE] < 1
            ? 1
            : typeskills[SKILL_AXE];
      }
      if (skilllist[SKILL_CLUB] != 0) {
        typeskills[SKILL_CLUB] = typeskills[SKILL_CLUB] < 1
            ? 1
            : typeskills[SKILL_CLUB];
      }
      if (skilllist[SKILL_HEAVYWEAPONS] != 0) {
        typeskills[SKILL_HEAVYWEAPONS] = typeskills[SKILL_HEAVYWEAPONS] < 1
            ? 1
            : typeskills[SKILL_HEAVYWEAPONS];
      }
      if (skilllist[SKILL_KNIFE] != 0) {
        typeskills[SKILL_KNIFE] = typeskills[SKILL_KNIFE] < 1
            ? 1
            : typeskills[SKILL_KNIFE];
      }
      if (skilllist[SKILL_HANDTOHAND] != 0) {
        typeskills[SKILL_HANDTOHAND] = typeskills[SKILL_HANDTOHAND] < 1
            ? 1
            : typeskills[SKILL_HANDTOHAND];
      }
      if (skilllist[SKILL_PISTOL] != 0) {
        typeskills[SKILL_PISTOL] = typeskills[SKILL_PISTOL] < 1
            ? 1
            : typeskills[SKILL_PISTOL];
      }
      if (skilllist[SKILL_RIFLE] != 0) {
        typeskills[SKILL_RIFLE] = typeskills[SKILL_RIFLE] < 1
            ? 1
            : typeskills[SKILL_RIFLE];
      }
      if (skilllist[SKILL_SHOTGUN] != 0) {
        typeskills[SKILL_SHOTGUN] = typeskills[SKILL_SHOTGUN] < 1
            ? 1
            : typeskills[SKILL_SHOTGUN];
      }
      if (skilllist[SKILL_SMG] != 0) {
        typeskills[SKILL_SMG] = typeskills[SKILL_SMG] < 1
            ? 1
            : typeskills[SKILL_SMG];
      }
      if (skilllist[SKILL_SWORD] != 0) {
        typeskills[SKILL_SWORD] = typeskills[SKILL_SWORD] < 1
            ? 1
            : typeskills[SKILL_SWORD];
      }
      if (skilllist[SKILL_THROWING] != 0) {
        typeskills[SKILL_THROWING] = typeskills[SKILL_THROWING] < 1
            ? 1
            : typeskills[SKILL_THROWING];
      }
    }
    if (characterType.contains("Fan")) {
      typeskills[SKILL_DISGUISE] = typeskills[SKILL_DISGUISE] < 1
          ? 1
          : typeskills[SKILL_DISGUISE];
      typeskills[SKILL_WRITING] = typeskills[SKILL_WRITING] < 1
          ? 1
          : typeskills[SKILL_WRITING];
    }
    if (characterType.contains("Friend")) {
      typeskills[SKILL_PERSUASION] = typeskills[SKILL_PERSUASION] < 1
          ? 1
          : typeskills[SKILL_PERSUASION];
      typeskills[SKILL_PSYCHOLOGY] = typeskills[SKILL_PSYCHOLOGY] < 1
          ? 1
          : typeskills[SKILL_PSYCHOLOGY];
    }
    if (characterType.contains("Guard") || characterType.contains("Security")) {
      typeskills[SKILL_COMPUTERS] = typeskills[SKILL_COMPUTERS] < 1
          ? 1
          : typeskills[SKILL_COMPUTERS];
      typeskills[SKILL_PISTOL] = typeskills[SKILL_PISTOL] < 1
          ? 1
          : typeskills[SKILL_PISTOL];
      typeskills[SKILL_SECURITY] = typeskills[SKILL_SECURITY] < 1
          ? 1
          : typeskills[SKILL_SECURITY];
    }
    if (characterType.contains("Hitman")) {
      typeskills[SKILL_STEALTH] = typeskills[SKILL_STEALTH] < 1
          ? 1
          : typeskills[SKILL_STEALTH];
      typeskills[SKILL_SECURITY] = typeskills[SKILL_SECURITY] < 1
          ? 1
          : typeskills[SKILL_SECURITY];
    }
    if (characterType.contains("Lust")) {
      typeskills[SKILL_SEDUCTION] = typeskills[SKILL_SEDUCTION] < 1
          ? 1
          : typeskills[SKILL_SEDUCTION];
    }
    if (characterType.contains("Neighbor")) {
      typeskills[SKILL_SECURITY] = typeskills[SKILL_SECURITY] < 1
          ? 1
          : typeskills[SKILL_SECURITY];
      typeskills[SKILL_STREETSENSE] = typeskills[SKILL_STREETSENSE] < 1
          ? 1
          : typeskills[SKILL_STREETSENSE];
    }
    if (characterType.contains("Play")) {
      typeskills[SKILL_COMPUTERS] = typeskills[SKILL_COMPUTERS] < 1
          ? 1
          : typeskills[SKILL_COMPUTERS];
      typeskills[SKILL_STEALTH] = typeskills[SKILL_STEALTH] < 1
          ? 1
          : typeskills[SKILL_STEALTH];
    }
    // Minions, lieutenants, and bosses will be input with having assumed factions.
    // Attractiveness for affairs is given as a +1 to spouseattractiveness.
    if (characterType.contains("WAffair")) {
      typeskills[SKILL_BUSINESS] = typeskills[SKILL_BUSINESS] < 1
          ? 1
          : typeskills[SKILL_BUSINESS];
      typeskills[SKILL_SEDUCTION] =
          typeskills[SKILL_SEDUCTION] < 1 + spouseattractiveness
          ? 1 + spouseattractiveness
          : typeskills[SKILL_SEDUCTION];
    }
    if (characterType.contains("HAffair")) {
      typeskills[SKILL_STREETSENSE] = typeskills[SKILL_STREETSENSE] < 1
          ? 1
          : typeskills[SKILL_STREETSENSE];
      typeskills[SKILL_SEDUCTION] =
          typeskills[SKILL_SEDUCTION] < 1 + spouseattractiveness
          ? 1 + spouseattractiveness
          : typeskills[SKILL_SEDUCTION];
    }
    if (characterType.contains("RAffair")) {
      typeskills[SKILL_ART] = typeskills[SKILL_ART] < 1
          ? 1
          : typeskills[SKILL_ART];
      typeskills[SKILL_SEDUCTION] =
          typeskills[SKILL_SEDUCTION] < 1 + spouseattractiveness
          ? 1 + spouseattractiveness
          : typeskills[SKILL_SEDUCTION];
    }
    if (characterType.contains("DAffair")) {
      typeskills[SKILL_RELIGION] = typeskills[SKILL_RELIGION] < 1
          ? 1
          : typeskills[SKILL_RELIGION];
      typeskills[SKILL_SEDUCTION] =
          typeskills[SKILL_SEDUCTION] < 1 + spouseattractiveness
          ? 1 + spouseattractiveness
          : typeskills[SKILL_SEDUCTION];
    }
    if (characterType.contains("VAffair")) {
      typeskills[SKILL_PERSUASION] = typeskills[SKILL_PERSUASION] < 1
          ? 1
          : typeskills[SKILL_PERSUASION];
      typeskills[SKILL_SEDUCTION] =
          typeskills[SKILL_SEDUCTION] < 1 + spouseattractiveness
          ? 1 + spouseattractiveness
          : typeskills[SKILL_SEDUCTION];
    }
    if (characterType.contains("NAffair")) {
      typeskills[SKILL_DISGUISE] = typeskills[SKILL_DISGUISE] < 1
          ? 1
          : typeskills[SKILL_DISGUISE];
      typeskills[SKILL_SEDUCTION] =
          typeskills[SKILL_SEDUCTION] < 1 + spouseattractiveness
          ? 1 + spouseattractiveness
          : typeskills[SKILL_SEDUCTION];
    }
    if (characterType.contains("TAffair")) {
      typeskills[SKILL_SEDUCTION] =
          typeskills[SKILL_SEDUCTION] < 1 + spouseattractiveness
          ? 1 + spouseattractiveness
          : typeskills[SKILL_SEDUCTION];
      if (skilllist[SKILL_AXE] != 0) {
        typeskills[SKILL_AXE] = typeskills[SKILL_AXE] < 1
            ? 1
            : typeskills[SKILL_AXE];
      }
      if (skilllist[SKILL_CLUB] != 0) {
        typeskills[SKILL_CLUB] = typeskills[SKILL_CLUB] < 1
            ? 1
            : typeskills[SKILL_CLUB];
      }
      if (skilllist[SKILL_KNIFE] != 0) {
        typeskills[SKILL_KNIFE] = typeskills[SKILL_KNIFE] < 1
            ? 1
            : typeskills[SKILL_KNIFE];
      }
      if (skilllist[SKILL_HANDTOHAND] != 0) {
        typeskills[SKILL_HANDTOHAND] = typeskills[SKILL_HANDTOHAND] < 1
            ? 1
            : typeskills[SKILL_HANDTOHAND];
      }
      if (skilllist[SKILL_PISTOL] != 0) {
        typeskills[SKILL_PISTOL] = typeskills[SKILL_PISTOL] < 1
            ? 1
            : typeskills[SKILL_PISTOL];
      }
      if (skilllist[SKILL_RIFLE] != 0) {
        typeskills[SKILL_RIFLE] = typeskills[SKILL_RIFLE] < 1
            ? 1
            : typeskills[SKILL_RIFLE];
      }
      if (skilllist[SKILL_SHOTGUN] != 0) {
        typeskills[SKILL_SHOTGUN] = typeskills[SKILL_SHOTGUN] < 1
            ? 1
            : typeskills[SKILL_SHOTGUN];
      }
      if (skilllist[SKILL_SWORD] != 0) {
        typeskills[SKILL_SWORD] = typeskills[SKILL_SWORD] < 1
            ? 1
            : typeskills[SKILL_SWORD];
      }
    }
    if (characterType.contains("MAffair")) {
      typeskills[SKILL_SEDUCTION] =
          typeskills[SKILL_SEDUCTION] < 1 + spouseattractiveness
          ? 1 + spouseattractiveness
          : typeskills[SKILL_SEDUCTION];
      if (skilllist[SKILL_HEAVYWEAPONS] != 0) {
        typeskills[SKILL_HEAVYWEAPONS] = typeskills[SKILL_HEAVYWEAPONS] < 1
            ? 1
            : typeskills[SKILL_HEAVYWEAPONS];
      }
      if (skilllist[SKILL_KNIFE] != 0) {
        typeskills[SKILL_KNIFE] = typeskills[SKILL_KNIFE] < 1
            ? 1
            : typeskills[SKILL_KNIFE];
      }
      if (skilllist[SKILL_HANDTOHAND] != 0) {
        typeskills[SKILL_HANDTOHAND] = typeskills[SKILL_HANDTOHAND] < 1
            ? 1
            : typeskills[SKILL_HANDTOHAND];
      }
      if (skilllist[SKILL_PISTOL] != 0) {
        typeskills[SKILL_PISTOL] = typeskills[SKILL_PISTOL] < 1
            ? 1
            : typeskills[SKILL_PISTOL];
      }
      if (skilllist[SKILL_RIFLE] != 0) {
        typeskills[SKILL_RIFLE] = typeskills[SKILL_RIFLE] < 1
            ? 1
            : typeskills[SKILL_RIFLE];
      }
      if (skilllist[SKILL_SHOTGUN] != 0) {
        typeskills[SKILL_SHOTGUN] = typeskills[SKILL_SHOTGUN] < 1
            ? 1
            : typeskills[SKILL_SHOTGUN];
      }
      if (skilllist[SKILL_SMG] != 0) {
        typeskills[SKILL_SMG] = typeskills[SKILL_SMG] < 1
            ? 1
            : typeskills[SKILL_SMG];
      }
      if (skilllist[SKILL_THROWING] != 0) {
        typeskills[SKILL_THROWING] = typeskills[SKILL_THROWING] < 1
            ? 1
            : typeskills[SKILL_THROWING];
      }
    }
    if (characterType.contains("OAffair")) {
      typeskills[SKILL_SEDUCTION] =
          typeskills[SKILL_SEDUCTION] < 2 + spouseattractiveness
          ? 2 + spouseattractiveness
          : typeskills[SKILL_SEDUCTION];
    }
    // Attributes - Health
    attributelist[ATTRIBUTE_HEALTH] = 4 + attractiveness;
    if (bodyType.contains(String.fromCharCode(upperA))) {
      attributelist[ATTRIBUTE_HEALTH] += 2;
    }
    if (bodyType.contains(String.fromCharCode(upperM))) {
      attributelist[ATTRIBUTE_HEALTH] += 2;
    }
    if (bodyType.contains(String.fromCharCode(upperC))) {
      attributelist[ATTRIBUTE_HEALTH] +=
          1 + (bodyType.contains(String.fromCharCode(upperA)) ? 1 : 0);
    }
    if (bodyType.contains(String.fromCharCode(upperT))) {
      attributelist[ATTRIBUTE_HEALTH]++;
    }
    if (bodyType.contains(String.fromCharCode(upperS))) {
      attributelist[ATTRIBUTE_HEALTH]--;
    }
    if (bodyType.contains(String.fromCharCode(upperO)) &&
        !containsAny(bodyType, "CM")) {
      attributelist[ATTRIBUTE_HEALTH] -= 2;
    }
    // Strength
    attributelist[ATTRIBUTE_STRENGTH] = 4;
    if (bodyType.contains(String.fromCharCode(upperS))) {
      attributelist[ATTRIBUTE_STRENGTH]--;
    }
    if (subject!.genderConservative == GENDER_MALE) {
      attributelist[ATTRIBUTE_STRENGTH] += attractiveness;
    }
    if (bodyType.contains(String.fromCharCode(upperA))) {
      attributelist[ATTRIBUTE_STRENGTH]++;
    }
    if (bodyType.contains(String.fromCharCode(upperT))) {
      attributelist[ATTRIBUTE_STRENGTH] += 1 + (skill > 1 ? 1 : 0);
    }
    if (bodyType.contains(String.fromCharCode(upperM))) {
      attributelist[ATTRIBUTE_STRENGTH] += 2;
    }
    // Agility
    attributelist[ATTRIBUTE_AGILITY] = 3;
    if (bodyType.contains(String.fromCharCode(upperO))) {
      attributelist[ATTRIBUTE_AGILITY] -= 2;
    }
    if (bodyType.contains(String.fromCharCode(upperS))) {
      attributelist[ATTRIBUTE_AGILITY] += 2;
    }
    if (subject.genderConservative == GENDER_FEMALE) {
      attributelist[ATTRIBUTE_AGILITY] += attractiveness;
    }
    if (bodyType.contains(String.fromCharCode(upperA))) {
      attributelist[ATTRIBUTE_AGILITY] += 2;
    }
    if (bodyType.contains(String.fromCharCode(upperC))) {
      attributelist[ATTRIBUTE_AGILITY] += skill > 1 ? 1 : 0;
    }
    // Intelligence
    attributelist[ATTRIBUTE_INTELLIGENCE] = 1 + skill + groups.length;
    if (characterType.contains("PC")) {
      attributelist[ATTRIBUTE_INTELLIGENCE]++;
    }
    if (characterType.contains("Power")) {
      attributelist[ATTRIBUTE_INTELLIGENCE]++;
    }
    // Charisma
    attributelist[ATTRIBUTE_CHARISMA] = 4 + 2 * attractiveness;
    if (bodyType.contains(String.fromCharCode(upperC)) &&
        subject.genderConservative == GENDER_FEMALE) {
      attributelist[ATTRIBUTE_CHARISMA] += 2;
    } else if (bodyType.contains(String.fromCharCode(upperT)) &&
        subject.genderConservative == GENDER_MALE) {
      attributelist[ATTRIBUTE_CHARISMA]++;
    }
    if (bodyType.contains(String.fromCharCode(upperO))) {
      attributelist[ATTRIBUTE_CHARISMA]--;
    }
    if (characterType.contains("Power")) {
      attributelist[ATTRIBUTE_CHARISMA]++;
    }
    // Heart
    attributelist[ATTRIBUTE_HEART] =
        5 +
        grace +
        2 * (groups.contains(String.fromCharCode(upperE)) ? 1 : 0) -
        groups.length;
    // Juice
    for (i = 0; i < 2; i++) {
      if (i == 0) {
        juicestat = grace;
      } else {
        juicestat = skill;
      }
      if (juicestat == 0) {
        minjuice = -50;
        randomjuice = 0;
      } else if (juicestat == 1) {
        minjuice = 0;
        randomjuice = 10;
      } else if (juicestat == 2) {
        minjuice = 10;
        randomjuice = 50;
      } else if (juicestat == 3) {
        minjuice = 50;
        randomjuice = 100;
      } else if (juicestat == 4) {
        minjuice = 100;
        randomjuice = 200;
      } else {
        minjuice = 200;
        randomjuice = 500;
      }
      juicestat = subject.juice + rng.draw(randomjuice);
      subject.juice = (minjuice < juicestat ? juicestat : minjuice).toSigned(
        16,
      );
    }
    // Bring skills together!
    for (i = 0; i < SKILLNUM; i++) {
      skilllist[i] += typeskills[i];
      await mtSetupRequisiteSkill(subject, i, skilllist[i]);
    }
    for (i = 0; i < ATTNUM; i++) {
      mtSetupRequisiteAttribute(subject, i, attributelist[i]);
    }
    return subject.id;
  }

  Future<int> mtSetupRequisiteSkill(
    Creature? subject,
    int skillid,
    int forcedvalue,
  ) async {
    int oldvalue = 0;
    int newvalue = 0;
    int attributenum = 0;
    if (forcedvalue == 0) {
      return -1;
    }
    oldvalue = subject!.getSkill(skillid);
    if (oldvalue > 2 + forcedvalue) {
      newvalue = oldvalue;
    } else if (oldvalue > forcedvalue) {
      newvalue = oldvalue + 1;
    } else if (oldvalue == forcedvalue) {
      newvalue = oldvalue + 2;
    } else if (oldvalue + 2 >= forcedvalue) {
      newvalue = forcedvalue + 1;
    } else {
      newvalue = forcedvalue;
    }
    // I hate object-oriented code...
    switch (skillid) {
      case SKILL_MAGIC:
      case SKILL_POWERS:
      case SKILL_BATTLESUIT:
        addText("MTSetupRequisiteSkill: skill not coded");
        await readKey();
        endGame(1);
      case SKILL_CLUB:
      case SKILL_AXE:
      case SKILL_HEAVYWEAPONS:
        attributenum = ATTRIBUTE_STRENGTH;
      case SKILL_HANDTOHAND:
      case SKILL_KNIFE:
      case SKILL_SWORD:
      case SKILL_PISTOL:
      case SKILL_RIFLE:
      case SKILL_SMG:
      case SKILL_SHOTGUN:
      case SKILL_DRIVING:
      case SKILL_STEALTH:
      case SKILL_THROWING:
      case SKILL_DODGE:
        attributenum = ATTRIBUTE_AGILITY;
      case SKILL_DISGUISE:
      case SKILL_SEDUCTION:
      case SKILL_PERSUASION:
        attributenum = ATTRIBUTE_CHARISMA;
      case SKILL_ART:
      case SKILL_MUSIC:
        attributenum = ATTRIBUTE_HEART;
      case SKILL_RELIGION:
      case SKILL_BUSINESS:
      case SKILL_WRITING:
      case SKILL_PSYCHOLOGY:
      case SKILL_SECURITY:
      case SKILL_TAILORING:
      case SKILL_TEACHING:
      case SKILL_FIRSTAID:
      case SKILL_SCIENCE:
      case SKILL_LAW:
      case SKILL_COMPUTERS:
      case SKILL_STREETSENSE:
      default:
        attributenum = ATTRIBUTE_INTELLIGENCE;
    }
    mtSetupRequisiteAttribute(subject, attributenum, forcedvalue);
    subject.setSkill(skillid, newvalue);
    return subject.id;
  }

  int mtSetupRequisiteAttribute(
    Creature? subject,
    int attributenum,
    int forcedvalue,
  ) {
    int oldvalue = 0;
    int newvalue = 0;
    if (forcedvalue == 0) {
      return -1;
    }
    oldvalue = subject!.getAttribute(attributenum, false);
    if (oldvalue > 2 + forcedvalue) {
      newvalue = oldvalue;
    } else if (oldvalue > forcedvalue) {
      newvalue = oldvalue + 1;
    } else if (oldvalue == forcedvalue) {
      newvalue = oldvalue + 2;
    } else if (oldvalue + 2 >= forcedvalue) {
      newvalue = forcedvalue + 1;
    } else {
      newvalue = forcedvalue;
    }
    subject.setAttribute(attributenum, newvalue);
    return subject.id;
  }

  Future<void> seekRecruitSpouse(Creature recruit, int issleeper, int y) async {
    int spousechance = 0;
    int samelastnamechance = 0;
    int socialrank = 0;
    int wantedrank = 0;
    int currenttype = 0;
    int i = 0;
    int issuper = 0;
    int isCriminal = 0;
    int isccs = 0;
    int isterravitae = 0;
    int isgay = 0;
    int randomint = 0;
    int matejob = 0;
    final professionarray = List<int>.filled(134, 0);
    FixedText lastName = FixedText(0);
    Creature? spouse;
    // Step 0: housekeeping
    for (i = 0; i < CREATURENUM; i++) {
      professionarray[i] = 0;
    }
    // Step 1: get the social rank of the recruit
    currenttype = recruit.type;
    switch (currenttype) {
      case CREATURE_WORKER_SWEATSHOP:
      case CREATURE_WORKER_FACTORY_CHILD:
      case CREATURE_TEENAGER:
      case CREATURE_PRISONER:
      case CREATURE_HSDROPOUT:
      case CREATURE_BUM:
      case CREATURE_GANGMEMBER:
      case CREATURE_CRACKHEAD:
      case CREATURE_PROSTITUTE:
        socialrank = Rank_destitute;
      case CREATURE_BOUNCER:
      case CREATURE_SECURITYGUARD:
      case CREATURE_WORKER_SERVANT:
      case CREATURE_WORKER_JANITOR:
      case CREATURE_WORKER_FACTORY_NONUNION:
      case CREATURE_WORKER_SECRETARY:
      case CREATURE_WORKER_FACTORY_UNION:
      case CREATURE_COP:
      case CREATURE_SWAT:
      case CREATURE_DEATHSQUAD:
      case CREATURE_FIREFIGHTER:
      case CREATURE_GANGUNIT:
      case CREATURE_JUROR:
      case CREATURE_SEWERWORKER:
      case CREATURE_FASTFOODWORKER:
      case CREATURE_TELEMARKETER:
      case CREATURE_MAILMAN:
      case CREATURE_GARBAGEMAN:
      case CREATURE_CONSTRUCTIONWORKER:
      case CREATURE_AMATEURMAGICIAN:
      case CREATURE_HICK:
      case CREATURE_PRISONGUARD:
      case CREATURE_DANCER:
      case CREATURE_BIKER:
      case CREATURE_TRUCKER:
      case CREATURE_TAXIDRIVER:
      case CREATURE_MUTANT:
      case CREATURE_BANK_TELLER:
      case CREATURE_AMERINDIAN_POLICE:
      case CREATURE_MAFIA_GOON:
      case CREATURE_SUPERMINION:
      case CREATURE_BAKER:
      case CREATURE_BARISTA:
      case CREATURE_MURDERER:
        socialrank = Rank_bluecoller;
      case CREATURE_COLLEGESTUDENT:
      case CREATURE_GRADUATESTUDENT:
      case CREATURE_TEACHER:
      case CREATURE_HIPPIE:
      case CREATURE_YOGAINSTRUCTOR:
      case CREATURE_MARTIALARTIST:
      case CREATURE_ATHLETE:
      case CREATURE_CHEERLEADER:
      case CREATURE_POLITICALACTIVIST:
      case CREATURE_AMERINDIAN_SHAMAN:
      case CREATURE_TERRAVITAE_STUDENT:
        socialrank = Rank_academic;
      case CREATURE_MERC:
      case CREATURE_SOLDIER:
      case CREATURE_CCS_VIGILANTE:
      case CREATURE_CCS_MOLOTOV:
      case CREATURE_CCS_SNIPER:
      case CREATURE_MILITARYPOLICE:
      case CREATURE_SEAL:
      case CREATURE_MILITARYOFFICER:
      case CREATURE_POWERSOLDIER:
        socialrank = Rank_military;
      case CREATURE_SCIENTIST_LABTECH:
      case CREATURE_PRIEST:
      case CREATURE_ENGINEER:
      case CREATURE_CARSALESMAN:
      case CREATURE_OFFICEWORKER:
      case CREATURE_FOOTBALLCOACH:
      case CREATURE_CRITIC_ART:
      case CREATURE_CRITIC_MUSIC:
      case CREATURE_PROGRAMMER:
      case CREATURE_RETIREE:
      case CREATURE_PAINTER:
      case CREATURE_SCULPTOR:
      case CREATURE_AUTHOR:
      case CREATURE_PHOTOGRAPHER:
      case CREATURE_CAMERAMAN:
      case CREATURE_HAIRSTYLIST:
      case CREATURE_FASHIONDESIGNER:
      case CREATURE_CLERK:
      case CREATURE_THIEF:
      case CREATURE_NURSE:
      case CREATURE_PSYCHOLOGIST:
      case CREATURE_LOCKSMITH:
      case CREATURE_BESTMAN:
      case CREATURE_BRIDE:
      case CREATURE_GROOM:
      case CREATURE_MAIDOFHONOR:
      case CREATURE_PLUMBER:
      case CREATURE_BARTENDER:
      case CREATURE_TERRAVITAE_SPOUSE:
        socialrank = Rank_professional;
      case CREATURE_SCIENTIST_EMINENT:
      case CREATURE_CORPORATE_MANAGER:
      case CREATURE_JUDGE_LIBERAL:
      case CREATURE_JUDGE_CONSERVATIVE:
      case CREATURE_AGENT:
      case CREATURE_LAWYER:
      case CREATURE_MUSICIAN:
      case CREATURE_MATHEMATICIAN:
      case CREATURE_CHEF:
      case CREATURE_EDUCATOR:
      case CREATURE_VETERAN:
      case CREATURE_JOURNALIST:
      case CREATURE_DOCTOR:
      case CREATURE_SECRET_SERVICE:
      case CREATURE_MAFIA_HITMAN:
      case CREATURE_MAFIA_LADY:
      case CREATURE_SUPERHERO:
      case CREATURE_SUPERCRIMINAL:
      case CREATURE_TERRAVITAE_AGENT:
      case CREATURE_TERRAVITAE_LEADER:
      case CREATURE_DIRECTOR:
        socialrank = Rank_respected;
      case CREATURE_CORPORATE_CEO:
      case CREATURE_LANDLORD:
      case CREATURE_RADIOPERSONALITY:
      case CREATURE_NEWSANCHOR:
      case CREATURE_HARDENED_VETERAN:
      case CREATURE_SOCIALITE:
      case CREATURE_ACTOR:
      case CREATURE_CCS_ARCHCONSERVATIVE:
      case CREATURE_BANK_MANAGER:
      case CREATURE_POLITICIAN:
      case CREATURE_MAFIA_DON:
      case CREATURE_MAFIA_YOYIMBO:
      case CREATURE_AGENCYASSASSIN:
      case CREATURE_SUPERVILLAIN:
        socialrank = Rank_rich;
      case CREATURE_GENETIC:
      case CREATURE_GUARDDOG:
      case CREATURE_NUN:
        return;
      case CREATURE_AMERINDIAN_CITIZEN:
        switch (laws[LAW_AMERINDIANS]) {
          case -2:
            socialrank = Rank_destitute;
          case -1:
            socialrank = Rank_destitute;
          case 0:
            socialrank = Rank_bluecoller;
          case 1:
            socialrank = Rank_professional;
          case 2:
            socialrank = Rank_respected;
        }
      default:
        {
          host.log("SeekRecruitSpouse: uncoded creature type\n");
          await readKey();
          return;
        }
    }
    if (socialrank < 0) {
      return;
    }
    // Step 2: crime, superhumanity, and the CCS
    switch (currenttype) {
      case CREATURE_PRISONER:
      case CREATURE_HSDROPOUT:
      case CREATURE_BUM:
      case CREATURE_GANGMEMBER:
      case CREATURE_CRACKHEAD:
      case CREATURE_PROSTITUTE:
      case CREATURE_MAFIA_GOON:
      case CREATURE_THIEF:
      case CREATURE_MAFIA_HITMAN:
      case CREATURE_MAFIA_LADY:
      case CREATURE_MAFIA_DON:
      case CREATURE_MAFIA_YOYIMBO:
      case CREATURE_AGENCYASSASSIN:
      case CREATURE_BIKER:
        isCriminal = 1;
        issuper = 0;
        isccs = 0;
        isterravitae = 0;
      case CREATURE_MUTANT:
      case CREATURE_POWERSOLDIER:
      case CREATURE_SUPERHERO:
        isCriminal = 0;
        issuper = 1;
        isccs = 0;
        isterravitae = currenttype == CREATURE_SUPERHERO && recruit.align >= 0
            ? 1
            : 0;
      case CREATURE_SUPERCRIMINAL:
        isCriminal = 1;
        issuper = 1;
        isccs = 0;
        isterravitae = 0;
      case CREATURE_CCS_VIGILANTE:
      case CREATURE_CCS_MOLOTOV:
      case CREATURE_CCS_SNIPER:
      case CREATURE_HARDENED_VETERAN:
      case CREATURE_CCS_ARCHCONSERVATIVE:
        isCriminal = 0;
        issuper = 0;
        isccs = 1;
        isterravitae = 0;
      case CREATURE_SUPERMINION:
      case CREATURE_SUPERVILLAIN:
        isCriminal = 1;
        issuper = 1;
        isccs = 1;
        isterravitae = 0;
      case CREATURE_AMERINDIAN_SHAMAN:
      case CREATURE_TERRAVITAE_STUDENT:
      case CREATURE_TERRAVITAE_AGENT:
        isCriminal = 0;
        issuper = 0;
        isccs = 0;
        isterravitae = 1;
      case CREATURE_TERRAVITAE_SPOUSE:
      case CREATURE_TERRAVITAE_LEADER:
        isCriminal = 0;
        issuper = 0;
        isccs = 0;
        isterravitae = 2;
      default:
        isCriminal = 0;
        issuper = 0;
        isccs = 0;
        isterravitae = 0;
    }
    // Step 3: Get marriage chance
    switch (socialrank) {
      case Rank_destitute:
        spousechance = 250;
      case Rank_bluecoller:
        spousechance = 600;
      case Rank_academic:
        spousechance = 500;
      case Rank_military:
        spousechance = 400;
      case Rank_professional:
        spousechance = 700;
      case Rank_respected:
        spousechance = 800;
      case Rank_rich:
        spousechance = 750;
      default:
        spousechance = 0;
    }
    switch (recruit.align) {
      case ALIGN_LIBERAL:
        spousechance -= spousechance ~/ 4;
      case ALIGN_MODERATE:
        spousechance -= spousechance ~/ 8;
      default:
        break;
    }
    // 32 is the peak marriage age (younger and you are more likely to not be married yet - older and you are more likely to be divorced)
    if (recruit.age > 32) {
      spousechance = spousechance * (50 - (recruit.age - 32)) ~/ 50;
    } else {
      spousechance = spousechance * (50 - 2 * (32 - recruit.age)) ~/ 50;
    }
    if (isterravitae == 1) {
      spousechance *= 2;
    } else if (isterravitae == 2) {
      spousechance = 10000;
    } else if (currenttype == CREATURE_GROOM || currenttype == CREATURE_BRIDE) {
      spousechance *= 2;
    }
    if (recruit.flag & CREATUREFLAG_LOVESLAVE != 0) {
      switch (recruit.align) {
        case ALIGN_LIBERAL:
          spousechance ~/= 2;
        case ALIGN_MODERATE:
          spousechance = spousechance * 3 ~/ 8;
        case ALIGN_CONSERVATIVE:
          spousechance ~/= 4;
        default:
          break;
      }
    }
    // Step 4: Homosexuality: 20% chance of being gay (this is twice as high as the official "percentage"!)
    if (rng.draw(5) == 0) {
      isgay = 1;
    } else {
      isgay = 0;
    }
    if (isgay != 0 && laws[LAW_GAY] < 1 && isterravitae != 2) {
      return;
    }
    // Step 5: the deciding moment!
    if (rng.draw(1000) < spousechance) {
      // The recruit is married!
      spouse = Creature(this);
      for (;;) {
        // Step 5.1: determine the social rank of the spouse
        wantedrank = socialrank;
        while (rng.draw(4) == 0) {
          if (rng.draw(5) < 2 && wantedrank < Ranknum - 1) {
            wantedrank++;
          } else if (wantedrank > 0) {
            wantedrank--;
          }
        }
        // Step 5.2: populate the array of different classes.
        switch (wantedrank) {
          case Rank_destitute:
            professionarray[CREATURE_WORKER_SWEATSHOP] = 2;
            professionarray[CREATURE_WORKER_FACTORY_CHILD] = 1;
            professionarray[CREATURE_TEENAGER] = 5;
            professionarray[CREATURE_PRISONER] = 4;
            professionarray[CREATURE_HSDROPOUT] = 3;
            professionarray[CREATURE_BUM] = 7;
            professionarray[CREATURE_GANGMEMBER] = 2 + isCriminal * 4;
            professionarray[CREATURE_CRACKHEAD] = 2 + isCriminal * 4;
            professionarray[CREATURE_PROSTITUTE] = 1 + isCriminal * 2;
          case Rank_bluecoller:
            professionarray[CREATURE_BOUNCER] = 1;
            professionarray[CREATURE_SECURITYGUARD] = 2;
            professionarray[CREATURE_WORKER_SERVANT] = 3;
            professionarray[CREATURE_WORKER_JANITOR] = 4;
            professionarray[CREATURE_WORKER_FACTORY_NONUNION] = 5;
            professionarray[CREATURE_WORKER_SECRETARY] = 10;
            professionarray[CREATURE_WORKER_FACTORY_UNION] = 5;
            professionarray[CREATURE_COP] = 2;
            professionarray[CREATURE_SWAT] = 1;
            professionarray[CREATURE_DEATHSQUAD] =
                2 *
                (laws[LAW_POLICEBEHAVIOR] == -2 && laws[LAW_DEATHPENALTY] == -2
                    ? 1
                    : 0);
            professionarray[CREATURE_FIREFIGHTER] = 3;
            professionarray[CREATURE_GANGUNIT] =
                2 * (laws[LAW_POLICEBEHAVIOR] < 0 ? 1 : 0);
            professionarray[CREATURE_SEWERWORKER] = 2;
            professionarray[CREATURE_FASTFOODWORKER] = 4;
            professionarray[CREATURE_TELEMARKETER] = 3;
            professionarray[CREATURE_MAILMAN] = 3;
            professionarray[CREATURE_GARBAGEMAN] = 3;
            professionarray[CREATURE_CONSTRUCTIONWORKER] = 5;
            professionarray[CREATURE_AMATEURMAGICIAN] = 2;
            professionarray[CREATURE_HICK] = 8;
            professionarray[CREATURE_PRISONGUARD] = 1;
            professionarray[CREATURE_DANCER] = 3;
            professionarray[CREATURE_BIKER] = 4 + isCriminal;
            professionarray[CREATURE_TRUCKER] = 4;
            professionarray[CREATURE_TAXIDRIVER] = 4;
            professionarray[CREATURE_MUTANT] =
                2 * issuper +
                (laws[LAW_NUCLEARPOWER] == -2 &&
                        laws[LAW_POLLUTION] == -2 &&
                        LAW_POLLUTION != 2
                    ? 1
                    : 0) +
                (laws[LAW_POLLUTION] == -2 && laws[LAW_NUCLEARPOWER] == -2
                    ? 1
                    : 0);
            professionarray[CREATURE_BANK_TELLER] = 4;
            professionarray[CREATURE_AMERINDIAN_POLICE] = 2;
            professionarray[CREATURE_MAFIA_GOON] = 2 + 6 * isCriminal;
            professionarray[CREATURE_SUPERMINION] = 20 * isCriminal * issuper;
            professionarray[CREATURE_BAKER] = 2;
            professionarray[CREATURE_BARISTA] = 4;
          case Rank_academic:
            professionarray[CREATURE_COLLEGESTUDENT] = 20;
            professionarray[CREATURE_GRADUATESTUDENT] = 5;
            professionarray[CREATURE_TEACHER] = 5;
            professionarray[CREATURE_HIPPIE] = 7;
            professionarray[CREATURE_YOGAINSTRUCTOR] = 4;
            professionarray[CREATURE_MARTIALARTIST] = 3;
            professionarray[CREATURE_ATHLETE] = 2;
            professionarray[CREATURE_AMERINDIAN_SHAMAN] =
                laws[LAW_AMERINDIANS] > 0 ? 1 : 0;
            professionarray[CREATURE_TERRAVITAE_STUDENT] =
                terraVitaeHealth ~/ 2;
          case Rank_military:
            // Military we have to check if it steps up or down first
            if (rng.draw(2) == 0) {
              if (socialrank < wantedrank) {
                wantedrank -= 1;
                continue;
              } else if (socialrank > wantedrank) {
                wantedrank++;
                continue;
              }
            }
            professionarray[CREATURE_MERC] = 4;
            professionarray[CREATURE_SOLDIER] = 8;
            professionarray[CREATURE_CCS_VIGILANTE] = 4 * isccs;
            professionarray[CREATURE_CCS_MOLOTOV] = isccs;
            professionarray[CREATURE_CCS_SNIPER] = isccs;
            professionarray[CREATURE_MILITARYPOLICE] = 2;
            professionarray[CREATURE_SEAL] = 1;
            professionarray[CREATURE_MILITARYOFFICER] = 1;
            professionarray[CREATURE_POWERSOLDIER] =
                (laws[LAW_NUCLEARPOWER] == -2 ? 1 : 0) +
                (laws[LAW_MILITARY] == -2 ? 1 : 0);
          case Rank_professional:
            professionarray[CREATURE_SCIENTIST_LABTECH] = 3;
            professionarray[CREATURE_PRIEST] = 1;
            professionarray[CREATURE_ENGINEER] = 5;
            professionarray[CREATURE_CARSALESMAN] = 4;
            professionarray[CREATURE_OFFICEWORKER] = 7;
            professionarray[CREATURE_FOOTBALLCOACH] = 1;
            professionarray[CREATURE_CRITIC_ART] = 2;
            professionarray[CREATURE_CRITIC_MUSIC] = 2;
            professionarray[CREATURE_PROGRAMMER] = 5;
            professionarray[CREATURE_RETIREE] = 20;
            professionarray[CREATURE_PAINTER] = 1;
            professionarray[CREATURE_SCULPTOR] = 1;
            professionarray[CREATURE_AUTHOR] = 2;
            professionarray[CREATURE_PHOTOGRAPHER] = 1;
            professionarray[CREATURE_CAMERAMAN] = 3;
            professionarray[CREATURE_HAIRSTYLIST] = 3;
            professionarray[CREATURE_FASHIONDESIGNER] = 3;
            professionarray[CREATURE_CLERK] = 7;
            professionarray[CREATURE_THIEF] = 3;
            professionarray[CREATURE_NURSE] = 5;
            professionarray[CREATURE_PSYCHOLOGIST] = 4;
            professionarray[CREATURE_LOCKSMITH] = 3;
            professionarray[CREATURE_PLUMBER] = 4;
            professionarray[CREATURE_BARTENDER] = 3;
          case Rank_respected:
            professionarray[CREATURE_SCIENTIST_EMINENT] = 1;
            professionarray[CREATURE_CORPORATE_MANAGER] = 8;
            professionarray[CREATURE_JUDGE_LIBERAL] = 1;
            professionarray[CREATURE_JUDGE_CONSERVATIVE] = 1;
            professionarray[CREATURE_AGENT] = 1 + isccs + 2 * issuper;
            professionarray[CREATURE_LAWYER] = 4;
            professionarray[CREATURE_MUSICIAN] = 1;
            professionarray[CREATURE_MATHEMATICIAN] = 1;
            professionarray[CREATURE_CHEF] = 1;
            professionarray[CREATURE_EDUCATOR] =
                2 * (laws[LAW_PRISONS] == -2 ? 1 : 0);
            professionarray[CREATURE_VETERAN] = 2;
            professionarray[CREATURE_JOURNALIST] = 1;
            professionarray[CREATURE_DOCTOR] = 4;
            professionarray[CREATURE_SECRET_SERVICE] = 1;
            professionarray[CREATURE_MAFIA_HITMAN] = 4 * isCriminal;
            professionarray[CREATURE_MAFIA_LADY] = 4 * isCriminal;
            professionarray[CREATURE_MAFIA_YOYIMBO] = 2 * isCriminal;
            professionarray[CREATURE_SUPERHERO] = 10 * issuper;
            professionarray[CREATURE_SUPERCRIMINAL] =
                2 * issuper + 20 * issuper * isCriminal;
            professionarray[CREATURE_TERRAVITAE_AGENT] =
                1 + 2 * isterravitae + 8 * issuper * isterravitae;
            professionarray[CREATURE_TERRAVITAE_SPOUSE] =
                10 * (isterravitae == 1 ? 1 : 0);
          case Rank_rich:
            professionarray[CREATURE_CORPORATE_CEO] = 1;
            professionarray[CREATURE_LANDLORD] = 5;
            professionarray[CREATURE_RADIOPERSONALITY] = 1;
            professionarray[CREATURE_NEWSANCHOR] = 1;
            professionarray[CREATURE_SOCIALITE] = 10;
            professionarray[CREATURE_ACTOR] = 7;
            professionarray[CREATURE_CCS_ARCHCONSERVATIVE] = 4 * isccs;
            professionarray[CREATURE_BANK_MANAGER] = 4;
            professionarray[CREATURE_POLITICIAN] = 1;
            professionarray[CREATURE_MAFIA_DON] = 1 + isCriminal * 4;
            professionarray[CREATURE_AGENCYASSASSIN] =
                1 + isCriminal * 2 + issuper * 2;
            professionarray[CREATURE_DIRECTOR] += 2;
          default:
            break;
        }
        professionarray[CREATURE_AMERINDIAN_CITIZEN] =
            4 + 2 * laws[LAW_AMERINDIANS];
        // Step 5.3: most likely to be married to your own type.
        if (socialrank == wantedrank) {
          professionarray[recruit.type] += 15;
        }
        // Modifiers for Terra Vitae and spousechance
        if (isterravitae == 1) {
          professionarray[CREATURE_TERRAVITAE_SPOUSE] += 8;
        } else if (isterravitae == 2) {
          professionarray[CREATURE_TERRAVITAE_STUDENT] += 5;
          professionarray[CREATURE_TERRAVITAE_AGENT] += 5;
        }
        // Step 5.4: find the spouse's profession
        i = 0;
        randomint = 0;
        for (; i < CREATURENUM; i++) {
          randomint += professionarray[i];
        }
        randomint = rng.draw(randomint);
        for (i = 0; randomint >= 0; i++) {
          randomint -= professionarray[i];
        }
        matejob = i - 1;
        if (recruit.type == CREATURE_TERRAVITAE_LEADER) {
          matejob = CREATURE_TERRAVITAE_AGENT;
          isgay = 0;
        }
        // Step 5.5: make the mate
        await makeCreature(spouse, matejob);
        // Step 5.6: is the mate appropriate?
        // Step 5.6.1: Gender and sexual orientation
        if (isgay != 0) {
          if (spouse.genderLiberal != recruit.genderLiberal) {
            if (rng.draw(10) != 0) {
              continue;
            } else {
              spouse.genderLiberal = recruit.genderLiberal;
              spouse.genderConservative = recruit.genderConservative;
            }
          }
        } else {
          if (spouse.genderLiberal == recruit.genderLiberal) {
            if (rng.draw(10) != 0) {
              continue;
            } else if (recruit.genderLiberal == GENDER_MALE) {
              spouse.genderLiberal = spouse.genderConservative = GENDER_FEMALE;
            } else {
              spouse.genderLiberal = spouse.genderConservative = GENDER_MALE;
            }
          }
        }
        // Step 5.6.2: Age
        if ((spouse.age - recruit.age).abs() > rng.draw(20)) {
          continue;
        }
        // Step 5.7: If we've gotten here, then we've found Mr. or Mrs. Right!
        // Step 5.7.1: alignment
        await liberalize(spouse, false);
        // Step 5.7.2: contact id
        spouse.hireId = recruit.id;
        // Step 5.7.3: Name
        if (recruit.align == ALIGN_CONSERVATIVE) {
          samelastnamechance = 90;
        } else if (recruit.align == ALIGN_MODERATE) {
          samelastnamechance = 70;
        } else {
          samelastnamechance = 40;
        }
        if (isgay != 0) {
          samelastnamechance ~/= 2;
        }
        if (rng.draw(100) >= samelastnamechance) {
          spouse.nameCreature();
        } else {
          // A mononym has no surname to copy.
          i = recruit.properName.toString().indexOf(' ');
          lastName = recruit.properName.slice(
            i < 0 ? recruit.properName.length : i,
          );
          firstName(spouse.properName, spouse.genderLiberal);
          spouse.properName.append(lastName.toString());
          spouse.name.setText(spouse.properName.toString());
        }
        // Step 5.7.4: bookkeeping
        pool.add(spouse);
        spouse.flag |= CREATUREFLAG_LOVESLAVE;
        // Step 5.7.5: Base
        if (issleeper != 0) {
          spouse.flag |= CREATUREFLAG_SLEEPER;
        } else {
          spouse.location = spouse.base = recruit.location;
        }
        // Step 5.7.6: Announce!
        move(y, 0);
        addText(recruit.name);
        if (spouse.genderLiberal == GENDER_MALE) {
          addText("'s husband ");
        } else {
          addText("'s wife ");
        }
        addText(spouse.name);
        addText(" will join ");
        if (recruit.genderLiberal == GENDER_MALE) {
          addText("him ");
        } else {
          addText("her ");
        }
        addText("in the fight for liberalism!");
        await readKey();
        // Step 5.7.7: The recruit (of the spouse) may be guilty of adultery, etc.
        await checkForSexualCrimes(recruit, spouse, upperM);
        // Step 5.7.8: check for movies
        final movieprob = checkDateForMovieProbability(recruit, spouse, 1);
        final moviegenre = await getDatingMovieGenre(
          1,
          4,
          true,
          false,
          recruit,
          spouse,
        );
        final movieprotagonist = await getMovieViewForCreature(recruit);
        final moviesetting = await getMovieViewForCreature(spouse);
        await checkMovieInspiration(
          movieprob,
          moviegenre,
          movieprotagonist,
          moviesetting,
          ALIGN_LIBERAL,
          INSPIRATION_DATING,
          -1,
          1,
        );
        // Step 5.7.9: We are DONE!
        return;
      }
    }
  }

  List<String> _movieArguments(FixedText name, String prefix) {
    final command = name.toString();
    if (!command.startsWith(prefix)) return const [];
    final values = command.substring(prefix.length).trim();
    return values.isEmpty ? const [] : values.split(RegExp(r'\s+'));
  }

  Future<void> cheatCodeActivation(Creature? subject) async {
    int ischeatcode = 0;
    int i = 0;
    int j = 0;
    int funds = 0;
    int mybase = 0;
    int newview = 0;
    int newlaw = 0;
    final fundingAmount = FixedText(math.max(20, subject!.name.length + 1));
    final bad = FixedText(0);
    // Gives the character juice (up to 10x amount of juice given)
    if (subject.name.contains("Juice Me")) {
      for (i = 0; i < 20; i++) {
        fundingAmount[i] = 0;
      }
      for (i = 0; subject.name[i] != 0; i++) {
        if ("-0123456789".contains(
          String.fromCharCode(subject.name.bytes[i]),
        )) {
          for (
            j = 0;
            "-0123456789".contains(String.fromCharCode(subject.name.bytes[i]));
            i++, j++
          ) {
            fundingAmount[j] = subject.name[i];
          }
          funds = parseNumber(fundingAmount, bad);
          await readKey();
          if (bad[0] == 0) {
            ischeatcode = 1;
            addJuice(subject, funds, 10 * funds);
          }
        }
        if (ischeatcode != 0) {
          break;
        }
      }
    }
    // Clear the criminal record of the cheating character
    if (subject.name.contains("Clear My Name")) {
      ischeatcode = 1;
      for (i = 0; i < LAWFLAGNUM; i++) {
        subject.crimesSuspected[i] = 0;
      }
    }
    // Gives the character's age
    if (subject.name.contains("Set Age")) {
      for (i = 0; i < 20; i++) {
        fundingAmount[i] = 0;
      }
      for (i = 0; subject.name[i] != 0; i++) {
        if ("0123456789".contains(String.fromCharCode(subject.name.bytes[i]))) {
          for (
            j = 0;
            "0123456789".contains(String.fromCharCode(subject.name.bytes[i]));
            i++, j++
          ) {
            fundingAmount[j] = subject.name[i];
          }
          funds = parseNumber(fundingAmount, bad);
          if (bad[0] == 0) {
            ischeatcode = 1;
            subject.age = funds;
          }
        }
        if (ischeatcode != 0) {
          break;
        }
      }
    }
    // Adds funds to the LCS
    if (subject.name.contains("Embezzle")) {
      for (i = 0; i < 20; i++) {
        fundingAmount[i] = 0;
      }
      for (i = 0; subject.name[i] != 0; i++) {
        if ("-0123456789".contains(
          String.fromCharCode(subject.name.bytes[i]),
        )) {
          for (
            j = 0;
            "-0123456789".contains(String.fromCharCode(subject.name.bytes[i]));
            i++, j++
          ) {
            fundingAmount[j] = subject.name[i];
          }
          funds = parseNumber(fundingAmount, bad);
          if (bad[0] == 0) {
            ischeatcode = 1;
            ledger.addFunds(funds, INCOME_DONATIONS);
          }
        }
        if (ischeatcode != 0) {
          break;
        }
      }
    }
    // Triggers a siege on the subject's base (occurs the following day)
    if (subject.name.contains("Attack Me")) {
      ischeatcode = 1;
      mybase = subject.base;
      // Law enforcement and escalations
      if (subject.name.contains("Police") || subject.name.contains("Cops")) {
        locations[mybase].siege.timeuntillocated = 0;
        locations[mybase].siege.escalationstate = 0;
      } else if (subject.name.contains("National Guard")) {
        locations[mybase].siege.timeuntillocated = 0;
        locations[mybase].siege.escalationstate = 1;
      } else if (subject.name.contains("Army") ||
          subject.name.contains("Tank")) {
        locations[mybase].siege.timeuntillocated = 0;
        locations[mybase].siege.escalationstate = 2;
      } else if (subject.name.contains("Air Force") ||
          subject.name.contains("Navy") ||
          subject.name.contains("SEAL")) {
        locations[mybase].siege.timeuntillocated = 0;
        locations[mybase].siege.escalationstate = 3;
      } else if (subject.name.contains("Corps") ||
          subject.name.contains("Corporations") ||
          subject.name.contains("Mercs") ||
          subject.name.contains("Mercenaries")) {
        locations[mybase].siege.timeuntilcorps = -1;
        offendedCorps++;
      } else if (subject.name.contains("CCS") ||
          subject.name.contains("Conservative Crime Squad")) {
        if (endGameState == ENDGAME_NONE) {
          subject.name.setText("Activate CCS first");
          ischeatcode = 0;
        } else if (endGameState == ENDGAME_CCS_DEFEATED) {
          subject.name.setText("Resurrect CCS first");
          ischeatcode = 0;
        } else {
          locations[mybase].siege.timeuntilccs = 0;
        }
      } else if (subject.name.contains("CIA") ||
          subject.name.contains("Intelligence") ||
          subject.name.contains("Agents")) {
        locations[mybase].siege.timeuntilcia = 1;
        offendedCia++;
      } else if (subject.name.contains("AM Radio")) {
        ischeatcode = 1;
        amradioattacktarget = subject.location;
        offendedAmradio++;
      } else if (subject.name.contains("Cable")) {
        ischeatcode = 1;
        cablenewsattacktarget = subject.location;
        offendedCablenews++;
      } else if (subject.name.contains("Firemen")) {
        if (laws[LAW_FREESPEECH] != -2) {
          subject.name.setText("Conservatize Law Free Speech first");
          ischeatcode = 0;
        } else {
          offendedFiremen++;
          locations[mybase].siege.timeuntilfiremen = 1;
        }
      } else if (subject.name.contains("Church")) {
        ischeatcode = 1;
        churchattacktarget = subject.location;
        offendedChurch++;
      } else if (subject.name.contains("Superhero")) {
        ischeatcode = 1;
        offendedSuperheroes++;
        locations[mybase].siege.timeuntilsuperheroes = 1;
      } else if (subject.name.contains("Supercriminal")) {
        ischeatcode = 1;
        offendedSupercriminals++;
        locations[mybase].siege.timeuntilsupercriminals = 1;
      } else if (subject.name.contains("Mafia")) {
        ischeatcode = 1;
        offendedMafia++;
        contractedMafia++;
        locations[mybase].siege.timeuntilmafia = 1;
      } else if (subject.name.contains("Gang")) {
        ischeatcode = 1;
        offendedGangs++;
        contractedGangs++;
        locations[mybase].siege.timeuntilgangs = 1;
      } else if (subject.name.contains("TV") ||
          subject.name.contains("Terra Vitae")) {
        ischeatcode = 1;
        offendedTerravitae++;
        locations[mybase].siege.timeuntilterravitae = 1;
      } else if (subject.name.contains("ICA") ||
          subject.name.contains("Assassins")) {
        ischeatcode = 1;
        contractedIca++;
        locations[mybase].siege.timeuntilassassins = 1;
      } else if (subject.name.contains("Supervillain")) {
        ischeatcode = 1;
        locations[mybase].siege.timeuntilsupervillains = 1;
      } else if (subject.name.contains("Murderers")) {
        ischeatcode = 1;
        offendedMurderers++;
        locations[mybase].siege.timeuntilmurderers = 1;
      } else if (subject.name.contains("Sport") ||
          subject.name.contains("Athlete")) {
        ischeatcode = 1;
        offendedSportsteams++;
        locations[mybase].siege.timeuntilsportsteams = 1;
      } else if (subject.name.contains("Revolutionary") ||
          subject.name.contains("Rebel")) {
        ischeatcode = 1;
        locations[mybase].siege.timeuntilrevolutionaries = 1;
      } else {
        subject.name.setText("Bad cheat command: bad faction");
        ischeatcode = 0;
      }
    }
    // Pacifies the chosen faction, i.e. they will not attack the Liberal's safehouse. Some factions (i.e. police) may still attack other safehouses, though.
    if (subject.name.contains("Pacify")) {
      ischeatcode = 1;
      mybase = subject.base;
      // Law enforcement and escalations
      if (subject.name.contains("Police") ||
          subject.name.contains("Cops") ||
          subject.name.contains("National Guard") ||
          subject.name.contains("Army") ||
          subject.name.contains("Air Force") ||
          subject.name.contains("Navy")) {
        locations[mybase].siege.timeuntillocated = -1;
        locations[mybase].heat = 0;
      } else if (subject.name.contains("Corps") ||
          subject.name.contains("Corporations") ||
          subject.name.contains("Mercs") ||
          subject.name.contains("Mercenaries")) {
        locations[mybase].siege.timeuntilcorps = -1;
        offendedCorps = 0;
      } else if (subject.name.contains("CCS") ||
          subject.name.contains("Conservative Crime Squad")) {
        locations[mybase].siege.timeuntilccs = -1;
      } else if (subject.name.contains("CIA") ||
          subject.name.contains("Intelligence") ||
          subject.name.contains("Agents")) {
        locations[mybase].siege.timeuntilcia = -1;
        offendedCia = 0;
      } else if (subject.name.contains("Hicks")) {
        offendedAmradio = 0;
        offendedCablenews = 0;
      } else if (subject.name.contains("AM Radio")) {
        offendedAmradio = 0;
      } else if (subject.name.contains("Cable News")) {
        offendedCablenews = 0;
      } else if (subject.name.contains("Firemen")) {
        offendedFiremen = 0;
        locations[mybase].siege.timeuntilfiremen = -1;
      } else if (subject.name.contains("Assassins")) {
        contractedIca = 0;
        locations[mybase].siege.timeuntilassassins = -1;
      } else if (subject.name.contains("Church")) {
        offendedChurch = 0;
      } else if (subject.name.contains("Mafia")) {
        offendedMafia = 0;
        contractedMafia = 0;
        locations[mybase].siege.timeuntilmafia = -1;
      } else if (subject.name.contains("Gangs")) {
        offendedGangs = 0;
        contractedGangs = 0;
        locations[mybase].siege.timeuntilgangs = -1;
      } else if (subject.name.contains("Super Criminals")) {
        offendedSupercriminals = 0;
        locations[mybase].siege.timeuntilsupercriminals = -1;
      } else if (subject.name.contains("Super Hero")) {
        offendedSuperheroes = 0;
        locations[mybase].siege.timeuntilsuperheroes = -1;
      } else if (subject.name.contains("Supper Villain")) {
        locations[mybase].siege.timeuntilsupervillains = -1;
      } else if (subject.name.contains("Terra Vita")) {
        offendedTerravitae = 0;
        locations[mybase].siege.timeuntilterravitae = -1;
      } else if (subject.name.contains("Revolutionary") ||
          subject.name.contains("Rebel")) {
        locations[mybase].siege.timeuntilrevolutionaries = -1;
      } else {
        subject.name.setText("Bad cheat command: bad faction");
        ischeatcode = 0;
      }
    }
    // Liberalize, Conservatize, Moderate, or Stalinize a view
    if (subject.name.contains("View")) {
      if (subject.name.contains("Liberalize")) {
        ischeatcode = 1;
        newview = 100;
      } else if (subject.name.contains("Conservatize")) {
        ischeatcode = 1;
        newview = 0;
      } else if (subject.name.contains("Moderate")) {
        ischeatcode = 1;
        newview = 50;
      } else if (subject.name.contains("Stalinize")) {
        ischeatcode = 1;
        newview = 666;
      } else if (subject.name.contains("Green")) {
        ischeatcode = 1;
        newview = 100;
      } else if (subject.name.contains("Cyan")) {
        ischeatcode = 1;
        newview = 80;
      } else if (subject.name.contains("Blue")) {
        ischeatcode = 1;
        newview = 60;
      } else if (subject.name.contains("Yellow")) {
        ischeatcode = 1;
        newview = 40;
      } else if (subject.name.contains("Magenta")) {
        ischeatcode = 1;
        newview = 20;
      } else if (subject.name.contains("Red")) {
        ischeatcode = 1;
        newview = 0;
      } else {
        subject.name.setText("Bad cheat command: bad view direction");
        ischeatcode = 0;
        newview = 50;
      }
      if (ischeatcode != 0) {
        if (subject.name.contains("Gay")) {
          attitude[VIEW_GAY] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_GAY, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Death Penalty")) {
          attitude[VIEW_DEATHPENALTY] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_DEATHPENALTY, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Tax")) {
          attitude[VIEW_TAXES] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_TAXES, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Nuclear")) {
          attitude[VIEW_NUCLEARPOWER] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_NUCLEARPOWER, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Animal")) {
          attitude[VIEW_ANIMALRESEARCH] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_ANIMALRESEARCH, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Police")) {
          attitude[VIEW_POLICEBEHAVIOR] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_POLICEBEHAVIOR, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Food")) {
          attitude[VIEW_FOOD] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_FOOD, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Human Rights") ||
            subject.name.contains("Torture")) {
          attitude[VIEW_TORTURE] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_TORTURE, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Intelligence") ||
            subject.name.contains("Privacy")) {
          attitude[VIEW_INTELLIGENCE] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_INTELLIGENCE, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Speech")) {
          attitude[VIEW_FREESPEECH] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_FREESPEECH, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Flag Burning") ||
            subject.name.contains("Patriotism")) {
          attitude[VIEW_PATRIOTISM] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_PATRIOTISM, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Genetics")) {
          attitude[VIEW_GENETICS] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_GENETICS, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Justices")) {
          attitude[VIEW_JUSTICES] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_JUSTICES, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Gun Control")) {
          attitude[VIEW_GUNCONTROL] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_GUNCONTROL, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Labor") ||
            subject.name.contains("Sweatshop")) {
          attitude[VIEW_SWEATSHOPS] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_SWEATSHOPS, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Pollution")) {
          attitude[VIEW_POLLUTION] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_POLLUTION, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Corporate")) {
          attitude[VIEW_CORPORATECULTURE] =
              (newview != 666
                      ? newview
                      : 100 *
                            (stalinView(VIEW_CORPORATECULTURE, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("CEO") ||
            subject.name.contains("Salary")) {
          attitude[VIEW_CEOSALARY] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_CEOSALARY, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Women")) {
          attitude[VIEW_WOMEN] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_WOMEN, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Abortion") ||
            subject.name.contains("Sex")) {
          attitude[VIEW_SEXUALFREEDOM] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_SEXUALFREEDOM, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Athletic")) {
          attitude[VIEW_ATHLETICS] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_ATHLETICS, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Civil Rights")) {
          attitude[VIEW_CIVILRIGHTS] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_CIVILRIGHTS, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Drugs")) {
          attitude[VIEW_DRUGS] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_DRUGS, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Immigration")) {
          attitude[VIEW_IMMIGRATION] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_IMMIGRATION, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Military")) {
          attitude[VIEW_MILITARY] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_MILITARY, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("UN") ||
            subject.name.contains("United")) {
          attitude[VIEW_UNITEDNATIONS] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_UNITEDNATIONS, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Prison")) {
          attitude[VIEW_PRISONS] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_PRISONS, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Election")) {
          attitude[VIEW_ELECTIONS] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_ELECTIONS, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Biodiversity")) {
          attitude[VIEW_BIODIVERSITY] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_BIODIVERSITY, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Religi")) {
          attitude[VIEW_RELIGION] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_RELIGION, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Indians") ||
            subject.name.contains("Amerindians") ||
            subject.name.contains("Native Americans")) {
          attitude[VIEW_AMERINDIANS] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_AMERINDIANS, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Super")) {
          attitude[VIEW_SUPERHUMANS] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_SUPERHUMANS, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("AM Radio")) {
          attitude[VIEW_AMRADIO] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_AMRADIO, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("Cable")) {
          attitude[VIEW_CABLENEWS] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_CABLENEWS, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("LCS Pos")) {
          attitude[VIEW_LIBERALCRIMESQUADPOS] =
              (newview != 666
                      ? newview
                      : 100 *
                            (stalinView(VIEW_LIBERALCRIMESQUADPOS, false)
                                ? 1
                                : 0))
                  .toSigned(16);
        } else if (subject.name.contains("LCS Power")) {
          attitude[VIEW_LIBERALCRIMESQUAD] =
              (newview != 666
                      ? newview
                      : 100 *
                            (stalinView(VIEW_LIBERALCRIMESQUAD, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("CCS")) {
          attitude[VIEW_CONSERVATIVECRIMESQUAD] =
              (newview != 666
                      ? newview
                      : 100 *
                            (stalinView(VIEW_CONSERVATIVECRIMESQUAD, false)
                                ? 1
                                : 0))
                  .toSigned(16);
        } else if (subject.name.contains("TV") ||
            subject.name.contains("Terra Vitae")) {
          attitude[VIEW_TERRAVITAE] =
              (newview != 666
                      ? newview
                      : 100 * (stalinView(VIEW_TERRAVITAE, false) ? 1 : 0))
                  .toSigned(16);
        } else if (subject.name.contains("All")) {
          for (i = 0; i < VIEWNUM; i++) {
            attitude[i] =
                (newview != 666
                        ? newview
                        : 100 * (stalinView(i, false) ? 1 : 0))
                    .toSigned(16);
          }
        } else {
          subject.name.setText("Bad cheat command: bad view");
          ischeatcode = 0;
        }
      }
    }
    // Move a law one step toward L+, C+, Moderate, or Stalinist
    if (subject.name.contains("Legislate")) {
      if (subject.name.contains("Liberalize") ||
          subject.name.contains(String.fromCharCode(Key.plus))) {
        ischeatcode = 1;
        newview = 1;
      } else if (subject.name.contains("Conservatize") ||
          subject.name.contains(String.fromCharCode(Key.minus))) {
        ischeatcode = 1;
        newview = -1;
      } else if (subject.name.contains("Moderate") ||
          subject.name.contains(String.fromCharCode(Key.minus))) {
        ischeatcode = 1;
        newview = 0;
      } else if (subject.name.contains("Stalinize") ||
          subject.name.contains(String.fromCharCode(Key.minus))) {
        ischeatcode = 1;
        newview = 666;
      } else {
        subject.name.setText("Bad cheat command: bad law direction");
        ischeatcode = 0;
        newview = 0;
      }
      if (ischeatcode != 0) {
        if (subject.name.contains("Sexual")) {
          newlaw = LAW_SEXUALFREEDOM;
        } else if (subject.name.contains("Animal")) {
          newlaw = LAW_ANIMALRESEARCH;
        } else if (subject.name.contains("Police")) {
          newlaw = LAW_POLICEBEHAVIOR;
        } else if (subject.name.contains("Death Penalty")) {
          newlaw = LAW_DEATHPENALTY;
        } else if (subject.name.contains("Privacy")) {
          newlaw = LAW_PRIVACY;
        } else if (subject.name.contains("Nuclear Power")) {
          newlaw = LAW_NUCLEARPOWER;
        } else if (subject.name.contains("Pollution")) {
          newlaw = LAW_POLLUTION;
        } else if (subject.name.contains("Labor")) {
          newlaw = LAW_LABOR;
        } else if (subject.name.contains("Gay")) {
          newlaw = LAW_GAY;
        } else if (subject.name.contains("Corporate")) {
          newlaw = LAW_CORPORATE;
        } else if (subject.name.contains("Speech")) {
          newlaw = LAW_FREESPEECH;
        } else if (subject.name.contains("Flag Burning")) {
          newlaw = LAW_FLAGBURNING;
        } else if (subject.name.contains("Gun Control")) {
          newlaw = LAW_GUNCONTROL;
        } else if (subject.name.contains("Tax")) {
          newlaw = LAW_TAX;
        } else if (subject.name.contains("Women")) {
          newlaw = LAW_WOMEN;
        } else if (subject.name.contains("Civil Rights")) {
          newlaw = LAW_CIVILRIGHTS;
        } else if (subject.name.contains("Drugs")) {
          newlaw = LAW_DRUGS;
        } else if (subject.name.contains("Immigration")) {
          newlaw = LAW_IMMIGRATION;
        } else if (subject.name.contains("Elections")) {
          newlaw = LAW_ELECTIONS;
        } else if (subject.name.contains("Military")) {
          newlaw = LAW_MILITARY;
        } else if (subject.name.contains("United") ||
            subject.name.contains("UN")) {
          newlaw = LAW_UNITEDNATIONS;
        } else if (subject.name.contains("Prison")) {
          newlaw = LAW_PRISONS;
        } else if (subject.name.contains("Human Rights") ||
            subject.name.contains("Torture")) {
          newlaw = LAW_ANIMALRESEARCH;
        } else if (subject.name.contains("Biodiversity")) {
          newlaw = LAW_BIODIVERSITY;
        } else if (subject.name.contains("Religio")) {
          newlaw = LAW_RELIGION;
        } else if (subject.name.contains("Indians") ||
            subject.name.contains("Amerindians") ||
            subject.name.contains("Native Americans")) {
          newlaw = LAW_AMERINDIANS;
        } else if (subject.name.contains("Super")) {
          newlaw = LAW_SUPERHUMANS;
        } else if (subject.name.contains("All")) {
          newlaw = LAWNUM;
        } else {
          subject.name.setText("Bad cheat command: bad law");
          ischeatcode = 0;
        }
        if (ischeatcode != 0) {
          if (newlaw == LAWNUM) {
            for (newlaw = 0; newlaw < LAWNUM; newlaw++) {
              if (newview == 666) {
                laws[newlaw] += 2 * (stalinView(newlaw, true) ? 1 : 0) - 1;
              } else if (newview == 0) {
                if (laws[newlaw] > 0) {
                  laws[newlaw]--;
                }
                if (laws[newlaw] < 0) {
                  laws[newlaw]++;
                }
              } else {
                laws[newlaw] += newview;
              }
              laws[newlaw] = (laws[newlaw] < -2 ? -2 : laws[newlaw]).toSigned(
                16,
              );
              laws[newlaw] = (laws[newlaw] > 2 ? 2 : laws[newlaw]).toSigned(16);
            }
          } else {
            if (newview == 666) {
              laws[newlaw] += 2 * (stalinView(newlaw, true) ? 1 : 0) - 1;
            } else if (newview == 0) {
              if (laws[newlaw] > 0) {
                laws[newlaw]--;
              }
              if (laws[newlaw] < 0) {
                laws[newlaw]++;
              }
            } else {
              laws[newlaw] += newview;
            }
            laws[newlaw] = (laws[newlaw] < -2 ? -2 : laws[newlaw]).toSigned(16);
            laws[newlaw] = (laws[newlaw] > 2 ? 2 : laws[newlaw]).toSigned(16);
          }
        }
      }
    }
    // Disbands the CCS. The CCS will be back if public opinion gets liberal enough.
    if (subject.name.contains("Dissolve CCS")) {
      ischeatcode = 1;
      endGameState = ENDGAME_NONE;
      ccsExposure = CCSEXPOSURE_NONE;
    }
    // Increases the activity of the CCS. Do this too many times and it will defeat the CCS!
    if (subject.name.contains("Activate CCS")) {
      ischeatcode = 1;
      endGameState++;
    }
    if (subject.name.contains("Force Elections")) {
      int electhouse = 0;
      int electsenate = 0;
      int electpresident = 0;
      ischeatcode = 1;
      if (subject.name.contains("Senate")) {
        electsenate = 1;
      }
      if (subject.name.contains("House")) {
        electhouse = 1;
      }
      if (subject.name.contains("Pres")) {
        electpresident = 1;
      }
      autoElection = 1 + 2 * electhouse + 4 * electsenate + 8 * electpresident;
    }
    // Induces congress to act on legislation.
    if (subject.name.contains("Force Congress")) {
      ischeatcode = 1;
      autoCongress = 1;
    }
    // Induces the supreme court to hear cases. Modifiers will either force the court to replace a justice, or prevent it.
    if (subject.name.contains("Force Court")) {
      ischeatcode = 1;
      if (subject.name.contains("Stasis")) {
        autoCourt = 2;
      } else if (subject.name.contains("Change")) {
        autoCourt = 3;
      } else {
        autoCourt = 1;
      }
    }
    // Biases elections. Enter the type of election to bias, as well as the alignment (liberal vs conservative or Stalinist vs libertarian)
    if (subject.name.contains("Bias")) {
      for (i = 0; subject.name[i] != 0; i++) {
        if ("-0123456789".contains(
          String.fromCharCode(subject.name.bytes[i]),
        )) {
          for (
            j = 0;
            "-0123456789".contains(String.fromCharCode(subject.name.bytes[i]));
            i++, j++
          ) {
            fundingAmount[j] = subject.name[i];
          }
          newview = parseNumber(fundingAmount, bad);
          if (bad[0] == 0) {
            ischeatcode = 1;
          }
        }
        if (ischeatcode != 0) {
          break;
        }
      }
      if (ischeatcode == 0) {
        subject.name.setText("Bad bias string (no magnitude number)");
        return;
      }
      // Biases house elections
      if (subject.name.contains("House")) {
        if (subject.name.contains("Stalin")) {
          houseStalin = newview;
        } else {
          houseLiberal = newview;
        }
      } else if (subject.name.contains("Senate")) {
        if (subject.name.contains("Stalin")) {
          senateStalin = newview;
        } else {
          senateLiberal = newview;
        }
      } else if (subject.name.contains("Primary")) {
        // Biases the liberal party's primary
        if (subject.name.contains("Liberal")) {
          primaryLiberal = newview;
        } else if (subject.name.contains("Conservative")) {
          primaryConservative = newview;
        }
      } else if (subject.name.contains("President")) {
        if (subject.name.contains("Stalin")) {
          presStalin = newview;
        } else {
          presLiberal = newview;
        }
      } else if (subject.name.contains("Court")) {
        if (subject.name.contains("Stalin")) {
          courtStalin = newview;
        } else {
          courtLiberal = newview;
        }
      } else {
        subject.name.setText(
          "Bad bias string (no appropriate election to bias)",
        );
        return;
      }
    }
    // Switch the game in or out of Stalin mode
    if (subject.name.contains("Stalin Mode On")) {
      ischeatcode = 1;
      stalinMode = true;
    } else if (subject.name.contains("Stalin Mode Off")) {
      ischeatcode = 1;
      stalinMode = false;
    }
    // Makes the CCS attack a location and generate a news story
    if (subject.name.contains("CCS Strike")) {
      int target = 0;
      int survival = 0;
      int spin = 0;
      ischeatcode = 1;
      if (subject.name.contains("Shelter")) {
        target = SITE_RESIDENTIAL_SHELTER;
      } else if (subject.name.contains("Projects")) {
        target = SITE_RESIDENTIAL_TENEMENT;
      } else if (subject.name.contains("Apartment")) {
        target = SITE_RESIDENTIAL_APARTMENT;
      } else if (subject.name.contains("Condo")) {
        target = SITE_RESIDENTIAL_APARTMENT_UPSCALE;
      } else if (subject.name.contains("Cosmetics")) {
        target = SITE_LABORATORY_COSMETICS;
      } else if (subject.name.contains("Genetics")) {
        target = SITE_LABORATORY_GENETIC;
      } else if (subject.name.contains("Police")) {
        target = SITE_GOVERNMENT_POLICESTATION;
      } else if (subject.name.contains("Court")) {
        target = SITE_GOVERNMENT_COURTHOUSE;
      } else if (subject.name.contains("Prison")) {
        target = SITE_GOVERNMENT_PRISON;
      } else if (subject.name.contains("Intelligence")) {
        target = SITE_GOVERNMENT_INTELLIGENCEHQ;
      } else if (subject.name.contains("Fire")) {
        target = SITE_GOVERNMENT_FIRESTATION;
      } else if (subject.name.contains("Sweatshop") ||
          subject.name.contains("Textile")) {
        target = SITE_INDUSTRY_SWEATSHOP;
      } else if (subject.name.contains("Factory")) {
        target = SITE_INDUSTRY_POLLUTER;
      } else if (subject.name.contains("Nuclear")) {
        target = SITE_INDUSTRY_NUCLEAR;
      } else if (subject.name.contains("Corporate HQ")) {
        target = SITE_CORPORATE_HEADQUARTERS;
      } else if (subject.name.contains("Corporate House") ||
          subject.name.contains("CEO House")) {
        target = SITE_CORPORATE_HOUSE;
      } else if (subject.name.contains("AM Radio")) {
        target = SITE_MEDIA_AMRADIO;
      } else if (subject.name.contains("Cable")) {
        target = SITE_MEDIA_CABLENEWS;
      } else if (subject.name.contains("Juice Bar")) {
        target = SITE_BUSINESS_JUICEBAR;
      } else if (subject.name.contains("Gentlemen")) {
        target = SITE_BUSINESS_CIGARBAR;
      } else if (subject.name.contains("Latte")) {
        target = SITE_BUSINESS_LATTESTAND;
      } else if (subject.name.contains("Coop") ||
          subject.name.contains("Co-op")) {
        target = SITE_BUSINESS_VEGANCOOP;
      } else if (subject.name.contains("Internet")) {
        target = SITE_BUSINESS_INTERNETCAFE;
      } else if (subject.name.contains("Park")) {
        target = SITE_OUTDOOR_PUBLICPARK;
      } else if (subject.name.contains("Army")) {
        target = SITE_GOVERNMENT_ARMYBASE;
      } else if (subject.name.contains("Bank")) {
        target = SITE_BUSINESS_BANK;
      } else if (subject.name.contains("White")) {
        target = SITE_GOVERNMENT_WHITE_HOUSE;
      } else if (subject.name.contains("Super")) {
        target = SITE_LABORATORY_SUPERHERO;
      } else if (subject.name.contains("Reservation")) {
        target = SITE_RESIDENTIAL_RESERVATION;
      } else if (subject.name.contains("Mansion")) {
        target = SITE_RESIDENTIAL_MAFIA;
      } else if (subject.name.contains("Terra Vitae Office") ||
          subject.name.contains("TV Office")) {
        target = SITE_BUSINESS_TERRAVITAE;
      } else if (subject.name.contains("Terra Vitae House") ||
          subject.name.contains("TV House") ||
          subject.name.contains("Vivian Pines")) {
        target = SITE_RESIDENTIAL_TERRAVITAE;
      } else if (subject.name.contains("Church")) {
        target = SITE_BUSINESS_CHURCH;
      } else if (subject.name.contains("Plaza")) {
        target = SITE_OUTDOOR_PLAZA;
      } else if (subject.name.contains("Wilderness")) {
        target = SITE_OUTDOOR_WILDERNESS;
      } else {
        ischeatcode = 0;
        subject.name.setText("Bad location name");
      }
      if (ischeatcode != 0) {
        if (subject.name.contains(String.fromCharCode(Key.plus))) {
          spin = 1;
        } else if (subject.name.contains(String.fromCharCode(Key.minus))) {
          spin = -1;
        } else {
          spin = 1 - 2 * (rng.draw(10) == 0 ? 1 : 0);
        }
        if (subject.name.contains(String.fromCharCode(Key.num1))) {
          survival = 1;
        } else if (subject.name.contains(String.fromCharCode(Key.num0))) {
          survival = 0;
        } else {
          survival = 1 - 2 * (rng.draw(10) == 0 ? 1 : 0);
        }
        newsStories.add(
          (await ccsStrikesPlotStory(
            target,
            locations[subject.location].city,
            survival,
            spin,
          ))!,
        );
      }
    }
    // Moves a liberal to a different safehouse
    if (subject.name.contains("Move Me")) {
      int target = 0;
      int targetcity = 0;
      ischeatcode = 1;
      if (subject.name.contains("Shelter")) {
        target = SITE_RESIDENTIAL_SHELTER;
      } else if (subject.name.contains("Projects")) {
        target = SITE_RESIDENTIAL_TENEMENT;
      } else if (subject.name.contains("Apartment")) {
        target = SITE_RESIDENTIAL_APARTMENT;
      } else if (subject.name.contains("Condo")) {
        target = SITE_RESIDENTIAL_APARTMENT_UPSCALE;
      } else if (subject.name.contains("Cosmetics")) {
        target = SITE_LABORATORY_COSMETICS;
      } else if (subject.name.contains("Genetics")) {
        target = SITE_LABORATORY_GENETIC;
      } else if (subject.name.contains("Police")) {
        target = SITE_GOVERNMENT_POLICESTATION;
      } else if (subject.name.contains("Court")) {
        target = SITE_GOVERNMENT_COURTHOUSE;
      } else if (subject.name.contains("Prison")) {
        target = SITE_GOVERNMENT_PRISON;
      } else if (subject.name.contains("Intelligence")) {
        target = SITE_GOVERNMENT_INTELLIGENCEHQ;
      } else if (subject.name.contains("Fire")) {
        target = SITE_GOVERNMENT_FIRESTATION;
      } else if (subject.name.contains("Sweatshop") ||
          subject.name.contains("Textile")) {
        target = SITE_INDUSTRY_SWEATSHOP;
      } else if (subject.name.contains("Factory")) {
        target = SITE_INDUSTRY_POLLUTER;
      } else if (subject.name.contains("Nuclear")) {
        target = SITE_INDUSTRY_NUCLEAR;
      } else if (subject.name.contains("Corporate HQ")) {
        target = SITE_CORPORATE_HEADQUARTERS;
      } else if (subject.name.contains("Corporate House") ||
          subject.name.contains("CEO House")) {
        target = SITE_CORPORATE_HOUSE;
      } else if (subject.name.contains("AM Radio")) {
        target = SITE_MEDIA_AMRADIO;
      } else if (subject.name.contains("Cable")) {
        target = SITE_MEDIA_CABLENEWS;
      } else if (subject.name.contains("Juice Bar")) {
        target = SITE_BUSINESS_JUICEBAR;
      } else if (subject.name.contains("Gentlemen")) {
        target = SITE_BUSINESS_CIGARBAR;
      } else if (subject.name.contains("Latte")) {
        target = SITE_BUSINESS_LATTESTAND;
      } else if (subject.name.contains("Coop") ||
          subject.name.contains("Co-op")) {
        target = SITE_BUSINESS_VEGANCOOP;
      } else if (subject.name.contains("Internet")) {
        target = SITE_BUSINESS_INTERNETCAFE;
      } else if (subject.name.contains("Park")) {
        target = SITE_OUTDOOR_PUBLICPARK;
      } else if (subject.name.contains("Warehouse")) {
        target = SITE_INDUSTRY_WAREHOUSE;
      } else if (subject.name.contains("Army")) {
        target = SITE_GOVERNMENT_ARMYBASE;
      } else if (subject.name.contains("Bank")) {
        target = SITE_BUSINESS_BANK;
      } else if (subject.name.contains("White")) {
        target = SITE_GOVERNMENT_WHITE_HOUSE;
      } else if (subject.name.contains("Super")) {
        target = SITE_LABORATORY_SUPERHERO;
      } else if (subject.name.contains("Reservation")) {
        target = SITE_RESIDENTIAL_RESERVATION;
      } else if (subject.name.contains("Mansion")) {
        target = SITE_RESIDENTIAL_MAFIA;
      } else if (subject.name.contains("Terra Vitae Office") ||
          subject.name.contains("TV Office")) {
        target = SITE_BUSINESS_TERRAVITAE;
      } else if (subject.name.contains("Terra Vitae House") ||
          subject.name.contains("TV House") ||
          subject.name.contains("Vivian Pines")) {
        target = SITE_RESIDENTIAL_TERRAVITAE;
      } else if (subject.name.contains("Church")) {
        target = SITE_BUSINESS_CHURCH;
      } else if (subject.name.contains("Plaza")) {
        target = SITE_OUTDOOR_PLAZA;
      } else if (subject.name.contains("Wilderness")) {
        target = SITE_OUTDOOR_WILDERNESS;
      } else {
        ischeatcode = 0;
        subject.name.setText("Bad location name");
      }
      if (ischeatcode != 0 && multipleCityMode) {
        if (subject.name.contains("Seattle")) {
          targetcity = SITE_CITY_SEATTLE;
        } else if (subject.name.contains("Los Angeles")) {
          targetcity = SITE_CITY_LOS_ANGELES;
        } else if (subject.name.contains("New York")) {
          targetcity = SITE_CITY_NEW_YORK;
        } else if (subject.name.contains("Chicago")) {
          targetcity = SITE_CITY_CHICAGO;
        } else if (subject.name.contains("Detroit")) {
          targetcity = SITE_CITY_DETROIT;
        } else if (subject.name.contains("Atlanta")) {
          targetcity = SITE_CITY_ATLANTA;
        } else if (subject.name.contains("Miami")) {
          targetcity = SITE_CITY_MIAMI;
        } else if (subject.name.contains("Washington")) {
          targetcity = SITE_CITY_WASHINGTON_DC;
        } else if (subject.name.contains("Wilderness")) {
          targetcity = SITE_CITY_NOCITY;
        } else {
          ischeatcode = 0;
          subject.name.setText("Bad city name");
        }
      } else {
        targetcity = -1;
      }
      if (ischeatcode != 0) {
        subject.location = findSiteIndexInCity(target, targetcity);
        subject.base = subject.location;
        if (subject.flag & CREATUREFLAG_SLEEPER != 0) {
          subject.workLocation = subject.location;
        }
      }
    }
    // Makes the liberal a sleeper
    if (subject.name.contains("Sleeperize Me")) {
      ischeatcode = 1;
      subject.flag |= CREATUREFLAG_SLEEPER;
    }
    // Give the liberal a spouse
    if (subject.name.contains("Marry Me")) {
      final myloveslaves = loveSlaves(subject);
      ischeatcode = 1;
      while (loveSlaves(subject) == myloveslaves) {
        if (subject.flag & CREATUREFLAG_SLEEPER != 0) {
          await seekRecruitSpouse(subject, 1, 20);
        } else {
          await seekRecruitSpouse(subject, 0, 20);
        }
      }
    }
    // Creates a superhero and attaches it to the player.
    if (subject.name.contains("Test Super")) {
      ischeatcode = 1;
      await mtAddCharacterThread(subject, "Test Super", 0);
    }
    if (subject.name.contains("Test Assassin")) {
      ischeatcode = 1;
      await mtAddCharacterThread(subject, "Test Assassin", 0);
    }
    // Alters the background influence on a view
    if (subject.name.contains("Background")) {
      ischeatcode = 1;
      int viewid = 0;
      int i = 0;
      int j = 0;
      int value = 0;
      final bad = FixedText(0);
      final numberString = FixedText(math.max(10, subject.name.length + 1));
      for (i = 0; i < 10; i++) {
        numberString[i] = 0;
      }
      if (subject.name.contains("Gay")) {
        viewid = VIEW_GAY;
      } else if (subject.name.contains("Death Penalty")) {
        viewid = VIEW_DEATHPENALTY;
      } else if (subject.name.contains("Tax")) {
        viewid = VIEW_TAXES;
      } else if (subject.name.contains("Nuclear")) {
        viewid = VIEW_NUCLEARPOWER;
      } else if (subject.name.contains("Animal")) {
        viewid = VIEW_ANIMALRESEARCH;
      } else if (subject.name.contains("Police")) {
        viewid = VIEW_POLICEBEHAVIOR;
      } else if (subject.name.contains("Food")) {
        viewid = VIEW_FOOD;
      } else if (subject.name.contains("Human Rights") ||
          subject.name.contains("Torture")) {
        viewid = VIEW_TORTURE;
      } else if (subject.name.contains("Intelligence") ||
          subject.name.contains("Privacy")) {
        viewid = VIEW_INTELLIGENCE;
      } else if (subject.name.contains("Speech")) {
        viewid = VIEW_FREESPEECH;
      } else if (subject.name.contains("Flag Burning") ||
          subject.name.contains("Patriotism")) {
        viewid = VIEW_PATRIOTISM;
      } else if (subject.name.contains("Genetics")) {
        viewid = VIEW_GENETICS;
      } else if (subject.name.contains("Justices")) {
        viewid = VIEW_JUSTICES;
      } else if (subject.name.contains("Gun Control")) {
        viewid = VIEW_GUNCONTROL;
      } else if (subject.name.contains("Labor") ||
          subject.name.contains("Sweatshop")) {
        viewid = VIEW_SWEATSHOPS;
      } else if (subject.name.contains("Pollution")) {
        viewid = VIEW_POLLUTION;
      } else if (subject.name.contains("Corporate")) {
        viewid = VIEW_CORPORATECULTURE;
      } else if (subject.name.contains("CEO") ||
          subject.name.contains("Salary")) {
        viewid = VIEW_CEOSALARY;
      } else if (subject.name.contains("Women")) {
        viewid = VIEW_WOMEN;
      } else if (subject.name.contains("Abortion") ||
          subject.name.contains("Sex")) {
        viewid = VIEW_SEXUALFREEDOM;
      } else if (subject.name.contains("Athletic")) {
        viewid = VIEW_ATHLETICS;
      } else if (subject.name.contains("Civil Rights")) {
        viewid = VIEW_CIVILRIGHTS;
      } else if (subject.name.contains("Drugs")) {
        viewid = VIEW_DRUGS;
      } else if (subject.name.contains("Immigration")) {
        viewid = VIEW_IMMIGRATION;
      } else if (subject.name.contains("Military")) {
        viewid = VIEW_MILITARY;
      } else if (subject.name.contains("United") ||
          subject.name.contains("UN")) {
        viewid = VIEW_UNITEDNATIONS;
      } else if (subject.name.contains("Prison")) {
        viewid = VIEW_PRISONS;
      } else if (subject.name.contains("Election")) {
        viewid = VIEW_ELECTIONS;
      } else if (subject.name.contains("Biodiversity")) {
        viewid = VIEW_BIODIVERSITY;
      } else if (subject.name.contains("Religi")) {
        viewid = VIEW_RELIGION;
      } else if (subject.name.contains("Indians") ||
          subject.name.contains("Amerindians") ||
          subject.name.contains("Native Americans")) {
        viewid = VIEW_AMERINDIANS;
      } else if (subject.name.contains("Super")) {
        viewid = VIEW_SUPERHUMANS;
      } else if (subject.name.contains("AM Radio")) {
        viewid = VIEW_AMRADIO;
      } else if (subject.name.contains("Cable")) {
        viewid = VIEW_CABLENEWS;
      } else if (subject.name.contains("LCS Pos")) {
        viewid = VIEW_LIBERALCRIMESQUADPOS;
      } else if (subject.name.contains("LCS Power")) {
        viewid = VIEW_LIBERALCRIMESQUAD;
      } else if (subject.name.contains("CCS")) {
        viewid = VIEW_CONSERVATIVECRIMESQUAD;
      } else if (subject.name.contains("TV") ||
          subject.name.contains("Terra Vitae")) {
        viewid = VIEW_TERRAVITAE;
      } else if (subject.name.contains("All")) {
        viewid = VIEW_MOOD;
      } else if (subject.name.contains("Stalin")) {
        viewid = VIEW_STALIN;
      } else {
        subject.name.setText("Bad cheat command: bad view");
        ischeatcode = 0;
      }
      if (ischeatcode != 0) {
        for (i = 0; subject.name[i] != 0; i++) {
          if ("1234567890-".contains(
            String.fromCharCode(subject.name.bytes[i]),
          )) {
            break;
          }
        }
        if (i == subject.name.length) {
          subject.name.setText("Bad cheat command: no influence value given");
          ischeatcode = 0;
        }
        if (ischeatcode != 0) {
          for (
            j = 0;
            "1234567890-".contains(String.fromCharCode(subject.name.bytes[i]));
            i++, j++
          ) {
            numberString[j] = subject.name[i];
          }
        }
        value = parseNumber(numberString, bad);
        if (bad[0] != 0) {
          subject.name.setText(
            formatText("Bad cheat command: value %s not readable", [
              numberString,
            ]),
          );
          ischeatcode = 0;
        }
      }
      if (ischeatcode != 0) {
        if (viewid >= 0) {
          backgroundLiberalInfluence[viewid] += value;
        } else if (viewid == VIEW_MOOD) {
          for (i = 0; i < VIEWNUM; i++) {
            backgroundLiberalInfluence[i] += value;
          }
        } else if (viewid == VIEW_STALIN) {
          for (i = 0; i < VIEWNUM; i++) {
            if (stalinView(i, false)) {
              backgroundLiberalInfluence[i] += value;
            } else {
              backgroundLiberalInfluence[i] -= value;
            }
          }
        }
      }
    }
    if (subject.name.contains("Make Loot")) {
      final id = lootTypeIndex(
        subject.name.slice("Cheat Make Loot ".length).toString(),
      );
      if (id < 0 ||
          subject.location < 0 ||
          subject.location >= locations.length) {
        subject.name.setText("Bad loot type or location");
      } else {
        locations[subject.location].loot.add(Loot(this, lootTypes[id], 1));
        ischeatcode = 1;
      }
    }
    // Returns the alignment of a political office-holder
    if (subject.name.contains("Get Align")) {
      int target = 0;
      int body = 0;
      int alignment = 0;
      final bad = FixedText(0);
      ischeatcode = 1;
      if (subject.name.contains("House")) {
        body = 0;
        target = parseNumber(
          subject.name.slice("Cheat Get Align House ".length),
          bad,
        );
      } else if (subject.name.contains("Senate")) {
        body = 1;
        target = parseNumber(
          subject.name.slice("Cheat Get Align Senate ".length),
          bad,
        );
      } else if (subject.name.contains("Executive")) {
        body = 2;
        target = parseNumber(
          subject.name.slice("Cheat Get Align Executive ".length),
          bad,
        );
      } else if (subject.name.contains("Court")) {
        body = 3;
        target = parseNumber(
          subject.name.slice("Cheat Get Align Court ".length),
          bad,
        );
      } else {
        subject.name.setText("Bad cheat code: bad office");
        ischeatcode = 0;
      }
      if (ischeatcode != 0) {
        if (bad[0] != 0) {
          subject.name.setText("Bad cheat code: bad office number");
          ischeatcode = 0;
        }
      }
      if (ischeatcode != 0) {
        if (body == 0) {
          if (target < 0 || target >= house.length) {
            subject.name.setText(
              formatText("Bad cheat code: House office %d bad", [target]),
            );
            ischeatcode = 0;
          } else {
            alignment = house[target];
          }
        } else if (body == 1) {
          if (target < 0 || target >= senate.length) {
            subject.name.setText(
              formatText("Bad cheat code: Senate office %d bad", [target]),
            );
            ischeatcode = 0;
          } else {
            alignment = senate[target];
          }
        } else if (body == 2) {
          if (target < 0 || target >= executive.length) {
            subject.name.setText(
              formatText("Bad cheat code: Executive office %d bad", [target]),
            );
            ischeatcode = 0;
          } else {
            alignment = executive[target];
          }
        } else if (body == 3) {
          if (target < 0 || target >= court.length) {
            subject.name.setText(
              formatText("Bad cheat code: Justice office %d bad", [target]),
            );
            ischeatcode = 0;
          } else {
            alignment = court[target];
          }
        } else {
          subject.name.setText("Bug: governing body out of bounds!");
          ischeatcode = 0;
        }
      }
      if (ischeatcode != 0) {
        switch (alignment) {
          case ALIGN_ARCHCONSERVATIVE:
            subject.name.setText("Arch-Conservative");
          case ALIGN_CONSERVATIVE:
            subject.name.setText("Conservative");
          case ALIGN_MODERATE:
            subject.name.setText("Moderate");
          case ALIGN_LIBERAL:
            subject.name.setText("Liberal");
          case ALIGN_ELITELIBERAL:
            subject.name.setText("Elite Liberal");
          case ALIGN_STALINIST:
            subject.name.setText("Stalinist");
          default:
            subject.name.setText("Bug: alignment not recognized!");
        }
        ischeatcode = 0;
      }
    }
    // Optimize the character for recruitment
    if (subject.name.contains("I Can Recruit")) {
      ischeatcode = 1;
      if (subject.getSkill(SKILL_PERSUASION) > 0) {
        subject.setSkill(
          SKILL_PERSUASION,
          subject.skillCap(SKILL_PERSUASION, true),
        );
      }
      if (subject.getSkill(SKILL_SEDUCTION) > 0) {
        subject.setSkill(
          SKILL_SEDUCTION,
          subject.skillCap(SKILL_SEDUCTION, true),
        );
      }
      if (subject.getSkill(SKILL_PSYCHOLOGY) > 0) {
        subject.setSkill(
          SKILL_PSYCHOLOGY,
          subject.skillCap(SKILL_PSYCHOLOGY, true),
        );
      }
    }
    // Change the proper name of the character
    if (subject.name.contains("Name Me")) {
      ischeatcode = 1;
      subject.properName.setText(
        subject.name.slice("Cheat Name Me ".length).toString(),
      );
    }
    // Remove all movies in development
    if (subject.name.contains("Clear Movies")) {
      ischeatcode = 1;
      while (films.isNotEmpty) {
        removeEntry(films, 0);
      }
    }
    // Remove all movie characters
    if (subject.name.contains("Clear Actors")) {
      ischeatcode = 1;
      while (movieActors.isNotEmpty) {
        removeEntry(movieActors, 0);
      }
    }
    // Remove all movie characters
    if (subject.name.contains("Revive Actors")) {
      ischeatcode = 1;
      for (i = 0; i.toUnsigned(32) < movieActors.length; i++) {
        movieActors[i].alive = 1;
      }
    }
    if (subject.name.contains("Script Movie")) {
      // The source scanned past the end of the alias if a space was missing.
      // This command uses the stable identifier, unlike the list index below.
      final fields = _movieArguments(subject.name, 'Cheat Script Movie ');
      final number = fields.isEmpty ? null : int.tryParse(fields.first);
      final influence = fields.length < 2 ? null : int.tryParse(fields[1]);
      if (number == null) {
        subject.name.setText('Movie number not readable');
      } else if (influence == null) {
        subject.name.setText('Movie influence not readable');
      } else {
        final film = films
            .where((film) => film.identifier == number)
            .firstOrNull;
        if (film == null) {
          subject.name.setText('No movie with number $number');
        } else {
          film.liberalscriptediting += influence;
          ischeatcode = 1;
        }
      }
    }
    // Changes movie frequency
    if (subject.name.contains("Make Movies Frequent")) {
      ischeatcode = 1;
      movieFrequency = MOVIENUMBER_FREQUENT;
    }
    if (subject.name.contains("Make Movies Common")) {
      ischeatcode = 1;
      movieFrequency = MOVIENUMBER_COMMON;
    }
    if (subject.name.contains("Make Movies Uncommon")) {
      ischeatcode = 1;
      movieFrequency = MOVIENUMBER_UNCOMMON;
    }
    if (subject.name.contains("Make Movies Rare")) {
      ischeatcode = 1;
      movieFrequency = MOVIENUMBER_RARE;
    }
    if (subject.name.contains("Make Movies Exotic")) {
      ischeatcode = 1;
      movieFrequency = MOVIENUMBER_EXOTIC;
    }
    if (subject.name.contains("Make Movies Never")) {
      ischeatcode = 1;
      movieFrequency = MOVIENUMBER_NEVER;
    }
    if (subject.name.contains("Show Polls")) {
      ischeatcode = 1;
      cheatShowPools = true;
    }
    // Creates a sleeper star or director.
    if (subject.name.contains("Create") &&
        (subject.name.contains("Director") || subject.name.contains("Star"))) {
      int infil = 0;
      ischeatcode = 1;
      if (subject.name.contains("Green")) {
        infil = rng.draw(10);
      } else if (subject.name.contains("White")) {
        infil = 10 + rng.draw(30);
      } else if (subject.name.contains("Yellow")) {
        infil = 40 + rng.draw(20);
      } else if (subject.name.contains("Magenta")) {
        infil = 60 + rng.draw(20);
      } else if (subject.name.contains("Red")) {
        infil = 80 + rng.draw(20);
      } else {
        ischeatcode = 0;
        subject.name.setText("Bad star/director color!");
      }
      if (ischeatcode != 0) {
        if (subject.name.contains("Director")) {
          await mtAddCharacterThread(subject, "Make Director", infil);
        }
        if (subject.name.contains("Star")) {
          await mtAddCharacterThread(subject, "Make Star", infil);
        }
      }
    }
    // Deletes a movie
    if (subject.name.contains("Kill Movie")) {
      final fields = _movieArguments(subject.name, 'Cheat Kill Movie ');
      final index = fields.isEmpty ? null : int.tryParse(fields.first);
      if (index == null) {
        subject.name.setText('Movie index not readable');
      } else if (index < 0 || index >= films.length) {
        subject.name.setText('No movie with number $index');
      } else {
        films.removeAt(index);
        ischeatcode = 1;
      }
    }
    if (subject.name.contains("Make Me LCS Leader")) {
      ischeatcode = 1;
      subject.hireId = -1;
      subject.flag &= ~CREATUREFLAG_LOVESLAVE;
      subject.flag &= ~CREATUREFLAG_BRAINWASHED;
    }
    if (subject.name.contains("Add Lobbies")) {
      ischeatcode = 1;
      await initializeLobbies(
        subject.name.slice("Cheat Add Lobbies ".length).toString(),
      );
    }
    if (subject.name.contains("Make Mary Sue")) {
      ischeatcode = 1;
      await mtAddCharacterThread(subject, "Make Mary Sue", 0);
    }
    if (subject.name.contains("Make Me Mary Sue")) {
      ischeatcode = 1;
      for (i = 0; i < SKILLNUM; i++) {
        subject.setSkill(i, 20);
      }
      for (i = 0; i < ATTNUM; i++) {
        subject.setAttribute(i, 10);
      }
      subject.juice = 1000;
    }
    if (subject.name.contains("Test TV Leader")) {
      ischeatcode = 1;
      await mtAddCharacterThread(subject, "Test TV Leader", 0);
    }
    if (subject.name.contains("Dissolve TV")) {
      ischeatcode = 1;
      terraVitaeHealth = 0;
    }
    if (subject.name.contains("Restore TV")) {
      ischeatcode = 1;
      terraVitaeHealth = 12;
    }
    if (subject.name.contains("Make City ")) {
      ischeatcode = 1;
      localCityName.setText(
        formatText("%s", [subject.name.slice("Cheat Make City ".length)]),
      );
    }
    // Finish up
    if (ischeatcode != 0) {
      subject.name.setText(subject.properName.toString());
    }
  }
}
