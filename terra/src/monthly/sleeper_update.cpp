/*
This file is part of Liberal Crime Squad.                                           //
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

/* monthly - sleeper behavior */

#include <externs.h>

/**********************************************************************
** *JDS*
** ----- The sleeper system has been completely reworked.
** - Sleepers no longer directly influence the issues. They now affect
** the broad "liberal power" stats across many issues, which are used
** as a kind of monthly liberal roll akin to AM Radio and Cable News.
** - Each sleeper can affect one or more issue, throwing their power
** into the "abstracted debate" on that issue.
** - After all of the sleepers have contributed to the liberal power
** stats, a roll is made on each issue to see whether the liberals
** make background progress on those issues.
** - Several sleepers have special abilities. Lawyers and Judges, as
** always, can aid your people in the legal system. Police officers,
** corporate managers, CEOs, and agents can all now leak secret
** documents of the appropriate types, and they will make a check
** each month. This will only happen if the homeless shelter is not
** under siege, and "canseethings" is enabled (eg, you're not in prison
** or disbanded or some other situation where your sleeper can't get
** in touch with anyone in your squad).
** - News Anchors and Radio Personalities remain the two most powerful
** sleepers.
**********************************************************************/
void sleepereffect(Creature &cr,char &clearformess,char canseethings,int (&libpower)[VIEWNUM])
{
   if(disbanding)cr.activity.type = ACTIVITY_SLEEPER_LIBERAL;
   int infiltrate = 1;

   switch(cr.activity.type)
   {
      case ACTIVITY_SLEEPER_LIBERAL:
         sleeper_influence(cr,clearformess,canseethings,libpower);
         cr.infiltration-=0.02f;
         break;
      case ACTIVITY_SLEEPER_EMBEZZLE:
         sleeper_embezzle(cr,clearformess,canseethings,libpower);
         break;
      case ACTIVITY_SLEEPER_STEAL:
         sleeper_steal(cr,clearformess,canseethings,libpower);
         infiltrate = 0;
         break;
      case ACTIVITY_SLEEPER_RECRUIT:
         sleeper_recruit(cr,clearformess,canseethings,libpower);
         break;
      case ACTIVITY_SLEEPER_MARRY:
         sleeper_marry(cr,clearformess,canseethings,libpower);
         break;
      case ACTIVITY_SLEEPER_SPY:
         sleeper_spy(cr,clearformess,canseethings,libpower);
         break;
      case ACTIVITY_SLEEPER_SCANDAL:
         sleeper_scandal(cr,clearformess,canseethings,libpower);
         break;
      case ACTIVITY_NONE:
      case ACTIVITY_SLEEPER_JOINLCS:
      default:
         break;
   }

   if(infiltrate) cr.infiltration+=LCSrandom(8)*0.01f-0.02f;

   if(cr.infiltration>=1)
      cr.infiltration=1;
   if(cr.infiltration<=0)
      cr.infiltration=0;
}


/*********************************
**
**   SLEEPERS INFLUENCING
**     PUBLIC OPINION
**
**********************************/
void sleeper_influence(Creature &cr,char &clearformess,char canseethings,int (&libpower)[VIEWNUM])
{
   int power=(cr.get_attribute(ATTRIBUTE_CHARISMA,true)+
              cr.get_attribute(ATTRIBUTE_HEART,true)+
              cr.get_attribute(ATTRIBUTE_INTELLIGENCE,true)+
              cr.get_skill(SKILL_PERSUASION));
   
   int i = 0, j = 0, lobby_power = 0;
   
   int genrelist[GENRENUM], transferpower[VIEWNUM];
   for (i = 0; i < GENRENUM; i++)
      genrelist[i] = 0;
   for (i = 0; i < VIEWNUM; i++)
   {
      transferpower[i] = 0;
   }

   // Profession specific skills
   switch(cr.type)
   {
      case CREATURE_CRITIC_ART:
         power+=cr.get_skill(SKILL_WRITING);
      case CREATURE_PAINTER:
      case CREATURE_SCULPTOR:
         power+=cr.get_skill(SKILL_ART);
         break;
      case CREATURE_CRITIC_MUSIC:
         power+=cr.get_skill(SKILL_WRITING);
      case CREATURE_MUSICIAN:
         power+=cr.get_skill(SKILL_MUSIC);
         break;
      case CREATURE_AUTHOR:
      case CREATURE_JOURNALIST:
         power+=cr.get_skill(SKILL_WRITING);
         break;
      case CREATURE_JUDGE_CONSERVATIVE:
         power+=cr.get_skill(SKILL_WRITING);
      case CREATURE_LAWYER:
         power+=cr.get_skill(SKILL_LAW);
         break;
      case CREATURE_SCIENTIST_LABTECH:
       case CREATURE_SCIENTIST_EMINENT:
       case CREATURE_GRADUATESTUDENT:
       case CREATURE_COLLEGESTUDENT:
         power+=cr.get_skill(SKILL_SCIENCE);
         break;
      case CREATURE_CORPORATE_CEO:
      case CREATURE_CORPORATE_MANAGER:
         power+=cr.get_skill(SKILL_BUSINESS);
         break;
      case CREATURE_PRIEST:
      case CREATURE_NUN:
         power+=cr.get_skill(SKILL_RELIGION);
         break;
      case CREATURE_EDUCATOR:
         power+=cr.get_skill(SKILL_PSYCHOLOGY);
      case CREATURE_GROOM:
      case CREATURE_BRIDE:
         power+=cr.get_skill(SKILL_SEDUCTION);
         break;
      case CREATURE_TEACHER:
      case CREATURE_YOGAINSTRUCTOR:
         power+=cr.get_skill(SKILL_TEACHING);
         break;
       case CREATURE_SUPERHERO:
       case CREATURE_SUPERCRIMINAL:
         power += cr.get_skill(SKILL_POWERS) + cr.get_skill(SKILL_MAGIC);
         break;
       case CREATURE_ATHLETE:
       case CREATURE_CHEERLEADER:
           power+=cr.get_skill(SKILL_DODGE);
           break;
       default: break;
   }
   
   //Lobby power is independent of super-ness for sleepers
   lobby_power = power;
   adjust_lobby_influence(cr.type, lobby_power / 10);

   // Adjust power for super sleepers
   switch(cr.type)
   {
       case CREATURE_CORPORATE_CEO:
       case CREATURE_POLITICIAN:
       case CREATURE_SCIENTIST_EMINENT:
          power*=20;
          break;
       case CREATURE_DEATHSQUAD:
       case CREATURE_EDUCATOR:
       case CREATURE_MILITARYOFFICER:
          power*=6;
          break;
       case CREATURE_ACTOR:
       case CREATURE_DIRECTOR:
       case CREATURE_GANGUNIT:
       case CREATURE_MILITARYPOLICE:
       case CREATURE_SEAL:
          power*=4;
          break;
       case CREATURE_COLLEGESTUDENT:
          power *= 1;
            break;
       default:
          power*=2;
          break;
    }

   power=static_cast<int>(power*cr.infiltration);

   switch(cr.type)
   {
      /* Radio Personalities and News Anchors subvert Conservative news stations by
         reducing their audience and twisting views on the issues. As their respective
         media establishments become marginalized, so does their influence. */
      case CREATURE_RADIOPERSONALITY:
         change_public_opinion(VIEW_AMRADIO,1);
         for(int i=0;i<VIEWNUM-4;i++)
         {
            transferpower[i]+=power*(100-attitude[VIEW_AMRADIO])/100;
         }
         break;
      case CREATURE_NEWSANCHOR:
         change_public_opinion(VIEW_CABLENEWS,1);
         for(int i=0;i<VIEWNUM-4;i++)
         {
            transferpower[i]+=power*(100-attitude[VIEW_CABLENEWS])/100;
         }
         break;
      /* Cultural leaders block - influences cultural issues */
      case CREATURE_PRIEST:
      case CREATURE_NUN:
      case CREATURE_PAINTER:
      case CREATURE_SCULPTOR:
      case CREATURE_AUTHOR:
      case CREATURE_JOURNALIST:
      case CREATURE_PSYCHOLOGIST:
      case CREATURE_MUSICIAN:
      case CREATURE_CRITIC_ART:
      case CREATURE_CRITIC_MUSIC:
      case CREATURE_ACTOR:
      case CREATURE_TEACHER:
      case CREATURE_DIRECTOR:
         transferpower[VIEW_WOMEN]+=power;
         transferpower[VIEW_SEXUALFREEDOM]+=power;
         transferpower[VIEW_CIVILRIGHTS]+=power;
         transferpower[VIEW_GAY]+=power;
         transferpower[VIEW_FREESPEECH]+=power;
         transferpower[VIEW_DRUGS]+=power;
         transferpower[VIEW_IMMIGRATION]+=power;
         transferpower[VIEW_RELIGION]+=power;
         genrelist[GENRE_NOIR]++;
         break;
         /* Fashion block - affects sex and freedom */
      case CREATURE_FASHIONDESIGNER:
      case CREATURE_HAIRSTYLIST:
         transferpower[VIEW_ATHLETICS]+=power;
         transferpower[VIEW_WOMEN]+=power;
         transferpower[VIEW_SEXUALFREEDOM]+=power;
         genrelist[GENRE_PORNOGRAPHY]++;
         break;
         /* Magic block - affects religion */
      case CREATURE_AMATEURMAGICIAN:
         transferpower[VIEW_RELIGION]+=power;
         genrelist[GENRE_FANTASY]++;
         break;
      /* Legal block - influences an array of social issues */
      case CREATURE_JUDGE_CONSERVATIVE:
         transferpower[VIEW_JUSTICES]+=power;
         transferpower[VIEW_FREESPEECH]+=power;
         transferpower[VIEW_INTELLIGENCE]+=power;
      case CREATURE_LAWYER:
         transferpower[VIEW_POLICEBEHAVIOR]+=power;
         transferpower[VIEW_DEATHPENALTY]+=power;
         transferpower[VIEW_GUNCONTROL]+=power;
         transferpower[VIEW_DRUGS]+=power;
         genrelist[GENRE_DRAMA]++;
         break;
      /* Academic block */
      case CREATURE_SCIENTIST_EMINENT:
         transferpower[VIEW_POLLUTION]+=power;
      case CREATURE_SCIENTIST_LABTECH:
         transferpower[VIEW_NUCLEARPOWER]+=power;
       case CREATURE_GRADUATESTUDENT:
         transferpower[VIEW_ANIMALRESEARCH]+=power;
       case CREATURE_COLLEGESTUDENT:
         transferpower[VIEW_GENETICS]+=power;
         transferpower[VIEW_BIODIVERSITY]+=power;
         genrelist[GENRE_SCIFI]++;
         break;
      /* Corporate block */
      case CREATURE_CORPORATE_CEO:
         transferpower[VIEW_CEOSALARY]+=power;
      case CREATURE_CORPORATE_MANAGER:
         transferpower[VIEW_WOMEN]+=power;
         transferpower[VIEW_TAXES]+=power;
         transferpower[VIEW_CORPORATECULTURE]+=power;
         transferpower[VIEW_SWEATSHOPS]+=power;
         transferpower[VIEW_POLLUTION]+=power;
         transferpower[VIEW_CIVILRIGHTS]+=power;
         transferpower[VIEW_BIODIVERSITY]+=power;
         genrelist[GENRE_ACTION]++;
         genrelist[GENRE_SPY]++;
         break;
      case CREATURE_BANK_MANAGER:
      case CREATURE_LANDLORD:
         transferpower[VIEW_TAXES]+=power;
         transferpower[VIEW_CEOSALARY]+=power;
         genrelist[GENRE_NOIR]++;
         break;
      /* Office Block */
       case CREATURE_OFFICEWORKER:
       case CREATURE_WORKER_SECRETARY:
           transferpower[VIEW_CORPORATECULTURE]+=power;
           transferpower[VIEW_SWEATSHOPS]+=power;
           genrelist[GENRE_DRAMA]++;
           genrelist[GENRE_PORNOGRAPHY]++;
           break;
      /* Law enforcement block */
      case CREATURE_DEATHSQUAD:
         transferpower[VIEW_DEATHPENALTY]+=power;
      case CREATURE_SWAT:
      case CREATURE_COP:
      case CREATURE_GANGUNIT:
         transferpower[VIEW_POLICEBEHAVIOR]+=power;
         transferpower[VIEW_DRUGS]+=power;
         transferpower[VIEW_TORTURE]+=power;
         transferpower[VIEW_GUNCONTROL]+=power;
         transferpower[VIEW_PRISONS]+=power;
         genrelist[GENRE_ACTION]++;
         genrelist[GENRE_NOIR]++;
         genrelist[GENRE_WESTERN]++;
         break;
      /* Prison block */
      case CREATURE_EDUCATOR:
      case CREATURE_PRISONGUARD:
      case CREATURE_PRISONER:
         transferpower[VIEW_POLICEBEHAVIOR]+=power;
         transferpower[VIEW_DEATHPENALTY]+=power;
         transferpower[VIEW_DRUGS]+=power;
         transferpower[VIEW_TORTURE]+=power;
         transferpower[VIEW_PRISONS]+=power;
         genrelist[GENRE_DRAMA]++;
         genrelist[GENRE_MARTIALARTS]++;
         genrelist[GENRE_SCIFI]++;
         break;
      /* Intelligence block */
      case CREATURE_SECRET_SERVICE:
         transferpower[VIEW_INTELLIGENCE]+=power;
         genrelist[GENRE_ACTION]++;
         genrelist[GENRE_SPY]++;
         break;
      case CREATURE_AGENT:
         transferpower[VIEW_INTELLIGENCE]+=power;
         transferpower[VIEW_TORTURE]+=power;
         transferpower[VIEW_PRISONS]+=power;
         transferpower[VIEW_FREESPEECH]+=power;
         genrelist[GENRE_SPY]++;
         genrelist[GENRE_WAR]++;
         break;
      /* Military block */
      case CREATURE_MERC:
         transferpower[VIEW_GUNCONTROL]+=power;
         genrelist[GENRE_WAR]++;
         break;
      case CREATURE_SOLDIER:
      case CREATURE_VETERAN:
      case CREATURE_MILITARYPOLICE:
      case CREATURE_MILITARYOFFICER:
      case CREATURE_SEAL:
      case CREATURE_POWERSOLDIER:
         transferpower[VIEW_MILITARY]+=power;
         transferpower[VIEW_UNITEDNATIONS]+=power;
         transferpower[VIEW_TORTURE]+=power;
         transferpower[VIEW_GAY]+=power;
         transferpower[VIEW_WOMEN]+=power;
         transferpower[VIEW_PATRIOTISM]+=power;
         genrelist[GENRE_WAR]++;
         break;
      /* Sweatshop workers */
      case CREATURE_WORKER_SWEATSHOP:
         transferpower[VIEW_IMMIGRATION]+=power;
         transferpower[VIEW_SWEATSHOPS]+=power;
         genrelist[GENRE_DRAMA]++;
         break;
      /* Athlete block */
      case CREATURE_YOGAINSTRUCTOR:
      case CREATURE_ATHLETE:
      case CREATURE_FOOTBALLCOACH:
      case CREATURE_CHEERLEADER:
         transferpower[VIEW_SEXUALFREEDOM]+=power;
      case CREATURE_MARTIALARTIST:
         transferpower[VIEW_ATHLETICS]+=power;
         genrelist[GENRE_MARTIALARTS]++;
         genrelist[GENRE_NOIR]++;
         break;
      /* Amerindian block */
      case CREATURE_AMERINDIAN_POLICE:
         transferpower[VIEW_POLICEBEHAVIOR]+= power;
         transferpower[VIEW_AMERINDIANS]+= power;
         genrelist[GENRE_ACTION]++;
         genrelist[GENRE_WESTERN]++;
         break;
      case CREATURE_AMERINDIAN_SHAMAN:
         transferpower[VIEW_RELIGION]+= power;
         genrelist[GENRE_FANTASY]++;
         genrelist[GENRE_WESTERN]++;
      case CREATURE_AMERINDIAN_CITIZEN:
         transferpower[VIEW_AMERINDIANS]+= power;
         genrelist[GENRE_WESTERN]++;
         genrelist[GENRE_DRAMA]++;
         break;
      /* Marital block */
      case CREATURE_BESTMAN:
      case CREATURE_BRIDE:
      case CREATURE_GROOM:
      case CREATURE_MAIDOFHONOR:
         transferpower[VIEW_SEXUALFREEDOM]+= power;
         transferpower[VIEW_GAY]+= power;
         transferpower[VIEW_WOMEN]+= power;
         genrelist[GENRE_ROMANCE]++;
         genrelist[GENRE_PORNOGRAPHY]++;
         break;
      /* Mafia block */
      case CREATURE_MAFIA_DON:
      case CREATURE_MAFIA_GOON:
      case CREATURE_MAFIA_HITMAN:
      case CREATURE_MAFIA_LADY:
       case CREATURE_MAFIA_YOYIMBO:
         transferpower[VIEW_ELECTIONS]+= power;
         transferpower[VIEW_DRUGS]+= power;
         transferpower[VIEW_GUNCONTROL]+= power;
         genrelist[GENRE_NOIR]++;
         break;
      /* Terra Vitae - generally too liberal to be sleepers, but some exceptions */
      case CREATURE_TERRAVITAE_SPOUSE:
         transferpower[VIEW_WOMEN]+= power;
         genrelist[GENRE_ROMANCE]++;
         genrelist[GENRE_PORNOGRAPHY]++;
         genrelist[GENRE_SPY]++;
         genrelist[GENRE_SUPERHERO]++;
         break;
      case CREATURE_TERRAVITAE_STUDENT:
         transferpower[VIEW_ATHLETICS]+= power;
         genrelist[GENRE_SPY]++;
         genrelist[GENRE_SCIFI]++;
         genrelist[GENRE_SPACEOPERA]++;
         break;
         /* Superhuman block */
      case CREATURE_MUTANT:
      case CREATURE_SUPERHERO:
      case CREATURE_SUPERCRIMINAL:
      case CREATURE_SUPERMINION:
         transferpower[VIEW_SUPERHUMANS]+=power;
         genrelist[GENRE_SUPERHERO]++;
         break;
      /* No influence at all block - for people were liberal anyway, or have no way of doing any good */
      case CREATURE_WORKER_FACTORY_CHILD:
      case CREATURE_GENETIC:
      case CREATURE_GUARDDOG:
      case CREATURE_BUM:
      case CREATURE_CRACKHEAD:
      case CREATURE_TANK:
      case CREATURE_HIPPIE: // too liberal to be a proper sleeper
      case CREATURE_WORKER_FACTORY_UNION: // same
      case CREATURE_JUDGE_LIBERAL: // more again
      case CREATURE_TERRAVITAE_AGENT: //Already engaged in secret activity on Terra Vitae's behalf
      case CREATURE_TERRAVITAE_LEADER: //Ditto
         return;
      /* Miscellaneous block -- includes everyone else */
      case CREATURE_POLITICIAN:
         {
            int a=LCSrandom(VIEWNUM-6);
            int b=LCSrandom(VIEWNUM-6);
            while(b==a)b=LCSrandom(VIEWNUM-6);
            int c=LCSrandom(VIEWNUM-6);
            while(c==a||c==b)c=LCSrandom(VIEWNUM-6);
            transferpower[a]+=power;
            transferpower[b]+=power;
            transferpower[c]+=power;
            genrelist[GENRE_SPY]++;
            genrelist[GENRE_WAR]++;
         }
         break;
      case CREATURE_FIREFIGHTER:
         if(law[LAW_FREESPEECH]==-2)
         {
            transferpower[VIEW_FREESPEECH]+=power;
            genrelist[GENRE_SCIFI]++;
            break;
         }
      default: // Affect a random issue
         pickrandom(transferpower)+=power;
   }
   
   //Transfer the liberal power adjustment to background liberal power
   for (i = 0; i < VIEWNUM; i++)
      
      libpower[i] += transferpower[i];
   
   //Movie time!
   for (i = 0; i < GENRENUM; i++)
   {
      if (genrelist[i])
      {
         for (j = 0; j < VIEWNUM; j++)
         {
            CheckMovieInspiration(libpower[j] / 20, i, j, -1, ALIGN_ELITELIBERAL, INSPIRATION_SLEEPERADVOCACY, cr.id, canseethings);
         }
      }
   }
   
   
}


/*********************************
**
**   SLEEPERS SNOOPING AROUND
**
**********************************/
void sleeper_spy(Creature &cr,char &clearformess,char canseethings,int (&libpower)[VIEWNUM])
{
   int homes=find_homeless_shelter(cr);

   if(LCSrandom(100) > 100*cr.infiltration)
   {
      cr.juice-=1;
      if(cr.juice<-2)
      {
         erase();
         move(6,1);
         addstr("Sleeper ", gamelog);
         addstr(cr.name, gamelog);
         addstr(" has been caught snooping around.", gamelog);
         gamelog.newline();

         move(8,1);
         addstr("The Liberal is now homeless and jobless...", gamelog);
         gamelog.nextMessage();

         getkey();

         removesquadinfo(cr);
         cr.location=homes;
         cr.base=homes;
         cr.drop_weapons_and_clips(NULL);
         cr.activity.type=ACTIVITY_NONE;
         cr.flag&=~CREATUREFLAG_SLEEPER;
         
         if (cr.flag & CREATUREFLAG_LOVESLAVE)
         {
            //Terra Vitae: your sexual relationship is no longer secret, so you may be criminalized
            for (int i = 0; i < pool.size(); i++)
            {
               if (pool[i]->id == cr.hireid)
                  check_for_sexual_crimes(*pool[i], cr, 'F');
            }
         }
      }
      return;
   }

   // Improves juice, as confidence improves
   if(cr.juice<100)
   {
      cr.juice += 10;
      if(cr.juice>100) cr.juice=100;
   }

   location[cr.base]->mapped = 1;

   bool pause=false;
   switch(cr.type)
   {
   case CREATURE_SECRET_SERVICE:
   case CREATURE_AGENT:
   case CREATURE_POLITICIAN:
      // Agents can leak intelligence files to you
      if(!location[homes]->siege.siege&&canseethings)
      {
         if(LCSrandom(law[LAW_PRIVACY] + 3)) break;
         Item *it=new Loot(*loottype[getloottype("LOOT_SECRETDOCUMENTS")]);
         location[homes]->loot.push_back(it);

         erase();
         move(6,1);
         addstr("Sleeper ", gamelog);
         addstr(cr.name, gamelog);
         addstr(" has leaked secret intelligence files.", gamelog);
         gamelog.newline();
         move(7,1);
         addstr("They are stashed at the homeless shelter.", gamelog);
         gamelog.nextMessage();
         pause=true;
      }
      break;
   case CREATURE_DEATHSQUAD:
   case CREATURE_SWAT:
   case CREATURE_COP:
   case CREATURE_GANGUNIT:
      // Cops can leak police files to you
      if(!location[homes]->siege.siege&&canseethings)
      {
         if(LCSrandom(law[LAW_POLICEBEHAVIOR] + 3)) break;
         Item *it=new Loot(*loottype[getloottype("LOOT_POLICERECORDS")]);
         location[homes]->loot.push_back(it);

         erase();
         move(6,1);
         addstr("Sleeper ", gamelog);
         addstr(cr.name, gamelog);
         addstr(" has leaked secret police records.", gamelog);
         gamelog.newline();
         move(7,1);
         addstr("They are stashed at the homeless shelter.", gamelog);
         gamelog.nextMessage();
         pause=true;
      }
      break;
   case CREATURE_CORPORATE_MANAGER:
   case CREATURE_CORPORATE_CEO:
      // Can leak corporate files to you
      if(!location[homes]->siege.siege&&canseethings)
      {
         if(LCSrandom(law[LAW_CORPORATE] + 3) && cr.type!=CREATURE_CORPORATE_CEO) break;
         Item *it=new Loot(*loottype[getloottype("LOOT_CORPFILES")]);
         location[homes]->loot.push_back(it);

         erase();
         move(6,1);
         addstr("Sleeper ", gamelog);
         addstr(cr.name, gamelog);
         addstr(" has leaked secret corporate documents.", gamelog);
         gamelog.newline();
         move(7,1);
         addstr("They are stashed at the homeless shelter.", gamelog);
         gamelog.nextMessage();
         pause=true;
      }
      break;
   case CREATURE_EDUCATOR:
   case CREATURE_PRISONGUARD:
      if(!location[homes]->siege.siege&&canseethings)
      {
         if(LCSrandom(law[LAW_POLICEBEHAVIOR] + 3)) break;
         Item *it=new Loot(*loottype[getloottype("LOOT_PRISONFILES")]);
         location[homes]->loot.push_back(it);

         erase();
         move(6,1);
         addstr("Sleeper ", gamelog);
         addstr(cr.name, gamelog);
         addstr(" has leaked internal prison records.", gamelog);
         gamelog.newline();
         move(7,1);
         addstr("They are stashed at the homeless shelter.", gamelog);
         gamelog.nextMessage();
         pause=true;
      }
      break;
   case CREATURE_NEWSANCHOR:
      if(!location[homes]->siege.siege&&canseethings)
      {
         // More likely to leak these documents the more restrictive
         // free speech is -- because the more free the society, the
         // less any particular action the media takes seems scandalous
         if(LCSrandom(law[LAW_FREESPEECH] + 3)) break;
         Item *it=new Loot(*loottype[getloottype("LOOT_CABLENEWSFILES")]);
         location[homes]->loot.push_back(it);

         erase();
         move(6,1);
         addstr("Sleeper ", gamelog);
         addstr(cr.name, gamelog);
         addstr(" has leaked proof of systemic Cable News bias.", gamelog);
         gamelog.newline();
         move(7,1);
         addstr("The papers are stashed at the homeless shelter.", gamelog);
         gamelog.nextMessage();
         pause=true;
      }
      break;
   case CREATURE_RADIOPERSONALITY:
      if(!location[homes]->siege.siege&&canseethings)
      {
         // More likely to leak these documents the more restrictive
         // free speech is -- because the more free the society, the
         // less any particular action the media takes seems scandalous
         if(LCSrandom(law[LAW_FREESPEECH] + 3)) break;
         Item *it=new Loot(*loottype[getloottype("LOOT_AMRADIOFILES")]);
         location[homes]->loot.push_back(it);

         erase();
         move(6,1);
         addstr("Sleeper ", gamelog);
         addstr(cr.name, gamelog);
         addstr(" has leaked proof of systemic AM Radio bias.", gamelog);
         gamelog.newline();
         move(7,1);
         addstr("The papers are stashed at the homeless shelter.", gamelog);
         gamelog.nextMessage();
         pause=true;
      }
      break;
   case CREATURE_SCIENTIST_LABTECH:
   case CREATURE_SCIENTIST_EMINENT:
      if(!location[homes]->siege.siege&&canseethings)
      {
         if(LCSrandom(law[LAW_ANIMALRESEARCH] + 3)) break;
         Item *it=new Loot(*loottype[getloottype("LOOT_RESEARCHFILES")]);
         location[homes]->loot.push_back(it);

         erase();
         move(6,1);
         addstr("Sleeper ", gamelog);
         addstr(cr.name, gamelog);
         addstr(" has leaked internal animal research reports.", gamelog);
         gamelog.newline();
         move(7,1);
         addstr("They are stashed at the homeless shelter.", gamelog);
         gamelog.nextMessage();
         pause=true;
      }
      break;
       case CREATURE_JUDGE_CONSERVATIVE:
          if(!location[homes]->siege.siege&&canseethings)
          {
             if(LCSrandom(5)) break;
             Item *it=new Loot(*loottype[getloottype("LOOT_JUDGEFILES")]);
             location[homes]->loot.push_back(it);

             erase();
             move(6,1);
             addstr("Sleeper ", gamelog);
             addstr(cr.name, gamelog);
             addstr(" has leaked proof of corruption in the judiciary.", gamelog);
             gamelog.newline();
             move(7,1);
             addstr("The papers are stashed at the homeless shelter.", gamelog);
             gamelog.nextMessage();
             pause=true;
          }
          break;
       case CREATURE_MAFIA_DON:
          if(!location[homes]->siege.siege&&canseethings)
          {
             if(LCSrandom(5)) break;
             Item *it=new Loot(*loottype[getloottype("LOOT_MAFIAFILES")]);
             location[homes]->loot.push_back(it);

             erase();
             move(6,1);
             addstr("Sleeper ", gamelog);
             addstr(cr.name, gamelog);
             addstr(" has leaked documents describing crimes by the Mafia.", gamelog);
             gamelog.newline();
             move(7,1);
             addstr("The papers are stashed at the homeless shelter.", gamelog);
             gamelog.nextMessage();
             pause=true;
          }
          break;
   case CREATURE_CCS_ARCHCONSERVATIVE:
      if(!location[homes]->siege.siege&&canseethings)
      {
         if(ccsexposure>=CCSEXPOSURE_LCSGOTDATA) break;
         Item *it=new Loot(*loottype[getloottype("LOOT_CCS_BACKERLIST")]);
         location[homes]->loot.push_back(it);

         erase();
         move(6,1);
         addstr("Sleeper ", gamelog);
         addstr(cr.name, gamelog);
         addstr(" has leaked a list of the CCS's government backers.", gamelog);
         gamelog.newline();
         move(7,1);
         addstr("The disk is stashed at the homeless shelter.", gamelog);
         gamelog.nextMessage();
         pause=true;
         ccsexposure=CCSEXPOSURE_LCSGOTDATA;
      }
      break;
   }
   if(pause) getkey();
}

/*********************************
**
**   SLEEPERS EMBEZZLING FUNDS
**
**********************************/
void sleeper_embezzle(Creature &cr,char &clearformess,char canseethings,int (&libpower)[VIEWNUM])
{
   if(LCSrandom(100) > 100*cr.infiltration)
   {
      cr.juice-=1;
      if(cr.juice<-2)
      {
         erase();
         move(6,1);
         addstr("Sleeper ", gamelog);
         addstr(cr.name, gamelog);
         addstr(" has been arrested while embezzling funds.", gamelog);
         gamelog.nextMessage();

         getkey();

         cr.crimes_suspected[LAWFLAG_COMMERCE]++;
         removesquadinfo(cr);
         cr.location=find_police_station(cr);
         cr.drop_weapons_and_clips(NULL);
         cr.activity.type=ACTIVITY_NONE;
         cr.flag&=~CREATUREFLAG_SLEEPER;
         
         if (cr.flag & CREATUREFLAG_LOVESLAVE)
         {
            //Terra Vitae: your sexual relationship is no longer secret, so you may be criminalized
            for (int i = 0; i < pool.size(); i++)
            {
               if (pool[i]->id == cr.hireid)
                  check_for_sexual_crimes(*pool[i], cr, 'A');
            }
         }
      }
      return;
   }

   // Improves juice, as confidence improves
   if(cr.juice<100)
   {
      cr.juice += 10;
      if(cr.juice>100) cr.juice=100;
   }

   int income;
   switch(cr.type)
   {
      case CREATURE_CORPORATE_CEO:
         income=static_cast<int>(50000*cr.infiltration);
         break;
      case CREATURE_SCIENTIST_EMINENT:
      case CREATURE_CORPORATE_MANAGER:
      case CREATURE_BANK_MANAGER:
      case CREATURE_POLITICIAN:
         income=static_cast<int>(5000*cr.infiltration);
         break;
      default:
         income=static_cast<int>(500*cr.infiltration);
         break;
   }
   ledger.add_funds(income,INCOME_EMBEZZLEMENT);
}

/*********************************
**
**   SLEEPERS STEALING THINGS
**
**********************************/
void sleeper_steal(Creature &cr,char &clearformess,char canseethings,int (&libpower)[VIEWNUM])
{
   if(LCSrandom(100) > 100*cr.infiltration)
   {
      cr.juice-=1;
      if(cr.juice<-2)
      {
         erase();
         move(6,1);
         addstr("Sleeper ", gamelog);
         addstr(cr.name, gamelog);
         addstr(" has been arrested while stealing things.", gamelog);
         gamelog.nextMessage();

         getkey();

         cr.crimes_suspected[LAWFLAG_THEFT]++;
         removesquadinfo(cr);
         cr.location=find_police_station(cr);
         cr.drop_weapons_and_clips(NULL);
         cr.activity.type=ACTIVITY_NONE;
         cr.flag&=~CREATUREFLAG_SLEEPER;
         
         if (cr.flag & CREATUREFLAG_LOVESLAVE)
         {
            //Terra Vitae: your sexual relationship is no longer secret, so you may be criminalized
            for (int i = 0; i < pool.size(); i++)
            {
               if (pool[i]->id == cr.hireid)
                  check_for_sexual_crimes(*pool[i], cr, 'A');
            }
         }
      }
      return;
   }
   // Improves juice, as confidence improves
   if(cr.juice<100)
   {
      cr.juice += 10;
      if(cr.juice>100)cr.juice=100;
   }

   cr.infiltration-=LCSrandom(10)*0.01f-0.02f; //No effectiveness drop before? -Niel

   //Item *item;
   string item;
   Location *shelter=location[find_homeless_shelter(cr)];
   int number_of_items = LCSrandom(10)+1;
   int itemindex = -1; // have to check case item not found to avoid brave modders segfaults.
   int numberofxmlfails = 0; // Tell them how many fails
   while(number_of_items--)
   {
      switch(location[cr.location]->type) //Temporary (transitionally) solution until sites are done. -XML
      {
      case SITE_RESIDENTIAL_TENEMENT:
            if(!LCSrandom(3))item="LOOT_KIDART";
            else if(!LCSrandom(2))item="LOOT_DIRTYSOCK";
            else item="LOOT_FAMILYPHOTO";
         itemindex = getloottype(item);
         if(itemindex > -1) {shelter->loot.push_back(new Loot(*loottype[itemindex]));}
         else {numberofxmlfails++;}
         break;
      case SITE_RESIDENTIAL_APARTMENT:
            if(!LCSrandom(5))item="LOOT_CELLPHONE";
            else if(!LCSrandom(4))item="LOOT_SILVERWARE";
            else if(!LCSrandom(3))item="LOOT_TRINKET";
            else if(!LCSrandom(2))item="LOOT_CHEAPJEWELERY";
            else item="LOOT_COMPUTER";
         itemindex = getloottype(item);
         if(itemindex > -1) {shelter->loot.push_back(new Loot(*loottype[itemindex]));}
         else {numberofxmlfails++;}
         break;
      case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
            if(!LCSrandom(10))item="LOOT_EXPENSIVEJEWELERY";
            else if(!LCSrandom(5))item="LOOT_CELLPHONE";
            else if(!LCSrandom(4))item="LOOT_SILVERWARE";
            else if(!LCSrandom(3))item="LOOT_PDA";
            else if(!LCSrandom(2))item="LOOT_CHEAPJEWELERY";
            else item="LOOT_COMPUTER";
         itemindex = getloottype(item);
         if(itemindex > -1) {shelter->loot.push_back(new Loot(*loottype[itemindex]));}
         else {numberofxmlfails++;}
         break;
      case SITE_LABORATORY_COSMETICS:
      case SITE_INDUSTRY_NUCLEAR:
      case SITE_LABORATORY_GENETIC:
            if(!LCSrandom(5))item="LOOT_RESEARCHFILES";
            else if(!LCSrandom(2))item="LOOT_LABEQUIPMENT";
            else if(!LCSrandom(2))item="LOOT_COMPUTER";
            else if(!LCSrandom(5))item="LOOT_PDA";
            else if(!LCSrandom(5))item="LOOT_CHEMICAL";
            else item="LOOT_COMPUTER";
         itemindex = getloottype(item);
         if(itemindex > -1) {shelter->loot.push_back(new Loot(*loottype[itemindex]));}
         else {numberofxmlfails++;}
         break;
      case SITE_GOVERNMENT_COURTHOUSE:
            if(!LCSrandom(5))item="LOOT_JUDGEFILES";
            else if(!LCSrandom(3))item="LOOT_CELLPHONE";
            else if(!LCSrandom(2))item="LOOT_PDA";
            else item="LOOT_COMPUTER";
         itemindex = getloottype(item);
         if(itemindex > -1) {shelter->loot.push_back(new Loot(*loottype[itemindex]));}
         else {numberofxmlfails++;}
         break;
      case SITE_GOVERNMENT_PRISON:
         item="WEAPON_SHANK";
         itemindex = getweapontype(item);
         if(itemindex > -1) {shelter->loot.push_back(new Weapon(*weapontype[itemindex]));}
         else {numberofxmlfails++;}
         break;
      case SITE_BUSINESS_BANK:
      case SITE_GOVERNMENT_FIRESTATION:
            if(LCSrandom(2))item="LOOT_TRINKET";
            else item="LOOT_COMPUTER";
         itemindex = getloottype(item);
         if(itemindex > -1) {shelter->loot.push_back(new Loot(*loottype[itemindex]));}
         else {numberofxmlfails++;}
         break;
      case SITE_INDUSTRY_SWEATSHOP:
            item="LOOT_FINECLOTH";
         itemindex = getloottype(item);
         if(itemindex > -1) {shelter->loot.push_back(new Loot(*loottype[itemindex]));}
         else {numberofxmlfails++;}
         break;
      case SITE_INDUSTRY_POLLUTER:
            item="LOOT_CHEMICAL";
         itemindex = getloottype(item);
         if(itemindex > -1) {shelter->loot.push_back(new Loot(*loottype[itemindex]));}
         else {numberofxmlfails++;}
         break;
      case SITE_CORPORATE_HEADQUARTERS:
            if(!LCSrandom(5))item="LOOT_CORPFILES";
            else if(!LCSrandom(3))item="LOOT_CELLPHONE";
            else if(!LCSrandom(2))item="LOOT_PDA";
            else item="LOOT_COMPUTER";
         itemindex = getloottype(item);
         if(itemindex > -1) {shelter->loot.push_back(new Loot(*loottype[itemindex]));}
         else {numberofxmlfails++;}
         break;
      case SITE_CORPORATE_HOUSE:
            if(!LCSrandom(8))item="LOOT_TRINKET";
            else if(!LCSrandom(7))item="LOOT_WATCH";
            else if(!LCSrandom(6))item="LOOT_PDA";
            else if(!LCSrandom(5))item="LOOT_CELLPHONE";
            else if(!LCSrandom(4))item="LOOT_SILVERWARE";
            else if(!LCSrandom(3))item="LOOT_CHEAPJEWELERY";
            else if(!LCSrandom(2))item="LOOT_FAMILYPHOTO";
            else item="LOOT_COMPUTER";
         itemindex = getloottype(item);
         if(itemindex > -1) {shelter->loot.push_back(new Loot(*loottype[itemindex]));}
         else {numberofxmlfails++;}
         break;
      case SITE_MEDIA_AMRADIO:
            if(!LCSrandom(5))item="LOOT_AMRADIOFILES";
            else if(!LCSrandom(4))item="LOOT_MICROPHONE";
            else if(!LCSrandom(3))item="LOOT_PDA";
            else if(!LCSrandom(2))item="LOOT_CELLPHONE";
            else item="LOOT_COMPUTER";
         itemindex = getloottype(item);
         if(itemindex > -1) {shelter->loot.push_back(new Loot(*loottype[itemindex]));}
         else {numberofxmlfails++;}
         break;
      case SITE_MEDIA_CABLENEWS:
            if(!LCSrandom(5))item="LOOT_CABLENEWSFILES";
            else if(!LCSrandom(4))item="LOOT_MICROPHONE";
            else if(!LCSrandom(3))item="LOOT_PDA";
            else if(!LCSrandom(2))item="LOOT_CELLPHONE";
            else item="LOOT_COMPUTER";
         itemindex = getloottype(item);
         if(itemindex > -1) {shelter->loot.push_back(new Loot(*loottype[itemindex]));}
         else {numberofxmlfails++;}
         break;
      case SITE_GOVERNMENT_POLICESTATION:
         if(!LCSrandom(3))
         {
            if(!LCSrandom(4))item="WEAPON_SMG_MP5";
            else if(!LCSrandom(3))item="WEAPON_SEMIPISTOL_45";
            else if(!LCSrandom(2))item="WEAPON_SHOTGUN_PUMP";
            else item="WEAPON_SEMIRIFLE_AR15";
            itemindex = getweapontype(item);
            if(itemindex > -1) {shelter->loot.push_back(new Weapon(*weapontype[itemindex]));}
            else {numberofxmlfails++;}
         }
         else if(!LCSrandom(2))
         {
            if(law[LAW_POLICEBEHAVIOR]==-2 && law[LAW_DEATHPENALTY]==-2 && !LCSrandom(5))item="ARMOR_DEATHSQUADBODYARMOR";
            if(law[LAW_POLICEBEHAVIOR]==-2 && law[LAW_DEATHPENALTY]==-2 && !LCSrandom(4))item="ARMOR_DEATHSQUADUNIFORM";
            else if(!LCSrandom(3))item="ARMOR_POLICEUNIFORM";
            else if(!LCSrandom(2))item="ARMOR_SWATARMOR";
            else item="ARMOR_POLICEARMOR";
            itemindex = getarmortype(item);
            if(itemindex > -1) {shelter->loot.push_back(new Armor(*armortype[itemindex]));}
            else {numberofxmlfails++;}
         }
         else
         {
            if(!LCSrandom(5))item="LOOT_POLICERECORDS";
            else if(!LCSrandom(3))item="LOOT_CELLPHONE";
            else if(!LCSrandom(2))item="LOOT_PDA";
            else item="LOOT_COMPUTER";
            itemindex = getloottype(item);
            if(itemindex > -1) {shelter->loot.push_back(new Loot(*loottype[itemindex]));}
            else {numberofxmlfails++;}
         }
         break;
      case SITE_GOVERNMENT_ARMYBASE:
         if(!LCSrandom(3))
         {
            if(LCSrandom(3))item="WEAPON_AUTORIFLE_M16";
            else item="WEAPON_CARBINE_M4";
            itemindex = getweapontype(item);
            if(itemindex > -1) {shelter->loot.push_back(new Weapon(*weapontype[itemindex]));}
            else {numberofxmlfails++;}
         }
         else if(!LCSrandom(2))
         {
            item="ARMOR_ARMYARMOR";
            itemindex = getarmortype(item);
            if(itemindex > -1) {shelter->loot.push_back(new Armor(*armortype[itemindex]));}
            else {numberofxmlfails++;}

         }
         else
         {
            if(!LCSrandom(5))item="LOOT_SECRETDOCUMENTS";
            else if(!LCSrandom(3))item="LOOT_CELLPHONE";
            else if(!LCSrandom(2))item="LOOT_CHEMICAL";
            else item="LOOT_SILVERWARE";
            itemindex = getloottype(item);
            if(itemindex > -1) {shelter->loot.push_back(new Loot(*loottype[itemindex]));}
            else {numberofxmlfails++;}
         }

         break;
      case SITE_GOVERNMENT_WHITE_HOUSE:
      case SITE_GOVERNMENT_INTELLIGENCEHQ:
      case SITE_EVIL_SUPERVILLAIN:
         if(!LCSrandom(3))
         {
            if(!LCSrandom(4))item="WEAPON_SMG_MP5";
            else if(!LCSrandom(3))item="WEAPON_AUTORIFLE_M16";
            else if(!LCSrandom(2))item="WEAPON_SHOTGUN_PUMP";
            else item="WEAPON_CARBINE_M4";
            itemindex = getweapontype(item);
            if(itemindex > -1) {shelter->loot.push_back(new Weapon(*weapontype[itemindex]));}
            else {numberofxmlfails++;}

         }
         else if(!LCSrandom(2))
         {
            item="ARMOR_BLACKSUIT";
            itemindex = getarmortype(item);
            if(itemindex > -1) {shelter->loot.push_back(new Armor(*armortype[itemindex]));}
            else {numberofxmlfails++;}
         }
         else
         {
            if(!LCSrandom(5))item="LOOT_SECRETDOCUMENTS";
            else if(!LCSrandom(3))item="LOOT_CELLPHONE";
            else if(!LCSrandom(2))item="LOOT_PDA";
            else item="LOOT_COMPUTER";
            itemindex = getloottype(item);
            if(itemindex > -1) {shelter->loot.push_back(new Loot(*loottype[itemindex]));}
            else {numberofxmlfails++;}
         }
            
            break;
         case SITE_MEDIA_MOVIES:
            switch(LCSrandom(5))
         {
            case 0:item="LOOT_CELLPHONE";break;
            case 1:item="LOOT_PDA";break;
            case 2:item="LOOT_COMPUTER";break;
            case 3:item="LOOT_MICROPHONE";break;
            case 4:item="LOOT_WATCH";break;
         }
            itemindex = getloottype(item);
            if(itemindex > -1) {shelter->loot.push_back(new Loot(*loottype[itemindex]));}
            else {numberofxmlfails++;}
      }
      
   }
   erase();
   set_color(COLOR_WHITE,COLOR_BLACK,0);   move(6,1);
   addstr("Sleeper ", gamelog);
   addstr(cr.name, gamelog);
   addstr(" has dropped a package off at the homeless shelter.", gamelog);
   gamelog.nextMessage();
   if(numberofxmlfails > 0) {
      move(8,1);
      set_color(COLOR_RED,COLOR_BLUE,1);
      addstr("Items not found in XML files led to ",xmllog);
      move(9,1);
      addstr(numberofxmlfails,xmllog);
      addstr(" lost stolen items! ",xmllog);
      move(11,1);
      set_color(COLOR_RED,COLOR_GREEN,1);
      addstr("Contact the mod author (or DevTeam if playing the vanilla game) at once!",xmllog);
      xmllog.nextMessage();
   }

   getkey();
}


/*********************************
**
**   SLEEPERS CREATING SCANDALS
**
**********************************/
void sleeper_scandal(Creature &cr,char &clearformess,char canseethings,int (&libpower)[VIEWNUM])
{
   // Add content here!
   return;
}


/*********************************
 **
 **   SLEEPERS RECRUITING
 **
 **********************************/
void sleeper_recruit(Creature &cr,char &clearformess,char canseethings,int (&libpower)[VIEWNUM])
{
   if(subordinatesleft(cr))
   {
      prepareencounter(location[cr.worklocation]->type,0);
      for(int e=0;e<18;e++)
      {
         if(encounter[e].exists == false)
            break;
         if(encounter[e].worklocation == cr.worklocation || !LCSrandom(5))
         {
            if(encounter[e].align!=1&&LCSrandom(5))continue;
            
            Creature* recruit = new Creature(encounter[e]);
            liberalize(*recruit,0);
            recruit->namecreature();
            recruit->hireid = cr.id;
            if(recruit->infiltration > cr.infiltration)
            {
               recruit->infiltration = cr.infiltration;
            }
            recruit->flag |= CREATUREFLAG_SLEEPER;
            location[recruit->worklocation]->mapped=1;
            location[recruit->worklocation]->hidden=0;
            pool.push_back(recruit);
            
            erase();
            move(6,1);
            addstr("Sleeper ", gamelog);
            addstr(cr.name, gamelog);
            addstr(" has recruited a new ", gamelog);
            addstr(recruit->get_type_name(), gamelog);
            addstr(".", gamelog);
            gamelog.newline();
            move(8,1);
            addstr(recruit->name, gamelog);
            addstr(" looks forward serving the Liberal cause!", gamelog);
            gamelog.nextMessage();
            
            getkey();
            
            SeekRecruitSpouse(*recruit,1,10);
            
            if(!subordinatesleft(cr))cr.activity.type = ACTIVITY_NONE;
            stat_recruits++;
            break;
         }
      }
   }
   return;
}



/*********************************
 **
 **   SLEEPERS GETTING MARRIED
 **
 **********************************/
void sleeper_marry(Creature &cr,char &clearformess,char canseethings,int (&libpower)[VIEWNUM])
{
   int likesmen = 0, likeswomen = 0, p = 0, isgay = 0, isstraight = 0, isbi = 0;
   
   if(loveslavesleft(cr))
   {
      /*Determine the sleeper's sexual orientation*/
      /*If the sleeper is a loveslave, then he or she will prefer the gender of his or her contact. If he or she has loveslaves already, then he or she will prefer the gender(s) of said loveslaves. */
      for (p = 0; p < pool.size(); p++)
      {
         if ((cr.hireid == pool[p]->id) && (cr.flag & CREATUREFLAG_LOVESLAVE))
         {
            if (pool[p]->gender_liberal == GENDER_MALE)
               likesmen = 1;
            else if (pool[p]->gender_liberal == GENDER_FEMALE)
               likeswomen = 1;
         }
      }
      
      /*If the sleeper has no lovers, then the sleeper's id number is used to determine the sleeper's sexual orientation; 90% are heterosexual, 5% homosexual, 5% bisexual*/
      if ((cr.id % 20) == 0)
         isgay = 1;
      else if ((cr.id % 10) == 0)
         isbi = 1;
      else
         isstraight = 1;
      
      if (cr.gender_liberal != GENDER_MALE)
      {
         if (isstraight)
            likesmen = 1;
         else if (isgay)
            likeswomen = 1;
      }
      if (cr.gender_liberal != GENDER_FEMALE)
      {
         if (isstraight)
            likeswomen = 1;
         else if (isgay)
            likesmen = 1;
      }
      if (isbi)
      {
         likesmen = 1;
         likeswomen = 1;
      }
      
      
      for(int e=0;e<6;e++)
      {
         prepareencounter(location[cr.worklocation]->type,e);
         if(encounter[e].exists == false)
            break;
         if(encounter[e].worklocation == cr.worklocation || !LCSrandom(3))
         {
            if(encounter[e].align!=1&&LCSrandom(6))continue;
            
            //Sexual orientation
            if ((encounter[e].gender_liberal == GENDER_MALE) && !likesmen)
               continue;
            if ((encounter[e].gender_liberal == GENDER_FEMALE) && !likeswomen)
               continue;
            
            
            
            Creature* spouse = new Creature(encounter[e]);
            liberalize(*spouse,0);
            spouse->hireid = cr.id;
            spouse->gender_liberal = spouse->gender_conservative = encounter[e].gender_liberal;
            spouse->namecreature();
            if(spouse->infiltration > cr.infiltration)
            {
               spouse->infiltration = cr.infiltration;
            }
            spouse->flag |= CREATUREFLAG_SLEEPER;
            spouse->flag |= CREATUREFLAG_LOVESLAVE;
            location[spouse->worklocation]->mapped=1;
            location[spouse->worklocation]->hidden=0;
            pool.push_back(spouse);
            
            erase();
            move(6,1);
            addstr("Sleeper ", gamelog);
            addstr(cr.name, gamelog);
            addstr(" has married a new ", gamelog);
            addstr(spouse->get_type_name(), gamelog);
            addstr(".", gamelog);
            gamelog.newline();
            move(8,1);
            addstr(spouse->name, gamelog);
            addstr(" looks forward serving the Liberal cause!", gamelog);
            gamelog.nextMessage();
            
            getkey();
            
            CheckMovieInspiration(check_date_for_movie_probability(cr, *spouse, 1), get_dating_movie_genre(1, 3, true, true, &cr, spouse), get_movie_view_for_creature(cr), get_movie_view_for_creature(*spouse), ALIGN_ELITELIBERAL, INSPIRATION_DATING, -1, canseethings);
            
            SeekRecruitSpouse(*spouse,1,10);
            
            if(!loveslavesleft(cr))cr.activity.type = ACTIVITY_NONE;
            stat_recruits++;
            break;
         }
      }
   }
   return;
}
