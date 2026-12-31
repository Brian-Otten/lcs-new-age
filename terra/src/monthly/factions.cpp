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


//To be included in <factions.h>


enum faction_power
{
   FACTION_POWER_DESTITUE, //Members of this faction can normally be assumed to be unarmed because they cannot afford weapons. Example: the homeless
   FACTION_POWER_CIVILIAN, //Members are civilians armed with civilian weapons and training. Example: armed citizens
   FACTION_POWER_ORGANIZATIONAL, //As above, but standards are set on weapons and training to ensure everyone has some minimum amount. Example: corporate mercenaries
   FACTION_POWER_GOVERNMENTAL, //Faction has professional, combat-ready forces akin to a police force, but isn't armed on the scale of an army or military organization. Example: the police
   FACTION_POWER_MILITARY, //Combat forces have military-grade equipment, training, and leadership. Example: the army
   FACTION_POWER_SUPERHUMAN, //The faction relies on superhuman powers or people who can duplicate powers through superhuman training or equipment. Example: the League of Freedom
   FACTION_POWER_COMBINED, //Combat forces combine ground, air, and naval strike forces of military grade: the right weapons for the right job. Example: the navy
   FACTION_POWER_NATURAL, //The faction can call upon the awesome forces of nature when it needs weapons. Example: the Circle of Grand Shamans
   FACTIONPOWERSCALENUM
};


enum faction_expense
{
   FACTION_EXPENSE_IMMATERIAL, //This faction does not use or depend on material resources. No in-game examples yet.
   FACTION_EXPENSE_HUMAN, //All this faction needs is people; its members bring their own equipment. Example: most student clubs
   FACTION_EXPENSE_CIVILIAN, //The faction needs a budget to equip and train its members, but is mostly personally-run. Example: the LCS Fan Club
   FACTION_EXPENSE_GOVERNMENTAL, //This faction requires all the resources and training and uniformity as a government organization. Example: the police
   FACTION_EXPENSE_MILITARY, //This faction needs to buy military-grade equipment and train its troops appropriately. Example: the army
   FACTION_EXPENSE_NAVAL, //This faction needs higher-expense military equipment than even a typical military faction. Example: the navy
   FACTION_EXPENSE_SUPERHUMAN, //In order to have combat-capable forces, this faction needs to recruit supers. Supers are rare. Example: the League of Freedom
   FACTION_EXPENSE_FUTURISTIC, //This faction has to research or manufacture futuristic. Example: physics student clubs
   FACTION_EXPENSE_DIVINE, //This faction must somehow win the favor of beings one might accurately describe as deities. Example: the Circle of Grand Shamans
   FACTIONEXPENSENUM
};


typedef struct faction
{
   char Name[100]; //Name of the faction. This is just descriptive.
   char Type[100]; //Type of the faction. This determines how it behaves.
   int Alignment[5]; //Alignment is described in terms of five binary variables. These are:
   /*
    //alignment[0] = liberal (or not)
    //alignment[1] = conservative (or not)
    //alignment[2] = Stalinist (or not)
    //alignment[3] = Terra Vitae (or not)
    //alignment[4] = New Earth Conspiracy (or not)
    
    Two factions are considered to be on friendly terms if there is at least one of the five alignments that they both share, and enemies if they share no alignments in common. Thus a faction with none of the five alignments (e.g. the Murderer Protection League), then it will be an enemy of all other factions, including those factions that also have no alignments. A faction with all five alignments (such as any student club at the beginning of the game) will be on friendly terms with all other factions except those with no alignments. Many factions can and will change alignments over the course of the game.
    */
   
   int liberalinfluence;
   int stalinistinfluence;
   int terravitaeinfluence;
   //These three variables determine when and how many factions change alignment. They are not relevant for every faction. They range from +infinity to -infinity, with 100 in any direction basically cynching the alignment.
   
   int health; //The health of the faction, from 0 (defeated) to 12 (very strong).
   int juice; //The experience, conviction, and general oomph of the faction, including its resistance to losing its leader. This works just like Terra Vitae's juice. Juice ranges from 0 to 1000 (there is no way for a faction other than the LCS itself for its juice to go negative without destroying the faction).
   int support; //How much support the faction is getting in terms of both funding and recruits. This affects both its maximum health (2 to 12, depending on support value), and the rate at which the faction regenerates lost health. Lastly, if a faction has enough support, it can re-form or resurrect even if it is defeated. Support ranges from 0 to 100.
   
   int power; //Power represents the combat efficacy of the faction. A higher power makes the faction more potent in combat. see enum faction_power for details of settings.
   int expense; //Expense represents how much resources (support) the factio  needs in order to operate. The larger this number is, the more of a combat penalty the faction will suffer if its support is below 75%, and the larger a bonus it will receive if it is above 75%. Expense and power usually go together; powerful factions are often also expensive, but not always (physics clubs for example are not powerful but extremely expensive - which will turn into power if they get enough support!).
   
   
   //Faction housekeeping and identification
   int city;
   int site;
   int skill;
   int lawflag;
   int party;
   
   int femaleinfluence; //Adjusts nativesexpreference in determining the sex of the club leader. Not relevant for all clubs. Also ranges from positive to negative infinity.
   int nativesexpreference; //Determines sex of leader. Uses CreatureGender enumerated in creature.h.
};




extern int factionnumber;
extern faction *FactionArray;


extern int politicalviolencecounter;
extern int apoliticalviolencecounter;





void MakeUniversityClubFactions(int universityid);










//.cpp file begins here



#include <factions.h>

void InitializeFactions()
{
   int i;
   
   factionnumber = 0;
   politicalviolencecounter = 0;
   apoliticalviolencecounter = 0;
   
   
   //Location-based factions
   for (i = 0; i < location.size(); i++)
   {
      switch(location[i]->type)
      {
         case SITE_UDISTRICT:
            MakeUniversityClubFactions(i);
            break;
         case SITE_RESIDENTIAL_SHELTER:
         case SITE_RESIDENTIAL_TENEMENT:
         case SITE_RESIDENTIAL_APARTMENT:
         case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
         case SITE_RESIDENTIAL_BOMBSHELTER:
         case SITE_INDUSTRY_WAREHOUSE:
         case SITE_BUSINESS_CRACKHOUSE:
         case SITE_BUSINESS_BARANDGRILL:
         case SITE_OUTDOOR_BUNKER:
         case SITE_RESIDENTIAL_TERRAVITAE:
         case SITE_BUSINESS_TERRAVITAE:
            MakeSafehouseFaction(i)
            break;
            //SITE_LABORATORY_GENETIC: not applicable on account of having a loot-based faction for this type.
            //SITE_GOVERNMENT_POLICESTATION: not applicable on account of having both siege-capable AND loot-based factions of this type!
            //SITE_GOVERNMENT_COURTHOUSE: not applicable on account of having a loot-based faction for this type.
            //SITE_GOVERNMENT_INTELLIGENCEHQ: not applicable on account of both siege-capable factions AND multiple loot types!
            //SITE_GOVERNMENT_FIRESTATION: Not applicable on account of a siege-capable faction
            //SITE_CORPORATE_HEADQUARTERS: Not applicable on account of siege- and loot-based factions
            //SITE_CORPORATE_HOUSE: Not applicable on account of having multiple loot-based factions
            //SITE_MEDIA_AMRADIO: not applicable on account of siege- and loot-based factions
            //SITE_MEDIA_CABLENEWS: not applicable on account of siege- and loot-based factions
         default: break;
      }
   }
   
   Problem; //Apparently only closing the police station manages to prevent raids. CIA, corporate, etc. raids cannot be prevented. This needs to be fixed!
   
   //Creature type-based factions
   for (i = 0; i < CREATURENUM; i++)
      MakeCreatureTypeFactions(i);
   
   //Siege-capable factions
   
   
   
   RETURNHERE;
   
   
   /*Faction types still to be made:
    -Factions capable of besieging LCS (SIEGE_ in location.h)
    -Factions relating to specific law-dependent crimes that you can commit (LAWFLAG_ in includes.h
    -Factions relating to Liberal Guardian special editions (LOOT_ in lcsmonthly.cpp)
    -Factions relating to general activities that you can do
    -Factions related to political parties (_PARTY in includes.h)
    -Factions relating to movie genres
    */
   
   RETURNHERE;
   
   
}



void MakeCreatureTypeFactions(int localtype)
{
   int newfaction, localcity, siteint, i, j;
   
   /* Each creature type that either doesn't exist or is heavily modified based on laws has a faction or more than one specific to it. They gain support when they are legal and lose support when they are not. For factions that simply change, like the police becoming negotiators, they gain influence instead. */
   
   switch (localtype)
   {
      case CREATURE_WORKER_FACTORY_NONUNION:
         for (i = 0; i < location.size(); i++)
         {
            if (location[i].type == SITE_INDUSTRY_POLLUTER) //per factory
            {
               newfaction = CreateFaction();
               
               for (j = 0; j < location.size(); j++)
               {
                  if (location[j].type == location[i].city)
                  {
                     localcity = j;
                     break;
                  }
               }
               
               sprintf(FactionArray[newfaction].Name, "%s Workers' Guild", GetCityName(localcity));
               strcpy(FactionArray[newfaction].Type, "nonunion worker creature type");
               FactionArray[newfaction].Alignment = {0, 1, 0, 0, 0};
               FactionArray[newfaction].health = 6 - law[LAW_LABOR];
               FactionArray[newfaction].support = 100 - attitude[VIEW_SWEATSHOPS];
               FactionArray[newfaction].power = FACTION_POWER_ORGANIZATIONAL;
               FactionArray[newfaction].expense = FACTION_EXPENSE_CIVILIAN;
               FactionArray[newfaction].city = localcity;
               FactionArray[newfaction].site = i;
               FactionArray[newfaction].nativesexpreference = GENDER_MALE_BIAS;
            }
         }
         break;
      case CREATURE_WORKER_FACTORY_CHILD:
         for (i = 0; i < location.size(); i++)
         {
            if (location[i].type == SITE_INDUSTRY_POLLUTER) //per factory
            {
               newfaction = CreateFaction();
               
               for (j = 0; j < location.size(); j++)
               {
                  if (location[j].type == location[i].city)
                  {
                     localcity = j;
                     break;
                  }
               }
               
               sprintf(FactionArray[newfaction].Name, "%s Child Labor Farm", GetCityName(localcity));
               strcpy(FactionArray[newfaction].Type, "child worker creature type");
               FactionArray[newfaction].Alignment = {0, 1, 0, 0, 1};
               FactionArray[newfaction].health = 6 - law[LAW_LABOR];
               FactionArray[newfaction].support = 100 - attitude[VIEW_SWEATSHOPS];
               FactionArray[newfaction].power = FACTION_POWER_ORGANIZATIONAL;
               FactionArray[newfaction].expense = FACTION_EXPENSE_CIVILIAN;
               FactionArray[newfaction].city = localcity;
               FactionArray[newfaction].site = i;
            }
         }
         break;
      case CREATURE_WORKER_FACTORY_UNION: //National
         newfaction = CreateFaction();
         sprintf(FactionArray[newfaction].Name, "Factory Workers' Union", GetCityName(localcity));
         strcpy(FactionArray[newfaction].Type, "union worker creature type");
         FactionArray[newfaction].Alignment = {1, 0, 1, 0, 0};
         FactionArray[newfaction].health = 6 + law[LAW_LABOR];
         FactionArray[newfaction].support = attitude[VIEW_SWEATSHOPS];
         FactionArray[newfaction].power = FACTION_POWER_ORGANIZATIONAL;
         FactionArray[newfaction].expense = FACTION_EXPENSE_CIVILIAN;
         FactionArray[newfaction].nativesexpreference = GENDER_MALE_BIAS;
         break;
      case CREATURE_COP:
         for (i = 0; i < location.size(); i++)
         {
            if (location[i].type == SITE_GOVERNMENT_POLICESTATION) //per police station
            {
               newfaction = CreateFaction();
               
               for (j = 0; j < location.size(); j++)
               {
                  if (location[j].type == location[i].city)
                  {
                     localcity = j;
                     break;
                  }
               }
               
               sprintf(FactionArray[newfaction].Name, "%s Police Department", GetCityName(localcity));
               strcpy(FactionArray[newfaction].Type, "cop creature type");
               FactionArray[newfaction].Alignment = {0, 1, 1, 0, 0}; //Begin Conservative and Stalinist, but can gain liberal influence and become liberal if LAW_POLICEBEHAVIOR is L+
               FactionArray[newfaction].health = 5 + LCSrandom(4);
               FactionArray[newfaction].support = 40 + LCSrandom(31);
               FactionArray[newfaction].power = FACTION_POWER_ORGANIZATIONAL; //Regular police weaker than gang units or SWAT
               FactionArray[newfaction].expense = FACTION_EXPENSE_GOVERNMENTAL;
               FactionArray[newfaction].city = localcity;
               FactionArray[newfaction].site = i;
            }
         }
         break;
      //case CREATURE_DEATHSQUAD: //Redundant due to siege-capable faction type
      case CREATURE_FIREFIGHTER: //NOT Firemen - they're a siege-capable faction type.
         for (i = 0; i < location.size(); i++)
         {
            if (location[i].type == SITE_GOVERNMENT_POLICESTATION) //per police station
            {
               newfaction = CreateFaction();
               
               for (j = 0; j < location.size(); j++)
               {
                  if (location[j].type == location[i].city)
                  {
                     localcity = j;
                     break;
                  }
               }
               
               sprintf(FactionArray[newfaction].Name, "%s Fire Department", GetCityName(localcity));
               strcpy(FactionArray[newfaction].Type, "firefighter creature type");
               FactionArray[newfaction].Alignment = {1, 1, 0, 0, 0};
               FactionArray[newfaction].health = 5 + LCSrandom(4);
               FactionArray[newfaction].support = 40 + LCSrandom(31);
               FactionArray[newfaction].power = FACTION_POWER_ORGANIZATIONAL;
               FactionArray[newfaction].expense = FACTION_EXPENSE_GOVERNMENTAL;
               FactionArray[newfaction].city = localcity;
               FactionArray[newfaction].site = i;
            }
         }
         break;
      case CREATURE_EDUCATOR:
         for (i = 0; i < location.size(); i++)
         {
            if (location[i].type == SITE_GOVERNMENT_PRISON) //per prison
            {
               newfaction = CreateFaction();
               
               for (j = 0; j < location.size(); j++)
               {
                  if (location[j].type == location[i].city)
                  {
                     localcity = j;
                     break;
                  }
               }
               
               sprintf(FactionArray[newfaction].Name, "%s Prison Reeducation Committee", GetCityName(localcity));
               strcpy(FactionArray[newfaction].Type, "educator creature type");
               FactionArray[newfaction].Alignment = {0, 1, 1, 0, 0};
               FactionArray[newfaction].health = 8 * (law[LAW_PRISONS] == -2);
               FactionArray[newfaction].support = 100 - attitude[VIEW_PRISONS];
               FactionArray[newfaction].power = FACTION_POWER_GOVERNMENTAL;
               FactionArray[newfaction].expense = FACTION_EXPENSE_GOVERNMENTAL;
               FactionArray[newfaction].city = localcity;
               FactionArray[newfaction].site = i;
            }
         }
         break;
      case CREATURE_GANGUNIT:
         for (i = 0; i < location.size(); i++)
         {
            if (location[i].type == SITE_GOVERNMENT_POLICESTATION) //per police station
            {
               newfaction = CreateFaction();
               
               for (j = 0; j < location.size(); j++)
               {
                  if (location[j].type == location[i].city)
                  {
                     localcity = j;
                     break;
                  }
               }
               
               sprintf(FactionArray[newfaction].Name, "%s Police Gang Enforcement", GetCityName(localcity));
               strcpy(FactionArray[newfaction].Type, "gang unit creature type");
               FactionArray[newfaction].Alignment = {0, 1, 1, 0, 0};
               FactionArray[newfaction].health = 8 * (law[LAW_PRISONS] == -2);
               FactionArray[newfaction].support = FactionArray[newfaction].health * (6 + LCSrandom(7));
               FactionArray[newfaction].power = FACTION_POWER_GOVERNMENTAL;
               FactionArray[newfaction].expense = FACTION_EXPENSE_GOVERNMENTAL;
               FactionArray[newfaction].city = localcity;
               FactionArray[newfaction].site = i;
            }
         }
         break;
      case CREATURE_PRIEST:
         newfaction = CreateFaction();
         sprintf(FactionArray[newfaction].Name, "United Church", GetCityName(localcity));
         strcpy(FactionArray[newfaction].Type, "priest creature type");
         if (law[LAW_RELIGION] == -2)
         {
            FactionArray[newfaction].Alignment = {0, 1, 0, 0, 1};
            FactionArray[newfaction].health = 8;
            FactionArray[newfaction].support = 75;
            FactionArray[newfaction].power = FACTION_POWER_SUPERHUMAN;
         }
         else //Assume it's 1, for standard mode
         {
            FactionArray[newfaction].Alignment = {1, 1, 0, 0, 0};
            FactionArray[newfaction].health = 4;
            FactionArray[newfaction].support = 25;
            FactionArray[newfaction].power = FACTION_POWER_CIVILIAN;
         }
         FactionArray[newfaction].expense = FACTION_EXPENSE_DIVINE;
         FactionArray[newfaction].nativesexpreference = GENDER_MALE_BIAS;
         break;
      case CREATURE_PRISONGUARD:
         for (i = 0; i < location.size(); i++)
         {
            if (location[i].type == SITE_GOVERNMENT_PRISON) //per prison
            {
               newfaction = CreateFaction();
               
               for (j = 0; j < location.size(); j++)
               {
                  if (location[j].type == location[i].city)
                  {
                     localcity = j;
                     break;
                  }
               }
               
               sprintf(FactionArray[newfaction].Name, "%s Prison Guards' Union", GetCityName(localcity));
               strcpy(FactionArray[newfaction].Type, "prison guard creature type");
               FactionArray[newfaction].Alignment = {0, 0, 1, 0, 0};
               FactionArray[newfaction].health = 8 * (law[LAW_PRISONS] != -2);
               FactionArray[newfaction].support = 100 - attitude[VIEW_PRISONS];
               FactionArray[newfaction].power = FACTION_POWER_ORGANIZATIONAL; //Not as well-armed as cops
               FactionArray[newfaction].expense = FACTION_EXPENSE_GOVERNMENTAL;
               FactionArray[newfaction].city = localcity;
               FactionArray[newfaction].site = i;
            }
         }
         break;
      case CREATURE_VETERAN:
         //Not actually for military veterans; this is for armed citizens
         newfaction = CreateFaction();
         sprintf(FactionArray[newfaction].Name, "Armed Citizens", GetCityName(localcity));
         strcpy(FactionArray[newfaction].Type, "hippie creature type");
         FactionArray[newfaction].Alignment = {0, 1, 0, 1, 0};
         FactionArray[newfaction].health = 6 - (2 * law[LAW_GUNCONTROL]);
         FactionArray[newfaction].support = 100 - attitude[VIEW_GUNCONTROL];
         FactionArray[newfaction].power = FACTION_POWER_CIVILIAN;
         FactionArray[newfaction].expense = FACTION_EXPENSE_HUMAN;
         FactionArray[newfaction].nativesexpreference = GENDER_MALE_BIAS;
         break;
      case CREATURE_HIPPIE: //Do not assume Terra Vitae popular enough for hippies to use magic
         newfaction = CreateFaction();
         sprintf(FactionArray[newfaction].Name, "Hippie Front", GetCityName(localcity));
         strcpy(FactionArray[newfaction].Type, "hippie creature type");
         FactionArray[newfaction].Alignment = {1, 0, 0, 0, 0};
         FactionArray[newfaction].health = 4;
         FactionArray[newfaction].support = 25;
         FactionArray[newfaction].power = FACTION_POWER_DESTITUE;
         FactionArray[newfaction].expense = FACTION_EXPENSE_HUMAN;
         FactionArray[newfaction].nativesexpreference = GENDER_MALE_BIAS;
         break;
      case CREATURE_YOGAINSTRUCTOR:
         for (i = 0; i < location.size(); i++)
         {
            if (location[i].type == SITE_OUTOFTOWN) //per city
            {
               newfaction = CreateFaction();
               
               for (j = 0; j < location.size(); j++)
               {
                  if (location[j].type == location[i].city)
                  {
                     localcity = j;
                     break;
                  }
               }
               
               sprintf(FactionArray[newfaction].Name, "%s Women's Athletics Club", GetCityName(localcity));
               strcpy(FactionArray[newfaction].Type, "women");
               FactionArray[newfaction].Alignment = {1, 1, 0, 0, 0};
               FactionArray[newfaction].health = 8 * (law[LAW_WOMEN] != -2);
               FactionArray[newfaction].support = (200 - attitude[VIEW_WOMEN] - attitude[VIEW_ATHLETICS]);
               FactionArray[newfaction].power = FACTION_POWER_CIVILIAN;
               FactionArray[newfaction].expense = FACTION_EXPENSE_HUMAN;
               FactionArray[newfaction].nativesexpreference = GENDER_FEMALE_BIAS; //Female bias; when elite liberal, they don't discriminate either!
               FactionArray[newfaction].city = localcity;
            }
         }
         break;
      case CREATURE_NUN:
         newfaction = CreateFaction();
         sprintf(FactionArray[newfaction].Name, "Order of Nuns", GetCityName(localcity));
         strcpy(FactionArray[newfaction].Type, "nun creature type");
         if (law[LAW_RELIGION] == -2)
         {
            FactionArray[newfaction].Alignment = {0, 1, 0, 1, 0};
            FactionArray[newfaction].health = 8;
            FactionArray[newfaction].support = 75;
            FactionArray[newfaction].power = FACTION_POWER_SUPERHUMAN;
         }
         else //Assume it's 1, for standard mode
         {
            FactionArray[newfaction].Alignment = {1, 1, 0, 0, 0};
            FactionArray[newfaction].health = 4;
            FactionArray[newfaction].support = 25;
            FactionArray[newfaction].power = FACTION_POWER_CIVILIAN;
         }
         FactionArray[newfaction].expense = FACTION_EXPENSE_DIVINE;
         FactionArray[newfaction].nativesexpreference = GENDER_FEMALE;
         break;
      case CREATURE_MUTANT:
         newfaction = CreateFaction();
         sprintf(FactionArray[newfaction].Name, "Mutant Supremacy League", GetCityName(localcity));
         strcpy(FactionArray[newfaction].Type, "mutant creature type");
         if ((law[LAW_POLLUTION] == -2) || (law[LAW_NUCLEARPOWER] == -2))
         {
            FactionArray[newfaction].Alignment = {0, 0, 0, 0, 0};
            FactionArray[newfaction].health = 8;
            FactionArray[newfaction].support = 75;
            FactionArray[newfaction].power = FACTION_POWER_SUPERHUMAN;
         }
         else //Assume it's 1, for standard mode
         {
            FactionArray[newfaction].health = 0;
         }
         FactionArray[newfaction].expense = FACTION_EXPENSE_SUPERHUMAN;
         break;
      case CREATURE_AMERINDIAN_CITIZEN:
         newfaction = CreateFaction();
         sprintf(FactionArray[newfaction].Name, "Amerindian Rights Movement", GetCityName(localcity));
         strcpy(FactionArray[newfaction].Type, "amerindian creature type");
         FactionArray[newfaction].Alignment = {1, 0, 0, 0, 0};
         if ((law[LAW_AMERINDIANS] != -2) && (law[LAW_DEATHPENALTY] != -2)) //Not exterminated
         {
            FactionArray[newfaction].health = 6;
            FactionArray[newfaction].support = 25;
         }
         else
            FactionArray[newfaction].health = 0;
         FactionArray[newfaction].power = FACTION_POWER_DESTITUE;
         FactionArray[newfaction].expense = FACTION_EXPENSE_HUMAN;
         break;
      case CREATURE_AMERINDIAN_POLICE:
         for (i = 0; i < location.size(); i++)
         {
            if (location[i].type == SITE_RESIDENTIAL_RESERVATION)
            {
               newfaction = CreateFaction();
               
               for (j = 0; j < location.size(); j++)
               {
                  if (location[j].type == location[i].city)
                  {
                     localcity = j;
                     break;
                  }
               }
               
               sprintf(FactionArray[newfaction].Name, "%s Reservation Police", GetCityName(localcity));
               strcpy(FactionArray[newfaction].Type, "amerindian police creature type");
               FactionArray[newfaction].Alignment = {1, 1, 0, 0, 0};
               FactionArray[newfaction].health = 4 * (law[LAW_AMERINDIANS] >= 0);
               FactionArray[newfaction].support = 100 - attitude[VIEW_AMERINDIANS];
               FactionArray[newfaction].power = FACTION_POWER_ORGANIZATIONAL; //Not as well-armed as cops
               FactionArray[newfaction].expense = FACTION_EXPENSE_CIVILIAN; //Not as expensive either
               FactionArray[newfaction].city = localcity;
               FactionArray[newfaction].site = i;
            }
         }
         break;
      case CREATURE_AMERINDIAN_SHAMAN:
         newfaction = CreateFaction();
         sprintf(FactionArray[newfaction].Name, "Spirits of America", GetCityName(localcity));
         strcpy(FactionArray[newfaction].Type, "amerindian shaman creature type");
         FactionArray[newfaction].Alignment = {1, 0, 0, 1, 0};
         if ((law[LAW_AMERINDIANS] >= 0) && (law[LAW_RELIGION] >= 0)) //Not illegal
         {
            FactionArray[newfaction].health = 2;
            FactionArray[newfaction].support = 10;
         }
         else
            FactionArray[newfaction].health = 0;
         FactionArray[newfaction].power = FACTION_POWER_CIVILIAN; //This becomes natural if they get healthier.
         FactionArray[newfaction].expense = FACTION_EXPENSE_HUMAN;
         break;
      case CREATURE_POWERSOLDIER:
         newfaction = CreateFaction();
         sprintf(FactionArray[newfaction].Name, "Power Corps", GetCityName(localcity));
         strcpy(FactionArray[newfaction].Type, "power soldier creature type");
         FactionArray[newfaction].Alignment = {0, 1, 1, 1, 0};
         if ((law[LAW_MILITARY] == -2) || (law[LAW_NUCLEARPOWER] >= 0)) //Not illegal
         {
            FactionArray[newfaction].health = 8;
            FactionArray[newfaction].support = 80;
         }
         else
            FactionArray[newfaction].health = 0;
         FactionArray[newfaction].power = FACTION_POWER_SUPERHUMAN;
         FactionArray[newfaction].expense = FACTION_EXPENSE_SUPERHUMAN;
         break;
      case CREATURE_SUPERHERO:
         //There are conservative superhero and supercriminal factions, but they are redundant for siege-capable factions.
         for (i = 0; i < location.size(); i++)
         {
            if (location[i].type == SITE_BUSINESS_SUPERBASE)
            {
               newfaction = CreateFaction();
               
               for (j = 0; j < location.size(); j++)
               {
                  if (location[j].type == location[i].city)
                  {
                     localcity = j;
                     break;
                  }
               }
               
               sprintf(FactionArray[newfaction].Name, "%s League of Freedom", GetCityName(localcity));
               strcpy(FactionArray[newfaction].Type, "superhero creature type");
               FactionArray[newfaction].Alignment = {1, 0, 0, 0, 0};
               FactionArray[newfaction].health = 10 * (law[LAW_SUPERHUMANS] == 2);
               FactionArray[newfaction].support = attitude[VIEW_SUPERHUMANS];
               FactionArray[newfaction].power = FACTION_POWER_SUPERHUMAN;
               FactionArray[newfaction].expense = FACTION_EXPENSE_SUPERHUMAN;
               FactionArray[newfaction].city = localcity;
               FactionArray[newfaction].site = i;
            }
         }
         break;
      case CREATURE_SUPERCRIMINAL:
         //See above
         for (i = 0; i < location.size(); i++)
         {
            if (location[i].type == SITE_RESIDENTIAL_APARTMENT_UPSCALE)
            {
               newfaction = CreateFaction();
               
               for (j = 0; j < location.size(); j++)
               {
                  if (location[j].type == location[i].city)
                  {
                     localcity = j;
                     break;
                  }
               }
               
               sprintf(FactionArray[newfaction].Name, "%s Protectors of the Night", GetCityName(localcity));
               strcpy(FactionArray[newfaction].Type, "supercriminal creature type");
               FactionArray[newfaction].Alignment = {1, 0, 0, 0, 0};
               FactionArray[newfaction].health = MAX(0, attitude[VIEW_SUPERHUMANS] - (50 + (20 * law[LAW_SUPERHUMANS])));
               FactionArray[newfaction].support = FactionArray[newfaction].health * 10;
               FactionArray[newfaction].power = FACTION_POWER_SUPERHUMAN;
               FactionArray[newfaction].expense = FACTION_EXPENSE_SUPERHUMAN;
               FactionArray[newfaction].city = localcity;
               FactionArray[newfaction].site = i;
            }
         }
         break;
         //Supervillains and their minions are part of the siege-capable factions.
      default: return;
   }
   
   Oops; //CREATURE_GUARDDOG and CREATURE_GENETIC
}


void MakeSafehouseFaction(int safehouseid)
{
   static int madesafehousesyet[SITENUM][SITE_DOWNTOWN]; //SITE_DOWNTOWN is the number of cities.
   static int initialized_this_function = 0;
   int i, j, currentcommunity, localcity, mybusiness;
   
   /*
    Each safehouse type has a faction, but only one (except in the case of business fronts, for which there is one per type of front). 
    
    Safehouse factions are communities. They begin apolitical and nonviolent, hence their belonging to all factions. They have a chance each month of becoming political depending on the value of politicalviolencecounter, and on their influences.
    
    Community factions gain liberal influence if they are occupied by the LCS at the end of a month, conservative influence if occupied by the CCS, and slowly gain conservative influence if occupied by nobody and not hidden (i.e. CCS safehouses that are not revealed because the CCS is inactive or defeated do not gain influence of any kind). Crackhouses and Terra Vitae safehouses each gain additional influence types as described below. Communities that are besieged by conservative forces gain conservative influence. Communities that resist conservative sieges gain liberal influence, which more than makes up for the conservative influence from being besieged.
    
    Communities gain support when under friendly influence and lose support when under unfriendly influence. When a community is defeated, it will radically shift alignment and be reborn into its new alignment.
    */
   
   
   //Housekeeping
   if (initialized_this_function == 0)
   {
      for (i = 0; i < SITENUM; i++)
      {
         for (j = 0; j < SITE_DOWNTOWN; j++)
            madesafehousesyet[i][j] = 0;
      }
      
      initialized_this_function = 1;
   }
   
   
   //Get the community's city. We'll need this for the name.
   for (i = 0; i < location.size(); i++)
   {
      if (location[i].type == location[safehouseid]->city)
      {
         localcity = i;
         break;
      }
   }
   
   
   if (location[safehouseid].type == SITE_INDUSTRY_WAREHOUSE)
   {
      switch (location[safehouseid].front_business)
      {
         case BUSINESSFRONT_INSURANCE: mybusiness = SITE_BUSINESS_INTERNETCAFE; break; //These are placeholders
         case BUSINESSFRONT_TEMPAGENCY: mybusiness = SITE_BUSINESS_LATTESTAND; break;
         case BUSINESSFRONT_RESTAURANT: mybusiness = SITE_BUSINESS_BARANDGRILL; break; //Deliberate overlap.
         case BUSINESSFRONT_MISCELLANEOUS: mybusiness = SITE_BUSINESS_JUICEBAR; break;
         default: mybusiness = SITE_INDUSTRY_WAREHOUSE; break; //Needed because the CCS can capture warehouses.
      }
   }
   else
      mybusiness = location[safehouseid].type;
   
   
   //Prevent duplicate factions
   if (madesafehousesyet[mybusiness][location[safehouseid]->city])
      return;
   else
      //Else, make the faction.
      madesafehousesyet[mybusiness][location[safehouseid]->city] = 1;
   
   
      currentcommunity = CreateFaction();
      strcpy(FactionArray[currentcommunity].Type, "community");
      FactionArray[currentcommunity].Alignment = {1, 1, 1, 1, 1};
      
      FactionArray[currentcommunity].health = 6;
      FactionArray[currentcommunity].juice = 0; //Ordinary people start out with no juice
      FactionArray[currentcommunity].support = 40; //Okay numbers and would-be funding. This won't change much while the community is in neutral hands, though.
      
      //Communities are combat-weak and low-budget
      FactionArray[currentcommunity].power = FACTION_POWER_CIVILIAN;
      FactionArray[currentcommunity].expense = FACTION_EXPENSE_HUMAN;
      
      //safehouseid is needed because we need the site id
      FactionArray[currentcommunity].site = safehouseid;
      
      
      switch (mybusiness)
      {
            //Note: Stalinism doesn't do much to most community types. We're using it here as anti-gang.
            
         case SITE_RESIDENTIAL_SHELTER:
            sprintf(FactionArray[currentcommunity].Name, "%s Homeless Community", GetCityName(localcity)); //Note this will be renamed if its alignment changes to non-liberal.
            FactionArray[currentcommunity].liberalinfluence = 40; //Automatically much more liberal
            FactionArray[currentcommunity].stalinistinfluence = -10; //Gangs aren't as strong as you'd think.
            FactionArray[currentcommunity].power = FACTION_POWER_DESTITUE;
            FactionArray[currentcommunity].expense = FACTION_EXPENSE_CIVILIAN; //You're not getting the homeless to fight easily.
            break;
         case SITE_RESIDENTIAL_TENEMENT:
            sprintf(FactionArray[currentcommunity].Name, "%s Low-income Community", GetCityName(localcity));
            FactionArray[currentcommunity].liberalinfluence = 10; //More liberal than conservative (but watch out for hicks!)
            FactionArray[currentcommunity].stalinistinfluence = -30; //Gangs are a big problem here.
            break;
         case SITE_RESIDENTIAL_APARTMENT:
            sprintf(FactionArray[currentcommunity].Name, "%s University Housing Community", GetCityName(localcity));
            FactionArray[currentcommunity].liberalinfluence = 20; //Universities are usually liberal
         case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
            sprintf(FactionArray[currentcommunity].Name, "%s Upscale Housing Community", GetCityName(localcity));
            FactionArray[currentcommunity].liberalinfluence = -40; //Upscale housing is dominated by conservatives.
            FactionArray[currentcommunity].stalinistinfluence = 20; //They are highly resistant to gangs.
            FactionArray[currentcommunity].power = FACTION_POWER_ORGANIZATIONAL; //They hire private security
            FactionArray[currentcommunity].expense = FACTION_EXPENSE_CIVILIAN; //They can afford bigger budgets, and they do.
            break;
         case SITE_RESIDENTIAL_BOMBSHELTER:
            sprintf(FactionArray[currentcommunity].Name, "Fallout Shelter Hideaways");
            FactionArray[currentcommunity].liberalinfluence = -80; //VERY conservative! But they shouldn't wake up and become political unless the CCS wakes up.
            FactionArray[currentcommunity].stalinistinfluence = -40; //Easy for gangs to move in, too, but still shouldn't wake up without the CCS.
            FactionArray[currentcommunity].power = FACTION_POWER_GOVERNMENTAL; //Holdouts of the U. S. government
            FactionArray[currentcommunity].expense = FACTION_EXPENSE_SUPERHUMAN; //Championed by nuclear fallout...
            FactionArray[currentcommunity].nativesexpreference = GENDER_MALE_BIAS; //Patriarchal, very patriarchal
            break;
         case SITE_INDUSTRY_WAREHOUSE:
            FactionArray[currentcommunity].party = i; //They don't have political parties, so we'll coopt them here.
            FactionArray[currentcommunity].expense = FACTION_EXPENSE_CIVILIAN;
            sprintf(FactionArray[currentcommunity].Name, "%s Warehouse Community", GetCityName(localcity));
            break;
         case SITE_BUSINESS_INTERNETCAFE: //Insurance company
            sprintf(FactionArray[currentcommunity].Name, "%s Insurance Community", GetCityName(localcity));
            FactionArray[currentcommunity].liberalinfluence = -15; //Mildly conservative
            FactionArray[currentcommunity].power = FACTION_POWER_ORGANIZATIONAL;
            FactionArray[currentcommunity].expense = FACTION_EXPENSE_CIVILIAN;
            break;
         case SITE_BUSINESS_LATTESTAND:
            sprintf(FactionArray[currentcommunity].Name, "%s Temp Agency Community", GetCityName(localcity));
            FactionArray[currentcommunity].expense = FACTION_EXPENSE_CIVILIAN;
            break;
         case SITE_BUSINESS_JUICEBAR:
            sprintf(FactionArray[currentcommunity].Name, "%s Small Business Community", GetCityName(localcity));
            FactionArray[currentcommunity].liberalinfluence = -10; //Businesses are, by their nature, conservative, but since most of these businesses are small, they're not very conservative.
            FactionArray[currentcommunity].nativesexpreference = GENDER_FEMALE_BIAS; //Small business owners are particularly often female.
            FactionArray[currentcommunity].expense = FACTION_EXPENSE_CIVILIAN;
            break;
         case SITE_BUSINESS_CRACKHOUSE:
            sprintf(FactionArray[currentcommunity].Name, "%s Crackhouse Community", GetCityName(localcity));
            FactionArray[currentcommunity].Alignment = {0, 0, 0, 0, 0} //Unaligned and immediately violent!
            FactionArray[currentcommunity].liberalinfluence = 10; //Slightly liberal, just because anti-government!
            FactionArray[currentcommunity].stalinistinfluence = -100; //They're gangs.
            FactionArray[currentcommunity].nativesexpreference = GENDER_MALE_BIAS;
            break;
         case SITE_BUSINESS_BARANDGRILL:
            sprintf(FactionArray[currentcommunity].Name, "%s Restaurant Community", GetCityName(localcity));
            FactionArray[currentcommunity].liberalinfluence = -10; //Mildly conservative. The CCS will only start to change that when they wake up.
            break;
         case SITE_OUTDOOR_BUNKER:
            sprintf(FactionArray[currentcommunity].Name, "Military Bunker Community");
            FactionArray[currentcommunity].liberalinfluence = -40; //Very conservative
            FactionArray[currentcommunity].power = FACTION_POWER_MILITARY;
            FactionArray[currentcommunity].expense = FACTION_EXPENSE_GOVERNMENTAL;
            FactionArray[currentcommunity].nativesexpreference = GENDER_MALE_BIAS;
            break;
         case SITE_RESIDENTIAL_TERRAVITAE:
            sprintf(FactionArray[currentcommunity].Name, "%s Mountain Community", GetCityName(localcity));
            FactionArray[currentcommunity].liberalinfluence = -20; //Actually conservative
            FactionArray[currentcommunity].terravitaeinfluence = 30; //Requires some doing for Terra Vitae to be based here
            FactionArray[currentcommunity].power = FACTION_POWER_GOVERNMENTAL; //Terra Vitae-flavored Militia
            FactionArray[currentcommunity].expense = FACTION_EXPENSE_CIVILIAN; //Can fund themselves more easily than a military.
            break;
         case SITE_BUSINESS_TERRAVITAE:
            sprintf(FactionArray[currentcommunity].Name, "%s Nonprofit Community", GetCityName(localcity));
            FactionArray[currentcommunity].liberalinfluence = 40; //Very liberal
            FactionArray[currentcommunity].terravitaeinfluence = 40; //Terra Vitae home base!
            FactionArray[currentcommunity].power = FACTION_POWER_ORGANIZATIONAL;
            FactionArray[currentcommunity].expense = FACTION_EXPENSE_CIVILIAN; //Again Terra Vitae can get resources
            break;
      }
   }
}


void MakeUniversityClubFactions(int universityid)
{
   int currentclub, i, localcity;
   
   /*
    Each university a student club for each classes that the university offers. Any city with a SITE_UDISTRICT is assumed to have exactly one university.
    
    Student clubs start out apolitical and nonviolent, hence their belonging to all factions. They have a chance each month of becoming political depending on the value of politicalviolencecounter, and on their influences. When a university club becomes political, it will choose its alignment based on public opinion and on its alignment influences.
    
    Student clubs gain liberal influence and support when the LCS either recruits people based at the University District when LCS members take classes at the university. Recruiting people will cause only the club in the city where the person was recruited to gain support and influence; taking classes will affect ALL clubs of that type, with a greater effect on club in the city where the class is being taken.
    */
   
   
   //Step 1: get the university's city. We'll need this for the name.
   for (i = 0; i < location.size(); i++)
   {
      if (location[i].type == location[universityid]->city)
      {
         localcity = i;
         break;
      }
   }
   
   
   for (i = 0; i < SKILLNUM; i++)
   {
      switch (i)
      {
         case SKILL_PERSUASION:
         case SKILL_BUSINESS:
         case SKILL_PSYCHOLOGY:
         case SKILL_LAW:
         case SKILL_SCIENCE:
         case SKILL_DRIVING:
         case SKILL_FIRSTAID:
         case SKILL_ART:
         case SKILL_DISGUISE:
         case SKILL_HANDTOHAND:
         case SKILL_DODGE:
         case SKILL_WRITING:
         case SKILL_TEACHING:
         case SKILL_MUSIC:
         case SKILL_SECURITY:
            /*
             Terra Vitae schools will add the following list:
             case SKILL_COMPUTERS:
             case SKILL_MAGIC:
             case SKILL_RELIGION:
             case SKILL_SEDUCTION:
             case SKILL_SWORD:
             case SKILL_THROWING:
             */
            currentclub = CreateFaction();
            break;
         default:
            currentclub = -1; //No class for this skill; no club for this class
            break;
      }
      
      
      if (currentclub >= 0)
      {
         strcpy(FactionArray[currentclub].Type, "student club");
         FactionArray[currentclub].Alignment = {1, 1, 1, 1, 1};
         
         //University clubs tend to be more liberal/Stalinist/Terra Vitae than other factions, for the most part.
         FactionArray[currentclub].liberalinfluence = 20;
         FactionArray[currentclub].stalinistinfluence = 20;
         FactionArray[currentclub].terravitaeinfluence = 20;
         
         FactionArray[currentclub].health = 4;
         FactionArray[currentclub].juice = 0; //University clubs (usually) are not composed of political activists
         FactionArray[currentclub].support = 20; //University clubs are not well-funded
         
         //They're combat-weak and low-budget
         FactionArray[currentclub].power = FACTION_POWER_CIVILIAN;
         FactionArray[currentclub].expense = FACTION_EXPENSE_HUMAN;
         
         FactionArray[currentclub].city = localcity;
         FactionArray[currentclub].site = universityid;
         FactionArray[currentclub].skill = i;
         
         FactionArray[currentclub].femaleinfluence = 0;
         FactionArray[currentclub].nativesexpreference = GENDER_RANDOM;
         
         
         //Specific clubs, their names, and club-specific modifiers
         switch (i)
         {
            case SKILL_PERSUASION:
               sprintf(FactionArray[currentclub].Name, "University of %s Poli-Sci Club", GetCityName(localcity));
               FactionArray[currentclub].liberalinfluence = 45;
               FactionArray[currentclub].stalinistinfluence = 30; //Politicial science students more liberal on average
               FactionArray[currentclub].juice = LCSrandom(25); //Some are even activists!
               break;
            case SKILL_BUSINESS:
               sprintf(FactionArray[currentclub].Name, "University of %s Economics Club", GetCityName(localcity));
               FactionArray[currentclub].liberalinfluence = -30; //More business-oriented and conservative
               FactionArray[currentclub].stalinistinfluence = -20;
               FactionArray[currentclub].terravitaeinfluence = -10;
               FactionArray[currentclub].expense = FACTION_EXPENSE_CIVILIAN;
               break;
            case SKILL_PSYCHOLOGY:
               sprintf(FactionArray[currentclub].Name, "University of %s Psychology Club", GetCityName(localcity));
               break;
            case SKILL_LAW:
               sprintf(FactionArray[currentclub].Name, "University of %s Law School Association", GetCityName(localcity));
               break;
            case SKILL_SCIENCE:
               sprintf(FactionArray[currentclub].Name, "University of %s Physics Club", GetCityName(localcity));
               FactionArray[currentclub].nativesexpreference = GENDER_MALE_BIAS; //Physics departments are notoriously male-dominated, even at the student level
               FactionArray[currentclub].liberalinfluence = -20; //Physcal sciences non-liberal
               FactionArray[currentclub].terravitaeinfluence = 40; //Any natural science Terra Vitae-approved
               FactionArray[currentclub].expense = FACTION_EXPENSE_FUTURISTIC;
               break;
            case SKILL_DRIVING:
               sprintf(FactionArray[currentclub].Name, "University of %s Drag Racing Club", GetCityName(localcity));
               FactionArray[currentclub].liberalinfluence = -40; //OMG! Hicks in college!
               FactionArray[currentclub].stalinistinfluence = -30;
               FactionArray[currentclub].terravitaeinfluence = -30;
               FactionArray[currentclub].expense = FACTION_EXPENSE_CIVILIAN;
               break;
            case SKILL_FIRSTAID:
               sprintf(FactionArray[currentclub].Name, "University of %s Pre-medical Association", GetCityName(localcity));
               FactionArray[currentclub].expense = FACTION_EXPENSE_CIVILIAN;
               break;
            case SKILL_ART:
               sprintf(FactionArray[currentclub].Name, "University of %s Painting Club", GetCityName(localcity));
               FactionArray[currentclub].expense = FACTION_EXPENSE_IMMATERIAL;
               break;
            case SKILL_DISGUISE:
               sprintf(FactionArray[currentclub].Name, "University of %s Theatre Club", GetCityName(localcity));
               FactionArray[currentclub].expense = FACTION_EXPENSE_CIVILIAN; //for costumes
               break;
            case SKILL_HANDTOHAND:
               sprintf(FactionArray[currentclub].Name, "University of %s Kung Fu Club", GetCityName(localcity));
               FactionArray[currentclub].power = FACTION_POWER_ORGANIZATIONAL; //Stronger than civilian as it's a combat skill
               FactionArray[currentclub].terravitaeinfluence = 40; //Terra Vitae approves of athletics
               break;
            case SKILL_DODGE:
               sprintf(FactionArray[currentclub].Name, "University of %s Gymnastics Tourney", GetCityName(localcity));
               FactionArray[currentclub].power = FACTION_POWER_ORGANIZATIONAL; //Stronger than civilian as it's a combat skill
               FactionArray[currentclub].terravitaeinfluence = 40; //Terra Vitae approves of athletics
               break;
            case SKILL_WRITING:
               sprintf(FactionArray[currentclub].Name, "University of %s Creative Writing Club", GetCityName(localcity));
               FactionArray[currentclub].liberalinfluence = 30;
               FactionArray[currentclub].stalinistinfluence = 0;
               FactionArray[currentclub].terravitaeinfluence = 30; //Creative writing students more liberal on average
               FactionArray[currentclub].juice = LCSrandom(25); //Some are even activists!
               break;
            case SKILL_TEACHING:
               sprintf(FactionArray[currentclub].Name, "University of %s Future Teachers' Association", GetCityName(localcity));
               break;
            case SKILL_MUSIC:
               sprintf(FactionArray[currentclub].Name, "University of %s Music Club", GetCityName(localcity));
               FactionArray[currentclub].expense = FACTION_EXPENSE_IMMATERIAL;
               break;
            case SKILL_SECURITY:
               sprintf(FactionArray[currentclub].Name, "University of %s Student Crime Squad", GetCityName(localcity));
               FactionArray[currentclub].juice = LCSrandom(25); //Some are even activists!
               FactionArray[currentclub].expense = FACTION_EXPENSE_CIVILIAN;
               break;
      }
   }
}


