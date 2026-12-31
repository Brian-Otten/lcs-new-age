/*
 
 Copyright (c) 2014 by Andy S.                                            //
 //
 This file is part of Liberal Crime Squad.                                             //
 //
 Liberal Crime Squad is free software; you can redistribute it and/or modify     //
 it under the terms of the GNU General Public License as published by            //
 the Free Software Foundation; either version 2 of the License, or               //
 (at your option) any later version.                                             //
 //
 Liberal Crime Squad is distributed in the hope that it will be useful,          //
 but WITHOUT ANY WARRANTY; without even the implied warranty of                  //
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.   See the                  //
 GNU General Public License for more details.                                    //
 //
 You should have received a copy of the GNU General Public License               //
 along with Liberal Crime Squad; if not, write to the Free Software              //
 Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA   02111-1307   USA     //
 */

/*
 This file was created by SlatersQuest for the Terra Vitae mod.
 */

//#include <includes.h>
#include <externs.h>


int MTAddCharacterThread(Creature *Contact, const char *Name, int Thread)
{
   //int i;
   Creature *Subject = new Creature;
   
   if (strcmp(Name, "Second") == 0)
   {
      makecreature(*Subject, CREATURE_COLLEGESTUDENT);
      
      if (Contact->gender_conservative == GENDER_FEMALE)
         Subject->gender_conservative = Subject->gender_liberal = GENDER_MALE;
      else
         Subject->gender_conservative = Subject->gender_liberal = GENDER_FEMALE;
      
      Subject->align = ALIGN_LIBERAL;
      
      Weapon newweapon(*weapontype[getweapontype("WEAPON_SEMIPISTOL_9MM")]);
      Clip newclip(*cliptype[getcliptype("CLIP_9")], 4);
      Subject->give_weapon(newweapon,NULL);
      Subject->take_clips(newclip, 4);
      
      Subject->location = Subject->base = find_site_index_in_city(SITE_RESIDENTIAL_APARTMENT, SITE_CITY_SEATTLE);
      location[Subject->location]->renting = 200;
      ledger.add_funds(200 + 400, INCOME_DONATIONS); //One month's rent, plus 20 days' combat training classes
      Subject->hireid=Contact->id;
      Subject->flag|=CREATUREFLAG_LOVESLAVE;
      pool.push_back(Subject);
      Subject->namecreature();
   }
   else if (strcmp(Name, "Test Super") == 0)
   {
      makecreature(*Subject, CREATURE_SUPERHERO);
      Subject->align = ALIGN_LIBERAL;
      Subject->location = Subject->base = Contact->location;
      Subject->hireid=Contact->id;
      pool.push_back(Subject);
      Subject->namecreature();
   }
   else if (strcmp(Name, "Test Assassin") == 0)
   {
      makecreature(*Subject, CREATURE_AGENCYASSASSIN);
      Subject->align = ALIGN_LIBERAL;
      Subject->location = Subject->base = Contact->location;
      Subject->hireid=Contact->id;
      pool.push_back(Subject);
      Subject->namecreature();
   }
   else if (strcmp(Name, "Make Director") == 0)
   {
      makecreature(*Subject, CREATURE_DIRECTOR);
      Subject->align = ALIGN_LIBERAL;
       for (int l = 0; l < location.size(); l++)
       {
           if (location[l]->type == SITE_MEDIA_MOVIES)
           {
               Subject->location = Subject->base = l;
               break;
           }
       }
       Subject->flag |= CREATUREFLAG_SLEEPER;
       Subject->flag |= CREATUREFLAG_BRAINWASHED;
      Subject->hireid=Contact->id;
      pool.push_back(Subject);
      Subject->namecreature();
       Subject->infiltration = 0.01f*Thread;
   }
   else if (strcmp(Name, "Make Star") == 0)
   {
      makecreature(*Subject, CREATURE_ACTOR);
      Subject->align = ALIGN_LIBERAL;
       for (int l = 0; l < location.size(); l++)
       {
           if (location[l]->type == SITE_MEDIA_MOVIES)
           {
               Subject->location = Subject->base = l;
               break;
           }
       }
       Subject->flag |= CREATUREFLAG_SLEEPER;
       Subject->flag |= CREATUREFLAG_BRAINWASHED;
      Subject->hireid=Contact->id;
      pool.push_back(Subject);
      Subject->namecreature();
       Subject->infiltration = 0.01f*Thread;
   }
   else if (strcmp(Name, "Make Mary Sue") == 0)
   {
      makecreature(*Subject, CREATURE_AGENT);
      Subject->align = ALIGN_LIBERAL;
      Subject->location = Subject->base = Contact->location;
      Subject->hireid=Contact->id;
      Subject->juice = 1000;
      pool.push_back(Subject);
      Subject->namecreature();
      
      for (int i = 0; i < ATTNUM; i++)
      {
         Subject->set_attribute(i, 10);
      }
      
      for (int i = 0; i < SKILLNUM; i++)
      {
         Subject->set_skill(i, 20);
      }
      
      Subject->gender_liberal = Subject->gender_conservative = GENDER_MALE;
      strcpy(Subject->name, "Mary Sue");
      strcpy(Subject->propername, "Mary Sue");
   }
   else if (strcmp(Name, "Test TV Leader") == 0)
   {
      makecreature(*Subject, CREATURE_TERRAVITAE_LEADER);
      Subject->align = ALIGN_LIBERAL;
      Subject->location = Subject->base = Contact->location;
      Subject->hireid=Contact->id;
      pool.push_back(Subject);
      Subject->namecreature();
   }
   
   
   //Add new threads here
   else
   {
      erase();
      addstr(Name);
      addstr(" not found!");
      getch();
   }
   
   return Subject->id;
}


int CoHMakeCharacterStats(Creature *Subject, const char *Origin, const char *Archetype, const char *PrimaryPowerset, const char *SecondaryPowerset, const char *Alignment)
{
   int skilllist[SKILLNUM], typeskills[SKILLNUM], attributelist[ATTNUM], scorelist[SKILLNUM];
   int i, j, jmax, /*targetnum,*/ score;
   char CurrentPowerset[200];
   
   for (i = 0; i < SKILLNUM; i++)
   {
      skilllist[i] = 0;
      typeskills[i] = 0;
   }
   for (i = 0; i < ATTNUM; i++)
      attributelist[i] = 0;
   
   if (strstr(Origin, "Magic"))
   {
      skilllist[SKILL_MUSIC] = 4;
      skilllist[SKILL_RELIGION] = 4;
   }
   if (strstr(Origin, "Mutant"))
   {
      skilllist[SKILL_DISGUISE] = 4;
      skilllist[SKILL_SCIENCE] = 4;
   }
   if (strstr(Origin, "Natural"))
   {
      skilllist[SKILL_STEALTH] = 4;
      skilllist[SKILL_STREETSENSE] = 4;
   }
   if (strstr(Origin, "Science"))
   {
      skilllist[SKILL_COMPUTERS] = 4;
      skilllist[SKILL_SCIENCE] = 4;
   }
   if (strstr(Origin, "Technology"))
   {
      skilllist[SKILL_COMPUTERS] = 4;
      skilllist[SKILL_SECURITY] = 4;
   }
   
   if (strstr(Archetype, "Blaster"))
   {
      attributelist[ATTRIBUTE_AGILITY] = 7;
      attributelist[ATTRIBUTE_STRENGTH] = 7;
   }
   if (strstr(Archetype, "Brute"))
   {
      attributelist[ATTRIBUTE_HEALTH] = 5;
      attributelist[ATTRIBUTE_STRENGTH] = 6;
      attributelist[ATTRIBUTE_CHARISMA] = 2;
   }
   if (strstr(Archetype, "Controller"))
   {
      attributelist[ATTRIBUTE_CHARISMA] = 7;
      attributelist[ATTRIBUTE_INTELLIGENCE] = 4;
   }
   if (strstr(Archetype, "Corruptor"))
   {
      attributelist[ATTRIBUTE_AGILITY] = 4;
      attributelist[ATTRIBUTE_INTELLIGENCE] = 5;
   }
   if (strstr(Archetype, "Defender"))
   {
      attributelist[ATTRIBUTE_AGILITY] = 3;
      attributelist[ATTRIBUTE_INTELLIGENCE] = 7;
   }
   if (strstr(Archetype, "Dominator"))
   {
      attributelist[ATTRIBUTE_AGILITY] = 3;
      attributelist[ATTRIBUTE_STRENGTH] = 3;
      attributelist[ATTRIBUTE_CHARISMA] = 7;
   }
   if (strstr(Archetype, "Mastermind"))
   {
      attributelist[ATTRIBUTE_HEALTH] = 5;
      attributelist[ATTRIBUTE_INTELLIGENCE] = 5;
      attributelist[ATTRIBUTE_CHARISMA] = 7;
   }
   if (strstr(Archetype, "Scrapper"))
   {
      attributelist[ATTRIBUTE_HEALTH] = 4;
      attributelist[ATTRIBUTE_STRENGTH] = 7;
   }
   if (strstr(Archetype, "Stalker"))
   {
      attributelist[ATTRIBUTE_HEALTH] = 4;
      attributelist[ATTRIBUTE_STRENGTH] = 7;
   }
   if (strstr(Archetype, "Tanker"))
   {
      attributelist[ATTRIBUTE_HEALTH] = 7;
      attributelist[ATTRIBUTE_STRENGTH] = 4;
      attributelist[ATTRIBUTE_CHARISMA] = 2;
   }
   
   //Will need a separate for loop if ever include powers that are attribute-driven instead of skill-driven
   for (i = 0, j = 0; i < 2; i++)
   {
      
      strcpy(CurrentPowerset, "");
      if (i == 0)
         strcat(CurrentPowerset, PrimaryPowerset);
      else
         strcat(CurrentPowerset, SecondaryPowerset);
      
      if (strcmp(CurrentPowerset, "Beast Mastery") == 0)
      {
         scorelist[0] = SKILL_SCIENCE;
         scorelist[1] = SKILL_PERSUASION;
         jmax = 2;
      }
      else if (strcmp(CurrentPowerset, "Dark Armor") == 0)
      {
         scorelist[0] = SKILL_DODGE;
         scorelist[1] = SKILL_STEALTH;
         jmax = 2;
      }
      else if (strcmp(CurrentPowerset, "Dual Blades") == 0)
      {
         scorelist[0] = SKILL_SWORD;
         jmax = 1;
      }
      else if (strcmp(CurrentPowerset, "Electrical Blast") == 0)
      {
         scorelist[0] = SKILL_POWERS;
         jmax = 1;
      }
      else if (strcmp(CurrentPowerset, "Fire Manipulation") == 0)
      {
         scorelist[0] = SKILL_HEAVYWEAPONS;
         scorelist[0] = SKILL_POWERS;
         jmax = 2;
      }
      else if (strcmp(CurrentPowerset, "Traps") == 0)
      {
         scorelist[0] = SKILL_SECURITY;
         scorelist[1] = SKILL_STREETSENSE;
         jmax = 2;
      }
      else jmax = 0; // invalid powers
      
      for (j = 0; j < jmax; j++)
      {
         if (jmax == 0)
            score = 4 + (2 * (i == 0));
         else
            score = 4 + (2 * (i == 0)) - jmax;
         
         if (skilllist[scorelist[j]] == 0)
            skilllist[scorelist[j]] = score;
         else if (skilllist[scorelist[j]] < (score - 2))
            skilllist[scorelist[j]] = score;
         else if (skilllist[scorelist[j]] < score)
            skilllist[scorelist[j]] = score + 1;
         else if (skilllist[scorelist[j]] == score)
            skilllist[scorelist[j]] = score + 2;
         else if (skilllist[scorelist[j]] <= (score + 2))
            skilllist[scorelist[j]]++;
         else
            skilllist[scorelist[j]] += 2;
      }
   }
   
   if (strstr(Alignment, "Hero"))
   {
      attributelist[ATTRIBUTE_HEART] = 7 + LCSrandom(6);
      attributelist[ATTRIBUTE_WISDOM] = 1;
   }
   if (strstr(Alignment, "Vigilante"))
   {
      attributelist[ATTRIBUTE_HEART] = 5 + LCSrandom(4);
      attributelist[ATTRIBUTE_WISDOM] = 5 + LCSrandom(4);
   }
   if (strstr(Alignment, "Villain"))
   {
      attributelist[ATTRIBUTE_HEART] = 1 + LCSrandom(4);
      attributelist[ATTRIBUTE_WISDOM] = 7 + LCSrandom(6);
   }
   if (strstr(Alignment, "Rogue"))
   {
      attributelist[ATTRIBUTE_HEART] = 1 + LCSrandom(8);
      attributelist[ATTRIBUTE_WISDOM] = 1 + LCSrandom(8);
   }
   
   
   
   //Bring skills together!
   for (i = 0; i < SKILLNUM; i++)
   {
      skilllist[i] += typeskills[i];
      MTSetupRequisiteSkill(Subject, i, skilllist[i]);
   }
   for (i = 0; i < ATTNUM; i++)
      MTSetupRequisiteAttribute(Subject, i, attributelist[i]);
   
   return Subject->id;
}


int CreateSignificantOther(Creature *Contact, int maritalstatus, int attractiveness)
{
   int i, j, /*localattribute, localskill,*/ creaturetype;
   Creature *Subject = new Creature;
   char FirstName[100], LastName[100];
   
   switch (Contact->type)
   {
         //Academics block
      case CREATURE_COLLEGESTUDENT:
      case CREATURE_GRADUATESTUDENT:
      default: // have to put this here so creaturetype is defined after the switch statement is over
         
         switch (LCSrandom(14))
      {
         case 0: creaturetype = CREATURE_ATHLETE; break;
         case 1: creaturetype = CREATURE_TEACHER; break;
         case 2: creaturetype = CREATURE_YOGAINSTRUCTOR; break;
         case 3: creaturetype = CREATURE_MUSICIAN; break;
         case 4: creaturetype = CREATURE_COLLEGESTUDENT; break;
          case 5: creaturetype = CREATURE_GRADUATESTUDENT; break;
          case 6: creaturetype = CREATURE_CHEERLEADER; break;
         default: creaturetype = Contact->type; break;
      }
         break;
   }
   
   makecreature(*Subject, creaturetype);
   if (Contact->gender_liberal == GENDER_MALE)
      Subject->gender_conservative = Subject->gender_liberal = GENDER_FEMALE;
   else
      Subject->gender_conservative = Subject->gender_liberal = GENDER_MALE;
   
   if (attractiveness == 1)
      MTMakeCharacterStats(Subject, "", 0, 0, 0, "", 1, "tba", "Consort");
   else
      MTMakeCharacterStats(Subject, "", 0, 0, 0, "", 0, "tbd", "Consort");
   
   
   Subject->align=ALIGN_LIBERAL;
   Subject->age=Contact->age + LCSrandom(Contact->age / 5) - (Contact->age / 10);
   
   Subject->juice += LCSrandom(Contact->juice);
   
   for (i = 0; i < ATTNUM; i++)
      MTSetupRequisiteAttribute(Subject, i, Contact->get_attribute(i, false) - 4);
   
   for (i = 0; i < SKILLNUM; i++)
      MTSetupRequisiteSkill(Subject, i, LCSrandom(Contact->get_skill(i)));
   
   if (Subject->is_armed() == false);
   else if (Subject->get_skill(SKILL_PISTOL) > 0)
   {
      Weapon newweapon(*weapontype[getweapontype("WEAPON_SEMIPISTOL_9MM")]);
      Clip newclip(*cliptype[getcliptype("CLIP_9")], 4);
      Subject->give_weapon(newweapon,NULL);
      Subject->take_clips(newclip, 4);
   }
   else if (Subject->get_skill(SKILL_KNIFE) > 0)
   {
      Weapon newweapon(*weapontype[getweapontype("WEAPON_DAGGER")]);
      Subject->give_weapon(newweapon,NULL);
   }
   
   pool.push_back(Subject);
   Subject->location = Subject->base = Contact->location;
   Subject->hireid=Contact->id;
   Subject->flag|=CREATUREFLAG_LOVESLAVE;
   uniqueCreatures.initialize();
   Subject->namecreature();
   
   //25% chance of having same name as spouse
   if ((maritalstatus == 1) && (LCSrandom(4) > 0))
   {
      //Get the subject's first name
      for (i = 0; i < 100; i++)
      {
         FirstName[i] = Subject->propername[i];
         if (FirstName[i] == ' ')
         {
            FirstName[i + 1] = '\0';
            break;
         }
      }
      
      //Skip the contact's first name
      for (i = 0; i < 100; i++)
      {
         if (Contact->propername[i] == ' ')
         {
            i++;
            break;
         }
      }
      
      //Get the contact's last name
      for (j = 0; i < 100; i++, j++)
      {
         LastName[j] = Contact->propername[i];
         if (Contact->propername[i] == '\0')
            break;
      }
      
      sprintf(Subject->propername, "%s%s", FirstName, LastName);
   }
   
   return Subject->id;
}


Creature *MakeRecruiterCharacter(int isfounder, int sex, int home, Creature* Contact, int type, const char *Weapons, int XP, int Cha, int Con, int Int, int Diplomacy, int Seduction, int Psychology, int followers)
{
   Creature *Subject = new Creature;
   int i;
   
   makecreature(*Subject, type);
   if (sex >= 0)
      Subject->gender_conservative = Subject->gender_liberal = sex;
   Subject->align = Contact->align;
   
   if (home >= 0)
      Subject->location = Subject->base = home;
   if (location[Subject->location]->renting == RENTING_NOCONTROL)
   {
      if (location[Subject->location]->type == SITE_RESIDENTIAL_APARTMENT_UPSCALE)
      {
         location[Subject->location]->renting = 500;
         ledger.add_funds(500, INCOME_DONATIONS);
      }
      if (location[Subject->location]->type == SITE_RESIDENTIAL_APARTMENT)
      {
         location[Subject->location]->renting = 200;
         ledger.add_funds(500, INCOME_DONATIONS);
      }
      if (location[Subject->location]->type == SITE_RESIDENTIAL_TENEMENT)
      {
         location[Subject->location]->renting = 100;
         ledger.add_funds(500, INCOME_DONATIONS);
      }
      else
         location[Subject->location]->renting = RENTING_PERMANENT;
   }
   
   Subject->juice += XP;
   
   if (isfounder == 1)
      Subject->hireid = -1;
   else
   {
      Subject->hireid = Contact->id;
      if (isfounder == -1)
         Subject->flag|=CREATUREFLAG_LOVESLAVE;
   }
   
   if (Diplomacy < 0)
      MTSetupRequisiteSkill(Subject, SKILL_PERSUASION, 1 + LCSrandom(4));
   else if (Diplomacy > 0)
      MTSetupRequisiteSkill(Subject, SKILL_PERSUASION, Diplomacy);
   
   if (Seduction < 0)
      MTSetupRequisiteSkill(Subject, SKILL_SEDUCTION, 1 + LCSrandom(4));
   else if (Seduction > 0)
      MTSetupRequisiteSkill(Subject, SKILL_SEDUCTION, Seduction);
   
   if (Psychology < 0)
      MTSetupRequisiteSkill(Subject, SKILL_PSYCHOLOGY, 1 + LCSrandom(4));
   else if (Psychology > 0)
      MTSetupRequisiteSkill(Subject, SKILL_PSYCHOLOGY, Psychology);
   
   if (Cha < 0)
      MTSetupRequisiteAttribute(Subject, ATTRIBUTE_CHARISMA, 1 + LCSrandom(6));
   else if (Cha > 0)
      MTSetupRequisiteAttribute(Subject, ATTRIBUTE_CHARISMA, Cha);
   
   if (Con < 0)
      MTSetupRequisiteAttribute(Subject, ATTRIBUTE_HEALTH, 1 + LCSrandom(6));
   else if (Con > 0)
      MTSetupRequisiteAttribute(Subject, ATTRIBUTE_HEALTH, Con);
   
   if (Int < 0)
      MTSetupRequisiteAttribute(Subject, ATTRIBUTE_INTELLIGENCE, 1 + LCSrandom(6));
   else if (Int > 0)
      MTSetupRequisiteAttribute(Subject, ATTRIBUTE_INTELLIGENCE, Int);
   
   if (strstr(Weapons, "Pistol"))
   {
      for (i = 0; (i * i) < Subject->juice; i++);
      
      MTSetupRequisiteSkill(Subject, SKILL_PISTOL, i);
      MTSetupRequisiteSkill(Subject, SKILL_TEACHING, i / 2);
      ledger.add_funds(i * 100, INCOME_DONATIONS); //For combat training
      
      if (Subject->is_armed() == 0)
      {
         Weapon newweapon(*weapontype[getweapontype("WEAPON_SEMIPISTOL_9MM")]);
         Clip newclip(*cliptype[getcliptype("CLIP_9")], 4);
      }
   }
   else if (strstr(Weapons, ""));
   else
   {
      addstr("MakeRecruiterCharacter: weapon ");
      addstr(Weapons);
      addstr(" not recognized");
      getch();
      exit(1);
   }
   
   for (i = 0; i < followers; i++)
   {
      MakeRecruiterCharacter(0, sex, home, Subject, type, Weapons, LCSrandom(XP), (Cha > 0) * -1, (Con > 0) * -1, (Int > 0) * -1, (Diplomacy > 0) * -1, (Seduction > 0) * -1, (Psychology > 0) * -1, 0);
      Subject->juice += LCSrandom(i * 25);
      Subject->juice = MIN(1000, Subject->juice);
   }
   
   Subject->namecreature();
   pool.push_back(Subject);
   
   return Subject;
}


int MTMakeCharacterStats(Creature *Subject, const char *Groups, int spouseattractiveness, int skill, int grace, const char *Weapons, int attractiveness, const char *BodyType, const char *CharacterType)
{
   int skilllist[SKILLNUM], typeskills[SKILLNUM], attributelist[ATTNUM];
   int i, minjuice, randomjuice, juicestat;
   
   for (i = 0; i < SKILLNUM; i++)
   {
      skilllist[i] = 0;
      typeskills[i] = 0;
   }
   for (i = 0; i < ATTNUM; i++)
      attributelist[i] = 0;
   
   //Skills (note the non-stacking nature)
   if (strchr(Groups, 'B'))
   {
      skilllist[SKILL_TEACHING] = skill;
      skilllist[SKILL_RELIGION] = skill;
   }
   if (strchr(Groups, 'C'))
   {
      skilllist[SKILL_BUSINESS] = skill;
      skilllist[SKILL_SECURITY] = skill;
   }
   if (strchr(Groups, 'D'))
   {
      skilllist[SKILL_DISGUISE] = skill;
      skilllist[SKILL_RELIGION] = skill;
   }
   if (strchr(Groups, 'E'))
   {
      skilllist[SKILL_ART] = skill;
      skilllist[SKILL_WRITING] = skill;
   }
   if (strchr(Groups, 'H'))
   {
      skilllist[SKILL_SCIENCE] = skill;
      skilllist[SKILL_TEACHING] = skill;
   }
   if (strchr(Groups, 'M'))
   {
      skilllist[SKILL_SECURITY] = skill;
      skilllist[SKILL_STREETSENSE] = skill;
   }
   if (strchr(Groups, 'P'))
   {
      skilllist[SKILL_DRIVING] = skill;
      skilllist[SKILL_LAW] = skill;
   }
   if (strchr(Groups, 'R'))
   {
      skilllist[SKILL_DISGUISE] = skill;
      skilllist[SKILL_STEALTH] = skill;
   }
   if (strchr(Groups, 'T'))
   {
      skilllist[SKILL_COMPUTERS] = skill;
      skilllist[SKILL_PSYCHOLOGY] = skill;
   }
   if (strchr(Groups, 'V'))
   {
      skilllist[SKILL_STEALTH] = skill;
      skilllist[SKILL_STREETSENSE] = skill;
   }
   if (strchr(Groups, 'x'))
   {
      skilllist[SKILL_DRIVING] = skill;
      skilllist[SKILL_FIRSTAID] = skill;
   }
   
   //Combat skill
   skilllist[SKILL_DODGE] = skill;
   skilllist[SKILL_FIRSTAID] = skill / 2;
   
   //Mates
   skilllist[SKILL_SEDUCTION] += spouseattractiveness; //Creation of spouse goes in main function.
   
   //Weapons
   if (strchr(Weapons, 'L'))
      skilllist[SKILL_HEAVYWEAPONS] = skill;
   if (strchr(Weapons, 'M'))
   {
      skilllist[SKILL_HEAVYWEAPONS] = skill;
      skilllist[SKILL_SWORD] = skill;
   }
   if (strchr(Weapons, 'B'))
      skilllist[SKILL_SMG] = skill;
   if (strchr(Weapons, 'E'))
      skilllist[SKILL_THROWING] = skill;
   if (strchr(Weapons, 'U'))
      skilllist[SKILL_SMG] = skill;
   if (strchr(Weapons, 'R'))
      skilllist[SKILL_RIFLE] = skill;
   if (strchr(Weapons, 'P'))
      skilllist[SKILL_PISTOL] = skill;
   if (strchr(Weapons, 'S'))
      skilllist[SKILL_SHOTGUN] = skill;
   if (strchr(Weapons, 'A'))
   {
      skilllist[SKILL_RIFLE] = skill;
      skilllist[SKILL_SWORD] = skill;
   }
   if (strchr(Weapons, 'W'))
   {
      skilllist[SKILL_AXE] = skill;
      skilllist[SKILL_SWORD] = skill;
   }
   if (strchr(Weapons, 'C'))
      skilllist[SKILL_CLUB] = skill;
   if (strchr(Weapons, 'F'))
   {
      skilllist[SKILL_HANDTOHAND] = skill;
      skilllist[SKILL_FIRSTAID] = skill;
   }
   if (strchr(Weapons, 'K'))
      skilllist[SKILL_KNIFE] = skill;
   
   //Personal attractiveness
   skilllist[SKILL_SEDUCTION] = MAX(0, skilllist[SKILL_SEDUCTION] + attractiveness);
   
   //Body type
   if (strchr(BodyType, 'A'))
   {
      if (skill > 1)
         skilllist[SKILL_DODGE]++;
      if (skill > 0)
         skilllist[SKILL_HANDTOHAND]++;
      if (skill > 2)
         skilllist[SKILL_STEALTH]++;
   }
   if (strchr(BodyType, 'C'))
      skilllist[SKILL_SEDUCTION]++;
   if (strchr(BodyType, 'M'))
   {
      if (skill > 0)
         skilllist[SKILL_CLUB]++;
      if (skill > 1)
         skilllist[SKILL_HANDTOHAND]++;
   }
   if (strchr(BodyType, 'N') && (skill > 1))
      skilllist[SKILL_PERSUASION]++;
   if (strchr(BodyType, 'O') && (skill > 1))
      skilllist[SKILL_BUSINESS] += 1 + (attractiveness > -1);
   if (strchr(BodyType, 'S') && (skill > 1))
      skilllist[SKILL_STEALTH]++;
   if (strchr(BodyType, 'T'))
   {
      if (Subject->gender_conservative == GENDER_MALE)
         skilllist[SKILL_TAILORING]++;
      else if (Subject->gender_conservative == GENDER_FEMALE)
         skilllist[SKILL_TEACHING]++;
   }
   if (strstr(BodyType, "tba"))
      skilllist[SKILL_SEDUCTION]++;
   
   //Character type
   //Multiple types don't stack, hence the extra typeskills[] list.
   if (strstr(CharacterType, "PC"))
   {
      typeskills[SKILL_PERSUASION] = 1;
      typeskills[SKILL_SEDUCTION] = 1;
      typeskills[SKILL_TEACHING] = 2;
   }
   if (strstr(CharacterType, "Adversary"))
   {
      typeskills[SKILL_PERSUASION] = MAX(typeskills[SKILL_PERSUASION], 1);
      typeskills[SKILL_SECURITY] = MAX(typeskills[SKILL_SECURITY], 1);
      typeskills[SKILL_SEDUCTION] = MAX(typeskills[SKILL_SEDUCTION], 1);
      typeskills[SKILL_TEACHING] = MAX(typeskills[SKILL_TEACHING], 1);
   }
   if (strstr(CharacterType, "Consort"))
   {
      typeskills[SKILL_FIRSTAID] = MAX(typeskills[SKILL_FIRSTAID], 1);
      typeskills[SKILL_TAILORING] = MAX(typeskills[SKILL_TAILORING], 1);
      typeskills[SKILL_SEDUCTION] = max(typeskills[SKILL_SEDUCTION], 1 + attractiveness);
   }
   if (strstr(CharacterType, "Dream"))
   {
      typeskills[SKILL_SEDUCTION] = MAX(typeskills[SKILL_SEDUCTION], 2);
      if (skilllist[SKILL_AXE])
         typeskills[SKILL_AXE] = MAX(typeskills[SKILL_AXE], 1);
      if (skilllist[SKILL_CLUB])
         typeskills[SKILL_CLUB] = MAX(typeskills[SKILL_CLUB], 1);
      if (skilllist[SKILL_HEAVYWEAPONS])
         typeskills[SKILL_HEAVYWEAPONS] = MAX(typeskills[SKILL_HEAVYWEAPONS], 1);
      if (skilllist[SKILL_KNIFE])
         typeskills[SKILL_KNIFE] = MAX(typeskills[SKILL_KNIFE], 1);
      if (skilllist[SKILL_HANDTOHAND])
         typeskills[SKILL_HANDTOHAND] = MAX(typeskills[SKILL_HANDTOHAND], 1);
      if (skilllist[SKILL_PISTOL])
         typeskills[SKILL_PISTOL] = MAX(typeskills[SKILL_PISTOL], 1);
      if (skilllist[SKILL_RIFLE])
         typeskills[SKILL_RIFLE] = MAX(typeskills[SKILL_RIFLE], 1);
      if (skilllist[SKILL_SHOTGUN])
         typeskills[SKILL_SHOTGUN] = MAX(typeskills[SKILL_SHOTGUN], 1);
      if (skilllist[SKILL_SMG])
         typeskills[SKILL_SMG] = MAX(typeskills[SKILL_SMG], 1);
      if (skilllist[SKILL_SWORD])
         typeskills[SKILL_SWORD] = MAX(typeskills[SKILL_SWORD], 1);
      if (skilllist[SKILL_THROWING])
         typeskills[SKILL_THROWING] = MAX(typeskills[SKILL_THROWING], 1);
   }
   if (strstr(CharacterType, "Fan"))
   {
      typeskills[SKILL_DISGUISE] = MAX(typeskills[SKILL_DISGUISE], 1);
      typeskills[SKILL_WRITING] = MAX(typeskills[SKILL_WRITING], 1);
   }
   if (strstr(CharacterType, "Friend"))
   {
      typeskills[SKILL_PERSUASION] = MAX(typeskills[SKILL_PERSUASION], 1);
      typeskills[SKILL_PSYCHOLOGY] = MAX(typeskills[SKILL_PSYCHOLOGY], 1);
   }
   if (strstr(CharacterType, "Guard") || strstr(CharacterType, "Security"))
   {
      typeskills[SKILL_COMPUTERS] = MAX(typeskills[SKILL_COMPUTERS], 1);
      typeskills[SKILL_PISTOL] = MAX(typeskills[SKILL_PISTOL], 1);
      typeskills[SKILL_SECURITY] = MAX(typeskills[SKILL_SECURITY], 1);
   }
   if (strstr(CharacterType, "Hitman"))
   {
      typeskills[SKILL_STEALTH] = MAX(typeskills[SKILL_STEALTH], 1);
      typeskills[SKILL_SECURITY] = MAX(typeskills[SKILL_SECURITY], 1);
   }
   if (strstr(CharacterType, "Lust"))
      typeskills[SKILL_SEDUCTION] = MAX(typeskills[SKILL_SEDUCTION], 1);
   if (strstr(CharacterType, "Neighbor"))
   {
      typeskills[SKILL_SECURITY] = MAX(typeskills[SKILL_SECURITY], 1);
      typeskills[SKILL_STREETSENSE] = MAX(typeskills[SKILL_STREETSENSE], 1);
   }
   if (strstr(CharacterType, "Play"))
   {
      typeskills[SKILL_COMPUTERS] = MAX(typeskills[SKILL_COMPUTERS], 1);
      typeskills[SKILL_STEALTH] = MAX(typeskills[SKILL_STEALTH], 1);
   }
   //Minions, lieutenants, and bosses will be input with having assumed factions.
   //Attractiveness for affairs is given as a +1 to spouseattractiveness.
   if (strstr(CharacterType, "WAffair"))
   {
      typeskills[SKILL_BUSINESS] = MAX(typeskills[SKILL_BUSINESS], 1);
      typeskills[SKILL_SEDUCTION] = MAX(typeskills[SKILL_SEDUCTION], 1 + spouseattractiveness);
   }
   if (strstr(CharacterType, "HAffair"))
   {
      typeskills[SKILL_STREETSENSE] = MAX(typeskills[SKILL_STREETSENSE], 1);
      typeskills[SKILL_SEDUCTION] = MAX(typeskills[SKILL_SEDUCTION], 1 + spouseattractiveness);
   }
   if (strstr(CharacterType, "RAffair"))
   {
      typeskills[SKILL_ART] = MAX(typeskills[SKILL_ART], 1);
      typeskills[SKILL_SEDUCTION] = MAX(typeskills[SKILL_SEDUCTION], 1 + spouseattractiveness);
   }
   if (strstr(CharacterType, "DAffair"))
   {
      typeskills[SKILL_RELIGION] = MAX(typeskills[SKILL_RELIGION], 1);
      typeskills[SKILL_SEDUCTION] = MAX(typeskills[SKILL_SEDUCTION], 1 + spouseattractiveness);
   }
   if (strstr(CharacterType, "VAffair"))
   {
      typeskills[SKILL_PERSUASION] = MAX(typeskills[SKILL_PERSUASION], 1);
      typeskills[SKILL_SEDUCTION] = MAX(typeskills[SKILL_SEDUCTION], 1 + spouseattractiveness);
   }
   if (strstr(CharacterType, "NAffair"))
   {
      typeskills[SKILL_DISGUISE] = MAX(typeskills[SKILL_DISGUISE], 1);
      typeskills[SKILL_SEDUCTION] = MAX(typeskills[SKILL_SEDUCTION], 1 + spouseattractiveness);
   }
   if (strstr(CharacterType, "TAffair"))
   {
      typeskills[SKILL_SEDUCTION] = MAX(typeskills[SKILL_SEDUCTION], 1 + spouseattractiveness);
      if (skilllist[SKILL_AXE])
         typeskills[SKILL_AXE] = MAX(typeskills[SKILL_AXE], 1);
      if (skilllist[SKILL_CLUB])
         typeskills[SKILL_CLUB] = MAX(typeskills[SKILL_CLUB], 1);
      if (skilllist[SKILL_KNIFE])
         typeskills[SKILL_KNIFE] = MAX(typeskills[SKILL_KNIFE], 1);
      if (skilllist[SKILL_HANDTOHAND])
         typeskills[SKILL_HANDTOHAND] = MAX(typeskills[SKILL_HANDTOHAND], 1);
      if (skilllist[SKILL_PISTOL])
         typeskills[SKILL_PISTOL] = MAX(typeskills[SKILL_PISTOL], 1);
      if (skilllist[SKILL_RIFLE])
         typeskills[SKILL_RIFLE] = MAX(typeskills[SKILL_RIFLE], 1);
      if (skilllist[SKILL_SHOTGUN])
         typeskills[SKILL_SHOTGUN] = MAX(typeskills[SKILL_SHOTGUN], 1);
      if (skilllist[SKILL_SWORD])
         typeskills[SKILL_SWORD] = MAX(typeskills[SKILL_SWORD], 1);
   }
   if (strstr(CharacterType, "MAffair"))
   {
      typeskills[SKILL_SEDUCTION] = MAX(typeskills[SKILL_SEDUCTION], 1 + spouseattractiveness);
      if (skilllist[SKILL_HEAVYWEAPONS])
         typeskills[SKILL_HEAVYWEAPONS] = MAX(typeskills[SKILL_HEAVYWEAPONS], 1);
      if (skilllist[SKILL_KNIFE])
         typeskills[SKILL_KNIFE] = MAX(typeskills[SKILL_KNIFE], 1);
      if (skilllist[SKILL_HANDTOHAND])
         typeskills[SKILL_HANDTOHAND] = MAX(typeskills[SKILL_HANDTOHAND], 1);
      if (skilllist[SKILL_PISTOL])
         typeskills[SKILL_PISTOL] = MAX(typeskills[SKILL_PISTOL], 1);
      if (skilllist[SKILL_RIFLE])
         typeskills[SKILL_RIFLE] = MAX(typeskills[SKILL_RIFLE], 1);
      if (skilllist[SKILL_SHOTGUN])
         typeskills[SKILL_SHOTGUN] = MAX(typeskills[SKILL_SHOTGUN], 1);
      if (skilllist[SKILL_SMG])
         typeskills[SKILL_SMG] = MAX(typeskills[SKILL_SMG], 1);
      if (skilllist[SKILL_THROWING])
         typeskills[SKILL_THROWING] = MAX(typeskills[SKILL_THROWING], 1);
   }
   if (strstr(CharacterType, "OAffair"))
      typeskills[SKILL_SEDUCTION] = MAX(typeskills[SKILL_SEDUCTION], 2 + spouseattractiveness);
   
   
   //Attributes - Health
   attributelist[ATTRIBUTE_HEALTH] = 4 + attractiveness;
   if (strchr(BodyType, 'A'))
      attributelist[ATTRIBUTE_HEALTH] += 2;
   if (strchr(BodyType, 'M'))
      attributelist[ATTRIBUTE_HEALTH] += 2;
   if (strchr(BodyType, 'C'))
      attributelist[ATTRIBUTE_HEALTH] += 1 + (strchr(BodyType, 'A') != 0);
   if (strchr(BodyType, 'T'))
      attributelist[ATTRIBUTE_HEALTH]++;
   if (strchr(BodyType, 'S'))
      attributelist[ATTRIBUTE_HEALTH]--;
   if (strchr(BodyType, 'O') && (strpbrk(BodyType, "CM") == 0))
      attributelist[ATTRIBUTE_HEALTH] -= 2;
   
   //Strength
   attributelist[ATTRIBUTE_STRENGTH] = 4;
   if (strchr(BodyType, 'S'))
      attributelist[ATTRIBUTE_STRENGTH]--;
   if (Subject->gender_conservative == GENDER_MALE)
      attributelist[ATTRIBUTE_STRENGTH] += attractiveness;
   if (strchr(BodyType, 'A'))
      attributelist[ATTRIBUTE_STRENGTH]++;
   if (strchr(BodyType, 'T'))
      attributelist[ATTRIBUTE_STRENGTH] += 1 + (skill > 1);
   if (strchr(BodyType, 'M'))
      attributelist[ATTRIBUTE_STRENGTH] += 2;
   
   //Agility
   attributelist[ATTRIBUTE_AGILITY] = 3;
   if (strchr(BodyType, 'O'))
      attributelist[ATTRIBUTE_AGILITY] -= 2;
   if (strchr(BodyType, 'S'))
      attributelist[ATTRIBUTE_AGILITY] += 2;
   if (Subject->gender_conservative == GENDER_FEMALE)
      attributelist[ATTRIBUTE_AGILITY] += attractiveness;
   if (strchr(BodyType, 'A'))
      attributelist[ATTRIBUTE_AGILITY] += 2;
   if (strchr(BodyType, 'C'))
      attributelist[ATTRIBUTE_AGILITY] += (skill > 1);
   
   //Intelligence
   attributelist[ATTRIBUTE_INTELLIGENCE] = 1 + skill + strlen(Groups);
   if (strstr(CharacterType, "PC"))
      attributelist[ATTRIBUTE_INTELLIGENCE]++;
   if (strstr(CharacterType, "Power"))
      attributelist[ATTRIBUTE_INTELLIGENCE]++;
   
   //Charisma
   attributelist[ATTRIBUTE_CHARISMA] = 4 + (2 * attractiveness);
   if (strchr(BodyType, 'C') && (Subject->gender_conservative == GENDER_FEMALE))
      attributelist[ATTRIBUTE_CHARISMA] += 2;
   else if (strchr(BodyType, 'T') && (Subject->gender_conservative == GENDER_MALE))
      attributelist[ATTRIBUTE_CHARISMA]++;
   if (strchr(BodyType, 'O'))
      attributelist[ATTRIBUTE_CHARISMA]--;
   if (strstr(CharacterType, "Power"))
      attributelist[ATTRIBUTE_CHARISMA]++;
   
   //Heart
   attributelist[ATTRIBUTE_HEART] = 5 + grace + (2 * (strchr(Groups, 'E') != 0)) - strlen(Groups);
   
   //Juice
   for (i = 0; i < 2; i++)
   {
      if (i == 0)
         juicestat = grace;
      else
         juicestat = skill;
      
      if (juicestat == 0) //Blah person
      {
         minjuice = -50;
         randomjuice = 0;
      }
      else if (juicestat == 1) //Unskilled
      {
         minjuice = 0;
         randomjuice = 10;
      }
      else if (juicestat == 2) //Skilled
      {
         minjuice = 10;
         randomjuice = 50;
      }
      else if (juicestat == 3) //Professional
      {
         minjuice = 50;
         randomjuice = 100;
      }
      else if (juicestat == 4) //Elite
      {
         minjuice = 100;
         randomjuice = 200;
      }
      else //5; Superheroic
      {
         minjuice = 200;
         randomjuice = 500;
      }
      
      juicestat = Subject->juice + LCSrandom(randomjuice);
      
      Subject->juice = MAX(minjuice, juicestat);
   }
   
   
   //Bring skills together!
   for (i = 0; i < SKILLNUM; i++)
   {
      skilllist[i] += typeskills[i];
      MTSetupRequisiteSkill(Subject, i, skilllist[i]);
   }
   for (i = 0; i < ATTNUM; i++)
      MTSetupRequisiteAttribute(Subject, i, attributelist[i]);
   
   return Subject->id;
}


int MTSetupRequisiteSkill(Creature *Subject, int skillid, int forcedvalue)
{
   int oldvalue, newvalue, attributenum;
   
   if (forcedvalue == 0)
      return -1;
   
   oldvalue = Subject->get_skill(skillid);
   if (oldvalue > (2 + forcedvalue))
      newvalue = oldvalue;
   else if (oldvalue > forcedvalue)
      newvalue = oldvalue + 1;
   else if (oldvalue == forcedvalue)
      newvalue = oldvalue + 2;
   else if ((oldvalue + 2) >= forcedvalue)
      newvalue = forcedvalue + 1;
   else
      newvalue = forcedvalue;
   
   //I hate object-oriented code...
   switch(skillid)
   {
      case SKILL_MAGIC:
      case SKILL_POWERS:
      case SKILL_BATTLESUIT:
         addstr("MTSetupRequisiteSkill: skill not coded");
         getch();
         exit(1);
         break;
      case SKILL_CLUB:
      case SKILL_AXE:
      case SKILL_HEAVYWEAPONS:
         attributenum = ATTRIBUTE_STRENGTH;
         break;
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
         break;
      case SKILL_DISGUISE:
      case SKILL_SEDUCTION:
      case SKILL_PERSUASION:
         attributenum = ATTRIBUTE_CHARISMA;
         break;
      case SKILL_ART:
      case SKILL_MUSIC:
         attributenum = ATTRIBUTE_HEART;
         break;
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
   
   MTSetupRequisiteAttribute(Subject, attributenum, forcedvalue);
   
   Subject->set_skill(skillid, newvalue);
   
   return Subject->id;
}


int MTSetupRequisiteAttribute(Creature *Subject, int attributenum, int forcedvalue)
{
   int oldvalue, newvalue;
   
   if (forcedvalue == 0)
      return -1;
   
   oldvalue = Subject->get_attribute(attributenum, false);
   if (oldvalue > (2 + forcedvalue))
      newvalue = oldvalue;
   else if (oldvalue > forcedvalue)
      newvalue = oldvalue + 1;
   else if (oldvalue == forcedvalue)
      newvalue = oldvalue + 2;
   else if ((oldvalue + 2) >= forcedvalue)
      newvalue = forcedvalue + 1;
   else
      newvalue = forcedvalue;
   
   Subject->set_attribute(attributenum, newvalue);
   
   return Subject->id;
}




void SeekRecruitSpouse(Creature &Recruit, int issleeper, int y)
{
   int spousechance, samelastnamechance, socialrank, wantedrank, currenttype, i;
   int issuper, iscriminal, isccs, isterravitae, isgay, randomint, matejob;
   int professionarray[CREATURENUM];
   char *LastName;
   enum societalstratum
   {
      Rank_destitute,
      Rank_bluecoller,
      Rank_academic,
      Rank_military,
      Rank_professional,
      Rank_respected,
      Rank_rich,
      Ranknum
   };
   Creature *Spouse;
   
   
   //Step 0: housekeeping
   for (i = 0; i < CREATURENUM; i++)
      professionarray[i] = 0;
   
   
   //Step 1: get the social rank of the recruit
   currenttype = Recruit.type;
   
   switch (currenttype)
   {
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
         break;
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
         break;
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
         break;
//      case CREATURE_TANK:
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
         break;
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
         break;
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
         break;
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
         break;
      case CREATURE_GENETIC:
      case CREATURE_GUARDDOG:
       case CREATURE_NUN:
         return;
      case CREATURE_AMERINDIAN_CITIZEN:
         switch (law[LAW_AMERINDIANS])
      {
         case -2: socialrank = Rank_destitute; break;
         case -1: socialrank = Rank_destitute; break;
         case 0: socialrank = Rank_bluecoller; break;
         case 1: socialrank = Rank_professional; break;
         case 2: socialrank = Rank_respected; break;
      }
         break;
      default:
      {
         fprintf(stderr, "SeekRecruitSpouse: uncoded creature type\n");
         getch();
         return;
      }
   }
   
   
   if (socialrank < 0) //Shouldn't be able to get here, but if we do...
      return;
   
   
   
   //Step 2: crime, superhumanity, and the CCS
   switch (currenttype)
   {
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
      case CREATURE_BIKER: //All bikers are Hell's Angels :-P
         iscriminal = 1;
         issuper = 0;
         isccs = 0;
         isterravitae = 0;
         break;
      case CREATURE_MUTANT:
      case CREATURE_POWERSOLDIER:
      case CREATURE_SUPERHERO:
         iscriminal = 0;
         issuper = 1;
         isccs = 0;
         isterravitae = ((currenttype == CREATURE_SUPERHERO) && (Recruit.align >= 0));
         break;
      case CREATURE_SUPERCRIMINAL:
         iscriminal = 1;
         issuper = 1;
         isccs = 0;
         isterravitae = 0;
         break;
      case CREATURE_CCS_VIGILANTE:
      case CREATURE_CCS_MOLOTOV:
      case CREATURE_CCS_SNIPER:
      case CREATURE_HARDENED_VETERAN:
      case CREATURE_CCS_ARCHCONSERVATIVE:
         iscriminal = 0;
         issuper = 0;
         isccs = 1;
         isterravitae = 0;
         break;
      case CREATURE_SUPERMINION:
      case CREATURE_SUPERVILLAIN:
         iscriminal = 1;
         issuper = 1;
         isccs = 1;
         isterravitae = 0;
         break;
      case CREATURE_AMERINDIAN_SHAMAN:
      case CREATURE_TERRAVITAE_STUDENT:
      case CREATURE_TERRAVITAE_AGENT:
         iscriminal = 0;
         issuper = 0;
         isccs = 0;
         isterravitae = 1;
         break;
      case CREATURE_TERRAVITAE_SPOUSE:
      case CREATURE_TERRAVITAE_LEADER:
         iscriminal = 0;
         issuper = 0;
         isccs = 0;
         isterravitae = 2;
         break;
      default:
         iscriminal = 0;
         issuper = 0;
         isccs = 0;
         isterravitae = 0;
         break;
   }
   
   
   //Step 3: Get marriage chance
   switch (socialrank)
   {
         //Chance of being married (and having a spouse whom you agree with politically) depends chiefly on your professional level
      case Rank_destitute: spousechance = 250; break;
      case Rank_bluecoller: spousechance = 600; break;
      case Rank_academic: spousechance = 500; break;
      case Rank_military: spousechance = 400; break;
      case Rank_professional: spousechance = 700; break;
      case Rank_respected: spousechance = 800; break;
      case Rank_rich: spousechance = 750; break;
      default: spousechance = 0; break;
   }
   
   switch (Recruit.align)
   {
         //Liberals less likely to be married than conservatives
      case ALIGN_LIBERAL: spousechance -= spousechance / 4; break;
      case ALIGN_MODERATE: spousechance -= spousechance / 8; break;
      default: break;
   }
   //32 is the peak marriage age (younger and you are more likely to not be married yet - older and you are more likely to be divorced)
   if (Recruit.age > 32)
      spousechance = (spousechance * (50 - (Recruit.age - 32))) / 50;
   else
      spousechance = (spousechance * (50 - (2 * (32 - Recruit.age)))) / 50;
   if (isterravitae == 1)
      spousechance *= 2;
   else if (isterravitae == 2)
      spousechance = 10000; //Ten thousand - certain to have a spouse even with everything else! (Terra Vitae spouses are, well, spouses)
   //If the recruit is a loveslave, it is less likely that the recruit will bring xyr spouse into the LCS.
   else if ((currenttype == CREATURE_GROOM) || (currenttype == CREATURE_BRIDE))
      spousechance *= 2;
   if (Recruit.flag & CREATUREFLAG_LOVESLAVE)
   {
      switch (Recruit.align)
      {
            //Unless the recruit is liberal, that is!
         case ALIGN_LIBERAL: spousechance /= 2; break;
         case ALIGN_MODERATE: spousechance = ((spousechance * 3) / 8); break;
         case ALIGN_CONSERVATIVE: spousechance /= 4; break;
         default: break;
      }
   }
   
   //Step 4: Homosexuality: 20% chance of being gay (this is twice as high as the official "percentage"!)
   if (LCSrandom(5) == 0)
      isgay = 1;
   else
      isgay = 0;
   if (isgay && (law[LAW_GAY] < 1) && (isterravitae != 2)) //Gay marriage not legal (Terra Vitae spouses will marry if gay even if gay marriage illegal)
      return; //cannot be married
   
   
   //Step 5: the deciding moment!
   if (LCSrandom(1000) < spousechance)
   {
      //The recruit is married!
      Spouse = new Creature;
      
      for (;;) //Loop through until we have an acceptable spouse
      {
         //Step 5.1: determine the social rank of the spouse
         wantedrank = socialrank;
         while (LCSrandom(4) == 0)
         {
            if ((LCSrandom(5) < 2) && (wantedrank < (Ranknum - 1)))
               wantedrank++;
            else if (wantedrank > 0)
               wantedrank--;
         }
         
         //Step 5.2: populate the array of different classes.
         switch (wantedrank)
         {
            case Rank_destitute:
               professionarray[CREATURE_WORKER_SWEATSHOP] = 2;
               professionarray[CREATURE_WORKER_FACTORY_CHILD] = 1;
               professionarray[CREATURE_TEENAGER] = 5;
               professionarray[CREATURE_PRISONER] = 4;
               professionarray[CREATURE_HSDROPOUT] = 3;
               professionarray[CREATURE_BUM] = 7;
               professionarray[CREATURE_GANGMEMBER] = 2 + (iscriminal * 4);
               professionarray[CREATURE_CRACKHEAD] = 2 + (iscriminal * 4);
               professionarray[CREATURE_PROSTITUTE] = 1 + (iscriminal * 2);
               break;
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
               professionarray[CREATURE_DEATHSQUAD] = 2 * ((law[LAW_POLICEBEHAVIOR] == -2) && (law[LAW_DEATHPENALTY] == -2));
               professionarray[CREATURE_FIREFIGHTER] = 3;
               professionarray[CREATURE_GANGUNIT] = 2 * (law[LAW_POLICEBEHAVIOR] < 0);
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
               professionarray[CREATURE_BIKER] = 4 + iscriminal;
               professionarray[CREATURE_TRUCKER] = 4;
               professionarray[CREATURE_TAXIDRIVER] = 4;
               professionarray[CREATURE_MUTANT] = (2 * issuper) + ((law[LAW_NUCLEARPOWER] == -2 && law[LAW_POLLUTION] == -2) && (LAW_POLLUTION != 2)) + ((law[LAW_POLLUTION] == -2) && (law[LAW_NUCLEARPOWER] == -2));
               professionarray[CREATURE_BANK_TELLER] = 4;
               professionarray[CREATURE_AMERINDIAN_POLICE] = 2;
               professionarray[CREATURE_MAFIA_GOON] = 2 + (6 * iscriminal);
               professionarray[CREATURE_SUPERMINION] = 20 * iscriminal * issuper;
               professionarray[CREATURE_BAKER] = 2;
               professionarray[CREATURE_BARISTA] = 4;
               break;
            case Rank_academic:
               professionarray[CREATURE_COLLEGESTUDENT] = 20;
               professionarray[CREATURE_GRADUATESTUDENT] = 5;
               professionarray[CREATURE_TEACHER] = 5;
               professionarray[CREATURE_HIPPIE] = 7;
               professionarray[CREATURE_YOGAINSTRUCTOR] = 4;
               professionarray[CREATURE_MARTIALARTIST] = 3;
               professionarray[CREATURE_ATHLETE] = 2;
               professionarray[CREATURE_AMERINDIAN_SHAMAN] = (law[LAW_AMERINDIANS] > 0);
               professionarray[CREATURE_TERRAVITAE_STUDENT] = terra_vitae_health / 2;
               break;
            case Rank_military:
               //Military we have to check if it steps up or down first
               if (LCSrandom(2) == 0)
               {
                  if (socialrank < wantedrank)
                  {
                     wantedrank -= 1;
                     continue;
                  }
                  else if (socialrank > wantedrank)
                  {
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
               professionarray[CREATURE_POWERSOLDIER] = (law[LAW_NUCLEARPOWER] == -2) + (law[LAW_MILITARY] == -2);
               break;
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
               break;
            case Rank_respected:
               professionarray[CREATURE_SCIENTIST_EMINENT] = 1;
               professionarray[CREATURE_CORPORATE_MANAGER] = 8;
               professionarray[CREATURE_JUDGE_LIBERAL] = 1;
               professionarray[CREATURE_JUDGE_CONSERVATIVE] = 1;
               professionarray[CREATURE_AGENT] = 1 + isccs + (2 * issuper);
               professionarray[CREATURE_LAWYER] = 4;
               professionarray[CREATURE_MUSICIAN] = 1;
               professionarray[CREATURE_MATHEMATICIAN] = 1;
               professionarray[CREATURE_CHEF] = 1;
               professionarray[CREATURE_EDUCATOR] = 2 * (law[LAW_PRISONS] == -2);
               professionarray[CREATURE_VETERAN] = 2;
               professionarray[CREATURE_JOURNALIST] = 1;
               professionarray[CREATURE_DOCTOR] = 4;
               professionarray[CREATURE_SECRET_SERVICE] = 1;
               professionarray[CREATURE_MAFIA_HITMAN] = 4 * iscriminal;
               professionarray[CREATURE_MAFIA_LADY] = 4 * iscriminal;
                 professionarray[CREATURE_MAFIA_YOYIMBO] = 2 * iscriminal;
                 professionarray[CREATURE_SUPERHERO] = 10 * issuper;
                 professionarray[CREATURE_SUPERCRIMINAL] = (2 * issuper) + (20 * issuper * iscriminal);
               professionarray[CREATURE_TERRAVITAE_AGENT] = 1 + (2 * isterravitae) + (8 * issuper * isterravitae);
               professionarray[CREATURE_TERRAVITAE_SPOUSE] = 10 * (isterravitae == 1);
               break;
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
               professionarray[CREATURE_MAFIA_DON] = 1 + (iscriminal * 4);
               professionarray[CREATURE_AGENCYASSASSIN] = 1 + (iscriminal * 2) + (issuper * 2);
               professionarray[CREATURE_DIRECTOR] += 2;
               break;
            default:
               break;
         }
         professionarray[CREATURE_AMERINDIAN_CITIZEN] = 4 + (2 * law[LAW_AMERINDIANS]);
         
         //Step 5.3: most likely to be married to your own type.
         if (socialrank == wantedrank)
            professionarray[Recruit.type] += 15;
         //Modifiers for Terra Vitae and spousechance
         if (isterravitae == 1)
            professionarray[CREATURE_TERRAVITAE_SPOUSE] += 8;
         else if (isterravitae == 2)
         {
            professionarray[CREATURE_TERRAVITAE_STUDENT] += 5;
            professionarray[CREATURE_TERRAVITAE_AGENT] += 5;
         }
         
         //Step 5.4: find the spouse's profession
         for (i = 0, randomint = 0; i < CREATURENUM; i++)
            randomint += professionarray[i];
         randomint = LCSrandom(randomint);
         for (i = 0; randomint >= 0; i++)
            randomint -= professionarray[i];
         matejob = i - 1; //Needed because otherwise i will be incremented by one past the desired job at the end
         
         if (Recruit.type == CREATURE_TERRAVITAE_LEADER)
         {
            matejob = CREATURE_TERRAVITAE_AGENT; //TV leader will always marry TV agent
            isgay = 0; //TV leader is also heterosexual
         }
         
         //Step 5.5: make the mate
         makecreature(*Spouse, matejob);
         
         //Step 5.6: is the mate appropriate?
         //Step 5.6.1: Gender and sexual orientation
         if (isgay)
         {
            if (Spouse->gender_liberal != Recruit.gender_liberal)
               //10% chance of forcing it to be right
            {
               if (LCSrandom(10))
                  continue;
               else
               {
                  Spouse->gender_liberal = Recruit.gender_liberal;
                  Spouse->gender_conservative = Recruit.gender_conservative;
               }
            }
         }
         else
         {
            if (Spouse->gender_liberal == Recruit.gender_liberal)
               //10% chance of forcing it to be right
            {
               if (LCSrandom(10))
                  continue;
               else if (Recruit.gender_liberal == GENDER_MALE)
                  Spouse->gender_liberal = Spouse->gender_conservative = GENDER_FEMALE;
               else
                  Spouse->gender_liberal = Spouse->gender_conservative = GENDER_MALE;
            }
         }
         //Step 5.6.2: Age
         if (abs(Spouse->age - Recruit.age) > LCSrandom(20))
            continue;
         
         //Step 5.7: If we've gotten here, then we've found Mr. or Mrs. Right!
         //Step 5.7.1: alignment
         liberalize(*Spouse, false);
         //Step 5.7.2: contact id
         Spouse->hireid = Recruit.id;
         //Step 5.7.3: Name
         if (Recruit.align == ALIGN_CONSERVATIVE)
            samelastnamechance = 90;
         else if(Recruit.align == ALIGN_MODERATE)
            samelastnamechance = 70;
         else
            samelastnamechance = 40;
         if (isgay)
            samelastnamechance /= 2;
         if (LCSrandom(100) >= samelastnamechance)
            Spouse->namecreature();
         else
         {
            for (i = 0; Recruit.propername[i] != ' '; i++); //Gets to the last name
            LastName = Recruit.propername + i;
            
            firstname(Spouse->propername, Spouse->gender_liberal);
            strcat(Spouse->propername, LastName);
            strcpy(Spouse->name, Spouse->propername);
         }
         //Step 5.7.4: bookkeeping
         pool.push_back(Spouse);
         Spouse->flag |= CREATUREFLAG_LOVESLAVE;
         //Step 5.7.5: Base
         if (issleeper)
            Spouse->flag |= CREATUREFLAG_SLEEPER;
         else
            Spouse->location = Spouse->base = Recruit.location;
         //Step 5.7.6: Announce!
         move(y, 0);
         addstr(Recruit.name);
         if (Spouse->gender_liberal == GENDER_MALE)
            addstr("'s husband ");
         else
            addstr("'s wife ");
         addstr(Spouse->name);
         addstr(" will join ");
         if (Recruit.gender_liberal == GENDER_MALE)
            addstr("him ");
         else
            addstr("her ");
         addstr("in the fight for liberalism!");
         getch();
         
         //Step 5.7.7: The recruit (of the spouse) may be guilty of adultery, etc.
         check_for_sexual_crimes(Recruit, *Spouse, 'M');
          
          
          //Step 5.7.8: check for movies
          int movieprob = check_date_for_movie_probability(Recruit, *Spouse, 1);
          int moviegenre = get_dating_movie_genre(1, 4, true, false, &Recruit, Spouse);
          int movieprotagonist = get_movie_view_for_creature(Recruit);
          int moviesetting = get_movie_view_for_creature(*Spouse);
          CheckMovieInspiration(movieprob, moviegenre, movieprotagonist, moviesetting, ALIGN_LIBERAL, INSPIRATION_DATING, -1, 1);
         
         //Step 5.7.9: We are DONE!
         return;
      }
   }
}


void CheatCodeActivation(Creature *Subject)
{
   int ischeatcode = 0;
   int i, j, funds, mybase, newview, newlaw;
   char FundingAmount[20];
   char *bad;
   
   //Index:
   //Add Juice ("Juice Me")
   //Crimes ("Clear My Name")
   //Age ("Set Age")
   //Embezzle funds ("Embezzle <Amount of money>")
   //Siege ("<Faction> Attack Me")
   //Pacify ("Pacify <Faction>")
   //Change View ("<Liberalize/Conservatize> <View>
   //Change Law ("Legislate <+/-> <Law>")
   //Dissolve the CCS ("Dissolve CCS")
   //Activate the CCS ("Activate CCS")
   //Force elections to happen ("Force Elections <bodies to be elected>")
   //Force congressional legislation ("Force Congress")
   //Force the supreme court to act ("Force Court <stasis or change justices>")
   //Bias elections ("Bias <election type> <alignment dimension> <bias magnitude>")
   //Toggle Stalinism ("Stalin <On/Off")
   //Force CCS news story ("CCS Hit <target> <spin> <survival>")
   //Move LCS member ("Move Me <destination>")
   //Make a spouse ("Marry Me")
   //Create a superhero ("Test Super")
   //Alter background liberal influence on a view ("Background <viewname> <number>")
   //Create a piece of loot ("Make Loot <lootname>")
   //Get the alignment of a politician ("Get Align <body> <number>")
   //Maximize recruitment skills ("I Can Recruit")
   //Premanently change the name of a character ("Name Me <New Name>")
   //Remove all movies currently in the system ("Clear Movies")
   //Remove all movie characters from the game ("Clear Actors")
   //Revive all dead characters ("Revive Actors")
   //Alter the alignment of a movie script in development ("Script Movie <movie number> <modifier>")
   //Prevent new movies from being inspired ("Disable Movies")
   
   //Gives the character juice (up to 10x amount of juice given)
   if (strstr(Subject->name, "Juice Me"))
   {
      for (i = 0; i < 20; i++)
         FundingAmount[i] = '\0';
       
      for (i = 0; Subject->name[i] != '\0'; i++)
      {
         if (strchr("-0123456789", Subject->name[i]))
         {
            for (j = 0; strchr("-0123456789", Subject->name[i]); i++, j++)
               FundingAmount[j] = Subject->name[i];
                          
            funds = strtol(FundingAmount, &bad, 10);
             getch();
            if (bad == NULL || *bad == '\0')
            {
               ischeatcode = 1;
               //fprintf(stderr, "%s", ""); //For some reason, crashes without this here!
                
               addjuice(*Subject, funds, 10 * funds);
            }
         }
         
         if (ischeatcode)
            break;
      }
   }
   
   //Clear the criminal record of the cheating character
   if (strstr(Subject->name, "Clear My Name"))
   {
      ischeatcode = 1;
      
      for (i = 0; i < LAWFLAGNUM; i++)
         Subject->crimes_suspected[i] = 0;
   }
   
   //Gives the character's age
   if (strstr(Subject->name, "Set Age"))
   {
      for (i = 0; i < 20; i++)
         FundingAmount[i] = '\0';
      
      for (i = 0; Subject->name[i] != '\0'; i++)
      {
         if (strchr("0123456789", Subject->name[i]))
         {
            for (j = 0; strchr("0123456789", Subject->name[i]); i++, j++)
               FundingAmount[j] = Subject->name[i];
            
            funds = strtol(FundingAmount, &bad, 10);
            if (bad == NULL || *bad == '\0')
            {
               ischeatcode = 1;
               Subject->age = funds;
            }
         }
         
         if (ischeatcode)
            break;
      }
   }
   
   //Adds funds to the LCS
   if (strstr(Subject->name, "Embezzle"))
   {
      for (i = 0; i < 20; i++)
         FundingAmount[i] = '\0';
      
      for (i = 0; Subject->name[i] != '\0'; i++)
      {
         if (strchr("-0123456789", Subject->name[i]))
         {
            for (j = 0; strchr("-0123456789", Subject->name[i]); i++, j++)
               FundingAmount[j] = Subject->name[i];
            
            funds = strtol(FundingAmount, &bad, 10);
            if (bad == NULL || *bad == '\0')
            {
               ischeatcode = 1;
               ledger.add_funds(funds, INCOME_DONATIONS);
            }
         }
         
         if (ischeatcode)
            break;
      }
   }
   
   //Triggers a siege on the subject's base (occurs the following day)
   if (strstr(Subject->name, "Attack Me"))
   {
      ischeatcode = 1;
      
      mybase = Subject->base;
      
      //Law enforcement and escalations
      if (strstr(Subject->name, "Police") || strstr(Subject->name, "Cops"))
      {
         location[mybase]->siege.timeuntillocated = 0;
         location[mybase]->siege.escalationstate = 0; //Normal SWAT units
      }
      else if (strstr(Subject->name, "National Guard"))
      {
         location[mybase]->siege.timeuntillocated = 0;
         location[mybase]->siege.escalationstate = 1; //National Guard troops (but no tanks)
      }
      else if (strstr(Subject->name, "Army") || strstr(Subject->name, "Tank"))
      {
         location[mybase]->siege.timeuntillocated = 0;
         location[mybase]->siege.escalationstate = 2; //Army (with tanks)
      }
      else if (strstr(Subject->name, "Air Force") || strstr(Subject->name, "Navy") || strstr(Subject->name, "SEAL"))
      {
         location[mybase]->siege.timeuntillocated = 0;
         location[mybase]->siege.escalationstate = 3; //SEALs preceeded by an air strike
      }
      //Corporate mercenaries
      else if (strstr(Subject->name, "Corps") || strstr(Subject->name, "Corporations") || strstr(Subject->name, "Mercs") || strstr(Subject->name, "Mercenaries"))
      {
         location[mybase]->siege.timeuntilcorps = -1;
         offended_corps++;
      }
      //Conservative Crime Squad
      else if (strstr(Subject->name, "CCS") || strstr(Subject->name, "Conservative Crime Squad"))
      {
         if (endgamestate == ENDGAME_NONE)
         {
            strcpy(Subject->name, "Activate CCS first");
            ischeatcode = 0;
         }
         else if (endgamestate == ENDGAME_CCS_DEFEATED)
         {
            strcpy(Subject->name, "Resurrect CCS first");
            ischeatcode = 0;
         }
         else
            location[mybase]->siege.timeuntilccs = 0;
      }
      //CIA
      else if (strstr(Subject->name, "CIA") || strstr(Subject->name, "Intelligence") || strstr(Subject->name, "Agents"))
      {
         location[mybase]->siege.timeuntilcia= 1;
         offended_cia++;
      }
      //Hicks
      else if (strstr(Subject->name, "AM Radio"))
      {
         ischeatcode = 1;
         amradioattacktarget = Subject->location;
         offended_amradio++;
      }
      else if (strstr(Subject->name, "Cable"))
      {
         ischeatcode = 1;
         cablenewsattacktarget = Subject->location;
         offended_cablenews++;
      }
      //Firemen
      else if (strstr(Subject->name, "Firemen"))
      {
         if (law[LAW_FREESPEECH] != -2)
         {
            strcpy(Subject->name, "Conservatize Law Free Speech first");
            ischeatcode = 0;
         }
         else
         {
            offended_firemen++;
            location[mybase]->siege.timeuntilfiremen= 1;
         }
      }
      //The Conservative Church
      else if (strstr(Subject->name, "Church"))
      {
         ischeatcode = 1;
         churchattacktarget = Subject->location;
         offended_church++;
      }
      //Superheroes
      else if (strstr(Subject->name, "Superhero"))
      {
         ischeatcode = 1;
         offended_superheroes++;
         location[mybase]->siege.timeuntilsuperheroes= 1;
      }
      //Supercriminals
      else if (strstr(Subject->name, "Supercriminal"))
      {
         ischeatcode = 1;
         offended_supercriminals++;
         location[mybase]->siege.timeuntilsupercriminals= 1;
      }
      //Mafia
      else if (strstr(Subject->name, "Mafia"))
      {
         ischeatcode = 1;
         offended_mafia++;
         contracted_mafia++;
         location[mybase]->siege.timeuntilmafia= 1;
      }
      //Gangbangers
      else if (strstr(Subject->name, "Gang"))
      {
         ischeatcode = 1;
         offended_gangs++;
         contracted_gangs++;
         location[mybase]->siege.timeuntilgangs= 1;
      }
      //Terra Vitae
      else if (strstr(Subject->name, "TV") || strstr(Subject->name, "Terra Vitae"))
      {
         ischeatcode = 1;
         offended_terravitae++;
         location[mybase]->siege.timeuntilterravitae= 1;
      }
      //Assassins
      else if (strstr(Subject->name, "ICA") || strstr(Subject->name, "Assassins"))
      {
         ischeatcode = 1;
         contracted_ica++;
         location[mybase]->siege.timeuntilassassins= 1;
      }
      //Supervillains
      else if (strstr(Subject->name, "Supervillain"))
      {
         ischeatcode = 1;
         location[mybase]->siege.timeuntilsupervillains = 1;
      }
      //Murderers
      else if (strstr(Subject->name, "Murderers"))
      {
         ischeatcode = 1;
         offended_murderers++;
         location[mybase]->siege.timeuntilmurderers = 1;
      }
      else if (strstr(Subject->name, "Sport") || strstr(Subject->name, "Athlete"))
      {
         ischeatcode = 1;
         offended_sportsteams++;
         location[mybase]->siege.timeuntilsportsteams = 1;
      }
      //Revolutionary Armies
      else if (strstr(Subject->name, "Revolutionary") || strstr(Subject->name, "Rebel"))
      {
         ischeatcode = 1;
         location[mybase]->siege.timeuntilrevolutionaries = 1;
      }
      else
      {
         strcpy(Subject->name, "Bad cheat command: bad faction");
         ischeatcode = 0;
      }
   }
   
   //Pacifies the chosen faction, i.e. they will not attack the Liberal's safehouse. Some factions (i.e. police) may still attack other safehouses, though.
   if (strstr(Subject->name, "Pacify"))
   {
      ischeatcode = 1;
      
      mybase = Subject->base;
      
      //Law enforcement and escalations
      if (strstr(Subject->name, "Police") || strstr(Subject->name, "Cops") || strstr(Subject->name, "National Guard") || strstr(Subject->name, "Army") || strstr(Subject->name, "Air Force") || strstr(Subject->name, "Navy"))
      {
         location[mybase]->siege.timeuntillocated = -1;
         location[mybase]->heat = 0;
      }
      //Corporate mercenaries
      else if (strstr(Subject->name, "Corps") || strstr(Subject->name, "Corporations") || strstr(Subject->name, "Mercs") || strstr(Subject->name, "Mercenaries"))
      {
         location[mybase]->siege.timeuntilcorps = -1;
         offended_corps = 0;
      }
      //Conservative Crime Squad
      else if (strstr(Subject->name, "CCS") || strstr(Subject->name, "Conservative Crime Squad"))
      {
         location[mybase]->siege.timeuntilccs = -1;
      }
      //CIA
      else if (strstr(Subject->name, "CIA") || strstr(Subject->name, "Intelligence") || strstr(Subject->name, "Agents"))
      {
         location[mybase]->siege.timeuntilcia = -1;
         offended_cia = 0;
      }
      else if (strstr(Subject->name, "Hicks"))
      {
         offended_amradio = 0;
         offended_cablenews = 0;
      }
      else if (strstr(Subject->name, "AM Radio"))
         offended_amradio = 0;
      else if (strstr(Subject->name, "Cable News"))
         offended_cablenews = 0;
      //Firemen
      else if (strstr(Subject->name, "Firemen"))
      {
         offended_firemen = 0;
         location[mybase]->siege.timeuntilfiremen = -1;
      }
      else if (strstr(Subject->name, "Assassins"))
      {
         contracted_ica = 0;
         location[mybase]->siege.timeuntilassassins = -1;
      }
      else if (strstr(Subject->name, "Church"))
         offended_church = 0;
      else if (strstr(Subject->name, "Mafia"))
      {
         offended_mafia = 0;
         contracted_mafia = 0;
         location[mybase]->siege.timeuntilmafia = -1;
      }
      else if (strstr(Subject->name, "Gangs"))
      {
         offended_gangs = 0;
         contracted_gangs = 0;
         location[mybase]->siege.timeuntilgangs = -1;
      }
      else if (strstr(Subject->name, "Super Criminals"))
      {
         offended_supercriminals = 0;
         location[mybase]->siege.timeuntilsupercriminals = -1;
      }
      else if (strstr(Subject->name, "Super Hero"))
      {
         offended_superheroes = 0;
         location[mybase]->siege.timeuntilsuperheroes = -1;
      }
      else if (strstr(Subject->name, "Supper Villain"))
      {
         location[mybase]->siege.timeuntilsupervillains = -1;
      }
      else if (strstr(Subject->name, "Terra Vita"))
      {
         offended_terravitae = 0;
         location[mybase]->siege.timeuntilterravitae = -1;
      }
       //Revolutionary Armies
       else if (strstr(Subject->name, "Revolutionary") || strstr(Subject->name, "Rebel"))
       {
          location[mybase]->siege.timeuntilrevolutionaries = -1;
       }
      else
      {
         strcpy(Subject->name, "Bad cheat command: bad faction");
         ischeatcode = 0;
      }
   }
   
   //Liberalize, Conservatize, Moderate, or Stalinize a view
   if (strstr(Subject->name, "View"))
   {
      if (strstr(Subject->name, "Liberalize"))
      {
         ischeatcode = 1;
         newview = 100;
      }
      else if (strstr(Subject->name, "Conservatize"))
      {
         ischeatcode = 1;
         newview = 0;
      }
      else if (strstr(Subject->name, "Moderate"))
      {
         ischeatcode = 1;
         newview = 50;
      }
      else if (strstr(Subject->name, "Stalinize"))
      {
         ischeatcode = 1;
         newview = 666; // "God is on your side? Is He a Conservative? The Devil's on my side, he's a good Communist." - Josef Stalin, to Winston Churchill
      }
      else if (strstr(Subject->name, "Green"))
      {
         ischeatcode = 1;
         newview = 100;
      }
      else if (strstr(Subject->name, "Cyan"))
      {
         ischeatcode = 1;
         newview = 80;
      }
      else if (strstr(Subject->name, "Blue"))
      {
         ischeatcode = 1;
         newview = 60;
      }
      else if (strstr(Subject->name, "Yellow"))
      {
         ischeatcode = 1;
         newview = 40;
      }
      else if (strstr(Subject->name, "Magenta"))
      {
         ischeatcode = 1;
         newview = 20;
      }
      else if (strstr(Subject->name, "Red"))
      {
         ischeatcode = 1;
         newview = 0;
      }
      else
      {
         strcpy(Subject->name, "Bad cheat command: bad view direction");
         ischeatcode = 0;
         newview = 50;
      }
      
      if (ischeatcode)
      {
         if (strstr(Subject->name, "Gay"))
            attitude[VIEW_GAY] = (newview!=666?newview:100*stalinview(VIEW_GAY,false));
         else if (strstr(Subject->name, "Death Penalty"))
            attitude[VIEW_DEATHPENALTY] = (newview!=666?newview:100*stalinview(VIEW_DEATHPENALTY,false));
         else if (strstr(Subject->name, "Tax"))
            attitude[VIEW_TAXES] = (newview!=666?newview:100*stalinview(VIEW_TAXES,false));
         else if (strstr(Subject->name, "Nuclear"))
            attitude[VIEW_NUCLEARPOWER] = (newview!=666?newview:100*stalinview(VIEW_NUCLEARPOWER,false));
         else if (strstr(Subject->name, "Animal"))
            attitude[VIEW_ANIMALRESEARCH] = (newview!=666?newview:100*stalinview(VIEW_ANIMALRESEARCH,false));
         else if (strstr(Subject->name, "Police"))
            attitude[VIEW_POLICEBEHAVIOR] = (newview!=666?newview:100*stalinview(VIEW_POLICEBEHAVIOR,false));
         else if (strstr(Subject->name, "Food"))
            attitude[VIEW_FOOD] = (newview!=666?newview:100*stalinview(VIEW_FOOD,false));
         else if (strstr(Subject->name, "Human Rights") || strstr(Subject->name, "Torture"))
            attitude[VIEW_TORTURE] = (newview!=666?newview:100*stalinview(VIEW_TORTURE,false));
         else if (strstr(Subject->name, "Intelligence") || strstr(Subject->name, "Privacy"))
            attitude[VIEW_INTELLIGENCE] = (newview!=666?newview:100*stalinview(VIEW_INTELLIGENCE,false));
         else if (strstr(Subject->name, "Speech"))
            attitude[VIEW_FREESPEECH] = (newview!=666?newview:100*stalinview(VIEW_FREESPEECH,false));
         else if (strstr(Subject->name, "Flag Burning") || strstr(Subject->name, "Patriotism"))
            attitude[VIEW_PATRIOTISM] = (newview!=666?newview:100*stalinview(VIEW_PATRIOTISM,false));
         else if (strstr(Subject->name, "Genetics"))
            attitude[VIEW_GENETICS] = (newview!=666?newview:100*stalinview(VIEW_GENETICS,false));
         else if (strstr(Subject->name, "Justices"))
            attitude[VIEW_JUSTICES] = (newview!=666?newview:100*stalinview(VIEW_JUSTICES,false));
         else if (strstr(Subject->name, "Gun Control"))
            attitude[VIEW_GUNCONTROL] = (newview!=666?newview:100*stalinview(VIEW_GUNCONTROL,false));
         else if (strstr(Subject->name, "Labor") || strstr(Subject->name, "Sweatshop"))
            attitude[VIEW_SWEATSHOPS] = (newview!=666?newview:100*stalinview(VIEW_SWEATSHOPS,false));
         else if (strstr(Subject->name, "Pollution"))
            attitude[VIEW_POLLUTION] = (newview!=666?newview:100*stalinview(VIEW_POLLUTION,false));
         else if (strstr(Subject->name, "Corporate"))
            attitude[VIEW_CORPORATECULTURE] = (newview!=666?newview:100*stalinview(VIEW_CORPORATECULTURE,false));
         else if (strstr(Subject->name, "CEO") || strstr(Subject->name, "Salary"))
            attitude[VIEW_CEOSALARY] = (newview!=666?newview:100*stalinview(VIEW_CEOSALARY,false));
         else if (strstr(Subject->name, "Women"))
            attitude[VIEW_WOMEN] = (newview!=666?newview:100*stalinview(VIEW_WOMEN,false));
         else if (strstr(Subject->name, "Abortion") || strstr(Subject->name, "Sex"))
            attitude[VIEW_SEXUALFREEDOM] = (newview!=666?newview:100*stalinview(VIEW_SEXUALFREEDOM,false));
         else if (strstr(Subject->name, "Athletic"))
            attitude[VIEW_ATHLETICS] = (newview!=666?newview:100*stalinview(VIEW_ATHLETICS,false));
         else if (strstr(Subject->name, "Civil Rights"))
            attitude[VIEW_CIVILRIGHTS] = (newview!=666?newview:100*stalinview(VIEW_CIVILRIGHTS,false));
         else if (strstr(Subject->name, "Drugs"))
            attitude[VIEW_DRUGS] = (newview!=666?newview:100*stalinview(VIEW_DRUGS,false));
         else if (strstr(Subject->name, "Immigration"))
            attitude[VIEW_IMMIGRATION] =  (newview!=666?newview:100*stalinview(VIEW_IMMIGRATION,false));
         else if (strstr(Subject->name, "Military"))
            attitude[VIEW_MILITARY] =  (newview!=666?newview:100*stalinview(VIEW_MILITARY,false));
         else if (strstr(Subject->name, "UN") || strstr(Subject->name, "United"))
            attitude[VIEW_UNITEDNATIONS] =  (newview!=666?newview:100*stalinview(VIEW_UNITEDNATIONS,false));
         else if (strstr(Subject->name, "Prison"))
            attitude[VIEW_PRISONS] =  (newview!=666?newview:100*stalinview(VIEW_PRISONS,false));
         else if (strstr(Subject->name, "Election"))
            attitude[VIEW_ELECTIONS] =  (newview!=666?newview:100*stalinview(VIEW_ELECTIONS,false));
         else if (strstr(Subject->name, "Biodiversity"))
            attitude[VIEW_BIODIVERSITY] = (newview!=666?newview:100*stalinview(VIEW_BIODIVERSITY,false));
         else if (strstr(Subject->name, "Religi"))
            attitude[VIEW_RELIGION] =  (newview!=666?newview:100*stalinview(VIEW_RELIGION,false));
         else if (strstr(Subject->name, "Indians") || strstr(Subject->name, "Amerindians") || strstr(Subject->name, "Native Americans"))
            attitude[VIEW_AMERINDIANS] = (newview!=666?newview:100*stalinview(VIEW_AMERINDIANS,false));
         else if (strstr(Subject->name, "Super"))
            attitude[VIEW_SUPERHUMANS] = (newview!=666?newview:100*stalinview(VIEW_SUPERHUMANS,false));
         else if (strstr(Subject->name, "AM Radio"))
            attitude[VIEW_AMRADIO] = (newview!=666?newview:100*stalinview(VIEW_AMRADIO,false));
         else if (strstr(Subject->name, "Cable"))
            attitude[VIEW_CABLENEWS] = (newview!=666?newview:100*stalinview(VIEW_CABLENEWS,false));
         else if (strstr(Subject->name, "LCS Pos"))
            attitude[VIEW_LIBERALCRIMESQUADPOS] = (newview!=666?newview:100*stalinview(VIEW_LIBERALCRIMESQUADPOS,false));
         else if (strstr(Subject->name, "LCS Power"))
            attitude[VIEW_LIBERALCRIMESQUAD] = (newview!=666?newview:100*stalinview(VIEW_LIBERALCRIMESQUAD,false));
         else if (strstr(Subject->name, "CCS"))
            attitude[VIEW_CONSERVATIVECRIMESQUAD] = (newview!=666?newview:100*stalinview(VIEW_CONSERVATIVECRIMESQUAD,false));
         else if (strstr(Subject->name, "TV") || strstr(Subject->name, "Terra Vitae"))
            attitude[VIEW_TERRAVITAE] = (newview!=666?newview:100*stalinview(VIEW_TERRAVITAE,false));
         else if (strstr(Subject->name, "All"))
         {
            for (i = 0; i < VIEWNUM; i++)
               attitude[i] = (newview!=666?newview:100*stalinview(i,false));;
         }
         else
         {
            strcpy(Subject->name, "Bad cheat command: bad view");
            ischeatcode = 0;
         }
      }
   }
   
   //Move a law one step toward L+, C+, Moderate, or Stalinist
   if (strstr(Subject->name, "Legislate"))
   {
      if (strstr(Subject->name, "Liberalize") || strchr(Subject->name, '+'))
      {
         ischeatcode = 1;
         newview = 1;
      }
      else if (strstr(Subject->name, "Conservatize") || strchr(Subject->name, '-'))
      {
         ischeatcode = 1;
         newview = -1;
      }
      else if (strstr(Subject->name, "Moderate") || strchr(Subject->name, '-'))
      {
         ischeatcode = 1;
         newview = 0;
      }
      else if (strstr(Subject->name, "Stalinize") || strchr(Subject->name, '-'))
      {
         ischeatcode = 1;
         newview = 666; // "God is on your side? Is He a Conservative? The Devil's on my side, he's a good Communist." - Josef Stalin, to Winston Churchill
      }
      else
      {
         strcpy(Subject->name, "Bad cheat command: bad law direction");
         ischeatcode = 0;
         newview = 0;
      }
      
      if (ischeatcode)
      {
         if (strstr(Subject->name, "Sexual"))
            newlaw = LAW_SEXUALFREEDOM;
         else if (strstr(Subject->name, "Animal"))
            newlaw = LAW_ANIMALRESEARCH;
         else if (strstr(Subject->name, "Police"))
            newlaw = LAW_POLICEBEHAVIOR;
         else if (strstr(Subject->name, "Death Penalty"))
            newlaw = LAW_DEATHPENALTY;
         else if (strstr(Subject->name, "Privacy"))
            newlaw = LAW_PRIVACY;
         else if (strstr(Subject->name, "Nuclear Power"))
            newlaw = LAW_NUCLEARPOWER;
         else if (strstr(Subject->name, "Pollution"))
            newlaw = LAW_POLLUTION;
         else if (strstr(Subject->name, "Labor"))
            newlaw = LAW_LABOR;
         else if (strstr(Subject->name, "Gay"))
            newlaw = LAW_GAY;
         else if (strstr(Subject->name, "Corporate"))
            newlaw = LAW_CORPORATE;
         else if (strstr(Subject->name, "Speech"))
            newlaw = LAW_FREESPEECH;
         else if (strstr(Subject->name, "Flag Burning"))
            newlaw = LAW_FLAGBURNING;
         else if (strstr(Subject->name, "Gun Control"))
            newlaw = LAW_GUNCONTROL;
         else if (strstr(Subject->name, "Tax"))
            newlaw = LAW_TAX;
         else if (strstr(Subject->name, "Women"))
            newlaw = LAW_WOMEN;
         else if (strstr(Subject->name, "Civil Rights"))
            newlaw = LAW_CIVILRIGHTS;
         else if (strstr(Subject->name, "Drugs"))
            newlaw = LAW_DRUGS;
         else if (strstr(Subject->name, "Immigration"))
            newlaw = LAW_IMMIGRATION;
         else if (strstr(Subject->name, "Elections"))
            newlaw = LAW_ELECTIONS;
         else if (strstr(Subject->name, "Military"))
            newlaw = LAW_MILITARY;
         else if (strstr(Subject->name, "United") || strstr(Subject->name, "UN"))
            newlaw = LAW_UNITEDNATIONS;
         else if (strstr(Subject->name, "Prison"))
            newlaw = LAW_PRISONS;
         else if (strstr(Subject->name, "Human Rights") || strstr(Subject->name, "Torture"))
            newlaw = LAW_ANIMALRESEARCH;
         else if (strstr(Subject->name, "Biodiversity"))
            newlaw = LAW_BIODIVERSITY;
         else if (strstr(Subject->name, "Religio"))
            newlaw = LAW_RELIGION;
         else if (strstr(Subject->name, "Indians") || strstr(Subject->name, "Amerindians") || strstr(Subject->name, "Native Americans"))
            newlaw = LAW_AMERINDIANS;
         else if (strstr(Subject->name, "Super"))
            newlaw = LAW_SUPERHUMANS;
         else if (strstr(Subject->name, "All"))
            newlaw = LAWNUM;
         else
         {
            strcpy(Subject->name, "Bad cheat command: bad law");
            ischeatcode = 0;
         }
         
         if (ischeatcode)
         {
            if(newlaw==LAWNUM)
            {
               for(newlaw=0;newlaw<LAWNUM;newlaw++)
               {
                  if(newview==666) law[newlaw] += 2*stalinview(newlaw,true)-1;
                  else if(newview==0)
                  {
                     if(law[newlaw]>0) law[newlaw]--;
                     if(law[newlaw]<0) law[newlaw]++;
                  }
                  else law[newlaw] += newview;
                  law[newlaw] = MAX(law[newlaw], -2);
                  law[newlaw] = MIN(law[newlaw], 2);
               }
            }
            else
            {
               if(newview==666) law[newlaw] += 2*stalinview(newlaw,true)-1;
               else if(newview==0)
               {
                  if(law[newlaw]>0) law[newlaw]--;
                  if(law[newlaw]<0) law[newlaw]++;
               }
               else law[newlaw] += newview;
               law[newlaw] = MAX(law[newlaw], -2);
               law[newlaw] = MIN(law[newlaw], 2);
            }
         }
      }
   }
   
   //Disbands the CCS. The CCS will be back if public opinion gets liberal enough.
   if (strstr(Subject->name, "Dissolve CCS"))
   {
      ischeatcode = 1;
      endgamestate = ENDGAME_NONE;
      ccsexposure = CCSEXPOSURE_NONE;
   }
   
   //Increases the activity of the CCS. Do this too many times and it will defeat the CCS!
   if (strstr(Subject->name, "Activate CCS"))
   {
      ischeatcode = 1;
      endgamestate++;
   }
   
   //Forces elections to happen next month. Modifiers can force specific bodies to be elected. Presidential term limits are not considered in forced presidential elections (and forcing presidential elections when presidential elections would normally happen will prevent terms from advancing).
   if (strstr(Subject->name, "Force Elections"))
   {
      int electhouse, electsenate, electpresident;
      
      ischeatcode = 1;
      
      if (strstr(Subject->name, "Senate"))
         electsenate = 1;
      if (strstr(Subject->name, "House"))
         electhouse = 1;
      if (strstr(Subject->name, "Pres"))
         electpresident = 1;
      
      auto_election = 1 + (2 * electhouse) + (4 * electsenate) + (8 * electpresident);
   }
   
   //Induces congress to act on legislation.
   if (strstr(Subject->name, "Force Congress"))
   {
      ischeatcode = 1;
      auto_congress = 1;
   }
   
   //Induces the supreme court to hear cases. Modifiers will either force the court to replace a justice, or prevent it.
   if (strstr(Subject->name, "Force Court"))
   {
      ischeatcode = 1;
      if (strstr(Subject->name, "Stasis"))
         auto_court = 2;
      else if (strstr(Subject->name, "Change"))
         auto_court = 3;
      else
         auto_court = 1;
   }
   
   //Biases elections. Enter the type of election to bias, as well as the alignment (liberal vs conservative or Stalinist vs libertarian)
   if (strstr(Subject->name, "Bias"))
   {
      for (i = 0; Subject->name[i] != '\0'; i++)
      {
         if (strchr("-0123456789", Subject->name[i]))
         {
            for (j = 0; strchr("-0123456789", Subject->name[i]); i++, j++)
               FundingAmount[j] = Subject->name[i];
            
            newview = strtol(FundingAmount, &bad, 10);
            if (bad == NULL || *bad == '\0')
               ischeatcode = 1;
         }
         
         if (ischeatcode)
            break;
      }
      
      if (ischeatcode == 0)
      {
         strcpy(Subject->name, "Bad bias string (no magnitude number)");
         return;
      }
      
      //Biases house elections
      if (strstr(Subject->name, "House"))
      {
         if (strstr(Subject->name, "Stalin"))
            house_stalin = newview;
         else
            house_liberal = newview;
      }
      //Biases senate elections
      else if (strstr(Subject->name, "Senate"))
      {
         if (strstr(Subject->name, "Stalin"))
            senate_stalin = newview;
         else
            senate_liberal = newview;
      }
      //Biases the presidential primaries
      else if (strstr(Subject->name, "Primary"))
      {
         //Biases the liberal party's primary
         if (strstr(Subject->name, "Liberal"))
            primary_liberal = newview;
         //Biases the conservative party's primary
         else if (strstr(Subject->name, "Conservative"))
            primary_conservative = newview;
         //Stalinist party primary cannot be biased (all party canidates share the same alignment)
      }
      //Biases main presidential elections
      else if (strstr(Subject->name, "President"))
      {
         if (strstr(Subject->name, "Stalin"))
            pres_stalin = newview;
         else
            pres_liberal = newview;
      }
      //Biases supreme court nominations
      else if (strstr(Subject->name, "Court"))
      {
         if (strstr(Subject->name, "Stalin"))
            court_stalin = newview;
         else
            court_liberal = newview;
      }
      else
      {
         strcpy(Subject->name, "Bad bias string (no appropriate election to bias)");
         return;
      }
   }
   
   
   //Switch the game in or out of Stalin mode
   if (strstr(Subject->name, "Stalin Mode On"))
   {
      ischeatcode = 1;
      stalinmode = 1;
   }
   else if (strstr(Subject->name, "Stalin Mode Off"))
   {
      ischeatcode = 1;
      stalinmode = 0;
   }
   
   
   //Makes the CCS attack a location and generate a news story
   if (strstr(Subject->name, "CCS Strike"))
   {
      int target;
      int survival = 0, spin = 0;
      ischeatcode = 1;
      
      if (strstr(Subject->name, "Shelter"))
         target = SITE_RESIDENTIAL_SHELTER;
      else if (strstr(Subject->name, "Projects"))
         target = SITE_RESIDENTIAL_TENEMENT;
      else if (strstr(Subject->name, "Apartment"))
         target = SITE_RESIDENTIAL_APARTMENT;
      else if (strstr(Subject->name, "Condo"))
         target = SITE_RESIDENTIAL_APARTMENT_UPSCALE;
      else if (strstr(Subject->name, "Cosmetics"))
         target = SITE_LABORATORY_COSMETICS;
      else if (strstr(Subject->name, "Genetics"))
         target = SITE_LABORATORY_GENETIC;
      else if (strstr(Subject->name, "Police"))
         target = SITE_GOVERNMENT_POLICESTATION;
      else if (strstr(Subject->name, "Court"))
         target = SITE_GOVERNMENT_COURTHOUSE;
      else if (strstr(Subject->name, "Prison"))
         target = SITE_GOVERNMENT_PRISON;
      else if (strstr(Subject->name, "Intelligence"))
         target = SITE_GOVERNMENT_INTELLIGENCEHQ;
      else if (strstr(Subject->name, "Fire"))
         target = SITE_GOVERNMENT_FIRESTATION;
      else if (strstr(Subject->name, "Sweatshop") || strstr(Subject->name, "Textile"))
         target = SITE_INDUSTRY_SWEATSHOP;
      else if (strstr(Subject->name, "Factory"))
         target = SITE_INDUSTRY_POLLUTER;
      else if (strstr(Subject->name, "Nuclear"))
         target = SITE_INDUSTRY_NUCLEAR;
      else if (strstr(Subject->name, "Corporate HQ"))
         target = SITE_CORPORATE_HEADQUARTERS;
      else if (strstr(Subject->name, "Corporate House") || strstr(Subject->name, "CEO House"))
         target = SITE_CORPORATE_HOUSE;
      else if (strstr(Subject->name, "AM Radio"))
         target = SITE_MEDIA_AMRADIO;
      else if (strstr(Subject->name, "Cable"))
         target = SITE_MEDIA_CABLENEWS;
      else if (strstr(Subject->name, "Juice Bar"))
         target = SITE_BUSINESS_JUICEBAR;
      else if (strstr(Subject->name, "Gentlemen"))
         target = SITE_BUSINESS_CIGARBAR;
      else if (strstr(Subject->name, "Latte"))
         target = SITE_BUSINESS_LATTESTAND;
      else if (strstr(Subject->name, "Coop") || strstr(Subject->name, "Co-op"))
         target = SITE_BUSINESS_VEGANCOOP;
      else if (strstr(Subject->name, "Internet"))
         target = SITE_BUSINESS_INTERNETCAFE;
      else if (strstr(Subject->name, "Park"))
         target = SITE_OUTDOOR_PUBLICPARK;
      else if (strstr(Subject->name, "Army"))
         target = SITE_GOVERNMENT_ARMYBASE;
      else if (strstr(Subject->name, "Bank"))
         target = SITE_BUSINESS_BANK;
      else if (strstr(Subject->name, "White"))
         target = SITE_GOVERNMENT_WHITE_HOUSE;
      else if (strstr(Subject->name, "Super"))
         target = SITE_LABORATORY_SUPERHERO;
      else if (strstr(Subject->name, "Reservation"))
         target = SITE_RESIDENTIAL_RESERVATION;
      else if (strstr(Subject->name, "Mansion"))
         target = SITE_RESIDENTIAL_MAFIA;
      else if (strstr(Subject->name, "Terra Vitae Office") || strstr(Subject->name, "TV Office"))
         target = SITE_BUSINESS_TERRAVITAE;
      else if (strstr(Subject->name, "Terra Vitae House") || strstr(Subject->name, "TV House") || strstr(Subject->name, "Vivian Pines"))
         target = SITE_RESIDENTIAL_TERRAVITAE;
      else if (strstr(Subject->name, "Church"))
         target = SITE_BUSINESS_CHURCH;
      else if (strstr(Subject->name, "Plaza"))
         target = SITE_OUTDOOR_PLAZA;
      else if (strstr(Subject->name, "Wilderness"))
         target = SITE_OUTDOOR_WILDERNESS;
      else
      {
         ischeatcode = 0;
         strcpy(Subject->name, "Bad location name");
      }
      
      if (ischeatcode)
      {
         if (strchr(Subject->name, '+'))
            spin = 1;
         else if (strchr(Subject->name, '-'))
            spin = -1;
         else
            spin = 1 - (2 * (LCSrandom(10) == 0));
         if (strchr(Subject->name, '1'))
            survival = 1;
         else if (strchr(Subject->name, '0'))
            survival = 0;
         else
            survival = 1 - (2 * (LCSrandom(10) == 0));
         
         newsstory.push_back(ccs_strikes_plot_story(target, location[Subject->location]->city, survival, spin));
      }
   }
   
   
   //Moves a liberal to a different safehouse
   if (strstr(Subject->name, "Move Me"))
   {
      int target, targetcity;
      ischeatcode = 1;
      
      if (strstr(Subject->name, "Shelter"))
         target = SITE_RESIDENTIAL_SHELTER;
      else if (strstr(Subject->name, "Projects"))
         target = SITE_RESIDENTIAL_TENEMENT;
      else if (strstr(Subject->name, "Apartment"))
         target = SITE_RESIDENTIAL_APARTMENT;
      else if (strstr(Subject->name, "Condo"))
         target = SITE_RESIDENTIAL_APARTMENT_UPSCALE;
      else if (strstr(Subject->name, "Cosmetics"))
         target = SITE_LABORATORY_COSMETICS;
      else if (strstr(Subject->name, "Genetics"))
         target = SITE_LABORATORY_GENETIC;
      else if (strstr(Subject->name, "Police"))
         target = SITE_GOVERNMENT_POLICESTATION;
      else if (strstr(Subject->name, "Court"))
         target = SITE_GOVERNMENT_COURTHOUSE;
      else if (strstr(Subject->name, "Prison"))
         target = SITE_GOVERNMENT_PRISON;
      else if (strstr(Subject->name, "Intelligence"))
         target = SITE_GOVERNMENT_INTELLIGENCEHQ;
      else if (strstr(Subject->name, "Fire"))
         target = SITE_GOVERNMENT_FIRESTATION;
      else if (strstr(Subject->name, "Sweatshop") || strstr(Subject->name, "Textile"))
         target = SITE_INDUSTRY_SWEATSHOP;
      else if (strstr(Subject->name, "Factory"))
         target = SITE_INDUSTRY_POLLUTER;
      else if (strstr(Subject->name, "Nuclear"))
         target = SITE_INDUSTRY_NUCLEAR;
      else if (strstr(Subject->name, "Corporate HQ"))
         target = SITE_CORPORATE_HEADQUARTERS;
      else if (strstr(Subject->name, "Corporate House") || strstr(Subject->name, "CEO House"))
         target = SITE_CORPORATE_HOUSE;
      else if (strstr(Subject->name, "AM Radio"))
         target = SITE_MEDIA_AMRADIO;
      else if (strstr(Subject->name, "Cable"))
         target = SITE_MEDIA_CABLENEWS;
      else if (strstr(Subject->name, "Juice Bar"))
         target = SITE_BUSINESS_JUICEBAR;
      else if (strstr(Subject->name, "Gentlemen"))
         target = SITE_BUSINESS_CIGARBAR;
      else if (strstr(Subject->name, "Latte"))
         target = SITE_BUSINESS_LATTESTAND;
      else if (strstr(Subject->name, "Coop") || strstr(Subject->name, "Co-op"))
         target = SITE_BUSINESS_VEGANCOOP;
      else if (strstr(Subject->name, "Internet"))
         target = SITE_BUSINESS_INTERNETCAFE;
      else if (strstr(Subject->name, "Park"))
         target = SITE_OUTDOOR_PUBLICPARK;
      else if (strstr(Subject->name, "Warehouse"))
         target = SITE_INDUSTRY_WAREHOUSE;
      else if (strstr(Subject->name, "Army"))
         target = SITE_GOVERNMENT_ARMYBASE;
      else if (strstr(Subject->name, "Bank"))
         target = SITE_BUSINESS_BANK;
      else if (strstr(Subject->name, "White"))
         target = SITE_GOVERNMENT_WHITE_HOUSE;
      else if (strstr(Subject->name, "Super"))
         target = SITE_LABORATORY_SUPERHERO;
      else if (strstr(Subject->name, "Reservation"))
         target = SITE_RESIDENTIAL_RESERVATION;
      else if (strstr(Subject->name, "Mansion"))
         target = SITE_RESIDENTIAL_MAFIA;
      else if (strstr(Subject->name, "Terra Vitae Office") || strstr(Subject->name, "TV Office"))
         target = SITE_BUSINESS_TERRAVITAE;
      else if (strstr(Subject->name, "Terra Vitae House") || strstr(Subject->name, "TV House") || strstr(Subject->name, "Vivian Pines"))
         target = SITE_RESIDENTIAL_TERRAVITAE;
      else if (strstr(Subject->name, "Church"))
         target = SITE_BUSINESS_CHURCH;
      else if (strstr(Subject->name, "Plaza"))
         target = SITE_OUTDOOR_PLAZA;
      else if (strstr(Subject->name, "Wilderness"))
         target = SITE_OUTDOOR_WILDERNESS;
      else
      {
         ischeatcode = 0;
         strcpy(Subject->name, "Bad location name");
      }
      
      if (ischeatcode && multipleCityMode)
      {
         if (strstr(Subject->name, "Seattle"))
            targetcity = SITE_CITY_SEATTLE;
         else if (strstr(Subject->name, "Los Angeles"))
            targetcity = SITE_CITY_LOS_ANGELES;
         else if (strstr(Subject->name, "New York"))
            targetcity = SITE_CITY_NEW_YORK;
         else if (strstr(Subject->name, "Chicago"))
            targetcity = SITE_CITY_CHICAGO;
         else if (strstr(Subject->name, "Detroit"))
            targetcity = SITE_CITY_DETROIT;
         else if (strstr(Subject->name, "Atlanta"))
            targetcity = SITE_CITY_ATLANTA;
         else if (strstr(Subject->name, "Miami"))
            targetcity = SITE_CITY_MIAMI;
         else if (strstr(Subject->name, "Washington"))
            targetcity = SITE_CITY_WASHINGTON_DC;
/*         else if (strstr(Subject->name, "Paragon"))
            targetcity = SITE_CITY_PARAGON; */
         else if (strstr(Subject->name, "Wilderness"))
            targetcity = SITE_CITY_NOCITY;
         else
         {
            ischeatcode = 0;
            strcpy(Subject->name, "Bad city name");
         }
      }
      else
         targetcity = -1;
      
      if (ischeatcode)
      {
         
         Subject->location = find_site_index_in_city(target, targetcity);
         Subject->base = Subject->location;
         if (Subject->flag & CREATUREFLAG_SLEEPER)
            Subject->worklocation = Subject->location;
      }
   }
   
   
   //Makes the liberal a sleeper
   if (strstr(Subject->name, "Sleeperize Me"))
   {
      ischeatcode = 1;
      Subject->flag |= CREATUREFLAG_SLEEPER;
   }
   
   
   
   //Give the liberal a spouse
   if (strstr(Subject->name, "Marry Me"))
   {
      int myloveslaves = loveslaves(*Subject);
      ischeatcode = 1;
      
      while (loveslaves(*Subject) == myloveslaves)
      {
         if (Subject->flag & CREATUREFLAG_SLEEPER)
            SeekRecruitSpouse(*Subject, 1, 20);
         else
            SeekRecruitSpouse(*Subject, 0, 20);
      }
   }
   
   //Creates a superhero and attaches it to the player.
   if (strstr(Subject->name, "Test Super"))
   {
      ischeatcode = 1;
      MTAddCharacterThread(Subject, "Test Super", 0);
   }
   if (strstr(Subject->name, "Test Assassin"))
   {
      ischeatcode = 1;
      MTAddCharacterThread(Subject, "Test Assassin", 0);
   }
   
   //Alters the background influence on a view
   if (strstr(Subject->name, "Background"))
   {
      ischeatcode = 1;
      int viewid, i, j, value;
      char *bad;
      char NumberString[10];
      
      for (i = 0; i < 10; i++)
         NumberString[i] = '\0';
      
      
      if (strstr(Subject->name, "Gay"))
         viewid = VIEW_GAY;
      else if (strstr(Subject->name, "Death Penalty"))
         viewid = VIEW_DEATHPENALTY;
      else if (strstr(Subject->name, "Tax"))
         viewid = VIEW_TAXES;
      else if (strstr(Subject->name, "Nuclear"))
         viewid = VIEW_NUCLEARPOWER;
      else if (strstr(Subject->name, "Animal"))
         viewid = VIEW_ANIMALRESEARCH;
      else if (strstr(Subject->name, "Police"))
         viewid = VIEW_POLICEBEHAVIOR;
      else if (strstr(Subject->name, "Food"))
         viewid = VIEW_FOOD;
      else if (strstr(Subject->name, "Human Rights") || strstr(Subject->name, "Torture"))
         viewid = VIEW_TORTURE;
      else if (strstr(Subject->name, "Intelligence") || strstr(Subject->name, "Privacy"))
         viewid = VIEW_INTELLIGENCE;
      else if (strstr(Subject->name, "Speech"))
         viewid = VIEW_FREESPEECH;
      else if (strstr(Subject->name, "Flag Burning") || strstr(Subject->name, "Patriotism"))
         viewid = VIEW_PATRIOTISM;
      else if (strstr(Subject->name, "Genetics"))
         viewid = VIEW_GENETICS;
      else if (strstr(Subject->name, "Justices"))
         viewid = VIEW_JUSTICES;
      else if (strstr(Subject->name, "Gun Control"))
         viewid = VIEW_GUNCONTROL;
      else if (strstr(Subject->name, "Labor") || strstr(Subject->name, "Sweatshop"))
         viewid = VIEW_SWEATSHOPS;
      else if (strstr(Subject->name, "Pollution"))
         viewid = VIEW_POLLUTION;
      else if (strstr(Subject->name, "Corporate"))
         viewid = VIEW_CORPORATECULTURE;
      else if (strstr(Subject->name, "CEO") || strstr(Subject->name, "Salary"))
         viewid = VIEW_CEOSALARY;
      else if (strstr(Subject->name, "Women"))
         viewid = VIEW_WOMEN;
      else if (strstr(Subject->name, "Abortion") || strstr(Subject->name, "Sex"))
         viewid = VIEW_SEXUALFREEDOM;
      else if (strstr(Subject->name, "Athletic"))
         viewid = VIEW_ATHLETICS;
      else if (strstr(Subject->name, "Civil Rights"))
         viewid = VIEW_CIVILRIGHTS;
      else if (strstr(Subject->name, "Drugs"))
         viewid = VIEW_DRUGS;
      else if (strstr(Subject->name, "Immigration"))
         viewid = VIEW_IMMIGRATION;
      else if (strstr(Subject->name, "Military"))
         viewid = VIEW_MILITARY;
      else if (strstr(Subject->name, "United") || strstr(Subject->name, "UN"))
         viewid = VIEW_UNITEDNATIONS;
      else if (strstr(Subject->name, "Prison"))
         viewid = VIEW_PRISONS;
      else if (strstr(Subject->name, "Election"))
         viewid = VIEW_ELECTIONS;
      else if (strstr(Subject->name, "Biodiversity"))
         viewid = VIEW_BIODIVERSITY;
      else if (strstr(Subject->name, "Religi"))
         viewid = VIEW_RELIGION;
      else if (strstr(Subject->name, "Indians") || strstr(Subject->name, "Amerindians") || strstr(Subject->name, "Native Americans"))
         viewid = VIEW_AMERINDIANS;
      else if (strstr(Subject->name, "Super"))
         viewid = VIEW_SUPERHUMANS;
      else if (strstr(Subject->name, "AM Radio"))
         viewid = VIEW_AMRADIO;
      else if (strstr(Subject->name, "Cable"))
         viewid = VIEW_CABLENEWS;
      else if (strstr(Subject->name, "LCS Pos"))
         viewid = VIEW_LIBERALCRIMESQUADPOS;
      else if (strstr(Subject->name, "LCS Power"))
         viewid = VIEW_LIBERALCRIMESQUAD;
      else if (strstr(Subject->name, "CCS"))
         viewid = VIEW_CONSERVATIVECRIMESQUAD;
      else if (strstr(Subject->name, "TV") || strstr(Subject->name, "Terra Vitae"))
         viewid = VIEW_TERRAVITAE;
      else if (strstr(Subject->name, "All"))
         viewid = VIEW_MOOD;
      else if (strstr(Subject->name, "Stalin"))
         viewid = VIEW_STALIN;
      else
      {
         strcpy(Subject->name, "Bad cheat command: bad view");
         ischeatcode = 0;
      }
      
      if (ischeatcode)
      {
         for (i = 0; Subject->name[i] != '\0'; i++)
         {
            if (strchr("1234567890-", Subject->name[i]))
               break;
         }
         
         if (i == strlen(Subject->name))
         {
            strcpy(Subject->name, "Bad cheat command: no influence value given");
            ischeatcode = 0;
         }
         
         if (ischeatcode)
         {
            for (j = 0; strchr("1234567890-", Subject->name[i]); i++, j++)
               NumberString[j] = Subject->name[i];
         }
         
         value = strtol(NumberString, &bad, 10);
         
         if (*bad)
         {
            sprintf(Subject->name, "Bad cheat command: value %s not readable", NumberString);
            ischeatcode = 0;
         }
      }
      
      if (ischeatcode)
      {
         if (viewid >= 0)
            background_liberal_influence[viewid] += value;
         else if (viewid == VIEW_MOOD)
         {
            for (i = 0; i < VIEWNUM; i++)
               background_liberal_influence[i] += value;
         }
         else if (viewid == VIEW_STALIN)
         {
            for (i = 0; i < VIEWNUM; i++)
            {
               if (stalinview(i, false))
                  background_liberal_influence[i] += value;
               else
                  background_liberal_influence[i] -= value;
            }
         }
      }
   }
   
   
   if (strstr(Subject->name, "Make Loot"))
   {
      Item *currentloot;
      ischeatcode = 1;
      
      currentloot = new Loot(*loottype[getloottype(Subject->name + strlen("Cheat Make Loot "))]);
      
      location[Subject->location]->loot.push_back(currentloot);
      
     /*
      for (int i = 0; i < 18; i++)
      {
         switch (i)
         {
            case 0: currentloot = new Loot(*loottype[getloottype("LOOT_AMRADIOFILES")]); break;
            case 1: currentloot = new Loot(*loottype[getloottype("LOOT_CABLENEWSFILES")]); break;
            case 2: currentloot = new Loot(*loottype[getloottype("LOOT_CCS_BACKERLIST")]); break;
            case 3: currentloot = new Loot(*loottype[getloottype("LOOT_CEOLOVELETTERS")]); break;
            case 4: currentloot = new Loot(*loottype[getloottype("LOOT_CEOPHOTOS")]); break;
            case 5: currentloot = new Loot(*loottype[getloottype("LOOT_CEOTAXPAPERS")]); break;
            case 6: currentloot = new Loot(*loottype[getloottype("LOOT_CORPFILES")]); break;
            case 7: currentloot = new Loot(*loottype[getloottype("LOOT_INTHQDISK")]); break;
            case 8: currentloot = new Loot(*loottype[getloottype("LOOT_JUDGEFILES")]); break;
            case 9: currentloot = new Loot(*loottype[getloottype("LOOT_POLICERECORDS")]); break;
            case 10: currentloot = new Loot(*loottype[getloottype("LOOT_PRISONFILES")]); break;
            case 11: currentloot = new Loot(*loottype[getloottype("LOOT_RESEARCHFILES")]); break;
            case 12: currentloot = new Loot(*loottype[getloottype("LOOT_SECRETDOCUMENTS")]); break;
            case 13: currentloot = new Loot(*loottype[getloottype("LOOT_CHURCHFILES")]); break;
            case 14: currentloot = new Loot(*loottype[getloottype("LOOT_MAFIAFILES")]); break;
            case 15: currentloot = new Loot(*loottype[getloottype("LOOT_MAFIAPHOTOS")]); break;
            case 16: currentloot = new Loot(*loottype[getloottype("LOOT_NEC_REPORTS")]); break;
            case 17: currentloot = new Loot(*loottype[getloottype("LOOT_TERRAVITAESECRETS")]); break;
         }
         
         location[Subject->location]->loot.push_back(currentloot);
      } */
   }
   
   //Returns the alignment of a political office-holder
   if (strstr(Subject->name, "Get Align"))
   {
      int target, body, alignment;
      char *bad;
      
      ischeatcode = 1;
      
      if (strstr(Subject->name, "House"))
      {
         body = 0;
         target = strtol(Subject->name + strlen("Cheat Get Align House "), &bad, 10);
      }
      else if (strstr(Subject->name, "Senate"))
      {
         body = 1;
         target = strtol(Subject->name + strlen("Cheat Get Align Senate "), &bad, 10);
      }
      else if (strstr(Subject->name, "Executive"))
      {
         body = 2;
         target = strtol(Subject->name + strlen("Cheat Get Align Executive "), &bad, 10);
      }
      else if (strstr(Subject->name, "Court"))
      {
         body = 3;
         target = strtol(Subject->name + strlen("Cheat Get Align Court "), &bad, 10);
      }
      else
      {
         strcpy(Subject->name, "Bad cheat code: bad office");
         ischeatcode = 0;
      }
      
      if (ischeatcode)
      {
         if (*bad)
         {
            strcpy(Subject->name, "Bad cheat code: bad office number");
            ischeatcode = 0;
         }
      }
      
      if (ischeatcode)
      {
         if (body == 0)
         {
            if ((target < 0) || (target >= 435))
            {
               sprintf(Subject->name, "Bad cheat code: House office %d bad", target);
               ischeatcode = 0;
            }
            else
               alignment = house[target];
         }
         else if (body == 1)
         {
            if ((target < 0) || (target >= 100))
            {
               sprintf(Subject->name, "Bad cheat code: Senate office %d bad", target);
               ischeatcode = 0;
            }
            else
               alignment = senate[target];
         }
         else if (body == 2)
         {
            if ((target < 0) || (target >= 4))
            {
               sprintf(Subject->name, "Bad cheat code: Executive office %d bad", target);
               ischeatcode = 0;
            }
            else
               alignment = exec[target];
         }
         else if (body == 3)
         {
            if ((target < 0) || (target >= 9))
            {
               sprintf(Subject->name, "Bad cheat code: Justice office %d bad", target);
               ischeatcode = 0;
            }
            else
               alignment = exec[target];
         }
         else
         {
            strcpy(Subject->name, "Bug: governing body out of bounds!");
            ischeatcode = 0;
         }
      }
      
      if (ischeatcode)
      {
         switch (alignment)
         {
            case ALIGN_ARCHCONSERVATIVE: strcpy(Subject->name, "Arch-Conservative"); break;
            case ALIGN_CONSERVATIVE: strcpy(Subject->name, "Conservative"); break;
            case ALIGN_MODERATE: strcpy(Subject->name, "Moderate"); break;
            case ALIGN_LIBERAL: strcpy(Subject->name, "Liberal"); break;
            case ALIGN_ELITELIBERAL: strcpy(Subject->name, "Elite Liberal"); break;
            case ALIGN_STALINIST: strcpy(Subject->name, "Stalinist"); break;
            default: strcpy(Subject->name, "Bug: alignment not recognized!"); break;
         }
         
         ischeatcode = 0; //Necessary or it will copy over the new name!
      }
   }
   
   
   //Optimize the character for recruitment
   if (strstr(Subject->name, "I Can Recruit"))
   {
      ischeatcode = 1;
      if (Subject->get_skill(SKILL_PERSUASION) > 0)
         Subject->set_skill(SKILL_PERSUASION, Subject->skill_cap(SKILL_PERSUASION, true));
      if (Subject->get_skill(SKILL_SEDUCTION) > 0)
         Subject->set_skill(SKILL_SEDUCTION, Subject->skill_cap(SKILL_SEDUCTION, true));
      if (Subject->get_skill(SKILL_PSYCHOLOGY) > 0)
         Subject->set_skill(SKILL_PSYCHOLOGY, Subject->skill_cap(SKILL_PSYCHOLOGY, true));
   }
   
   
   //Change the proper name of the character
   if (strstr(Subject->name, "Name Me"))
   {
      ischeatcode = 1;
      strcpy(Subject->propername, Subject->name + strlen("Cheat Name Me "));
   }
   
   
   //Remove all movies in development
   if (strstr(Subject->name, "Clear Movies"))
   {
      ischeatcode = 1;
      while (films.size() > 0)
         delete_and_remove(films, 0);
   }
   
   
   //Remove all movie characters
   if (strstr(Subject->name, "Clear Actors"))
   {
      ischeatcode = 1;
      while (movieactors.size() > 0)
         delete_and_remove(movieactors, 0);
   }
   
   
   //Remove all movie characters
   if (strstr(Subject->name, "Revive Actors"))
   {
      ischeatcode = 1;
      for (i = 0; i < movieactors.size(); i++)
         movieactors[i]->alive = 1;
   }
   
   
   if (strstr(Subject->name, "Script Movie"))
   {
      int movienumber = -1, influencevalue = -1;
      char MovieNumber[10], MovieInfluence[10];
      ischeatcode = 1;
      
      for (i = 0; i < 10; i++)
      {
         MovieNumber[i] = 0;
         MovieInfluence[i] = 0;
      }
      
      for (i = strlen("Cheat Script Movie "), j = 0; Subject->name[i] != ' '; i++, j++)
         MovieNumber[j] = Subject->name[i];
      movienumber = strtol(MovieNumber, &bad, 10);
      if (*bad)
      {
         ischeatcode = 0;
         sprintf(Subject->name, "Movie number %s not a number", MovieNumber);
      }
      
      if (ischeatcode)
      {
         for (i++, j = 0; (Subject->name[i] != ' ') && (Subject->name[i] != 0); i++, j++)
            MovieInfluence[j] = Subject->name[i];
         influencevalue = strtol(MovieInfluence, &bad, 10);
         if (*bad)
         {
            ischeatcode = 0;
            sprintf(Subject->name, "Movie invluence value %s not a number", MovieInfluence);
         }
      }
      
      if (ischeatcode)
      {
         ischeatcode = 0; //Placeholder in case we don't find it
         
         for (i = 0; i < films.size(); i++)
         {
            if (films[i]->identifier == movienumber)
            {
               ischeatcode = 1; //We found it!
               films[i]->liberalscriptediting += influencevalue;
               break;
            }
         }
         
         if (!ischeatcode)
            sprintf(Subject->name, "No movie with number %s", MovieNumber);
      }
   }
   
   
   //Changes movie frequency
   if (strstr(Subject->name, "Make Movies Frequent"))
   {
      ischeatcode = 1;
      moviefrequency = MOVIENUMBER_FREQUENT;
   }
   if (strstr(Subject->name, "Make Movies Common"))
   {
      ischeatcode = 1;
      moviefrequency = MOVIENUMBER_COMMON;
   }
   if (strstr(Subject->name, "Make Movies Uncommon"))
   {
      ischeatcode = 1;
      moviefrequency = MOVIENUMBER_UNCOMMON;
   }
   if (strstr(Subject->name, "Make Movies Rare"))
   {
      ischeatcode = 1;
      moviefrequency = MOVIENUMBER_RARE;
   }
   if (strstr(Subject->name, "Make Movies Exotic"))
   {
      ischeatcode = 1;
      moviefrequency = MOVIENUMBER_EXOTIC;
   }
   if (strstr(Subject->name, "Make Movies Never"))
   {
      ischeatcode = 1;
      moviefrequency = MOVIENUMBER_NEVER;
   }
   
   
   if (strstr(Subject->name, "Show Polls"))
   {
      ischeatcode = 1;
      cheat_show_pools = true;
   }
    
    //Creates a sleeper star or director.
    if (strstr(Subject->name, "Create") && (strstr(Subject->name, "Director") || strstr(Subject->name, "Star")))
    {
        int infil = 0;
        
       ischeatcode = 1;
        if (strstr(Subject->name, "Green"))
            infil = LCSrandom(10);
        else if (strstr(Subject->name, "White"))
            infil = 10 + LCSrandom(30);
        else if (strstr(Subject->name, "Yellow"))
            infil = 40 + LCSrandom(20);
        else if (strstr(Subject->name, "Magenta"))
            infil = 60 + LCSrandom(20);
        else if (strstr(Subject->name, "Red"))
            infil = 80 + LCSrandom(20);
        else
        {
            ischeatcode = 0;
            strcpy(Subject->name, "Bad star/director color!");
        }
        
        if (ischeatcode)
        {
            if (strstr(Subject->name, "Director"))
                MTAddCharacterThread(Subject, "Make Director", infil);
            if (strstr(Subject->name, "Star"))
                MTAddCharacterThread(Subject, "Make Star", infil);
        }
    }
    
    //Deletes a movie
    if (strstr(Subject->name, "Kill Movie"))
    {
        char MovieNumber[10];
        int movieindex = -1, i = 0, j = 0;
        
        ischeatcode = 1;
        
        for (i = strlen("Cheat Kill Movie "), j = 0; Subject->name[i] != ' '; i++, j++)
           MovieNumber[j] = Subject->name[i];
        
        movieindex = strtol(MovieNumber, &bad, 10);
        if (bad == NULL || *bad == '\0')
        {
            if ((movieindex < 0) || (movieindex >= films.size()))
            {
                ischeatcode = 0;
                sprintf(Subject->name, "No movie with number %d", movieindex);
            }
            else
                delete_and_remove(films, movieindex);
        }
        else
        {
            ischeatcode = 0;
            sprintf(Subject->name, "Kill Movie %s is not a number", MovieNumber);
        }
    }
    
    
    if (strstr(Subject->name, "Make Me LCS Leader"))
    {
       ischeatcode = 1;
        
        Subject->hireid = -1;
        Subject->flag &= ~CREATUREFLAG_LOVESLAVE;
        Subject->flag &= ~CREATUREFLAG_BRAINWASHED;
    }
    
    
    if (strstr(Subject->name, "Add Lobbies"))
    {
        ischeatcode = 1;
        
        initialize_lobbies(Subject->name + strlen("Cheat Add Lobbies "));
    }
    
    
    
    
    
    
    
    
    
    
    
    
   
   
   
   if (strstr(Subject->name, "Make Mary Sue"))
   {
      ischeatcode = 1;
      MTAddCharacterThread(Subject, "Make Mary Sue", 0);
      
   }
   
   if (strstr(Subject->name, "Make Me Mary Sue"))
   {
      ischeatcode = 1;
      for (i = 0; i < SKILLNUM; i++)
         Subject->set_skill(i, 20);
      for (i = 0; i < ATTNUM; i++)
         Subject->set_attribute(i, 10);
      Subject->juice = 1000;
   }
   
   if (strstr(Subject->name, "Test TV Leader"))
   {
      ischeatcode = 1;
      MTAddCharacterThread(Subject, "Test TV Leader", 0);
   }
   
   
   if (strstr(Subject->name, "Dissolve TV"))
   {
      ischeatcode = 1;
      terra_vitae_health = 0;
   }
   if (strstr(Subject->name, "Restore TV"))
   {
      ischeatcode = 1;
      terra_vitae_health = 12;
   }
      
   
   
   if (strstr(Subject->name, "Make City "))
   {
      ischeatcode = 1;
      sprintf(lcityname, "%s", Subject->name + strlen("Cheat Make City "));
   }
   
   
   
   
   //Finish up
   if (ischeatcode)
      strcpy(Subject->name, Subject->propername);
}

