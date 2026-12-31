/*

Copyright (c) 2002,2003,2004 by Tarn Adams                                            //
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
        This file was created by Chris Johnson (grundee@users.sourceforge.net)
        by copying code from game.cpp.
        To see descriptions of files and functions, see the list at
        the bottom of includes.h in the top src folder.
*/

#include <externs.h>

Skill::Skill(const std::string& inputXml)
{
   CMarkup xml;
   xml.SetDoc(inputXml);
   xml.FindElem();
   xml.IntoElem();

   while(xml.FindElem())
   {
      std::string tag = xml.GetTagName();

      if (tag == "associated_attribute")
         associated_attribute = atoi(xml.GetData());
      else if (tag == "skill")
         skill = atoi(xml.GetData());
      else if (tag == "value")
         value = min(atoi(xml.GetData()),MAXATTRIBUTE);
   }
}

string Skill::showXml() const
{
   CMarkup xml;
   xml.AddElem("skill");
   xml.IntoElem();
   xml.AddElem("associated_attribute", associated_attribute);
   xml.AddElem("skill", skill);
   xml.AddElem("value", min(value,MAXATTRIBUTE));

   return xml.GetDoc();
}

CreatureAttribute Skill::get_associated_attribute(int skill_type)
{
   // Initialize associated attribute
   switch(skill_type)
   {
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
   case SKILL_POWERS: // Terra Vitae addition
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
   case SKILL_MAGIC: // Terra Vitae addition
   case SKILL_BATTLESUIT: // Terra Vitae addition
   default:
      return ATTRIBUTE_INTELLIGENCE;
   }
}

/* returns the creature's maximum level in the given skill */
int Creature::skill_cap(int skill,bool use_juice) const
{
   //Terra Vitae: seduction can either be based on how personable you are (charisma), or how physically attractive you are (health)
    if(skill!=SKILL_SEDUCTION)
        return get_attribute(Skill::get_associated_attribute(skill),use_juice);
    else
       return max(get_attribute(ATTRIBUTE_HEALTH,true), get_attribute(ATTRIBUTE_CHARISMA,true));
}

std::string Skill::get_name(int skill_type)
{
   switch(skill_type)
   {
   case SKILL_HANDTOHAND:     return "Martial Arts";
   case SKILL_KNIFE:          return "Knife";
   case SKILL_SWORD:          return "Sword";
   case SKILL_THROWING:       return "Throwing";
   case SKILL_CLUB:           return "Club";
   case SKILL_AXE:            return "Axe";
   case SKILL_PISTOL:         return "Pistol";
   case SKILL_RIFLE:          return "Rifle";
   case SKILL_HEAVYWEAPONS:   return "Heavy Weapons";
   case SKILL_SHOTGUN:        return "Shotgun";
   case SKILL_SMG:            return "SMG";
   case SKILL_PERSUASION:     return "Persuasion";
   case SKILL_PSYCHOLOGY:     return "Psychology";
   case SKILL_SECURITY:       return "Security";
   case SKILL_DISGUISE:       return "Disguise";
   case SKILL_COMPUTERS:      return "Computers";
   case SKILL_LAW:            return "Law";
   case SKILL_TAILORING:      return "Tailoring";
   case SKILL_DRIVING:        return "Driving";
   case SKILL_WRITING:        return "Writing";
   case SKILL_MUSIC:          return "Music";
   case SKILL_ART:            return "Art";
   case SKILL_RELIGION:       return "Religion";
   case SKILL_SCIENCE:        return "Science";
   case SKILL_BUSINESS:       return "Business";
   case SKILL_STEALTH:        return "Stealth";
   case SKILL_TEACHING:       return "Teaching";
   case SKILL_STREETSENSE:    return "Street Sense";
   case SKILL_SEDUCTION:      return "Seduction";
   case SKILL_FIRSTAID:       return "First Aid";
   case SKILL_DODGE:          return "Dodge";
   case SKILL_MAGIC:          return "Magic"; // Terra Vitae addition
   case SKILL_POWERS:         return "Superpowers"; // Terra Vitae addition
   case SKILL_BATTLESUIT:     return "Battlesuit"; // Terra Vitae addition
   }
   return "Error Skill Name";
}

Attribute::Attribute(const std::string& inputXml)
{
   CMarkup xml;
   xml.SetDoc(inputXml);
   xml.FindElem();
   xml.IntoElem();

   while(xml.FindElem())
   {
      std::string tag = xml.GetTagName();

      if (tag == "attribute")
         attribute = atoi(xml.GetData());
      else if (tag == "value")
         value = min(atoi(xml.GetData()),MAXATTRIBUTE);
   }
}

string Attribute::showXml() const
{
   CMarkup xml;
   xml.AddElem("attribute");
   xml.IntoElem();
   xml.AddElem("attribute", attribute);
   xml.AddElem("value", min(value,MAXATTRIBUTE));

   return xml.GetDoc();
}

std::string Attribute::get_name(int attribute_type)
{
   switch(attribute_type)
   {
   case ATTRIBUTE_STRENGTH:      return "STR";
   case ATTRIBUTE_AGILITY:       return "AGI";
   case ATTRIBUTE_WISDOM:        return "WIS";
   case ATTRIBUTE_INTELLIGENCE:  return "INT";
   case ATTRIBUTE_HEART:         return "HRT";
   case ATTRIBUTE_HEALTH:        return "HLTH";
   case ATTRIBUTE_CHARISMA:      return "CHA";
   }
   return "Error Attribute Name";
}

Creature& Creature::operator=(const Creature& rhs)
{
   if (this != &rhs)
   {
      delete weapon;
      delete armor;
      delete_and_clear(clips);
      delete_and_clear(extra_throwing_weapons);
      copy(rhs);
   }
   return *this;
}

void Creature::copy(const Creature& org)
{
   for(int i=0;i<ATTNUM;i++)
      attributes[i]=org.attributes[i];
   for(int i=0;i<SKILLNUM;i++)
   {
      skills[i]=org.skills[i];
      skill_experience[i]=org.skill_experience[i];
   }
   for(int i=0;i<BODYPARTNUM;i++)
      wound[i]=org.wound[i];
   for(int i=0;i<SPECIALWOUNDNUM;i++)
      special[i]=org.special[i];
   for(int i=0;i<LAWFLAGNUM;i++)
      crimes_suspected[i]=org.crimes_suspected[i];
   if(org.weapon) weapon=new Weapon(*org.weapon);
   else weapon=NULL;
   if(org.armor) armor=new Armor(*org.armor);
   else armor=NULL;
   for(int i=0;i<len(org.extra_throwing_weapons);i++)
      extra_throwing_weapons.push_back(new Weapon(*org.extra_throwing_weapons[i]));
   for(int i=0;i<len(org.clips);i++)
      clips.push_back(new Clip(*org.clips[i]));
   strcpy(name,org.name);
   strcpy(propername,org.propername);
   gender_conservative=org.gender_conservative;
   gender_liberal=org.gender_liberal;
   squadid=org.squadid;
   age=org.age;
   birthday_month=org.birthday_month;
   birthday_day=org.birthday_day;
   exists=org.exists;
   align=org.align;
   alive=org.alive;
   type=org.type;
   type_idname=org.type_idname;
   infiltration=org.infiltration;
   animalgloss=org.animalgloss;
   specialattack=org.specialattack;
   clinic=org.clinic;
   dating=org.dating;
   hiding=org.hiding;
   secretmission=org.secretmission;
   trainingtime=org.trainingtime;
   trainingsubject=org.trainingsubject;
   sentence=org.sentence;
   confessions=org.confessions;
   deathpenalty=org.deathpenalty;
   joindays=org.joindays;
   deathdays=org.deathdays;
   id=org.id;
   hireid=org.hireid;
   meetings=org.meetings;
   forceinc=org.forceinc;
   stunned=org.stunned;
   has_thrown_weapon=org.has_thrown_weapon;
   money=org.money;
   juice=org.juice;
   income=org.income;
   blood=org.blood;
   heat=org.heat;
   location=org.location;
   worklocation=org.worklocation;
   cantbluff=org.cantbluff;
   base=org.base;
   activity=org.activity;
   carid=org.carid;
   is_driver=org.is_driver;
   pref_carid=org.pref_carid;
   pref_is_driver=org.pref_is_driver;
   flag=org.flag;
   dontname=org.dontname;
   prisoner=NULL; //Not copying prisoner.
}

Creature::~Creature()
{
   delete weapon;
   delete armor;
   delete_and_clear(clips);
   delete_and_clear(extra_throwing_weapons);
   if(prisoner)
   {
      int p;
      for(p=0;p<len(pool);p++)
         if(prisoner==pool[p]) { delete_and_remove(pool,p); break; }
   }
   // Clean up hostage situation
   stop_hauling_me();
}

bool Creature::kidnap_resistant() const
{
   switch(type)
   {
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
   // Terra Vitae creatures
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

bool Creature::reports_to_police() const
{
   switch(type)
   {
   case CREATURE_AGENT:
   case CREATURE_COP:
   case CREATURE_GANGUNIT:
   case CREATURE_SWAT:
   case CREATURE_SECRET_SERVICE:
   case CREATURE_DEATHSQUAD:
   case CREATURE_PRISONGUARD:
   case CREATURE_EDUCATOR:
   // Terra Vitae creatures
   case CREATURE_AMERINDIAN_POLICE:
   case CREATURE_SUPERHERO:
      return true;
   }
   return false;
}

bool Creature::is_lcs_sleeper() const
{
   return(alive && align==ALIGN_LIBERAL && clinic==0 &&
      dating==0 && hiding==0 && (flag & CREATUREFLAG_SLEEPER));
}

bool Creature::is_imprisoned() const
{
   return(alive && clinic==0 && dating==0 && hiding==0 && secretmission==0 &&
      !(flag & CREATUREFLAG_SLEEPER) &&
      ::location[this->location]->part_of_justice_system());
}

bool Creature::is_active_liberal() const
{
   return(alive && align==ALIGN_LIBERAL && clinic==0 && dating==0 &&
      hiding==0 && secretmission==0 && !(flag & CREATUREFLAG_SLEEPER) &&
      !::location[this->location]->part_of_justice_system());
}

bool Creature::canwalk() const
{
   if(!alive) return false;
   if((wound[BODYPART_LEG_RIGHT]&(WOUND_NASTYOFF|WOUND_CLEANOFF))
    &&(wound[BODYPART_LEG_LEFT]&(WOUND_NASTYOFF|WOUND_CLEANOFF))) return false;
   if(special[SPECIALWOUND_NECK]!=1||
      special[SPECIALWOUND_UPPERSPINE]!=1||
      special[SPECIALWOUND_LOWERSPINE]!=1) return false;
   return true;
}

void Creature::creatureinit()
{
   dontname=false;
   hireid=-1;
   worklocation=0;
   juice=0;
   flag=0;
   age=18+LCSrandom(40);
   gender_liberal = gender_conservative = LCSrandom(2) + 1;
   birthday_month=LCSrandom(12)+1;
   switch(birthday_month)
   {
	case 4:
	case 6:
	case 9:
	case 11:
      birthday_day=LCSrandom(30)+1;
      break;
	case 2:
      birthday_day=LCSrandom(28)+1;
		break;
   default:
      birthday_day=LCSrandom(31)+1;
      break;
   }
   carid=-1;
   is_driver=0;
   pref_carid=-1;
   pref_is_driver=0;
   id=curcreatureid++;
   joindays=0;
   deathdays=0;
   squadid=-1;
   cantbluff=0;
   location=0;
   base=0;
   activity.type=ACTIVITY_NONE;
   for(int i=0;i<LAWFLAGNUM;i++)
      crimes_suspected[i]=0;
   heat=0;
   confessions=0;
   clinic=0;
   dating=0;
   hiding=0;
   secretmission=0;
   trainingtime=0;
   trainingsubject=-1;
   specialattack=-1;
   animalgloss=ANIMALGLOSS_NONE;
   prisoner=NULL;
   alive=true;
   blood=100;
   stunned=0;
   for(int w=0;w<BODYPARTNUM;w++)wound[w]=0;
   weapon=NULL;
   has_thrown_weapon = false;
   armor=NULL;//new Armor(*armortype[getarmortype("ARMOR_CLOTHES")]); //Causes crash for global uniqueCreature -XML
   for(int a=0;a<ATTNUM;a++)
   {
      attributes[a].set_type(a);
      attributes[a].value=1;
   }
   int attnum=32;
   while(attnum>0)
   {
      int a=LCSrandom(ATTNUM);
      if(attributes[a].value<10)
      {
         attributes[a].value++;
         attnum--;
      }
   }
   for(int s=0;s<SKILLNUM;s++)
   {
      skills[s].set_type(s);
      skills[s].value=0;
      skill_experience[s]=0;
   }

   special[SPECIALWOUND_TEETH]=TOOTHNUM;
   special[SPECIALWOUND_RIGHTEYE]=1;
   special[SPECIALWOUND_LEFTEYE]=1;
   special[SPECIALWOUND_NOSE]=1;
   special[SPECIALWOUND_TONGUE]=1;
   special[SPECIALWOUND_RIGHTLUNG]=1;
   special[SPECIALWOUND_LEFTLUNG]=1;
   special[SPECIALWOUND_HEART]=1;
   special[SPECIALWOUND_LIVER]=1;
   special[SPECIALWOUND_STOMACH]=1;
   special[SPECIALWOUND_RIGHTKIDNEY]=1;
   special[SPECIALWOUND_LEFTKIDNEY]=1;
   special[SPECIALWOUND_SPLEEN]=1;
   special[SPECIALWOUND_RIBS]=RIBNUM;
   special[SPECIALWOUND_NECK]=1;
   special[SPECIALWOUND_UPPERSPINE]=1;
   special[SPECIALWOUND_LOWERSPINE]=1;
   forceinc=0;
   sentence=0;
   deathpenalty=0;
   money=0;
   income=0;
   exists=true;
   align=LCSrandom(3)-1;
   infiltration=0.0f;
   type=CREATURE_WORKER_JANITOR;
   type_idname="CREATURE_WORKER_JANITOR";
   meetings=0;
   strcpy(name,"Scruffy");
   strcpy(propername,"Scruffy");
}

Creature::Creature(const std::string& inputXml)
 : weapon(NULL), armor(NULL), prisoner(NULL)
{
   CMarkup xml;
   xml.SetDoc(inputXml);
   xml.FindElem();
   xml.IntoElem();

   int attributesi=0,skillsi=0,skill_experiencei=0,woundi=0,speciali=0,crimesi=0;
   while(xml.FindElem())
   {
      std::string tag = xml.GetTagName();

      if (tag == "attribute" && attributesi < ATTNUM)
         attributes[attributesi++] = Attribute(xml.GetSubDoc());
      else if (tag == "skill" && skillsi < SKILLNUM)
         skills[skillsi++] = Skill(xml.GetSubDoc());
      else if (tag == "skill_experience" && skill_experiencei < SKILLNUM)
         skill_experience[skill_experiencei++] = atoi(xml.GetData());
      else if (tag == "weapon")
      {
         Weapon w(xml.GetSubDoc());
         if (getweapontype(w.get_itemtypename()) != -1) //Check weapon is a valid type.
            give_weapon(w,NULL);
      }
      else if (tag == "armor")
      {
         armor = new Armor(xml.GetSubDoc());
         if (getarmortype(armor->get_itemtypename()) == -1) //Check armor is a valid type.
            delete_and_nullify(armor);
      }
      else if (tag == "name")
         strcpy(name,xml.GetData());
      else if (tag == "propername")
         strcpy(propername,xml.GetData());
      else if (tag == "gender_conservative")
         gender_conservative = atoi(xml.GetData());
      else if (tag == "gender_liberal")
         gender_liberal = atoi(xml.GetData());
      else if (tag == "squadid")
         squadid = atoi(xml.GetData());
      else if (tag == "age")
         age = atoi(xml.GetData());
      else if (tag == "birthday_month")
         birthday_month = atoi(xml.GetData());
      else if (tag == "birthday_day")
         birthday_day = atoi(xml.GetData());
      else if (tag == "exists")
         exists = atoi(xml.GetData());
      else if (tag == "align")
         align = atoi(xml.GetData());
      else if (tag == "alive")
         alive = atoi(xml.GetData());
      else if (tag == "type")
         type = atoi(xml.GetData());
      else if (tag == "type_idname")
         type_idname = xml.GetData();
      else if (tag == "infiltration")
         infiltration = atof(xml.GetData());
      else if (tag == "animalgloss")
         animalgloss = atoi(xml.GetData());
      else if (tag == "specialattack")
         specialattack = atoi(xml.GetData());
      else if (tag == "clinic")
         clinic = atoi(xml.GetData());
      else if (tag == "dating")
         dating = atoi(xml.GetData());
      else if (tag == "hiding")
         hiding = atoi(xml.GetData());
      else if (tag == "secretmission")
         secretmission = atoi(xml.GetData());
      else if (tag == "trainingtime")
         trainingtime = atoi(xml.GetData());
      else if (tag == "trainingsubject")
         trainingsubject = atoi(xml.GetData());
      else if (tag == "prisoner")
      {
         xml.IntoElem();
         prisoner = new Creature(xml.GetSubDoc());
         xml.OutOfElem();
      }
      else if (tag == "sentence")
         sentence = atoi(xml.GetData());
      else if (tag == "confessions")
         confessions = atoi(xml.GetData());
      else if (tag == "deathpenalty")
         deathpenalty = atoi(xml.GetData());
      else if (tag == "joindays")
         joindays = atoi(xml.GetData());
      else if (tag == "deathdays")
         deathdays = atoi(xml.GetData());
      else if (tag == "id")
         id = atoi(xml.GetData());
      else if (tag == "hireid")
         hireid = atoi(xml.GetData());
      else if (tag == "meetings")
         meetings = atoi(xml.GetData());
      else if (tag == "forceinc")
         forceinc = atoi(xml.GetData());
      else if (tag == "stunned")
         stunned = atoi(xml.GetData());
      else if (tag == "clip")
      {
         Clip* c = new Clip(xml.GetSubDoc());
         if (getcliptype(c->get_itemtypename()) != -1)
            clips.push_back(c);
         else
            delete c;
      }
      else if (tag == "has_thrown_weapon")
         has_thrown_weapon = atoi(xml.GetData());
      else if (tag == "money")
         money = atoi(xml.GetData());
      else if (tag == "juice")
         juice = atoi(xml.GetData());
      else if (tag == "income")
         income = atoi(xml.GetData());
      else if (tag == "wound" && woundi < BODYPARTNUM)
         wound[woundi++] = atoi(xml.GetData());
      else if (tag == "blood")
         blood = atoi(xml.GetData());
      else if (tag == "special" && speciali < SPECIALWOUNDNUM)
         special[speciali++] = atoi(xml.GetData());
      else if (tag == "crimes_suspected" && crimesi < LAWFLAGNUM)
         crimes_suspected[crimesi++] = atoi(xml.GetData());
      else if (tag == "heat")
         heat = atoi(xml.GetData());
      else if (tag == "location")
         location = atoi(xml.GetData());
      else if (tag == "worklocation")
         worklocation = atoi(xml.GetData());
      else if (tag == "cantbluff")
         cantbluff = atoi(xml.GetData());
      else if (tag == "base")
         base = atoi(xml.GetData());
      else if (tag == "activity")
      {
         xml.IntoElem();
         while(xml.FindElem())
         {
            tag = xml.GetTagName();
            if (tag == "type")
               activity.type = atoi(xml.GetData());
            else if (tag == "arg")
               activity.arg = atoi(xml.GetData());
            else if (tag == "arg2")
               activity.arg2 = atoi(xml.GetData());
         }
         xml.OutOfElem();
      }
      else if (tag == "carid")
         carid = atoi(xml.GetData());
      else if (tag == "is_driver")
         is_driver = atoi(xml.GetData());
      else if (tag == "pref_carid")
         pref_carid = atoi(xml.GetData());
      else if (tag == "pref_is_driver")
         pref_is_driver = atoi(xml.GetData());
      else if (tag == "flag")
         flag = atoi(xml.GetData());
      else if (tag == "dontname")
         dontname = atoi(xml.GetData());
   }
}

string Creature::showXml() const
{
   CMarkup xml;
   xml.AddElem("creature");
   xml.IntoElem();

   for(int i=0;i<ATTNUM;i++)
      xml.AddSubDoc(attributes[i].showXml());
   for(int i=0;i<SKILLNUM;i++)
      xml.AddSubDoc(skills[i].showXml());
   for(int i=0;i<SKILLNUM;i++)
      xml.AddElem("skill_experience", skill_experience[i]); //Bad, relies on their order in the xml file. -XML
   if(weapon) xml.AddSubDoc(weapon->showXml());
   if(armor) xml.AddSubDoc(armor->showXml());

   xml.AddElem("name", name);
   xml.AddElem("propername", propername);
   xml.AddElem("gender_conservative", gender_conservative);
   xml.AddElem("gender_liberal", gender_liberal);
   xml.AddElem("squadid", squadid);
   xml.AddElem("age", age);
   xml.AddElem("birthday_month", birthday_month);
   xml.AddElem("birthday_day", birthday_day);
   xml.AddElem("exists", exists);
   xml.AddElem("align", align);
   xml.AddElem("alive", alive);
   xml.AddElem("type", type);
   xml.AddElem("type_idname", type_idname);

   char buf[256];
   snprintf (buf, 255, "%f", infiltration);
   xml.AddElem("infiltration", buf);

   xml.AddElem("animalgloss", animalgloss);
   xml.AddElem("specialattack", specialattack);
   xml.AddElem("clinic", clinic);
   xml.AddElem("dating", dating);
   xml.AddElem("hiding", hiding);
   xml.AddElem("secretmission", secretmission);
   xml.AddElem("trainingtime", trainingtime);
   xml.AddElem("trainingsubject", trainingsubject);
   if(prisoner) //Should never be true when saving.
   {
      xml.AddElem("prisoner");
      xml.IntoElem();
      xml.AddSubDoc(prisoner->showXml());
      xml.OutOfElem();
   }
   xml.AddElem("sentence", sentence);
   xml.AddElem("confessions", confessions);
   xml.AddElem("deathpenalty", deathpenalty);
   xml.AddElem("joindays", joindays);
   xml.AddElem("deathdays", deathdays);
   xml.AddElem("id", id);
   xml.AddElem("hireid", hireid);
   xml.AddElem("meetings", meetings);
   xml.AddElem("forceinc", forceinc);
   xml.AddElem("stunned", stunned);
   for(int i=0;i<len(extra_throwing_weapons);i++)
      xml.AddSubDoc(extra_throwing_weapons[i]->showXml());
   for(int i=0;i<len(clips);i++)
      xml.AddSubDoc(clips[i]->showXml());
   xml.AddElem("has_thrown_weapon", has_thrown_weapon);
   xml.AddElem("money", money);
   xml.AddElem("juice", juice);
   xml.AddElem("income", income);
   for(int i=0;i<BODYPARTNUM;i++) //Bad, relies on their order in the xml file. -XML
      xml.AddElem("wound",wound[i]);
   xml.AddElem("blood", blood);
   for(int i=0;i<SPECIALWOUNDNUM;i++) //Bad, relies on their order in the xml file. -XML
      xml.AddElem("special",special[i]);
   for(int i=0;i<LAWFLAGNUM;i++) //Bad, relies on their order in the xml file. -XML
      xml.AddElem("crimes_suspected",crimes_suspected[i]);
   xml.AddElem("heat", heat);
   xml.AddElem("location", location);
   xml.AddElem("worklocation", worklocation);
   xml.AddElem("cantbluff", cantbluff);
   xml.AddElem("base", base);

   xml.AddElem("activity");
   xml.IntoElem();
   xml.AddElem("type",activity.type);
   // For a living prisoner this field is the address of the separately
   // saved interrogation record. It has no meaning in a new session.
   xml.AddElem("arg",(align==-1 && alive) ? 0L : activity.arg);
   xml.AddElem("arg2",activity.arg2);
   xml.OutOfElem();

   xml.AddElem("carid", carid);
   xml.AddElem("is_driver", is_driver);
   xml.AddElem("pref_carid", pref_carid);
   xml.AddElem("pref_is_driver", pref_is_driver);
   xml.AddElem("flag", flag);
   xml.AddElem("dontname", dontname);

   return xml.GetDoc();
}

int Creature::get_attribute(int attribute, bool usejuice) const
{
   int ret=attributes[attribute].value;

   // Special modifications to attributes based on age
   switch(attribute)
   {
   case ATTRIBUTE_STRENGTH:
      if(age<11)ret>>=1;     // Strength is lowest at the beginning and end of life
      else if(age<16)ret-=1;
      else if(age>70)ret-=6;
      else if(age>52)ret-=3;
      else if(age>35)ret-=1;
      break;
   case ATTRIBUTE_AGILITY:
      if(age>70)ret-=6;      // Agility is weakened with age
      else if(age>52)ret-=3;
      else if(age>35)ret-=1;
      break;
   case ATTRIBUTE_HEALTH:
      if(age<11)ret-=2;
      else if(age<16)ret-=1; // Physical immaturity weakens health
                             // Aging actually damages base health and eventually kills, so no aging effects here
      break;
   case ATTRIBUTE_CHARISMA:
      if(age<11)ret+=2;      // Lots of folks like kids
      else if(age<16)ret-=1; // Teenagers have communication difficulties and image issues
      else if(age>70)ret+=3; // Authority and experience in life then enhance Charisma with age
      else if(age>52)ret+=2;
      else if(age>35)ret+=1;
      break;
   case ATTRIBUTE_INTELLIGENCE:
      if(age<11)ret-=3;      // Experience enhances Intelligence with age
      else if(age<16)ret-=1;
      else if(age>70)ret+=3;
      else if(age>52)ret+=2;
      else if(age>35)ret+=1;
      break;
   case ATTRIBUTE_WISDOM:
      if(age<11)ret-=2;      // Experience grants Wisdom with age
      else if(age<16)ret-=1;
      else if(age>70)ret+=2;
      else if(age>52)ret+=1;
      break;
   case ATTRIBUTE_HEART:
      if(age<11)ret+=2;      // Experience saps Heart with age due to cynicism
      else if(age<16)ret+=1; // No wonder it's typically the young who are most Liberal...
      else if(age>70)ret-=2;
      else if(age>52)ret-=1;
      break;
   }

   // Physical stats want to know: Are you paralyzed?
   if(attribute==ATTRIBUTE_STRENGTH||
      attribute==ATTRIBUTE_AGILITY||
      attribute==ATTRIBUTE_HEALTH)
   {
      if(special[SPECIALWOUND_NECK]!=1||
         special[SPECIALWOUND_UPPERSPINE]!=1)
         ret=1;
      else if(special[SPECIALWOUND_LOWERSPINE]!=1)ret>>=2;
   }

   // Agility wants to know: Do you have legs?
   if(attribute==ATTRIBUTE_AGILITY)
   {
      int legok=2;
      if((wound[BODYPART_LEG_RIGHT] & WOUND_NASTYOFF)||
          (wound[BODYPART_LEG_RIGHT] & WOUND_CLEANOFF))legok--;
      if((wound[BODYPART_LEG_LEFT] & WOUND_NASTYOFF)||
          (wound[BODYPART_LEG_LEFT] & WOUND_CLEANOFF))legok--;

      if(legok==0)ret>>=2;
      else if(legok==1)ret>>=1;
   }

   // Charisma wants to know: How fucked up does your face look?
   if(attribute==ATTRIBUTE_CHARISMA)
   {
      long disfigs=0;
      if(special[SPECIALWOUND_TEETH]<TOOTHNUM)disfigs++;
      if(special[SPECIALWOUND_TEETH]<TOOTHNUM/2)disfigs++;
      if(special[SPECIALWOUND_TEETH]==0)disfigs++;
      if(special[SPECIALWOUND_RIGHTEYE]==0)disfigs+=2;
      if(special[SPECIALWOUND_LEFTEYE]==0)disfigs+=2;
      if(special[SPECIALWOUND_TONGUE]==0)disfigs+=3;
      if(special[SPECIALWOUND_NOSE]==0)disfigs+=3;

      ret-=disfigs;
   }

   // Finish now if not using juice to avoid bounds check.
   if(!usejuice)return ret;

   // Never use juice to increase stats for the opposite ideology!
   if(attribute==ATTRIBUTE_WISDOM && align!=ALIGN_CONSERVATIVE)usejuice=false;
   if(attribute==ATTRIBUTE_HEART  && align!=ALIGN_LIBERAL)usejuice=false;

   // Effects of juice on the character's attributes
   if(usejuice)
   {
      if(juice<=-50)ret=1; // Damn worthless
      else if(juice<=-10)ret=static_cast<int>(ret*0.6); // Society's dregs
      else if(juice<0)ret=static_cast<int>(ret*0.8);    // Punk
      else if(juice>=10)
      {
         if(juice<50)ret+=1; // Activist
         else if(juice<100)ret=static_cast<int>(ret*1.1+2); // Socialist Threat
         else if(juice<200)ret=static_cast<int>(ret*1.2+3); // Revolutionary
         else if(juice<500)ret=static_cast<int>(ret*1.3+4); // Urban Guerrilla
         else if(juice<1000)ret=static_cast<int>(ret*1.4+5); // Liberal Guardian
         else ret=static_cast<int>(ret*1.5+6); // Elite Liberal
      }

      // Debilitations for temporary injuries in attributes based
      // on physical appearance or performance, because people who
      // are bleeding all over are less strong, agile, and charismatic
      // it is also hard to think when you are in severe pain
      if(attribute==ATTRIBUTE_STRENGTH||
         attribute==ATTRIBUTE_AGILITY||
         attribute==ATTRIBUTE_CHARISMA||
         attribute==ATTRIBUTE_INTELLIGENCE)
      {
//         if(blood<=20)ret>>=2;
//         else if(blood<=50){ret>>=1;}
//         else if(blood<=75){ret*=3;ret>>=2;}
         ret = (int)((0.5 + (float)ret)*(float)blood/100.0);
      }
   }

   // Bounds check attributes
   if(ret<1) ret=1;
   if(ret>MAXATTRIBUTE) ret=MAXATTRIBUTE;

   return ret;
}

int Creature::roll_check(int skill)
{
   // This die rolling system (and the associated difficulty
   // ratings) is adapted from EABA, which uses a system of
   // rolling a number of six-sided dice equal to the ability
   // score divided by three. The top three dice are used,
   // the rest discarded. Finally, any additional points that
   // didn't divide evenly into creating a die contribute to
   // odd-shaped dice that don't exist in the real world. This
   // system gives diminishing returns for high skill levels.
   // EABA actually just adds the remainder to the die total,
   // but there are some statistical problems with that system.

   // It is not possible to roll above an 18 using this system.

   // It is possible to roll below a 3, if you don't have at
   // least 9 skill.

   int dice    = skill/3;
   int total   = 0;
   int roll[3] = {0,0,0};

   for(int i=0;i<dice+1;i++)
   {
      int newroll = 0;

      // Roll d6 for every three skill
      if(i<dice)
         newroll = LCSrandom(6)+1;
      // Partial dice for the remainder -- d3 for +1, d5 for +2
      else if(skill%3)
         newroll = LCSrandom((skill%3)*2+1)+1;

      // Keep the top three dice
      if(i<3)
         roll[i]=newroll;
      else
         for(int j=0;j<3;j++)
            if(newroll>roll[j])
            {
               int temp=roll[j];
               roll[j]=newroll;
               newroll=temp;
            }
   }

   for(int i=0;i<3;i++)
      total += roll[i];

   return total;
}

int Creature::attribute_roll(int attribute) const
{
   int return_value = roll_check(get_attribute(attribute,true));
   #ifdef SHOWMECHANICS
   mvaddstr(8,1," AttributeRoll(");
   addstr(Attribute::get_name(attribute));
   addstr(", Attribute Level ");
   addstr(get_attribute(attribute,true));
   addstr(", Outcome of ");
   addstr(return_value);
   addstr(")");

   getkey();
   #endif
   // Roll on the attribute value
   return return_value;
}

bool Creature::attribute_check(int attribute, int difficulty) const
{
   #ifdef SHOWMECHANICS
   mvaddstr(8,1," AttributeCheck(");
   addstr(Attribute::get_name(attribute));
   if(difficulty<21)
   {
      addstr(", Difficulty ");
      addstr(difficulty);
   }
   else addstr(", IMPOSSIBLE");
   addstr(")");

   getkey();
   #endif
   return(attribute_roll(attribute) >= difficulty);
}

int Creature::skill_roll(int skill) const
{
   // Take skill strength
   int skill_value = skills[skill].value;
   // plus the skill's associate attribute
   int attribute_value = get_attribute(skills[skill].get_attribute(),true);

   int adjusted_attribute_value;
   switch(skill)
   {
   // most attributes get halved when applied to skills, capped by relative skill level...
   default:
      adjusted_attribute_value = MIN(attribute_value/2, skill_value+3);
      break;
   // ...and some may be so specialized that they ignore attributes, instead counting skill double
   case SKILL_SECURITY:
      adjusted_attribute_value = skill_value;
      break;
   // ...and yet others are dependent on other attributes as well! (in Terra Vitae mod)
   case SKILL_SEDUCTION:
      adjusted_attribute_value=(4*attribute_value+2*get_attribute(ATTRIBUTE_HEALTH,true)+get_attribute(ATTRIBUTE_STRENGTH,true)+get_attribute(ATTRIBUTE_AGILITY,true))/8;
      break;
   }

   // add the adjusted attribute and skill to get the adjusted skill total
   // that will be rolled on
   int return_value = roll_check(skill_value + adjusted_attribute_value);

   // Special skill handling
   switch(skill)
   {
   // Skills that cannot be used if zero skill:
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
      if(skills[skill].value == 0)
      {
         return_value = 0; // Automatic failure
         break;
      }
      break;
   // Skills that should depend on clothing:
   case SKILL_STEALTH:
      {
         float stealth = get_armor().get_stealth_value();
         for (int i=1; i < get_armor().get_quality();i++) stealth *= 0.8;
         if (get_armor().is_damaged()) stealth *= 0.5;

         return_value *= stealth;
         return_value /= 2;
         // Shredded clothes get you no stealth.
         if (get_armor().get_quality() > get_armor().get_quality_levels())
            return_value = 0;
      }
      break;
   case SKILL_SEDUCTION:
   case SKILL_PERSUASION:
      break;
   // Unique disguise handling
   case SKILL_DISGUISE:
      {
         // Check for appropriate uniform
         char uniformed = hasdisguise(*this);

         // Ununiformed disguise checks automatically fail
         if(!uniformed) { return_value = 0; break; }
         // reduce effectiveness for 'partial' uniforms (police uniforms when trespassing)
         else { if(uniformed==2) return_value>>=1; }

         // Bloody, damaged clothing hurts disguise check
         if(get_armor().is_bloody()) { return_value>>=1; }
         if(get_armor().is_damaged()) { return_value>>=1; }

         // Carrying corpses or having hostages is very bad for disguise
         if(prisoner!=NULL) { return_value>>=2; break; }
      }
   }
   #ifdef SHOWMECHANICS
   mvaddstr(8,1," SkillRoll(");
   addstr(Skill::get_name(skill));
   addstr(", Skill Value ");
   addstr(skills[skill].value);
   addstr(", ");
   if(return_value==0)
      addstr("automatic failure");
   else
   {
      addstr("Adjusted Attribute Value ");
      addstr(adjusted_attribute_value);
      addstr(", Outcome of ");
      addstr(return_value);
   }
   addstr(")");

   getkey();
   #endif
   return return_value;
}

bool Creature::skill_check(int skill, int difficulty) const
{
   #ifdef SHOWMECHANICS
   mvaddstr(8,1," SkillCheck(");
   addstr(Skill::get_name(skill));
   if(difficulty<21)
   {
      addstr(", Difficulty ");
      addstr(difficulty);
   }
   else addstr(", IMPOSSIBLE");
   addstr(")");

   getkey();
   #endif
   return(skill_roll(skill)>=difficulty);
}

void Creature::stop_hauling_me()
{
   for(int p=0;p<len(pool);p++) if(pool[p]->prisoner==this) pool[p]->prisoner=NULL;
}

void Creature::train(int trainedskill, int experience, int upto)
{
   // Do we allow animals to gain skills? Right now, yes
   //if(animalgloss==ANIMALGLOSS_ANIMAL)return;

   // Don't give experience if already maxed out or requested to give none
   if(skill_cap(trainedskill,true)<=skills[trainedskill].value || upto<=skills[trainedskill].value || experience==0)
      return;
   // Skill gain scaled by ability in the area
   skill_experience[trainedskill]+=max(1,static_cast<int>(experience * skill_cap(trainedskill,false) / 6.0));

   int abovenextlevel;
   // only allow gaining experience on the new level if it doesn't put us over a level limit
   if (skills[trainedskill].value >= (upto - 1) ||
       skills[trainedskill].value >= (skill_cap(trainedskill,true) - 1))
     abovenextlevel = 0;
   else
     abovenextlevel = 50 + 5*(1+skills[trainedskill].value); // enough skill points to get halfway through the next skill level

   skill_experience[trainedskill] = min(skill_experience[trainedskill], 100 + 10*skills[trainedskill].value + abovenextlevel);

}

void Creature::skill_up()
{
   for(int s=0;s<SKILLNUM;s++)
   {
      while(skill_experience[s]>=100+10*skills[s].value&&
            skills[s].value<skill_cap(s,true))
      {
         skill_experience[s]-=100+10*skills[s].value;
         skills[s].value++;
      }
      if(skills[s].value==skill_cap(s,true))
         skill_experience[s]=0;
   }
}

bool Creature::enemy() const
{
   if(align==ALIGN_CONSERVATIVE)
      return true;
   else if(type==CREATURE_COP && align==ALIGN_MODERATE)
   {
      for(int i=0;i<len(pool);i++)
         if(pool[i]==this)
            return false;
      return true;
   }
   else return false;
}

/* turns a creature into a conservative */
void conservatise(Creature &cr)
{
   if(cr.align==ALIGN_LIBERAL && cr.juice>0)cr.juice=0;

   cr.align=ALIGN_CONSERVATIVE;

   switch(cr.type)
   {
   case CREATURE_WORKER_FACTORY_UNION:
      strcpy(cr.name,"Ex-Union Worker");
      break;
   case CREATURE_JUDGE_LIBERAL:
      strcpy(cr.name,"Jaded Liberal Judge");
      break;
   }
}

/* turns a creature into a liberal */
void liberalize(Creature &cr,bool rename)
{
   if(cr.align==ALIGN_CONSERVATIVE && cr.juice>0)cr.juice=0;

   cr.align=ALIGN_LIBERAL;

   if(cr.id == uniqueCreatures.CEO().id)
      uniqueCreatures.newCEO();
   else if (uniqueCreatures.TV_Leader_state == UNIQUECREATURE_ALIVE)
   {
      if (cr.id == uniqueCreatures.TV_Leader().id)
      {
         if (uniqueCreatures.TV_Leader().flag & CREATUREFLAG_SLEEPER)
            uniqueCreatures.TV_Leader_state = UNIQUECREATURE_ALIVE;
         else
            uniqueCreatures.TV_Leader_state = UNIQUECREATURE_LIBERAL;         
      }
   }
   
   if(rename)
      switch(cr.type)
   {
      case CREATURE_WORKER_FACTORY_NONUNION:
         strcpy(cr.name,"New Union Worker");
         break;
      case CREATURE_JUDGE_CONSERVATIVE:
         strcpy(cr.name,"Enlightened Judge");
         break;
   }
   
   adjust_lobby_influence(cr.type, 6);
    creature_adjust_army_strength(cr.type, ALIGN_LIBERAL);
}

/* gives a CCS member a cover name */
void nameCCSMember(Creature &cr)
{
   if(cr.get_armor().get_itemtypename()=="ARMOR_CIVILLIANARMOR")
      strcpy(cr.name,"Elite Security");
   else if(cr.get_armor().get_itemtypename()=="ARMOR_ARMYARMOR")
      strcpy(cr.name,"Soldier");
   else if(cr.get_armor().get_itemtypename()=="ARMOR_HEAVYARMOR")
      strcpy(cr.name,"CCS Heavy");
   else if(cr.get_weapon().get_itemtypename()=="WEAPON_SHOTGUN_PUMP"||LCSrandom(2))
      switch(LCSrandom(7))
      {
         case 0:strcpy(cr.name,"Country Boy");break;
		 case 1:strcpy(cr.name,"Good ol' Boy");break;
		 case 2:strcpy(cr.name,"Hick");break;
		 case 3:strcpy(cr.name,"Hillbilly");break;
		 case 4:strcpy(cr.name,"Redneck");break;
         case 5:strcpy(cr.name,"Rube");break;
         case 6:strcpy(cr.name,"Yokel");break;
      }
   else
      switch(LCSrandom(10))
      {
      case 0: strcpy(cr.name,"Biker");break;
      case 1: strcpy(cr.name,"Transient");break;
      case 2: strcpy(cr.name,"Crackhead");break;
      case 3: strcpy(cr.name,"Fast Food Worker");break;
      case 4: strcpy(cr.name,"Telemarketer");break;
      case 5: strcpy(cr.name,"Office Worker");break;
      case 6: strcpy(cr.name,"Mailman");break;
      case 7: strcpy(cr.name,"Musician");break;
      case 8: strcpy(cr.name,"Hairstylist");break;
	  case 9: strcpy(cr.name,"Bartender");break;
      }
}

/* are they interested in talking about the issues? */
bool Creature::talkreceptive() const
{
   switch(type)
   {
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
   default: return false;
   }
}

/* are the characters close enough in age to date? */
bool Creature::can_date(const Creature &a) const
{
#ifndef ZEROMORAL
   // Assume age appropriate for animals, tanks, etc.
   // (use other restrictions for these, like humorous rejections)
   if(animalgloss || a.animalgloss) return true;
   // Prohibit anyone 10 or younger
   if(age<11 || a.age<11) return false;
   // Allow 11-15 year olds only if the other partner is
   // within 4 years age difference - Terra Vitae had this as 11-17 year olds but the age of consent in most states is 16
   if(age<16 || a.age<16) return DIFF(age,a.age)<5; // Terra Vitae had this as age 18 but the age of consent in most states is 16
#endif
   // Allow anyone 16 or older - Terra Vitae had this as age 18 but the age of consent in most states is 16
   return true;
}

void Creature::die()
{
   alive=0,blood=0;
   if(id==uniqueCreatures.CEO().id)
      uniqueCreatures.newCEO();
   if(id==uniqueCreatures.President().id)
   {
      strcpy(oldPresidentName, execname[EXEC_PRESIDENT]);
      promoteVP();
      uniqueCreatures.newPresident();
   }
   if (uniqueCreatures.TV_Leader_state != UNIQUECREATURE_DEAD)
   {
      if (id == uniqueCreatures.TV_Leader().id)
      {
         //Will be used daily to check for death of TV leader.
         uniqueCreatures.TV_Leader_state = UNIQUECREATURE_DEAD;
      }
   }
   
   adjust_lobby_influence(type, -4 * align);
    creature_adjust_army_strength(type, -align);
}


Creature &UniqueCreatures::Supervillain(int index)
{
   switch (index)
   {
      case 0: return Supervillain1_;
      case 1: return Supervillain2_;
      case 2: return Supervillain3_;
      default: return Supervillain1_;
   }
}


void UniqueCreatures::initialize()
{
   newCEO();
   newPresident();
   TV_Leader_Death();
   
   Supervillain1_ID = -1;
   Supervillain1_Type = -1;
   Evil_Plan_1_Status = EVIL_PLAN_NONEXISTENT;
   Supervillain1_Type = SUPERVILLAIN_TYPE_NOVILLAIN;
   Villain_Alignment_1 = 0;
   Secret_Base_1_Explored = 0;
   Supervillain2_ID = -1;
   Supervillain2_Type = -1;
   Evil_Plan_2_Status = EVIL_PLAN_NONEXISTENT;
   Supervillain2_Type = SUPERVILLAIN_TYPE_NOVILLAIN;
   Villain_Alignment_2 = 0;
   Secret_Base_2_Explored = 0;
   Supervillain3_ID = -1;
   Supervillain3_Type = -1;
   Evil_Plan_3_Status = EVIL_PLAN_NONEXISTENT;
   Supervillain3_Type = SUPERVILLAIN_TYPE_NOVILLAIN;
   Villain_Alignment_3 = 0;
   Secret_Base_3_Explored = 0;
}


void UniqueCreatures::newCEO()
{
   makecreature(CEO_,CREATURE_CORPORATE_CEO);
   CEO_ID=CEO_.id,CEO_state=UNIQUECREATURE_ALIVE;
}

void UniqueCreatures::newPresident()
{
   makecreature(Pres_, CREATURE_POLITICIAN);
   Pres_ID=Pres_.id,Pres_state=UNIQUECREATURE_ALIVE,Pres_.dontname=true;
   //Turn into President (not just random pol)
   std::string pres_name=execname[EXEC_PRESIDENT];
   strcpy(Pres_.name,"President "+pres_name.substr(pres_name.find(' ')+1));
   strcpy(Pres_.propername,execname[EXEC_PRESIDENT]);
   switch(exec[EXEC_PRESIDENT])
   { // we don't do anything for ALIGN_ARCHCONSERVATIVE or ALIGN_CONSERVATIVE so having them here is unnecessary
   case ALIGN_MODERATE:
      Pres_.align=ALIGN_MODERATE;
      Pres_.set_attribute(ATTRIBUTE_WISDOM,Pres_.get_attribute(ATTRIBUTE_WISDOM,false)/2);
      Pres_.set_attribute(ATTRIBUTE_HEART,Pres_.get_attribute(ATTRIBUTE_WISDOM,false));
      break;
   case ALIGN_LIBERAL:
   case ALIGN_ELITELIBERAL:
      Pres_.align=ALIGN_LIBERAL;
      Pres_.set_attribute(ATTRIBUTE_HEART,Pres_.get_attribute(ATTRIBUTE_WISDOM,false));
      Pres_.set_attribute(ATTRIBUTE_WISDOM,1);
      break;
   }
}


Creature &UniqueCreatures::FindTVLeader()
{
   int i, j;
   
   for (i = 0; i < pool.size(); i++)
   {
      if (pool[i]->type == CREATURE_TERRAVITAE_LEADER)
         return *pool[i];
   }
   
   //If not in the LCS, then is someone dating her?
   for (i = 0; i < date.size(); i++)
   {
      for (j = 0; j < date[i]->date.size(); j++)
      {
         if (date[i]->date[j]->type == CREATURE_TERRAVITAE_LEADER)
            return *date[i]->date[j];
      }
   }
   
   //How about a recruitment meeting?
   for (i = 0; i < recruit.size(); i++)
   {
      if (recruit[i]->recruit->type == CREATURE_TERRAVITAE_LEADER)
         return *recruit[i]->recruit;
   }
   
   //If we haven't gotten here, return the basic TV leader.
   return TV_Leader_;
}


void UniqueCreatures::TV_Leader_Death()
{
   int kill_terra_vitae = 0;
   
   //Note: this function normally runs if the Terra Vitae leader is dead, but it is also run at the beginning of the game to initialize the Terra Vitae founder.
   
   //Function first determines if the global variable vivian_pines_spawned has been set. If it hasn't, then the TV leader isn't dead, but has never been spawned in the first place. Ergo we need to create her (the default TV founder is Vivian Pines).
   if (vivian_pines_spawned)
   {
      //If we're in here, then the TV leader genuinely has died, so we need to see if there is an applicable replacement.
      
      //Look for an LCS member to succeed the Terra Vitae leader. This person must have more juice more than the highest juice individual in Terra Vitae not in the LCS.
      int minjuice = 100 + terra_vitae_juice;
      int i, j, besttv, bestjuice, newtype;
      
       //Cap minjuice, so that it is still possible to succeed TV leader if TV itself is at 900+ juice.
       
       if (minjuice > ((400 + terra_vitae_juice) / 2))
           minjuice = ((400 + terra_vitae_juice) / 2);
       
      for (i = 0, besttv = -1, bestjuice = minjuice; i < pool.size(); i++)
      {
         if (pool[i]->juice > bestjuice)
         {
            if ((pool[i]->type == CREATURE_TERRAVITAE_AGENT) || (pool[i]->type == CREATURE_TERRAVITAE_STUDENT) || (pool[i]->type == CREATURE_TERRAVITAE_SPOUSE) || (pool[i]->type == CREATURE_SUPERHERO))
            {
               if (pool[i]->alive)
               {
                  //We found one!
                  besttv = i;
                  bestjuice = pool[i]->juice;
               }
            }
         }
      }
      
      if (besttv >= 0)
      {
         erase();
         set_color(COLOR_WHITE, COLOR_BLACK, 1);
         move(2, 0);
         addstr("Your liberal ", gamelog);
         addstr(pool[besttv]->name, gamelog);
         addstr(" has succeeded ", gamelog);
         addstr(TV_Leader_.name, gamelog);
         addstr(" as leader of Terra Vitae!", gamelog);
         if (!(pool[besttv]->flag & CREATUREFLAG_SLEEPER))
            TV_Leader_state = UNIQUECREATURE_LIBERAL;
         else
            TV_Leader_state = UNIQUECREATURE_ALIVE;
         pool[besttv]->type = CREATURE_TERRAVITAE_LEADER;
         getch();
         return;
      }
      
      //We've gotten here; nobody in the LCS is eligible (yet).
      if (terra_vitae_juice < 200)
         kill_terra_vitae = 1; //Not enough juice for a new leader! Prepare to kill Terra Vitae!
      else
      {
         terra_vitae_juice -= (1 + LCSrandom(200));
         if (terra_vitae_juice < 0)
         {
            terra_vitae_juice = 0;
            kill_terra_vitae = 1;
         }
      }
      
      if (kill_terra_vitae) //Did not find a suitable successor. One more search through the LCS!
      {
         for (i = 0, besttv = -1, bestjuice = 100; i < pool.size(); i++)
         {
            if (pool[i]->juice > bestjuice)
            {
               if ((pool[i]->type == CREATURE_TERRAVITAE_AGENT) || (pool[i]->type == CREATURE_TERRAVITAE_STUDENT) || (pool[i]->type == CREATURE_TERRAVITAE_SPOUSE) || (pool[i]->type == CREATURE_SUPERHERO))
               {
                  if (pool[i]->alive)
                  {
                     //We found one!
                     besttv = i;
                     bestjuice = pool[i]->juice;
                  }
               }
            }
         }
         
         //Phew! We found one! Terra Vitae lives on through the LCS!
         if (besttv >= 0)
         {
            erase();
            move(2, 0);
            addstr("Your liberal ", gamelog);
            addstr(pool[besttv]->name, gamelog);
            addstr(" has succeeded ", gamelog);
            addstr(TV_Leader_.name, gamelog);
            addstr(" as leader of Terra Vitae!", gamelog);
            if (!(pool[besttv]->flag & CREATUREFLAG_SLEEPER))
               TV_Leader_state = UNIQUECREATURE_LIBERAL;
            else
               TV_Leader_state = UNIQUECREATURE_ALIVE;
            pool[besttv]->type = CREATURE_TERRAVITAE_LEADER;
            getch();
            return;
         }
      }
      else
      {
         //Terra Vitae promotes one of their own from their non-LCS ranks.
         char FormerTVLeaderName[200];
         strcpy(FormerTVLeaderName, TV_Leader_.name);
         erase();
         move(2, 0);
         makecreature(TV_Leader_, CREATURE_TERRAVITAE_LEADER);
         TV_Leader_ID = TV_Leader_.id;
         TV_Leader_state = UNIQUECREATURE_ALIVE;
         addstr(TV_Leader_.name, gamelog);
         addstr(" has succeeded ", gamelog);
         addstr(FormerTVLeaderName, gamelog);
         addstr("as leader of Terra Vitae!", gamelog);
         getch();
         return;
      }
      
      //We're here. Terra Vitae disintigrates due to having no leader.
      erase();
      move(2, 0);
      addstr("Terra Vitae has nobody with the courage or the grace to continue its quest.", gamelog);
      getch();
      TV_Leader_state = UNIQUECREATURE_DEAD;
      terra_vitae_juice = 0;
      terra_vitae_health = 0;
      for (i = 0, j = 0; i < pool.size(); i++)
      {
         switch (pool[i]->type)
         {
            case CREATURE_TERRAVITAE_AGENT: newtype = CREATURE_VETERAN; break;
            case CREATURE_TERRAVITAE_STUDENT: newtype = CREATURE_COLLEGESTUDENT; break;
            case CREATURE_TERRAVITAE_SPOUSE: newtype = CREATURE_POLITICALACTIVIST; break;
            default: newtype = -1; break;
         }
         
         if (newtype >= 0)
         {
            pool[i]->type = newtype;
            j++;
            if (j >= 15)
               j = 0;
            move(2 + j, 0);
            addstr(pool[i]->name, gamelog);
            addstr(" is now just a(n) ", gamelog);
            addstr(pool[i]->get_type_name(), gamelog);
            getch();
         }
      }
      
      return;
   }
   else
   {
      //We just started the game. The Terra Vitae founder is Vivian Pines (unless specified otherwise somewhere).
      //So we make her.
      
      makecreature(TV_Leader_, CREATURE_TERRAVITAE_LEADER);
      TV_Leader_ID = TV_Leader_.id;
      TV_Leader_state = UNIQUECREATURE_ALIVE;
      
      strcpy(TV_Leader_.name, "Vivian Pines");
      strcpy(TV_Leader_.propername, "Vivian Pines");
      TV_Leader_.dontname = true;
      TV_Leader_.gender_liberal = TV_Leader_.gender_conservative = GENDER_FEMALE;
      
      TV_Leader_.set_attribute(ATTRIBUTE_AGILITY, 10);
      TV_Leader_.set_attribute(ATTRIBUTE_CHARISMA, 8);
      TV_Leader_.set_attribute(ATTRIBUTE_HEALTH, 10);
      TV_Leader_.set_attribute(ATTRIBUTE_HEART, 7);
      TV_Leader_.set_attribute(ATTRIBUTE_INTELLIGENCE, 10);
      TV_Leader_.set_attribute(ATTRIBUTE_STRENGTH, 7);
      TV_Leader_.set_attribute(ATTRIBUTE_WISDOM, 10);

      TV_Leader_.juice = 100;
      TV_Leader_.age = 24;
      
      TV_Leader_.set_skill(SKILL_DODGE, 7);
      TV_Leader_.set_skill(SKILL_KNIFE, 6);
      TV_Leader_.set_skill(SKILL_LAW, 3);
      TV_Leader_.set_skill(SKILL_HANDTOHAND, 5);
      TV_Leader_.set_skill(SKILL_PISTOL, 4);
      TV_Leader_.set_skill(SKILL_RELIGION, 3);
      TV_Leader_.set_skill(SKILL_RIFLE, 4);
      TV_Leader_.set_skill(SKILL_SCIENCE, 8);
      TV_Leader_.set_skill(SKILL_SEDUCTION, 6);
      TV_Leader_.set_skill(SKILL_SWORD, 6);
      TV_Leader_.set_skill(SKILL_TEACHING, 5);
      TV_Leader_.set_skill(SKILL_WRITING, 4);
      TV_Leader_.set_skill(SKILL_MAGIC, 0);
      TV_Leader_.set_skill(SKILL_POWERS, 0);

      Weapon neww(*weapontype[getweapontype("WEAPON_DAISHO")]);
      TV_Leader_.give_weapon(neww,NULL);
      
      vivian_pines_spawned = 1;
      
      return;
   }
   
   //We shouldn't be able to get here.
   addstr("Vivian Pines has submitted a report to the dev team: UniqueCreatures::TV_Leader_Death() is buggy!");
   getch();
   return;
}


int UniqueCreatures::Get_Supervillain_Index(int sourceid, bool islocation)
{
   int i = 0, counter = 0;
   
   if (islocation)
   {
      for (i = 0; i < location.size(); i++)
      {
         if (i == sourceid)
            return counter;
         else if (location[i]->type == SITE_EVIL_SUPERVILLAIN)
            counter++;
      }
   }
   else
   {
      if (Supervillain1_ID == sourceid)
         return 0;
      else if (Supervillain2_ID == sourceid)
         return 1;
      else if (Supervillain3_ID == sourceid)
         return 2;
   }
   
   addstr("UniqueCreatures::Get_Supervillain_Index: error reached end of array!");
   getch();
   exit(1);
}


int UniqueCreatures::Get_Supervillain_Type(int index)
{
   if (index == 0)
      return Supervillain1_Type;
   else if (index == 1)
      return Supervillain2_Type;
   else if (index == 2)
      return Supervillain3_Type;
   else
   {
      addstr("UniqueCreatures::Get_Supervillain_Type: index ");
      addstr(index);
      addstr(" bad");
      getch();
      exit(1);
   }
}


bool UniqueCreatures::Supervillain_Type_Represented(int villaintype)
{
   if ((Supervillain1_Type == villaintype) && (Evil_Plan_1_Status > EVIL_PLAN_NONEXISTENT))
      return true;
   else if ((Supervillain2_Type == villaintype) && (Evil_Plan_2_Status > EVIL_PLAN_NONEXISTENT))
      return true;
   else if ((Supervillain3_Type == villaintype) && (Evil_Plan_3_Status > EVIL_PLAN_NONEXISTENT))
      return true;
   else
      return false;
}


int UniqueCreatures::Can_Defeat_NEC()
{
   if (Secret_Base_1_Explored && Secret_Base_2_Explored && Secret_Base_3_Explored)
      return 1;
   else
      return 0;
}


UniqueCreatures::UniqueCreatures(const std::string& inputXml)
{
   CMarkup xml;
   xml.SetDoc(inputXml);
   xml.FindElem();
   xml.IntoElem();

   while(xml.FindElem())
   {
      std::string tag = xml.GetTagName();

      if (tag == "CEO" || tag == "Pres" || tag == "TV_Leader" || tag == "Supervillain1_" || tag == "Supervillain2_" || tag == "Supervillain3_")
      {
         xml.IntoElem();
         xml.FindElem();
         if(tag == "CEO")
            CEO_ = Creature(xml.GetSubDoc());
         else if (tag == "Pres")
            Pres_ = Creature(xml.GetSubDoc());
         else if (tag == "TV_Leader")
            TV_Leader_ = Creature(xml.GetSubDoc());
         else if (tag == "Supervillain1_")
            Supervillain1_ = Creature(xml.GetSubDoc());
         else if (tag == "Supervillain2_")
            Supervillain2_ = Creature(xml.GetSubDoc());
         else if (tag == "Supervillain3_")
            Supervillain3_ = Creature(xml.GetSubDoc());
         xml.OutOfElem();
      }
      else if (tag == "CEO_ID")
         CEO_ID = atoi(xml.GetData());
      else if (tag == "CEO_state")
         CEO_state = atoi(xml.GetData());
      else if (tag == "Pres_ID")
         Pres_ID = atoi(xml.GetData());
      else if (tag == "Pres_state")
         Pres_state = atoi(xml.GetData());
      else if (tag == "TV_Leader_ID")
         TV_Leader_ID = atoi(xml.GetData());
      else if (tag == "TV_Leader_state")
         TV_Leader_state = atoi(xml.GetData());
      
      else if (tag == "Supervillain1_ID")
         Supervillain1_ID = atoi(xml.GetData());
      else if (tag == "Supervillain1_Type")
         Supervillain1_Type = atoi(xml.GetData());
      else if (tag == "Evil_Plan_1_Status")
         Evil_Plan_1_Status = atoi(xml.GetData());
      else if (tag == "Villain_Alignment_1")
         Villain_Alignment_1 = atoi(xml.GetData());
      else if (tag == "Villain_Base_1")
         Villain_Base_1 = atoi(xml.GetData());
      else if (tag == "Secret_Base_1_Explored")
         Secret_Base_1_Explored = atoi(xml.GetData());
      
      else if (tag == "Supervillain2_ID")
         Supervillain2_ID = atoi(xml.GetData());
      else if (tag == "Supervillain2_Type")
         Supervillain2_Type = atoi(xml.GetData());
      else if (tag == "Evil_Plan_2_Status")
         Evil_Plan_2_Status = atoi(xml.GetData());
      else if (tag == "Villain_Alignment_2")
         Villain_Alignment_2 = atoi(xml.GetData());
      else if (tag == "Villain_Base_2")
         Villain_Base_2 = atoi(xml.GetData());
      else if (tag == "Secret_Base_2_Explored")
         Secret_Base_2_Explored = atoi(xml.GetData());
      
      else if (tag == "Supervillain3_ID")
         Supervillain3_ID = atoi(xml.GetData());
      else if (tag == "Supervillain3_Type")
         Supervillain3_Type = atoi(xml.GetData());
      else if (tag == "Evil_Plan_3_Status")
         Evil_Plan_3_Status = atoi(xml.GetData());
      else if (tag == "Villain_Alignment_3")
         Villain_Alignment_3 = atoi(xml.GetData());
      else if (tag == "Villain_Base_3")
         Villain_Base_3 = atoi(xml.GetData());
      else if (tag == "Secret_Base_3_Explored")
         Secret_Base_3_Explored = atoi(xml.GetData());
      
      else
      {
         addstr("UniqueCreatures::UniqueCreatures: failed to load unique creature data tag ");
         addstr(tag);
         getch();
      }

   }
}

string UniqueCreatures::showXml() const
{
   CMarkup xml;
   xml.AddElem("uniquecreatures");
   xml.IntoElem();
   xml.AddElem("CEO_ID", CEO_ID);
   xml.AddElem("CEO_state", CEO_state);
   xml.AddElem("CEO");
   xml.AddChildSubDoc(CEO_.showXml());
   xml.AddElem("Pres_ID", CEO_ID);
   xml.AddElem("Pres_state", CEO_state);
   xml.AddElem("Pres");
   xml.AddChildSubDoc(Pres_.showXml());
   xml.AddElem("TV_Leader_ID", (int) TV_Leader_ID);
   xml.AddElem("TV_Leader_state", TV_Leader_state);
   xml.AddElem("TV_Leader");
   xml.AddChildSubDoc(TV_Leader_.showXml());
   xml.AddElem("Supervillain1_ID", Supervillain1_ID);
   xml.AddElem("Supervillain1_Type", Supervillain1_Type);
   xml.AddElem("Evil_Plan_1_Status", Evil_Plan_1_Status);
   xml.AddElem("Villain_Alignment_1", Villain_Alignment_1);
   xml.AddElem("Villain_Base_1", Villain_Base_1);
   xml.AddElem("Supervillain1_");
   xml.AddChildSubDoc(Supervillain1_.showXml());
   xml.AddElem("Supervillain2_ID", Supervillain2_ID);
   xml.AddElem("Supervillain2_Type", Supervillain2_Type);
   xml.AddElem("Evil_Plan_2_Status", Evil_Plan_2_Status);
   xml.AddElem("Villain_Alignment_2", Villain_Alignment_2);
   xml.AddElem("Villain_Base_2", Villain_Base_2);
   xml.AddElem("Supervillain2_");
   xml.AddChildSubDoc(Supervillain2_.showXml());
   xml.AddElem("Supervillain3_ID", Supervillain3_ID);
   xml.AddElem("Supervillain3_Type", Supervillain3_Type);
   xml.AddElem("Evil_Plan_3_Status", Evil_Plan_3_Status);
   xml.AddElem("Villain_Alignment_3", Villain_Alignment_3);
   xml.AddElem("Villain_Base_3", Villain_Base_3);
   xml.AddElem("Supervillain3_");
   xml.AddChildSubDoc(Supervillain3_.showXml());
   
   return xml.GetDoc();
}

void UniqueCreatures::Advance_Evil_Plan(int index, char canseethings)
{
   int i = 0, evilplanvalue = 0;
   
   if (index == 0)
      evilplanvalue = Evil_Plan_1_Status;
   else if (index == 1)
      evilplanvalue = Evil_Plan_2_Status;
   else if (index == 2)
      evilplanvalue = Evil_Plan_3_Status;
   
   if (evilplanvalue == EVIL_PLAN_NONEXISTENT)
   {
      Create_Supervillain(index);
      evilplanvalue = EVIL_PLAN_TMINUSTHREEMONTHS;
   }
   else if (evilplanvalue == EVIL_PLAN_TMINUSONEMONTH)
   {
      evilplanvalue = EVIL_PLAN_TMINUSTHREEMONTHS;
      
      if (index == 0)
         CompleteEvilPlan(&Supervillain1_, Supervillain1_Type, Villain_Alignment_1, canseethings);
      else if (index == 1)
         CompleteEvilPlan(&Supervillain2_, Supervillain2_Type, Villain_Alignment_2, canseethings);
      else
         CompleteEvilPlan(&Supervillain3_, Supervillain3_Type, Villain_Alignment_3, canseethings);
   }
   else
      evilplanvalue++;
   
   if (index == 0)
      Evil_Plan_1_Status = evilplanvalue;
   else if (index == 1)
      Evil_Plan_2_Status = evilplanvalue;
   else if (index == 2)
      Evil_Plan_3_Status = evilplanvalue;
}


void UniqueCreatures::Create_Supervillain(int index)
{
   Creature *Supervillain = 0;
   int villaintype = SUPERVILLAIN_TYPE_NOVILLAIN, villainalign = 0;
   char TempName[20];
   
   if (index == 0)
      Supervillain = &Supervillain1_;
   else if (index == 1)
      Supervillain = &Supervillain2_;
   else if (index == 2)
      Supervillain = &Supervillain3_;
   
   makecreature(*Supervillain, CREATURE_SUPERVILLAIN);
   if (index == 0)
      Supervillain1_ID = Supervillain->id;
   else if (index == 1)
      Supervillain2_ID = Supervillain->id;
   else if (index == 2)
      Supervillain3_ID = Supervillain->id;
   
   while (villaintype == SUPERVILLAIN_TYPE_NOVILLAIN)
      villaintype = LCSrandom(SUPERVILLAINTYPENUM);
   
   if (index == 0)
      Supervillain1_Type = villaintype;
   else if (index == 1)
      Supervillain2_Type = villaintype;
   else if (index == 2)
      Supervillain3_Type = villaintype;
   
   //Alignment: one in four supervillains will be Stalinist; otherwise they will be arch-conservative. However, C+ supervillains and S supervillains will cooperate to bring about constitutional ammendments!
   if (LCSrandom(4) == 0)
      villainalign = ALIGN_STALINIST;
   else
      villainalign = ALIGN_ARCHCONSERVATIVE;
   if (index == 0)
      Villain_Alignment_1 = villainalign;
   else if (index == 1)
      Villain_Alignment_2 = villainalign;
   else if (index == 2)
      Villain_Alignment_3 = villainalign;
   
   switch (villaintype)
   {
      case SUPERVILLAIN_TYPE_CRIMELORD:
         make_super(Supervillain, 2, 4, 2, 2, 1, 0, -1);
         if (LCSrandom(2) == 0)
         {
            if ((Supervillain->gender_conservative == GENDER_FEMALE) && (LCSrandom(4)))
            {
               Armor a(*armortype[getarmortype("ARMOR_EXPENSIVEDRESS")]);
               Supervillain->give_armor(a,NULL);
            }
            else
            {
               Armor a(*armortype[getarmortype("ARMOR_EXPENSIVESUIT")]);
               Supervillain->give_armor(a,NULL);
            }
         }
         break;
      case SUPERVILLAIN_TYPE_MILITARY:
         make_super(Supervillain, 2, 5, 0, 1, 0, 3, -1);
         if(Supervillain->get_armor().get_itemtypename() != "ARMOR_BATTLESUIT")
         {
            Armor a(*armortype[getarmortype("ARMOR_HEAVYARMOR")]);
            Supervillain->give_armor(a,NULL);
         }
         break;
      case SUPERVILLAIN_TYPE_SORCERY:
         make_super(Supervillain, 2, 0, 0, 0, 4, 0, -1);
         break;
      case SUPERVILLAIN_TYPE_SCIENCE:
         make_super(Supervillain, 2, 1, 2, 3, 0, 3, -1);
         if((Supervillain->get_armor().get_itemtypename()=="ARMOR_COSTUME") || (Supervillain->get_armor().get_itemtypename()=="ARMOR_CLOTHES"))
         {
            Armor a(*armortype[getarmortype("ARMOR_LABCOAT")]);
            Supervillain->give_armor(a,NULL);
         }
         break;
      case SUPERVILLAIN_TYPE_CORPORATE:
         make_super(Supervillain, 2, 3, 0, 1, 1, 0, -1);
         if (LCSrandom(2) == 0)
         {
            if ((Supervillain->gender_conservative == GENDER_FEMALE) && (LCSrandom(4)))
            {
               Armor a(*armortype[getarmortype("ARMOR_EXPENSIVEDRESS")]);
               Supervillain->give_armor(a,NULL);
            }
            else
            {
               Armor a(*armortype[getarmortype("ARMOR_EXPENSIVESUIT")]);
               Supervillain->give_armor(a,NULL);
            }
         }
         break;
      case SUPERVILLAIN_TYPE_MUTANT:
         make_super(Supervillain, 2, 1, 2, 3, 0, 0, -1);
         break;
      case SUPERVILLAIN_TYPE_ALIEN:
         make_super(Supervillain, 2, 1, 1, 3, 0, 2, -1); //Should have advanced tech, but hard to implement in LCS
         break;
      default:
         addstr("UniqueCreatures::Create_Supervillain: supervillain type ");
         addstr(villaintype);
         addstr(" bad");
         getch();
         exit(1);
   }
   
   //Name our supervillain
   switch (villaintype)
   {
      case SUPERVILLAIN_TYPE_CRIMELORD:
         firstname(TempName, Supervillain->gender_liberal);
         sprintf(Supervillain->name, "Boss %s", TempName);
         break;
      case SUPERVILLAIN_TYPE_MILITARY:
         lastname(TempName, true);
         switch (LCSrandom(3))
      {
         case 0: sprintf(Supervillain->name, "General %s", TempName); break;
         case 1: sprintf(Supervillain->name, "Admiral %s", TempName); break;
         case 2: sprintf(Supervillain->name, "Commander %s", TempName); break;
      }
         break;
      case SUPERVILLAIN_TYPE_SORCERY:
         lastname(TempName, true);
         switch (LCSrandom(5))
      {
         case 0: sprintf(Supervillain->name, "Dark Lord %s", TempName); break;
         case 1: sprintf(Supervillain->name, "Master %s", TempName); break;
         case 2: sprintf(Supervillain->name, "Dark Master %s", TempName); break;
         case 3: sprintf(Supervillain->name, "Summoner %s", TempName); break;
         case 4: sprintf(Supervillain->name, "Necromancer %s", TempName); break;
      }
         break;
      case SUPERVILLAIN_TYPE_SCIENCE:
         firstname(TempName, Supervillain->gender_liberal);
         sprintf(Supervillain->name, "Dr. %s", TempName);
         break;
      case SUPERVILLAIN_TYPE_CORPORATE:
         lastname(TempName, true);
         switch (LCSrandom(2))
      {
         case 0: sprintf(Supervillain->name, "Director %s", TempName); break;
         case 1: sprintf(Supervillain->name, "CEO %s", TempName); break;
      }
         break;
      case SUPERVILLAIN_TYPE_MUTANT: Supervillain->namecreature(); break;
      case SUPERVILLAIN_TYPE_ALIEN:
         firstname(TempName, Supervillain->gender_liberal);
         switch (LCSrandom(4))
      {
         case 0: sprintf(Supervillain->name, "Star General %s", TempName); break;
         case 1: sprintf(Supervillain->name, "Star Admiral %s", TempName); break;
         case 2: sprintf(Supervillain->name, "Star Commander %s", TempName); break;
         case 3: sprintf(Supervillain->name, "Invader %s", TempName); break;
      }
         break;
      default:
         addstr("UniqueCreatures::Create_Supervillain: bad villain type assigned ");
         addstr(villaintype);
         getch();
         exit(1);
   }
   strcpy(Supervillain->propername, Supervillain->name);
}


int UniqueCreatures::Foil_Evil_Plan(int index)
{
   int prevvillainsremaining = (Secret_Base_1_Explored == 0) + (Secret_Base_2_Explored == 0) + (Secret_Base_3_Explored == 0);
   int newvillainsremaining = prevvillainsremaining;
   
   if (index == 0)
   {
      Supervillain1_Type = SUPERVILLAIN_TYPE_NOVILLAIN;
      Evil_Plan_1_Status = EVIL_PLAN_NONEXISTENT;
      if (Secret_Base_1_Explored == 0)
      {
         Secret_Base_1_Explored = 1;
         newvillainsremaining--;
      }
   }
   else if (index == 1)
   {
      Supervillain2_Type = SUPERVILLAIN_TYPE_NOVILLAIN;
      Evil_Plan_2_Status = EVIL_PLAN_NONEXISTENT;
      if (Secret_Base_2_Explored == 0)
      {
         Secret_Base_2_Explored = 1;
         newvillainsremaining--;
      }
   }
   else
   {
      Supervillain3_Type = SUPERVILLAIN_TYPE_NOVILLAIN;
      Evil_Plan_3_Status = EVIL_PLAN_NONEXISTENT;
      if (Secret_Base_3_Explored == 0)
      {
         Secret_Base_3_Explored = 1;
         newvillainsremaining--;
      }
   }
   
   CheckMovieInspiration(100, GENRE_SUPERHERO, VIEW_LIBERALCRIMESQUAD, VIEW_SUPERHUMANS, ALIGN_ELITELIBERAL, INSPIRATION_SUPERVILLAINDEFEAT, -1, true);
   
   if (newvillainsremaining == prevvillainsremaining)
      return -1; //Signifies no secrets exposed
   else
      return newvillainsremaining;
}


int UniqueCreatures::Recall_Evil_Plan_Status(int index)
{
   if (index == 0)
      return Evil_Plan_1_Status;
   else if (index == 1)
      return Evil_Plan_2_Status;
   else
      return Evil_Plan_3_Status;
}


const char* Creature::heshe() const
{  // subject pronoun (nominative case)
   switch(gender_liberal)
   {
   case GENDER_MALE: return "he";
   case GENDER_FEMALE: return "she";
   default: return "xe"; // Elite Liberal gender-neutral pronoun... it is pronounced "zee" rhyming with "he" and "she"
   // see http://homepage.ntlworld.com/jonathan.deboynepollard/FGA/sex-neutral-pronouns.html (great reference on this)
   // or http://en.wiktionary.org/wiki/xe or http://en.wikipedia.org/wiki/Gender-specific_and_gender-neutral_pronouns#Summary (wiki references)
   // or http://genderneutralpronoun.wordpress.com/about/alice/xe/ (examples of it being used in text)

   // full conjugation of "xe"/"xyr"/"xem" (the "x"es are pronounced like "z"s):
   // subject prononoun (nominative case):          xe      (pronounced "zee" rhyming with "he" and "she")
   // pronominal adjective (possessive determiner): xyr     (pronounced "zur" rhyming with "her")
   // object pronoun (oblique case);                xem     (pronounced "zem" rhyming with "them")
   // possessive pronoun:                           xyrs    (pronounced "zurz" rhyming with "hers")
   // reflexive pronoun:                            xemself (pronounced "zemself" rhyming with "themself")

   // public schools in Vancouver, British Columbia in Canada officially use these pronouns:
   // http://news.nationalpost.com/2014/06/17/vancouver-school-boards-genderless-pronouns-not-likely-to-stick-if-history-is-any-indication/
   }
}

const char* Creature::hisher() const
{  // pronominal adjective (possessive determiner)
   switch(gender_liberal)
   {
   case GENDER_MALE: return "his";
   case GENDER_FEMALE: return "her";
   default: return "xyr"; // Elite Liberal gender-neutral pronoun... it is pronounced "zur" rhyming with "her"
   // see http://homepage.ntlworld.com/jonathan.deboynepollard/FGA/sex-neutral-pronouns.html (great reference on this)
   // or http://en.wiktionary.org/wiki/xyr or http://en.wikipedia.org/wiki/Gender-specific_and_gender-neutral_pronouns#Summary (wiki references)
   // or http://genderneutralpronoun.wordpress.com/about/alice/xe/ (examples of it being used in text)

   // the possessive pronoun is based on this pronominal adjective in all standard third-person pronouns (so "xyrs" is correct):
   // his -> his, her -> hers, their -> theirs, and likewise xyr -> xyrs... just add "s" at the end if it doesn't already have an "s" at the end
   }
}
const char* Creature::himher() const
{  // object pronoun (oblique case)
   switch(gender_liberal)
   {
   case GENDER_MALE: return "him";
   case GENDER_FEMALE: return "her";
   default: return "xem"; // Elite Liberal gender-neutral pronoun... it is pronounced "zem" rhyming with "them"
   // see http://homepage.ntlworld.com/jonathan.deboynepollard/FGA/sex-neutral-pronouns.html (great reference on this)
   // or http://en.wiktionary.org/wiki/xem or http://en.wikipedia.org/wiki/Gender-specific_and_gender-neutral_pronouns#Summary (wiki references)
   // or http://genderneutralpronoun.wordpress.com/about/alice/xe/ (examples of it being used in text)

   // the reflexive pronoun is based on this object pronoun in all standard third-person pronouns (so "xemself" is correct):
   // him -> himself, her -> herself, them -> themselves, it -> itself, one -> oneself, and likewise xem -> xemself... just add "self" unless plural in which case add "selves"

   // some people mistakenly use xyrself instead of xemself but this is wrong as it doesn't follow the pattern used by ALL standard third-person pronouns,
   // instead following the first-and-second-person pronoun pattern (my -> myself, your -> yourself/yourselves, our -> ourselves, thy -> thyself, and likewise xyr -> xyrself)
   }
}

Weapon& Creature::weapon_none()
{
   static Weapon unarmed(*weapontype[getweapontype("WEAPON_NONE")]);
   return unarmed;
}

Weapon& Creature::weapon_magic()
{
   static Weapon magic(*weapontype[getweapontype("WEAPON_MAGIC")]);
   return magic;
}

Weapon& Creature::weapon_powers()
{
   static Weapon powers(*weapontype[getweapontype("WEAPON_POWERS")]);
   return powers;
}

Weapon& Creature::weapon_suit()
{
   static Weapon battlesuit(*weapontype[getweapontype("WEAPON_BATTLESUIT")]);
   return battlesuit;
}

Armor& Creature::armor_none()
{
   static Armor naked(*armortype[getarmortype("ARMOR_NONE")]);
   return naked;
}

Weapon& Creature::get_weapon() const
{
    //Terra Vitae: modified to account for magic
   if (!is_unarmed())
       return *weapon;
    else if (get_skill(SKILL_MAGIC) > get_skill(SKILL_POWERS))
        return weapon_magic();
    else if (get_skill(SKILL_MAGIC) < get_skill(SKILL_POWERS))
        return weapon_powers();
    else if (get_skill(SKILL_POWERS) > 0)
        return weapon_powers();
   else if (get_armor().get_itemtypename() == "ARMOR_BATTLESUIT")
       return weapon_suit();
   else
      return weapon_none();
}

bool Creature::will_do_ranged_attack(bool force_ranged,bool force_melee) const
{
   if(weapon) //Is the creature armed?
   {
      bool reload_allowed = can_reload();
      return weapon->get_attack(force_ranged,force_melee,reload_allowed) //Any attacks possible under circumstances?
          && weapon->get_attack(force_ranged,force_melee,reload_allowed)->ranged //Is the attacked ranged?
          && (!weapon->get_attack(force_ranged,force_melee,reload_allowed)->uses_ammo //Does it not use ammo
              || weapon->get_ammoamount() != 0);                                      //or does it have ammo?

   }
   else return false;
}

bool Creature::can_reload() const
{
   //return len(clips); //Can not be sure creature only has appropriate clips.
   for(int i=0;i<len(clips);i++)
      if(get_weapon().acceptable_ammo(*clips[i])) return true;
   return false;
}

bool Creature::will_reload(bool force_ranged, bool force_melee) const
{
   return get_weapon().uses_ammo()      //Does it use ammo?
       &&!get_weapon().get_ammoamount() //Is it out of ammo?
        &&can_reload()                  //Is reloading possible?
        &&get_weapon().get_attack(force_ranged,force_melee,false) //Is there an appropriate attack for the situation?
        &&get_weapon().get_attack(force_ranged,force_melee,false)->uses_ammo; //Does the attack need ammo?

}

bool Creature::reload(bool wasteful)
{
   if(get_weapon().uses_ammo()&&len(clips)
      &&(wasteful||get_weapon().get_ammoamount()==0))
   {
      bool r=weapon->reload(*clips.front());
      if(clips.front()->empty())
         delete_and_remove(clips,0);
      return r;
   }
   else return false;
}

bool Creature::ready_another_throwing_weapon()
{
   bool r=false;
   if(len(extra_throwing_weapons))
   {
      weapon=extra_throwing_weapons.front()->split(1);
      if(extra_throwing_weapons.front()->empty())
         delete_and_remove(extra_throwing_weapons,0);
      r=true;
   }
   has_thrown_weapon=false;
   return r;
}

int Creature::count_clips() const
{
   int sum=0;
   for(int i=0;i<len(clips);i++)
      sum+=clips[i]->get_number();
   return sum;
}

bool Creature::take_clips(Item& clip, int number)
{
   if(clip.is_clip())
      return take_clips(static_cast<Clip&>(clip),number); //cast -XML
   else return false;
}

bool Creature::take_clips(Clip& clip, int number)
{
   if(number+count_clips()>=9) number=9-count_clips();
   if(number>clip.get_number()) number=clip.get_number();
   if(number>0&&get_weapon().acceptable_ammo(clip))
   {
      Clip* c=clip.split(number);
      clips.push_back(c);
      return true;
   }
   else return false;
}

bool Creature::take_clips(const ClipType& ct, int number)
{
   Clip c(ct,number);
   return take_clips(c,number);
}

void Creature::give_weapon(Weapon& w, vector<Item*>* lootpile)
{
   if(weapon&&!w.empty())
   {
      if(weapon->is_throwable()&&weapon->is_same_type(w))
      {
         int take_number=10-count_weapons();
         if(take_number>0)
            extra_throwing_weapons.push_back(w.split(1));
      }
      else
      {
         if(!lootpile)
         {
            delete weapon;
            delete_and_clear(extra_throwing_weapons);
         }
         else
         {
            lootpile->push_back(weapon);
            while(len(extra_throwing_weapons))
            {
               lootpile->push_back(extra_throwing_weapons.back());
               extra_throwing_weapons.pop_back();
            }
         }
         weapon=w.split(1);
         if(!lootpile)
         {
            for(int i=len(clips)-1;i>=0;i--)
            {
               if(!weapon->acceptable_ammo(*clips[i]))
                  delete_and_remove(clips,i);
            }
         }
         else
         {
            for(int i=len(clips)-1;i>=0;i--)
            {
               if(!weapon->acceptable_ammo(*clips[i]))
               {
                  lootpile->push_back(clips[i]);
                  clips.erase(clips.begin()+i);
               }
            }
         }
      }
   }
   else if(!w.empty())
   {
      drop_weapons_and_clips(lootpile);
      weapon=w.split(1);
   }
}

void Creature::give_weapon(const WeaponType& wt, vector<Item*>* lootpile)
{
   Weapon w(wt);
   give_weapon(w,lootpile);
}

void Creature::drop_weapons_and_clips(vector<Item*>* lootpile)
{
   has_thrown_weapon=false;
   if(weapon)
   {
      if(lootpile) lootpile->push_back(weapon);
      else delete weapon;
      weapon=NULL;
   }
   while(len(extra_throwing_weapons))
   {
      if(lootpile) lootpile->push_back(extra_throwing_weapons.back());
      else delete extra_throwing_weapons.back();
      extra_throwing_weapons.pop_back();
   }
   while(len(clips))
   {
      if(lootpile) lootpile->push_back(clips.back());
      else delete clips.back();
      clips.pop_back();
   }
}

void Creature::drop_weapon(vector<Item*>* lootpile)
{
   if(len(extra_throwing_weapons))
      has_thrown_weapon=true;
   if(weapon)
   {
      if(lootpile) lootpile->push_back(weapon);
      else delete weapon;
      weapon=NULL;
   }
}

int Creature::count_weapons() const
{
   int sum=0;
   if(weapon) sum++;
   for(int i=0;i<len(extra_throwing_weapons);i++)
      sum+=extra_throwing_weapons[i]->get_number();
   return sum;
}

void Creature::give_armor(Armor& a, vector<Item*>* lootpile)
{
   if(!a.empty())
   {
      strip(lootpile);
      armor=a.split(1);
   }
}

void Creature::give_armor(const ArmorType& at, vector<Item*>* lootpile)
{
   Armor a(at);
   give_armor(a,lootpile);
}

void Creature::strip(vector<Item*>* lootpile)
{
   if(armor)
   {
      if(!lootpile) delete armor;
      else lootpile->push_back(armor);
      armor=NULL;
   }
}

string Creature::get_weapon_string(int subtype) const
{
   string r;
   if(is_armed())
   {
      if (is_unarmed())
         r = get_weapon().get_name(subtype);
      else
      {
         r = weapon->get_name(subtype);
         if(weapon->uses_ammo())
            r += " (" + tostring(weapon->get_ammoamount()) + "/" + tostring(count_clips()) + ")";
         else if(weapon->is_throwable())
            r += " (1/" + tostring(count_weapons()-1) + ")"; // -1 so not to count weapon in hands.
      }
   }
   else if(len(extra_throwing_weapons))
   {
      r = extra_throwing_weapons[0]->get_name(subtype);
      r += " (0/" + tostring(count_weapons()) + ")";
   }
   else r = "None";
   return r;
}

bool Creature::weapon_is_concealed() const
{
   if (is_armed())
   {
      return get_armor().conceals_weapon(get_weapon());
   }
   else
      return true;
}


void Creature::set_liberal_death(int deathclass)
{
   int p;
   
   deathtype = deathclass;
   
   for (p = 0; p < pool.size(); p++)
   {
      if (pool[p]->hireid == id)
         pool[p]->set_liberal_death(deathclass);
   }
}


bool Creature::is_indecent()
{
   if (is_naked())
      return true;
   else if (get_armor().get_itemtypename()=="ARMOR_SWIM")
   {
      if (law[LAW_SEXUALFREEDOM]==-2) //Oppressive sexual freedom laws consider athletics to be indecent
         return true;
      else if (gender_conservative==GENDER_FEMALE)
      {
         if (law[LAW_WOMEN] < 0) //Women not allowed to publically be athletic
            return true;
         else
            return false;
      }
      else
         return false;
   }
   else
      return false;
}


int Creature::get_aim_preference()
{
   return getcreaturetype(type_idname)->aim_preference_;
}


/* TERRA VITAE: adjusts the creature array based on supervillain type */
void adjust_creature_array_by_supervillain(int *Array, int type)
{
   switch (type)
   {
      case SUPERVILLAIN_TYPE_CRIMELORD:
         Array[CREATURE_GANGMEMBER] += 50;
         Array[CREATURE_MAFIA_GOON] += 50;
         Array[CREATURE_MAFIA_HITMAN] += 15;
         Array[CREATURE_MAFIA_LADY] += 15;
         Array[CREATURE_MAFIA_DON] += 5;
         Array[CREATURE_AGENCYASSASSIN] += 10;
         break;
      case SUPERVILLAIN_TYPE_MILITARY:
         Array[CREATURE_SOLDIER] += 100;
         Array[CREATURE_MILITARYOFFICER] += 30;
         Array[CREATURE_DEATHSQUAD] += 10; //Laws are always at C+ (or S) here!
         Array[CREATURE_POWERSOLDIER] += 10;
         Array[CREATURE_AGENT] += 10;
         Array[CREATURE_AGENCYASSASSIN] += 5;
         break;
      case SUPERVILLAIN_TYPE_SORCERY:
         Array[CREATURE_GENETIC] += 50;
         Array[CREATURE_PRIEST] += 20;
         break;
      case SUPERVILLAIN_TYPE_SCIENCE:
         Array[CREATURE_GENETIC] += 100;
         Array[CREATURE_SCIENTIST_LABTECH] += 40;
         Array[CREATURE_SCIENTIST_EMINENT] += 20;
         Array[CREATURE_EDUCATOR] += 20;
         Array[CREATURE_POWERSOLDIER] += 10;
         break;
      case SUPERVILLAIN_TYPE_MUTANT:
         Array[CREATURE_MUTANT] += 40;
         Array[CREATURE_GENETIC] += 50;
         Array[CREATURE_SCIENTIST_LABTECH] += 20;
         Array[CREATURE_SCIENTIST_EMINENT] += 10;
         break;
      case SUPERVILLAIN_TYPE_ALIEN:
         Array[CREATURE_GENETIC] += 50;
         Array[CREATURE_POWERSOLDIER] += 25;
         Array[CREATURE_AGENT] += 20;
         Array[CREATURE_PRIEST] += 20;
         break;
      default:
         break;
   }
}


void creature_adjust_army_strength(int creaturetype, int direction)
{
    int armycolor = -1;
    
    for (int a = 0; a < revolutionary_armies.size(); a++)
    {
        if (revolutionary_armies[a]->Creatures[creaturetype])
        {
            armycolor = get_army_alignment_color(a);
            
            if ((armycolor == COLOR_GREEN) || (armycolor == COLOR_CYAN) || (armycolor == COLOR_BLUE))
                revolutionary_armies[a]->strength += direction;
        }
    }
}
