// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension CreatureGenerationRules on TerraSimulation {
  Future<void> makeCreature(Creature cr, int type) async {
    cr.dropWeaponsAndClips(null);
    cr.strip(null);
    cr.creatureInit();
    cr.exists = true;
    cr.squadId = -1;
    cr.type = type;
    cr.infiltration = 0.0;
    cr.location = curSite;
    cr.workLocation = curSite;
    verifyWorkLocation(cr, -1, -1);
    final CreatureType? crtype = lookupCreatureTypeById(type);
    crtype!.makeCreature(cr);
    int attnum = crtype.storedAttributePoints.roll();
    final attcap = List<int>.filled(7, 0);
    for (int i = 0; i < ATTNUM; i++) {
      cr.setAttribute(i, crtype.storedAttributes[i].min);
      attcap[i] = crtype.storedAttributes[i].max;
    }
    switch (type) {
      case CREATURE_BOUNCER:
        if (mode == GAMEMODE_SITE && locations[curSite].highsecurity != 0) {
          cr.name.setText("Enforcer");
          cr.setSkill(SKILL_CLUB, rng.draw(3) + 3);
        }
        if (laws[LAW_GUNCONTROL] == -2) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SMG_MP5")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_SMG")], 4);
          cr.reload(false);
        } else if (laws[LAW_GUNCONTROL] == -1) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_REVOLVER_44")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_44")], 4);
          cr.reload(false);
        } else if (laws[LAW_GUNCONTROL] == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_REVOLVER_38")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_38")], 4);
          cr.reload(false);
        } else {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_NIGHTSTICK")],
            null,
          );
        }
        if (disguiseSite(siteType) != 0) {
          cr.align = ALIGN_CONSERVATIVE;
          cr.infiltration = float32(0.100000001 * rng.draw(4).toDouble());
        } else {
          cr.align = ALIGN_MODERATE;
        }
      case CREATURE_SECURITYGUARD:
        if (laws[LAW_GUNCONTROL] == -2) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SMG_MP5")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_SMG")], 4);
          cr.reload(false);
        } else if (laws[LAW_GUNCONTROL] != 2) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_REVOLVER_38")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_38")], 4);
          cr.reload(false);
        } else {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_NIGHTSTICK")],
            null,
          );
        }
        cr.reload(false);
      case CREATURE_SCIENTIST_LABTECH:
        crtype.giveWeaponCivilian(cr);
        if (!cr.isArmed() && rng.draw(2) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SYRINGE")],
            null,
          );
        }
      case CREATURE_JUDGE_CONSERVATIVE:
        if (laws[LAW_GUNCONTROL] == -2 && rng.draw(3) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_REVOLVER_44")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_44")], 4);
          cr.reload(false);
        } else if (rng.draw(2) == 0) {
          cr.giveWeaponType(weaponTypes[weaponTypeIndex("WEAPON_GAVEL")], null);
        }
        cr.reload(false);
      case CREATURE_SCIENTIST_EMINENT:
        crtype.giveWeaponCivilian(cr);
        if (!cr.isArmed() && rng.draw(2) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SYRINGE")],
            null,
          );
        }
      case CREATURE_CORPORATE_CEO:
        generateName(cr.properName, GENDER_WHITEMALEPATRIARCH);
        cr.name.setText("CEO ");
        cr.name.append(cr.properName.toString());
        cr.dontname = true;
      case CREATURE_WORKER_FACTORY_NONUNION:
        crtype.giveWeaponCivilian(cr);
        if (!cr.isArmed()) {
          cr.giveWeaponType(weaponTypes[weaponTypeIndex("WEAPON_CHAIN")], null);
        }
        if (cr.align == ALIGN_LIBERAL) {
          cr.align = (rng.draw(2) - 1).toSigned(8);
        }
      case CREATURE_WORKER_SWEATSHOP:
        cr.flag |= CREATUREFLAG_ILLEGALALIEN;
      case CREATURE_LAWYER:
        if (laws[LAW_GUNCONTROL] == -2 && rng.draw(3) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_REVOLVER_38")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_38")], 1);
          cr.reload(false);
        }
      case CREATURE_DOCTOR:
        if (laws[LAW_GUNCONTROL] == -2 && rng.draw(3) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_REVOLVER_38")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_38")], 1);
          cr.reload(false);
        }
      case CREATURE_PSYCHOLOGIST:
        if (laws[LAW_GUNCONTROL] == -2 && rng.draw(3) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_REVOLVER_38")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_38")], 1);
          cr.reload(false);
        }
        if (cr.genderLiberal == GENDER_MALE || rng.draw(2) != 0) {
          cr.giveArmorType(armorTypes[armorTypeIndex("ARMOR_CHEAPSUIT")], null);
        } else {
          cr.giveArmorType(
            armorTypes[armorTypeIndex("ARMOR_CHEAPDRESS")],
            null,
          );
        }
      case CREATURE_NURSE:
        if (laws[LAW_GUNCONTROL] == -2 && rng.draw(3) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_REVOLVER_38")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_38")], 1);
          cr.reload(false);
        }
      case CREATURE_WORKER_FACTORY_UNION:
        crtype.giveWeaponCivilian(cr);
        if (!cr.isArmed()) {
          cr.giveWeaponType(weaponTypes[weaponTypeIndex("WEAPON_CHAIN")], null);
        }
      case CREATURE_TANK:
        cr.animalGloss = ANIMALGLOSS_TANK;
        cr.specialAttack = ATTACK_CANNON;
      case CREATURE_MERC:
        cr.giveWeaponType(
          weaponTypes[weaponTypeIndex(
            laws[LAW_GUNCONTROL] < 1
                ? "WEAPON_AUTORIFLE_M16"
                : "WEAPON_SEMIRIFLE_AR15",
          )],
          null,
        );
        cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_ASSAULT")], 7);
        cr.reload(false);
      case CREATURE_HICK:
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
        if (laws[LAW_GUNCONTROL] == -2 && rng.draw(2) == 0 ||
            rng.draw(10) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SHOTGUN_PUMP")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_BUCKSHOT")], 4);
        } else {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex(
              rng.draw(2) != 0 ? "WEAPON_TORCH" : "WEAPON_PITCHFORK",
            )],
            null,
          );
        }
        cr.reload(false);
      case CREATURE_COP:
        if (laws[LAW_POLICEBEHAVIOR] == 2 &&
            cr.align == ALIGN_LIBERAL &&
            rng.draw(3) == 0) {
          cr.align = ALIGN_MODERATE;
          cr.name.setText("Police Negotiator");
          cr.setSkill(SKILL_PERSUASION, rng.draw(4) + 1);
          cr.setSkill(SKILL_PISTOL, rng.draw(3) + 1);
          cr.setAttribute(ATTRIBUTE_HEART, 4);
        } else {
          if (laws[LAW_GUNCONTROL] == -2 && rng.draw(3) == 0) {
            cr.giveWeaponType(
              weaponTypes[weaponTypeIndex("WEAPON_SMG_MP5")],
              null,
            );
            cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_SMG")], 4);
          } else if (rng.draw(3) == 0) {
            cr.giveWeaponType(
              weaponTypes[weaponTypeIndex("WEAPON_SEMIPISTOL_9MM")],
              null,
            );
            cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_9")], 4);
          } else if (rng.draw(2) == 0) {
            cr.giveWeaponType(
              weaponTypes[weaponTypeIndex("WEAPON_SHOTGUN_PUMP")],
              null,
            );
            cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_BUCKSHOT")], 4);
          } else {
            cr.giveWeaponType(
              weaponTypes[weaponTypeIndex("WEAPON_NIGHTSTICK")],
              null,
            );
          }
          cr.reload(false);
          cr.align = ALIGN_CONSERVATIVE;
          cr.setSkill(SKILL_PISTOL, rng.draw(4) + 1);
          cr.setSkill(SKILL_SHOTGUN, rng.draw(3) + 1);
          cr.setSkill(SKILL_CLUB, rng.draw(2) + 1);
          cr.setSkill(SKILL_HANDTOHAND, rng.draw(2) + 1);
          cr.setAttribute(ATTRIBUTE_WISDOM, 4);
        }
      case CREATURE_FIREFIGHTER:
        if (laws[LAW_FREESPEECH] == -2) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_FLAMETHROWER")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_GASOLINE")], 4);
          cr.reload(false);
          cr.setSkill(SKILL_HEAVYWEAPONS, rng.draw(3) + 2);
          cr.name.setText("Fireman");
          cr.align = ALIGN_CONSERVATIVE;
        } else {
          cr.giveWeaponType(weaponTypes[weaponTypeIndex("WEAPON_AXE")], null);
          cr.setSkill(SKILL_AXE, rng.draw(3) + 2);
          cr.name.setText("Firefighter");
        }
        if (siteAlarm != 0) {
          cr.giveArmorType(
            armorTypes[armorTypeIndex("ARMOR_BUNKERGEAR")],
            null,
          );
        }
      case CREATURE_CCS_MOLOTOV:
        if (mode == GAMEMODE_SITE) {
          nameCCSMember(cr);
        }
      case CREATURE_CCS_SNIPER:
        if (mode == GAMEMODE_SITE) {
          nameCCSMember(cr);
        }
      case CREATURE_CCS_VIGILANTE:
        cr.giveArmorType(armorTypes[armorTypeIndex("ARMOR_CLOTHES")], null);
        switch (rng.draw(5) + endGameState) {
          case 0:
          case 1:
          case 2:
            {
              cr.giveWeaponType(
                weaponTypes[weaponTypeIndex("WEAPON_SEMIPISTOL_9MM")],
                null,
              );
              cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_9")], 7);
              break;
            }
          case 3:
            {
              cr.giveWeaponType(
                weaponTypes[weaponTypeIndex("WEAPON_REVOLVER_44")],
                null,
              );
              cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_44")], 7);
              break;
            }
          case 4:
            {
              cr.giveWeaponType(
                weaponTypes[weaponTypeIndex("WEAPON_SHOTGUN_PUMP")],
                null,
              );
              cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_BUCKSHOT")], 7);
              break;
            }
          case 5:
            {
              cr.giveWeaponType(
                weaponTypes[weaponTypeIndex("WEAPON_SEMIRIFLE_AR15")],
                null,
              );
              cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_ASSAULT")], 7);
              cr.giveArmorType(
                armorTypes[armorTypeIndex("ARMOR_CIVILLIANARMOR")],
                null,
              );
              break;
            }
          case 6:
            {
              cr.giveWeaponType(
                weaponTypes[weaponTypeIndex("WEAPON_SEMIRIFLE_AR15")],
                null,
              );
              cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_ASSAULT")], 7);
              cr.giveArmorType(
                armorTypes[armorTypeIndex("ARMOR_ARMYARMOR")],
                null,
              );
              break;
            }
          default:
            {
              cr.giveWeaponType(
                weaponTypes[weaponTypeIndex("WEAPON_AUTORIFLE_M16")],
                null,
              );
              cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_ASSAULT")], 7);
              cr.giveArmorType(
                armorTypes[armorTypeIndex("ARMOR_ARMYARMOR")],
                null,
              );
              break;
            }
        }
        cr.reload(false);
        if (mode == GAMEMODE_SITE) {
          nameCCSMember(cr);
        }
      case CREATURE_CCS_ARCHCONSERVATIVE:
        if (locations[curSite].siege.siege != 0) {
          cr.name.setText("CCS Team Leader");
        } else if (locations[curSite].type == SITE_OUTDOOR_BUNKER) {
          cr.name.setText("CCS Founder");
        } else {
          cr.name.setText("CCS Lieutenant");
        }
      case CREATURE_PRISONGUARD:
        if (laws[LAW_GUNCONTROL] == -2 && rng.draw(3) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SMG_MP5")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_SMG")], 4);
        } else if (rng.draw(3) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SHOTGUN_PUMP")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_BUCKSHOT")], 4);
        } else {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_NIGHTSTICK")],
            null,
          );
        }
        cr.reload(false);
      case CREATURE_EDUCATOR:
        if (laws[LAW_GUNCONTROL] == -2 && rng.draw(3) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SMG_MP5")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_SMG")], 4);
        } else if (rng.draw(3) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SEMIPISTOL_9MM")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_9")], 4);
        } else {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SYRINGE")],
            null,
          );
        }
        cr.reload(false);
      case CREATURE_GENETIC:
        if (locations[curSite].type == SITE_CORPORATE_HOUSE) {
          cr.name.setText("Pet ");
          attcap[ATTRIBUTE_CHARISMA] = 10;
        } else {
          cr.name.setText("");
        }
        switch (rng.draw(11)) {
          case 0:
            cr.name.append("Genetic Monster");
          case 1:
            cr.name.append("Flaming Rabbit");
            cr.specialAttack = ATTACK_FLAME;
          case 2:
            cr.name.append("Genetic Nightmare");
          case 3:
            cr.name.append("Mad Cow");
          case 4:
            cr.name.append("Giant Mosquito");
            cr.specialAttack = ATTACK_SUCK;
          case 5:
            cr.name.append("Six-legged Pig");
          case 6:
            cr.name.append("Purple Gorilla");
          case 7:
            cr.name.append("Warped Bear");
          case 8:
            cr.name.append("Writhing Mass");
          case 9:
            cr.name.append("Something Bad");
          case 10:
            cr.name.append("Pink Elephant");
        }
        cr._identifyAnimal();
        if (laws[LAW_ANIMALRESEARCH] != 2) {
          cr.money = 0;
        }
      case CREATURE_GUARDDOG:
        cr._identifyAnimal();
        if (laws[LAW_ANIMALRESEARCH] != 2) {
          cr.money = 0;
        }
      case CREATURE_PRISONER:
        // Prisoners should not be "prisoners" after recruiting them,
        // they should be some brand of criminal
        if (rng.draw(10) == 0) {
          // Thief
          await makeCreature(cr, CREATURE_THIEF);
        } else {
          switch (rng.draw(5)) {
            case 0:
              // Gang member
              await makeCreature(cr, CREATURE_GANGMEMBER);
            case 1:
              // Prostitute
              await makeCreature(cr, CREATURE_PROSTITUTE);
            case 2:
              // Crack head
              await makeCreature(cr, CREATURE_CRACKHEAD);
            case 3:
              // Teenager
              await makeCreature(cr, CREATURE_TEENAGER);
            case 4:
              // HS Dropout
              await makeCreature(cr, CREATURE_HSDROPOUT);
          }
        }
        cr.dropWeaponsAndClips(null);
        crtype.giveWeapon(cr);
        cr.strip(null);
        crtype.giveArmor(cr);
        cr.money = crtype.storedMoney.roll();
        cr.juice = crtype.storedJuice.roll();
        cr.genderLiberal = cr.genderConservative = crtype.rollGender();
        cr.name.setText(crtype.getEncounterName());
        if (cr.align == ALIGN_CONSERVATIVE) {
          cr.align = rng.draw(2);
        }
      case CREATURE_BUM:
        crtype.giveWeaponCivilian(cr);
        if (!cr.isArmed() && rng.draw(5) == 0) {
          cr.giveWeaponType(weaponTypes[weaponTypeIndex("WEAPON_SHANK")], null);
        }
        if (cr.align == ALIGN_CONSERVATIVE) {
          cr.align = rng.draw(2);
        }
      case CREATURE_MUTANT:
        crtype.giveWeaponCivilian(cr);
        if (!cr.isArmed() && rng.draw(5) == 0) {
          cr.giveWeaponType(weaponTypes[weaponTypeIndex("WEAPON_SHANK")], null);
        }
        if (rng.draw(4) == 0) {
          cr.setSkill(SKILL_POWERS, rng.draw(4));
        }
      case CREATURE_GANGMEMBER:
        if (rng.draw(20) == 0 ||
            laws[LAW_GUNCONTROL] == -2 && rng.draw(5) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_AUTORIFLE_AK47")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_ASSAULT")], 3);
        } else if (rng.draw(16) == 0 ||
            laws[LAW_GUNCONTROL] == -2 && rng.draw(5) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SMG_MP5")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_SMG")], 4);
        } else if (rng.draw(15) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SEMIPISTOL_45")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_45")], 4);
        } else if (rng.draw(10) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SHOTGUN_PUMP")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_BUCKSHOT")], 4);
        } else if (rng.draw(4) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SEMIPISTOL_9MM")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_9")], 4);
        } else if (rng.draw(2) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_REVOLVER_38")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_38")], 4);
        } else {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_COMBATKNIFE")],
            null,
          );
        }
        cr.reload(false);
        // We'll make the crack house a bit dicey
        if (locations[curSite].type == SITE_BUSINESS_CRACKHOUSE) {
          cr.align = ALIGN_CONSERVATIVE;
        } else if (locations[curSite].siege.siege != 0) {
          cr.align = ALIGN_CONSERVATIVE;
        }
        if (rng.draw(2) == 0) {
          switch (rng.draw(3)) {
            case 0:
              cr.crimesSuspected[LAWFLAG_BROWNIES]++;
            case 1:
              cr.crimesSuspected[LAWFLAG_ASSAULT]++;
            case 2:
              cr.crimesSuspected[LAWFLAG_MURDER]++;
          }
        }
      case CREATURE_CRACKHEAD:
        crtype.giveWeaponCivilian(cr);
        if (rng.draw(5) == 0) {
          cr.giveWeaponType(weaponTypes[weaponTypeIndex("WEAPON_SHANK")], null);
        }
        if (cr.align == ALIGN_CONSERVATIVE) {
          cr.align = rng.draw(2);
        }
        attcap[ATTRIBUTE_HEALTH] = 1 + rng.draw(5);
      case CREATURE_FASTFOODWORKER:
        cr.age = rng.draw(2) != 0 ? AGE_TEENAGER : AGE_YOUNGADULT;
      case CREATURE_FOOTBALLCOACH:
        if (rng.draw(2) != 0) {
          cr.setAttribute(ATTRIBUTE_HEALTH, 5);
          cr.setAttribute(ATTRIBUTE_AGILITY, 5);
          cr.setAttribute(ATTRIBUTE_STRENGTH, 5);
        }
      case CREATURE_PROSTITUTE:
        if (rng.draw(7) != 0) {
          cr.genderConservative = cr.genderLiberal = GENDER_FEMALE;
        } else if (rng.draw(3) == 0) {
          cr.genderLiberal = GENDER_FEMALE;
        }
        if (cr.align == ALIGN_CONSERVATIVE) {
          cr.align = rng.draw(2);
        }
        if (rng.draw(3) == 0) {
          cr.crimesSuspected[LAWFLAG_PROSTITUTION]++;
        }
      case CREATURE_HIPPIE:
        if (rng.draw(10) == 0) {
          cr.crimesSuspected[LAWFLAG_BROWNIES]++;
        }
        if (attitude[VIEW_TERRAVITAE] > 90) {
          cr.setSkill(SKILL_MAGIC, rng.draw(3) == 0 ? 1 : 0);
        }
      case CREATURE_SOCIALITE:
        cr.giveArmorType(
          armorTypes[armorTypeIndex(
            cr.genderLiberal == GENDER_FEMALE
                ? "ARMOR_EXPENSIVEDRESS"
                : "ARMOR_EXPENSIVESUIT",
          )],
          null,
        );
      case CREATURE_THIEF:
        switch (rng.draw(5)) {
          case 0:
            cr.name.setText(
              lookupCreatureTypeById(CREATURE_SOCIALITE)!.getEncounterName(),
            );
          case 1:
            cr.name.setText(
              lookupCreatureTypeById(CREATURE_CLERK)!.getEncounterName(),
            );
          case 2:
            cr.name.setText(
              lookupCreatureTypeById(CREATURE_OFFICEWORKER)!.getEncounterName(),
            );
          case 3:
            cr.name.setText(
              lookupCreatureTypeById(CREATURE_CRITIC_ART)!.getEncounterName(),
            );
          case 4:
            cr.name.setText(
              lookupCreatureTypeById(CREATURE_CRITIC_MUSIC)!.getEncounterName(),
            );
        }
        if (rng.draw(10) == 0) {
          cr.crimesSuspected[rng.draw(2) != 0
              ? LAWFLAG_BREAKING
              : LAWFLAG_THEFT]++;
        }
      case CREATURE_MILITARYOFFICER:
        if (rng.draw(4) != 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SEMIPISTOL_9MM")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_9")], 4);
          cr.reload(false);
        }
      case CREATURE_PRIEST:
      case CREATURE_NUN:
        // Conservative priests and nuns can use magic if religious freedom laws are arch-conservative
        if (cr.align == ALIGN_CONSERVATIVE && laws[LAW_RELIGION] == -2) {
          cr.setSkill(SKILL_MAGIC, rng.draw(4));
        } else if (cr.align == ALIGN_MODERATE &&
            laws[LAW_SUPERHUMANS].abs() == 2) {
          cr.setSkill(SKILL_MAGIC, rng.draw(4));
        } else if (cr.align == ALIGN_LIBERAL && laws[LAW_RELIGION] == 2) {
          cr.setSkill(SKILL_MAGIC, rng.draw(4));
        }
      case CREATURE_AMATEURMAGICIAN:
        // Amateur magicians can learn magic if religious freedom laws are elite liberal, irrespective of the alignment of the magician
        if (laws[LAW_RELIGION] == 2) {
          cr.setSkill(SKILL_MAGIC, rng.draw(4));
        }
      case CREATURE_AMERINDIAN_CITIZEN:
        // skills depend on Amerindian laws.
        cr.name.setText("${amerindianName(false)} Citizen");
        if (laws[LAW_AMERINDIANS] < 0) {
          cr.setSkill(SKILL_STREETSENSE, 1 + rng.draw(3));
          cr.setSkill(SKILL_SEDUCTION, rng.draw(4) == 0 ? 1 : 0);
          cr.setSkill(SKILL_KNIFE, rng.draw(3));
          cr.money = rng.draw(10);
          cr.juice = -5;
          cr.giveArmorType(armorTypes[armorTypeIndex("ARMOR_CLOTHES")], null);
          if (cr.getSkill(SKILL_SEDUCTION) != 0 && rng.draw(3) == 0) {
            cr.crimesSuspected[LAWFLAG_PROSTITUTION]++;
          }
        } else if (laws[LAW_AMERINDIANS] < 2) {
          cr.giveArmorType(
            armorTypes[armorTypeIndex("ARMOR_WORKCLOTHES")],
            null,
          );
          if (rng.draw(3) == 0) {
            cr.setAttribute(ATTRIBUTE_STRENGTH, 5 + rng.draw(6));
          } else if (rng.draw(2) == 0) {
            cr.setSkill(SKILL_TAILORING, 1 + rng.draw(5));
          }
          cr.money = 10 + rng.draw(10);
        } else {
          cr.giveArmorType(armorTypes[armorTypeIndex("ARMOR_CHEAPSUIT")], null);
          cr.money = 40 + rng.draw(40);
          cr.setSkill(SKILL_BUSINESS, 1 + rng.draw(5));
          cr.setSkill(SKILL_SCIENCE, rng.draw(4));
        }
      case CREATURE_AMERINDIAN_POLICE:
        cr.name.setText("${amerindianName(false)} Police");
        if (laws[LAW_GUNCONTROL] == -2 && rng.draw(3) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SMG_MP5")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_SMG")], 4);
          cr.reload(false);
        } else if (rng.draw(3) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SEMIPISTOL_9MM")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_9")], 4);
          cr.reload(false);
        } else if (rng.draw(2) == 0) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SHOTGUN_PUMP")],
            null,
          );
          cr.takeClipsByType(clipTypes[clipTypeIndex("CLIP_BUCKSHOT")], 4);
          cr.reload(false);
        } else {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_NIGHTSTICK")],
            null,
          );
        }
      case CREATURE_AMERINDIAN_SHAMAN:
        cr.name.setText("${amerindianName(false)} Shaman");
        if (laws[LAW_RELIGION] > 0 && laws[LAW_AMERINDIANS] > 0) {
          cr.setSkill(SKILL_MAGIC, 1 + rng.draw(4));
        }
        if (laws[LAW_BIODIVERSITY] > 0) {
          cr.setSkill(SKILL_SCIENCE, 1 + rng.draw(1 + laws[LAW_BIODIVERSITY]));
        }
      case CREATURE_MAFIA_DON:
      case CREATURE_MAFIA_GOON:
      case CREATURE_MAFIA_LADY:
      case CREATURE_MAFIA_HITMAN:
        if (rng.draw(2) == 0) {
          cr.align = -1;
        }
        if (!cr.isArmed()) {
          cr.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_BASEBALLBAT")],
            null,
          );
          cr.reload(false);
        }
        for (
          int imamurderer = 0;
          imamurderer < cr.juice ~/ 100;
          imamurderer++
        ) {
          // Let's make liberal Mob recruits a little more spicy (and dangerous to recruit)!
          while (rng.draw(4) == 0) {
            cr.crimesSuspected[LAWFLAG_MURDER]++;
          }
          while (rng.draw(4) == 0) {
            if (cr.type == CREATURE_MAFIA_DON) {
              cr.crimesSuspected[LAWFLAG_RACKETEERING]++;
            } else if (cr.type == CREATURE_MAFIA_LADY) {
              cr.crimesSuspected[LAWFLAG_ADULTERY]++;
            } else {
              cr.crimesSuspected[LAWFLAG_ASSAULT]++;
            }
          }
        }
        // Disguise Mafia Hitmen
        if (cr.type == CREATURE_MAFIA_HITMAN) {
          if (locations[curSite].siege.siege == 0 &&
              locations[curSite].type != SITE_RESIDENTIAL_MAFIA) {
            switch (rng.draw(5)) {
              case 0:
                cr.name.setText(
                  lookupCreatureTypeById(
                    CREATURE_SOCIALITE,
                  )!.getEncounterName(),
                );
              case 1:
                cr.name.setText(
                  lookupCreatureTypeById(CREATURE_CLERK)!.getEncounterName(),
                );
              case 2:
                cr.name.setText(
                  lookupCreatureTypeById(
                    CREATURE_OFFICEWORKER,
                  )!.getEncounterName(),
                );
              case 3:
                cr.name.setText(
                  lookupCreatureTypeById(
                    CREATURE_WORKER_JANITOR,
                  )!.getEncounterName(),
                );
              case 4:
                cr.name.setText(
                  lookupCreatureTypeById(
                    CREATURE_WORKER_SERVANT,
                  )!.getEncounterName(),
                );
            }
          }
        } else if (cr.type == CREATURE_MAFIA_GOON &&
            locations[curSite].siege.siege != 0) {
          cr.name.setText("Mafia Goon");
        }
        if (locations[curSite].siege.siege != 0) {
          cr.align = ALIGN_CONSERVATIVE;
        }
      case CREATURE_POWERSOLDIER:
        cr.giveArmorType(armorTypes[armorTypeIndex("ARMOR_BATTLESUIT")], null);
        cr.setSkill(SKILL_BATTLESUIT, 2 + rng.draw(4));
      case CREATURE_AGENCYASSASSIN:
        if (locations[curSite].type == SITE_GOVERNMENT_INTELLIGENCEHQ) {
          break;
        }
        switch (rng.draw(5)) {
          case 0:
            cr.name.setText(
              lookupCreatureTypeById(CREATURE_SOCIALITE)!.getEncounterName(),
            );
          case 1:
            cr.name.setText(
              lookupCreatureTypeById(CREATURE_CLERK)!.getEncounterName(),
            );
          case 2:
            cr.name.setText(
              lookupCreatureTypeById(CREATURE_OFFICEWORKER)!.getEncounterName(),
            );
          case 3:
            cr.name.setText(
              lookupCreatureTypeById(
                CREATURE_WORKER_JANITOR,
              )!.getEncounterName(),
            );
          case 4:
            cr.name.setText(
              lookupCreatureTypeById(
                CREATURE_WORKER_SERVANT,
              )!.getEncounterName(),
            );
        }
        if (locations[curSite].siege.siege != 0) {
          cr.align = ALIGN_CONSERVATIVE;
        }
      case CREATURE_TERRAVITAE_AGENT:
        int superchance = 0;
        superchance = laws[LAW_BIODIVERSITY] == 2 ? 1 : 0;
        superchance += laws[LAW_RELIGION] == 2 ? 1 : 0;
        superchance += laws[LAW_AMERINDIANS] == 2 ? 1 : 0;
        superchance += laws[LAW_SUPERHUMANS] == 2 ? 1 : 0;
        if (superchance > rng.draw(20)) {
          await makeCreature(cr, CREATURE_SUPERHERO);
          cr.align = 1;
        }
        for (int imatraitor = 0; imatraitor < cr.juice ~/ 100; imatraitor++) {
          while (rng.draw(10) < 2 + laws[LAW_BIODIVERSITY]) {
            cr.crimesSuspected[LAWFLAG_TREASON]++;
          }
        }
        if (locations[curSite].type == SITE_BUSINESS_TERRAVITAE) {
          cr.align = ALIGN_CONSERVATIVE;
        } else if (locations[curSite].type == SITE_RESIDENTIAL_TERRAVITAE) {
          cr.align = ALIGN_CONSERVATIVE;
        } else if (locations[curSite].siege.siege != 0) {
          cr.align = ALIGN_CONSERVATIVE;
        } else if (cr.align == 1) {
          cr.align = 0;
        }
      case CREATURE_TERRAVITAE_LEADER:
        cr.juice = (100 + terraVitaeJuice).toSigned(16);
        if (!cr.isArmed()) {
          cr.setSkill(SKILL_MAGIC, 4 + rng.draw(5));
        }
        for (int imatraitor = 0; imatraitor < cr.juice ~/ 100; imatraitor++) {
          while (rng.draw(8) < 2 + laws[LAW_BIODIVERSITY]) {
            cr.crimesSuspected[LAWFLAG_TREASON]++;
          }
          cr.crimesSuspected[LAWFLAG_SEXUALTREASON]++;
        }
        if (locations[curSite].type == SITE_BUSINESS_TERRAVITAE) {
          cr.align = ALIGN_CONSERVATIVE;
        } else if (locations[curSite].type == SITE_RESIDENTIAL_TERRAVITAE) {
          cr.align = ALIGN_CONSERVATIVE;
        } else if (locations[curSite].siege.siege != 0) {
          cr.align = ALIGN_CONSERVATIVE;
        }
      case CREATURE_TERRAVITAE_STUDENT:
        cr.juice = rng.draw(terraVitaeJuice ~/ 4);
        for (int imatraitor = 0; imatraitor < cr.juice ~/ 100; imatraitor++) {
          while (rng.draw(12) < 2 + laws[LAW_BIODIVERSITY]) {
            cr.crimesSuspected[LAWFLAG_TREASON]++;
          }
        }
        if (locations[curSite].type == SITE_BUSINESS_TERRAVITAE) {
          cr.align = ALIGN_CONSERVATIVE;
        } else if (locations[curSite].type == SITE_RESIDENTIAL_TERRAVITAE) {
          cr.align = ALIGN_CONSERVATIVE;
        } else if (locations[curSite].siege.siege != 0) {
          cr.align = ALIGN_CONSERVATIVE;
        }
      case CREATURE_TERRAVITAE_SPOUSE:
        cr.juice = rng.draw(terraVitaeJuice ~/ 4);
        for (int imatraitor = 0; imatraitor < cr.juice ~/ 100; imatraitor++) {
          while (rng.draw(4) == 0) {
            cr.crimesSuspected[LAWFLAG_SEXUALTREASON]++;
          }
        }
        if (locations[curSite].type == SITE_BUSINESS_TERRAVITAE) {
          cr.align = ALIGN_CONSERVATIVE;
        } else if (locations[curSite].type == SITE_RESIDENTIAL_TERRAVITAE) {
          cr.align = ALIGN_CONSERVATIVE;
        } else if (locations[curSite].siege.siege != 0) {
          cr.align = ALIGN_CONSERVATIVE;
        }
      case CREATURE_SUPERHERO:
        if (postAlarmTimer >= 80) {
          cr.align = -1;
        } else if (locations[curSite].siege.siege != 0) {
          cr.align = -1;
        } else if (rng.draw(5) < necState) {
          cr.align = 1;
        } else if (laws[LAW_SUPERHUMANS].abs() < 2) {
          cr.align = 0;
        } else if (laws[LAW_SUPERHUMANS] == -2) {
          cr.align = -1;
        } else {
          cr.align = 1;
        }
        makeSuper(cr, 1, 5, 1, 3, 2, 1, -1);
      case CREATURE_SUPERCRIMINAL:
        if (rng.draw(5) < necState) {
          cr.align = -1;
        } else if (locations[curSite].siege.siege != 0) {
          cr.align = -1;
        } else if (attitude[VIEW_SUPERHUMANS] <= 20 * laws[LAW_SUPERHUMANS]) {
          cr.align = -1;
        } else if (attitude[VIEW_SUPERHUMANS] >=
            100 + 20 * laws[LAW_SUPERHUMANS]) {
          cr.align = 1;
        } else {
          cr.align = -1;
        }
        makeSuper(cr, 1, 3, 3, 2, 2, 1, -1);
        for (int imatraitor = 0; imatraitor < cr.juice ~/ 100; imatraitor++) {
          while (rng.draw(4) == 0) {
            cr.crimesSuspected[LAWFLAG_TREASON]++;
          }
        }
      case CREATURE_SUPERMINION:
        if (cr.workLocation == 0) {
          cr.workLocation =
              0 <
                  findSiteIndexInSameCity(
                    SITE_RESIDENTIAL_MAFIA,
                    locations[curSite].city,
                  )
              ? findSiteIndexInSameCity(
                  SITE_RESIDENTIAL_MAFIA,
                  locations[curSite].city,
                )
              : 0;
          await makeSuperMinion(cr, -1);
        } else {
          await makeSuperMinion(
            cr,
            await uniqueCreatures.getSupervillainIndex(curSite, true),
          );
        }
      case CREATURE_SUPERVILLAIN:
        break;
      case CREATURE_DEATHSQUAD:
        if (postAlarmTimer > 80 || locations[curSite].siege.siege != 0) {
          cr.giveArmorType(
            armorTypes[armorTypeIndex("ARMOR_DEATHSQUADBODYARMOR")],
            null,
          );
        } else {
          cr.giveArmorType(
            armorTypes[armorTypeIndex("ARMOR_DEATHSQUADUNIFORM")],
            null,
          );
        }
      case CREATURE_GRADUATESTUDENT:
        switch (rng.draw(9)) {
          case 0:
            cr.setSkill(SKILL_ART, 3 + rng.draw(4));
          case 1:
            cr.setSkill(SKILL_MUSIC, 3 + rng.draw(4));
          case 2:
            cr.setSkill(SKILL_LAW, 3 + rng.draw(4));
          case 3:
            cr.setSkill(SKILL_RELIGION, 3 + rng.draw(4));
          case 4:
            cr.setSkill(SKILL_SCIENCE, 3 + rng.draw(4));
          case 5:
            cr.setSkill(SKILL_TEACHING, 3 + rng.draw(4));
          case 6:
            cr.setSkill(SKILL_FIRSTAID, 3 + rng.draw(4));
          case 7:
            cr.setSkill(SKILL_COMPUTERS, 3 + rng.draw(4));
          case 8:
            cr.setSkill(SKILL_PSYCHOLOGY, 3 + rng.draw(4));
        }
      case CREATURE_MURDERER:
        cr.crimesSuspected[LAWFLAG_MURDER]++;
      case CREATURE_JUDGE_LIBERAL:
      case CREATURE_POLITICIAN:
      case CREATURE_CORPORATE_MANAGER:
      case CREATURE_WORKER_SERVANT:
      case CREATURE_WORKER_JANITOR:
      case CREATURE_WORKER_SECRETARY:
      case CREATURE_LANDLORD:
      case CREATURE_BANK_TELLER:
      case CREATURE_BANK_MANAGER:
      case CREATURE_TEENAGER:
      case CREATURE_SOLDIER:
      case CREATURE_VETERAN:
      case CREATURE_HARDENED_VETERAN:
      case CREATURE_SWAT:
      case CREATURE_GANGUNIT:
      case CREATURE_AGENT:
      case CREATURE_SECRET_SERVICE:
      case CREATURE_RADIOPERSONALITY:
      case CREATURE_NEWSANCHOR:
      case CREATURE_JUROR:
      case CREATURE_WORKER_FACTORY_CHILD:
      case CREATURE_SEWERWORKER:
      case CREATURE_COLLEGESTUDENT:
      case CREATURE_MUSICIAN:
      case CREATURE_MATHEMATICIAN:
      case CREATURE_TEACHER:
      case CREATURE_HSDROPOUT:
      case CREATURE_ENGINEER:
      case CREATURE_TELEMARKETER:
      case CREATURE_CARSALESMAN:
      case CREATURE_OFFICEWORKER:
      case CREATURE_MAILMAN:
      case CREATURE_GARBAGEMAN:
      case CREATURE_PLUMBER:
      case CREATURE_CHEF:
      case CREATURE_CONSTRUCTIONWORKER:
      case CREATURE_AUTHOR:
      case CREATURE_JOURNALIST:
      case CREATURE_CRITIC_ART:
      case CREATURE_CRITIC_MUSIC:
      case CREATURE_BIKER:
      case CREATURE_TRUCKER:
      case CREATURE_TAXIDRIVER:
      case CREATURE_PROGRAMMER:
      case CREATURE_RETIREE:
      case CREATURE_PAINTER:
      case CREATURE_SCULPTOR:
      case CREATURE_DANCER:
      case CREATURE_PHOTOGRAPHER:
      case CREATURE_CAMERAMAN:
      case CREATURE_HAIRSTYLIST:
      case CREATURE_FASHIONDESIGNER:
      case CREATURE_CLERK:
      case CREATURE_ACTOR:
      case CREATURE_YOGAINSTRUCTOR:
      case CREATURE_MARTIALARTIST:
      case CREATURE_ATHLETE:
      case CREATURE_LOCKSMITH:
      case CREATURE_MILITARYPOLICE:
      case CREATURE_SEAL:
      case CREATURE_BESTMAN:
      case CREATURE_BRIDE:
      case CREATURE_GROOM:
      case CREATURE_MAIDOFHONOR:
      case CREATURE_DIRECTOR:
      case CREATURE_CHEERLEADER:
      case CREATURE_SCION_TV:
      case CREATURE_SCION_LCS:
        break;
    }
    final possible = <int>[];
    for (int a = 0; a < ATTNUM; a++) {
      attnum -= math.min(4, cr.getAttribute(a, false));
      possible.add(a);
    }
    while (attnum > 0 && possible.isNotEmpty) {
      final i = rng.draw(possible.length);
      int a = possible[i];
      if (a == ATTRIBUTE_WISDOM &&
          cr.align == ALIGN_LIBERAL &&
          rng.draw(4) != 0) {
        a = ATTRIBUTE_HEART;
      }
      if (a == ATTRIBUTE_HEART &&
          cr.align == ALIGN_CONSERVATIVE &&
          rng.draw(4) != 0) {
        a = ATTRIBUTE_WISDOM;
      }
      if (cr.getAttribute(a, false) < attcap[a]) {
        cr.adjustAttribute(a, 1);
        attnum--;
      } else {
        possible.removeAt(i);
      }
    }
    if (cr.align == ALIGN_LIBERAL) {
      cr.infiltration = float32(
        0.150000006 + float32((rng.draw(10) - 5).toDouble() * 0.00999999977),
      );
    } else if (cr.align == ALIGN_MODERATE) {
      cr.infiltration = float32(
        0.25 + float32((rng.draw(10) - 5).toDouble() * 0.00999999977),
      );
    } else {
      cr.infiltration = float32(
        cr.infiltration +
            float32(
              float32(0.349999994 * float32(1.0 - cr.infiltration)) +
                  float32((rng.draw(10) - 5).toDouble() * 0.00999999977),
            ),
      );
    }
    if (cr.infiltration < 0.0) {
      cr.infiltration = 0.0;
    }
    if (cr.infiltration > 1.0) {
      cr.infiltration = 1.0;
    }
    if (cr.isAnimal) {
      for (int s = 0; s < SKILLNUM; s++) {
        cr.setSkill(s, math.min(cr.getSkill(s), cr.skillCap(s, true)));
      }
    } else {
      _randomStartingSkills(cr, possible);
    }
    // ALIENATION (or supervillain lairs)
    if (siteAlienate >= 1 && cr.align == ALIGN_MODERATE ||
        siteAlienate == 2 && cr.align == ALIGN_LIBERAL ||
        locations[curSite].type == SITE_EVIL_SUPERVILLAIN) {
      conservatise(cr);
    }
  }

  void _randomStartingSkills(Creature cr, List<int> possible) {
    int randomskills = rng.draw(4) + 4;
    if (cr.age > 20) {
      randomskills +=
          (randomskills.toDouble() * ((cr.age.toDouble() - 20.0) / 20.0))
              .truncate();
    } else {
      randomskills -= (20 - cr.age) ~/ 2;
    }
    possible.clear();
    for (int s = 0; s < SKILLNUM; s++) {
      possible.add(s);
    }
    // RANDOM STARTING SKILLS
    while (randomskills > 0 && possible.isNotEmpty) {
      final i = rng.draw(possible.length);
      final randomskill = possible[i];
      // Terra Vitae: the following skills are NEVER allowed for anybody (except classes that use them)!
      if (randomskill == SKILL_MAGIC) {
        continue;
      } else if (randomskill == SKILL_POWERS) {
        continue;
      } else if (randomskill == SKILL_BATTLESUIT) {
        continue;
      }
      // 95% chance of not allowing some skills for anybody...
      if (rng.draw(20) != 0) {
        if (randomskill == SKILL_HEAVYWEAPONS) {
          continue;
        }
        if (randomskill == SKILL_SMG) {
          continue;
        }
        if (randomskill == SKILL_SWORD) {
          continue;
        }
        if (randomskill == SKILL_AXE) {
          continue;
        }
        if (randomskill == SKILL_CLUB) {
          continue;
        }
        if (randomskill == SKILL_PSYCHOLOGY) {
          continue;
        }
      }
      // 90% chance of not allowing some skills, other than
      // for conservatives
      if (rng.draw(10) != 0 && cr.align != ALIGN_CONSERVATIVE) {
        if (randomskill == SKILL_SHOTGUN) {
          continue;
        }
        if (randomskill == SKILL_PISTOL) {
          continue;
        }
        if (randomskill == SKILL_RIFLE) {
          continue;
        }
      }
      if (cr.skillCap(randomskill, true) > cr.getSkill(randomskill)) {
        cr.setSkill(randomskill, cr.getSkill(randomskill) + 1);
        randomskills--;
        while (randomskills != 0 && rng.draw(2) != 0) {
          if (cr.skillCap(randomskill, true) > cr.getSkill(randomskill) &&
              cr.getSkill(randomskill) < 4) {
            cr.setSkill(randomskill, cr.getSkill(randomskill) + 1);
            randomskills--;
          } else {
            possible.removeAt(i);
            break;
          }
        }
      } else {
        possible.removeAt(i);
      }
    }
  }

  void makeSuper(
    Creature? mySuper,
    int quality,
    int natural,
    int monstrous,
    int powered,
    int magical,
    int armored,
    int forcedattribute,
  ) {
    int i = 0;
    int currentattribute = 0;
    final randomchance = rng.draw(
      natural + monstrous + powered + magical + armored,
    );
    if (randomchance < natural) {
      if (quality == 0) {
        mySuper!.juice = (50 + rng.draw(101)).toSigned(16);
      } else if (quality == 1) {
        mySuper!.juice = (200 + rng.draw(150)).toSigned(16);
      } else {
        mySuper!.juice = 1000;
      }
      if (quality > 0) {
        mySuper.giveArmorType(
          armorTypes[armorTypeIndex("ARMOR_COSTUME")],
          null,
        );
      }
      for (i = 0; i < ATTNUM; i++) {
        mySuper.setAttribute(
          i,
          10 > mySuper.getAttribute(i, false)
              ? mySuper.getAttribute(i, false)
              : 10,
        );
      }
      switch (rng.draw(15)) {
        case 0:
        case 1:
          // Unarmed, but good martial artist
          mySuper.setAttribute(ATTRIBUTE_STRENGTH, 7 + 3 * quality);
          mySuper.setAttribute(ATTRIBUTE_AGILITY, 7 + 3 * quality);
          mySuper.setSkill(
            SKILL_HANDTOHAND,
            4 + 3 * quality + rng.draw(5 + 3 * quality),
          );
        case 2:
        case 3:
          mySuper.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SWORD")],
            null,
          );
          mySuper.setAttribute(ATTRIBUTE_STRENGTH, 7 + 3 * quality);
          mySuper.setAttribute(ATTRIBUTE_AGILITY, 7 + 3 * quality);
          mySuper.setSkill(
            SKILL_SWORD,
            2 + 2 * quality + rng.draw(4 + 2 * quality),
          );
        case 4:
          mySuper.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_HAMMER")],
            null,
          );
          mySuper.setAttribute(ATTRIBUTE_STRENGTH, 7 + 3 * quality);
          mySuper.setSkill(
            SKILL_CLUB,
            2 + 2 * quality + rng.draw(4 + 2 * quality),
          );
        case 5:
          mySuper.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_MAUL")],
            null,
          );
          mySuper.setAttribute(ATTRIBUTE_STRENGTH, 7 + 3 * quality);
          mySuper.setSkill(
            SKILL_CLUB,
            2 + 2 * quality + rng.draw(4 + 2 * quality),
          );
        case 6:
        case 7:
          mySuper.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_REVOLVER_44")],
            null,
          );
          mySuper.takeClipsByType(clipTypes[clipTypeIndex("CLIP_44")], 4);
          mySuper.reload(false);
          mySuper.setAttribute(ATTRIBUTE_AGILITY, 7 + 3 * quality);
          mySuper.setSkill(
            SKILL_PISTOL,
            2 + 2 * quality + rng.draw(4 + 2 * quality),
          );
        case 8:
        case 9:
          mySuper.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SEMIPISTOL_9MM")],
            null,
          );
          mySuper.takeClipsByType(clipTypes[clipTypeIndex("CLIP_9")], 4);
          mySuper.reload(false);
          mySuper.setAttribute(ATTRIBUTE_AGILITY, 7 + 3 * quality);
          mySuper.setSkill(
            SKILL_PISTOL,
            2 + 2 * quality + rng.draw(4 + 2 * quality),
          );
        case 10:
          mySuper.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_AUTORIFLE_M16")],
            null,
          );
          mySuper.takeClipsByType(clipTypes[clipTypeIndex("CLIP_ASSAULT")], 4);
          mySuper.reload(false);
          mySuper.setAttribute(ATTRIBUTE_AGILITY, 7 + 3 * quality);
          mySuper.setSkill(
            SKILL_RIFLE,
            2 + 2 * quality + rng.draw(4 + 2 * quality),
          );
        case 11:
          mySuper.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_AUTORIFLE_AK47")],
            null,
          );
          mySuper.takeClipsByType(clipTypes[clipTypeIndex("CLIP_ASSAULT")], 4);
          mySuper.reload(false);
          mySuper.setAttribute(ATTRIBUTE_AGILITY, 7 + 3 * quality);
          mySuper.setSkill(
            SKILL_RIFLE,
            2 + 2 * quality + rng.draw(4 + 2 * quality),
          );
        case 12:
          mySuper.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_CARBINE_M4")],
            null,
          );
          mySuper.takeClipsByType(clipTypes[clipTypeIndex("CLIP_ASSAULT")], 4);
          mySuper.reload(false);
          mySuper.setAttribute(ATTRIBUTE_AGILITY, 7 + 3 * quality);
          mySuper.setSkill(
            SKILL_RIFLE,
            2 + 2 * quality + rng.draw(4 + 2 * quality),
          );
        case 13:
        case 14:
          mySuper.giveWeaponType(
            weaponTypes[weaponTypeIndex("WEAPON_SMG_MP5")],
            null,
          );
          mySuper.takeClipsByType(clipTypes[clipTypeIndex("CLIP_SMG")], 4);
          mySuper.reload(false);
          mySuper.setAttribute(ATTRIBUTE_AGILITY, 7 + 3 * quality);
          mySuper.setSkill(
            SKILL_SMG,
            2 + 2 * quality + rng.draw(4 + 2 * quality),
          );
      }
    } else if (randomchance < natural + monstrous) {
      if (quality == 0) {
        mySuper!.juice = (10 + rng.draw(101)).toSigned(16);
      } else if (quality == 1) {
        mySuper!.juice = (50 + rng.draw(200)).toSigned(16);
      } else {
        mySuper!.juice = 1000;
      }
      for (i = 0; rng.draw(i * 4) == 0; i++) {
        if (forcedattribute < 0 || i > 0) {
          currentattribute = rng.draw(ATTNUM);
        } else {
          currentattribute = forcedattribute;
        }
        mySuper.setAttribute(
          currentattribute,
          9 + 3 * quality + rng.draw(4 * (1 + quality)),
        );
        switch (currentattribute) {
          case ATTRIBUTE_STRENGTH:
            mySuper.giveWeaponType(
              weaponTypes[weaponTypeIndex("WEAPON_BASEBALLBAT")],
              null,
            );
            mySuper.setSkill(SKILL_CLUB, 1 + quality + rng.draw(4));
          case ATTRIBUTE_INTELLIGENCE:
            mySuper.setSkill(SKILL_MAGIC, 1 + quality);
          case ATTRIBUTE_WISDOM:
            mySuper.giveWeaponType(
              weaponTypes[weaponTypeIndex("WEAPON_DESERT_EAGLE")],
              null,
            );
            mySuper.takeClipsByType(clipTypes[clipTypeIndex("CLIP_50AE")], 4);
            mySuper.reload(false);
            mySuper.setAttribute(
              ATTRIBUTE_AGILITY,
              4 + 2 * quality + rng.draw(4),
            );
            mySuper.setSkill(SKILL_PISTOL, 2 + 2 * quality + rng.draw(4));
          case ATTRIBUTE_AGILITY:
            mySuper.giveWeaponType(
              weaponTypes[weaponTypeIndex("WEAPON_DAGGER")],
              null,
            );
            mySuper.setSkill(SKILL_KNIFE, 4 + 2 * quality + rng.draw(4));
          case ATTRIBUTE_HEALTH:
            mySuper.giveWeaponType(
              weaponTypes[weaponTypeIndex("WEAPON_SEMIPISTOL_9MM")],
              null,
            );
            mySuper.takeClipsByType(clipTypes[clipTypeIndex("CLIP_9")], 4);
            mySuper.reload(false);
            mySuper.setAttribute(
              ATTRIBUTE_AGILITY,
              2 + 2 * quality + rng.draw(4),
            );
            mySuper.setSkill(SKILL_PISTOL, 2 + 2 * quality + rng.draw(4));
            mySuper.setSkill(SKILL_SEDUCTION, 2 + quality + rng.draw(4));
          case ATTRIBUTE_CHARISMA:
            mySuper.giveWeaponType(
              weaponTypes[weaponTypeIndex("WEAPON_SEMIPISTOL_9MM")],
              null,
            );
            mySuper.takeClipsByType(clipTypes[clipTypeIndex("CLIP_9")], 4);
            mySuper.reload(false);
            mySuper.setAttribute(
              ATTRIBUTE_AGILITY,
              2 + 2 * quality + rng.draw(4),
            );
            mySuper.setSkill(SKILL_PISTOL, 2 + 2 * quality + rng.draw(4));
            mySuper.setSkill(SKILL_SEDUCTION, 2 + quality + rng.draw(4));
          case ATTRIBUTE_HEART:
            mySuper.giveWeaponType(
              weaponTypes[weaponTypeIndex("WEAPON_GUITAR")],
              null,
            );
            mySuper.setAttribute(
              ATTRIBUTE_STRENGTH,
              2 + 2 * quality + rng.draw(4),
            );
            mySuper.setSkill(SKILL_CLUB, 2 + 2 * quality + rng.draw(4));
            mySuper.setSkill(SKILL_MUSIC, 2 + 2 * quality + rng.draw(4));
        }
        mySuper.giveArmorType(
          armorTypes[armorTypeIndex("ARMOR_CLOTHES")],
          null,
        );
      }
    } else if (randomchance < natural + monstrous + powered) {
      if (quality == 0) {
        mySuper!.juice = (10 + rng.draw(101)).toSigned(16);
      } else if (quality == 1) {
        mySuper!.juice = (50 + rng.draw(200)).toSigned(16);
      } else {
        mySuper!.juice = 1000;
      }
      mySuper.setAttribute(ATTRIBUTE_AGILITY, 3 + 3 * quality + rng.draw(5));
      mySuper.setSkill(SKILL_POWERS, 2 + quality + rng.draw(4));
      mySuper.giveArmorType(armorTypes[armorTypeIndex("ARMOR_COSTUME")], null);
    } else if (randomchance < natural + monstrous + powered + magical) {
      if (quality == 0) {
        mySuper!.juice = (10 + rng.draw(101)).toSigned(16);
      } else if (quality == 1) {
        mySuper!.juice = (50 + rng.draw(200)).toSigned(16);
      } else {
        mySuper!.juice = 1000;
      }
      mySuper.setAttribute(
        ATTRIBUTE_INTELLIGENCE,
        3 + 3 * quality + rng.draw(5),
      );
      mySuper.setSkill(SKILL_MAGIC, 2 + quality + rng.draw(4));
      mySuper.giveArmorType(armorTypes[armorTypeIndex("ARMOR_COSTUME")], null);
    } else {
      if (quality == 0) {
        mySuper!.juice = (10 + rng.draw(101)).toSigned(16);
      } else if (quality == 1) {
        mySuper!.juice = (50 + rng.draw(200)).toSigned(16);
      } else {
        mySuper!.juice = 1000;
      }
      mySuper.setAttribute(
        ATTRIBUTE_INTELLIGENCE,
        3 + 3 * quality + rng.draw(5),
      );
      mySuper.setSkill(SKILL_BATTLESUIT, 1 + quality + rng.draw(4));
      mySuper.giveArmorType(
        armorTypes[armorTypeIndex("ARMOR_BATTLESUIT")],
        null,
      );
    }
  }

  Future<void> makeSuperMinion(
    Creature? myMinion,
    int supervillainindex,
  ) async {
    int supervillaintype = 0;
    if (supervillainindex < 0) {
      supervillaintype = SUPERVILLAIN_TYPE_CRIMELORD;
    } else if (supervillainindex >= 3) {
      supervillaintype = SUPERVILLAIN_TYPE_SCIENCE;
    } else {
      supervillaintype = await uniqueCreatures.getSupervillainType(
        supervillainindex,
      );
    }
    switch (supervillaintype) {
      case SUPERVILLAIN_TYPE_CRIMELORD:
        switch (rng.draw(4)) {
          case 0:
            myMinion!.giveArmorType(
              armorTypes[armorTypeIndex("ARMOR_CLOTHES")],
              null,
            );
          case 1:
            myMinion!.giveArmorType(
              armorTypes[armorTypeIndex("ARMOR_TRENCHCOAT")],
              null,
            );
          case 2:
            myMinion!.giveArmorType(
              armorTypes[armorTypeIndex("ARMOR_WIFEBEATER")],
              null,
            );
          case 3:
            myMinion!.giveArmorType(
              armorTypes[armorTypeIndex("ARMOR_CHEAPSUIT")],
              null,
            );
        }
        makeSuper(myMinion, 0, 5, 1, 0, 0, 0, ATTRIBUTE_STRENGTH);
      case SUPERVILLAIN_TYPE_MILITARY:
        if (rng.draw(2) == 0) {
          myMinion!.giveArmorType(
            armorTypes[armorTypeIndex("ARMOR_ARMYARMOR")],
            null,
          );
        } else {
          myMinion!.giveArmorType(
            armorTypes[armorTypeIndex("ARMOR_MILITARY")],
            null,
          );
        }
        makeSuper(myMinion, 0, 5, 1, 0, 0, 1, ATTRIBUTE_STRENGTH);
      case SUPERVILLAIN_TYPE_SORCERY:
        myMinion!.giveArmorType(
          armorTypes[armorTypeIndex("ARMOR_BLACKROBE")],
          null,
        );
        makeSuper(myMinion, 0, 0, 1, 0, 4, 0, ATTRIBUTE_INTELLIGENCE);
      case SUPERVILLAIN_TYPE_SCIENCE:
        switch (rng.draw(3)) {
          case 0:
            myMinion!.giveArmorType(
              armorTypes[armorTypeIndex("ARMOR_LABCOAT")],
              null,
            );
          case 1:
            myMinion!.giveArmorType(
              armorTypes[armorTypeIndex("ARMOR_BUNKERGEAR")],
              null,
            );
          case 2:
            myMinion!.giveArmorType(
              armorTypes[armorTypeIndex("ARMOR_OVERALLS")],
              null,
            );
        }
        if (rng.draw(4) == 0) {
          makeSuper(myMinion, 0, 4, 1, 1, 0, 1, ATTRIBUTE_AGILITY);
        } else {
          makeSuper(myMinion, 0, 4, 1, 1, 0, 1, ATTRIBUTE_STRENGTH);
        }
      case SUPERVILLAIN_TYPE_CORPORATE:
        switch (rng.draw(3)) {
          case 0:
            myMinion!.giveArmorType(
              armorTypes[armorTypeIndex("ARMOR_HARDHAT")],
              null,
            );
          case 1:
            myMinion!.giveArmorType(
              armorTypes[armorTypeIndex("ARMOR_WORKCLOTHES")],
              null,
            );
          case 2:
            myMinion!.giveArmorType(
              armorTypes[armorTypeIndex("ARMOR_OVERALLS")],
              null,
            );
        }
        makeSuper(myMinion, 0, 12, 1, 1, 0, 2, ATTRIBUTE_STRENGTH);
      case SUPERVILLAIN_TYPE_MUTANT:
        myMinion!.giveArmorType(
          armorTypes[armorTypeIndex("ARMOR_WIFEBEATER")],
          null,
        );
        makeSuper(myMinion, 0, 3, 3, 2, 0, 0, -1);
      case SUPERVILLAIN_TYPE_ALIEN:
        myMinion!.giveArmorType(
          armorTypes[armorTypeIndex("ARMOR_COSTUME")],
          null,
        );
        makeSuper(myMinion, 0, 0, 1, 2, 0, 2, -1);
      default:
        await makeSuperMinion(myMinion, -1);
    }
  }

  bool verifyWorkLocation(Creature cr, int testLocation, int testType) {
    final okaysite = List<int>.filled(111, 0);
    clearValues(okaysite);
    // If the caller sets test_type, they're just
    // asking if the chosen creature type is appropriate
    // to the location they provided, not actually setting
    // the creature work location -- this is useful
    // for things like stealth
    final type = (testType != -1 ? testType : cr.type).toSigned(16);
    switch (type) {
      case CREATURE_BOUNCER:
        okaysite[SITE_BUSINESS_CIGARBAR] = 1;
      case CREATURE_POLITICIAN:
        okaysite[SITE_GOVERNMENT_WHITE_HOUSE] = 1;
      case CREATURE_CORPORATE_CEO:
        okaysite[SITE_CORPORATE_HEADQUARTERS] = 1;
      case CREATURE_SECURITYGUARD:
        okaysite[SITE_RESIDENTIAL_APARTMENT_UPSCALE] = 1;
        okaysite[SITE_LABORATORY_COSMETICS] = 1;
        okaysite[SITE_LABORATORY_GENETIC] = 1;
        okaysite[SITE_GOVERNMENT_COURTHOUSE] = 1;
        okaysite[SITE_GOVERNMENT_INTELLIGENCEHQ] = 1;
        okaysite[SITE_INDUSTRY_SWEATSHOP] = 1;
        okaysite[SITE_INDUSTRY_POLLUTER] = 1;
        okaysite[SITE_INDUSTRY_NUCLEAR] = 1;
        okaysite[SITE_CORPORATE_HEADQUARTERS] = 1;
        okaysite[SITE_CORPORATE_HOUSE] = 1;
        okaysite[SITE_MEDIA_AMRADIO] = 1;
        okaysite[SITE_MEDIA_CABLENEWS] = 1;
        okaysite[SITE_BUSINESS_CIGARBAR] = 1;
        okaysite[SITE_BUSINESS_BANK] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_BANK_MANAGER:
      case CREATURE_BANK_TELLER:
        okaysite[SITE_BUSINESS_BANK] = 1;
      case CREATURE_SCIENTIST_LABTECH:
        okaysite[SITE_LABORATORY_COSMETICS] = 1;
        okaysite[SITE_LABORATORY_GENETIC] = 1;
        okaysite[SITE_INDUSTRY_NUCLEAR] = 1;
      case CREATURE_SCIENTIST_EMINENT:
        okaysite[SITE_BUSINESS_TERRAVITAE] = 1;
        okaysite[SITE_LABORATORY_COSMETICS] = 1;
        okaysite[SITE_LABORATORY_GENETIC] = 1;
        okaysite[SITE_INDUSTRY_NUCLEAR] = 1;
      case CREATURE_CORPORATE_MANAGER:
        okaysite[SITE_LABORATORY_COSMETICS] = 1;
        okaysite[SITE_LABORATORY_GENETIC] = 1;
        okaysite[SITE_INDUSTRY_SWEATSHOP] = 1;
        okaysite[SITE_INDUSTRY_POLLUTER] = 1;
        okaysite[SITE_INDUSTRY_NUCLEAR] = 1;
        okaysite[SITE_CORPORATE_HEADQUARTERS] = 1;
        okaysite[SITE_MEDIA_AMRADIO] = 1;
        okaysite[SITE_MEDIA_CABLENEWS] = 1;
      case CREATURE_WORKER_SERVANT:
        okaysite[SITE_CORPORATE_HOUSE] = 1;
      case CREATURE_WORKER_JANITOR:
        okaysite[SITE_RESIDENTIAL_TENEMENT] = 1;
        okaysite[SITE_RESIDENTIAL_APARTMENT] = 1;
        okaysite[SITE_RESIDENTIAL_APARTMENT_UPSCALE] = 1;
        okaysite[SITE_LABORATORY_COSMETICS] = 1;
        okaysite[SITE_LABORATORY_GENETIC] = 1;
        okaysite[SITE_HOSPITAL_CLINIC] = 1;
        okaysite[SITE_HOSPITAL_UNIVERSITY] = 1;
        okaysite[SITE_GOVERNMENT_POLICESTATION] = 1;
        okaysite[SITE_GOVERNMENT_COURTHOUSE] = 1;
        okaysite[SITE_GOVERNMENT_PRISON] = 1;
        okaysite[SITE_GOVERNMENT_INTELLIGENCEHQ] = 1;
        okaysite[SITE_INDUSTRY_POLLUTER] = 1;
        okaysite[SITE_INDUSTRY_NUCLEAR] = 1;
        okaysite[SITE_CORPORATE_HEADQUARTERS] = 1;
        okaysite[SITE_MEDIA_AMRADIO] = 1;
        okaysite[SITE_MEDIA_CABLENEWS] = 1;
        okaysite[SITE_BUSINESS_PAWNSHOP] = 1;
        okaysite[SITE_BUSINESS_CRACKHOUSE] = 1;
        okaysite[SITE_BUSINESS_JUICEBAR] = 1;
        okaysite[SITE_BUSINESS_CIGARBAR] = 1;
        okaysite[SITE_BUSINESS_LATTESTAND] = 1;
        okaysite[SITE_BUSINESS_VEGANCOOP] = 1;
        okaysite[SITE_BUSINESS_INTERNETCAFE] = 1;
        okaysite[SITE_BUSINESS_DEPTSTORE] = 1;
        okaysite[SITE_BUSINESS_HALLOWEEN] = 1;
        okaysite[SITE_GOVERNMENT_FIRESTATION] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_WORKER_SWEATSHOP:
        okaysite[SITE_INDUSTRY_SWEATSHOP] = 1;
      case CREATURE_WORKER_FACTORY_NONUNION:
        okaysite[SITE_INDUSTRY_POLLUTER] = 1;
      case CREATURE_WORKER_FACTORY_CHILD:
        okaysite[SITE_INDUSTRY_POLLUTER] = 1;
      case CREATURE_WORKER_SECRETARY:
        okaysite[SITE_LABORATORY_COSMETICS] = 1;
        okaysite[SITE_LABORATORY_GENETIC] = 1;
        okaysite[SITE_HOSPITAL_CLINIC] = 1;
        okaysite[SITE_HOSPITAL_UNIVERSITY] = 1;
        okaysite[SITE_GOVERNMENT_POLICESTATION] = 1;
        okaysite[SITE_GOVERNMENT_COURTHOUSE] = 1;
        okaysite[SITE_GOVERNMENT_INTELLIGENCEHQ] = 1;
        okaysite[SITE_INDUSTRY_POLLUTER] = 1;
        okaysite[SITE_INDUSTRY_NUCLEAR] = 1;
        okaysite[SITE_CORPORATE_HEADQUARTERS] = 1;
        okaysite[SITE_CORPORATE_HOUSE] = 1;
        okaysite[SITE_MEDIA_AMRADIO] = 1;
        okaysite[SITE_MEDIA_CABLENEWS] = 1;
        okaysite[SITE_GOVERNMENT_FIRESTATION] = 1;
        okaysite[SITE_GOVERNMENT_WHITE_HOUSE] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_WORKER_FACTORY_UNION:
        okaysite[SITE_INDUSTRY_POLLUTER] = 1;
      case CREATURE_LANDLORD:
        okaysite[SITE_RESIDENTIAL_TENEMENT] = 1;
        okaysite[SITE_RESIDENTIAL_APARTMENT] = 1;
        okaysite[SITE_RESIDENTIAL_APARTMENT_UPSCALE] = 1;
      case CREATURE_TEENAGER:
        okaysite[SITE_RESIDENTIAL_TENEMENT] = 1;
        okaysite[SITE_RESIDENTIAL_APARTMENT] = 1;
        okaysite[SITE_RESIDENTIAL_APARTMENT_UPSCALE] = 1;
        okaysite[SITE_RESIDENTIAL_SHELTER] = 1;
        okaysite[SITE_CORPORATE_HOUSE] = 1;
      case CREATURE_COP:
        okaysite[SITE_GOVERNMENT_POLICESTATION] = 1;
      case CREATURE_DEATHSQUAD:
        okaysite[SITE_GOVERNMENT_POLICESTATION] = 1;
      case CREATURE_FIREFIGHTER:
        okaysite[SITE_GOVERNMENT_FIRESTATION] = 1;
      case CREATURE_GANGUNIT:
        okaysite[SITE_GOVERNMENT_POLICESTATION] = 1;
      case CREATURE_SWAT:
        okaysite[SITE_GOVERNMENT_POLICESTATION] = 1;
      case CREATURE_JUDGE_LIBERAL:
        okaysite[SITE_GOVERNMENT_COURTHOUSE] = 1;
      case CREATURE_JUDGE_CONSERVATIVE:
        okaysite[SITE_GOVERNMENT_COURTHOUSE] = 1;
      case CREATURE_SECRET_SERVICE:
        okaysite[SITE_GOVERNMENT_WHITE_HOUSE] = 1;
      case CREATURE_AGENT:
        okaysite[SITE_GOVERNMENT_INTELLIGENCEHQ] = 1;
      case CREATURE_RADIOPERSONALITY:
        okaysite[SITE_MEDIA_AMRADIO] = 1;
      case CREATURE_NEWSANCHOR:
        okaysite[SITE_MEDIA_CABLENEWS] = 1;
      case CREATURE_GENETIC:
        okaysite[SITE_LABORATORY_GENETIC] = 1;
      case CREATURE_GUARDDOG:
        okaysite[SITE_GOVERNMENT_PRISON] = 1;
        okaysite[SITE_GOVERNMENT_INTELLIGENCEHQ] = 1;
        okaysite[SITE_CORPORATE_HOUSE] = 1;
        okaysite[SITE_GOVERNMENT_ARMYBASE] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_PRISONER:
        okaysite[SITE_RESIDENTIAL_TENEMENT] = 1;
        okaysite[SITE_RESIDENTIAL_SHELTER] = 1;
      case CREATURE_JUROR:
        okaysite[SITE_RESIDENTIAL_APARTMENT] = 1;
        okaysite[SITE_RESIDENTIAL_TENEMENT] = 1;
        okaysite[SITE_RESIDENTIAL_SHELTER] = 1;
      case CREATURE_LAWYER:
        okaysite[SITE_GOVERNMENT_COURTHOUSE] = 1;
        okaysite[SITE_GOVERNMENT_WHITE_HOUSE] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_DOCTOR:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
      case CREATURE_PSYCHOLOGIST:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
      case CREATURE_NURSE:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_CCS_ARCHCONSERVATIVE:
      case CREATURE_CCS_MOLOTOV:
      case CREATURE_CCS_SNIPER:
      case CREATURE_CCS_VIGILANTE:
        if (ccsKills == 2) {
          okaysite[SITE_OUTDOOR_BUNKER] = 1;
        }
        if (ccsKills == 1) {
          okaysite[SITE_RESIDENTIAL_BOMBSHELTER] = 1;
        }
        if (ccsKills == 0) {
          okaysite[SITE_BUSINESS_BARANDGRILL] = 1;
        }
      case CREATURE_SEWERWORKER:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_COLLEGESTUDENT:
      case CREATURE_GRADUATESTUDENT:
        okaysite[SITE_UDISTRICT] = 1;
      case CREATURE_MUSICIAN:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_MATHEMATICIAN:
        okaysite[SITE_UDISTRICT] = 1;
      case CREATURE_TEACHER:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_HSDROPOUT:
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_BUM:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
        okaysite[SITE_RESIDENTIAL_SHELTER] = 1;
      case CREATURE_GANGMEMBER:
        okaysite[SITE_BUSINESS_CRACKHOUSE] = 1;
      case CREATURE_CRACKHEAD:
        okaysite[SITE_BUSINESS_CRACKHOUSE] = 1;
      case CREATURE_PRIEST:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
        okaysite[SITE_BUSINESS_CHURCH] = 1;
      case CREATURE_ENGINEER:
        okaysite[SITE_MEDIA_AMRADIO] = 1;
        okaysite[SITE_MEDIA_CABLENEWS] = 1;
        okaysite[SITE_INDUSTRY_NUCLEAR] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_FASTFOODWORKER:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_BAKER:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_BARISTA:
        okaysite[SITE_BUSINESS_LATTESTAND] = 1;
        okaysite[SITE_BUSINESS_INTERNETCAFE] = 1;
      case CREATURE_BARTENDER:
        okaysite[SITE_BUSINESS_CIGARBAR] = 1;
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_TELEMARKETER:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_CARSALESMAN:
        okaysite[SITE_BUSINESS_CARDEALERSHIP] = 1;
      case CREATURE_OFFICEWORKER:
        okaysite[SITE_LABORATORY_COSMETICS] = 1;
        okaysite[SITE_LABORATORY_GENETIC] = 1;
        okaysite[SITE_HOSPITAL_CLINIC] = 1;
        okaysite[SITE_HOSPITAL_UNIVERSITY] = 1;
        okaysite[SITE_GOVERNMENT_COURTHOUSE] = 1;
        okaysite[SITE_CORPORATE_HEADQUARTERS] = 1;
        okaysite[SITE_MEDIA_AMRADIO] = 1;
        okaysite[SITE_MEDIA_CABLENEWS] = 1;
        okaysite[SITE_BUSINESS_DEPTSTORE] = 1;
        okaysite[SITE_GOVERNMENT_WHITE_HOUSE] = 1;
      case CREATURE_FOOTBALLCOACH:
        okaysite[SITE_UDISTRICT] = 1;
      case CREATURE_PROSTITUTE:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_MAILMAN:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_GARBAGEMAN:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_PLUMBER:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_CHEF:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
        okaysite[SITE_BUSINESS_CIGARBAR] = 1;
      case CREATURE_CONSTRUCTIONWORKER:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_AMATEURMAGICIAN:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_TANK:
        okaysite[SITE_GOVERNMENT_ARMYBASE] = 1;
      case CREATURE_MERC:
        okaysite[SITE_CORPORATE_HEADQUARTERS] = 1;
        okaysite[SITE_CORPORATE_HOUSE] = 1;
        okaysite[SITE_INDUSTRY_NUCLEAR] = 1;
        okaysite[SITE_LABORATORY_GENETIC] = 1;
        okaysite[SITE_BUSINESS_BANK] = 1;
      case CREATURE_HICK:
        okaysite[SITE_MEDIA_AMRADIO] = 1;
        okaysite[SITE_MEDIA_CABLENEWS] = 1;
        okaysite[SITE_OUTOFTOWN] = 1;
      case CREATURE_VETERAN:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_HARDENED_VETERAN:
      case CREATURE_SOLDIER:
      case CREATURE_MILITARYPOLICE:
      case CREATURE_MILITARYOFFICER:
      case CREATURE_SEAL:
      case CREATURE_POWERSOLDIER:
        okaysite[SITE_GOVERNMENT_ARMYBASE] = 1;
      case CREATURE_EDUCATOR:
      case CREATURE_PRISONGUARD:
        okaysite[SITE_GOVERNMENT_PRISON] = 1;
      case CREATURE_HIPPIE:
        okaysite[SITE_BUSINESS_VEGANCOOP] = 1;
      case CREATURE_CRITIC_ART:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
        okaysite[SITE_MEDIA_CABLENEWS] = 1;
      case CREATURE_CRITIC_MUSIC:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
        okaysite[SITE_MEDIA_AMRADIO] = 1;
      case CREATURE_SOCIALITE:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_PROGRAMMER:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
        okaysite[SITE_GOVERNMENT_INTELLIGENCEHQ] = 1;
        okaysite[SITE_CORPORATE_HEADQUARTERS] = 1;
      case CREATURE_RETIREE:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_PAINTER:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_SCULPTOR:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_AUTHOR:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_JOURNALIST:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_DANCER:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_PHOTOGRAPHER:
        okaysite[SITE_MEDIA_CABLENEWS] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_CAMERAMAN:
        okaysite[SITE_MEDIA_CABLENEWS] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_HAIRSTYLIST:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_FASHIONDESIGNER:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_CLERK:
        okaysite[SITE_BUSINESS_JUICEBAR] = 1;
        okaysite[SITE_BUSINESS_LATTESTAND] = 1;
        okaysite[SITE_BUSINESS_INTERNETCAFE] = 1;
        okaysite[SITE_BUSINESS_DEPTSTORE] = 1;
        okaysite[SITE_BUSINESS_HALLOWEEN] = 1;
      case CREATURE_THIEF:
      case CREATURE_SUPERCRIMINAL:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
        okaysite[SITE_GOVERNMENT_PRISON] = 1;
        okaysite[SITE_BUSINESS_CRACKHOUSE] = 1;
        okaysite[SITE_RESIDENTIAL_APARTMENT_UPSCALE] = 1;
        okaysite[SITE_RESIDENTIAL_TENEMENT] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_ACTOR:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_YOGAINSTRUCTOR:
        okaysite[SITE_BUSINESS_VEGANCOOP] = 1;
        okaysite[SITE_BUSINESS_JUICEBAR] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_MARTIALARTIST:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_ATHLETE:
        okaysite[SITE_BUSINESS_JUICEBAR] = 1;
        continue fallThrough0To90;
      fallThrough0To90:
      case CREATURE_CHEERLEADER:
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_RESIDENTIAL_APARTMENT] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_BIKER:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_TRUCKER:
        okaysite[SITE_OUTOFTOWN] = 1;
      case CREATURE_TAXIDRIVER:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_NUN:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
        okaysite[SITE_BUSINESS_CHURCH] = 1;
      case CREATURE_LOCKSMITH:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_AMERINDIAN_CITIZEN:
        okaysite[SITE_RESIDENTIAL_RESERVATION] = 1;
        if (laws[LAW_AMERINDIANS] == 0) {
          okaysite[SITE_INDUSTRIAL] = 1;
        } else if (laws[LAW_AMERINDIANS] == 1) {
          okaysite[SITE_DOWNTOWN] = 1;
        } else if (laws[LAW_AMERINDIANS] == 2) {
          okaysite[SITE_DOWNTOWN] = 1;
          okaysite[SITE_UDISTRICT] = 1;
        }
      case CREATURE_AMERINDIAN_POLICE:
      case CREATURE_AMERINDIAN_SHAMAN:
        okaysite[SITE_RESIDENTIAL_RESERVATION] = 1;
      case CREATURE_BESTMAN:
      case CREATURE_BRIDE:
      case CREATURE_GROOM:
      case CREATURE_MAIDOFHONOR:
        okaysite[SITE_BUSINESS_CHURCH] = 1;
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_MAFIA_DON:
        okaysite[SITE_RESIDENTIAL_MAFIA] = 1;
      case CREATURE_MAFIA_LADY:
      case CREATURE_MAFIA_HITMAN:
      case CREATURE_MAFIA_YOYIMBO:
        okaysite[SITE_RESIDENTIAL_MAFIA] = 1;
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_MAFIA_GOON:
        okaysite[SITE_RESIDENTIAL_MAFIA] = 1;
        okaysite[SITE_INDUSTRIAL] = 1;
      case CREATURE_MURDERER:
        okaysite[SITE_RESIDENTIAL_SHELTER] = 1;
        okaysite[SITE_RESIDENTIAL_TENEMENT] = 1;
        okaysite[SITE_RESIDENTIAL_APARTMENT] = 1;
        okaysite[SITE_RESIDENTIAL_APARTMENT_UPSCALE] = 1;
      case CREATURE_AGENCYASSASSIN:
        okaysite[SITE_DOWNTOWN] = 1;
        okaysite[SITE_CORPORATE_HEADQUARTERS] = 1;
        okaysite[SITE_GOVERNMENT_ARMYBASE] = 1;
        okaysite[SITE_GOVERNMENT_COURTHOUSE] = 1;
        okaysite[SITE_GOVERNMENT_WHITE_HOUSE] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_TERRAVITAE_AGENT:
        okaysite[SITE_BUSINESS_TERRAVITAE] = 1;
        okaysite[SITE_RESIDENTIAL_TERRAVITAE] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
        if (laws[LAW_UNITEDNATIONS] > 0) {
          okaysite[SITE_GOVERNMENT_ARMYBASE] = 1;
        }
      case CREATURE_TERRAVITAE_LEADER:
        okaysite[SITE_RESIDENTIAL_TERRAVITAE] = 1;
      case CREATURE_TERRAVITAE_SPOUSE:
      case CREATURE_TERRAVITAE_STUDENT:
        okaysite[SITE_BUSINESS_TERRAVITAE] = 1;
        okaysite[SITE_UDISTRICT] = 1;
        okaysite[SITE_BUSINESS_JUICEBAR] = 1;
      case CREATURE_SUPERHERO:
        okaysite[SITE_BUSINESS_TERRAVITAE] = 1;
        okaysite[SITE_GOVERNMENT_ARMYBASE] = 1;
        okaysite[SITE_GOVERNMENT_COURTHOUSE] = 1;
        okaysite[SITE_GOVERNMENT_POLICESTATION] = 1;
        okaysite[SITE_LABORATORY_SUPERHERO] = 1;
        okaysite[SITE_MEDIA_MOVIES] = 1;
      case CREATURE_SUPERMINION:
        okaysite[SITE_EVIL_SUPERVILLAIN] = 1;
      case CREATURE_SUPERVILLAIN:
        okaysite[SITE_EVIL_SUPERVILLAIN] = 1;
      case CREATURE_DIRECTOR:
        okaysite[SITE_MEDIA_MOVIES] = 1;
        continue fallThrough0To111;
      fallThrough0To111:
      default:
        okaysite[SITE_RESIDENTIAL_SHELTER] = 1;
    }
    // Quick exit if only checking if a certain type works
    bool allowed(int type) {
      return type >= 0 && type < SITENUM && okaysite[type] != 0;
    }

    if (testType != -1) {
      return allowed(testLocation);
    }
    int swap = 0;
    if (cr.workLocation < 0 || cr.workLocation >= locations.length) {
      swap = 1;
    } else if (!allowed(locations[cr.workLocation].type)) {
      swap = 1;
    }
    if (swap != 0) {
      // FIND ONE OF THESE
      final goodlist = <int>[];
      for (int l = 0; l < locations.length; l++) {
        if (allowed(locations[l].type) &&
            (!multipleCityMode ||
                cr.location >= 0 &&
                    cr.location < locations.length &&
                    locations[l].city == locations[cr.location].city)) {
          goodlist.add(l);
        }
      }
      if (goodlist.isEmpty) {
        cr.workLocation = 0;
      } else {
        cr.workLocation = rng.pick(goodlist);
      }
    }
    return false;
  }
}
