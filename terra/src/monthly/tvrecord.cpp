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


enum InteractionTypes
{
   MEETING_TYPE_ALREADYLCS,
   MEETING_TYPE_RECRUITMEET,
   MEETING_TYPE_DATE,
   MEETINGTYPENUM
};


const char *namecreaturetype(int creaturetype)
{
   static Creature *LocalCreature = 0x0;
   
   if (LocalCreature == 0)
      LocalCreature = new Creature;
   
   makecreature(*LocalCreature, creaturetype);
   
   switch (creaturetype)
   {
      case CREATURE_CORPORATE_CEO: return "CEO";
      case CREATURE_PRISONER: return "Prisoner";
      case CREATURE_AMERINDIAN_CITIZEN: return "Amerindian Citizen";
      case CREATURE_AMERINDIAN_POLICE: return "Amerindian Police";
      case CREATURE_AMERINDIAN_SHAMAN: return "Amerindian Shaman";
      case CREATURE_MAFIA_DON: return "Mafia Don";
       case CREATURE_MAFIA_HITMAN: return "Mafia Hitman";
       case CREATURE_MAFIA_YOYIMBO: return "Yakuza Enforcer";
      case CREATURE_AGENCYASSASSIN: return "Agency Assassin";
      case CREATURE_TERRAVITAE_STUDENT: return "Terra Vitae Student";
      case CREATURE_TERRAVITAE_AGENT: return "Terra Vitae Agent";
      case CREATURE_TERRAVITAE_SPOUSE:
         return "Terra Vitae Spouse";
      default: return LocalCreature->name;
   }
   
   addstr("monthly/tvrecord.cpp: namecreaturetype() is in a position it shouldn't be! Preparing to seg-v!");
   return 0x0;
}


void TVRecordMonth()
{
   int i, j, basecount;
   
   //First, print the month and year
   fprintf(terra_vitae_record, "Pass Month:\t%d\t%d\n", month, year);
   
   //Second, print everybody in the LCS
   fprintf(terra_vitae_record, "BeginLCSMembers\n");
   for (i = 0; i < pool.size(); i++)
      fprintf(terra_vitae_record, "%s\n", TVRecordPrintCreature(*pool[i], MEETING_TYPE_ALREADYLCS, 0));
   for (i = 0; i < len(recruit); i++)
      fprintf(terra_vitae_record, "%s\n", TVRecordPrintCreature(*recruit[i]->recruit, MEETING_TYPE_RECRUITMEET, getpoolcreature(recruit[i]->recruiter_id)));
   for (i = 0; i < len(date); i++)
   {
      for (int j = 0; j < len(date[i]->date); j++)
      {
         fprintf(terra_vitae_record, "%s\n", TVRecordPrintCreature(*date[i]->date[j], MEETING_TYPE_DATE, getpoolcreature(date[i]->mac_id)));
         fprintf(terra_vitae_record, "\n");
      }
   }
   
   
   fprintf(terra_vitae_record, "EndLCSMembers\n");
   
   
   
   /* Third, the political state of the country */
   //Laws
   fprintf(terra_vitae_record, "BeginLaws\n");
   for (i = 0; i < LAWNUM; i++)
      fprintf(terra_vitae_record, "%s\t%d\n", getlaw(i).c_str(), law[i]);
   fprintf(terra_vitae_record, "EndLaws\n");
   
   //Views
   fprintf(terra_vitae_record, "BeginViews\n");
   for (i = 0; i < VIEWNUM; i++)
   {
      if (i == VIEW_LIBERALCRIMESQUAD)
         fprintf(terra_vitae_record, "LCS fame\t%d\n", attitude[i]);
      else if (i == VIEW_LIBERALCRIMESQUADPOS)
         fprintf(terra_vitae_record, "LCS position\t%d\n", attitude[i]);
      else if (i == VIEW_CONSERVATIVECRIMESQUAD)
      {
         if (endgamestate == ENDGAME_NONE)
            fprintf(terra_vitae_record, "%s\t0\n", getview(i, true).c_str());
         else if (endgamestate == ENDGAME_CCS_DEFEATED)
            fprintf(terra_vitae_record, "%s\t100\n", getview(i, true).c_str());
         else
            fprintf(terra_vitae_record, "%s\t%d\n", getview(i, true).c_str(), attitude[i]);
      }
      else
         fprintf(terra_vitae_record, "%s\t%d\n", getview(i, true).c_str(), attitude[i]);
   }
   fprintf(terra_vitae_record, "EndViews\n");
   
   //House
   fprintf(terra_vitae_record, "House\t");
   for (i = 0; i < HOUSENUM; i++)
   {
      switch (house[i])
      {
         case ALIGN_ARCHCONSERVATIVE: fprintf(terra_vitae_record, "C"); break;
         case ALIGN_CONSERVATIVE: fprintf(terra_vitae_record, "c"); break;
         case ALIGN_MODERATE: fprintf(terra_vitae_record, "m"); break;
         case ALIGN_LIBERAL: fprintf(terra_vitae_record, "l"); break;
         case ALIGN_ELITELIBERAL: fprintf(terra_vitae_record, "L"); break;
         case ALIGN_STALINIST: fprintf(terra_vitae_record, "S"); break;
      }
   }
   
   //Senate
   fprintf(terra_vitae_record, "Senate\t");
   for (i = 0; i < SENATENUM; i++)
   {
      switch (senate[i])
      {
         case ALIGN_ARCHCONSERVATIVE: fprintf(terra_vitae_record, "C"); break;
         case ALIGN_CONSERVATIVE: fprintf(terra_vitae_record, "c"); break;
         case ALIGN_MODERATE: fprintf(terra_vitae_record, "m"); break;
         case ALIGN_LIBERAL: fprintf(terra_vitae_record, "l"); break;
         case ALIGN_ELITELIBERAL: fprintf(terra_vitae_record, "L"); break;
         case ALIGN_STALINIST: fprintf(terra_vitae_record, "S"); break;
      }
   }
   fprintf(terra_vitae_record, "\n");
    
    //Executive
    fprintf(terra_vitae_record, "BeginExecutive\n");
    fprintf(terra_vitae_record, "President\t%d\t%s\t%d\n", exec[0], execname[0], presparty);
    fprintf(terra_vitae_record, "VP\t%d\t%s\n", exec[1], execname[1]);
    fprintf(terra_vitae_record, "Secretary of State\t%d\t%s\n", exec[2], execname[2]);
    fprintf(terra_vitae_record, "Attorney General\t%d\t%s\n", exec[3], execname[3]);
    fprintf(terra_vitae_record, "EndExecutive\n");
   
   //Supreme Court
   fprintf(terra_vitae_record, "BeginCourt\n");
   for (i = 0; i < COURTNUM; i++)
      fprintf(terra_vitae_record, "%s\t%d\n", courtname[i], court[i]);
   fprintf(terra_vitae_record, "EndCourt\n");
   
   
   
   /* Fourth, account for the CCS, Terra Vitae, and the Wilderness */
   //CCS
   fprintf(terra_vitae_record, "CCS Status\t%d\t%d\t%d\t", endgamestate, ccs_kills, ccsexposure);
   for (i = 0, basecount = 0; i < location.size(); i++)
      basecount += (location[i]->renting == RENTING_CCS);
   fprintf(terra_vitae_record, "%d\n", basecount);
    fprintf(terra_vitae_record, "Terra Vitae Status\t%d\%d\t", terra_vitae_health, terra_vitae_juice);
      
   fprintf(terra_vitae_record, "Wilderness Health\t%d\n", wilderness_health);
    fprintf(terra_vitae_record, "NEC Defeats");
    for (i = 0; i < SKILLNUM; i++)
        fprintf(terra_vitae_record, "\t%d", nec_defeats[i]);
    fprintf(terra_vitae_record, "\n");
   
   
    //Movie characters
    fprintf(terra_vitae_record, "BeginMovieCharacters\n");
    for (i = 0; i < movieactors.size(); i++)
    {
        fprintf(terra_vitae_record, "%s\t", movieactors[i]->Name);
        fprintf(terra_vitae_record, "%d\t", movieactors[i]->alignment);
        fprintf(terra_vitae_record, "%d\t", movieactors[i]->issue);
        fprintf(terra_vitae_record, "%d\t", movieactors[i]->gender);
        fprintf(terra_vitae_record, "%d\t", movieactors[i]->alive);
        fprintf(terra_vitae_record, "%d\t", movieactors[i]->preferredrole);
        fprintf(terra_vitae_record, "%d\t", movieactors[i]->genre);
        fprintf(terra_vitae_record, "%d\n", movieactors[i]->lover);
    }
    fprintf(terra_vitae_record, "EndMovieCharacters\n");
      
   fflush(terra_vitae_record);
}


const char *TVRecordPrintCreature(Creature &target, int meetingtype, int poolposition)
{
   int martialskill, i, mycontact;
   static char MyList[4096];
   const char *PointerList;
   const attackst* usedattack;
   
   for (i = 0; i < 4096; i++)
      MyList[i] = '\0';
   
   
   sprintf(MyList, "%s\t:%s", MyList, target.name);
   sprintf(MyList, "%s\t%d", MyList, target.gender_liberal);
   
   
   
   if (meetingtype == MEETING_TYPE_ALREADYLCS)
   {
      //Already in the LCS; get my contact
      for (i = 0, mycontact = -1; i < pool.size(); i++)
      {
         if (pool[i]->id == target.hireid)
         {
            mycontact = i;
            break;
         }
      }
      
      if (mycontact < 0)
         sprintf(MyList, "%s\tLeader\t-", MyList);
      else
      {
         if (target.flag & CREATUREFLAG_LOVESLAVE)
            sprintf(MyList, "%s\tLoveslave", MyList);
         else if (target.flag & CREATUREFLAG_BRAINWASHED)
            sprintf(MyList, "%s\tBrainwashed", MyList);
         else
            sprintf(MyList, "%s\tRecruit", MyList);
         
         if (target.flag & CREATUREFLAG_SLEEPER)
            sprintf(MyList, "%sSleeper", MyList);
         
         sprintf(MyList, "%s\t%s", MyList, pool[mycontact]->name);
      }
   }
   else
   {
      if (meetingtype == MEETING_TYPE_RECRUITMEET)
         sprintf(MyList, "%s\tRecruit\t%s", MyList, pool[poolposition]->name);
      else if (meetingtype == MEETING_TYPE_DATE)
         sprintf(MyList, "%s\tDate\t%s", MyList, pool[poolposition]->name);
      else
      {
         addstr("TVRecordPrintCreature: bad input recruit type ");
         addstr(meetingtype);
         getch();
         exit(1);
      }
   }
   
   
   
   sprintf(MyList, "%s\t%d", MyList, target.align);
   sprintf(MyList, "%s\t%s", MyList, target.get_type_name().c_str());
   sprintf(MyList, "%s\t%s", MyList, location[target.base]->name);
   sprintf(MyList, "%s\t%s", MyList, target.get_weapon_string(1).c_str());
   sprintf(MyList, "%s\t%s", MyList, target.get_armor_string(true).c_str());
   for (i = 0; i < ATTNUM; i++)
      sprintf(MyList, "%s\t%d", MyList, target.get_attribute(i, false));
   sprintf(MyList, "%s\t%d", MyList, target.juice);
   sprintf(MyList, "%s\t%d", MyList, target.age);
   
   usedattack = target.get_weapon().get_attack(false, false, false);
   martialskill = usedattack->skill;
   
   sprintf(MyList, "%s\t%d", MyList, martialskill);
   sprintf(MyList, "%s\t%d", MyList, target.get_skill(SKILL_DODGE));
   sprintf(MyList, "%s\t%d", MyList, MAX(target.get_skill(SKILL_STEALTH), target.get_skill(SKILL_DISGUISE)));
   sprintf(MyList, "%s\t%d", MyList, target.get_skill(SKILL_SEDUCTION));
   sprintf(MyList, "%s\t%d", MyList, MAX(target.get_skill(SKILL_PERSUASION), target.get_skill(SKILL_PSYCHOLOGY)));
   
   PointerList = MyList;
   return PointerList;
}




/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/

/***********************************************************************************************************
 The following functions are intended to be placed in movies/movies.cpp when problems with compilation are solved.
 ***********************************************************************************************************/


/*Handles movies as they move through production, are released, and affect public opinion*/
void Advance_Movie(Movie *Film, char canseethings)
{
   int advanceprob = 0, i = 0, j = 0, targetopinion = 0, momentaryview = 0, viewdirection = 0, currentoutputalignment = 0, copymax = 0, LCSdirector = -1, LCSstar = -1, violence = 0, skillroll;
    
    
   //Bigger budget movies take longer to produce
   if (Film->budget == 0)
   {
      Film->budget = 1;
   }
    
    switch (moviefrequency)
    {
        case MOVIENUMBER_FREQUENT: advanceprob = films.size() * 100000 / Film->budget; break;
        case MOVIENUMBER_COMMON: advanceprob = films.size() * 200000 / Film->budget; break;
        case MOVIENUMBER_UNCOMMON: advanceprob = films.size() * 400000 / Film->budget; break;
        case MOVIENUMBER_RARE: advanceprob = films.size() * 800000 / Film->budget; break;
        case MOVIENUMBER_EXOTIC: advanceprob = films.size() * 1600000 / Film->budget; break;
        case MOVIENUMBER_NEVER: advanceprob = films.size() * 3200000 / Film->budget; break;
            //50000 is a good max movie budget
    }
   
   //Handle whether a movie moves on or not
   if ((LCSrandom(100) < advanceprob) && (Film->releasestage < MOVIERELEASE_THEATERS))
   {
      clearmessagearea();
      move(1, 0);
      gamelog.newline();
      Film->releasestage++;
      if (Film->releasestage < MOVIERELEASE_THEATERS)
      {
         addstr("Movie ", gamelog);
         addstr(Film->identifier, gamelog);
         switch (Film->releasestage)
         {
            case MOVIERELEASE_WRITING:
               addstr(" has had a script writer hired and the script is now being drafted.", gamelog);
               Film->initialpublicopinion = MIN(publicmood(LAW_MOOD), publicmood(LAW_STALIN));
               assign_movie_director_and_star(Film, canseethings);
               if (canseethings)
                  getch();
               break;
            case MOVIERELEASE_SHOOTING:
               addstr(" is now shooting film.", gamelog);
               if (canseethings)
                  getch();
               break;
            case MOVIERELEASE_EDITING:
               addstr(" has finished shooting and film is now being edited.", gamelog);
               if (canseethings)
                  getch();
               break;
            default:
               addstr(" Advance_Movie: a state that should not be possible called ", gamelog);
               addstr(Film->releasestage, gamelog);
               addstr(" has been reached! Report bug!", gamelog);
               getch();
               return;
         }
         
      }
      else //Release movie!
      {
         addstr("This month, ", gamelog);
         
         switch (Film->genre)
         {
             case GENRE_ACTION: addstr("an action movie was released. ", gamelog); violence = 5;break;
             case GENRE_ADVENTURE: addstr("an adventure movie was released. ", gamelog); violence = 2; break;
             case GENRE_COMEDY: addstr("a comedy movie was released. ", gamelog); violence = 1; break;
             case GENRE_DISASTER: addstr("a disaster movie was released. ", gamelog); violence = 1; break;
             case GENRE_DRAMA: addstr("a dramatic movie was released. ", gamelog); violence = 1; break;
             case GENRE_FANTASY: addstr("a fantasy movie was released. ", gamelog); violence = 2; break;
             case GENRE_HORROR: addstr("a horror movie was released. ", gamelog); violence = 1; break;
             case GENRE_MARTIALARTS: addstr("a martial arts film was released. ", gamelog); violence = 2; break;
             case GENRE_MONSTER: addstr("a monster movie was released. ", gamelog); violence = 1; break;
             case GENRE_MYSTERY: addstr("a mystery was released. ", gamelog); violence = 1; break;
             case GENRE_NOIR: addstr("a film noir was released. ", gamelog); violence = 3; break;
             case GENRE_PORNOGRAPHY: addstr("a pornographic movie was released. ", gamelog); violence = 0; break;
             case GENRE_ROMANCE: addstr("a romantic movie was released. ", gamelog); violence = 0; break;
             case GENRE_SCIFI: addstr("a science fiction movie was released. ", gamelog); violence = 4; break;
             case GENRE_SPACEOPERA: addstr("a space opera was released. ", gamelog); violence = 4; break;
             case GENRE_SPY: addstr("a spy thriller was released. ", gamelog); violence = 5; break;
             case GENRE_SUPERHERO: addstr("a superhero movie was released. ", gamelog); violence = 4; break;
             case GENRE_WAR: addstr("a war movie was released. ", gamelog); violence = 10; break;
             case GENRE_WESTERN: addstr("a western was released. ", gamelog); violence = 3; break;
             default: fprintf(stderr, "Advance_Movie: genre %d not found!\n", Film->genre); violence = 0; break;
         }
         
         addstr("This was movie #", gamelog);
         addstr(Film->identifier, gamelog);
         addstr(", inspired by ", gamelog);
         addstr(Film->Origin_Description, gamelog);
         gamelog.newline();
         move(3, 0);
         
         switch (Film->protagonistview)
         {
             case VIEW_GAY: addstr("It was about a gay person persecuted for xer orientation, ", gamelog); violence++; break;
             case VIEW_DEATHPENALTY: addstr("It features a person wrongly condemned to death, ", gamelog); violence += 3; break;
            case VIEW_TAXES: addstr("The protagonist is victimized by a regressive tax structure, ", gamelog); break;
             case VIEW_NUCLEARPOWER: addstr("The plot is about a scientist who works on nuclear energy, ", gamelog); violence += 3; break;
             case VIEW_ANIMALRESEARCH: addstr("One of the villains conducts unethical research on animals, ", gamelog); violence++; break;
            case VIEW_FOOD: addstr("It was about a farmer forced to grow exploitative food products, ", gamelog); break;
             case VIEW_POLICEBEHAVIOR: addstr("The protagonist was recruited into a major police force, ", gamelog); violence += 4; break;
             case VIEW_TORTURE: addstr("It's about an agent who gets creative extracting information from prisoners, ", gamelog); violence += 3; break;
             case VIEW_INTELLIGENCE: addstr("It's about a secret agent who has to spy on xer own people, ", gamelog); violence++; break;
             case VIEW_FREESPEECH: addstr("It was about about a writer convicted of publishing inflamatory ideas, ", gamelog); violence++; break;
             case VIEW_PATRIOTISM: addstr("The protagonist had to choose between loyalty to government and loyalty to nation, ", gamelog); violence += 2; break;
            case VIEW_GENETICS: addstr("The hero's story focuses on the dangers of genetic modification, ", gamelog); break;
            case VIEW_JUSTICES: addstr("It's about a judge who wrongfully convicted an innocent, ", gamelog); break;
             case VIEW_GUNCONTROL: addstr("It features a dealer who sells guns to criminals, ", gamelog); violence += 7; break;
            case VIEW_SWEATSHOPS: addstr("The protagonist's labor is exploited by xer employer, ", gamelog); break;
            case VIEW_POLLUTION: addstr("One aspect of the villain's plot is that it causes the destruction the hero's hometown through pollution, ", gamelog); break;
            case VIEW_CORPORATECULTURE: addstr("One of the protagonists tries to climb the corporate ladder, ", gamelog); break;
            case VIEW_CEOSALARY: addstr("The wealthy CEO of a large corporation is a major character, ", gamelog); break;
            case VIEW_WOMEN: addstr("It was about a woman in a male-dominated environment, ", gamelog); break;
            case VIEW_SEXUALFREEDOM: addstr("It was about a woman pressured to marry against her will, ", gamelog); break;
            case VIEW_ATHLETICS: addstr("One of the heroes was an athlete trying to promote awareness through xer sports persona, ", gamelog); break;
             case VIEW_CIVILRIGHTS: addstr("It was about a family suffering from racial discrimination, ", gamelog); violence++; break;
            case VIEW_DRUGS: addstr("A major character was featured using recreational drugs, ", gamelog); break;
            case VIEW_IMMIGRATION: addstr("The hero was a recent immigrant from a foriegn country, ", gamelog); break;
             case VIEW_MILITARY: addstr("It was about a soldier in a preemptive invasion, ", gamelog); violence += 10; break;
             case VIEW_UNITEDNATIONS: addstr("It was about a soldier on a peacekeeping mission, ", gamelog); violence += 8; break;
             case VIEW_PRISONS: addstr("The movie opens with a major character starting a prison riot, ", gamelog); violence += 4; break;
            case VIEW_ELECTIONS: addstr("The villain is a politician trying to fix xer re-election, ", gamelog); break;
            case VIEW_BIODIVERSITY: addstr("The hero was fighting to save endangered species, ", gamelog); break;
             case VIEW_RELIGION: addstr("The hero was under threat for xer religious beliefs, ", gamelog); violence++; break;
             case VIEW_AMERINDIANS: addstr("One of the heroes was hated for xer Native American heritage, ", gamelog); violence += 2; break;
             case VIEW_SUPERHUMANS: addstr("The villain was a threat to society with xer superhuman powers, ", gamelog); violence += 5; break;
            case VIEW_AMRADIO: addstr("It was about a radio personality who distorts news broadcasts, ", gamelog); break;
            case VIEW_CABLENEWS: addstr("It was about a news editor who advocates wrongful Conservative thought ", gamelog); break;
             case VIEW_LIBERALCRIMESQUAD: addstr("One of the main characters is a liberal terrorist, with a modus operandi not unlike that of the LCS, ", gamelog); violence += 5; break;
             case VIEW_LIBERALCRIMESQUADPOS: addstr("One of the main characters is a liberal freedom fighter, with a viewpoint similar to that of the LCS, ", gamelog); violence += 4; break;
             case VIEW_TERRAVITAE: addstr("One of the main characters is clearly inspired by Vivian Pines, ", gamelog); violence += 3; break;
             case VIEW_CONSERVATIVECRIMESQUAD: addstr("One of the main characters is a conservative terrorist, ", gamelog); violence += 10; break;
            default: addstr( "Advance Movie: protagonist view ");
               addstr(Film->protagonistview);
               addstr(" not found!");
               getch();
               break;
         }
         
         switch (Film->antagonistview)
         {
             case VIEW_GAY: addstr("while persons of non-standard sexual preference are routinely persecuted.", gamelog); violence++; break;
            case VIEW_DEATHPENALTY: addstr("while one of the characters' friends awaits execution in prison.", gamelog); break;
            case VIEW_TAXES: addstr("while working-class people are driven out of hearth and home by oppressive taxes.", gamelog); break;
             case VIEW_NUCLEARPOWER: addstr("while lingering radioactivity causes health problems for many of the characters.", gamelog); violence += 3; break;
            case VIEW_ANIMALRESEARCH: addstr("with a large part of the film set in an animal research facility.", gamelog); break;
            case VIEW_FOOD: addstr("while all of the food available is horribly exploitative.", gamelog); break;
             case VIEW_POLICEBEHAVIOR: addstr("with rampant brutality by law enforcement serving as a major theme.", gamelog); violence += 5; break;
             case VIEW_TORTURE: addstr("while another character suffers the aftereffects of being tortured.", gamelog); violence += 2; break;
            case VIEW_INTELLIGENCE: addstr("with a constant presence of government spying throughout.", gamelog); break;
            case VIEW_FREESPEECH: addstr("and the movie pulls the stops loose at criticizing government and the media.", gamelog); break;
             case VIEW_PATRIOTISM: addstr("with nationalistic expansion being a recurring theme in the film.", gamelog); violence += 6; break;
            case VIEW_GENETICS: addstr("while much of the food in the movie is specially bred or genetically modified.", gamelog); break;
            case VIEW_JUSTICES: addstr("while corruption in the legal system surfaces at many points in the movie.", gamelog); break;
             case VIEW_GUNCONTROL: addstr("with nearly everyone in the film armed with insanely dangerous weapons.", gamelog); violence += 8; break;
            case VIEW_SWEATSHOPS: addstr("while labor riots rage constantly in the background.", gamelog); break;
            case VIEW_POLLUTION: addstr("while the environment is assaulted on all sides by pollution.", gamelog); break;
            case VIEW_CORPORATECULTURE: addstr("while being bombarded with corporate lies.", gamelog); break;
            case VIEW_CEOSALARY: addstr("with an obvious class structure dividing the rich from the poor.", gamelog); break;
            case VIEW_WOMEN: addstr("while society relegates women to domestic and reproductive roles.", gamelog); break;
            case VIEW_SEXUALFREEDOM: addstr("while freedom of reproductive choice is stifled by the villains.", gamelog); break;
            case VIEW_ATHLETICS: addstr("all the while female athletes are forced out of their sport to preserve modesty.", gamelog); break;
            case VIEW_CIVILRIGHTS: addstr("with racial discrimination a defining characteristic of the film's villains.", gamelog); break;
             case VIEW_DRUGS: addstr("with a massive war on drugs being fought in the background.", gamelog); violence += 5; break;
            case VIEW_IMMIGRATION: addstr("while foriegners are consistently mistreated by the villains.", gamelog); break;
             case VIEW_MILITARY: addstr("set in the midst of a major, uncessary, war.", gamelog); violence += 10; break;
             case VIEW_UNITEDNATIONS: addstr("with a dictator guity of crimes against humanity as one of the villains.", gamelog); violence += 5; break;
             case VIEW_PRISONS: addstr("with prison-based gangs acting as footsoldiers for the villains.", gamelog); violence += 3; break;
            case VIEW_ELECTIONS: addstr("with constant political and electoral corruption in the background.", gamelog); break;
            case VIEW_BIODIVERSITY: addstr("with the rape of nature by humanity evident in almost every scene.", gamelog); break;
             case VIEW_RELIGION: addstr("and in which religious dissidents are burned alive for their beliefs.", gamelog); violence == 5; break;
             case VIEW_AMERINDIANS: addstr("and with Native American secondary characters being brutally mistreated.", gamelog); violence += 3; break;
            case VIEW_SUPERHUMANS: addstr("while the government passes more and more legislation limiting the rights of superhumans.", gamelog); break;
            case VIEW_AMRADIO: addstr("with major events in the story presented in the form of radio broadcasts and newspaper articles.", gamelog); break;
            case VIEW_CABLENEWS: addstr("with major events in the story presented in the form of television talkshows and newspaper articles.", gamelog); break;
             case VIEW_LIBERALCRIMESQUAD: addstr("with attacks by liberal terrorists responsible for some of the characters' motives.", gamelog); violence += 5; break;
            case VIEW_LIBERALCRIMESQUADPOS: addstr("while the movie debates the merits of being politically active.", gamelog); break;
             case VIEW_TERRAVITAE: addstr("with an organization clearly inspired by Terra Vitae providing support for the heroes.", gamelog); violence += 2; break;
             case VIEW_CONSERVATIVECRIMESQUAD: addstr("with attacks by conservative terrorists responsible for some of the characters' motives.", gamelog); violence += 10; break;
            default: fprintf(stderr, "Advance Movie: setting view %d not found\n", Film->antagonistview); break;
         }
         
         gamelog.newline();
         move(6, 0);
          
         
         //Determine the movie's political alignment
         if ((Film->inspirationalignment == ALIGN_STALINIST) && ((Film->initialpublicopinion + Film->liberalscriptediting) < 75))
            Film->impactalignment = ALIGN_STALINIST;
         else if ((Film->inspirationalignment == ALIGN_LIBERAL) && ((Film->initialpublicopinion + Film->liberalscriptediting) < 25))
            Film->impactalignment = ALIGN_STALINIST;
         else if ((Film->inspirationalignment == ALIGN_ELITELIBERAL) && ((Film->initialpublicopinion + Film->liberalscriptediting) < 0))
            Film->impactalignment = ALIGN_STALINIST;
         else
         {
            currentoutputalignment = 25 + (25 * Film->inspirationalignment) + Film->initialpublicopinion + Film->liberalscriptediting;
            
            for (int p = 0; p < pool.size(); p++)
            {
               if (pool[p]->id == Film->leadid)
               {
                  currentoutputalignment += 25;
                  LCSstar = p;
               }
               if (pool[p]->id == Film->directorid)
               {
                  currentoutputalignment += 25;
                  LCSdirector = p;
               }
            }
            
            
            if (currentoutputalignment <= 25)
               Film->impactalignment = ALIGN_ARCHCONSERVATIVE;
            else if (currentoutputalignment <= 75)
               Film->impactalignment = ALIGN_CONSERVATIVE;
            else if (currentoutputalignment <= 125)
               Film->impactalignment = ALIGN_MODERATE;
            else if (currentoutputalignment <= 175)
               Film->impactalignment = ALIGN_LIBERAL;
            else
               Film->impactalignment = ALIGN_ELITELIBERAL;
         }
         
         switch (Film->impactalignment)
         {
            case ALIGN_ELITELIBERAL:
                 set_color(COLOR_GREEN,COLOR_BLACK,1);
                 addstr("It was a shining example of progressive elite Liberalism!", gamelog);
                 violence += 0;
                 break;
            case ALIGN_LIBERAL:
                 set_color(COLOR_BLUE,COLOR_BLACK,1);
                 addstr("While not perfect, the film had a pervasive Liberal viewpoint.", gamelog);
                 violence += 1;
                 break;
            case ALIGN_MODERATE:
                 set_color(COLOR_YELLOW,COLOR_BLACK,1);
                 addstr("Both Liberal and Conservative political agendas were represented in this film.", gamelog);
                 violence += 2;
                 break;
            case ALIGN_CONSERVATIVE:
                 set_color(COLOR_MAGENTA,COLOR_BLACK,1);
                 addstr("Though not wholly evil, there was a strong Conservative influence throughout.", gamelog);
                 violence += 3;
                 break;
            case ALIGN_ARCHCONSERVATIVE:
                 set_color(COLOR_RED,COLOR_BLACK,1);
                 addstr("It was a foul Conservative mockery of everything Liberal and decent!", gamelog);
                 violence += 4;
                 break;
            case ALIGN_STALINIST:
                 set_color(COLOR_RED,COLOR_BLACK,1);
                 addstr("The movie would have glorified the Revolution, but with wholly Stalinist lies!", gamelog);
                 violence += 4;
                 break;
            default: fprintf(stderr, "Advance_Movie: alignment %d not found!\n", Film->genre); break;
         }
          set_color(COLOR_WHITE,COLOR_BLACK,1);
         
         gamelog.newline();
         
         move(22, 0);
         
         //Determine the movie's impact
         for (Film->impactquality = 0; LCSrandom((1 + Film->impactquality) * 10000) < Film->budget; Film->impactquality++);
         
         //Impact of script editing
         Film->impactquality += abs(Film->liberalscriptediting / 50);
         
         //LCS actor and director skills increase movie quality
         if ((LCSstar >= 0) && (Film->impactalignment >= ALIGN_MODERATE))
         {
            skillroll = pool[LCSstar]->skill_roll(SKILL_DISGUISE);
            if (skillroll >= DIFFICULTY_HEROIC)
               Film->impactquality += 2;
            else if (skillroll >= DIFFICULTY_HARD)
               Film->impactquality += 1;
            else if (skillroll < DIFFICULTY_AVERAGE)
               Film->impactquality -= 1;
            pool[LCSstar]->train(SKILL_DISGUISE, 50);
         }
         else if (LCSstar >= 0)
         {
            if (Film->impactalignment <= ALIGN_MODERATE)
               pool[LCSstar]->infiltration += 0.30f; //People less think you're a secret liberal if you appear in a conservative movie
            else
               pool[LCSstar]->infiltration -= 0.30f;
            pool[LCSstar]->train(SKILL_DISGUISE, 25);
         }
         if ((LCSdirector >= 0) && (Film->impactalignment >= ALIGN_MODERATE) && LCSstar >= 0)
         {
            skillroll = pool[LCSstar]->skill_roll(SKILL_PSYCHOLOGY);
            if (skillroll >= DIFFICULTY_HEROIC)
               Film->impactquality += 2;
            else if (skillroll >= DIFFICULTY_HARD)
               Film->impactquality += 1;
            else if (skillroll < DIFFICULTY_AVERAGE)
               Film->impactquality -= 1;
            pool[LCSstar]->train(SKILL_PSYCHOLOGY, 50);
         }
         else if (LCSdirector >= 0)
         {
            if (Film->impactalignment <= ALIGN_MODERATE)
               pool[LCSdirector]->infiltration += 0.30f; //People less think you're a secret liberal if you direct a conservative movie
            else
               pool[LCSdirector]->infiltration -= 0.30f;
            pool[LCSdirector]->train(SKILL_PSYCHOLOGY, 25);
         }
         
         if (Film->impactquality < 0)
            Film->impactquality = 0;
         
          //Narrate movie here, before impact soon
          Narrate_Movie_Events(Film->genre, Film->protagonistview, Film->antagonistview, Film->impactalignment, Film->impactquality, canseethings);
          gamelog.newline();
         
         if (Film->impactquality == 0)
         {
            addstr("The movie was utterly forgettable, and might as well not have been released.", gamelog);
            Film->releasestage = MOVIERELEASE_FORGOTTEN;
             global_violence_counter += 0; //Movie forgotten!
         }
         else if (Film->impactquality == 1)
         {
             addstr("The movie had mediocre reviews, and probably won't stay in the theaters for long.", gamelog);
             global_violence_counter += violence / 13;
         }
         else if (Film->impactquality == 2)
         {
             addstr("It was a seasonal blockbuster, with likely minor but non-zero lasting impression.", gamelog);
             global_violence_counter += violence / 8;
         }
         else if (Film->impactquality < 5)
         {
             addstr("It was critically acclaimed, one of the significant movies of the year.", gamelog);
             global_violence_counter += violence / 5;
         }
         else if (Film->impactquality < 7)
         {
             addstr("It was an amazing film, and will be remembered for some time.", gamelog);
             global_violence_counter += violence / 3;
         }
         else if (Film->impactquality < 10)
         {
             addstr("This movie will become a true classic, to be watched and remembered for decades.", gamelog);
             global_violence_counter += violence / 2;
         }
         else
         {
             addstr("Verily, this movie will go down in history as one of the greatest films ever.", gamelog);
             global_violence_counter += violence;
         }
         
         if (canseethings)
            getch();
         gamelog.newline();
         move(23, 0);
         
         if (Film->impactalignment >= ALIGN_MODERATE) //Juice successful liberals!
         {
            if (LCSdirector >= 0)
               addjuice(*pool[LCSdirector], Film->impactquality * (1 + Film->impactalignment), 1000);
            if (LCSstar >= 0)
               addjuice(*pool[LCSstar], Film->impactquality * (1 + Film->impactalignment), 1000);
         }
         
         erase();
         
         //Will there be a sequel?
         if (Film->impactalignment == ALIGN_STALINIST) //Hero becomes villain
            CheckMovieInspiration(10 * Film->impactquality, Film->genre, -1, Film->protagonistview, Film->inspirationalignment, INSPIRATION_SEQUEL, -1, canseethings);
         else
            CheckMovieInspiration(10 * Film->impactquality, Film->genre, Film->protagonistview, -1, Film->inspirationalignment, INSPIRATION_SEQUEL, -1, canseethings);
         
         //How about a copycat?
         for (i = 0, copymax = Film->impactquality * 2; i < copymax; i++)
         {
            int localgenre, localprotagonist, localantagonist;
            if (!LCSrandom(4))
               localgenre = LCSrandom(GENRENUM);
            else
               localgenre = Film->genre;
            if (!LCSrandom(4))
               localprotagonist = -1;
            else
               localprotagonist = Film->protagonistview;
            if (!LCSrandom(4))
               localantagonist = -1;
            else
               localantagonist = Film->antagonistview;
            
            CheckMovieInspiration(i + 1, localgenre, localprotagonist, localantagonist, Film->impactalignment, INSPIRATION_COPYCAT, -1, canseethings);
         }
         
         erase();
          
          //Revolutionary armies
          movie_impact_armies(Film);
        }
     }
     
   
   
   //Movies that are released affect public opinion
   if (Film->releasestage >= MOVIERELEASE_THEATERS)
   {
      for (i = 0; i < 2; i++)
      {
         if (i == 0)
            momentaryview = Film->protagonistview;
         else
            momentaryview = Film->antagonistview;
         
         //Determine where the movie wants public opinion to be
         switch (Film->impactalignment)
         {
            case ALIGN_ARCHCONSERVATIVE: targetopinion = 0; break;
            case ALIGN_CONSERVATIVE: targetopinion = 25; break;
            case ALIGN_MODERATE: targetopinion = 50; break;
            case ALIGN_LIBERAL: targetopinion = 75; break;
            case ALIGN_ELITELIBERAL: targetopinion = 100; break;
            case ALIGN_STALINIST:
               if (stalinview(momentaryview, false))
                  targetopinion = 100;
               else
                  targetopinion = 0;
               break;
            default:
               addstr("Advance_Movie: movie ");
               addstr(Film->identifier);
               addstr(" has bad alignment ");
               addstr(Film->impactalignment);
               getch();
               exit(1);
         }
         
         //Determine the direction of public opinion shift and shift it directly if the movie is still in the theaters
         if (attitude[momentaryview] > targetopinion)
         {
            viewdirection = 1;
            if (Film->releasestage == MOVIERELEASE_THEATERS)
            {
               if ((attitude[momentaryview] - Film->impactquality) > targetopinion)
                  attitude[momentaryview] -= Film->impactquality;
               else
                  attitude[momentaryview] = targetopinion;
            }
         }
         else if (attitude[momentaryview] < targetopinion)
         {
            viewdirection = -1;
            if (Film->releasestage == MOVIERELEASE_THEATERS)
            {
               if ((attitude[momentaryview] + Film->impactquality) < targetopinion)
                  attitude[momentaryview] += Film->impactquality;
               else
                  attitude[momentaryview] = targetopinion;
            }
         }
         else //attitude[momentaryview] == targetopinion
            viewdirection = 0;
         
         //All movies in theaters or post-theaters have background effects
         background_liberal_influence[momentaryview] += 20 * viewdirection * Film->impactquality;
      }
      
      
      if (Film->releasestage == MOVIERELEASE_THEATERS)
      {
         Film->budget -= LCSrandom(100000) / (10 + Film->impactquality);
         if (Film->budget < 0)
         {
            move(17, 0);
            addstr("Movie #", gamelog);
            addstr(Film->identifier, gamelog);
            addstr(" has left the theaters.", gamelog);
            Film->releasestage = MOVIERELEASE_VIDEO;
            if (canseethings)
               getch();
         }
      }
      else if (Film->releasestage == MOVIERELEASE_VIDEO)
      {
         if (!LCSrandom(10 + Film->impactquality))
         {
            Film->impactquality--;
            if (Film->impactquality <= 0)
               Film->releasestage = MOVIERELEASE_FORGOTTEN;
         }
      }
   }
   
   
}

/* Creates a lover for the selected movie character (but does not announce it!) */
int Assign_Lover_To_Movie_Character(int characterindex)
{
   Moviecharacter *LocalCharacter = movieactors[characterindex];
   Moviecharacter *LoverCharacter = new Moviecharacter;
   int gaychance = 0;
   
   //Determine gay lover probability
   if (LocalCharacter->issue == VIEW_GAY)
   {
      if (LocalCharacter->alignment <= CHARACTERALIGN_ANTIHERO)
         gaychance = 100;
      else
         gaychance = 0;
   }
   else if ((LocalCharacter->issue == VIEW_TERRAVITAE) && (LocalCharacter->gender == GENDER_FEMALE) && (LocalCharacter->alignment <= CHARACTERALIGN_ANTIHERO))
      gaychance = 0; //Vivian Pines is heterosexual (although she can still be seduced by LCS women)
   else
   {
      if (law[LAW_GAY] == ALIGN_ELITELIBERAL)
         gaychance = 10;
      else if (law[LAW_GAY] == ALIGN_LIBERAL)
         gaychance = 8;
      else if (law[LAW_GAY] == ALIGN_MODERATE)
         gaychance = 6;
      else if (law[LAW_GAY] == ALIGN_CONSERVATIVE)
         gaychance = 4;
      else
         gaychance = 0;
   }
   if (LocalCharacter->issue == VIEW_WOMEN)
   {
      if (LocalCharacter->alignment <= CHARACTERALIGN_ANTIHERO)
         gaychance *= 2;
      else
         gaychance /= 2;
   }
   
   //Cannot be more than 20%
   gaychance = MIN(20, gaychance);
   
   //Determine lover's gender
   if (LCSrandom(100) < gaychance)
      LoverCharacter->gender = LocalCharacter->gender;
   else if (LocalCharacter->gender == GENDER_MALE)
      LoverCharacter->gender = GENDER_FEMALE;
   else
      LoverCharacter->gender = GENDER_MALE;
   
   //And everything else
   generate_name(LoverCharacter->Name, LoverCharacter->gender);
   LoverCharacter->genre = movieactors[characterindex]->genre;
   LoverCharacter->alignment = LocalCharacter->alignment;
   LoverCharacter->issue = LocalCharacter->issue;
   LoverCharacter->alive = 1;
   LoverCharacter->preferredrole = CHARACTERROLE_LOVEINTEREST;
   LoverCharacter->lover = characterindex;
      
   movieactors.push_back(LoverCharacter);
   return movieactors.size() - 1;
}

void assign_movie_director_and_star(Movie *Film, char canseethings)
{
    int p = 0, odds = 0, leadp = -1, directorp = -1;
    //Movie character variables
    int i = 0, focalcharacter = -1, lovercharacter = -1, maxgood = -1, maxevil = -1, iamnamed = 0, hiringbudget = Film->budget;
   
   for (p = 0; p < pool.size(); p++)
   {
      if (pool[p]->location < 0)
         continue;
      
      if ((pool[p]->flag & CREATUREFLAG_SLEEPER) && (location[pool[p]->location]->type == SITE_MEDIA_MOVIES))
      {
         if ((pool[p]->type == CREATURE_ACTOR) && (Film->leadid < 0))
         {
            odds = (pool[p]->infiltration * 100);
            if (LCSrandom(100) < odds)
            {
               Film->leadid = pool[p]->id;
                leadp = p;
               if (canseethings)
               {
                  addstr(" Sleeper ", gamelog);
                  addstr(pool[p]->name, gamelog);
                  addstr(" has been chosen as the star! ", gamelog);
               }
               
               pool[p]->infiltration -= 0.25f;
               if (pool[p]->infiltration < 0.0f)
                  pool[p]->infiltration = 0;
            }
         }
         
         if ((pool[p]->type == CREATURE_DIRECTOR) && (Film->directorid < 0))
         {
            odds = (pool[p]->infiltration * 100);
            if (LCSrandom(100) < odds)
            {
               Film->directorid = pool[p]->id;
                directorp = p;
               if (canseethings)
               {
                  addstr(" Sleeper ", gamelog);
                  addstr(pool[p]->name, gamelog);
                  addstr(" has been chosen as the director! ", gamelog);
               }
               
               pool[p]->infiltration -= 0.125f; //Less for directors because they're harder to get
               if (pool[p]->infiltration < 0.0f)
                  pool[p]->infiltration = 0;
            }
         }
      }
   }
    
    
    //Movie characters
    
    for (i = 0; i < 4; i++)
    {
        //Bookkeeping
        focalcharacter = -1;
        lovercharacter = -1;
        maxgood = -1;
        maxevil = -1;
        iamnamed = 0;
        
        if (i == 0) //Star and protagonist
        {
            if (Film->leadid >= 0)
            {
                maxgood = CHARACTERALIGN_HERO;
                if (pool[leadp]->infiltration < 0.0f)
                    maxevil = CHARACTERALIGN_ANTIVILLAIN;
                else if (pool[leadp]->infiltration < 0.25f)
                    maxevil = CHARACTERALIGN_ANTIHERO;
                else
                    maxevil = CHARACTERALIGN_HERO;
            }
            else
            {
                maxgood = CHARACTERALIGN_ANTIHERO;
                maxevil = CHARACTERALIGN_VILLAIN;
            }
            
            focalcharacter = Find_Movie_Character(Film->genre, Film->protagonistview, CHARACTERROLE_PROTAGONIST_HENCHMAN, maxgood, maxevil);
            if (Film->leadid >= 0)
            {
                if (pool[leadp]->gender_liberal != movieactors[focalcharacter]->gender)
                {
                    if (movieactors[focalcharacter]->lover >= 0)
                        lovercharacter = movieactors[focalcharacter]->lover;
                    else
                        lovercharacter = Assign_Lover_To_Movie_Character(focalcharacter);
                    
                    if (pool[leadp]->gender_liberal == movieactors[lovercharacter]->gender)
                        iamnamed = 1;
                }
                else
                    iamnamed = 1;
                
                if (iamnamed)
                {
                    addstr(pool[leadp]->name);
                    addstr(" will be playing the ");
                    if ((movieactors[focalcharacter]->gender == GENDER_MALE) && (movieactors[focalcharacter]->alignment == CHARACTERALIGN_HERO))
                        addstr("hero");
                    else if ((movieactors[focalcharacter]->gender == GENDER_MALE) && (movieactors[focalcharacter]->alignment == CHARACTERALIGN_ANTIHERO))
                        addstr("antihero");
                    else if ((movieactors[focalcharacter]->gender == GENDER_FEMALE) && (movieactors[focalcharacter]->alignment == CHARACTERALIGN_HERO))
                        addstr("heroine");
                    else if ((movieactors[focalcharacter]->gender == GENDER_FEMALE) && (movieactors[focalcharacter]->alignment == CHARACTERALIGN_ANTIHERO))
                        addstr("antiheroine");
                    else
                        addstr("antivillain protagonist");
                    
                    if (lovercharacter < 0)
                    {
                        addstr(" ");
                        addstr(movieactors[focalcharacter]->Name);
                    }
                    else
                    {
                        addstr("'s ");
                        addstr(lover_type_name(lovercharacter));
                        addstr(" ");
                        addstr(movieactors[focalcharacter]->Name);
                    }
                    addstr(".");
                }
                else
                {
                    addstr("The Conservative lead actor will play the ");
                    if ((movieactors[focalcharacter]->gender == GENDER_MALE) && (movieactors[focalcharacter]->alignment == CHARACTERALIGN_HERO))
                        addstr("hero");
                    else if ((movieactors[focalcharacter]->gender == GENDER_MALE) && (movieactors[focalcharacter]->alignment == CHARACTERALIGN_ANTIHERO))
                        addstr("antihero");
                    else if ((movieactors[focalcharacter]->gender == GENDER_FEMALE) && (movieactors[focalcharacter]->alignment == CHARACTERALIGN_HERO))
                        addstr("heroine");
                    else if ((movieactors[focalcharacter]->gender == GENDER_FEMALE) && (movieactors[focalcharacter]->alignment == CHARACTERALIGN_ANTIHERO))
                        addstr("antiheroine");
                    else
                        addstr("antivillain protagonist");
                    addstr(", ");
                    addstr(movieactors[focalcharacter]->Name);
                }
            }
        }
        else if (i == 1) //Director and antagonist
        {
            if (Film->directorid >= 0)
            {
                maxevil = CHARACTERALIGN_VILLAIN;
                if (pool[directorp]->infiltration < 0.0f)
                    maxgood = CHARACTERALIGN_ANTIHERO;
                else if (pool[directorp]->infiltration < 0.25f)
                    maxgood = CHARACTERALIGN_ANTIVILLAIN;
                else
                    maxgood = CHARACTERALIGN_VILLAIN;
            }
            else
            {
                maxgood = CHARACTERALIGN_ANTIHERO;
                maxevil = CHARACTERALIGN_ANTIVILLAIN;
            }
            focalcharacter = Find_Movie_Character(Film->genre, Film->antagonistview, CHARACTERROLE_MAJORANTAGONIST, maxgood, maxevil);
            
            if (Film->directorid >= 0)
            {
                if (pool[directorp]->gender_liberal != movieactors[focalcharacter]->gender)
                {
                    if (movieactors[focalcharacter]->lover >= 0)
                        lovercharacter = movieactors[focalcharacter]->lover;
                    else
                        lovercharacter = Assign_Lover_To_Movie_Character(focalcharacter);
                    
                    if (pool[directorp]->gender_liberal == movieactors[lovercharacter]->gender)
                        iamnamed = 1;
                }
                else
                    iamnamed = 1;
                
                if (iamnamed)
                {
                    addstr(pool[directorp]->name);
                    addstr(" will be playing the ");
                    if (movieactors[focalcharacter]->alignment == CHARACTERALIGN_VILLAIN)
                        addstr(" villain");
                    else if (movieactors[focalcharacter]->alignment == CHARACTERALIGN_ANTIVILLAIN)
                        addstr(" antivillain");
                    else
                        addstr(" sympathetic antagonist");
                    
                    if (lovercharacter < 0)
                    {
                        addstr(" ");
                        addstr(movieactors[focalcharacter]->Name);
                    }
                    else
                    {
                        addstr("'s ");
                        addstr(lover_type_name(lovercharacter));
                        addstr(" ");
                        addstr(movieactors[focalcharacter]->Name);
                    }
                    addstr(".");
                }
                else
                {
                    addstr("The Conservative director will xerself play the ");
                    if (movieactors[focalcharacter]->alignment == CHARACTERALIGN_VILLAIN)
                        addstr(" villain");
                    else if (movieactors[focalcharacter]->alignment == CHARACTERALIGN_ANTIVILLAIN)
                        addstr(" antivillain");
                    else
                        addstr(" sympathetic antagonist");
                    addstr(", ");
                    addstr(movieactors[focalcharacter]->Name);
                }
            }
        }
        else if (i == 2) //Producer and sidekick
        {
            switch (Film->inspirationalignment)
            {
                case ALIGN_ARCHCONSERVATIVE: maxgood = CHARACTERALIGN_ANTIVILLAIN; maxevil = CHARACTERALIGN_VILLAIN; break;
                case ALIGN_CONSERVATIVE: maxgood = CHARACTERALIGN_ANTIHERO; maxevil = CHARACTERALIGN_VILLAIN; break;
                case ALIGN_MODERATE: maxgood = CHARACTERALIGN_ANTIHERO; maxevil = CHARACTERALIGN_ANTIVILLAIN; break;
                case ALIGN_LIBERAL: maxgood = CHARACTERALIGN_HERO; maxevil = CHARACTERALIGN_ANTIVILLAIN; break;
                case ALIGN_ELITELIBERAL: maxgood = CHARACTERALIGN_HERO; maxevil = CHARACTERALIGN_ANTIHERO; break;
                case ALIGN_STALINIST: maxgood = CHARACTERALIGN_HERO; maxevil = CHARACTERALIGN_VILLAIN; break;
                default: addstr("assign_movie_director_and_star: producer alignment error!"); getch(); exit(1);
            }
                focalcharacter = Find_Movie_Character(Film->genre, Film->antagonistview, CHARACTERROLE_MAJORANTAGONIST, maxgood, maxevil);
            
            addstr("The producer will xerself play the sidekick, ");
            addstr(movieactors[focalcharacter]->Name);
        }
        else if (i == 3) //Other characters as budget allows!
        {
            if (Film->inspirationalignment == ALIGN_STALINIST)
            {
                maxgood = ALIGN_ARCHCONSERVATIVE;
                maxevil = ALIGN_ARCHCONSERVATIVE;
            }
            else
            {
                maxgood = Film->inspirationalignment;
                maxevil = Film->inspirationalignment;
            }
            if (Film->leadid >= 0)
                maxgood += (pool[leadp]->infiltration * 5.0f);
            else
                maxgood--;
            if (Film->directorid >= 0)
                maxevil += (pool[directorp]->infiltration * 5.0f);
            else
                maxgood--;
            
            if (maxgood > 2)
                maxgood = CHARACTERALIGN_HERO;
            else if (maxgood < 0)
                maxgood = CHARACTERALIGN_ANTIVILLAIN;
            else
                maxgood = CHARACTERALIGN_ANTIHERO;
            
            if (maxevil < -2)
                maxgood = CHARACTERALIGN_VILLAIN;
            else if (maxgood > 0)
                maxgood = CHARACTERALIGN_ANTIHERO;
            else
                maxgood = CHARACTERALIGN_ANTIVILLAIN;
            
            if (maxgood > maxevil)
                maxgood = maxevil;
            
            if (LCSrandom(2))
            {
                focalcharacter = Find_Movie_Character(Film->genre, Film->antagonistview, CHARACTERROLE_PROTAGONIST_HENCHMAN, maxgood, maxevil);
                addstr("; ");
                addstr(movieactors[focalcharacter]->Name);
                addstr(" will be an additional protagonist.");
            }
            else
            {
                focalcharacter = Find_Movie_Character(Film->genre, Film->antagonistview, CHARACTERROLE_SIDEKICK, maxgood, maxevil);
                addstr("; ");
                addstr(movieactors[focalcharacter]->Name);
                addstr(" will be an additional sidekick.");
            }
        }
    }
}


/*Returns a probability for which to create a movie*/
int check_date_for_movie_probability(Creature &Seducer, Creature &Target, int reciprocal)
{
   int qualitycount = 0, gaymultiplier = 4, qualityresult = 0, i = 0, currenttype = -1;
   
   if (Seducer.get_attribute(ATTRIBUTE_HEALTH, false) >= 10)
      qualitycount++;
   if (Seducer.get_attribute(ATTRIBUTE_INTELLIGENCE, false) >= 10)
      qualitycount++;
   if (Target.get_attribute(ATTRIBUTE_HEALTH, false) >= 10)
      qualitycount++;
   if (Target.get_attribute(ATTRIBUTE_INTELLIGENCE, false) >= 10)
      qualitycount++;
   
   for (i = 0; i < 2; i++)
   {
      if (i == 0)
         currenttype = Seducer.type;
      else
         currenttype = Target.type;
      
      switch (currenttype)
      {
         case CREATURE_CORPORATE_CEO:
         case CREATURE_CORPORATE_MANAGER:
         case CREATURE_JUDGE_CONSERVATIVE:
         case CREATURE_SCIENTIST_EMINENT:
         case CREATURE_POLITICIAN:
         case CREATURE_MAFIA_DON:
         case CREATURE_RADIOPERSONALITY:
         case CREATURE_NEWSANCHOR:
         case CREATURE_SUPERHERO:
         case CREATURE_SUPERCRIMINAL:
         case CREATURE_TERRAVITAE_LEADER:
         case CREATURE_TERRAVITAE_AGENT:
         case CREATURE_AGENT:
            qualitycount++;
            break;
         default: break;
      }
   }
   
   qualityresult = qualitycount * qualitycount * 2;
   
   
   if (law[LAW_GAY] > 0)
      gaymultiplier = 0;
   else if (Seducer.gender_conservative == Target.gender_conservative)
      gaymultiplier = 0;
   else if (law[LAW_GAY] == 0)
      gaymultiplier = 2;
   else if (law[LAW_GAY] == -1)
      gaymultiplier = 4;
   else if (law[LAW_GAY] == -2)
      gaymultiplier = 8;
   
   return (qualityresult + (gaymultiplier * qualitycount)) / reciprocal;
}


/*Gets an alignment for a movie based on whether the seducer and target are caught for sexual crimes*/
int check_date_movie_alignment(Creature &Seducer, Creature &Target)
{
   if (Seducer.crimes_suspected[LAWFLAG_SEXUALTREASON] > 0)
      return ALIGN_LIBERAL;
   else if (Seducer.crimes_suspected[LAWFLAG_ADULTERY] > 0)
      return ALIGN_LIBERAL;
   else if (Target.crimes_suspected[LAWFLAG_SEXUALTREASON] > 0)
      return ALIGN_LIBERAL;
   else if (Target.crimes_suspected[LAWFLAG_HOMOSEXUALITY] > 0)
      return ALIGN_LIBERAL;
   else
      return ALIGN_ELITELIBERAL;
}


/*Creates movies based on a trial and verdict for a liberal*/
void CheckLiberalForCourtroomMovies(Creature &Defendant, int alignment)
{
   int i = 0, j = 0, k = 0, l = 0, seriousness = 0;
   int genrelist[GENRENUM];
   int settinglist[VIEWNUM];
   int protagonistlist[VIEWNUM];
    
    for (j = 0; j < GENRENUM; j++)
       genrelist[j] = 0;
    for (j = 0; j < VIEWNUM; j++)
    {
       settinglist[j] = 0;
       protagonistlist[j] = 0;
    }
    
    protagonistlist[get_movie_view_for_creature(Defendant)]++;
    genrelist[GENRE_DRAMA]++;
    settinglist[VIEW_JUSTICES]++;
    if (Defendant.deathpenalty)
       protagonistlist[VIEW_DEATHPENALTY]++;
    else if (Defendant.sentence)
       protagonistlist[VIEW_PRISONS]++;
    else
       settinglist[VIEW_POLICEBEHAVIOR]++;
   
   
   for (i = 0; i < LAWFLAGNUM; i++)
   {
      if (Defendant.crimes_suspected[i] > 0)
      {
         switch (i)
         {
            case LAWFLAG_KIDNAPPING: seriousness = 8; break;
            case LAWFLAG_THEFT: seriousness = 1; break;
            case LAWFLAG_CARTHEFT: seriousness = 3; break;
            case LAWFLAG_INFORMATION: seriousness = 3; break;
            case LAWFLAG_COMMERCE: seriousness = 3; break;
            case LAWFLAG_CCFRAUD: seriousness = 3; break;
            case LAWFLAG_BURIAL: seriousness = 3; break;
            case LAWFLAG_PROSTITUTION: seriousness = 1; break;
            case LAWFLAG_DISTURBANCE: seriousness = 1; break;
            case LAWFLAG_PUBLICNUDITY: seriousness = 1; break;
            case LAWFLAG_ATHLETICS: seriousness = 1; break;
            case LAWFLAG_HIREILLEGAL: seriousness = 1; break;
            case LAWFLAG_RACKETEERING: seriousness = 10; break;
            case LAWFLAG_BROWNIES:
               if (law[LAW_DRUGS] == -2)
                  seriousness = 19;
               else if (law[LAW_DRUGS] == -1)
                  seriousness = 10;
               else if (law[LAW_DRUGS] == 0)
                  seriousness = 3;
               else
                  seriousness = 1;
               break;
            case LAWFLAG_BREAKING: seriousness = 1; break;
            case LAWFLAG_TERRORISM: seriousness = 25; break;
            case LAWFLAG_BANKROBBERY: seriousness = 7; break;
            case LAWFLAG_JURY: seriousness = 7; break;
            case LAWFLAG_HELPESCAPE: seriousness = 7; break;
            case LAWFLAG_ESCAPED: seriousness = 4; break;
            case LAWFLAG_RESIST: seriousness = 1; break;
            case LAWFLAG_EXTORTION: seriousness = 3; break;
            case LAWFLAG_SPEECH: seriousness = 2; break;
            case LAWFLAG_VANDALISM: seriousness = 1; break;
            case LAWFLAG_ARSON: seriousness = 4; break;
            case LAWFLAG_ARMEDASSAULT: seriousness = 4; break;
            case LAWFLAG_ASSAULT: seriousness = 2; break;
            case LAWFLAG_ADULTERY:
               if (law[LAW_SEXUALFREEDOM] == -2)
                  seriousness = 25;
               else if (law[LAW_SEXUALFREEDOM] == -1)
                  seriousness = 5;
               else
                  seriousness = 1;
               break;
            case LAWFLAG_HOMOSEXUALITY:
               if (law[LAW_GAY] == -2)
                  seriousness = 25;
               else if (law[LAW_GAY] == -1)
                  seriousness = 5;
               else
                  seriousness = 1;
               break;
            case LAWFLAG_BURNFLAG:
               if (law[LAW_FLAGBURNING] == -2)
                  seriousness = 25;
               else if (law[LAW_FLAGBURNING] == -1)
                  seriousness = 6;
               else
                  seriousness = 1;
               break;
            case LAWFLAG_MURDER: seriousness = 25; break;
            case LAWFLAG_TREASON: seriousness = 50; break;
            case LAWFLAG_MAGIC: seriousness = 25; break;
            case LAWFLAG_SUPERHUMAN: seriousness = 50; break;
            case LAWFLAG_SEXUALTREASON: seriousness = 50; break;
            case LAWFLAG_LOITERING: seriousness = 0; break;
         }
         
         seriousness = 5 + sqrt(Defendant.crimes_suspected[i] * seriousness);
         
         
         switch (i)
         {
            case LAWFLAG_SEXUALTREASON:
               genrelist[GENRE_PORNOGRAPHY]++;
               genrelist[GENRE_ROMANCE]++;
               protagonistlist[VIEW_SEXUALFREEDOM]++;
               settinglist[VIEW_SEXUALFREEDOM]++;
               break;
            case LAWFLAG_TREASON:
               genrelist[GENRE_SPY]++;
               genrelist[GENRE_WAR]++;
               protagonistlist[VIEW_PATRIOTISM]++;
               settinglist[VIEW_INTELLIGENCE]++;
               settinglist[VIEW_MILITARY]++;
               settinglist[VIEW_UNITEDNATIONS]++;
               break;
            case LAWFLAG_SUPERHUMAN:
               genrelist[GENRE_SUPERHERO]++;
               protagonistlist[VIEW_PATRIOTISM]++;
               protagonistlist[VIEW_SUPERHUMANS]++;
               settinglist[VIEW_INTELLIGENCE]++;
               settinglist[VIEW_SUPERHUMANS]++;
               break;
            case LAWFLAG_TERRORISM:
               genrelist[GENRE_SPY]++;
               genrelist[GENRE_WAR]++;
               protagonistlist[VIEW_LIBERALCRIMESQUAD]++;
               protagonistlist[VIEW_CONSERVATIVECRIMESQUAD]++;
               protagonistlist[VIEW_TERRAVITAE]++;
               settinglist[VIEW_INTELLIGENCE]++;
               settinglist[VIEW_TORTURE]++;
               settinglist[VIEW_UNITEDNATIONS]++;
               break;
            case LAWFLAG_MURDER:
               genrelist[GENRE_MYSTERY]++;
               settinglist[VIEW_GUNCONTROL]++;
               break;
            case LAWFLAG_KIDNAPPING:
               genrelist[GENRE_NOIR]++;
               break;
            case LAWFLAG_BANKROBBERY:
               genrelist[GENRE_NOIR]++;
               settinglist[VIEW_TAXES]++;
               break;
            case LAWFLAG_ARSON:
               genrelist[GENRE_HORROR]++;
               break;
            case LAWFLAG_MAGIC:
               genrelist[GENRE_HORROR]++;
               protagonistlist[VIEW_RELIGION]++;
               break;
            case LAWFLAG_BURNFLAG:
               settinglist[VIEW_MILITARY]++;
               protagonistlist[VIEW_PATRIOTISM]++;
               break;
            case LAWFLAG_SPEECH:
               settinglist[VIEW_PATRIOTISM]++;
               settinglist[VIEW_INTELLIGENCE]++;
               protagonistlist[VIEW_FREESPEECH]++;
               break;
            case LAWFLAG_BROWNIES:
               genrelist[GENRE_NOIR]++;
               protagonistlist[VIEW_DRUGS]++;
               settinglist[VIEW_POLICEBEHAVIOR]++;
               break;
            case LAWFLAG_ESCAPED:
               genrelist[GENRE_NOIR]++;
               protagonistlist[VIEW_PRISONS]++;
               break;
            case LAWFLAG_HELPESCAPE:
               genrelist[GENRE_NOIR]++;
               settinglist[VIEW_PRISONS]++;
               break;
            case LAWFLAG_JURY:
               break; //All relevant views already handled!
            case LAWFLAG_RACKETEERING:
               genrelist[GENRE_NOIR]++;
               break;
            case LAWFLAG_EXTORTION:
               genrelist[GENRE_NOIR]++;
               break;
            case LAWFLAG_ARMEDASSAULT:
               genrelist[GENRE_NOIR]++;
               protagonistlist[VIEW_GUNCONTROL]++;
               break;
            case LAWFLAG_ASSAULT:
               genrelist[GENRE_NOIR]++;
               break;
            case LAWFLAG_CARTHEFT:
               genrelist[GENRE_NOIR]++;
               break;
            case LAWFLAG_CCFRAUD:
               genrelist[GENRE_SPY]++;
               break;
            case LAWFLAG_THEFT:
               genrelist[GENRE_NOIR]++;
               settinglist[VIEW_TAXES]++;
               break;
            case LAWFLAG_PROSTITUTION:
               genrelist[GENRE_NOIR]++;
               genrelist[GENRE_PORNOGRAPHY]++;
               protagonistlist[VIEW_SEXUALFREEDOM]++;
               settinglist[VIEW_WOMEN]++;
               break;
            case LAWFLAG_ADULTERY:
               genrelist[GENRE_PORNOGRAPHY]++;
               genrelist[GENRE_ROMANCE]++;
               protagonistlist[VIEW_SEXUALFREEDOM]++;
               settinglist[VIEW_WOMEN]++;
               break;
            case LAWFLAG_HOMOSEXUALITY:
               genrelist[GENRE_PORNOGRAPHY]++;
               genrelist[GENRE_ROMANCE]++;
               protagonistlist[VIEW_GAY]++;
               break;
            case LAWFLAG_HIREILLEGAL:
               genrelist[GENRE_NOIR]++;
               settinglist[VIEW_IMMIGRATION]++;
               break;
            case LAWFLAG_COMMERCE:
               genrelist[GENRE_SCIFI]++;
               genrelist[GENRE_SPY]++;
               break;
            case LAWFLAG_INFORMATION:
               genrelist[GENRE_SCIFI]++;
               genrelist[GENRE_SPY]++;
               break;
            case LAWFLAG_BURIAL:
               genrelist[GENRE_NOIR]++;
               genrelist[GENRE_MYSTERY]++;
               break;
            case LAWFLAG_BREAKING:
               settinglist[VIEW_TAXES]++;
               break;
            case LAWFLAG_VANDALISM:
               genrelist[GENRE_NOIR]++;
               break;
            case LAWFLAG_RESIST:
               settinglist[VIEW_POLICEBEHAVIOR]++;
               break;
            case LAWFLAG_DISTURBANCE: break;
            case LAWFLAG_PUBLICNUDITY:
               genrelist[GENRE_PORNOGRAPHY]++;
               protagonistlist[VIEW_SEXUALFREEDOM]++;
               break;
            case LAWFLAG_ATHLETICS:
               genrelist[GENRE_PORNOGRAPHY]++;
               protagonistlist[VIEW_ATHLETICS]++;
               break;
            case LAWFLAG_LOITERING:
               break;
            default: break;
         }
         
         
         for (j = 0; j < GENRENUM; j++)
         {
            if (genrelist[j])
            {
               for (k = 0; k < VIEWNUM; k++)
               {
                  if (protagonistlist[k])
                  {
                     for (l = 0; l < VIEWNUM; l++)
                     {
                        if (settinglist[l])
                        {
                           CheckMovieInspiration(seriousness / 5, j, k, l, alignment, INSPIRATION_TRIAL, i, 1);
                        }
                     }
                  }
               }
            }
         }
      }
   }
}


/* Checks to determine if a movie is inspired, adding one if one is */
int CheckMovieInspiration(int percentilechance, int genre, int protagonistview, int settingview, int alignment, int inspirationtype, int inspirer, char canseethings)
{
   static int movies_created = -1;
   int p = 0, i = 0, s = 0, b = 0;
   int moviereciprocal = 0;
   Movie *NewMovie = 0;
   
   if (preventnewmovies)
      return -1;
   
   if (moviefrequency == MOVIENUMBER_FREQUENT)
      moviereciprocal = 1;
   else if (moviefrequency == MOVIENUMBER_COMMON)
      moviereciprocal = 2;
   else if (moviefrequency == MOVIENUMBER_UNCOMMON)
      moviereciprocal = 4;
   else if (moviefrequency == MOVIENUMBER_RARE)
      moviereciprocal = 8;
   else if (moviefrequency == MOVIENUMBER_EXOTIC)
      moviereciprocal = 16;
   else
      return -1;
   
   if (LCSrandom(100 * moviereciprocal) >= percentilechance)
      return -1; //To be used later to identify LCS members associated with the movie
   else
      NewMovie = new Movie;
   
   //Indexing
   if (movies_created < 0)
   {
      movies_created = 0;
      for (i = 0; i < films.size(); i++)
      {
         if (films[i]->identifier >= movies_created)
            movies_created = films[i]->identifier + 1;
      }
   }
   
   //Housecleaning
   bzero(NewMovie, sizeof(Movie));
   
   NewMovie->releasestage = MOVIERELEASE_INSPIRED;
   NewMovie->genre = genre;
   NewMovie->protagonistview = protagonistview;
   NewMovie->antagonistview = settingview;
   
   if (genre < 0)
      NewMovie->genre = LCSrandom(GENRENUM);
   if (protagonistview < 0)
      NewMovie->protagonistview = random_movie_view_by_genre(NewMovie->genre);
   if (settingview < 0)
      NewMovie->antagonistview = random_movie_view_by_genre(NewMovie->genre);
   
   
   NewMovie->initialpublicopinion = MIN(publicmood(LAW_MOOD), publicmood(LAW_STALIN));
   NewMovie->inspirationalignment = alignment;
   NewMovie->liberalscriptediting = 0;
   
   NewMovie->directorid = -1;
   NewMovie->leadid = -1;
   NewMovie->budget = 100 * (1 + LCSrandom(200) + abs(2 * percentilechance) + (20 * abs(NewMovie->inspirationalignment)));
   if (inspirationtype == INSPIRATION_SEQUEL)
      NewMovie->budget += 100 * abs(2 * percentilechance); //Successful movies more likely to be successful sequels!
   else if (inspirationtype == INSPIRATION_COPYCAT)
      NewMovie->budget /= 2; //Copycat movies are B-movies!
   
   move(12, 0);
   gamelog.newline();
   
   switch (NewMovie->genre)
   {
      case GENRE_ACTION: addstr("An action movie has been inspired. ", gamelog); break;
      case GENRE_ADVENTURE: addstr("An adventure movie has been inspired. ", gamelog); break;
      case GENRE_COMEDY: addstr("A comedy movie has been inspired. ", gamelog); break;
      case GENRE_DISASTER: addstr("A disaster movie has been inspired. ", gamelog); break;
      case GENRE_DRAMA: addstr("A dramatic movie has been inspired. ", gamelog); break;
      case GENRE_FANTASY: addstr("A fantasy movie has been inspired. ", gamelog); break;
      case GENRE_HORROR: addstr("A horror movie has been inspired. ", gamelog); break;
      case GENRE_MARTIALARTS: addstr("A martial arts flick has been inspired. ", gamelog); break;
      case GENRE_MONSTER: addstr("A monster movie has been inspired. ", gamelog); break;
      case GENRE_MYSTERY: addstr("A mystery has been inspired. ", gamelog); break;
      case GENRE_NOIR: addstr("A film noir has been inspired. ", gamelog); break;
      case GENRE_PORNOGRAPHY: addstr("A pornographic movie has been inspired. ", gamelog); break;
      case GENRE_ROMANCE: addstr("A romantic movie has been inspired. ", gamelog); break;
      case GENRE_SCIFI: addstr("A science fiction movie has been inspired. ", gamelog); break;
      case GENRE_SPACEOPERA: addstr("A space opera has been inspired. ", gamelog); break;
      case GENRE_SPY: addstr("A spy thriller has been inspired. ", gamelog); break;
      case GENRE_SUPERHERO: addstr("A superhero movie has been inspired. ", gamelog); break;
      case GENRE_WAR: addstr("A war movie has been inspired. ", gamelog); break;
      case GENRE_WESTERN: addstr("A western has been inspired. ", gamelog); break;
      default:
         addstr("Movie genre ");
         addstr(NewMovie->genre);
         addstr(" bad!");
         getch();
         exit(1);
   }
    addstr("(index ");
    addstr(films.size());
    addstr(") ");
   
   switch (NewMovie->inspirationalignment)
   {
      case ALIGN_ELITELIBERAL:
           set_color(COLOR_GREEN,COLOR_BLACK,1);
           addstr("The producer is a worthy Elite Liberal so rare in the film industry. ", gamelog);
           break;
      case ALIGN_LIBERAL:
           set_color(COLOR_BLUE,COLOR_BLACK,1);
           addstr("The producer is decidedly Liberal, but could be more progressive. ", gamelog);
           break;
      case ALIGN_MODERATE:
           set_color(COLOR_WHITE,COLOR_BLACK,1);
           addstr("The producer in undecided on the political spectrum. ", gamelog);
           break;
      case ALIGN_CONSERVATIVE:
           set_color(COLOR_YELLOW,COLOR_BLACK,1);
           addstr("The producer is a misguided Conservative, but is not quite evil. ", gamelog);
           break;
      case ALIGN_ARCHCONSERVATIVE:
           set_color(COLOR_MAGENTA,COLOR_BLACK,1);
           addstr("The producer worships Ronald Reagan like a god. ", gamelog);
           break;
      case ALIGN_STALINIST:
           set_color(COLOR_RED,COLOR_BLACK,1);
           addstr("The producer will surely make a movie worthy of Joseph Stalin! ", gamelog);
           break;
      default:
         addstr("CheckMovieInspiration: alignment ");
         addstr(genre);
         addstr(" not found!");
         break;
   }
    set_color(COLOR_WHITE,COLOR_BLACK,1);
   
   switch (NewMovie->protagonistview)
   {
      case VIEW_GAY: addstr("It will be about a gay person persecuted for xer orientation, ", gamelog); break;
      case VIEW_DEATHPENALTY: addstr("It will feature a person wrongly condemned to death, ", gamelog); break;
      case VIEW_TAXES: addstr("The protagonist will be victimized by a regressive tax structure, ", gamelog); break;
      case VIEW_NUCLEARPOWER: addstr("The plot is about a scientist who works on nuclear energy, ", gamelog); break;
      case VIEW_ANIMALRESEARCH: addstr("One of the villains will conduct unethical research on animals, ", gamelog); break;
      case VIEW_FOOD: addstr("It will be about a farmer forced to grow exploitative food products, ", gamelog); break;
      case VIEW_POLICEBEHAVIOR: addstr("The protagonist will be recruited into a major police force, ", gamelog); break;
      case VIEW_TORTURE: addstr("It's about an agent who gets creative extracting information from prisoners, ", gamelog); break;
      case VIEW_INTELLIGENCE: addstr("It's about a secret agent who has to spy on xer own people, ", gamelog); break;
      case VIEW_FREESPEECH: addstr("It will be about about a writer convicted of publishing inflamatory ideas, ", gamelog); break;
      case VIEW_PATRIOTISM: addstr("The protagonist will have to choose between loyalty to government and loyalty to nation, ", gamelog); break;
      case VIEW_GENETICS: addstr("The hero's story focuses on the dangers of genetic modification, ", gamelog); break;
      case VIEW_JUSTICES: addstr("It's about a judge who wrongfully convicted an innocent, ", gamelog); break;
      case VIEW_GUNCONTROL: addstr("It features a dealer who sells guns to potential criminals, ", gamelog); break;
      case VIEW_SWEATSHOPS: addstr("The protagonist's labor is exploited by xer employer, ", gamelog); break;
      case VIEW_POLLUTION: addstr("One aspect of the villain's plot is that it will destroy the hero's hometown with pollution, ", gamelog); break;
      case VIEW_CORPORATECULTURE: addstr("A major character will try to climb the corporate ladder, ", gamelog); break;
      case VIEW_CEOSALARY: addstr("The wealthy CEO of a large corporation will be a major character, ", gamelog); break;
      case VIEW_WOMEN: addstr("It will be about a woman in a male-dominated environment, ", gamelog); break;
      case VIEW_SEXUALFREEDOM: addstr("It will be about a woman pressured to marry against her will, ", gamelog); break;
      case VIEW_ATHLETICS: addstr("One of the heroes will be an athlete trying to promote awareness through xer sports persona, ", gamelog); break;
      case VIEW_CIVILRIGHTS: addstr("It will be about a family suffering from racial discrimination, ", gamelog); break;
      case VIEW_DRUGS: addstr("A major character will be featured using recreational drugs, ", gamelog); break;
      case VIEW_IMMIGRATION: addstr("The hero will be a recent immigrant from a foriegn country, ", gamelog); break;
      case VIEW_MILITARY: addstr("It will be about a soldier in a preemptive invasion, ", gamelog); break;
      case VIEW_UNITEDNATIONS: addstr("It will be about a soldier on a peacekeeping mission, ", gamelog); break;
      case VIEW_PRISONS: addstr("It will start with a riot in a prison, ", gamelog); break;
      case VIEW_ELECTIONS: addstr("The villain is a politician trying to fix xer re-election, ", gamelog); break;
      case VIEW_BIODIVERSITY: addstr("The hero will be fighting to save endangered species, ", gamelog); break;
      case VIEW_RELIGION: addstr("The hero will be under threat for xer religious beliefs, ", gamelog); break;
      case VIEW_AMERINDIANS: addstr("One of the heroes will be hated for xer Native American heritage, ", gamelog); break;
      case VIEW_SUPERHUMANS: addstr("The villain will be a threat to society with xer superhuman powers, ", gamelog); break;
      case VIEW_AMRADIO: addstr("It will be about a radio personality who distorts news broadcasts, ", gamelog); break;
      case VIEW_CABLENEWS: addstr("It will be about a news editor who advocates wrongful Conservative thought ", gamelog); break;
      case VIEW_LIBERALCRIMESQUAD: addstr("One of the main characters is a liberal terrorist, ", gamelog); break;
      case VIEW_LIBERALCRIMESQUADPOS: addstr("One of the main characters is a liberal freedom fighter, ", gamelog); break;
      case VIEW_TERRAVITAE: addstr("The producer remarked that one of the characters is inspired by Vivian Pines, ", gamelog); break;
      case VIEW_CONSERVATIVECRIMESQUAD: addstr("One of the main characters is a conservative terrorist, ", gamelog); break;
      default: fprintf(stderr, "CheckMovieInspiration: protagonist view %d not found\n", NewMovie->protagonistview); break;
   }
   
   switch (NewMovie->antagonistview)
   {
      case VIEW_GAY: addstr("while persons of non-standard sexual preference are routinely persecuted.", gamelog); break;
      case VIEW_DEATHPENALTY: addstr("while one of the characters' friends awaits execution in prison.", gamelog); break;
      case VIEW_TAXES: addstr("while working-class people are driven out of hearth and home by oppressive taxes.", gamelog); break;
      case VIEW_NUCLEARPOWER: addstr("while lingering radioactivity causes health problems for many of the characters.", gamelog); break;
      case VIEW_ANIMALRESEARCH: addstr("with a large part of the film set in an animal research facility.", gamelog); break;
      case VIEW_FOOD: addstr("while all of the food available is horribly exploitative.", gamelog); break;
      case VIEW_POLICEBEHAVIOR: addstr("with rampant brutality by law enforcement serving as a major theme.", gamelog); break;
      case VIEW_TORTURE: addstr("while another character suffers the aftereffects of being tortured.", gamelog); break;
      case VIEW_INTELLIGENCE: addstr("with a constant presence of government spying throughout.", gamelog); break;
      case VIEW_FREESPEECH: addstr("and the movie pulls the stops loose at criticizing government and the media.", gamelog); break;
      case VIEW_PATRIOTISM: addstr("with nationalistic expansion being a recurring theme in the film.", gamelog); break;
      case VIEW_GENETICS: addstr("while much of the food in the movie is specially bred or genetically modified.", gamelog); break;
      case VIEW_JUSTICES: addstr("while corruption in the legal system surfaces at many points in the movie.", gamelog); break;
      case VIEW_GUNCONTROL: addstr("with nearly everyone in the film armed with insanely dangerous weapons.", gamelog); break;
      case VIEW_SWEATSHOPS: addstr("while labor riots rage constantly in the background.", gamelog); break;
      case VIEW_POLLUTION: addstr("with the whole setting overshadowed by a pall of pollution.", gamelog); break;
      case VIEW_CORPORATECULTURE: addstr("while being bombarded with corporate lies.", gamelog); break;
      case VIEW_CEOSALARY: addstr("with an obvious class structure dividing the rich from the poor.", gamelog); break;
      case VIEW_WOMEN: addstr("while society relegates women to domestic and reproductive roles.", gamelog); break;
      case VIEW_SEXUALFREEDOM: addstr("while freedom of reproductive choice is stifled by the villains.", gamelog); break;
      case VIEW_ATHLETICS: addstr("all the while female athletes are forced out of their sport to preserve modesty.", gamelog); break;
      case VIEW_CIVILRIGHTS: addstr("with racial discrimination a defining characteristic of the film's villains.", gamelog); break;
      case VIEW_DRUGS: addstr("with a massive war on drugs being fought in the background.", gamelog); break;
      case VIEW_IMMIGRATION: addstr("while foriegners are consistently mistreated by the villains.", gamelog); break;
      case VIEW_MILITARY: addstr("set in the midst of a major, uncessary, war.", gamelog); break;
      case VIEW_UNITEDNATIONS: addstr("with a dictator who commits crimes against humanity as one of the villains.", gamelog); break;
      case VIEW_PRISONS: addstr("with prison-based gangs acting as footsoldiers for the villains.", gamelog); break;
      case VIEW_ELECTIONS: addstr("with constant political and electoral corruption in the background.", gamelog); break;
      case VIEW_BIODIVERSITY: addstr("with the rape of nature by humanity evident in almost every scene.", gamelog); break;
      case VIEW_RELIGION: addstr("and in which religious dissidents are burned alive for their beliefs.", gamelog); break;
      case VIEW_AMERINDIANS: addstr("and with Native American secondary characters being brutally mistreated.", gamelog); break;
      case VIEW_SUPERHUMANS: addstr("while the government passes more and more legislation limiting the rights of superhumans.", gamelog); break;
      case VIEW_AMRADIO: addstr("with major events in the story presented in the form of radio broadcasts and newspaper articles.", gamelog); break;
      case VIEW_CABLENEWS: addstr("with major events in the story presented in the form of television talkshows and newspaper articles.", gamelog); break;
      case VIEW_LIBERALCRIMESQUAD: addstr("with attacks by liberal terrorists responsible for some of the characters' motives.", gamelog); break;
      case VIEW_LIBERALCRIMESQUADPOS: addstr("while the movie debates the merits of being politically active.", gamelog); break;
      case VIEW_TERRAVITAE: addstr("with an organization clearly inspired by Terra Vitae providing support for the heroes.", gamelog); break;
      case VIEW_CONSERVATIVECRIMESQUAD: addstr("with attacks by conservative terrorists responsible for some of the characters' motives.", gamelog); break;
      default: fprintf(stderr, "CheckMovieInspiration: setting view %d not found\n", NewMovie->antagonistview); break;
   }
   
   switch (inspirationtype)
   {
      case INSPIRATION_TSHIRTSALES:
      case INSPIRATION_ARTSALES:
      case INSPIRATION_MUSICSALES:
      case INSPIRATION_TROUBLEFIGHT:
      case INSPIRATION_SLEEPERADVOCACY:
         for (p = 0; p < pool.size(); p++)
         {
            if (pool[p]->id == inspirer)
            {
               addstr(" This movie was inspired by ", gamelog);
               addstr(pool[p]->name, gamelog);
               addstr("'s activism.", gamelog);
               break;
            }
         }
         break;
      case INSPIRATION_REGULARLOVE:
         for (p = 0; p < pool.size(); p++)
         {
            if (pool[p]->id == inspirer)
            {
               addstr(" This movie was inspired by ", gamelog);
               addstr(pool[p]->name, gamelog);
               addstr("'s active sex life.", gamelog);
               break;
            }
         }
         break;
      case INSPIRATION_MONTHLY:
         if (inspirer == VIEW_AMRADIO)
            addstr(" This movie was inspired through AM Radio propaganda.", gamelog);
         else if (inspirer == VIEW_CABLENEWS)
            addstr(" This movie was inspired through Cable News lies.", gamelog);
         else if (inspirer == VIEW_STALIN)
            addstr(" This movie was inspired through the secret machinations of Stalinist conspirators.", gamelog);
         else if (inspirer == VIEW_TERRAVITAE)
            addstr(" This movie was inspired by Terra Vitae's seduction-infiltration of the movie industry.", gamelog);
         else if (inspirer == VIEW_CONSERVATIVECRIMESQUAD)
            addstr(" This movie was inspired by the New Earth Conspiracy's clandestine activities.", gamelog);
         else
         {
            addstr(" This movie is inspired by Software Bugs Unanimous.", gamelog);
            addstr(" incidntally the number is ");
            addstr(inspirer);
         }
         break;
      case INSPIRATION_SEQUEL: addstr(" This movie will be a sequel to a previous hit.", gamelog); break;
      case INSPIRATION_COPYCAT: addstr(" This movie is another producer's attempt to cash in on the success of a classic.", gamelog);
         break;
      case INSPIRATION_CONCEPTION:
         for (b = 0; b < pool.size(); b++)
         {
            if (pool[b]->id == children[inspirer]->bearer)
               break;
         }
         for (s = 0; s < pool.size(); s++)
         {
            if (pool[s]->id == children[inspirer]->sire)
               break;
         }
         addstr(" This movie was inspired by ", gamelog);
         addstr(pool[s]->name, gamelog);
         addstr(" impregnating ", gamelog);
         addstr(pool[b]->name, gamelog);
         addstr(".", gamelog);
         break;
      case INSPIRATION_SUPERVILLAINDEFEAT: addstr(" This movie is inspired by the LCS defeating a nefarious supervillain!", gamelog);
      default:
         break;
   }
   
   addstr(" Note: this is movie ", gamelog);
   addstr(movies_created, gamelog);
   addstr(" to have been inspired. ", gamelog);
   gamelog.newline();
   
   switch (inspirationtype)
   {
      case INSPIRATION_TSHIRTSALES: sprintf(NewMovie->Origin_Description, "%s's t-shirt sales.", pool[p]->name); break;
      case INSPIRATION_ARTSALES: sprintf(NewMovie->Origin_Description, "%s's art sales.", pool[p]->name); break;
      case INSPIRATION_MUSICSALES: sprintf(NewMovie->Origin_Description, "%s's music sales.", pool[p]->name); break;
      case INSPIRATION_BOOKSALES: sprintf(NewMovie->Origin_Description, "%s's book sales.", pool[p]->name); break;
      case INSPIRATION_HACKING: strcpy(NewMovie->Origin_Description, "your Liberal hacking."); break;
      case INSPIRATION_GRAFFITI: strcpy(NewMovie->Origin_Description, "your Liberal graffiti."); break;
      case INSPIRATION_TROUBLE: strcpy(NewMovie->Origin_Description, "your Liberal disobedience."); break;
      case INSPIRATION_TROUBLEFIGHT: sprintf(NewMovie->Origin_Description, "a fight in turn caused by %s causing trouble.", pool[p]->name); break;
      case INSPIRATION_ATHLETICS: strcpy(NewMovie->Origin_Description, "your Liberal athletic activities."); break;
      case INSPIRATION_SECRETMISSION: strcpy(NewMovie->Origin_Description, "a Terra Vitae secret mission."); break;
      case INSPIRATION_DATING: strcpy(NewMovie->Origin_Description, "your Liberal love-recruitment."); break;
      case INSPIRATION_SIEGE: strcpy(NewMovie->Origin_Description, "a siege to a Liberal safehouse."); break;
      case INSPIRATION_NATUREDESTRUCTION: strcpy(NewMovie->Origin_Description, "the rape of nature by Conservatives."); break;
      case INSPIRATION_TRIAL: sprintf(NewMovie->Origin_Description, "one of your Liberal court cases about %s.", getlawflag(inspirer).c_str()); break;
      case INSPIRATION_EXECUTION: strcpy(NewMovie->Origin_Description, "one of your Liberals being put to death by the system!"); break;
      case INSPIRATION_PRISON: strcpy(NewMovie->Origin_Description, "an event in prison involving one of your liberals."); break;
      case INSPIRATION_NEWS: strcpy(NewMovie->Origin_Description, "a news story."); break;
      case INSPIRATION_MONTHLY:
         if (inspirer == VIEW_AMRADIO)
            strcpy(NewMovie->Origin_Description, "AM Radio propaganda.");
         else if (inspirer == VIEW_CABLENEWS)
            strcpy(NewMovie->Origin_Description, "fake Cable News.");
         else if (inspirer == VIEW_STALIN)
            strcpy(NewMovie->Origin_Description, "secret machinations of Stalinist conspirators.");
         else if (inspirer == VIEW_TERRAVITAE)
            strcpy(NewMovie->Origin_Description, "Terra Vitae's seduction-infiltration of the movie industry.");
         else if (inspirer == VIEW_CONSERVATIVECRIMESQUAD)
            addstr(" This movie was inspired by the New Earth Conspiracy's clandestine activities.", gamelog);
         else
            strcpy(NewMovie->Origin_Description, "Software Bugs Unanimous.");
         break;
      case INSPIRATION_SLEEPERADVOCACY: strcpy(NewMovie->Origin_Description, "%s's sleeper advocacy."); break;
      case INSPIRATION_EVILPLAN: strcpy(NewMovie->Origin_Description, "a supervillain pulling off an Evil Plan!"); break;
      case INSPIRATION_MAJORNEWS: strcpy(NewMovie->Origin_Description, "a major news event."); break;
      case INSPIRATION_BEGINNING: strcpy(NewMovie->Origin_Description, "the LCS founder's tragic childhood."); break;
      case INSPIRATION_SEQUEL: sprintf(NewMovie->Origin_Description, "a previous hit by the same studio, to which this is a sequel."); break;
      case INSPIRATION_COPYCAT: sprintf(NewMovie->Origin_Description, "a previous hit by a different studio, of which this is a blatant attempt to copy its success."); break;
      case INSPIRATION_REGULARLOVE: sprintf(NewMovie->Origin_Description, "%s' active sex life.", pool[p]->name); break;
      case INSPIRATION_CONCEPTION: sprintf(NewMovie->Origin_Description, "%s impregnating %s.", pool[s]->name, pool[b]->name); break;
      case INSPIRATION_SUPERVILLAINDEFEAT: sprintf(NewMovie->Origin_Description, "a supervillain being vanquished."); break;
      default: strcpy(NewMovie->Origin_Description, " This movie's inspiration type is buggy!"); break;
   }
   addstr("The principal inspiration is ");
   addstr(NewMovie->Origin_Description, gamelog);
   
   if (NewMovie->budget < 8000)
      addstr(" The studio backing this movie is a B-movie studio and will probably make a lousy movie.", gamelog);
   else if (NewMovie->budget < 16000)
      addstr(" The studio backing the producer is a major studio, but the funding they're giving it looks like they don't intend for the film to be more than a seasonal blockbuster.", gamelog);
   else if (NewMovie->budget < 32000)
      addstr(" This is one of the more anticipated movies of the year. A lot of money is going into it.", gamelog);
   else if (NewMovie->budget < 64000)
      addstr(" This is a highly anticipated film. The studio is sparing no expense.", gamelog);
   else
      addstr(" The financial excesses of the movie industry are nowhere more apparent than in the making of this film!", gamelog);
   
   if (canseethings)
      getch();
       
   //So that movies don't interfere with each-other on screen.
   erase();
   
   NewMovie->identifier = movies_created;
   films.push_back(NewMovie);
   movies_created++;
   return NewMovie->identifier;
}

/* Describes a character and prints to screen and gamelog.txt (does not include getch(), so will be invisible if canseethings is false). Also sets alignment if need be */
void describe_movie_character_role(Moviecharacter *LocalCharacter, int maxgood, int maxevil, int ishenchmannotprotagonist)
{
   int changealignment = 0;
   
   if (LocalCharacter->preferredrole == CHARACTERROLE_PROTAGONIST_HENCHMAN)
   {
      if (ishenchmannotprotagonist)
      {
         if (LocalCharacter->alignment >= CHARACTERALIGN_ANTIVILLAIN)
            addstr("The villain's henchman is ", gamelog);
         else
            addstr("The antagonist's henchman is ", gamelog);
         addstr(LocalCharacter->Name, gamelog);
         addstr(". ", gamelog);
      }
      else
      {
         if (LocalCharacter->alignment <= CHARACTERALIGN_ANTIHERO)
         {
            addstr("The ", gamelog);
            if (LocalCharacter->alignment == CHARACTERALIGN_ANTIHERO)
               addstr("anti", gamelog);
            addstr("hero", gamelog);
            if (LocalCharacter->gender == GENDER_FEMALE)
               addstr("ine", gamelog);
            addstr(" is ", gamelog);
            addstr(LocalCharacter->Name, gamelog);
            addstr(". ", gamelog);
         }
         else
         {
            if (LocalCharacter->alignment == CHARACTERALIGN_ANTIVILLAIN)
               addstr("The antivillainous protagonist is ", gamelog);
            else
               addstr("The villainous protagonist is ", gamelog);
            addstr(LocalCharacter->Name, gamelog);
            addstr(". ", gamelog);
         }
      }
   }
   else if (LocalCharacter->preferredrole == CHARACTERROLE_MAJORANTAGONIST)
   {
      if (LocalCharacter->alignment == CHARACTERALIGN_ANTIVILLAIN)
         addstr("The antivillain is ", gamelog);
      else if (LocalCharacter->alignment == CHARACTERALIGN_VILLAIN)
         addstr("The villain is ", gamelog);
      else if (LocalCharacter->alignment == CHARACTERALIGN_ANTIHERO)
         addstr("The sympathetic antagonist is ", gamelog);
      else
         addstr("The heroic antagonist is ", gamelog);
      addstr(LocalCharacter->Name, gamelog);
      addstr(". ", gamelog);
   }
   else if (LocalCharacter->preferredrole == CHARACTERROLE_SIDEKICK)
   {
      addstr("The protagonist's sidekick is ", gamelog);
      addstr(LocalCharacter->Name, gamelog);
      addstr(". ", gamelog);
   }
   else if (LocalCharacter->preferredrole == CHARACTERROLE_LOVEINTEREST)
   {
      addstr("BUG! a love interest is being described as a primary character (i.e. hero, villain, sidekick, henchman)! ");
      addstr("Note: the character's name is ");
      addstr(LocalCharacter->Name);
      getch();
   }
}

/* Loops through available characters to find one of appropriate genre, view, role, and alignment, and creates one if none are found, and returns the character in question */
int Find_Movie_Character(int genre, int view, int role, int maxhero, int maxvillain)
{
   int c = 0, herofemalechance = 50, villainfemalechance = 50, malebiased = -1, femalebiased = -2, myfemalechance = 50;
   Moviecharacter *LocalCharacter = 0;
   
   //Step one: is there a character available already?
   for (c = 0; c < len(movieactors); c++)
   {
      if ((movieactors[c]->alignment <= maxvillain) && (movieactors[c]->alignment >= maxhero))
      {
         if (movieactors[c]->issue == view)
         {
            if (movieactors[c]->alive)
            {
               if (movieactors[c]->preferredrole == role)
               {
                  if (movieactors[c]->genre == genre)
                  {
                     if (LCSrandom(2))
                        return c;
                  }
               }
            }
         }
      }
   }
   
   //We did not find a character; we must create one.
   LocalCharacter = new Moviecharacter;
   switch (view)
   {
      case VIEW_GENETICS:
         herofemalechance = 50;
         villainfemalechance = 50;
         break;
      case VIEW_GAY:
      case VIEW_FREESPEECH:
      case VIEW_JUSTICES:
      case VIEW_SWEATSHOPS:
      case VIEW_POLLUTION:
      case VIEW_CEOSALARY:
      case VIEW_CIVILRIGHTS:
      case VIEW_IMMIGRATION:
      case VIEW_ELECTIONS:
      case VIEW_AMERINDIANS:
      case VIEW_AMRADIO:
      case VIEW_LIBERALCRIMESQUAD:
      case VIEW_LIBERALCRIMESQUADPOS:
         herofemalechance = 50;
         villainfemalechance = malebiased;
         break;
      case VIEW_TAXES:
         herofemalechance = 50;
         villainfemalechance = femalebiased;
         break;
      case VIEW_DEATHPENALTY:
      case VIEW_NUCLEARPOWER:
      case VIEW_POLICEBEHAVIOR:
      case VIEW_TORTURE:
      case VIEW_INTELLIGENCE:
      case VIEW_PATRIOTISM:
      case VIEW_GUNCONTROL:
      case VIEW_DRUGS:
      case VIEW_MILITARY:
      case VIEW_UNITEDNATIONS:
      case VIEW_PRISONS:
      case VIEW_SUPERHUMANS:
      case VIEW_CONSERVATIVECRIMESQUAD:
         herofemalechance = malebiased;
         villainfemalechance = malebiased;
         break;
      case VIEW_ANIMALRESEARCH:
      case VIEW_FOOD:
      case VIEW_CORPORATECULTURE:
      case VIEW_SEXUALFREEDOM:
      case VIEW_BIODIVERSITY:
      case VIEW_RELIGION:
      case VIEW_TERRAVITAE:
         herofemalechance = femalebiased;
         villainfemalechance = malebiased;
         break;
      case VIEW_CABLENEWS:
         herofemalechance = femalebiased;
         villainfemalechance = femalebiased;
         break;
      case VIEW_WOMEN:
         herofemalechance = 100;
         villainfemalechance = malebiased;
         break;
      case VIEW_ATHLETICS:
         herofemalechance = 100;
         villainfemalechance = 0;
         break;
      default: break;
   }
   
   //Alignment first
   LocalCharacter->alignment = maxhero + LCSrandom(1 + (maxvillain - maxhero));
   
   //Gender second
   if (LocalCharacter->alignment <= CHARACTERALIGN_ANTIHERO)
      myfemalechance = herofemalechance;
   else
      myfemalechance = villainfemalechance;
   
   if (myfemalechance == malebiased)
   {
      myfemalechance = attitude[VIEW_WOMEN] + 50 + (25 * law[LAW_WOMEN]); //Range of 0-200
      myfemalechance /= 4; //Forced to range of 0-50
   }
   else if (myfemalechance == femalebiased)
   {
      myfemalechance = 150 - (attitude[VIEW_WOMEN] + (25 * law[LAW_WOMEN])); //Range of 0-200
      myfemalechance = 50 + (myfemalechance / 4); //Forced to range of 50-100
   }
   if (LCSrandom(100) < myfemalechance)
      LocalCharacter->gender = GENDER_FEMALE;
   else
      LocalCharacter->gender = GENDER_MALE;
   
   //Name
   generate_name(LocalCharacter->Name, LocalCharacter->gender);
      
   //Other stuff that doesn't need to be calculated
   LocalCharacter->issue = view;
   LocalCharacter->alive = true;
   LocalCharacter->preferredrole = role;
   LocalCharacter->genre = genre;
   LocalCharacter->lover = -1;
   
   //Input into the vector and we're done!
   movieactors.push_back(LocalCharacter);
   return movieactors.size() - 1;
}


/*Selects a view for a creature */
int get_movie_view_for_creature(Creature &Subject)
{
   int useablelocation = -1;
   
   //First step: does the creature's type have an obvious associated view?
   switch (Subject.type)
   {
      case CREATURE_AMERINDIAN_CITIZEN:
      case CREATURE_AMERINDIAN_POLICE:
      case CREATURE_AMERINDIAN_SHAMAN:
         return VIEW_AMERINDIANS;
      case CREATURE_RADIOPERSONALITY:
         return VIEW_AMRADIO;
      case CREATURE_GUARDDOG:
         return VIEW_ANIMALRESEARCH;
      case CREATURE_FOOTBALLCOACH:
      case CREATURE_YOGAINSTRUCTOR:
      case CREATURE_MARTIALARTIST:
      case CREATURE_ATHLETE:
       case CREATURE_CHEERLEADER:
         return VIEW_ATHLETICS;
      case CREATURE_GRADUATESTUDENT:
         return VIEW_BIODIVERSITY;
      case CREATURE_NEWSANCHOR:
         return VIEW_CABLENEWS;
      case CREATURE_CORPORATE_CEO:
      case CREATURE_WORKER_SERVANT:
      case CREATURE_SOCIALITE:
       case CREATURE_WORKER_JANITOR:
       case CREATURE_MAFIA_YOYIMBO:
         return VIEW_CEOSALARY;
      case CREATURE_CORPORATE_MANAGER:
      case CREATURE_TELEMARKETER:
      case CREATURE_CARSALESMAN:
      case CREATURE_OFFICEWORKER:
         return VIEW_CORPORATECULTURE;
      case CREATURE_CCS_VIGILANTE:
      case CREATURE_CCS_ARCHCONSERVATIVE:
      case CREATURE_CCS_MOLOTOV:
      case CREATURE_CCS_SNIPER:
         return VIEW_CONSERVATIVECRIMESQUAD;
      case CREATURE_DEATHSQUAD:
         return VIEW_DEATHPENALTY;
      case CREATURE_GANGMEMBER:
      case CREATURE_CRACKHEAD:
         return VIEW_DRUGS;
      case CREATURE_POLITICIAN:
      case CREATURE_MAFIA_DON:
      case CREATURE_AGENCYASSASSIN:
         return VIEW_ELECTIONS;
      case CREATURE_FIREFIGHTER:
      case CREATURE_COLLEGESTUDENT:
      case CREATURE_MUSICIAN:
      case CREATURE_CRITIC_ART:
      case CREATURE_CRITIC_MUSIC:
       case CREATURE_TEACHER:
      case CREATURE_PAINTER:
      case CREATURE_SCULPTOR:
      case CREATURE_AUTHOR:
      case CREATURE_JOURNALIST:
      case CREATURE_PHOTOGRAPHER:
      case CREATURE_CAMERAMAN:
      case CREATURE_ACTOR:
      case CREATURE_DIRECTOR:
         return VIEW_FREESPEECH;
      case CREATURE_FASTFOODWORKER:
      case CREATURE_BAKER:
      case CREATURE_BARISTA:
      case CREATURE_BARTENDER:
      case CREATURE_CHEF:
      case CREATURE_HICK:
         return VIEW_FOOD;
      case CREATURE_GENETIC:
      case CREATURE_DOCTOR:
      case CREATURE_NURSE:
         return VIEW_GENETICS;
      case CREATURE_BOUNCER:
      case CREATURE_SECURITYGUARD:
      case CREATURE_MERC:
      case CREATURE_MAFIA_GOON:
      case CREATURE_MAFIA_HITMAN:
      case CREATURE_MURDERER:
         return VIEW_GUNCONTROL;
      case CREATURE_AGENT:
       case CREATURE_PROGRAMMER:
      case CREATURE_SECRET_SERVICE:
         return VIEW_INTELLIGENCE;
      case CREATURE_JUDGE_LIBERAL:
      case CREATURE_JUDGE_CONSERVATIVE:
      case CREATURE_JUROR:
      case CREATURE_LAWYER:
         return VIEW_JUSTICES;
      case CREATURE_POLITICALACTIVIST:
         return VIEW_LIBERALCRIMESQUAD;
      case CREATURE_HIPPIE:
         return VIEW_LIBERALCRIMESQUADPOS;
      case CREATURE_TANK:
      case CREATURE_SOLDIER:
      case CREATURE_MILITARYPOLICE:
      case CREATURE_SEAL:
      case CREATURE_POWERSOLDIER:
         return VIEW_MILITARY;
      case CREATURE_VETERAN:
      case CREATURE_HARDENED_VETERAN:
      case CREATURE_MILITARYOFFICER:
         return VIEW_UNITEDNATIONS;
      case CREATURE_COP:
      case CREATURE_SWAT:
      case CREATURE_GANGUNIT:
         return VIEW_POLICEBEHAVIOR;
      case CREATURE_BIKER:
      case CREATURE_TRUCKER:
      case CREATURE_TAXIDRIVER:
         return VIEW_POLLUTION;
      case CREATURE_EDUCATOR:
      case CREATURE_PRISONER:
      case CREATURE_PRISONGUARD:
      case CREATURE_PSYCHOLOGIST:
         return VIEW_PRISONS;
      case CREATURE_PRIEST:
      case CREATURE_AMATEURMAGICIAN:
      case CREATURE_NUN:
         return VIEW_RELIGION;
      case CREATURE_PROSTITUTE:
      case CREATURE_DANCER:
      case CREATURE_HAIRSTYLIST:
      case CREATURE_FASHIONDESIGNER:
      case CREATURE_BESTMAN:
      case CREATURE_BRIDE:
      case CREATURE_GROOM:
      case CREATURE_MAFIA_LADY:
      case CREATURE_MAIDOFHONOR:
         return VIEW_SEXUALFREEDOM;
      case CREATURE_SUPERHERO:
      case CREATURE_SUPERCRIMINAL:
      case CREATURE_SUPERMINION:
      case CREATURE_SUPERVILLAIN:
         return VIEW_SUPERHUMANS;
      case CREATURE_WORKER_SWEATSHOP:
      case CREATURE_WORKER_FACTORY_NONUNION:
      case CREATURE_WORKER_FACTORY_CHILD:
      case CREATURE_WORKER_FACTORY_UNION:
      case CREATURE_CONSTRUCTIONWORKER:
         return VIEW_SWEATSHOPS;
      case CREATURE_LANDLORD:
      case CREATURE_RETIREE:
      case CREATURE_BANK_TELLER:
      case CREATURE_BANK_MANAGER:
         return VIEW_TAXES;
      case CREATURE_TERRAVITAE_AGENT:
      case CREATURE_TERRAVITAE_LEADER:
      case CREATURE_TERRAVITAE_SPOUSE:
      case CREATURE_TERRAVITAE_STUDENT:
         return VIEW_TERRAVITAE;
      case CREATURE_SCIENTIST_LABTECH:
      case CREATURE_SCIENTIST_EMINENT:
         if (Subject.location == SITE_BUSINESS_TERRAVITAE)
            return VIEW_BIODIVERSITY;
         if (Subject.location == SITE_LABORATORY_COSMETICS)
            return VIEW_ANIMALRESEARCH;
         else if (Subject.location == SITE_LABORATORY_GENETIC)
            return VIEW_GENETICS;
         else if (Subject.location == SITE_INDUSTRY_NUCLEAR)
            return VIEW_NUCLEARPOWER;
         else if (Subject.location == SITE_OUTDOOR_WILDERNESS)
            return VIEW_BIODIVERSITY;
         else
            break;
      case CREATURE_MUTANT:
         if (law[LAW_POLLUTION] < law[LAW_NUCLEARPOWER])
            return VIEW_POLLUTION;
         else
            return VIEW_NUCLEARPOWER;
      case CREATURE_WORKER_SECRETARY:
      case CREATURE_TEENAGER:
      case CREATURE_SEWERWORKER:
      case CREATURE_MATHEMATICIAN:
      case CREATURE_HSDROPOUT:
      case CREATURE_BUM:
      case CREATURE_ENGINEER:
      case CREATURE_MAILMAN:
      case CREATURE_GARBAGEMAN:
      case CREATURE_PLUMBER:
      case CREATURE_CLERK:
      case CREATURE_THIEF:
      case CREATURE_LOCKSMITH:
         break;
      default:
         addstr("get_movie_view_for_creature: creature ");
         addstr(Subject.type);
         addstr(" not found");
         getch();
         break;
   }
   
   if (Subject.location < 0)
   {
      if (Subject.base < 0)
         return -1; //Subject has no location or base!
      else
         useablelocation = Subject.base;
   }
   else
      useablelocation = Subject.location;
   
   //Your type does not determine your view, so we move instead to your location
   switch (location[useablelocation]->type)
   {
      case SITE_CITY_MOBILE:
      case SITE_CITY_ANCHORAGE:
      case SITE_CITY_LITTLE_ROCK:
      case SITE_CITY_PHOENIX:
      case SITE_CITY_LOS_ANGELES:
      case SITE_CITY_DENVER:
      case SITE_CITY_NEW_HAVEN:
      case SITE_CITY_WILMINGTON:
      case SITE_CITY_MIAMI:
      case SITE_CITY_ATLANTA:
      case SITE_CITY_HONOLULU:
      case SITE_CITY_BOISE:
      case SITE_CITY_CHICAGO:
      case SITE_CITY_INDIANAPOLIS:
      case SITE_CITY_DES_MOINES:
      case SITE_CITY_WICHITA:
      case SITE_CITY_LOUISVILLE:
      case SITE_CITY_NEW_ORLEANS:
      case SITE_CITY_AUGUSTA:
      case SITE_CITY_BALTIMORE:
      case SITE_CITY_BOSTON:
      case SITE_CITY_SAINT_LOUIS:
      case SITE_CITY_DETROIT:
      case SITE_CITY_MINNEAPOLIS:
      case SITE_CITY_JACKSON:
      case SITE_CITY_HELENA:
      case SITE_CITY_LINCOLN:
      case SITE_CITY_LAS_VEGAS:
      case SITE_CITY_CONCORD:
      case SITE_CITY_ALBUQUERQUE:
      case SITE_CITY_NEW_YORK:
      case SITE_CITY_CHARLOTTE:
      case SITE_CITY_BISMARCK:
      case SITE_CITY_CINCINNATI:
      case SITE_CITY_OKLAHOMA:
      case SITE_CITY_PORTLAND:
      case SITE_CITY_PHILADELPHIA:
      case SITE_CITY_PROVIDENCE:
      case SITE_CITY_CHARLESTON:
      case SITE_CITY_SIOUX_FALLS:
      case SITE_CITY_MEMPHIS:
      case SITE_CITY_HOUSTON:
      case SITE_CITY_SALT_LAKE:
      case SITE_CITY_BURLINGTON:
      case SITE_CITY_SEATTLE:
      case SITE_CITY_MORGANTOWN:
      case SITE_CITY_MILWAUKEE:
      case SITE_CITY_CASPER:
      case SITE_CITY_PAGO_PAGO:
      case SITE_CITY_DEDEDO:
      case SITE_CITY_SAIPAN:
      case SITE_CITY_SAN_JUAN:
      case SITE_CITY_CHARLOTTE_AMALIE:
      case SITE_CITY_WASHINGTON_DC:
      case SITE_CITY_NOCITY:
         return -1;
         
      case SITE_DOWNTOWN: return VIEW_CORPORATECULTURE;
      case SITE_COMMERCIAL: return VIEW_CORPORATECULTURE;
      case SITE_UDISTRICT: return VIEW_FREESPEECH;
      case SITE_OUTOFTOWN: return VIEW_AMRADIO;
      case SITE_INDUSTRIAL: return VIEW_POLLUTION;
      case SITE_TRAVEL: return -1;
         
      case SITE_HOSPITAL_CLINIC: return VIEW_TAXES;
      case SITE_HOSPITAL_UNIVERSITY: return VIEW_TAXES;
      case SITE_BUSINESS_PAWNSHOP: return VIEW_GUNCONTROL;
      case SITE_BUSINESS_DEPTSTORE: return VIEW_CORPORATECULTURE;
      case SITE_BUSINESS_HALLOWEEN: return VIEW_RELIGION;
      case SITE_BUSINESS_ARMSDEALER: return VIEW_GUNCONTROL;
      case SITE_BUSINESS_CARDEALERSHIP: return VIEW_CORPORATECULTURE;
         
      case SITE_RESIDENTIAL_SHELTER: return VIEW_TAXES;
         
      case SITE_RESIDENTIAL_TENEMENT: return VIEW_TAXES;
      case SITE_RESIDENTIAL_APARTMENT: return VIEW_PATRIOTISM;
      case SITE_RESIDENTIAL_APARTMENT_UPSCALE: return VIEW_TAXES;
      case SITE_RESIDENTIAL_BOMBSHELTER: return VIEW_NUCLEARPOWER;
      case SITE_LABORATORY_COSMETICS: return VIEW_ANIMALRESEARCH;
      case SITE_LABORATORY_GENETIC: return VIEW_GENETICS;
      case SITE_GOVERNMENT_POLICESTATION: return VIEW_POLICEBEHAVIOR;
      case SITE_GOVERNMENT_COURTHOUSE: return VIEW_JUSTICES;
      case SITE_GOVERNMENT_PRISON: return VIEW_PRISONS;
      case SITE_GOVERNMENT_INTELLIGENCEHQ: return VIEW_INTELLIGENCE;
      case SITE_GOVERNMENT_FIRESTATION: return VIEW_FREESPEECH;
      case SITE_INDUSTRY_SWEATSHOP: return VIEW_SWEATSHOPS;
      case SITE_INDUSTRY_POLLUTER: return VIEW_POLLUTION;
      case SITE_INDUSTRY_NUCLEAR: return VIEW_NUCLEARPOWER;
      case SITE_INDUSTRY_WAREHOUSE: return VIEW_LIBERALCRIMESQUAD;
      case SITE_CORPORATE_HEADQUARTERS: return VIEW_CORPORATECULTURE;
      case SITE_CORPORATE_HOUSE: return VIEW_CEOSALARY;
      case SITE_MEDIA_AMRADIO: return VIEW_AMRADIO;
      case SITE_MEDIA_CABLENEWS: return VIEW_CABLENEWS;
      case SITE_BUSINESS_CRACKHOUSE: return VIEW_DRUGS;
      case SITE_BUSINESS_JUICEBAR: return VIEW_FOOD;
      case SITE_BUSINESS_CIGARBAR: return VIEW_WOMEN;
      case SITE_BUSINESS_LATTESTAND: return VIEW_FOOD;
      case SITE_BUSINESS_VEGANCOOP: return VIEW_FOOD;
      case SITE_BUSINESS_INTERNETCAFE: return VIEW_CORPORATECULTURE;
      case SITE_BUSINESS_BARANDGRILL: return VIEW_PATRIOTISM;
      case SITE_OUTDOOR_PUBLICPARK: return VIEW_ATHLETICS;
      case SITE_OUTDOOR_BUNKER: return VIEW_MILITARY;
      case SITE_GOVERNMENT_ARMYBASE: return VIEW_MILITARY;
      case SITE_BUSINESS_BANK: return VIEW_TAXES;
      case SITE_GOVERNMENT_LIBERAL_PARTY_HQ: return VIEW_LIBERALCRIMESQUADPOS;
      case SITE_GOVERNMENT_WHITE_HOUSE: return VIEW_ELECTIONS;
         
      case SITE_LABORATORY_SUPERHERO: return VIEW_SUPERHUMANS;
      case SITE_RESIDENTIAL_RESERVATION: return VIEW_AMERINDIANS;
      case SITE_RESIDENTIAL_MAFIA: return VIEW_ELECTIONS;
      case SITE_RESIDENTIAL_TERRAVITAE: return VIEW_TERRAVITAE;
      case SITE_BUSINESS_CHURCH: return VIEW_RELIGION;
      case SITE_BUSINESS_TERRAVITAE: return VIEW_TERRAVITAE;
      case SITE_OUTDOOR_PLAZA: return VIEW_SUPERHUMANS;
      case SITE_OUTDOOR_WILDERNESS: return VIEW_BIODIVERSITY;
      case SITE_EVIL_SUPERVILLAIN: return VIEW_SUPERHUMANS;
         
      default:
         addstr("get_movie_view_for_creature: location ");
         addstr(Subject.location);
         addstr(" not found");
         getch();
         break;
   }
   
   return -1;
}

/* Kills a movie character, as well as prints his or her name to the list of dead characters, printing the dead character's name to screen and gamelog (but not calling getch()) */
void Kill_Movie_Character(int characterindex, int lovertakeupmysword, int moviealignment)
{
   int shot = 0, stabbed = 0, chopped = 0, poisoned = 0, exploded = 0, burned = 0, frozen = 0;
   int forehead = 0, face = 0, eye = 0, sidehead = 0, backhead = 0, throat = 0, sideneck = 0, heart = 0, aorta = 0, lung = 0, liver = 0, stomach = 0, side = 0, back = 0;
    int headgroup = 0, chestgroup = 0, abdomengroup = 0, precision = 0, surprise = 0;
    int femhead = 0, femchest = 0, femabdomen = 0, femprecision = 0, femsurprise = 0;
    int randomint = 0;
   
   //Set death status
   movieactors[characterindex]->alive = 0;
   
   //Determine kill details
   switch (movieactors[characterindex]->preferredrole)
   {
         //Protagonists and henchmen are competent main characters, most likely to die in combat. Major antagonists are likely to be masterminds, killed in the dramatic climax in a dramatic way. Sidekicks are less comeptent and more likely to die in brutal ways, as are disposable love interests (although admittedly, if this subroutine is being called, the character is already scripted to die).
       case CHARACTERROLE_PROTAGONIST_HENCHMAN: headgroup = 1, chestgroup = 2, precision = 1, femhead = 1; break;
       case CHARACTERROLE_MAJORANTAGONIST: headgroup = 2, chestgroup = 1, precision = 1, femchest = 1; break;
       case CHARACTERROLE_SIDEKICK: chestgroup = 1; abdomengroup = 2; surprise = 1; break;
       case CHARACTERROLE_LOVEINTEREST: headgroup = 1, abdomengroup = 2; surprise = 2, femabdomen = 1; break;
      default:
         addstr("Kill_Movie_Character: bad role ");
         addstr(movieactors[characterindex]->preferredrole);
         getch();
         exit(1);
   }
   
   switch (movieactors[characterindex]->genre)
   {
         //Each genre has different standards
      case GENRE_ACTION:
         shot = 100, stabbed = 20, chopped = 20, poisoned = 10, exploded = 25, burned = 25, frozen = 5;
           headgroup++, chestgroup += 2, precision++, femprecision++;
         break;
      case GENRE_ADVENTURE:
         shot = 100, stabbed = 50, chopped = 25, poisoned = 25, exploded = 25, burned = 25, frozen = 25;
           chestgroup += 2, abdomengroup++;
         break;
      case GENRE_COMEDY:
         shot = 100, stabbed = 75, chopped = 50, poisoned = 50, exploded = 100, burned = 10, frozen = 10;
           headgroup++, precision++, femhead++;
           break;
      case GENRE_DISASTER:
           shot = 100, stabbed = 50, chopped = 25, poisoned = 50, exploded = 50, burned = 50, frozen = 25;
           chestgroup++, abdomengroup++, surprise++;
           break;
      case GENRE_DRAMA:
         shot = 100, stabbed = 50, chopped = 20, poisoned = 40, exploded = 0, burned = 25, frozen = 0;
           headgroup++, chestgroup++, abdomengroup++, surprise += 2;
         break;
      case GENRE_FANTASY:
         shot = 25, stabbed = 100, chopped = 100, poisoned = 50, exploded = 0, burned = 50, frozen = 50;
           chestgroup += 2, precision++;
         break;
      case GENRE_HORROR:
         shot = 25, stabbed = 100, chopped = 100, poisoned = 50, exploded = 0, burned = 50, frozen = 25;
           headgroup++, abdomengroup += 2, surprise += 2, femhead++;
         break;
      case GENRE_MARTIALARTS:
         shot = 50, stabbed = 100, chopped = 50, poisoned = 25, exploded = 10, burned = 10, frozen = 10;
           headgroup++, chestgroup += 2, abdomengroup++;
         break;
      case GENRE_MONSTER:
         shot = 50, stabbed = 50, chopped = 75, poisoned = 75, exploded = 25, burned = 10, frozen = 10;
           headgroup++, abdomengroup++, surprise += 2;
         break;
      case GENRE_MYSTERY:
         shot = 100, stabbed = 75, chopped = 50, poisoned = 100, exploded = 0, burned = 0, frozen = 0;
           headgroup++, chestgroup++, surprise += 2;
         break;
      case GENRE_NOIR:
         shot = 100, stabbed = 25, chopped = 10, poisoned = 10, exploded = 25, burned = 10, frozen = 0;
           headgroup++, abdomengroup++, surprise += 2, femhead++;
         break;
      case GENRE_PORNOGRAPHY:
         shot = 100, stabbed = 50, chopped = 25, poisoned = 10, exploded = 25, burned = 10, frozen = 10;
           headgroup++, chestgroup += 2, abdomengroup++, precision++, surprise++, femprecision++;
         break;
      case GENRE_ROMANCE:
         shot = 100, stabbed = 100, chopped = 10, poisoned = 10, exploded = 0, burned = 10, frozen = 10;
           chestgroup += 2, abdomengroup += 2, precision++;
         break;
      case GENRE_SCIFI:
         shot = 100, stabbed = 10, chopped = 10, poisoned = 20, exploded = 40, burned = 20, frozen = 10;
           headgroup++, precision++;
         break;
      case GENRE_SPACEOPERA:
         shot = 100, stabbed = 10, chopped = 10, poisoned = 30, exploded = 40, burned = 20, frozen = 10;
           chestgroup++, precision++;
         break;
      case GENRE_SPY:
         shot = 100, stabbed = 25, chopped = 5, poisoned = 10, exploded = 25, burned = 0, frozen = 0;
           headgroup += 2, precision++, femhead++;
         break;
      case GENRE_SUPERHERO:
         shot = 100, stabbed = 50, chopped = 25, poisoned = 25, exploded = 50, burned = 50, frozen = 50;
           headgroup += 2, chestgroup++, precision += 2;
         break;
      case GENRE_WAR:
         shot = 100, stabbed = 10, chopped = 5, poisoned = 0, exploded = 50, burned = 25, frozen = 0;
           chestgroup += 2, abdomengroup++, surprise++;
         break;
      case GENRE_WESTERN:
         shot = 100, stabbed = 25, chopped = 10, poisoned = 10, exploded = 25, burned = 0, frozen = 10;
           headgroup++, abdomengroup++, surprise++;
         break;
      default:
         addstr("Kill_Movie_Character: bad movie genre ");
         addstr(movieactors[characterindex]->genre);
         getch();
         exit(1);
   }
    
    switch (movieactors[characterindex]->issue)
    {
        case VIEW_GAY: chestgroup++, precision++, surprise++; break;
        case VIEW_DEATHPENALTY: headgroup += 2, precision++, surprise += 2; break;
        case VIEW_TAXES: chestgroup++; break;
        case VIEW_NUCLEARPOWER: poisoned *= 2, exploded *= 2, burned *= 2, frozen *= 2; break;
        case VIEW_ANIMALRESEARCH: shot *= 2, stabbed *= 2, chestgroup++; break;
        case VIEW_FOOD: abdomengroup++; break;
        case VIEW_POLICEBEHAVIOR: shot *= 2, stabbed *= 2, surprise++; break;
        case VIEW_TORTURE: abdomengroup++, femhead++; break;
        case VIEW_INTELLIGENCE: headgroup++, precision++, surprise += 2; break;
        case VIEW_FREESPEECH: headgroup++, chestgroup++; break;
        case VIEW_PATRIOTISM: chestgroup++, precision++; break;
        case VIEW_GENETICS: headgroup++, chestgroup++; break;
        case VIEW_JUSTICES: precision++; break;
        case VIEW_GUNCONTROL: shot *= 2, surprise++; break;
        case VIEW_SWEATSHOPS: stabbed *= 2, frozen *= 2; break;
        case VIEW_POLLUTION: poisoned *= 2; break;
        case VIEW_CORPORATECULTURE: headgroup++, precision++, surprise++; break;
        case VIEW_CEOSALARY: poisoned *= 2, headgroup++, precision++, surprise++; break;
        case VIEW_WOMEN: stabbed *= 2, chestgroup++, femabdomen++; break;
        case VIEW_SEXUALFREEDOM: headgroup++, chestgroup++, femprecision++; break;
        case VIEW_ATHLETICS: chestgroup += 2, abdomengroup++, precision++; break;
        case VIEW_CIVILRIGHTS: headgroup++; break;
        case VIEW_DRUGS: headgroup++; break;
        case VIEW_IMMIGRATION: break;
        case VIEW_MILITARY: chestgroup++, abdomengroup++, surprise++; break;
        case VIEW_UNITEDNATIONS: chestgroup++, abdomengroup++; break;
        case VIEW_PRISONS: headgroup++, precision++; break;
        case VIEW_ELECTIONS: headgroup++, precision++; break;
        case VIEW_BIODIVERSITY: chestgroup++, abdomengroup++, surprise++; break;
        case VIEW_RELIGION: chestgroup++, precision++; break;
        case VIEW_AMERINDIANS: chestgroup++, precision++, surprise++; break;
        case VIEW_SUPERHUMANS: headgroup++, chestgroup++, precision++; break;
        case VIEW_AMRADIO: chestgroup++; break;
        case VIEW_CABLENEWS: headgroup++; break;
        case VIEW_LIBERALCRIMESQUAD: chestgroup++; break;
        case VIEW_LIBERALCRIMESQUADPOS: headgroup++, chestgroup++; break;
        case VIEW_TERRAVITAE: headgroup++, chestgroup++, precision++; break;
        case VIEW_CONSERVATIVECRIMESQUAD: headgroup++; break;
        default:
           addstr("Kill_Movie_Character: bad movie view ");
           addstr(movieactors[characterindex]->issue);
           getch();
           exit(1);
    }
   
   //If you have a lover who will succeed you, then your chances of dying in a way that allows you your final farewells increases.
   if (lovertakeupmysword)
   {
      aorta += 4;
      lung += 6;
      liver += 8;
      stomach += 10;
   }
   
    switch (moviealignment)
   {
         //Elite Liberal movies treat men and women equally
      case ALIGN_ELITELIBERAL: break;
         //Liberal movies have women dying quickly via head shots
      case ALIGN_LIBERAL: femhead++, femprecision++; break;
         //Moderate movies have women dying quickly and cinematically
      case ALIGN_MODERATE: femprecision++; break;
         //Conservative movies have women dying slowly and dramatically
      case ALIGN_CONSERVATIVE: femabdomen++; break;
         //Arch-conservative and Stalinist movies have women dying by surprise
      case ALIGN_ARCHCONSERVATIVE:
      case ALIGN_STALINIST:
         femsurprise ++;
         break;
      default:
         addstr("Kill_Movie_Character: bad movie alignment ");
         addstr(moviealignment);
         getch();
         exit(1);
   }
    
   if (movieactors[characterindex]->gender == GENDER_FEMALE)
   {
       headgroup += femhead;
       chestgroup += femchest;
       abdomengroup += femabdomen;
       surprise += femsurprise;
       precision += femprecision;
   }
    
   switch (movieactors[characterindex]->preferredrole)
   {
      case CHARACTERROLE_PROTAGONIST_HENCHMAN: shot *= 2, stabbed *= 2, poisoned /= 2, frozen /= 2; break;
      case CHARACTERROLE_MAJORANTAGONIST: exploded *= 2, burned *= 2; break;
      case CHARACTERROLE_SIDEKICK: shot *= 2, stabbed *= 2, chopped *= 2, burned *= 2, frozen *= 2; break;
      case CHARACTERROLE_LOVEINTEREST: stabbed *= 2, poisoned *= 2, frozen *= 2; break;
   }
    
    shot *= (4 + headgroup + precision);
    stabbed *= (4 + chestgroup + abdomengroup + surprise);
    chopped *= (4 + headgroup);
    poisoned *= max(0, 8 - precision);
    exploded *= max(0, 8 - precision);
    burned *= max(0, 8 - precision);
    frozen *= max(0, 8 - precision);
    
    forehead += (headgroup + precision) * 2;
    face += headgroup + abdomengroup;
    eye += (headgroup + abdomengroup + precision) / 2;
    sidehead += ((headgroup + surprise) / 2) + (headgroup * surprise);
    backhead += ((headgroup + surprise) / 4) + (headgroup * surprise * 2);
    throat += (headgroup + chestgroup + abdomengroup) / 2;
    sideneck += (headgroup + chestgroup + abdomengroup + surprise) / 4;
    heart += chestgroup + precision + (chestgroup * precision);
    aorta += chestgroup + precision;
    lung += chestgroup * 2;
    stomach += abdomengroup * 2;
    side += ((chestgroup + abdomengroup) / 2) + (((chestgroup + abdomengroup) * surprise) / 4);
    back += (((chestgroup + abdomengroup) * surprise) / 2);
   
   shot = MAX(shot, 0);
   stabbed = MAX(stabbed, 0);
   chopped = MAX(chopped, 0);
   poisoned = MAX(poisoned, 0);
   exploded = MAX(exploded, 0);
   burned = MAX(burned, 0);
   frozen = MAX(frozen, 0);
   
   forehead *= forehead;
   face *= face;
   eye *= eye;
   sidehead *= sidehead;
   backhead *= backhead;
   throat *= throat;
   sideneck *= sideneck;
   heart *= heart;
   aorta *= aorta;
   lung *= lung;
   liver *= liver;
   stomach *= stomach;
   side *= side;
   back *= back;
   
   randomint = LCSrandom(shot + stabbed + chopped + poisoned + exploded + burned + frozen);
   
    switch (movieactors[characterindex]->preferredrole)
    {
        case CHARACTERROLE_PROTAGONIST_HENCHMAN:
            switch (movieactors[characterindex]->alignment)
            {
                case CHARACTERALIGN_HERO:
                    if (movieactors[characterindex]->gender == GENDER_MALE)
                        addstr("Hero ");
                    else
                        addstr("Heroine ");
                    break;
                case CHARACTERALIGN_ANTIHERO:
                    if (movieactors[characterindex]->gender == GENDER_MALE)
                        addstr("Antihero ");
                    else
                        addstr("Antiheroine ");
                    break;
                case CHARACTERALIGN_ANTIVILLAIN:
                case CHARACTERALIGN_VILLAIN:
                    if (movieactors[characterindex]->gender == GENDER_MALE)
                        addstr("Henchman ");
                    else
                        addstr("Henchwoman ");
                    break;
            }
            break;
        case CHARACTERROLE_MAJORANTAGONIST:
            switch (movieactors[characterindex]->alignment)
            {
                case CHARACTERALIGN_HERO:
                    addstr("Heroic antagonist ");
                    break;
                case CHARACTERALIGN_ANTIHERO:
                    addstr("Antiheroic antagonist ");
                    break;
                case CHARACTERALIGN_ANTIVILLAIN:
                    addstr("Antivillain ");
                    break;
                case CHARACTERALIGN_VILLAIN:
                    addstr("Villain ");
                    break;
            }
            break;
        case CHARACTERROLE_SIDEKICK:
            switch (movieactors[characterindex]->alignment)
            {
                    addstr("Sidekick ");
            }
            break;
        case CHARACTERROLE_LOVEINTEREST:
            switch (movieactors[movieactors[characterindex]->lover]->preferredrole)
            {
                case CHARACTERROLE_PROTAGONIST_HENCHMAN:
                    switch (movieactors[movieactors[characterindex]->lover]->alignment)
                    {
                        case CHARACTERALIGN_HERO:
                            if (movieactors[movieactors[characterindex]->lover]->gender == GENDER_MALE)
                                addstr("Hero's ");
                            else
                                addstr("Heroine's ");
                            break;
                        case CHARACTERALIGN_ANTIHERO:
                            if (movieactors[movieactors[characterindex]->lover]->gender == GENDER_MALE)
                                addstr("Antihero's ");
                            else
                                addstr("Antiheroine's ");
                            break;
                        case CHARACTERALIGN_ANTIVILLAIN:
                        case CHARACTERALIGN_VILLAIN:
                            if (movieactors[movieactors[characterindex]->lover]->gender == GENDER_MALE)
                                addstr("Henchman's ");
                            else
                                addstr("Henchwoman's ");
                            break;
                    }
                    break;
                case CHARACTERROLE_MAJORANTAGONIST:
                    switch (movieactors[movieactors[characterindex]->lover]->alignment)
                    {
                        case CHARACTERALIGN_HERO:
                            addstr("Heroic antagonist's ");
                            break;
                        case CHARACTERALIGN_ANTIHERO:
                            addstr("Antiheroic antagonist's ");
                            break;
                        case CHARACTERALIGN_ANTIVILLAIN:
                            addstr("Antivillain's ");
                            break;
                        case CHARACTERALIGN_VILLAIN:
                            addstr("Villain's ");
                            break;
                    }
                    break;
                case CHARACTERROLE_SIDEKICK:
                    switch (movieactors[movieactors[characterindex]->lover]->alignment)
                    {
                            addstr("Sidekick's ");
                    }
                    break;
                case CHARACTERROLE_LOVEINTEREST:
                {
                    addstr("Lover's ");
                }
            }
            addstr(lover_type_name(characterindex));
            addstr(" ");
            break;
    }
    
    //Now the character's actual name
   addstr(movieactors[characterindex]->Name);
    
   if (randomint < (shot + stabbed + chopped))
   {
      
      if (randomint < stabbed)
      {
         forehead /= 4;
         face /= 2;
         sidehead /= 2;
         backhead /= 2;
         heart *= 2;
         stomach *= 2;
         back *= 2;
         
         randomint = LCSrandom(forehead + face + eye + sidehead + backhead + throat + sideneck + heart + aorta + lung + liver + stomach + side + back);
         addstr(" was ", gamelog);
         if (randomint < forehead)
            addstr("stabbed in the forehead. ", gamelog);
         else if (randomint < (forehead + face))
            addstr("stabbed in the face. ", gamelog);
         else if (randomint < (forehead + face + eye))
            addstr("stabbed in the eye. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead))
            addstr("stabbed in the side of the head. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead))
            addstr("stabbed in the back of the head. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat))
            addstr("stabbed in the throat. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck))
            addstr("stabbed in the side of the neck. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck + heart))
         {
            if (movieactors[characterindex]->gender == GENDER_MALE)
               addstr("stabbed in the heart. ", gamelog);
            else if (movieactors[characterindex]->gender == GENDER_FEMALE)
               addstr("stabbed in her cleavage. ", gamelog);
         }
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck + heart + aorta))
            addstr("stabbed in the aorta. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck + heart + aorta + lung))
            addstr("stabbed in the lung and bled out. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck + heart + aorta + lung + liver))
            addstr("stabbed in the liver and bled out. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck + heart + aorta + lung + liver + stomach))
            addstr("stabbed in the stomach and bled out. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck + heart + aorta + side))
         {
             randomint = LCSrandom(aorta + heart + liver + stomach);
             
            if (randomint < (aorta + heart))
               addstr("stabbed in the heart from the side. ", gamelog);
            else
               addstr("stabbed in the gut from the side and bled out. ", gamelog);
         }
         else //Back
            addstr("stabbed in the back. ", gamelog);
      }
      else if (randomint < (stabbed + chopped))
      {
         eye = 0;
         aorta /= 2;
         side /= 2;
         back /= 2;
         
         randomint = LCSrandom(forehead + face + eye + sidehead + backhead + throat + sideneck + heart + aorta + lung + liver + stomach + side + back);
         addstr(" was ", gamelog);
         if (randomint < forehead)
            addstr("chopped in the forehead. ", gamelog);
         else if (randomint < (forehead + face))
            addstr("chopped in the face. ", gamelog);
         else if (randomint < (forehead + face + eye))
            addstr("chopped in the eye. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead))
            addstr("chopped in the side of the head. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead))
            addstr("chopped in the back of the head. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat))
            addstr("throat-slit. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck))
            addstr("beheaded. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck + heart))
            addstr("chopped in the chest. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck + heart + aorta))
            addstr("chopped in the chest. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck + heart + aorta + lung))
            addstr("chopped in the chest. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck + heart + aorta + lung + liver))
            addstr("chopped in the abdomen. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck + heart + aorta + lung + liver + stomach))
            addstr("chopped in the abdomen. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck + heart + aorta + side))
            addstr("chopped in the side. ", gamelog);
         else //Back
            addstr("chopped in the back. ", gamelog);
      }
      else
      {
         addstr(" was ", gamelog);
         if (randomint < forehead)
            addstr("shot in the forehead. ", gamelog);
         else if (randomint < (forehead + face))
            addstr("shot in the face. ", gamelog);
         else if (randomint < (forehead + face + eye))
            addstr("shot in the eye. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead))
            addstr("shot in the temple. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead))
            addstr("shot in the back of the head. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat))
            addstr("shot in the throat. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck))
            addstr("shot in the side of the neck. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck + heart))
         {
            if (movieactors[characterindex]->gender == GENDER_MALE)
               addstr("shot in the heart. ", gamelog);
            else if (movieactors[characterindex]->gender == GENDER_FEMALE)
               addstr("shot in her cleavage. ", gamelog);
         }
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck + heart + aorta))
            addstr("shot in the aorta. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck + heart + aorta + lung))
            addstr("shot in the lung and bled out. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck + heart + aorta + lung + liver))
            addstr("shot in the liver and bled out. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck + heart + aorta + lung + liver + stomach))
            addstr("shot in the stomach and bled out. ", gamelog);
         else if (randomint < (forehead + face + eye + sidehead + backhead + throat + sideneck + heart + aorta + side))
         {
             randomint = LCSrandom(aorta + heart + liver + stomach);
             
            if (randomint < (aorta + heart))
               addstr("shot in the heart from the side. ", gamelog);
            else
               addstr("shot in the gut from the side and bled out. ", gamelog);
         }
         else //Back
            addstr("shot in the back. ", gamelog);
      }
   }
   else
   {
      if (randomint < (shot + stabbed + chopped + poisoned))
         addstr(" was poisoned.");
      else if (randomint < (shot + stabbed + chopped + poisoned + exploded))
         addstr(" got blown up in an explosion.");
      else if (randomint < (shot + stabbed + chopped + poisoned + exploded + burned))
         addstr(" was burned to death.");
      else //frozen
         addstr(" froze to death.");
      
   }
   
   //If lover is still alive then lover gains status that dying character had
   if (lovertakeupmysword && (movieactors[characterindex]->lover >= 0))
      movieactors[movieactors[characterindex]->lover]->preferredrole = movieactors[characterindex]->preferredrole;
}

   /* Returns a pointer to an appropriate description of a lover (i.e. husband, wife, boyfriend, girlfriend) depending on the character's genre, view, alignment, etc. */
const char *lover_type_name(int loverindex)
{
   int maritalscore = 0, extramarital = 0;
   
   switch (movieactors[loverindex]->alignment)
   {
      case CHARACTERALIGN_HERO: maritalscore += 10; break;
      case CHARACTERALIGN_ANTIHERO: maritalscore -= 10; break;
      case CHARACTERALIGN_ANTIVILLAIN: maritalscore += 5; break;
      case CHARACTERALIGN_VILLAIN: maritalscore -= 5; break;
      default: break;
   }
   
   switch (movieactors[loverindex]->preferredrole)
   {
      case CHARACTERROLE_PROTAGONIST_HENCHMAN: maritalscore -= 5; break;
      case CHARACTERROLE_MAJORANTAGONIST: maritalscore += 15; break;
      case CHARACTERROLE_SIDEKICK: maritalscore -= 10; break;
      case CHARACTERROLE_LOVEINTEREST: //Get the one with the role
      {
         switch (movieactors[movieactors[loverindex]->lover]->preferredrole)
         {
            case CHARACTERROLE_PROTAGONIST_HENCHMAN: maritalscore -= 5; break;
            case CHARACTERROLE_MAJORANTAGONIST: maritalscore += 15; break;
            case CHARACTERROLE_SIDEKICK: maritalscore -= 10; break;
            default: break;
         }
      }
         break;
      default: break;
   }
   
   switch (movieactors[loverindex]->issue)
   {
      case VIEW_GAY:
         if (movieactors[loverindex]->alignment <= CHARACTERALIGN_ANTIHERO)
            maritalscore += 5 * law[LAW_GAY];
         else
            maritalscore += 10;
         break;
      case VIEW_NUCLEARPOWER: maritalscore += 5; break;
      case VIEW_PATRIOTISM: maritalscore += 5; break;
      case VIEW_GENETICS: maritalscore -= 5; break;
      case VIEW_GUNCONTROL: maritalscore -= 10; break;
      case VIEW_CORPORATECULTURE: maritalscore += 5; break;
      case VIEW_CEOSALARY: maritalscore += 10; break;
      case VIEW_TAXES: maritalscore += 10; break;
      case VIEW_INTELLIGENCE: maritalscore -= 10; break;
       case VIEW_FREESPEECH: maritalscore += 5; break;
      case VIEW_WOMEN:
      case VIEW_ATHLETICS:
       case VIEW_LIBERALCRIMESQUAD:
       case VIEW_LIBERALCRIMESQUADPOS:
         if (movieactors[loverindex]->alignment <= CHARACTERALIGN_ANTIHERO)
            maritalscore -= 10;
         else
            maritalscore += 10;
         break;
      case VIEW_SEXUALFREEDOM: maritalscore += 10; break;
      case VIEW_CIVILRIGHTS: maritalscore += 10; break;
      case VIEW_DRUGS: maritalscore -= 10; break;
      case VIEW_ELECTIONS: maritalscore += 10; break;
      case VIEW_IMMIGRATION: maritalscore += 10; break;
      case VIEW_MILITARY: maritalscore += 10; break;
      case VIEW_UNITEDNATIONS: maritalscore += 10; break;
      case VIEW_PRISONS: maritalscore -= 5; break;
      case VIEW_BIODIVERSITY: maritalscore -= 5; break;
      case VIEW_SUPERHUMANS: maritalscore += 10; break;
      case VIEW_AMERINDIANS: maritalscore += 20; break;
      case VIEW_RELIGION: maritalscore += 20; break;
      case VIEW_TERRAVITAE: maritalscore += 25; break;
      case VIEW_CONSERVATIVECRIMESQUAD: maritalscore -= 5; break;
      default: break;
   }
   
   switch (movieactors[loverindex]->genre)
   {
      case GENRE_ACTION: maritalscore -= 15; break;
      case GENRE_ADVENTURE: maritalscore -= 10; break;
      case GENRE_COMEDY: maritalscore -= 5; break;
      case GENRE_DISASTER: maritalscore += 10; break;
      case GENRE_DRAMA: maritalscore += 20; break;
      case GENRE_FANTASY: maritalscore += 15; break;
      case GENRE_HORROR: maritalscore -= 15; break;
      case GENRE_MARTIALARTS: maritalscore -= 15; break;
      case GENRE_MONSTER: maritalscore -= 5; break;
      case GENRE_MYSTERY: maritalscore += 15; break;
      case GENRE_NOIR: maritalscore -= 10; break;
      case GENRE_PORNOGRAPHY: maritalscore -= 25; break;
      case GENRE_ROMANCE: maritalscore += 15; break;
      case GENRE_SCIFI: maritalscore -= 10; break;
      case GENRE_SPACEOPERA: maritalscore += 5; break;
      case GENRE_SPY: maritalscore -= 15; break;
      case GENRE_SUPERHERO: maritalscore += 10; break;
      case GENRE_WAR: maritalscore += 15; break;
      case GENRE_WESTERN: maritalscore += 10; break;
      default: break;
   }
    
    if (movieactors[movieactors[loverindex]->lover]->lover == loverindex)
        extramarital = 0;
    else
        extramarital = 1;
   
   //Now, the moment of truth
   if (maritalscore > 0)
   {
       if (extramarital)
       {
           if (movieactors[loverindex]->gender == GENDER_MALE)
               return "mister";
           else
               return "mistress";
       }
       else
       {
           if (movieactors[loverindex]->gender == GENDER_MALE)
               return "husband";
           else
               return "wife";
       }
   }
   else
   {
      if (movieactors[loverindex]->gender == GENDER_MALE)
         return "boyfriend";
      else
         return "girlfriend";
   }
}


/*Selects a genre for a movie based on the location of where it takes place (assumes squad site action, so genre is biased toward action)*/
int movie_genre_by_location_type(int locationtype)
{
   switch (locationtype)
   {
         /*
      case SITE_CITY_SEATTLE: return GENRE_DISASTER; //Mount Ranier (Los Angeles could use this one too)
      case SITE_CITY_NOCITY: return GENRE_WESTERN;
      case SITE_CITY_LOS_ANGELES: return GENRE_ACTION;
      case SITE_CITY_MIAMI: return GENRE_PORNOGRAPHY; //for stereotypical beach bodies (Los Angeles could use this too)
      case SITE_CITY_ATLANTA: return GENRE_ACTION;
      case SITE_CITY_NEW_YORK: return GENRE_ACTION;
      case SITE_CITY_WASHINGTON_DC: return GENRE_SPY;
      case SITE_CITY_CHICAGO: return GENRE_NOIR;
      case SITE_CITY_PARAGON: return GENRE_SUPERHERO;
      case SITE_CITY_DETROIT: return GENRE_NOIR;
          */
         
      case SITE_DOWNTOWN: return GENRE_NOIR;
      case SITE_COMMERCIAL: return GENRE_ACTION;
      case SITE_UDISTRICT: return GENRE_SCIFI;
      case SITE_OUTOFTOWN: return GENRE_WESTERN;
      case SITE_INDUSTRIAL: return GENRE_ACTION;
      case SITE_TRAVEL: return GENRE_ACTION;
         
      case SITE_HOSPITAL_CLINIC: return GENRE_HORROR;
      case SITE_HOSPITAL_UNIVERSITY: return GENRE_ACTION;
      case SITE_BUSINESS_PAWNSHOP: return GENRE_ACTION;
      case SITE_BUSINESS_DEPTSTORE: return GENRE_ACTION;
      case SITE_BUSINESS_HALLOWEEN: return GENRE_HORROR;
      case SITE_BUSINESS_ARMSDEALER: return GENRE_ACTION;
      case SITE_BUSINESS_CARDEALERSHIP: return GENRE_ACTION;
         
      case SITE_RESIDENTIAL_SHELTER: return GENRE_NOIR;
         
      case SITE_RESIDENTIAL_TENEMENT: return GENRE_NOIR;
      case SITE_RESIDENTIAL_APARTMENT: return GENRE_ACTION;
      case SITE_RESIDENTIAL_APARTMENT_UPSCALE: return GENRE_ACTION;
      case SITE_RESIDENTIAL_BOMBSHELTER: return GENRE_WAR;
      case SITE_LABORATORY_COSMETICS: return GENRE_HORROR;
      case SITE_LABORATORY_GENETIC: return GENRE_MONSTER;
      case SITE_GOVERNMENT_POLICESTATION: return GENRE_ACTION;
      case SITE_GOVERNMENT_COURTHOUSE: return GENRE_ACTION;
      case SITE_GOVERNMENT_PRISON: return GENRE_WESTERN;
      case SITE_GOVERNMENT_INTELLIGENCEHQ: return GENRE_SPY;
      case SITE_GOVERNMENT_FIRESTATION: return GENRE_SCIFI;
      case SITE_INDUSTRY_SWEATSHOP: return GENRE_ACTION;
      case SITE_INDUSTRY_POLLUTER: return GENRE_HORROR;
      case SITE_INDUSTRY_NUCLEAR: return GENRE_DISASTER;
      case SITE_INDUSTRY_WAREHOUSE: return GENRE_ACTION;
      case SITE_CORPORATE_HEADQUARTERS: return GENRE_ACTION;
      case SITE_CORPORATE_HOUSE: return GENRE_ACTION;
      case SITE_MEDIA_AMRADIO: return GENRE_ACTION;
      case SITE_MEDIA_CABLENEWS: return GENRE_ACTION;
      case SITE_BUSINESS_CRACKHOUSE: return GENRE_NOIR;
      case SITE_BUSINESS_JUICEBAR: return GENRE_ACTION;
      case SITE_BUSINESS_CIGARBAR: return GENRE_PORNOGRAPHY;
      case SITE_BUSINESS_LATTESTAND: return GENRE_ACTION;
      case SITE_BUSINESS_VEGANCOOP: return GENRE_ACTION;
      case SITE_BUSINESS_INTERNETCAFE: return GENRE_ACTION;
      case SITE_BUSINESS_BARANDGRILL: return GENRE_WESTERN;
      case SITE_OUTDOOR_PUBLICPARK: return GENRE_ACTION;
      case SITE_OUTDOOR_BUNKER: return GENRE_WAR;
      case SITE_GOVERNMENT_ARMYBASE: return GENRE_WAR;
      case SITE_BUSINESS_BANK: return GENRE_ACTION;
      case SITE_GOVERNMENT_LIBERAL_PARTY_HQ: return GENRE_SPY;
      case SITE_GOVERNMENT_WHITE_HOUSE: return GENRE_SPY;
         
      case SITE_LABORATORY_SUPERHERO: return GENRE_SUPERHERO;
      case SITE_RESIDENTIAL_RESERVATION: return GENRE_WESTERN;
      case SITE_RESIDENTIAL_MAFIA: return GENRE_NOIR;
      case SITE_RESIDENTIAL_TERRAVITAE: return GENRE_PORNOGRAPHY;
      case SITE_BUSINESS_CHURCH: return GENRE_FANTASY;
      case SITE_BUSINESS_TERRAVITAE: return GENRE_SUPERHERO;
      case SITE_OUTDOOR_PLAZA: return GENRE_ACTION;
      case SITE_OUTDOOR_WILDERNESS: return GENRE_ADVENTURE;
      case SITE_EVIL_SUPERVILLAIN: return GENRE_SUPERHERO;
      case SITE_MEDIA_MOVIES: return GENRE_COMEDY;
         
      default:
         if (locationtype > SITE_CITY_NOCITY)
         {
            addstr("movie_genre_by_location_type: location ");
            addstr(locationtype);
            addstr(" not found");
            getch();
         }
         return GENRE_ACTION;
   }
}


/*Selects a movie view based on the besieging faction and escalation state*/
int movie_view_by_siege_type(int siegetype, int escalation)
{
   switch (siegetype)
   {
      case SIEGE_POLICE:
         if (escalation == 0)
         {
            if (law[LAW_DEATHPENALTY] == -2)
               return VIEW_DEATHPENALTY;
            else
               return VIEW_POLICEBEHAVIOR;
         }
         else
            return VIEW_MILITARY;
      case SIEGE_CIA: return VIEW_INTELLIGENCE;
      case SIEGE_HICKS:
         if (LCSrandom(5) < 3)
            return VIEW_AMRADIO;
         else if (LCSrandom(3) < 2)
            return VIEW_CABLENEWS;
         else
            return VIEW_RELIGION;
      case SIEGE_CORPORATE: return VIEW_CORPORATECULTURE;
      case SIEGE_CCS: return VIEW_CONSERVATIVECRIMESQUAD;
      case SIEGE_FIREMEN: return VIEW_FREESPEECH;
      case SIEGE_ICA: return VIEW_CEOSALARY;
      case SIEGE_CHURCH: return VIEW_RELIGION;
      case SIEGE_MAFIA: return VIEW_ELECTIONS;
      case SIEGE_GANGS: return VIEW_DRUGS;
      case SIEGE_SUPERHEROES: return VIEW_SUPERHUMANS;
      case SIEGE_SUPERCRIMINALS: return VIEW_SUPERHUMANS;
      case SIEGE_SUPERVILLAIN: return VIEW_BIODIVERSITY;
      case SIEGE_TERRAVITAE: return VIEW_TERRAVITAE;
      case SIEGE_MURDERERS: return VIEW_GUNCONTROL;
      case SIEGE_REVOLUTIONARYARMY: return VIEW_CONSERVATIVECRIMESQUAD;
      default: return -1;
   }
}

/*Narrates what happens to movie characters*/
void Narrate_Movie_Events(int genre, int protagonistview, int antagonistview, int alignment, int impact, char canseethings)
{
   //Main movie details
   int protagonist = -1, sidekick = -1, antagonist = -1, henchman = -1;
   int plovechance = 0, slovechance = 0, alovechance = 0, hlovechance = 0;
   int pgood = -1, pevil = -1, sgood = -1, sevil = -1, agood = -1, aevil = -1, hgood = -1, hevil = -1;
   int randomint = 0, i = 0;
   int y = 7;
   int deathchance = 0;
   
   //Narration
   int pnewlover = 0, snewlover = 0, anewlover = 0, hnewlover = 0; //Did the character get a new lover?
   char DeathList[10 * CREATURE_NAMELEN];
   char LoverType[CREATURE_NAMELEN];
    int *Survival = 0;
   
   move(10, 0);
   
   //Find or create the main movie characters
   /*
    Theory -
    Elite Liberal, Arch-Conservative, and Stalinist movie studios have skewed perceptions of what is right and what is wrong due to their extreme alignments. This being Liberal Crime Squad, L+ alignments do understand what is good and what is evil and will follow conventions normally (i.e. the hero is good, the villain is evil), but the other extreme alignments will change the formula.
    Ordinary liberal, moderate, and conservative movie studios have basically the same idea of who are the good guys and who are the bad guys. The point where these alignments disagree is on what is realistically possible, i.e. liberals feel that the good guys will usually win while conservatives fear that the bad guys usually win, even though liberals and conservatives will generally agree on who the good and bad guys are.
    */
    
   switch (alignment)
   {
      case ALIGN_ELITELIBERAL:
         protagonist = Find_Movie_Character(genre, protagonistview, CHARACTERROLE_PROTAGONIST_HENCHMAN, CHARACTERALIGN_HERO, CHARACTERALIGN_ANTIHERO);
         sidekick = Find_Movie_Character(genre, antagonistview, CHARACTERROLE_SIDEKICK, CHARACTERALIGN_HERO, CHARACTERALIGN_ANTIHERO);
         antagonist = Find_Movie_Character(genre, antagonistview, CHARACTERROLE_MAJORANTAGONIST, CHARACTERALIGN_ANTIVILLAIN, CHARACTERALIGN_VILLAIN);
         henchman = Find_Movie_Character(genre, protagonistview, CHARACTERROLE_PROTAGONIST_HENCHMAN, CHARACTERALIGN_ANTIVILLAIN, CHARACTERALIGN_VILLAIN);
         plovechance = 50;
         slovechance = 50;
         alovechance = 0;
         hlovechance = 20;
         pgood = CHARACTERALIGN_HERO;
         pevil = CHARACTERALIGN_HERO;
         sgood = CHARACTERALIGN_HERO;
         sevil = CHARACTERALIGN_ANTIHERO;
         agood = CHARACTERALIGN_VILLAIN;
         aevil = CHARACTERALIGN_VILLAIN;
         hgood = CHARACTERALIGN_ANTIVILLAIN;
         hevil = CHARACTERALIGN_VILLAIN;
         break;
      case ALIGN_LIBERAL:
         protagonist = Find_Movie_Character(genre, protagonistview, CHARACTERROLE_PROTAGONIST_HENCHMAN, CHARACTERALIGN_HERO, CHARACTERALIGN_ANTIHERO);
         sidekick = Find_Movie_Character(genre, antagonistview, CHARACTERROLE_SIDEKICK, CHARACTERALIGN_HERO, CHARACTERALIGN_ANTIHERO);
         antagonist = Find_Movie_Character(genre, antagonistview, CHARACTERROLE_MAJORANTAGONIST, CHARACTERALIGN_ANTIVILLAIN, CHARACTERALIGN_VILLAIN);
         henchman = Find_Movie_Character(genre, protagonistview, CHARACTERROLE_PROTAGONIST_HENCHMAN, CHARACTERALIGN_ANTIVILLAIN, CHARACTERALIGN_VILLAIN);
         plovechance = 50;
         slovechance = 25;
         alovechance = 25;
         hlovechance = 25;
         pgood = CHARACTERALIGN_HERO;
         pevil = CHARACTERALIGN_ANTIHERO;
         sgood = CHARACTERALIGN_HERO;
         sevil = CHARACTERALIGN_ANTIHERO;
         agood = CHARACTERALIGN_ANTIVILLAIN;
         aevil = CHARACTERALIGN_VILLAIN;
         hgood = CHARACTERALIGN_ANTIVILLAIN;
         hevil = CHARACTERALIGN_VILLAIN;
         break;
      case ALIGN_MODERATE:
         protagonist = Find_Movie_Character(genre, protagonistview, CHARACTERROLE_PROTAGONIST_HENCHMAN, CHARACTERALIGN_HERO, CHARACTERALIGN_ANTIHERO);
         sidekick = Find_Movie_Character(genre, antagonistview, CHARACTERROLE_SIDEKICK, CHARACTERALIGN_HERO, CHARACTERALIGN_ANTIVILLAIN);
         antagonist = Find_Movie_Character(genre, antagonistview, CHARACTERROLE_MAJORANTAGONIST, CHARACTERALIGN_ANTIVILLAIN, CHARACTERALIGN_VILLAIN);
         henchman = Find_Movie_Character(genre, protagonistview, CHARACTERROLE_PROTAGONIST_HENCHMAN, CHARACTERALIGN_ANTIVILLAIN, CHARACTERALIGN_VILLAIN);
         plovechance = 50;
         slovechance = 25;
         alovechance = 25;
         hlovechance = 50;
         pgood = CHARACTERALIGN_HERO;
         pevil = CHARACTERALIGN_ANTIHERO;
         sgood = CHARACTERALIGN_HERO;
         sevil = CHARACTERALIGN_ANTIVILLAIN;
         agood = CHARACTERALIGN_ANTIVILLAIN;
         aevil = CHARACTERALIGN_VILLAIN;
         hgood = CHARACTERALIGN_ANTIVILLAIN;
         hevil = CHARACTERALIGN_VILLAIN;
         break;
      case ALIGN_CONSERVATIVE:
         protagonist = Find_Movie_Character(genre, protagonistview, CHARACTERROLE_PROTAGONIST_HENCHMAN, CHARACTERALIGN_ANTIHERO, CHARACTERALIGN_ANTIHERO);
         sidekick = Find_Movie_Character(genre, antagonistview, CHARACTERROLE_SIDEKICK, CHARACTERALIGN_HERO, CHARACTERALIGN_VILLAIN);
         antagonist = Find_Movie_Character(genre, antagonistview, CHARACTERROLE_MAJORANTAGONIST, CHARACTERALIGN_ANTIHERO, CHARACTERALIGN_VILLAIN);
         henchman = Find_Movie_Character(genre, protagonistview, CHARACTERROLE_PROTAGONIST_HENCHMAN, CHARACTERALIGN_ANTIVILLAIN, CHARACTERALIGN_VILLAIN);
         plovechance = 25;
         slovechance = 25;
         alovechance = 25;
         hlovechance = 25;
         pgood = CHARACTERALIGN_ANTIHERO;
         pevil = CHARACTERALIGN_ANTIHERO;
         sgood = CHARACTERALIGN_HERO;
         sevil = CHARACTERALIGN_VILLAIN;
         agood = CHARACTERALIGN_ANTIVILLAIN;
         aevil = CHARACTERALIGN_VILLAIN;
         hgood = CHARACTERALIGN_ANTIHERO;
         hevil = CHARACTERALIGN_VILLAIN;
         break;
      case ALIGN_ARCHCONSERVATIVE:
         protagonist = Find_Movie_Character(genre, protagonistview, CHARACTERROLE_PROTAGONIST_HENCHMAN, CHARACTERALIGN_ANTIVILLAIN, CHARACTERALIGN_VILLAIN);
         sidekick = Find_Movie_Character(genre, antagonistview, CHARACTERROLE_SIDEKICK, CHARACTERALIGN_ANTIVILLAIN, CHARACTERALIGN_VILLAIN);
         antagonist = Find_Movie_Character(genre, antagonistview, CHARACTERROLE_MAJORANTAGONIST, CHARACTERALIGN_HERO, CHARACTERALIGN_ANTIHERO);
         henchman = Find_Movie_Character(genre, protagonistview, CHARACTERROLE_PROTAGONIST_HENCHMAN, CHARACTERALIGN_HERO, CHARACTERALIGN_ANTIHERO);
         plovechance = 50;
         slovechance = 50;
         alovechance = 0;
         hlovechance = 0;
         pgood = CHARACTERALIGN_VILLAIN;
         pevil = CHARACTERALIGN_VILLAIN;
         sgood = CHARACTERALIGN_ANTIVILLAIN;
         sevil = CHARACTERALIGN_VILLAIN;
         agood = CHARACTERALIGN_HERO;
         aevil = CHARACTERALIGN_ANTIHERO;
         hgood = CHARACTERALIGN_HERO;
         hevil = CHARACTERALIGN_HERO;
         break;
      case ALIGN_STALINIST:
         protagonist = Find_Movie_Character(genre, protagonistview, CHARACTERROLE_PROTAGONIST_HENCHMAN, CHARACTERALIGN_HERO, CHARACTERALIGN_ANTIHERO);
         sidekick = Find_Movie_Character(genre, antagonistview, CHARACTERROLE_SIDEKICK, CHARACTERALIGN_HERO, CHARACTERALIGN_VILLAIN);
         antagonist = Find_Movie_Character(genre, antagonistview, CHARACTERROLE_MAJORANTAGONIST, CHARACTERALIGN_ANTIVILLAIN, CHARACTERALIGN_VILLAIN);
         henchman = Find_Movie_Character(genre, protagonistview, CHARACTERROLE_PROTAGONIST_HENCHMAN, CHARACTERALIGN_ANTIHERO, CHARACTERALIGN_VILLAIN);
         plovechance = 75;
         slovechance = 25;
         alovechance = 50;
         hlovechance = 25;
         pgood = CHARACTERALIGN_HERO; //But will turn evil later
         pevil = CHARACTERALIGN_HERO;
         sgood = CHARACTERALIGN_ANTIHERO;
         sevil = CHARACTERALIGN_ANTIVILLAIN;
         agood = CHARACTERALIGN_ANTIVILLAIN;
         aevil = CHARACTERALIGN_VILLAIN;
         hgood = CHARACTERALIGN_ANTIHERO;
         hevil = CHARACTERALIGN_VILLAIN;
         break;
      default:
         addstr("Narrate_Movie_Events: movie alignment ");
         addstr(alignment);
         addstr(" bad!");
         getch();
         break;
   }
   
   //Some genres have more lovers for various characters
   switch (genre)
   {
      case GENRE_ACTION:
         plovechance += 50;
         hlovechance += 25;
         break;
      case GENRE_ADVENTURE:
      case GENRE_MYSTERY:
         plovechance += 25;
         break;
      case GENRE_COMEDY:
      case GENRE_FANTASY:
         plovechance += 50;
         slovechance += 25;
         break;
      case GENRE_DISASTER:
      case GENRE_WESTERN:
         break;
      case GENRE_DRAMA:
         plovechance -= 25;
         alovechance -= 25;
         break;
      case GENRE_HORROR:
      case GENRE_MONSTER:
         plovechance += 25;
         alovechance -= 50;
         break;
      case GENRE_MARTIALARTS:
         plovechance += 25;
         hlovechance += 25;
         slovechance += 25;
         break;
      case GENRE_NOIR:
         plovechance += 25;
         break;
      case GENRE_PORNOGRAPHY:
         plovechance += 75;
         hlovechance += 50;
         slovechance += 75;
         alovechance += 25;
         break;
      case GENRE_ROMANCE:
         plovechance += 100;
         hlovechance += 50;
         slovechance += 50;
         alovechance += 25;
         break;
      case GENRE_SCIFI:
      case GENRE_SPACEOPERA:
         plovechance += 25;
         slovechance += 25;
         break;
      case GENRE_SPY:
         plovechance += 50;
         break;
      case GENRE_SUPERHERO:
         plovechance += 25;
         slovechance += 50;
         break;
      case GENRE_WAR:
         slovechance += 25;
         break;
      default:
         addstr("Narrate_Movie_Events(): genere ");
         addstr(genre);
         addstr(" not recognized");
         getch();
         break;
   }
   
   //And some views...
   switch (protagonistview)
   {
      case VIEW_GAY:
      case VIEW_TERRAVITAE:
         if ((movieactors[protagonist]->alignment == CHARACTERALIGN_HERO) || (movieactors[protagonist]->alignment == CHARACTERALIGN_ANTIHERO))
            plovechance = 100;
         break;
      default:
         break;
   }
   switch (antagonistview)
   {
      case VIEW_SEXUALFREEDOM:
      case VIEW_GAY:
         if ((movieactors[sidekick]->alignment == CHARACTERALIGN_HERO) || (movieactors[sidekick]->alignment == CHARACTERALIGN_ANTIHERO))
            slovechance = 100;
         if ((movieactors[antagonist]->alignment == CHARACTERALIGN_HERO) || (movieactors[antagonist]->alignment == CHARACTERALIGN_ANTIHERO) || (movieactors[antagonist]->alignment == CHARACTERALIGN_ANTIVILLAIN))
            alovechance = 100;
      default:
         break;
   }
   
   
   //Add lovers if necessary, and mark if we need to name them.
   if ((movieactors[protagonist]->lover < 0) && (LCSrandom(100) < plovechance))
   {
      movieactors[protagonist]->lover = Assign_Lover_To_Movie_Character(protagonist);
      pnewlover = 1;
   }
   if ((movieactors[sidekick]->lover < 0) && (LCSrandom(100) < slovechance))
   {
      movieactors[sidekick]->lover = Assign_Lover_To_Movie_Character(sidekick);
      snewlover = 1;
   }
   if ((movieactors[antagonist]->lover < 0) && (LCSrandom(100) < alovechance))
   {
      movieactors[antagonist]->lover = Assign_Lover_To_Movie_Character(antagonist);
      anewlover = 1;
   }
   if ((movieactors[henchman]->lover < 0) && (LCSrandom(100) < hlovechance))
   {
      movieactors[henchman]->lover = Assign_Lover_To_Movie_Character(henchman);
      hnewlover = 1;
   }
    
   
   //Narration - getch() is at the end if (canseethings), so can simply add text without worrying
   //Phase I - alignments and alignment changes
   describe_movie_character_role(movieactors[protagonist], pgood, pevil, 0); //0 is for protagonist, not henchman
   describe_movie_character_role(movieactors[sidekick], sgood, sevil, 0); //0 is for protagonist, not henchman
   describe_movie_character_role(movieactors[antagonist], agood, aevil, 1); //1 is for henchman, not protagonist
   describe_movie_character_role(movieactors[henchman], hgood, hevil, 1); //1 is for henchman, not protagonist
   
   //Phase II - lover acquisition and announcement
   if (pnewlover || (movieactors[protagonist]->lover >= 0))
   {
      addstr(movieactors[protagonist]->Name, gamelog);
      if (pnewlover)
         addstr(" gains a ", gamelog);
      else
         addstr(" has a ", gamelog);
      strcpy(LoverType, lover_type_name(movieactors[protagonist]->lover));
      addstr(LoverType, gamelog);
      addstr(" named ", gamelog);
      addstr(movieactors[movieactors[protagonist]->lover]->Name, gamelog);
      addstr(". ", gamelog);
   }
   if (snewlover || (movieactors[sidekick]->lover >= 0))
   {
      addstr(movieactors[sidekick]->Name, gamelog);
      if (snewlover)
         addstr(" gains a ", gamelog);
      else
         addstr(" has a ", gamelog);
      strcpy(LoverType, lover_type_name(movieactors[sidekick]->lover));
      addstr(LoverType, gamelog);
      addstr(" named ", gamelog);
      addstr(movieactors[movieactors[sidekick]->lover]->Name, gamelog);
      addstr(". ", gamelog);
   }
   if (anewlover || (movieactors[antagonist]->lover >= 0))
   {
      addstr(movieactors[antagonist]->Name, gamelog);
      if (anewlover)
         addstr(" gains a ", gamelog);
      else
         addstr(" has a ", gamelog);
      strcpy(LoverType, lover_type_name(movieactors[antagonist]->lover));
      addstr(LoverType, gamelog);
      addstr(" named ", gamelog);
      addstr(movieactors[movieactors[antagonist]->lover]->Name, gamelog);
      addstr(". ", gamelog);
   }
   if (hnewlover || (movieactors[henchman]->lover >= 0))
   {
      addstr(movieactors[henchman]->Name, gamelog);
      if (hnewlover)
         addstr(" gains a ", gamelog);
      else
         addstr(" has a ", gamelog);
      strcpy(LoverType, lover_type_name(movieactors[henchman]->lover));
      addstr(LoverType, gamelog);
      addstr(" named ", gamelog);
      addstr(movieactors[movieactors[henchman]->lover]->Name, gamelog);
      addstr(". ", gamelog);
   }
    
    //Display what we have here
    getch();
               
   //Phase III - who lives and who dies
    randomint = movieactors.size();
    Survival = (int*) calloc(randomint, sizeof(int));
    /*
     Survival value key:
     -1 - already dead in a previous movie; obviously cannot die in this movie (not even superhero movies allow resurrections!)
     0 - died in this movie
     1 - present in this movie, but survived. Everyone of appropriate genre and view will be present.
     2 - not in this movie because genre and/or view does not match.
     */
    
    for (i = 0; i < movieactors.size(); i++)
    {
        Survival[i] = 2;
        
        if (movieactors[i]->alive == 0)
            Survival[i] = -1;
        else if (movieactors[i]->genre == genre)
        {
            if (movieactors[i]->preferredrole == CHARACTERROLE_LOVEINTEREST)
                randomint = movieactors[i]->lover;
            else
                randomint = i;
            
            if (randomint < 0)
            {
                addstr("Narrate_Movie_Events: lover ");
                addstr(randomint);
                addstr(" of movie character ");
                addstr(movieactors[i]->Name);
                addstr(" (");
                addstr(i);
                addstr(") nonexistent.");
                getch();
                exit(1);
            }
            
            
            if ((find_movie_character_source_role(randomint) == CHARACTERROLE_PROTAGONIST_HENCHMAN) && (movieactors[randomint]->issue == protagonistview))
                Survival[i] = 1;
            else if ((find_movie_character_source_role(randomint) == CHARACTERROLE_MAJORANTAGONIST) && (movieactors[randomint]->issue == antagonistview))
                Survival[i] = 1;
            else if ((find_movie_character_source_role(randomint) == CHARACTERROLE_SIDEKICK) && (movieactors[randomint]->issue == antagonistview))
                Survival[i] = 1;
        }
        
        if (Survival[i] == 1)
        {
            deathchance = 0;
            
            //The more liberal the movie, the more likely heroes are to live and villains to die, and vice-versa.
            switch (alignment)
            {
                case ALIGN_ELITELIBERAL:
                case ALIGN_LIBERAL:
                case ALIGN_MODERATE:
                case ALIGN_CONSERVATIVE:
                case ALIGN_ARCHCONSERVATIVE:
                    deathchance = 4 + (alignment * (movieactors[i]->alignment - CHARACTERALIGN_ANTIHERO));
                    break;
                case ALIGN_STALINIST:
                    deathchance = 8;
                    break;
            }
            
            switch (movieactors[i]->preferredrole)
            {
                case CHARACTERROLE_PROTAGONIST_HENCHMAN: break;
                case CHARACTERROLE_MAJORANTAGONIST:
                    if (alignment == ALIGN_STALINIST)
                        deathchance += 2;
                    else
                        deathchance += (alignment * (movieactors[i]->alignment - CHARACTERALIGN_ANTIHERO));
                    break;
                case CHARACTERROLE_SIDEKICK:
                    if (alignment == ALIGN_STALINIST)
                        deathchance += 2;
                    else
                        deathchance = (deathchance + 4) / 2;
                    break;
                case CHARACTERROLE_LOVEINTEREST:
                    if (alignment == ALIGN_STALINIST)
                        deathchance += 3;
                    else
                        deathchance -= alignment;
                    break;
            }
            
            //More important movies have higher chances
            deathchance *= 4 + impact;
            
            //Major characters more likely to bite it
            if ((i == protagonist) || (i == henchman) || (i == sidekick) || (i == antagonist) || (i == movieactors[protagonist]->lover) || (i == movieactors[henchman]->lover) || (i == movieactors[sidekick]->lover) || (i == movieactors[antagonist]->lover))
                deathchance *= 4;
            if ((alignment == ALIGN_STALINIST) && (i == protagonist))
                deathchance /= 16;
            
            if (LCSrandom(deathchance + 112) < deathchance) //4 * (10 + 4) * 4 / 2 = 112
                Survival[i] = 0;
        }
    }
    
    //Clear the screen to print the deaths.
    erase();
   
   //Phase IV - tally up the dead
    for (i = 0, y = 2; i < movieactors.size(); i++)
    {
        if (Survival[i] == 0)
        {
            move(y, 0);
            if (movieactors[i]->lover < 0)
                Kill_Movie_Character(i, 0, alignment);
            else if (Survival[movieactors[i]->lover] == 0)
                Kill_Movie_Character(i, 0, alignment);
            else
                Kill_Movie_Character(i, 1, alignment);
            y += 2;
        }
        
        if (y == 22)
        {
            y = 0;
            getch();
            erase();
        }
    }
    
    if (y > 2)
        getch();
   
   if ((alignment == ALIGN_STALINIST) && Survival[protagonist])
   {
      move (20, 0);
      addstr(" By the end of the film, ", gamelog);
      addstr(movieactors[protagonist]->Name, gamelog);
      addstr(" has become just as evil as ", gamelog);
      addstr(movieactors[antagonist]->Name, gamelog);
      addstr(".", gamelog);
      movieactors[protagonist]->alignment = CHARACTERALIGN_VILLAIN;
       
       if (canseethings)
          getch();
   }
    
    
    //Some characters can have multiple lovers. Handle them here.
    for (i = 0; i < movieactors.size(); i++)
    {
        if (movieactors[i]->preferredrole == CHARACTERROLE_LOVEINTEREST)
        {
            if (movieactors[i]->alive)
            {
                if (movieactors[i]->lover >= 0)
                {
                    if (movieactors[movieactors[i]->lover]->alive == 0)
                    {
                        //If my deceased lover had a preferred role that wasn't being themself love interest of yet someone else, I take up my deceased lover's role.
                        if (movieactors[movieactors[i]->lover]->preferredrole != CHARACTERROLE_LOVEINTEREST)
                            movieactors[i]->preferredrole = movieactors[movieactors[i]->lover]->preferredrole;
                        //If they were a love interest of someone else, I become a sidekick.
                        else
                            movieactors[i]->preferredrole = CHARACTERROLE_SIDEKICK;
                    }
                }
            }
        }
    }
   
   gamelog.newline();
   

   
    //Housekeeping
    free(Survival);
}


/*Selects a random view appropriate for its genre*/
int random_movie_view_by_genre(int genre)
{
   switch (genre)
   {
      case GENRE_ACTION:
         switch (LCSrandom(7))
      {
         case 0: return VIEW_CEOSALARY;
         case 1: return VIEW_CORPORATECULTURE;
         case 2: return VIEW_DRUGS;
         case 3: return VIEW_ELECTIONS;
         case 4: return VIEW_GUNCONTROL;
         case 5: return VIEW_JUSTICES;
         case 6: return VIEW_POLICEBEHAVIOR;
      }
      case GENRE_ADVENTURE:
         switch (LCSrandom(7))
      {
         case 0: return VIEW_AMERINDIANS;
         case 1: return VIEW_BIODIVERSITY;
         case 2: return VIEW_FREESPEECH;
         case 3: return VIEW_MILITARY;
         case 4: return VIEW_RELIGION;
         case 5: return VIEW_TERRAVITAE;
         case 6: return VIEW_IMMIGRATION;
      }
      case GENRE_COMEDY:
         switch (LCSrandom(7))
      {
         case 0: return VIEW_CEOSALARY;
         case 1: return VIEW_ELECTIONS;
         case 2: return VIEW_JUSTICES;
         case 3: return VIEW_TAXES;
         case 4: return VIEW_WOMEN;
         case 5: return VIEW_LIBERALCRIMESQUAD;
         case 6: return VIEW_CONSERVATIVECRIMESQUAD;
      }
      case GENRE_DISASTER:
         switch (LCSrandom(9))
      {
         case 0: return VIEW_CORPORATECULTURE;
         case 1: return VIEW_CEOSALARY;
         case 2: return VIEW_TAXES;
         case 3: return VIEW_POLLUTION;
         case 4: return VIEW_AMRADIO;
         case 5: return VIEW_CABLENEWS;
         case 6: return VIEW_POLICEBEHAVIOR;
          case 7: return VIEW_SUPERHUMANS;
          case 8: return VIEW_NUCLEARPOWER;
      }
      case GENRE_DRAMA:
         switch (LCSrandom(8))
      {
         case 0: return VIEW_AMERINDIANS;
         case 1: return VIEW_CIVILRIGHTS;
         case 2: return VIEW_DEATHPENALTY;
         case 3: return VIEW_FREESPEECH;
         case 4: return VIEW_GAY;
         case 5: return VIEW_SWEATSHOPS;
         case 6: return VIEW_WOMEN;
         case 7: return VIEW_PRISONS;
      }
      case GENRE_FANTASY:
         switch (LCSrandom(6))
      {
         case 0: return VIEW_AMERINDIANS;
         case 1: return VIEW_BIODIVERSITY;
         case 2: return VIEW_POLLUTION;
         case 3: return VIEW_RELIGION;
         case 4: return VIEW_SUPERHUMANS;
         case 5: return VIEW_PATRIOTISM;
      }
      case GENRE_HORROR:
         switch (LCSrandom(8))
      {
         case 0: return VIEW_ANIMALRESEARCH;
         case 1: return VIEW_FOOD;
         case 2: return VIEW_GENETICS;
         case 3: return VIEW_NUCLEARPOWER;
         case 4: return VIEW_POLLUTION;
         case 5: return VIEW_RELIGION;
         case 6: return VIEW_SUPERHUMANS;
         case 7: return VIEW_TORTURE;
      }
      case GENRE_MARTIALARTS:
         switch (LCSrandom(9))
      {
         case 0: return VIEW_ATHLETICS;
         case 1: return VIEW_DRUGS;
         case 2: return VIEW_IMMIGRATION;
         case 3: return VIEW_CIVILRIGHTS;
         case 4: return VIEW_SUPERHUMANS;
         case 5: return VIEW_WOMEN;
         case 6: return VIEW_SEXUALFREEDOM;
         case 7: return VIEW_RELIGION;
      }
      case GENRE_MONSTER:
         switch (LCSrandom(8))
      {
         case 0: return VIEW_GENETICS;
         case 1: return VIEW_SUPERHUMANS;
         case 2: return VIEW_FOOD;
         case 3: return VIEW_POLLUTION;
         case 4: return VIEW_BIODIVERSITY;
         case 5: return VIEW_RELIGION;
         case 6: return VIEW_GUNCONTROL;
         case 7: return VIEW_ANIMALRESEARCH;
      }
      case GENRE_MYSTERY:
         switch (LCSrandom(5))
      {
         case 0: return VIEW_ATHLETICS;
         case 1: return VIEW_FOOD;
         case 2: return VIEW_GAY;
         case 3: return VIEW_GUNCONTROL;
         case 4: return VIEW_TAXES;
      }
      case GENRE_NOIR:
         switch (LCSrandom(10))
      {
         case 0: return VIEW_GAY;
         case 1: return VIEW_POLICEBEHAVIOR;
         case 2: return VIEW_POLLUTION;
         case 3: return VIEW_WOMEN;
         case 4: return VIEW_DEATHPENALTY;
         case 5: return VIEW_JUSTICES;
         case 6: return VIEW_SWEATSHOPS;
         case 7: return VIEW_PRISONS;
         case 8: return VIEW_DRUGS;
         case 9: return VIEW_ELECTIONS;
      }
      case GENRE_PORNOGRAPHY:
         switch (LCSrandom(6))
      {
         case 0: return VIEW_ATHLETICS;
         case 1: return VIEW_CIVILRIGHTS;
         case 2: return VIEW_FREESPEECH;
         case 3: return VIEW_GAY;
         case 4: return VIEW_SEXUALFREEDOM;
         case 5: return VIEW_WOMEN;
      }
      case GENRE_ROMANCE:
         switch (LCSrandom(5))
      {
         case 0: return VIEW_CIVILRIGHTS;
         case 1: return VIEW_GAY;
         case 2: return VIEW_SEXUALFREEDOM;
         case 3: return VIEW_TAXES;
         case 4: return VIEW_WOMEN;
      }
      case GENRE_SCIFI:
         switch (LCSrandom(9))
      {
         case 0: return VIEW_FREESPEECH;
         case 1: return VIEW_GENETICS;
         case 2: return VIEW_NUCLEARPOWER;
         case 3: return VIEW_INTELLIGENCE;
         case 4: return VIEW_SUPERHUMANS;
         case 5: return VIEW_ANIMALRESEARCH;
         case 6: return VIEW_CABLENEWS;
          case 7: return VIEW_LIBERALCRIMESQUADPOS;
          case 8: return VIEW_POLLUTION;
      }
      case GENRE_SPACEOPERA:
         switch (LCSrandom(7))
      {
         case 0: return VIEW_CIVILRIGHTS;
         case 1: return VIEW_ELECTIONS;
         case 2: return VIEW_MILITARY;
         case 3: return VIEW_RELIGION;
         case 4: return VIEW_UNITEDNATIONS;
         case 5: return VIEW_LIBERALCRIMESQUADPOS;
         case 6: return VIEW_CONSERVATIVECRIMESQUAD;
      }
      case GENRE_SPY:
         switch (LCSrandom(10))
      {
         case 0: return VIEW_CORPORATECULTURE;
         case 1: return VIEW_MILITARY;
         case 2: return VIEW_NUCLEARPOWER;
         case 3: return VIEW_PATRIOTISM;
         case 4: return VIEW_INTELLIGENCE;
         case 5: return VIEW_CEOSALARY;
         case 6: return VIEW_UNITEDNATIONS;
         case 7: return VIEW_TORTURE;
         case 8: return VIEW_LIBERALCRIMESQUAD;
         case 9: return VIEW_TERRAVITAE;
      }
      case GENRE_SUPERHERO:
         switch (LCSrandom(9))
      {
         case 0: return VIEW_AMRADIO;
         case 1: return VIEW_DRUGS;
         case 2: return VIEW_MILITARY;
         case 3: return VIEW_NUCLEARPOWER;
         case 4: return VIEW_PATRIOTISM;
         case 5: return VIEW_POLLUTION;
         case 6: return VIEW_SUPERHUMANS;
         case 7: return VIEW_GENETICS;
         case 8: return VIEW_GUNCONTROL;
      }
      case GENRE_WAR:
         switch (LCSrandom(7))
      {
         case 0: return VIEW_GAY;
         case 1: return VIEW_MILITARY;
         case 2: return VIEW_PATRIOTISM;
         case 3: return VIEW_WOMEN;
         case 4: return VIEW_UNITEDNATIONS;
         case 5: return VIEW_LIBERALCRIMESQUAD;
         case 6: return VIEW_CONSERVATIVECRIMESQUAD;
      }
      case GENRE_WESTERN:
         switch (LCSrandom(9))
      {
         case 0: return VIEW_AMERINDIANS;
         case 1: return VIEW_ANIMALRESEARCH;
         case 2: return VIEW_CEOSALARY;
         case 3: return VIEW_POLICEBEHAVIOR;
         case 4: return VIEW_SEXUALFREEDOM;
         case 5: return VIEW_PRISONS;
         case 6: return VIEW_DEATHPENALTY;
         case 7: return VIEW_GUNCONTROL;
         case 8: return VIEW_JUSTICES;
      }
      default:
         addstr("random_movie_view_by_genre: genre ");
         addstr(genre);
         addstr(" not found");
         getch();
         exit(1);
   }
}


/* Movies.cpp - Finds the initial role (protagonist, sidekick, antagonist) of a possible lover movie character */
int find_movie_character_source_role(int focalcharacter)
{
    int i;
    
    if (movieactors[focalcharacter]->preferredrole != CHARACTERROLE_LOVEINTEREST)
        return movieactors[focalcharacter]->preferredrole;
    else if (movieactors[focalcharacter]->lover < 0)
    {
        addstr("find_movie_character_source_role: movie character ");
        addstr(movieactors[focalcharacter]->Name);
        addstr(" is marked as a lover but has no love interest!");
        getch();
        exit(1);
    }
    else
        return find_movie_character_source_role(movieactors[focalcharacter]->lover);
}


/* Movies.cpp - Applies the results of a movie to all revolutionary armies in play */
void movie_impact_armies(Movie *Film)
{
    int protlaw = -1, setlaw = -1, protmultiplier = 0, setmultiplier = 0, factionimpact = 0;
    
    protlaw = get_law_from_view(Film->protagonistview);
    setlaw = get_law_from_view(Film->antagonistview);
    
    for (int a = 0; a < revolutionary_armies.size(); a++)
    {
        if (revolutionary_armies[a]->MovieViews[Film->protagonistview])
            protmultiplier = 4;
        else
            protmultiplier = 1;
        
        if (revolutionary_armies[a]->MovieViews[Film->antagonistview])
            setmultiplier = 4;
        else
            setmultiplier = 1;
        
        if (Film->impactalignment == ALIGN_STALINIST)
        {
            if (stalinview(protlaw, true))
                factionimpact += (2 - abs(revolutionary_armies[a]->Laws[protlaw] - ALIGN_ELITELIBERAL)) * protmultiplier;
            else
                factionimpact += (2 - abs(revolutionary_armies[a]->Laws[protlaw] - ALIGN_ARCHCONSERVATIVE)) * protmultiplier;
            
            if (stalinview(setlaw, true))
                factionimpact += (2 - abs(revolutionary_armies[a]->Laws[setlaw] - ALIGN_ELITELIBERAL)) * setmultiplier;
            else
                factionimpact += (2 - abs(revolutionary_armies[a]->Laws[setlaw] - ALIGN_ARCHCONSERVATIVE)) * setmultiplier;
        }
        else
        {
            factionimpact += (2 - abs(revolutionary_armies[a]->Laws[protlaw] - Film->impactalignment)) * protmultiplier;
            factionimpact += (2 - abs(revolutionary_armies[a]->Laws[setlaw] - Film->impactalignment)) * setmultiplier;
        }
        
        revolutionary_armies[a]->strength += (factionimpact * Film->impactquality) / 4;
    }
}


/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/

