// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

class Skill {
  Skill(this.game);

  Skill.fromXml(this.game, String inputXml) {
    final xml = XmlRecord();
    xml.setDoc(inputXml);
    xml.findElem(null);
    xml.intoElem();
    while (xml.findElem(null)) {
      final tag = xml.getTagName();
      if (tag == "associated_attribute") {
        associatedAttribute = parseInt(xml.getData());
      } else if (tag == "skill") {
        skill = parseInt(xml.getData());
      } else if (tag == "value") {
        value = math.min(parseInt(xml.getData()), MAXATTRIBUTE);
      }
    }
  }

  Skill.copy(this.game, Skill other) {
    associatedAttribute = other.associatedAttribute;
    skill = other.skill;
    value = other.value;
  }

  final TerraSimulation game;
  int associatedAttribute = 0;
  int skill = 0;
  int value = 0;

  int getAttribute() {
    return associatedAttribute;
  }

  void setType(int skillType) {
    skill = skillType;
    associatedAttribute = Skill.getAssociatedAttribute(skill);
  }

  String showXml() {
    final xml = XmlRecord();
    xml.addElem("skill", null, 0);
    xml.intoElem();
    xml.addElem("associated_attribute", associatedAttribute, 0);
    xml.addElem("skill", skill, 0);
    xml.addElem("value", math.min(value, MAXATTRIBUTE), 0);
    return xml.getDoc();
  }

  static int getAssociatedAttribute(int skillType) {
    // Initialize associated attribute
    switch (skillType) {
      case SKILL_CLUB:
      case SKILL_AXE:
      case SKILL_HEAVYWEAPONS:
        return ATTRIBUTE_STRENGTH;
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
      case SKILL_POWERS:
        return ATTRIBUTE_AGILITY;
      case SKILL_DISGUISE:
      case SKILL_SEDUCTION:
      case SKILL_PERSUASION:
        return ATTRIBUTE_CHARISMA;
      case SKILL_ART:
      case SKILL_MUSIC:
        return ATTRIBUTE_HEART;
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
      case SKILL_MAGIC:
      case SKILL_BATTLESUIT:
      default:
        return ATTRIBUTE_INTELLIGENCE;
    }
  }

  static String getName(int skillType) {
    switch (skillType) {
      case SKILL_HANDTOHAND:
        return "Martial Arts";
      case SKILL_KNIFE:
        return "Knife";
      case SKILL_SWORD:
        return "Sword";
      case SKILL_THROWING:
        return "Throwing";
      case SKILL_CLUB:
        return "Club";
      case SKILL_AXE:
        return "Axe";
      case SKILL_PISTOL:
        return "Pistol";
      case SKILL_RIFLE:
        return "Rifle";
      case SKILL_HEAVYWEAPONS:
        return "Heavy Weapons";
      case SKILL_SHOTGUN:
        return "Shotgun";
      case SKILL_SMG:
        return "SMG";
      case SKILL_PERSUASION:
        return "Persuasion";
      case SKILL_PSYCHOLOGY:
        return "Psychology";
      case SKILL_SECURITY:
        return "Security";
      case SKILL_DISGUISE:
        return "Disguise";
      case SKILL_COMPUTERS:
        return "Computers";
      case SKILL_LAW:
        return "Law";
      case SKILL_TAILORING:
        return "Tailoring";
      case SKILL_DRIVING:
        return "Driving";
      case SKILL_WRITING:
        return "Writing";
      case SKILL_MUSIC:
        return "Music";
      case SKILL_ART:
        return "Art";
      case SKILL_RELIGION:
        return "Religion";
      case SKILL_SCIENCE:
        return "Science";
      case SKILL_BUSINESS:
        return "Business";
      case SKILL_STEALTH:
        return "Stealth";
      case SKILL_TEACHING:
        return "Teaching";
      case SKILL_STREETSENSE:
        return "Street Sense";
      case SKILL_SEDUCTION:
        return "Seduction";
      case SKILL_FIRSTAID:
        return "First Aid";
      case SKILL_DODGE:
        return "Dodge";
      case SKILL_MAGIC:
        return "Magic";
      case SKILL_POWERS:
        return "Superpowers";
      case SKILL_BATTLESUIT:
        return "Battlesuit";
    }
    return "Error Skill Name";
  }
}

class Attribute {
  Attribute(this.game);

  Attribute.fromXml(this.game, String inputXml) {
    final xml = XmlRecord();
    xml.setDoc(inputXml);
    xml.findElem(null);
    xml.intoElem();
    while (xml.findElem(null)) {
      final tag = xml.getTagName();
      if (tag == "attribute") {
        attribute = parseInt(xml.getData());
      } else if (tag == "value") {
        value = math.min(parseInt(xml.getData()), MAXATTRIBUTE);
      }
    }
  }

  Attribute.copy(this.game, Attribute other) {
    attribute = other.attribute;
    value = other.value;
  }

  final TerraSimulation game;
  int attribute = 0;
  int value = 0;

  void setType(int attributeType) {
    attribute = attributeType;
  }

  String showXml() {
    final xml = XmlRecord();
    xml.addElem("attribute", null, 0);
    xml.intoElem();
    xml.addElem("attribute", attribute, 0);
    xml.addElem("value", math.min(value, MAXATTRIBUTE), 0);
    return xml.getDoc();
  }

  static String getName(int attributeType) {
    switch (attributeType) {
      case ATTRIBUTE_STRENGTH:
        return "STR";
      case ATTRIBUTE_AGILITY:
        return "AGI";
      case ATTRIBUTE_WISDOM:
        return "WIS";
      case ATTRIBUTE_INTELLIGENCE:
        return "INT";
      case ATTRIBUTE_HEART:
        return "HRT";
      case ATTRIBUTE_HEALTH:
        return "HLTH";
      case ATTRIBUTE_CHARISMA:
        return "CHA";
    }
    return "Error Attribute Name";
  }
}

class Creature {
  Creature(this.game) {
    attributes = List<Attribute>.generate(
      7,
      (_) => Attribute(game),
      growable: false,
    );
    skills = List<Skill>.generate(34, (_) => Skill(game), growable: false);
    creatureInit();
  }

  Creature.copy(this.game, Creature org) {
    attributes = List<Attribute>.generate(
      7,
      (_) => Attribute(game),
      growable: false,
    );
    skills = List<Skill>.generate(34, (_) => Skill(game), growable: false);
    copy(org);
  }

  Creature.fromXml(this.game, String inputXml) {
    attributes = List<Attribute>.generate(
      7,
      (_) => Attribute(game),
      growable: false,
    );
    skills = List<Skill>.generate(34, (_) => Skill(game), growable: false);
    final xml = XmlRecord();
    xml.setDoc(inputXml);
    xml.findElem(null);
    xml.intoElem();
    int attributesi = 0;
    int skillsi = 0;
    int skillExperiencei = 0;
    int woundi = 0;
    int speciali = 0;
    int crimesi = 0;
    while (xml.findElem(null)) {
      String tag = xml.getTagName();
      if (tag == "attribute" && attributesi < ATTNUM) {
        attributes[attributesi++] = Attribute.copy(
          game,
          Attribute.fromXml(game, xml.getSubDoc()),
        );
      } else if (tag == "skill" && skillsi < SKILLNUM) {
        skills[skillsi++] = Skill.copy(
          game,
          Skill.fromXml(game, xml.getSubDoc()),
        );
      } else if (tag == "skill_experience" && skillExperiencei < SKILLNUM) {
        skillExperience[skillExperiencei++] = parseInt(xml.getData());
      } else if (tag == "weapon") {
        final w = Weapon.fromXml(game, xml.getSubDoc());
        if (game.weaponTypeIndex(w.getItemtypename()) != -1) {
          // Old animal records can contain gear, including extra throwables.
          // Keep it until the saved squads and storage locations are available.
          _equipWeapon(w, null);
        }
      } else if (tag == "armor") {
        armor = Armor.fromXml(game, xml.getSubDoc());
        if (game.armorTypeIndex(armor!.getItemtypename()) == -1) {
          armor = null;
        }
      } else if (tag == "name") {
        name.setText(xml.getData());
      } else if (tag == "propername") {
        properName.setText(xml.getData());
      } else if (tag == "gender_conservative") {
        genderConservative = parseInt(xml.getData());
      } else if (tag == "gender_liberal") {
        genderLiberal = parseInt(xml.getData());
      } else if (tag == "squadid") {
        squadId = parseInt(xml.getData());
      } else if (tag == "age") {
        age = parseInt(xml.getData());
      } else if (tag == "birthday_month") {
        birthdayMonth = parseInt(xml.getData());
      } else if (tag == "birthday_day") {
        birthdayDay = parseInt(xml.getData());
      } else if (tag == "exists") {
        exists = parseInt(xml.getData()) != 0;
      } else if (tag == "align") {
        align = parseInt(xml.getData());
      } else if (tag == "alive") {
        alive = parseInt(xml.getData()) != 0;
      } else if (tag == "type") {
        type = parseInt(xml.getData());
      } else if (tag == "type_idname") {
        typeIdname = xml.getData();
      } else if (tag == "infiltration") {
        infiltration = parseDouble(xml.getData());
      } else if (tag == "animalgloss") {
        animalGloss = parseInt(xml.getData());
      } else if (tag == "specialattack") {
        specialAttack = parseInt(xml.getData());
      } else if (tag == "clinic") {
        clinic = parseInt(xml.getData());
      } else if (tag == "medicalbills") {
        medicalBills = parseInt(xml.getData());
      } else if (tag == "dating") {
        dating = parseInt(xml.getData());
      } else if (tag == "hiding") {
        hiding = parseInt(xml.getData());
      } else if (tag == "secretmission") {
        secretMission = parseInt(xml.getData());
      } else if (tag == "trainingtime") {
        trainingTime = parseInt(xml.getData());
      } else if (tag == "trainingsubject") {
        trainingSubject = parseInt(xml.getData());
      } else if (tag == "prisoner") {
        xml.intoElem();
        prisoner = Creature.fromXml(game, xml.getSubDoc());
        xml.outOfElem();
      } else if (tag == "sentence") {
        sentence = parseInt(xml.getData());
      } else if (tag == "confessions") {
        confessions = parseInt(xml.getData());
      } else if (tag == "deathpenalty") {
        deathPenalty = parseInt(xml.getData());
      } else if (tag == "joindays") {
        joinDays = parseInt(xml.getData());
      } else if (tag == "deathdays") {
        deathDays = parseInt(xml.getData());
      } else if (tag == "id") {
        id = parseInt(xml.getData());
      } else if (tag == "hireid") {
        hireId = parseInt(xml.getData());
      } else if (tag == "meetings") {
        meetings = parseInt(xml.getData());
      } else if (tag == "forceinc") {
        forceinc = parseInt(xml.getData());
      } else if (tag == "stunned") {
        stunned = parseInt(xml.getData());
      } else if (tag == "clip") {
        final c = Clip.fromXml(game, xml.getSubDoc());
        if (game.clipTypeIndex(c.getItemtypename()) != -1) {
          clips.add(c);
        }
      } else if (tag == "has_thrown_weapon") {
        hasThrownWeapon = parseInt(xml.getData()) != 0;
      } else if (tag == "money") {
        money = parseInt(xml.getData());
      } else if (tag == "juice") {
        juice = parseInt(xml.getData());
      } else if (tag == "income") {
        income = parseInt(xml.getData());
      } else if (tag == "wound" && woundi < BODYPARTNUM) {
        wound[woundi++] = parseInt(xml.getData());
      } else if (tag == "blood") {
        blood = parseInt(xml.getData());
      } else if (tag == "special" && speciali < SPECIALWOUNDNUM) {
        special[speciali++] = parseInt(xml.getData());
      } else if (tag == "crimes_suspected" && crimesi < LAWFLAGNUM) {
        crimesSuspected[crimesi++] = parseInt(xml.getData());
      } else if (tag == "heat") {
        heat = parseInt(xml.getData());
      } else if (tag == "location") {
        location = parseInt(xml.getData());
      } else if (tag == "worklocation") {
        workLocation = parseInt(xml.getData());
      } else if (tag == "cantbluff") {
        cantBluff = parseInt(xml.getData());
      } else if (tag == "base") {
        base = parseInt(xml.getData());
      } else if (tag == "activity") {
        xml.intoElem();
        while (xml.findElem(null)) {
          tag = xml.getTagName();
          if (tag == "type") {
            activity.type = parseInt(xml.getData());
          } else if (tag == "arg") {
            activity.arg = parseInt(xml.getData());
          } else if (tag == "arg2") {
            activity.arg2 = parseInt(xml.getData());
          }
        }
        xml.outOfElem();
      } else if (tag == "carid") {
        carId = parseInt(xml.getData());
      } else if (tag == "is_driver") {
        isDriver = parseInt(xml.getData());
      } else if (tag == "pref_carid") {
        prefCarid = parseInt(xml.getData());
      } else if (tag == "pref_is_driver") {
        prefIsDriver = parseInt(xml.getData());
      } else if (tag == "flag") {
        flag = parseInt(xml.getData());
      } else if (tag == "dontname") {
        dontname = parseInt(xml.getData()) != 0;
      }
    }
    if (isAnimal) _identifyAnimal();
  }

  bool get isAnimal => type == CREATURE_GUARDDOG || type == CREATURE_GENETIC;

  void _identifyAnimal() {
    animalGloss = ANIMALGLOSS_ANIMAL;
    if (type != CREATURE_GENETIC || specialAttack != -1) return;
    // Update 2 only recorded fire breath and blood sucking. Recover other
    // variants by their original label when available. Never guess from age.
    for (final label in [name, properName]) {
      final kind = switch (label.toString().replaceFirst(
        RegExp(r'^Pet '),
        '',
      )) {
        'Mad Cow' => ATTACK_GORE,
        'Six-legged Pig' => ATTACK_MAUL,
        'Purple Gorilla' => ATTACK_CRUSH,
        'Warped Bear' => ATTACK_REND,
        'Pink Elephant' => ATTACK_TRAMPLE,
        'Flaming Rabbit' => ATTACK_FLAME,
        'Giant Mosquito' => ATTACK_SUCK,
        _ => null,
      };
      if (kind != null) {
        specialAttack = kind;
        return;
      }
    }
    specialAttack = ATTACK_FANGS;
  }

  String get naturalAttackId {
    if (type == CREATURE_GUARDDOG) return 'WEAPON_BITE';
    return switch (specialAttack) {
      ATTACK_FLAME => 'WEAPON_FIRE_BREATH',
      ATTACK_SUCK => 'WEAPON_PROBOSCIS',
      ATTACK_GORE => 'WEAPON_HORN_GORE',
      ATTACK_MAUL => 'WEAPON_FRENZIED_MAULING',
      ATTACK_CRUSH => 'WEAPON_CRUSHING_FISTS',
      ATTACK_REND => 'WEAPON_RENDING_CLAWS',
      ATTACK_TRAMPLE => 'WEAPON_TRAMPLE',
      _ => 'WEAPON_MUTATED_FANGS',
    };
  }

  final TerraSimulation game;
  late List<Attribute> attributes;
  late List<Skill> skills;
  List<int> skillExperience = List<int>.filled(34, 0);
  Weapon? weapon;
  Armor? armor;
  FixedText name = FixedText(40);
  FixedText properName = FixedText(40);
  int genderConservative = 0;
  int genderLiberal = 0;
  int squadId = 0;
  int age = 0;
  int birthdayMonth = 0;
  int birthdayDay = 0;
  bool exists = false;
  int align = 0;
  bool alive = false;
  int type = 0;
  String typeIdname = '';
  double infiltration = 0;
  int animalGloss = 0;
  int specialAttack = 0;
  int clinic = 0;
  int medicalBills = 0;
  int dating = 0;
  int hiding = 0;
  int secretMission = 0;
  int trainingTime = 0;
  int trainingSubject = 0;
  Creature? prisoner;
  int sentence = 0;
  int confessions = 0;
  int deathPenalty = 0;
  int joinDays = 0;
  int deathDays = 0;
  int deathType = 0;
  int id = 0;
  int hireId = 0;
  int meetings = 0;
  int forceinc = 0;
  int stunned = 0;
  List<Weapon> extraThrowingWeapons = <Weapon>[];
  List<Clip> clips = <Clip>[];
  bool hasThrownWeapon = false;
  int money = 0;
  int juice = 0;
  int income = 0;
  List<int> wound = List<int>.filled(6, 0);
  int blood = 0;
  FixedText special = FixedText(17);
  List<int> crimesSuspected = List<int>.filled(36, 0);
  int heat = 0;
  int location = 0;
  int workLocation = 0;
  int cantBluff = 0;
  int base = 0;
  Activity activity = Activity();
  int carId = 0;
  int isDriver = 0;
  int prefCarid = 0;
  int prefIsDriver = 0;
  int flag = 0;
  bool dontname = false;

  void setAttribute(int attribute, int amount) {
    attributes[attribute].value = amount > 99 ? 99 : amount;
  }

  void adjustAttribute(int attribute, int amount) {
    setAttribute(attribute, attributes[attribute].value + amount);
  }

  void setSkill(int skill, int amount) {
    skills[skill].value = amount > 99 ? 99 : amount;
  }

  int getSkill(int skill) {
    return skills[skill].value > 99 ? 99 : skills[skill].value;
  }

  int getSkillIp(int skill) {
    return skillExperience[skill];
  }

  // Terra Vitae code: is_armed() now returns true if the character is armed with magic, super powers, or a super-powered battlesuit. is_unarmed() returns true only if the character is truly unarmed (except martial arts).
  bool isUnarmed() {
    return weapon == null;
  }

  bool isArmed() {
    return getWeapon().getItemtypename() != "WEAPON_NONE";
  }

  bool isNaked() {
    return armor == null;
  }

  Armor getArmor() {
    return isNaked() ? game.armorNone() : armor!;
  }

  String getArmorString(bool fullname) {
    return getArmor().armorTitle(fullname);
  }

  // This would normally be inlined inside the Creature class in creature.h, but the Creature class
  // has to be declared prior to the CreatureType class so we have to inline it here instead.
  String getTypeName() {
    if (type == CREATURE_TERRAVITAE_SPOUSE) {
      if (genderLiberal == GENDER_MALE) {
        return "Terra Vitae husband";
      } else {
        return "Terra Vitae wife";
      }
    } else {
      return game.lookupCreatureType(typeIdname)!.getTypeName();
    }
  }

  int skillCap(int skill, bool useJuice) {
    // Terra Vitae: seduction can either be based on how personable you are (charisma), or how physically attractive you are (health)
    if (skill != SKILL_SEDUCTION) {
      return getAttribute(Skill.getAssociatedAttribute(skill), useJuice);
    } else {
      return math.max(
        getAttribute(ATTRIBUTE_HEALTH, true),
        getAttribute(ATTRIBUTE_CHARISMA, true),
      );
    }
  }

  Creature copyFrom(Creature rhs) {
    if (this != rhs) {
      clips.clear();
      extraThrowingWeapons.clear();
      copy(rhs);
    }
    return this;
  }

  void copy(Creature org) {
    for (int i = 0; i < ATTNUM; i++) {
      attributes[i] = Attribute.copy(game, org.attributes[i]);
    }
    for (int i = 0; i < SKILLNUM; i++) {
      skills[i] = Skill.copy(game, org.skills[i]);
      skillExperience[i] = org.skillExperience[i];
    }
    for (int i = 0; i < BODYPARTNUM; i++) {
      wound[i] = org.wound[i];
    }
    for (int i = 0; i < SPECIALWOUNDNUM; i++) {
      special[i] = org.special[i];
    }
    for (int i = 0; i < LAWFLAGNUM; i++) {
      crimesSuspected[i] = org.crimesSuspected[i];
    }
    if (org.weapon != null) {
      weapon = Weapon.copy(game, org.weapon!);
    } else {
      weapon = null;
    }
    if (org.armor != null) {
      armor = Armor.copy(game, org.armor!);
    } else {
      armor = null;
    }
    for (int i = 0; i < org.extraThrowingWeapons.length; i++) {
      extraThrowingWeapons.add(Weapon.copy(game, org.extraThrowingWeapons[i]));
    }
    for (int i = 0; i < org.clips.length; i++) {
      clips.add(Clip.copy(game, org.clips[i]));
    }
    name.setText(org.name.toString());
    properName.setText(org.properName.toString());
    genderConservative = org.genderConservative;
    genderLiberal = org.genderLiberal;
    squadId = org.squadId;
    age = org.age;
    birthdayMonth = org.birthdayMonth;
    birthdayDay = org.birthdayDay;
    exists = org.exists;
    align = org.align;
    alive = org.alive;
    type = org.type;
    typeIdname = org.typeIdname;
    infiltration = org.infiltration;
    animalGloss = org.animalGloss;
    specialAttack = org.specialAttack;
    clinic = org.clinic;
    medicalBills = org.medicalBills;
    dating = org.dating;
    hiding = org.hiding;
    secretMission = org.secretMission;
    trainingTime = org.trainingTime;
    trainingSubject = org.trainingSubject;
    sentence = org.sentence;
    confessions = org.confessions;
    deathPenalty = org.deathPenalty;
    joinDays = org.joinDays;
    deathDays = org.deathDays;
    id = org.id;
    hireId = org.hireId;
    meetings = org.meetings;
    forceinc = org.forceinc;
    stunned = org.stunned;
    hasThrownWeapon = org.hasThrownWeapon;
    money = org.money;
    juice = org.juice;
    income = org.income;
    blood = org.blood;
    heat = org.heat;
    location = org.location;
    workLocation = org.workLocation;
    cantBluff = org.cantBluff;
    base = org.base;
    activity = Activity.copy(org.activity);
    carId = org.carId;
    isDriver = org.isDriver;
    prefCarid = org.prefCarid;
    prefIsDriver = org.prefIsDriver;
    flag = org.flag;
    dontname = org.dontname;
    prisoner = null;
  }

  bool kidnapResistant() {
    switch (type) {
      case CREATURE_AGENT:
      case CREATURE_COP:
      case CREATURE_GANGUNIT:
      case CREATURE_SWAT:
      case CREATURE_MERC:
      case CREATURE_SOLDIER:
      case CREATURE_VETERAN:
      case CREATURE_HARDENED_VETERAN:
      case CREATURE_CCS_VIGILANTE:
      case CREATURE_CCS_ARCHCONSERVATIVE:
      case CREATURE_CCS_MOLOTOV:
      case CREATURE_CCS_SNIPER:
      case CREATURE_MILITARYPOLICE:
      case CREATURE_SEAL:
      case CREATURE_MILITARYOFFICER:
      case CREATURE_SECRET_SERVICE:
      case CREATURE_DEATHSQUAD:
      case CREATURE_PRISONGUARD:
      case CREATURE_EDUCATOR:
      case CREATURE_AMERINDIAN_POLICE:
      case CREATURE_MAFIA_DON:
      case CREATURE_MAFIA_GOON:
      case CREATURE_MAFIA_HITMAN:
      case CREATURE_MAFIA_LADY:
      case CREATURE_MAFIA_YOYIMBO:
      case CREATURE_POWERSOLDIER:
      case CREATURE_AGENCYASSASSIN:
      case CREATURE_TERRAVITAE_AGENT:
      case CREATURE_TERRAVITAE_LEADER:
      case CREATURE_SUPERHERO:
      case CREATURE_SUPERCRIMINAL:
      case CREATURE_SUPERMINION:
      case CREATURE_SUPERVILLAIN:
        return true;
    }
    return false;
  }

  bool reportsToPolice() {
    switch (type) {
      case CREATURE_AGENT:
      case CREATURE_COP:
      case CREATURE_GANGUNIT:
      case CREATURE_SWAT:
      case CREATURE_SECRET_SERVICE:
      case CREATURE_DEATHSQUAD:
      case CREATURE_PRISONGUARD:
      case CREATURE_EDUCATOR:
      case CREATURE_AMERINDIAN_POLICE:
      case CREATURE_SUPERHERO:
        return true;
    }
    return false;
  }

  bool isLcsSleeper() {
    return alive &&
        align == ALIGN_LIBERAL &&
        clinic == 0 &&
        dating == 0 &&
        hiding == 0 &&
        flag & CREATUREFLAG_SLEEPER != 0;
  }

  bool isImprisoned() {
    return alive &&
        clinic == 0 &&
        dating == 0 &&
        hiding == 0 &&
        secretMission == 0 &&
        flag & CREATUREFLAG_SLEEPER == 0 &&
        game.locations[location].partOfJusticeSystem();
  }

  bool isActiveLiberal() {
    return alive &&
        align == ALIGN_LIBERAL &&
        clinic == 0 &&
        dating == 0 &&
        hiding == 0 &&
        secretMission == 0 &&
        flag & CREATUREFLAG_SLEEPER == 0 &&
        !game.locations[location].partOfJusticeSystem();
  }

  bool canWalk() {
    if (!alive) {
      return false;
    }
    if (wound[BODYPART_LEG_RIGHT] & (WOUND_NASTYOFF | WOUND_CLEANOFF) != 0 &&
        wound[BODYPART_LEG_LEFT] & (WOUND_NASTYOFF | WOUND_CLEANOFF) != 0) {
      return false;
    }
    if (special[SPECIALWOUND_NECK] != 1 ||
        special[SPECIALWOUND_UPPERSPINE] != 1 ||
        special[SPECIALWOUND_LOWERSPINE] != 1) {
      return false;
    }
    return true;
  }

  void creatureInit() {
    dontname = false;
    hireId = -1;
    workLocation = 0;
    juice = 0;
    flag = 0;
    age = 18 + game.rng.draw(40);
    genderLiberal = genderConservative = (game.rng.draw(2) + 1).toSigned(8);
    birthdayMonth = game.rng.draw(12) + 1;
    switch (birthdayMonth) {
      case 4:
      case 6:
      case 9:
      case 11:
        birthdayDay = game.rng.draw(30) + 1;
      case 2:
        birthdayDay = game.rng.draw(28) + 1;
      default:
        birthdayDay = game.rng.draw(31) + 1;
    }
    carId = -1;
    isDriver = 0;
    prefCarid = -1;
    prefIsDriver = 0;
    id = game.curCreatureId++;
    joinDays = 0;
    deathDays = 0;
    squadId = -1;
    cantBluff = 0;
    location = 0;
    base = 0;
    activity.type = ACTIVITY_NONE;
    for (int i = 0; i < LAWFLAGNUM; i++) {
      crimesSuspected[i] = 0;
    }
    heat = 0;
    confessions = 0;
    clinic = 0;
    medicalBills = 0;
    dating = 0;
    hiding = 0;
    secretMission = 0;
    trainingTime = 0;
    trainingSubject = -1;
    specialAttack = -1;
    animalGloss = ANIMALGLOSS_NONE;
    prisoner = null;
    alive = true;
    blood = 100;
    stunned = 0;
    for (int w = 0; w < BODYPARTNUM; w++) {
      wound[w] = 0;
    }
    weapon = null;
    hasThrownWeapon = false;
    armor = null;
    for (int a = 0; a < ATTNUM; a++) {
      attributes[a].setType(a);
      attributes[a].value = 1;
    }
    int attnum = 32;
    while (attnum > 0) {
      final a = game.rng.draw(ATTNUM);
      if (attributes[a].value < 10) {
        attributes[a].value++;
        attnum--;
      }
    }
    for (int s = 0; s < SKILLNUM; s++) {
      skills[s].setType(s);
      skills[s].value = 0;
      skillExperience[s] = 0;
    }
    special[SPECIALWOUND_TEETH] = TOOTHNUM;
    special[SPECIALWOUND_RIGHTEYE] = 1;
    special[SPECIALWOUND_LEFTEYE] = 1;
    special[SPECIALWOUND_NOSE] = 1;
    special[SPECIALWOUND_TONGUE] = 1;
    special[SPECIALWOUND_RIGHTLUNG] = 1;
    special[SPECIALWOUND_LEFTLUNG] = 1;
    special[SPECIALWOUND_HEART] = 1;
    special[SPECIALWOUND_LIVER] = 1;
    special[SPECIALWOUND_STOMACH] = 1;
    special[SPECIALWOUND_RIGHTKIDNEY] = 1;
    special[SPECIALWOUND_LEFTKIDNEY] = 1;
    special[SPECIALWOUND_SPLEEN] = 1;
    special[SPECIALWOUND_RIBS] = RIBNUM;
    special[SPECIALWOUND_NECK] = 1;
    special[SPECIALWOUND_UPPERSPINE] = 1;
    special[SPECIALWOUND_LOWERSPINE] = 1;
    forceinc = 0;
    sentence = 0;
    deathPenalty = 0;
    money = 0;
    income = 0;
    exists = true;
    align = (game.rng.draw(3) - 1).toSigned(8);
    infiltration = 0.0;
    type = CREATURE_WORKER_JANITOR;
    typeIdname = "CREATURE_WORKER_JANITOR";
    meetings = 0;
    name.setText("Scruffy");
    properName.setText("Scruffy");
  }

  String showXml() {
    final xml = XmlRecord();
    xml.addElem("creature", null, 0);
    xml.intoElem();
    for (int i = 0; i < ATTNUM; i++) {
      xml.addSubDoc(attributes[i].showXml());
    }
    for (int i = 0; i < SKILLNUM; i++) {
      xml.addSubDoc(skills[i].showXml());
    }
    for (int i = 0; i < SKILLNUM; i++) {
      xml.addElem("skill_experience", skillExperience[i], 0);
    }
    if (weapon != null) {
      xml.addSubDoc(weapon!.showXml());
    }
    if (armor != null) {
      xml.addSubDoc(armor!.showXml());
    }
    xml.addElem("name", name.toString(), 0);
    xml.addElem("propername", properName.toString(), 0);
    xml.addElem("gender_conservative", genderConservative, 0);
    xml.addElem("gender_liberal", genderLiberal, 0);
    xml.addElem("squadid", squadId, 0);
    xml.addElem("age", age, 0);
    xml.addElem("birthday_month", birthdayMonth, 0);
    xml.addElem("birthday_day", birthdayDay, 0);
    xml.addElem("exists", exists ? 1 : 0, 0);
    xml.addElem("align", align, 0);
    xml.addElem("alive", alive ? 1 : 0, 0);
    xml.addElem("type", type, 0);
    xml.addElem("type_idname", typeIdname, 0);
    final buf = FixedText(256);
    buf.setText(formatText("%f", [infiltration]));
    xml.addElem("infiltration", buf.toString(), 0);
    xml.addElem("animalgloss", animalGloss, 0);
    xml.addElem("specialattack", specialAttack, 0);
    xml.addElem("clinic", clinic, 0);
    if (medicalBills > 0) xml.addElem("medicalbills", medicalBills, 0);
    xml.addElem("dating", dating, 0);
    xml.addElem("hiding", hiding, 0);
    xml.addElem("secretmission", secretMission, 0);
    xml.addElem("trainingtime", trainingTime, 0);
    xml.addElem("trainingsubject", trainingSubject, 0);
    if (prisoner != null) {
      xml.addElem("prisoner", null, 0);
      xml.intoElem();
      xml.addSubDoc(prisoner!.showXml());
      xml.outOfElem();
    }
    xml.addElem("sentence", sentence, 0);
    xml.addElem("confessions", confessions, 0);
    xml.addElem("deathpenalty", deathPenalty, 0);
    xml.addElem("joindays", joinDays, 0);
    xml.addElem("deathdays", deathDays, 0);
    xml.addElem("id", id, 0);
    xml.addElem("hireid", hireId, 0);
    xml.addElem("meetings", meetings, 0);
    xml.addElem("forceinc", forceinc, 0);
    xml.addElem("stunned", stunned, 0);
    for (int i = 0; i < extraThrowingWeapons.length; i++) {
      xml.addSubDoc(extraThrowingWeapons[i].showXml());
    }
    for (int i = 0; i < clips.length; i++) {
      xml.addSubDoc(clips[i].showXml());
    }
    xml.addElem("has_thrown_weapon", hasThrownWeapon ? 1 : 0, 0);
    xml.addElem("money", money, 0);
    xml.addElem("juice", juice, 0);
    xml.addElem("income", income, 0);
    for (int i = 0; i < BODYPARTNUM; i++) {
      xml.addElem("wound", wound[i], 0);
    }
    xml.addElem("blood", blood, 0);
    for (int i = 0; i < SPECIALWOUNDNUM; i++) {
      xml.addElem("special", special[i], 0);
    }
    for (int i = 0; i < LAWFLAGNUM; i++) {
      xml.addElem("crimes_suspected", crimesSuspected[i], 0);
    }
    xml.addElem("heat", heat, 0);
    xml.addElem("location", location, 0);
    xml.addElem("worklocation", workLocation, 0);
    xml.addElem("cantbluff", cantBluff, 0);
    xml.addElem("base", base, 0);
    xml.addElem("activity", null, 0);
    xml.intoElem();
    xml.addElem("type", activity.type, 0);
    // Living prisoners store their interrogation data in the binary record.
    // The old XML argument was an in-memory pointer, never a portable ID.
    xml.addElem("arg", align == -1 && alive ? 0 : activity.arg, 0);
    xml.addElem("arg2", activity.arg2, 0);
    xml.outOfElem();
    xml.addElem("carid", carId, 0);
    xml.addElem("is_driver", isDriver, 0);
    xml.addElem("pref_carid", prefCarid, 0);
    xml.addElem("pref_is_driver", prefIsDriver, 0);
    xml.addElem("flag", flag, 0);
    xml.addElem("dontname", dontname ? 1 : 0, 0);
    return xml.getDoc();
  }

  int getAttribute(int attribute, bool usejuice, {CampaignRule? juiceContext}) {
    int ret = attributes[attribute].value;
    // DOGYEARS is 2-6. Use adult stats without changing the saved age
    // or bypassing the injury and Juice modifiers below.
    final age = isAnimal ? math.max(18, this.age) : this.age;
    switch (attribute) {
      case ATTRIBUTE_STRENGTH:
        if (age < 11) {
          ret >>= 1;
        } else if (age < 16) {
          ret -= 1;
        } else if (age > 70) {
          ret -= 6;
        } else if (age > 52) {
          ret -= 3;
        } else if (age > 35) {
          ret -= 1;
        }
      case ATTRIBUTE_AGILITY:
        if (age > 70) {
          ret -= 6;
        } else if (age > 52) {
          ret -= 3;
        } else if (age > 35) {
          ret -= 1;
        }
      case ATTRIBUTE_HEALTH:
        if (age < 11) {
          ret -= 2;
        } else if (age < 16) {
          ret -= 1;
        }
      case ATTRIBUTE_CHARISMA:
        if (age < 11) {
          ret += 2;
        } else if (age < 16) {
          ret -= 1;
        } else if (age > 70) {
          ret += 3;
        } else if (age > 52) {
          ret += 2;
        } else if (age > 35) {
          ret += 1;
        }
      case ATTRIBUTE_INTELLIGENCE:
        if (age < 11) {
          ret -= 3;
        } else if (age < 16) {
          ret -= 1;
        } else if (age > 70) {
          ret += 3;
        } else if (age > 52) {
          ret += 2;
        } else if (age > 35) {
          ret += 1;
        }
      case ATTRIBUTE_WISDOM:
        if (age < 11) {
          ret -= 2;
        } else if (age < 16) {
          ret -= 1;
        } else if (age > 70) {
          ret += 2;
        } else if (age > 52) {
          ret += 1;
        }
      case ATTRIBUTE_HEART:
        if (age < 11) {
          ret += 2;
        } else if (age < 16) {
          ret += 1;
        } else if (age > 70) {
          ret -= 2;
        } else if (age > 52) {
          ret -= 1;
        }
    }
    // Physical stats want to know: Are you paralyzed?
    if (attribute == ATTRIBUTE_STRENGTH ||
        attribute == ATTRIBUTE_AGILITY ||
        attribute == ATTRIBUTE_HEALTH) {
      if (special[SPECIALWOUND_NECK] != 1 ||
          special[SPECIALWOUND_UPPERSPINE] != 1) {
        ret = 1;
      } else if (special[SPECIALWOUND_LOWERSPINE] != 1) {
        ret >>= 2;
      }
    }
    // Agility wants to know: Do you have legs?
    if (attribute == ATTRIBUTE_AGILITY) {
      int legok = 2;
      if (wound[BODYPART_LEG_RIGHT] & WOUND_NASTYOFF != 0 ||
          wound[BODYPART_LEG_RIGHT] & WOUND_CLEANOFF != 0) {
        legok--;
      }
      if (wound[BODYPART_LEG_LEFT] & WOUND_NASTYOFF != 0 ||
          wound[BODYPART_LEG_LEFT] & WOUND_CLEANOFF != 0) {
        legok--;
      }
      if (legok == 0) {
        ret >>= 2;
      } else if (legok == 1) {
        ret >>= 1;
      }
    }
    // Charisma wants to know: How fucked up does your face look?
    if (attribute == ATTRIBUTE_CHARISMA) {
      int disfigs = 0;
      if (special[SPECIALWOUND_TEETH] < TOOTHNUM) {
        disfigs++;
      }
      if (special[SPECIALWOUND_TEETH] < TOOTHNUM ~/ 2) {
        disfigs++;
      }
      if (special[SPECIALWOUND_TEETH] == 0) {
        disfigs++;
      }
      if (special[SPECIALWOUND_RIGHTEYE] == 0) {
        disfigs += 2;
      }
      if (special[SPECIALWOUND_LEFTEYE] == 0) {
        disfigs += 2;
      }
      if (special[SPECIALWOUND_TONGUE] == 0) {
        disfigs += 3;
      }
      if (special[SPECIALWOUND_NOSE] == 0) {
        disfigs += 3;
      }
      ret -= disfigs;
    }
    // Finish now if not using juice to avoid bounds check.
    if (!usejuice) {
      return ret;
    }
    // Never use juice to increase stats for the opposite ideology!
    if (attribute == ATTRIBUTE_WISDOM && align != ALIGN_CONSERVATIVE) {
      usejuice = false;
    }
    if (attribute == ATTRIBUTE_HEART && align != ALIGN_LIBERAL) {
      usejuice = false;
    }
    // Effects of juice on the character's attributes
    if (usejuice) {
      final beforeJuice = ret;
      if (juice <= -50) {
        ret = 1;
      } else if (juice <= -10) {
        ret = (ret.toDouble() * 0.59999999999999998).truncate();
      } else if (juice < 0) {
        ret = (ret.toDouble() * 0.80000000000000004).truncate();
      } else if (juice >= 10) {
        if (juice < 50) {
          ret += 1;
        } else if (juice < 100) {
          ret = (ret.toDouble() * 1.1000000000000001 + 2.0).truncate();
        } else if (juice < 200) {
          ret = (ret.toDouble() * 1.2 + 3.0).truncate();
        } else if (juice < 500) {
          ret = (ret.toDouble() * 1.3 + 4.0).truncate();
        } else if (juice < 1000) {
          ret = (ret.toDouble() * 1.3999999999999999 + 5.0).truncate();
        } else {
          ret = (ret.toDouble() * 1.5 + 6.0).truncate();
        }
      }
      final effect = juiceContext == null
          ? ret - beforeJuice
          : game.rules.scale(juiceContext, ret - beforeJuice);
      ret =
          beforeJuice +
          game.rules.scale(
            juice < 0
                ? CampaignRule.juiceAttributePenaltyPercent
                : CampaignRule.juiceAttributeBonusPercent,
            effect,
          );
      // Debilitations for temporary injuries in attributes based
      // on physical appearance or performance, because people who
      // are bleeding all over are less strong, agile, and charismatic
      // it is also hard to think when you are in severe pain
      if (attribute == ATTRIBUTE_STRENGTH ||
          attribute == ATTRIBUTE_AGILITY ||
          attribute == ATTRIBUTE_CHARISMA ||
          attribute == ATTRIBUTE_INTELLIGENCE) {
        ret = ((0.5 + ret.toDouble()) * blood.toDouble() / 100.0).truncate();
      }
    }
    // Bounds check attributes
    if (ret < 1) {
      ret = 1;
    }
    if (ret > MAXATTRIBUTE) {
      ret = MAXATTRIBUTE;
    }
    return ret;
  }

  int attributeRoll(int attribute) {
    final returnValue = game.rollCheck(getAttribute(attribute, true));
    // Roll on the attribute value
    return returnValue;
  }

  bool attributeCheck(int attribute, int difficulty) {
    return attributeRoll(attribute) >= difficulty;
  }

  int skillRoll(int skill) {
    // Take skill strength
    final skillValue = skills[skill].value;
    // plus the skill's associate attribute
    final attributeValue = getAttribute(skills[skill].getAttribute(), true);
    int adjustedAttributeValue = 0;
    switch (skill) {
      case SKILL_SECURITY:
        adjustedAttributeValue = skillValue;
      case SKILL_SEDUCTION:
        adjustedAttributeValue =
            (4 * attributeValue +
                2 * getAttribute(ATTRIBUTE_HEALTH, true) +
                getAttribute(ATTRIBUTE_STRENGTH, true) +
                getAttribute(ATTRIBUTE_AGILITY, true)) ~/
            8;
      default:
        adjustedAttributeValue = attributeValue ~/ 2 > skillValue + 3
            ? skillValue + 3
            : attributeValue ~/ 2;
    }
    // add the adjusted attribute and skill to get the adjusted skill total
    // that will be rolled on
    int returnValue = game.rollCheck(skillValue + adjustedAttributeValue);
    // Special skill handling
    switch (skill) {
      case SKILL_PSYCHOLOGY:
      case SKILL_LAW:
      case SKILL_SECURITY:
      case SKILL_COMPUTERS:
      case SKILL_MUSIC:
      case SKILL_ART:
      case SKILL_RELIGION:
      case SKILL_SCIENCE:
      case SKILL_BUSINESS:
      case SKILL_TEACHING:
      case SKILL_FIRSTAID:
        if (skills[skill].value == 0) {
          returnValue = 0;
          break;
        }
      case SKILL_STEALTH:
        {
          double stealth = getArmor().getStealthValue().toDouble();
          for (int i = 1; i < getArmor().getQuality(); i++) {
            stealth = float32(stealth * 0.80000000000000004);
          }
          if (getArmor().isDamaged()) {
            stealth = float32(stealth * 0.5);
          }
          returnValue = (returnValue * stealth).truncate();
          returnValue ~/= 2;
          // Shredded clothes get you no stealth.
          if (getArmor().getQuality() > getArmor().getQualityLevels()) {
            returnValue = 0;
          }
        }
      case SKILL_SEDUCTION:
      case SKILL_PERSUASION:
        break;
      case SKILL_DISGUISE:
        {
          // Check for appropriate uniform
          final uniformed = game.hasDisguise(this);
          // Ununiformed disguise checks automatically fail
          if (uniformed == 0) {
            returnValue = 0;
            break;
          } else {
            if (uniformed == 2) {
              returnValue >>= 1;
            }
          }
          // Bloody, damaged clothing hurts disguise check
          if (getArmor().isBloody()) {
            returnValue >>= 1;
          }
          if (getArmor().isDamaged()) {
            returnValue >>= 1;
          }
          // Carrying corpses or having hostages is very bad for disguise
          if (prisoner != null) {
            returnValue >>= 2;
            break;
          }
        }
    }
    return returnValue;
  }

  bool skillCheck(int skill, int difficulty) {
    return skillRoll(skill) >= difficulty;
  }

  void stopHaulingMe() {
    for (int p = 0; p < game.pool.length; p++) {
      if (game.pool[p].prisoner == this) {
        game.pool[p].prisoner = null;
      }
    }
  }

  void train(int trainedskill, int experience, int upto) {
    if (experience <= 0) return;
    final rules = game.rules;
    final limit = math.min(upto, skillCap(trainedskill, true));
    if (skills[trainedskill].value >= limit) return;
    // Terra Vitae already scales by aptitude. Substitute the current
    // attribute when requested, without applying the multiplier twice.
    final aptitude = skillCap(
      trainedskill,
      rules[CampaignRule.attributeSkillXp] == 1,
    );
    final award = math.max(1, experience * aptitude ~/ 6);
    final previous = skillExperience[trainedskill];
    skillExperience[trainedskill] += math.max(
      1,
      rules.scale(CampaignRule.skillXpPercent, award),
    );
    if (rules[CampaignRule.raidSkillUps] == 1 &&
        (game.mode == GAMEMODE_SITE || game.escapingSite) &&
        (game.activeSquad?.squad.contains(this) ?? false)) {
      _levelSkill(trainedskill, limit);
      return;
    }
    int abovenextlevel = 0;
    // only allow gaining experience on the new level if it doesn't put us over a level limit
    if (skills[trainedskill].value >= upto - 1 ||
        skills[trainedskill].value >= skillCap(trainedskill, true) - 1) {
      abovenextlevel = 0;
    } else {
      abovenextlevel = 50 + 5 * (1 + skills[trainedskill].value);
    }
    skillExperience[trainedskill] = math.min(
      skillExperience[trainedskill],
      100 + 10 * skills[trainedskill].value + abovenextlevel,
    );
    MonthWait.current?.trained(this, skillExperience[trainedskill] - previous);
  }

  void skillUp() {
    for (int s = 0; s < SKILLNUM; s++) {
      _levelSkill(s, skillCap(s, true));
    }
  }

  void _levelSkill(int s, int limit) {
    while (skills[s].value < limit) {
      final cost = 100 + 10 * skills[s].value;
      if (skillExperience[s] < cost) return;
      skillExperience[s] -= cost;
      skills[s].value++;
    }
    if (skills[s].value == limit) skillExperience[s] = 0;
  }

  bool enemy() {
    if (align == ALIGN_CONSERVATIVE) {
      return true;
    } else if (type == CREATURE_COP && align == ALIGN_MODERATE) {
      for (int i = 0; i < game.pool.length; i++) {
        if (game.pool[i] == this) {
          return false;
        }
      }
      return true;
    } else {
      return false;
    }
  }

  bool talkreceptive() {
    switch (type) {
      case CREATURE_WORKER_SERVANT:
      case CREATURE_WORKER_JANITOR:
      case CREATURE_WORKER_SWEATSHOP:
      case CREATURE_WORKER_FACTORY_CHILD:
      case CREATURE_TEENAGER:
      case CREATURE_SEWERWORKER:
      case CREATURE_COLLEGESTUDENT:
      case CREATURE_MUSICIAN:
      case CREATURE_MATHEMATICIAN:
      case CREATURE_TEACHER:
      case CREATURE_HSDROPOUT:
      case CREATURE_BUM:
      case CREATURE_POLITICALACTIVIST:
      case CREATURE_GANGMEMBER:
      case CREATURE_CRACKHEAD:
      case CREATURE_FASTFOODWORKER:
      case CREATURE_BARISTA:
      case CREATURE_BARTENDER:
      case CREATURE_TELEMARKETER:
      case CREATURE_PROSTITUTE:
      case CREATURE_GARBAGEMAN:
      case CREATURE_PLUMBER:
      case CREATURE_AMATEURMAGICIAN:
      case CREATURE_HIPPIE:
      case CREATURE_RETIREE:
      case CREATURE_HAIRSTYLIST:
      case CREATURE_CLERK:
      case CREATURE_MUTANT:
      case CREATURE_CHEERLEADER:
        return !enemy();
      default:
        return false;
    }
  }

  bool canDate(Creature a) {
    // Assume age appropriate for animals, tanks, etc.
    // (use other restrictions for these, like humorous rejections)
    if (animalGloss != 0 || a.animalGloss != 0) {
      return true;
    }
    // Prohibit anyone 10 or younger
    if (age < 11 || a.age < 11) {
      return false;
    }
    // Allow 11-15 year olds only if the other partner is
    // within 4 years age difference - Terra Vitae had this as 11-17 year olds but the age of consent in most states is 16
    if (age < 16 || a.age < 16) {
      return (age < a.age ? a.age - age : age - a.age) < 5;
    }
    // Allow anyone 16 or older - Terra Vitae had this as age 18 but the age of consent in most states is 16
    return true;
  }

  Future<void> die() async {
    alive = false;
    blood = 0;
    if (id == (await game.uniqueCreatures.ceo()).id) {
      await game.uniqueCreatures.newCEO();
    }
    if (id == (await game.uniqueCreatures.president()).id) {
      game.oldPresidentName.setText(game.execName[EXEC_PRESIDENT].toString());
      game.promoteVP();
      await game.uniqueCreatures.newPresident();
    }
    if (game.uniqueCreatures.tvLeaderState != UNIQUECREATURE_DEAD) {
      if (id == game.uniqueCreatures.tvLeader().id) {
        // Will be used daily to check for death of TV leader.
        game.uniqueCreatures.tvLeaderState = UNIQUECREATURE_DEAD;
        // The guard suppresses duplicate handling of one death, not the
        // death of the next leader in the same game session.
        game.tvLeaderAlreadyDied = false;
      }
    }
    game.adjustLobbyInfluence(type, -4 * align);
    await game.creatureAdjustArmyStrength(type, -align);
  }

  String heshe() {
    switch (genderLiberal) {
      case GENDER_MALE:
        return "he";
      case GENDER_FEMALE:
        return "she";
      default:
        return "xe";
    }
  }

  String hisher() {
    switch (genderLiberal) {
      case GENDER_MALE:
        return "his";
      case GENDER_FEMALE:
        return "her";
      default:
        return "xyr";
    }
  }

  String himher() {
    switch (genderLiberal) {
      case GENDER_MALE:
        return "him";
      case GENDER_FEMALE:
        return "her";
      default:
        return "xem";
    }
  }

  Weapon getWeapon() {
    if (isAnimal) return game._builtin(naturalAttackId);
    // Terra Vitae: modified to account for magic
    if (!isUnarmed()) {
      return weapon!;
    } else if (getSkill(SKILL_MAGIC) > getSkill(SKILL_POWERS)) {
      return game.weaponMagic();
    } else if (getSkill(SKILL_MAGIC) < getSkill(SKILL_POWERS)) {
      return game.weaponPowers();
    } else if (getSkill(SKILL_POWERS) > 0) {
      return game.weaponPowers();
    } else if (getArmor().getItemtypename() == "ARMOR_BATTLESUIT") {
      return game.weaponSuit();
    } else {
      return game.weaponNone();
    }
  }

  bool willDoRangedAttack(bool forceRanged, bool forceMelee) {
    if (isAnimal) {
      return getWeapon().getAttack(forceRanged, forceMelee, true)?.ranged ??
          false;
    }
    if (weapon != null) {
      final reloadAllowed = canReload();
      return weapon!.getAttack(forceRanged, forceMelee, reloadAllowed) !=
              null &&
          weapon!.getAttack(forceRanged, forceMelee, reloadAllowed)!.ranged &&
          (!weapon!
                  .getAttack(forceRanged, forceMelee, reloadAllowed)!
                  .usesAmmo ||
              weapon!.getAmmoamount() != 0);
    } else {
      return false;
    }
  }

  bool canReload() {
    for (int i = 0; i < clips.length; i++) {
      if (getWeapon().acceptsClip(clips[i])) {
        return true;
      }
    }
    return false;
  }

  bool willReload(bool forceRanged, bool forceMelee) {
    return getWeapon().usesAmmo() &&
        getWeapon().getAmmoamount() == 0 &&
        canReload() &&
        getWeapon().getAttack(forceRanged, forceMelee, false) != null &&
        getWeapon().getAttack(forceRanged, forceMelee, false)!.usesAmmo;
  }

  bool reload(bool wasteful) {
    if (getWeapon().usesAmmo() &&
        clips.isNotEmpty &&
        (wasteful || getWeapon().getAmmoamount() == 0)) {
      final r = weapon!.reload(clips.first);
      if (clips.first.empty()) {
        removeEntry(clips, 0);
      }
      return r;
    } else {
      return false;
    }
  }

  bool readyAnotherThrowingWeapon() {
    bool r = false;
    if (extraThrowingWeapons.isNotEmpty) {
      weapon = extraThrowingWeapons.first.split(1);
      if (extraThrowingWeapons.first.empty()) {
        removeEntry(extraThrowingWeapons, 0);
      }
      r = true;
    }
    hasThrownWeapon = false;
    return r;
  }

  int countClips() {
    int sum = 0;
    for (int i = 0; i < clips.length; i++) {
      sum += clips[i].getNumber();
    }
    return sum;
  }

  bool takeClipsFromItem(Item clip, int number) {
    if (clip.isClip()) {
      return takeClips(clip as Clip, number);
    } else {
      return false;
    }
  }

  bool takeClips(Clip clip, int number) {
    if (isAnimal) return false;
    if (number + countClips() >= 9) {
      number = 9 - countClips();
    }
    if (number > clip.getNumber()) {
      number = clip.getNumber();
    }
    if (number > 0 && getWeapon().acceptsClip(clip)) {
      final Clip? c = clip.split(number);
      clips.add(c!);
      return true;
    } else {
      return false;
    }
  }

  bool takeClipsByType(ClipType ct, int number) {
    final c = Clip(game, ct, number);
    return takeClips(c, number);
  }

  void giveWeapon(Weapon w, List<Item>? lootpile) {
    if (!isAnimal) _equipWeapon(w, lootpile);
  }

  void _equipWeapon(Weapon w, List<Item>? lootpile) {
    if (weapon != null && !w.empty()) {
      if (weapon!.isThrowable() && weapon!.isSameType(w)) {
        final takeNumber = 10 - countWeapons();
        if (takeNumber > 0) {
          extraThrowingWeapons.add(w.split(1)!);
        }
      } else {
        if (lootpile == null) {
          extraThrowingWeapons.clear();
        } else {
          lootpile.add(weapon!);
          while (extraThrowingWeapons.isNotEmpty) {
            lootpile.add(extraThrowingWeapons.last);
            extraThrowingWeapons.removeLast();
          }
        }
        weapon = w.split(1);
        if (lootpile == null) {
          for (int i = clips.length - 1; i >= 0; i--) {
            if (!weapon!.acceptsClip(clips[i])) {
              removeEntry(clips, i);
            }
          }
        } else {
          for (int i = clips.length - 1; i >= 0; i--) {
            if (!weapon!.acceptsClip(clips[i])) {
              lootpile.add(clips[i]);
              clips.removeAt(i);
            }
          }
        }
      }
    } else if (!w.empty()) {
      dropWeaponsAndClips(lootpile);
      weapon = w.split(1);
    }
  }

  void giveWeaponType(WeaponType wt, List<Item>? lootpile) {
    final w = Weapon(game, wt, 1);
    giveWeapon(w, lootpile);
  }

  void dropWeaponsAndClips(List<Item>? lootpile) {
    hasThrownWeapon = false;
    if (weapon != null) {
      lootpile?.add(weapon!);
      weapon = null;
    }
    while (extraThrowingWeapons.isNotEmpty) {
      lootpile?.add(extraThrowingWeapons.last);
      extraThrowingWeapons.removeLast();
    }
    while (clips.isNotEmpty) {
      lootpile?.add(clips.last);
      clips.removeLast();
    }
  }

  void dropWeapon(List<Item>? lootpile) {
    if (extraThrowingWeapons.isNotEmpty) {
      hasThrownWeapon = true;
    }
    if (weapon != null) {
      lootpile?.add(weapon!);
      weapon = null;
    }
  }

  int countWeapons() {
    int sum = 0;
    if (weapon != null) {
      sum++;
    }
    for (int i = 0; i < extraThrowingWeapons.length; i++) {
      sum += extraThrowingWeapons[i].getNumber();
    }
    return sum;
  }

  void giveArmor(Armor a, List<Item>? lootpile) {
    if (!a.empty()) {
      strip(lootpile);
      armor = a.split(1);
    }
  }

  void giveArmorType(ArmorType at, List<Item>? lootpile) {
    final a = Armor(game, at, 1, 1);
    giveArmor(a, lootpile);
  }

  void strip(List<Item>? lootpile) {
    if (armor != null) {
      lootpile?.add(armor!);
      armor = null;
    }
  }

  String getWeaponString(int subtype) {
    String r = '';
    if (isArmed()) {
      if (isUnarmed()) {
        r = getWeapon().getNameVariant(subtype);
      } else {
        r = weapon!.getNameVariant(subtype);
        if (weapon!.usesAmmo()) {
          r += " (${weapon!.getAmmoamount()}/${countClips()})";
        } else if (weapon!.isThrowable()) {
          r += " (1/${countWeapons() - 1})";
        }
      }
    } else if (extraThrowingWeapons.isNotEmpty) {
      r = extraThrowingWeapons[0].getNameVariant(subtype);
      r += " (0/${countWeapons()})";
    } else {
      r = "None";
    }
    return r;
  }

  bool weaponIsConcealed() {
    if (isArmed()) {
      return getArmor().concealsWeapon(getWeapon());
    } else {
      return true;
    }
  }

  void setLiberalDeath(int deathclass) {
    int p = 0;
    deathType = deathclass;
    for (p = 0; p.toUnsigned(32) < game.pool.length; p++) {
      if (game.pool[p].hireId == id) {
        game.pool[p].setLiberalDeath(deathclass);
      }
    }
  }

  bool isIndecent() {
    if (isNaked()) {
      return true;
    } else if (getArmor().getItemtypename() == "ARMOR_SWIM") {
      if (game.laws[LAW_SEXUALFREEDOM] == -2) {
        return true;
      } else if (genderConservative == GENDER_FEMALE) {
        if (game.laws[LAW_WOMEN] < 0) {
          return true;
        } else {
          return false;
        }
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  int getAimPreference() {
    return game.lookupCreatureType(typeIdname)!.storedAimPreference;
  }

  void nameCreature() {
    if (!dontname) {
      game.generateName(name, genderLiberal);
      properName.setText(name.toString());
      dontname = true;
    }
  }
}

class UniqueCreatures {
  UniqueCreatures(this.game) {
    storedCeo = Creature(game);
    storedPres = Creature(game);
    storedTvLeader = Creature(game);
    storedSupervillain1 = Creature(game);
    storedSupervillain2 = Creature(game);
    storedSupervillain3 = Creature(game);
    ceoId = -1;
    presID = -1;
    tvLeaderID = -1;
  }

  UniqueCreatures.fromXml(this.game, String inputXml) {
    storedCeo = Creature(game);
    storedPres = Creature(game);
    storedTvLeader = Creature(game);
    storedSupervillain1 = Creature(game);
    storedSupervillain2 = Creature(game);
    storedSupervillain3 = Creature(game);
    bool hasPresidentId = false;
    bool hasPresidentRecord = false;
    final xml = XmlRecord();
    xml.setDoc(inputXml);
    xml.findElem(null);
    xml.intoElem();
    while (xml.findElem(null)) {
      final tag = xml.getTagName();
      if (tag == "CEO" ||
          tag == "Pres" ||
          tag == "TV_Leader" ||
          tag == "Supervillain1_" ||
          tag == "Supervillain2_" ||
          tag == "Supervillain3_") {
        xml.intoElem();
        xml.findElem(null);
        if (tag == "CEO") {
          storedCeo.copyFrom(Creature.fromXml(game, xml.getSubDoc()));
        } else if (tag == "Pres") {
          final record = xml.getSubDoc();
          storedPres.copyFrom(Creature.fromXml(game, record));
          hasPresidentRecord =
              record.contains("<id>") && storedPres.type == CREATURE_POLITICIAN;
        } else if (tag == "TV_Leader") {
          storedTvLeader.copyFrom(Creature.fromXml(game, xml.getSubDoc()));
        } else if (tag == "Supervillain1_") {
          storedSupervillain1.copyFrom(Creature.fromXml(game, xml.getSubDoc()));
        } else if (tag == "Supervillain2_") {
          storedSupervillain2.copyFrom(Creature.fromXml(game, xml.getSubDoc()));
        } else if (tag == "Supervillain3_") {
          storedSupervillain3.copyFrom(Creature.fromXml(game, xml.getSubDoc()));
        }
        xml.outOfElem();
      } else if (tag == "CEO_ID") {
        ceoId = parseInt(xml.getData());
      } else if (tag == "CEO_state") {
        ceoState = parseInt(xml.getData());
      } else if (tag == "Pres_ID") {
        presID = parseInt(xml.getData());
        hasPresidentId = true;
      } else if (tag == "Pres_state") {
        presState = parseInt(xml.getData());
      } else if (tag == "TV_Leader_ID") {
        tvLeaderID = parseInt(xml.getData());
      } else if (tag == "TV_Leader_state") {
        tvLeaderState = parseInt(xml.getData());
      } else if (tag == "Supervillain1_ID") {
        supervillain1ID = parseInt(xml.getData());
      } else if (tag == "Supervillain1_Type") {
        supervillain1Type = parseInt(xml.getData());
      } else if (tag == "Evil_Plan_1_Status") {
        evilPlan1Status = parseInt(xml.getData());
      } else if (tag == "Villain_Alignment_1") {
        villainAlignment1 = parseInt(xml.getData());
      } else if (tag == "Villain_Base_1") {
        villainBase1 = parseInt(xml.getData());
      } else if (tag == "Secret_Base_1_Explored") {
        secretBase1Explored = parseInt(xml.getData());
      } else if (tag == "Supervillain2_ID") {
        supervillain2ID = parseInt(xml.getData());
      } else if (tag == "Supervillain2_Type") {
        supervillain2Type = parseInt(xml.getData());
      } else if (tag == "Evil_Plan_2_Status") {
        evilPlan2Status = parseInt(xml.getData());
      } else if (tag == "Villain_Alignment_2") {
        villainAlignment2 = parseInt(xml.getData());
      } else if (tag == "Villain_Base_2") {
        villainBase2 = parseInt(xml.getData());
      } else if (tag == "Secret_Base_2_Explored") {
        secretBase2Explored = parseInt(xml.getData());
      } else if (tag == "Supervillain3_ID") {
        supervillain3ID = parseInt(xml.getData());
      } else if (tag == "Supervillain3_Type") {
        supervillain3Type = parseInt(xml.getData());
      } else if (tag == "Evil_Plan_3_Status") {
        evilPlan3Status = parseInt(xml.getData());
      } else if (tag == "Villain_Alignment_3") {
        villainAlignment3 = parseInt(xml.getData());
      } else if (tag == "Villain_Base_3") {
        villainBase3 = parseInt(xml.getData());
      } else if (tag == "Secret_Base_3_Explored") {
        secretBase3Explored = parseInt(xml.getData());
      } else {
        game.addText(
          "UniqueCreatures::UniqueCreatures: failed to load unique creature data tag ",
        );
        game.addText(tag);
        throw const FormatException("Invalid unique creature data");
      }
    }
    // Original 40705 saves mirror CEO_ID in Pres_ID. The actual president
    // is stored separately in Pres. Never substitute a placeholder actor.
    if (hasPresidentId &&
        hasPresidentRecord &&
        presID == ceoId &&
        presID >= 0) {
      presID = storedPres.id;
    }
  }

  final TerraSimulation game;
  late Creature storedCeo;
  int ceoId = 0;
  late Creature storedPres;
  int presID = 0;
  late Creature storedTvLeader;
  int tvLeaderID = 0;
  late Creature storedSupervillain1;
  int supervillain1ID = 0;
  int supervillain1Type = 0;
  int evilPlan1Status = 0;
  int villainAlignment1 = 0;
  int villainBase1 = 0;
  int secretBase1Explored = 0;
  late Creature storedSupervillain2;
  int supervillain2ID = 0;
  int supervillain2Type = 0;
  int evilPlan2Status = 0;
  int villainBase2 = 0;
  int villainAlignment2 = 0;
  int secretBase2Explored = 0;
  late Creature storedSupervillain3;
  int supervillain3ID = 0;
  int supervillain3Type = 0;
  int evilPlan3Status = 0;
  int villainBase3 = 0;
  int villainAlignment3 = 0;
  int secretBase3Explored = 0;
  int ceoState = 0;
  int presState = 0;
  int tvLeaderState = 0;

  Future<Creature> ceo() async {
    if (ceoId == -1) {
      await newCEO();
    }
    return storedCeo;
  }

  Future<Creature> president() async {
    if (presID == -1) {
      await newPresident();
    }
    return storedPres;
  }

  Creature tvLeader() {
    if (tvLeaderID == -1) {
      return findTVLeader();
    } else {
      return storedTvLeader;
    }
  }

  Creature supervillain(int index) {
    switch (index) {
      case 0:
        return storedSupervillain1;
      case 1:
        return storedSupervillain2;
      case 2:
        return storedSupervillain3;
      default:
        return storedSupervillain1;
    }
  }

  Future<void> initialize() async {
    await newCEO();
    await newPresident();
    await tvLeaderDeath();
    supervillain1ID = -1;
    supervillain1Type = -1;
    evilPlan1Status = EVIL_PLAN_NONEXISTENT;
    supervillain1Type = SUPERVILLAIN_TYPE_NOVILLAIN;
    villainAlignment1 = 0;
    secretBase1Explored = 0;
    supervillain2ID = -1;
    supervillain2Type = -1;
    evilPlan2Status = EVIL_PLAN_NONEXISTENT;
    supervillain2Type = SUPERVILLAIN_TYPE_NOVILLAIN;
    villainAlignment2 = 0;
    secretBase2Explored = 0;
    supervillain3ID = -1;
    supervillain3Type = -1;
    evilPlan3Status = EVIL_PLAN_NONEXISTENT;
    supervillain3Type = SUPERVILLAIN_TYPE_NOVILLAIN;
    villainAlignment3 = 0;
    secretBase3Explored = 0;
  }

  Future<void> newCEO() async {
    await game.makeCreature(storedCeo, CREATURE_CORPORATE_CEO);
    ceoId = storedCeo.id;
    ceoState = UNIQUECREATURE_ALIVE;
  }

  Future<void> newPresident() async {
    await game.makeCreature(storedPres, CREATURE_POLITICIAN);
    presID = storedPres.id;
    presState = UNIQUECREATURE_ALIVE;
    storedPres.dontname = true;
    // Turn into President (not just random pol)
    final presName = game.execName[EXEC_PRESIDENT].toString();
    storedPres.name.setText(
      "President ${presName.substring(presName.indexOf(String.fromCharCode(Key.space), 0) + 1)}",
    );
    storedPres.properName.setText(game.execName[EXEC_PRESIDENT].toString());
    switch (game.executive[EXEC_PRESIDENT]) {
      case ALIGN_MODERATE:
        storedPres.align = ALIGN_MODERATE;
        storedPres.setAttribute(
          ATTRIBUTE_WISDOM,
          storedPres.getAttribute(ATTRIBUTE_WISDOM, false) ~/ 2,
        );
        storedPres.setAttribute(
          ATTRIBUTE_HEART,
          storedPres.getAttribute(ATTRIBUTE_WISDOM, false),
        );
      case ALIGN_LIBERAL:
      case ALIGN_ELITELIBERAL:
        storedPres.align = ALIGN_LIBERAL;
        storedPres.setAttribute(
          ATTRIBUTE_HEART,
          storedPres.getAttribute(ATTRIBUTE_WISDOM, false),
        );
        storedPres.setAttribute(ATTRIBUTE_WISDOM, 1);
    }
  }

  Creature findTVLeader() {
    int i = 0;
    int j = 0;
    for (i = 0; i.toUnsigned(32) < game.pool.length; i++) {
      if (game.pool[i].type == CREATURE_TERRAVITAE_LEADER) {
        return game.pool[i];
      }
    }
    // If not in the LCS, then is someone dating her?
    for (i = 0; i.toUnsigned(32) < game.dates.length; i++) {
      for (j = 0; j.toUnsigned(32) < game.dates[i].date.length; j++) {
        if (game.dates[i].date[j].type == CREATURE_TERRAVITAE_LEADER) {
          return game.dates[i].date[j];
        }
      }
    }
    // How about a recruitment meeting?
    for (i = 0; i.toUnsigned(32) < game.recruits.length; i++) {
      if (game.recruits[i].recruit!.type == CREATURE_TERRAVITAE_LEADER) {
        return game.recruits[i].recruit!;
      }
    }
    // If we haven't gotten here, return the basic TV leader.
    return storedTvLeader;
  }

  void _promoteLeader(Creature successor) {
    successor.type = CREATURE_TERRAVITAE_LEADER;
    successor.typeIdname = 'CREATURE_TERRAVITAE_LEADER';
    tvLeaderID = successor.id;
    tvLeaderState = successor.flag & CREATUREFLAG_SLEEPER == 0
        ? UNIQUECREATURE_LIBERAL
        : UNIQUECREATURE_ALIVE;
    // Encounters and the unique-character save record use this copy.
    storedTvLeader.copyFrom(successor);
  }

  Future<void> tvLeaderDeath() async {
    int killTerraVitae = 0;
    if (game.vivianPinesSpawned != 0) {
      // Look for an LCS member to succeed the Terra Vitae leader. This person must have more juice more than the highest juice individual in Terra Vitae not in the LCS.
      int minjuice = 100 + game.terraVitaeJuice;
      int i = 0;
      int j = 0;
      int besttv = 0;
      int bestjuice = 0;
      int newtype = 0;
      if (minjuice > (400 + game.terraVitaeJuice) ~/ 2) {
        minjuice = (400 + game.terraVitaeJuice) ~/ 2;
      }
      i = 0;
      besttv = -1;
      bestjuice = minjuice;
      for (; i.toUnsigned(32) < game.pool.length; i++) {
        if (game.pool[i].juice > bestjuice) {
          if (game.pool[i].type == CREATURE_TERRAVITAE_AGENT ||
              game.pool[i].type == CREATURE_TERRAVITAE_STUDENT ||
              game.pool[i].type == CREATURE_TERRAVITAE_SPOUSE ||
              game.pool[i].type == CREATURE_SUPERHERO) {
            if (game.pool[i].alive) {
              // We found one!
              besttv = i;
              bestjuice = game.pool[i].juice;
            }
          }
        }
      }
      if (besttv >= 0) {
        game.erase();
        game.setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        game.move(2, 0);
        game.addText("Your liberal ", game.gameLog);
        game.addText(game.pool[besttv].name, game.gameLog);
        game.addText(" has succeeded ", game.gameLog);
        game.addText(storedTvLeader.name, game.gameLog);
        game.addText(" as leader of Terra Vitae!", game.gameLog);
        _promoteLeader(game.pool[besttv]);
        await game.readKey();
        return;
      }
      if (game.terraVitaeJuice < 200) {
        killTerraVitae = 1;
      } else {
        game.terraVitaeJuice -= 1 + game.rng.draw(200);
        if (game.terraVitaeJuice < 0) {
          game.terraVitaeJuice = 0;
          killTerraVitae = 1;
        }
      }
      if (killTerraVitae != 0) {
        i = 0;
        besttv = -1;
        bestjuice = 100;
        for (; i.toUnsigned(32) < game.pool.length; i++) {
          if (game.pool[i].juice > bestjuice) {
            if (game.pool[i].type == CREATURE_TERRAVITAE_AGENT ||
                game.pool[i].type == CREATURE_TERRAVITAE_STUDENT ||
                game.pool[i].type == CREATURE_TERRAVITAE_SPOUSE ||
                game.pool[i].type == CREATURE_SUPERHERO) {
              if (game.pool[i].alive) {
                // We found one!
                besttv = i;
                bestjuice = game.pool[i].juice;
              }
            }
          }
        }
        // Phew! We found one! Terra Vitae lives on through the LCS!
        if (besttv >= 0) {
          game.erase();
          game.move(2, 0);
          game.addText("Your liberal ", game.gameLog);
          game.addText(game.pool[besttv].name, game.gameLog);
          game.addText(" has succeeded ", game.gameLog);
          game.addText(storedTvLeader.name, game.gameLog);
          game.addText(" as leader of Terra Vitae!", game.gameLog);
          _promoteLeader(game.pool[besttv]);
          await game.readKey();
          return;
        }
      } else {
        // Terra Vitae promotes one of their own from their non-LCS ranks.
        final formerTVLeaderName = FixedText(200);
        formerTVLeaderName.setText(storedTvLeader.name.toString());
        game.erase();
        game.move(2, 0);
        await game.makeCreature(storedTvLeader, CREATURE_TERRAVITAE_LEADER);
        tvLeaderID = storedTvLeader.id;
        tvLeaderState = UNIQUECREATURE_ALIVE;
        game.addText(storedTvLeader.name, game.gameLog);
        game.addText(" has succeeded ", game.gameLog);
        game.addText(formerTVLeaderName, game.gameLog);
        game.addText("as leader of Terra Vitae!", game.gameLog);
        await game.readKey();
        return;
      }
      // We're here. Terra Vitae disintigrates due to having no leader.
      game.erase();
      game.move(2, 0);
      game.addText(
        "Terra Vitae has nobody with the courage or the grace to continue its quest.",
        game.gameLog,
      );
      await game.readKey();
      tvLeaderState = UNIQUECREATURE_DEAD;
      game.terraVitaeJuice = 0;
      game.terraVitaeHealth = 0;
      i = 0;
      j = 0;
      for (; i.toUnsigned(32) < game.pool.length; i++) {
        switch (game.pool[i].type) {
          case CREATURE_TERRAVITAE_AGENT:
            newtype = CREATURE_VETERAN;
          case CREATURE_TERRAVITAE_STUDENT:
            newtype = CREATURE_COLLEGESTUDENT;
          case CREATURE_TERRAVITAE_SPOUSE:
            newtype = CREATURE_POLITICALACTIVIST;
          default:
            newtype = -1;
        }
        if (newtype >= 0) {
          game.pool[i].type = newtype;
          j++;
          if (j >= 15) {
            j = 0;
          }
          game.move(2 + j, 0);
          game.addText(game.pool[i].name, game.gameLog);
          game.addText(" is now just a(n) ", game.gameLog);
          game.addText(game.pool[i].getTypeName(), game.gameLog);
          await game.readKey();
        }
      }
      return;
    } else {
      await game.makeCreature(storedTvLeader, CREATURE_TERRAVITAE_LEADER);
      tvLeaderID = storedTvLeader.id;
      tvLeaderState = UNIQUECREATURE_ALIVE;
      storedTvLeader.name.setText("Vivian Pines");
      storedTvLeader.properName.setText("Vivian Pines");
      storedTvLeader.dontname = true;
      storedTvLeader.genderLiberal = storedTvLeader.genderConservative =
          GENDER_FEMALE;
      storedTvLeader.setAttribute(ATTRIBUTE_AGILITY, 10);
      storedTvLeader.setAttribute(ATTRIBUTE_CHARISMA, 8);
      storedTvLeader.setAttribute(ATTRIBUTE_HEALTH, 10);
      storedTvLeader.setAttribute(ATTRIBUTE_HEART, 7);
      storedTvLeader.setAttribute(ATTRIBUTE_INTELLIGENCE, 10);
      storedTvLeader.setAttribute(ATTRIBUTE_STRENGTH, 7);
      storedTvLeader.setAttribute(ATTRIBUTE_WISDOM, 10);
      storedTvLeader.juice = 100;
      storedTvLeader.age = 24;
      storedTvLeader.setSkill(SKILL_DODGE, 7);
      storedTvLeader.setSkill(SKILL_KNIFE, 6);
      storedTvLeader.setSkill(SKILL_LAW, 3);
      storedTvLeader.setSkill(SKILL_HANDTOHAND, 5);
      storedTvLeader.setSkill(SKILL_PISTOL, 4);
      storedTvLeader.setSkill(SKILL_RELIGION, 3);
      storedTvLeader.setSkill(SKILL_RIFLE, 4);
      storedTvLeader.setSkill(SKILL_SCIENCE, 8);
      storedTvLeader.setSkill(SKILL_SEDUCTION, 6);
      storedTvLeader.setSkill(SKILL_SWORD, 6);
      storedTvLeader.setSkill(SKILL_TEACHING, 5);
      storedTvLeader.setSkill(SKILL_WRITING, 4);
      storedTvLeader.setSkill(SKILL_MAGIC, 0);
      storedTvLeader.setSkill(SKILL_POWERS, 0);
      final neww = Weapon(
        game,
        game.weaponTypes[game.weaponTypeIndex("WEAPON_DAISHO")],
        1,
      );
      storedTvLeader.giveWeapon(neww, null);
      game.vivianPinesSpawned = 1;
      return;
    }
  }

  Future<int> getSupervillainIndex(int sourceid, bool islocation) async {
    int i = 0;
    int counter = 0;
    if (islocation) {
      for (i = 0; i.toUnsigned(32) < game.locations.length; i++) {
        if (i == sourceid) {
          return counter;
        } else if (game.locations[i].type == SITE_EVIL_SUPERVILLAIN) {
          counter++;
        }
      }
    } else {
      if (supervillain1ID == sourceid) {
        return 0;
      } else if (supervillain2ID == sourceid) {
        return 1;
      } else if (supervillain3ID == sourceid) {
        return 2;
      }
    }
    game.addText(
      "UniqueCreatures::Get_Supervillain_Index: error reached end of array!",
    );
    await game.readKey();
    game.endGame(1);
  }

  Future<int> getSupervillainType(int index) async {
    if (index == 0) {
      return supervillain1Type;
    } else if (index == 1) {
      return supervillain2Type;
    } else if (index == 2) {
      return supervillain3Type;
    } else {
      game.addText("UniqueCreatures::Get_Supervillain_Type: index ");
      game.addText(index);
      game.addText(" bad");
      await game.readKey();
      game.endGame(1);
    }
  }

  bool supervillainTypeRepresented(int villaintype) {
    if (supervillain1Type == villaintype &&
        evilPlan1Status > EVIL_PLAN_NONEXISTENT) {
      return true;
    } else if (supervillain2Type == villaintype &&
        evilPlan2Status > EVIL_PLAN_NONEXISTENT) {
      return true;
    } else if (supervillain3Type == villaintype &&
        evilPlan3Status > EVIL_PLAN_NONEXISTENT) {
      return true;
    } else {
      return false;
    }
  }

  int canDefeatNEC() {
    if (secretBase1Explored != 0 &&
        secretBase2Explored != 0 &&
        secretBase3Explored != 0) {
      return 1;
    } else {
      return 0;
    }
  }

  String showXml() {
    final xml = XmlRecord();
    xml.addElem("uniquecreatures", null, 0);
    xml.intoElem();
    xml.addElem("CEO_ID", ceoId, 0);
    xml.addElem("CEO_state", ceoState, 0);
    xml.addElem("CEO", null, 0);
    xml.addChildSubDoc(storedCeo.showXml());
    // Keep ordinary reference saves byte-compatible. Only mirror the ID
    // when it can be recovered exactly from the embedded president.
    final mirror =
        ceoId >= 0 &&
        presID >= 0 &&
        presID == storedPres.id &&
        storedPres.type == CREATURE_POLITICIAN &&
        presState == ceoState;
    xml.addElem("Pres_ID", mirror ? ceoId : presID, 0);
    xml.addElem("Pres_state", presState, 0);
    xml.addElem("Pres", null, 0);
    xml.addChildSubDoc(storedPres.showXml());
    xml.addElem("TV_Leader_ID", tvLeaderID, 0);
    xml.addElem("TV_Leader_state", tvLeaderState, 0);
    xml.addElem("TV_Leader", null, 0);
    xml.addChildSubDoc(storedTvLeader.showXml());
    xml.addElem("Supervillain1_ID", supervillain1ID, 0);
    xml.addElem("Supervillain1_Type", supervillain1Type, 0);
    xml.addElem("Evil_Plan_1_Status", evilPlan1Status, 0);
    xml.addElem("Villain_Alignment_1", villainAlignment1, 0);
    xml.addElem("Villain_Base_1", villainBase1, 0);
    if (secretBase1Explored != 0) {
      xml.addElem("Secret_Base_1_Explored", secretBase1Explored, 0);
    }
    xml.addElem("Supervillain1_", null, 0);
    xml.addChildSubDoc(storedSupervillain1.showXml());
    xml.addElem("Supervillain2_ID", supervillain2ID, 0);
    xml.addElem("Supervillain2_Type", supervillain2Type, 0);
    xml.addElem("Evil_Plan_2_Status", evilPlan2Status, 0);
    xml.addElem("Villain_Alignment_2", villainAlignment2, 0);
    xml.addElem("Villain_Base_2", villainBase2, 0);
    if (secretBase2Explored != 0) {
      xml.addElem("Secret_Base_2_Explored", secretBase2Explored, 0);
    }
    xml.addElem("Supervillain2_", null, 0);
    xml.addChildSubDoc(storedSupervillain2.showXml());
    xml.addElem("Supervillain3_ID", supervillain3ID, 0);
    xml.addElem("Supervillain3_Type", supervillain3Type, 0);
    xml.addElem("Evil_Plan_3_Status", evilPlan3Status, 0);
    xml.addElem("Villain_Alignment_3", villainAlignment3, 0);
    xml.addElem("Villain_Base_3", villainBase3, 0);
    if (secretBase3Explored != 0) {
      xml.addElem("Secret_Base_3_Explored", secretBase3Explored, 0);
    }
    xml.addElem("Supervillain3_", null, 0);
    xml.addChildSubDoc(storedSupervillain3.showXml());
    return xml.getDoc();
  }

  Future<void> advanceEvilPlan(int index, int canseethings) async {
    int evilplanvalue = 0;
    if (index == 0) {
      evilplanvalue = evilPlan1Status;
    } else if (index == 1) {
      evilplanvalue = evilPlan2Status;
    } else if (index == 2) {
      evilplanvalue = evilPlan3Status;
    }
    if (evilplanvalue == EVIL_PLAN_NONEXISTENT) {
      await createSupervillain(index);
      evilplanvalue = EVIL_PLAN_TMINUSTHREEMONTHS;
    } else if (evilplanvalue == EVIL_PLAN_TMINUSONEMONTH) {
      evilplanvalue = EVIL_PLAN_TMINUSTHREEMONTHS;
      if (index == 0) {
        await game.completeEvilPlan(
          storedSupervillain1,
          supervillain1Type,
          villainAlignment1,
          canseethings,
        );
      } else if (index == 1) {
        await game.completeEvilPlan(
          storedSupervillain2,
          supervillain2Type,
          villainAlignment2,
          canseethings,
        );
      } else {
        await game.completeEvilPlan(
          storedSupervillain3,
          supervillain3Type,
          villainAlignment3,
          canseethings,
        );
      }
    } else {
      evilplanvalue++;
    }
    if (index == 0) {
      evilPlan1Status = evilplanvalue;
    } else if (index == 1) {
      evilPlan2Status = evilplanvalue;
    } else if (index == 2) {
      evilPlan3Status = evilplanvalue;
    }
  }

  Future<void> createSupervillain(int index) async {
    Creature? supervillain;
    int villaintype = SUPERVILLAIN_TYPE_NOVILLAIN;
    int villainalign = 0;
    final tempName = FixedText(20);
    if (index == 0) {
      supervillain = storedSupervillain1;
    } else if (index == 1) {
      supervillain = storedSupervillain2;
    } else if (index == 2) {
      supervillain = storedSupervillain3;
    }
    await game.makeCreature(supervillain!, CREATURE_SUPERVILLAIN);
    if (index == 0) {
      supervillain1ID = supervillain.id;
    } else if (index == 1) {
      supervillain2ID = supervillain.id;
    } else if (index == 2) {
      supervillain3ID = supervillain.id;
    }
    while (villaintype == SUPERVILLAIN_TYPE_NOVILLAIN) {
      villaintype = game.rng.draw(SUPERVILLAINTYPENUM);
    }
    if (index == 0) {
      supervillain1Type = villaintype;
    } else if (index == 1) {
      supervillain2Type = villaintype;
    } else if (index == 2) {
      supervillain3Type = villaintype;
    }
    if (game.rng.draw(4) == 0) {
      villainalign = ALIGN_STALINIST;
    } else {
      villainalign = ALIGN_ARCHCONSERVATIVE;
    }
    if (index == 0) {
      villainAlignment1 = villainalign;
    } else if (index == 1) {
      villainAlignment2 = villainalign;
    } else if (index == 2) {
      villainAlignment3 = villainalign;
    }
    switch (villaintype) {
      case SUPERVILLAIN_TYPE_CRIMELORD:
        game.makeSuper(supervillain, 2, 4, 2, 2, 1, 0, -1);
        if (game.rng.draw(2) == 0) {
          if (supervillain.genderConservative == GENDER_FEMALE &&
              game.rng.draw(4) != 0) {
            final a = Armor(
              game,
              game.armorTypes[game.armorTypeIndex("ARMOR_EXPENSIVEDRESS")],
              1,
              1,
            );
            supervillain.giveArmor(a, null);
          } else {
            final a = Armor(
              game,
              game.armorTypes[game.armorTypeIndex("ARMOR_EXPENSIVESUIT")],
              1,
              1,
            );
            supervillain.giveArmor(a, null);
          }
        }
      case SUPERVILLAIN_TYPE_MILITARY:
        game.makeSuper(supervillain, 2, 5, 0, 1, 0, 3, -1);
        if (supervillain.getArmor().getItemtypename() != "ARMOR_BATTLESUIT") {
          final a = Armor(
            game,
            game.armorTypes[game.armorTypeIndex("ARMOR_HEAVYARMOR")],
            1,
            1,
          );
          supervillain.giveArmor(a, null);
        }
      case SUPERVILLAIN_TYPE_SORCERY:
        game.makeSuper(supervillain, 2, 0, 0, 0, 4, 0, -1);
      case SUPERVILLAIN_TYPE_SCIENCE:
        game.makeSuper(supervillain, 2, 1, 2, 3, 0, 3, -1);
        if (supervillain.getArmor().getItemtypename() == "ARMOR_COSTUME" ||
            supervillain.getArmor().getItemtypename() == "ARMOR_CLOTHES") {
          final a = Armor(
            game,
            game.armorTypes[game.armorTypeIndex("ARMOR_LABCOAT")],
            1,
            1,
          );
          supervillain.giveArmor(a, null);
        }
      case SUPERVILLAIN_TYPE_CORPORATE:
        game.makeSuper(supervillain, 2, 3, 0, 1, 1, 0, -1);
        if (game.rng.draw(2) == 0) {
          if (supervillain.genderConservative == GENDER_FEMALE &&
              game.rng.draw(4) != 0) {
            final a = Armor(
              game,
              game.armorTypes[game.armorTypeIndex("ARMOR_EXPENSIVEDRESS")],
              1,
              1,
            );
            supervillain.giveArmor(a, null);
          } else {
            final a = Armor(
              game,
              game.armorTypes[game.armorTypeIndex("ARMOR_EXPENSIVESUIT")],
              1,
              1,
            );
            supervillain.giveArmor(a, null);
          }
        }
      case SUPERVILLAIN_TYPE_MUTANT:
        game.makeSuper(supervillain, 2, 1, 2, 3, 0, 0, -1);
      case SUPERVILLAIN_TYPE_ALIEN:
        game.makeSuper(supervillain, 2, 1, 1, 3, 0, 2, -1);
      default:
        game.addText(
          "UniqueCreatures::Create_Supervillain: supervillain type ",
        );
        game.addText(villaintype);
        game.addText(" bad");
        await game.readKey();
        game.endGame(1);
    }
    // Name our supervillain
    switch (villaintype) {
      case SUPERVILLAIN_TYPE_CRIMELORD:
        game.firstName(tempName, supervillain.genderLiberal);
        supervillain.name.setText(formatText("Boss %s", [tempName]));
      case SUPERVILLAIN_TYPE_MILITARY:
        game.lastName(tempName, true);
        switch (game.rng.draw(3)) {
          case 0:
            supervillain.name.setText(formatText("General %s", [tempName]));
          case 1:
            supervillain.name.setText(formatText("Admiral %s", [tempName]));
          case 2:
            supervillain.name.setText(formatText("Commander %s", [tempName]));
        }
      case SUPERVILLAIN_TYPE_SORCERY:
        game.lastName(tempName, true);
        switch (game.rng.draw(5)) {
          case 0:
            supervillain.name.setText(formatText("Dark Lord %s", [tempName]));
          case 1:
            supervillain.name.setText(formatText("Master %s", [tempName]));
          case 2:
            supervillain.name.setText(formatText("Dark Master %s", [tempName]));
          case 3:
            supervillain.name.setText(formatText("Summoner %s", [tempName]));
          case 4:
            supervillain.name.setText(formatText("Necromancer %s", [tempName]));
        }
      case SUPERVILLAIN_TYPE_SCIENCE:
        game.firstName(tempName, supervillain.genderLiberal);
        supervillain.name.setText(formatText("Dr. %s", [tempName]));
      case SUPERVILLAIN_TYPE_CORPORATE:
        game.lastName(tempName, true);
        switch (game.rng.draw(2)) {
          case 0:
            supervillain.name.setText(formatText("Director %s", [tempName]));
          case 1:
            supervillain.name.setText(formatText("CEO %s", [tempName]));
        }
      case SUPERVILLAIN_TYPE_MUTANT:
        supervillain.nameCreature();
      case SUPERVILLAIN_TYPE_ALIEN:
        game.firstName(tempName, supervillain.genderLiberal);
        switch (game.rng.draw(4)) {
          case 0:
            supervillain.name.setText(
              formatText("Star General %s", [tempName]),
            );
          case 1:
            supervillain.name.setText(
              formatText("Star Admiral %s", [tempName]),
            );
          case 2:
            supervillain.name.setText(
              formatText("Star Commander %s", [tempName]),
            );
          case 3:
            supervillain.name.setText(formatText("Invader %s", [tempName]));
        }
      default:
        game.addText(
          "UniqueCreatures::Create_Supervillain: bad villain type assigned ",
        );
        game.addText(villaintype);
        await game.readKey();
        game.endGame(1);
    }
    supervillain.properName.setText(supervillain.name.toString());
  }

  Future<int> foilEvilPlan(int index) async {
    final prevvillainsremaining =
        (secretBase1Explored == 0 ? 1 : 0) +
        (secretBase2Explored == 0 ? 1 : 0) +
        (secretBase3Explored == 0 ? 1 : 0);
    int newvillainsremaining = prevvillainsremaining;
    if (index == 0) {
      supervillain1Type = SUPERVILLAIN_TYPE_NOVILLAIN;
      evilPlan1Status = EVIL_PLAN_NONEXISTENT;
      if (secretBase1Explored == 0) {
        secretBase1Explored = 1;
        newvillainsremaining--;
      }
    } else if (index == 1) {
      supervillain2Type = SUPERVILLAIN_TYPE_NOVILLAIN;
      evilPlan2Status = EVIL_PLAN_NONEXISTENT;
      if (secretBase2Explored == 0) {
        secretBase2Explored = 1;
        newvillainsremaining--;
      }
    } else {
      supervillain3Type = SUPERVILLAIN_TYPE_NOVILLAIN;
      evilPlan3Status = EVIL_PLAN_NONEXISTENT;
      if (secretBase3Explored == 0) {
        secretBase3Explored = 1;
        newvillainsremaining--;
      }
    }
    await game.checkMovieInspiration(
      100,
      GENRE_SUPERHERO,
      VIEW_LIBERALCRIMESQUAD,
      VIEW_SUPERHUMANS,
      ALIGN_ELITELIBERAL,
      INSPIRATION_SUPERVILLAINDEFEAT,
      -1,
      1,
    );
    if (newvillainsremaining == prevvillainsremaining) {
      return -1;
    } else {
      return newvillainsremaining;
    }
  }

  int recallEvilPlanStatus(int index) {
    if (index == 0) {
      return evilPlan1Status;
    } else if (index == 1) {
      return evilPlan2Status;
    } else {
      return evilPlan3Status;
    }
  }
}

class Child {
  int sire = 0;
  int bearer = 0;
  int gestation = 0;
  int birthdayDay = 0;
  int birthdayMonth = 0;
  int age = 0;
  List<int> naturalattributes = List<int>.filled(7, 0);
}

extension CharacterRules on TerraSimulation {
  void conservatise(Creature cr) {
    if (cr.align == ALIGN_LIBERAL && cr.juice > 0) {
      cr.juice = 0;
    }
    cr.align = ALIGN_CONSERVATIVE;
    switch (cr.type) {
      case CREATURE_WORKER_FACTORY_UNION:
        cr.name.setText("Ex-Union Worker");
      case CREATURE_JUDGE_LIBERAL:
        cr.name.setText("Jaded Liberal Judge");
    }
  }

  Future<void> liberalize(Creature cr, bool rename) async {
    if (cr.align == ALIGN_CONSERVATIVE && cr.juice > 0) {
      cr.juice = 0;
    }
    cr.align = ALIGN_LIBERAL;
    if (cr.id == (await uniqueCreatures.ceo()).id) {
      await uniqueCreatures.newCEO();
    } else if (uniqueCreatures.tvLeaderState == UNIQUECREATURE_ALIVE) {
      if (cr.id == uniqueCreatures.tvLeader().id) {
        if (uniqueCreatures.tvLeader().flag & CREATUREFLAG_SLEEPER != 0) {
          uniqueCreatures.tvLeaderState = UNIQUECREATURE_ALIVE;
        } else {
          uniqueCreatures.tvLeaderState = UNIQUECREATURE_LIBERAL;
        }
      }
    }
    if (rename) {
      switch (cr.type) {
        case CREATURE_WORKER_FACTORY_NONUNION:
          cr.name.setText("New Union Worker");
        case CREATURE_JUDGE_CONSERVATIVE:
          cr.name.setText("Enlightened Judge");
      }
    }
    adjustLobbyInfluence(cr.type, 6);
    await creatureAdjustArmyStrength(cr.type, ALIGN_LIBERAL);
  }

  void nameCCSMember(Creature cr) {
    if (cr.getArmor().getItemtypename() == "ARMOR_CIVILLIANARMOR") {
      cr.name.setText("Elite Security");
    } else if (cr.getArmor().getItemtypename() == "ARMOR_ARMYARMOR") {
      cr.name.setText("Soldier");
    } else if (cr.getArmor().getItemtypename() == "ARMOR_HEAVYARMOR") {
      cr.name.setText("CCS Heavy");
    } else if (cr.getWeapon().getItemtypename() == "WEAPON_SHOTGUN_PUMP" ||
        rng.draw(2) != 0) {
      switch (rng.draw(7)) {
        case 0:
          cr.name.setText("Country Boy");
        case 1:
          cr.name.setText("Good ol' Boy");
        case 2:
          cr.name.setText("Hick");
        case 3:
          cr.name.setText("Hillbilly");
        case 4:
          cr.name.setText("Redneck");
        case 5:
          cr.name.setText("Rube");
        case 6:
          cr.name.setText("Yokel");
      }
    } else {
      switch (rng.draw(10)) {
        case 0:
          cr.name.setText("Biker");
        case 1:
          cr.name.setText("Transient");
        case 2:
          cr.name.setText("Crackhead");
        case 3:
          cr.name.setText("Fast Food Worker");
        case 4:
          cr.name.setText("Telemarketer");
        case 5:
          cr.name.setText("Office Worker");
        case 6:
          cr.name.setText("Mailman");
        case 7:
          cr.name.setText("Musician");
        case 8:
          cr.name.setText("Hairstylist");
        case 9:
          cr.name.setText("Bartender");
      }
    }
  }

  void adjustCreatureArrayBySupervillain(List<int> array, int type) {
    switch (type) {
      case SUPERVILLAIN_TYPE_CRIMELORD:
        array[CREATURE_GANGMEMBER] += 50;
        array[CREATURE_MAFIA_GOON] += 50;
        array[CREATURE_MAFIA_HITMAN] += 15;
        array[CREATURE_MAFIA_LADY] += 15;
        array[CREATURE_MAFIA_DON] += 5;
        array[CREATURE_AGENCYASSASSIN] += 10;
      case SUPERVILLAIN_TYPE_MILITARY:
        array[CREATURE_SOLDIER] += 100;
        array[CREATURE_MILITARYOFFICER] += 30;
        array[CREATURE_DEATHSQUAD] += 10;
        array[CREATURE_POWERSOLDIER] += 10;
        array[CREATURE_AGENT] += 10;
        array[CREATURE_AGENCYASSASSIN] += 5;
      case SUPERVILLAIN_TYPE_SORCERY:
        array[CREATURE_GENETIC] += 50;
        array[CREATURE_PRIEST] += 20;
      case SUPERVILLAIN_TYPE_SCIENCE:
        array[CREATURE_GENETIC] += 100;
        array[CREATURE_SCIENTIST_LABTECH] += 40;
        array[CREATURE_SCIENTIST_EMINENT] += 20;
        array[CREATURE_EDUCATOR] += 20;
        array[CREATURE_POWERSOLDIER] += 10;
      case SUPERVILLAIN_TYPE_MUTANT:
        array[CREATURE_MUTANT] += 40;
        array[CREATURE_GENETIC] += 50;
        array[CREATURE_SCIENTIST_LABTECH] += 20;
        array[CREATURE_SCIENTIST_EMINENT] += 10;
      case SUPERVILLAIN_TYPE_ALIEN:
        array[CREATURE_GENETIC] += 50;
        array[CREATURE_POWERSOLDIER] += 25;
        array[CREATURE_AGENT] += 20;
        array[CREATURE_PRIEST] += 20;
      default:
        break;
    }
  }

  Future<void> creatureAdjustArmyStrength(
    int creaturetype,
    int direction,
  ) async {
    int armycolor = -1;
    for (int a = 0; a.toUnsigned(32) < revolutionaryArmies.length; a++) {
      if (revolutionaryArmies[a].creatures[creaturetype] != 0) {
        armycolor = await getArmyAlignmentColor(a);
        if (armycolor == COLOR_GREEN ||
            armycolor == COLOR_CYAN ||
            armycolor == COLOR_BLUE) {
          revolutionaryArmies[a].strength += direction;
        }
      }
    }
  }
}
