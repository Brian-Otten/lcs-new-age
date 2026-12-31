/*

Copyright (c) 2002,2003,2004 by Tarn Adams                                    //
                                                                        //
This file is part of Liberal Crime Squad.                                     //
                                                                      //
    Liberal Crime Squad is free software; you can redistribute it and/or modify     //
    it under the terms of the GNU General Public License as published by          //
    the Free Software Foundation; either version 2 of the License, or             //
    (at your option) any later version.                                     //
                                                                      //
    Liberal Crime Squad is distributed in the hope that it will be useful,          //
    but WITHOUT ANY WARRANTY; without even the implied warranty of                //
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.   See the                //
    GNU General Public License for more details.                              //
                                                                      //
    You should have received a copy of the GNU General Public License             //
    along with Liberal Crime Squad; if not, write to the Free Software            //
    Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA   02111-1307   USA     //
*/

/*
        This file was created by Chris Johnson (grundee@users.sourceforge.net)
        by copying code from game.cpp.
        To see descriptions of files and functions, see the list at
        the bottom of includes.h in the top src folder.
*/

#include <externs.h>

/* common - test for possible game over */
char endcheck(char cause)
{
   static bool tv_leader_already_died = false;
   
   bool dead=true;
   for(int p=0;p<len(pool)&&dead;p++)
      if(pool[p]->alive&&pool[p]->align==1&&
         !(pool[p]->flag&CREATUREFLAG_SLEEPER&&pool[p]->hireid!=-1)) // Allow sleepers to lead LCS without losing
         dead=false;
   
   if(dead) // Did we just lose the game?
   {  // Game Over
      if(cause==-2)
      {  // just checking for game over ahead of time but going back to the code for more stuff
         music.play(MUSIC_DEFEAT); // we were defeated, so play the right music
         return true; // go back to code, it has more text to display before we REALLY end the game
      }
      // OK if we didn't return yet it's REALLY Game Over, right now, but we need to find out why
      if(cause==-1)
      {  // got killed, possibly in a siege but maybe not, find out the reason we lost
         if(location[cursite]->siege.siege)
         {
          switch(location[cursite]->siege.siegetype)
          {
             case SIEGE_POLICE: savehighscore(END_POLICE); break;
             case SIEGE_CIA: savehighscore(END_CIA); break;
             case SIEGE_HICKS: savehighscore(END_HICKS); break;
             case SIEGE_CORPORATE: savehighscore(END_CORP); break;
             case SIEGE_CCS: savehighscore(END_CCS); break;
             case SIEGE_FIREMEN: savehighscore(END_FIREMEN); break;
             case SIEGE_ICA: savehighscore(END_ICA); break;
             case SIEGE_CHURCH: savehighscore(END_CHURCH); break;
             case SIEGE_MAFIA: savehighscore(END_MAFIA); break;
             case SIEGE_GANGS: savehighscore(END_GANGS); break;
             case SIEGE_SUPERHEROES: savehighscore(END_SUPERHEROES); break;
             case SIEGE_SUPERCRIMINALS: savehighscore(END_SUPERCRIMINALS); break;
             case SIEGE_SUPERVILLAIN: savehighscore(END_SUPERVILLAIN); break;
             case SIEGE_TERRAVITAE: savehighscore(END_TERRAVITAE); break;
             case SIEGE_MURDERERS: savehighscore(END_MURDERERS); break;
             case SIEGE_REVOLUTIONARYARMY: savehighscore(END_REVOLUTION); break;
          }
         }
         else savehighscore(END_DEAD);
      }
      else savehighscore(cause); // the reason we lost was specified in the function call
      // You just lost the game!
      reset();
      viewhighscores();
      end_game();
      return true;
   }
   
   //We got here; hey, we're still alive! We get to keep playing!
   //But first, we also need to find out if Terra Vitae got croaked.
   if (uniqueCreatures.TV_Leader_state == UNIQUECREATURE_DEAD)
      dead = true;
   else
      dead = false;
   if (dead)
   {
      for (int i = 0; i < pool.size(); i++)
      {
         if (pool[i]->alive && (pool[i]->type == CREATURE_TERRAVITAE_LEADER))
         {
          dead = false;
          break;
         }
      }
   }
   
   if (dead && !tv_leader_already_died)
   {
      uniqueCreatures.TV_Leader_Death();
      tv_leader_already_died = true;
   }
   
   return false;
}

/* common - tests if the person is a wanted criminal */
// *JDS* Checks if the character is a criminal
bool iscriminal(Creature &cr)
{
   for(int i=0;i<LAWFLAGNUM;i++) if(cr.crimes_suspected[i]) return true;
   return false;
}

/* common - sends somebody to the hospital */
/***************************************************
* *JDS* Hospitalize -- sends current person to the *
* specified clinic or hospital.                  *
***************************************************/
void hospitalize(int loc, Creature &patient)
{
   // He's dead, Jim
   if(!patient.alive)return;

   int time=clinictime(patient);

   if(time>0)
   {
      squadst* patientsquad = NULL;
      if(patient.squadid!=-1)
         patientsquad = squad[getsquad(patient.squadid)];
      patient.clinic=time;
      patient.squadid=-1;
      patient.location=loc;

      // Inform about the hospitalization
      makedelimiter();
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(8,1);
      addstr(patient.name, gamelog);
      addstr(" will be at ", gamelog);
      addstr(location[loc]->name, gamelog);
      addstr(" for ", gamelog);
      addstr(time, gamelog);
      addstr(" ", gamelog);
      if(time>1)addstr("months", gamelog);
      else addstr("month", gamelog);
      addstr(".", gamelog);
      gamelog.nextMessage(); //Time for the next message.

      getkey();

      if(patientsquad)
      {  // Reorganize patient's former squad
         bool flipstart=0;
         for(int p=0;p<6;p++)
         {
          if(patientsquad->squad[p]==&patient)
          {
             patientsquad->squad[p]=NULL;
             flipstart=1;
          }
          if(flipstart&&p<5) patientsquad->squad[p]=patientsquad->squad[p+1];
         }
         if(flipstart) patientsquad->squad[5]=NULL;
      }
   }
}

/* common - determines how long a creature's injuries will take to heal */
int clinictime(Creature &g)
{
   int time=0;
   for(int w=0;w<BODYPARTNUM;w++)
      if((g.wound[w]&WOUND_NASTYOFF)&&(g.blood<100))
         time++;
   if(g.blood<=10)time++;
   if(g.blood<=50)time++;
   if(g.blood<100)time++;
   if(!g.special[SPECIALWOUND_RIGHTLUNG])time++;
   if(!g.special[SPECIALWOUND_LEFTLUNG])time++;
   if(!g.special[SPECIALWOUND_HEART])time+=2;
   if(!g.special[SPECIALWOUND_LIVER])time++;
   if(!g.special[SPECIALWOUND_STOMACH])time++;
   if(!g.special[SPECIALWOUND_RIGHTKIDNEY])time++;
   if(!g.special[SPECIALWOUND_LEFTKIDNEY])time++;
   if(!g.special[SPECIALWOUND_SPLEEN])time++;
   if(g.special[SPECIALWOUND_RIBS]<RIBNUM)time++;
   if(!g.special[SPECIALWOUND_NECK])time++;
   if(!g.special[SPECIALWOUND_UPPERSPINE])time++;
   if(!g.special[SPECIALWOUND_LOWERSPINE])time++;
   return time;
}

/* common - applies a crime to everyone in the active party */
void criminalizeparty(short crime)
{
   if(!activesquad) return;
   for(int p=0;p<6;p++)
      if(activesquad->squad[p])
      {
         if(!activesquad->squad[p]->alive) continue;
         criminalize(*(activesquad->squad[p]),crime);
      }
}

/* common - applies a crime to everyone in a location, or the entire LCS */
void criminalizepool(short crime,long exclude,short loc)
{
   for(int p=0;p<len(pool);p++)
   {
      if(p==exclude) continue;
      if(loc!=-1&&pool[p]->location!=loc) continue;
      criminalize(*pool[p],crime);
   }
}

/* common - applies a crime to a person */
void criminalize(Creature &cr,short crime)
{
   if (global_disable_criminalization)
      return; //Disables any criminalization
   
   if(mode==GAMEMODE_SITE)
   {
      if(location[cursite]->siege.siege)
      {
         // Do not criminalize the LCS for self-defense against
         // extrajudicial raids (although superheroes are legal)
         if((location[cursite]->siege.siegetype!=SIEGE_POLICE) && (location[cursite]->siege.siegetype!=SIEGE_SUPERHEROES))
          return;
      }
      else if((location[cursite]->renting==RENTING_CCS) || (location[cursite]->type==SITE_EVIL_SUPERVILLAIN))
         // Do not criminalize the LCS for crimes against the CCS or supervillains
         return;
   }
   cr.crimes_suspected[crime]++;
   cr.heat+=lawflagheat(crime);
}

/* common - gives juice to everyone in the active party */
void juiceparty(long juice, long cap)
{
   if(activesquad!=NULL)
      for(int p=0;p<6;p++)
         if(activesquad->squad[p]!=NULL)
          if(activesquad->squad[p]->alive)
             addjuice(*activesquad->squad[p],juice, cap);
}

/* common - gives juice to a given creature */
void addjuice(Creature &cr,long juice,long cap)
{
   // Ignore zero changes
   if(juice==0) return;

   // Check against cap
   if((juice>0 && cr.juice>=cap) ||
      (juice<0 && cr.juice<=cap))
      return;

   // Apply juice gain
   cr.juice+=juice;

   // Pyramid scheme of juice trickling up the chain
   if(cr.hireid!=-1)
      for(int i=0;i<len(pool);i++)
         if(pool[i]->id==cr.hireid)
         {
          addjuice(*pool[i],juice/5,cr.juice);
          break;
         }

   // Bounds check
   if(cr.juice>1000)cr.juice=1000;
   if(cr.juice<-50)cr.juice=-50;
}

/* common - removes the liberal from all squads */
void removesquadinfo(Creature &cr)
{
   if(cr.squadid!=-1)
   {
      long sq=getsquad(cr.squadid);
      if(sq!=-1)
      {
         bool flipstart=0;
         for(int pt=0;pt<6;pt++)
         {
          if(squad[sq]->squad[pt]==&cr)flipstart=1;
          if(flipstart&&pt<5)squad[sq]->squad[pt]=squad[sq]->squad[pt+1];
         }
         if(flipstart)squad[sq]->squad[5]=NULL;
      }
      cr.squadid=-1;
   }
}

/* common - purges empty squads from existence */
void cleangonesquads()
{
   for(int sq=len(squad)-1;sq>=0;sq--)
   {  //NUKE SQUAD IF IT IS GONE
      bool hasmembers=false;
      for(int p=0;p<6;p++)
         if(squad[sq]->squad[p]!=NULL)
         {  // Let's do a bit of housekeeping here
          // And see if we can't gracefully eliminate that
          // pesky dead liberal in my squad bug
          if(squad[sq]->squad[p]->alive==false)
          {
             removesquadinfo(*squad[sq]->squad[p]);
             p=-1; // restart this for loop
          }
          else hasmembers=true;
         }
      if(!hasmembers)
      {  //SQUAD LOOT WILL BE DESTROYED
         if(activesquad==squad[sq]) activesquad=NULL;
         delete_and_remove(squad,sq);
      }
      //OTHERWISE YOU CAN TAKE ITS MONEY (and other gear)
      else location[squad[sq]->squad[0]->base]->getloot(squad[sq]->loot);
   }
}

/* common - moves all squad members and their cars to a new location */
void locatesquad(squadst *st,long loc)
{
   for(int p=0;p<6;p++) if(st->squad[p]!=NULL)
   {
      st->squad[p]->location=loc;
      if(st->squad[p]->carid!=-1)
      {
         long v=id_getcar(st->squad[p]->carid);
         if(v!=-1) vehicle[v]->set_location(loc);
      }
   }
}

// Picks a random option, based on the weights provided
int choose_one(const int * weight_list, int number_of_options, int default_value)
{
   int weight_total=0,option;
   for(option=0;option<number_of_options;option++)
      weight_total+=weight_list[option];
   if(weight_total<1) return default_value; // No acceptable results; use default

   int choose=LCSrandom(weight_total);
   for(option=0;option<number_of_options;option++)
   {
      choose-=weight_list[option];
      if(choose<0)break;
   }
   return option;
}

/* common - assigns a new base to all members of a squad */
void basesquad(squadst *st,long loc)
{
   for(int p=0;p<6;p++)
   {
      if(st->squad[p]!=NULL)
      {
         st->squad[p]->base=loc;
      }
   }
}

/* common - shifts public opinion on an issue */
void change_public_opinion(int v,int power,char affect,char cap)
{
   // First note this in the liberal influence -- mostly for the
   // sake of the nice visual intelligence report entry
   if(v<VIEWNUM-6)
   {
      background_liberal_influence[v]+=power*10;
   }

   if(v==VIEW_LIBERALCRIMESQUAD)affect=0;
   if(v==VIEW_LIBERALCRIMESQUADPOS)affect=0;

   if(v==VIEW_LIBERALCRIMESQUADPOS)
   {
      int mood = publicmood(-1);
      if(cap>mood+40)cap=mood+40;
   }

   int effpower=power;

   // Affect is whether the LCS is publicly known to be behind
   // the circumstances creating the public opinion change
   if(affect==1)
   {
      // Aff is the % of people who know/care about the LCS
      int aff=attitude[VIEW_LIBERALCRIMESQUAD];
      // Rawpower is the amount of the action proportional
      // to the people who, not having heard of the LCS,
      // do not allow the LCS' reputation to affect their
      // opinions
      int rawpower=(int)((float)power * (float)(100-aff)/100.0f);
      // Affected power is the remainder of the action besides
      // rawpower, the amount of the people who know of the LCS
      // and have it alter their opinion
      int affectedpower=power-rawpower;

      if(affectedpower>0)
      {
         // Dist is a combination of the relative popularity of the LCS
         // to the issue and the absolute popularity of the LCS. Very
         // popular LCS on a very unpopular issue is very influential.
         // Very unpopular LCS on a very popular issue has the ability
         // to actually have a reverse effect.
         int dist=attitude[VIEW_LIBERALCRIMESQUADPOS]-attitude[v] +
                attitude[VIEW_LIBERALCRIMESQUADPOS]-50;

         // Affected power is then scaled by dist -- if the LCS is
         // equally popular as the issue, it's equally powerful as
         // the rawpower. For every 10% up or down past there, it's
         // 10% more or less powerful.
         affectedpower=(int)(((float)affectedpower*(100.0+(float)dist))/100.0f);
      }

      // Effpower is then the sum of the rawpower (people who don't know
      // about the LCS) and the affectedpower (people who do know
      // about the LCS and had their judgment swayed by their opinion
      // of it).
      effpower=rawpower+affectedpower;
   }
   else if(affect==-1)
   {
      // Simplifed algorithm for affect by CCS respect
      effpower=power*(100-attitude[VIEW_CONSERVATIVECRIMESQUAD])/100;
   }

   if(v==VIEW_LIBERALCRIMESQUAD)
   {
      //Only half the country will ever hear about the LCS at one time,
      //and people will only grudgingly lose fear of it
      if(effpower<-5)effpower=-5;
      if(effpower>50)effpower=50;
   }
   else if(v==VIEW_LIBERALCRIMESQUADPOS)
   {
      //Only 50% of the country can be swayed at once in their views
      //of the LCS negatively, 5% positively
      if(effpower<-50)effpower=-50;
      if(effpower>5)effpower=5;
   }

   //Scale the magnitude of the effect based on how much
   //people are paying attention to the issue
   effpower=(int)(effpower*(1+(float)public_interest[v]/50));

   //Then affect public interest
   if(public_interest[v]<cap || (v==VIEW_LIBERALCRIMESQUADPOS && public_interest[v]<100))
      public_interest[v]+=ABS(effpower);

   if(effpower>0)
   {
      //Some things will never persuade the last x% of the population.
      //If there's a cap on how many people will be impressed, this
      //is where that's handled.
      if(attitude[v]+effpower>cap)
      {
         if(attitude[v]>cap)effpower=0;
         else effpower = cap - attitude[v];
      }
   }

   //Finally, apply the effect.
   attitude[v]+=effpower;

   if(attitude[v]<0)attitude[v]=0;
   if(attitude[v]>100)attitude[v]=100;
}

/* returns the amount of heat associated with a given crime */
int lawflagheat(int lawflag)
{
   // Note that for the purposes of this function, we're not looking at how severe the crime is,
   // but how vigorously it is pursued by law enforcement. This determines how quickly they raid
   // you for it, and how much of a penalty you get in court for it. Some crimes are inflated
   // heat, others are deflated (such as the violent crimes).
   //
   // - Jonathan S. Fox
   switch(lawflag)
   {
      case LAWFLAG_TREASON:return 100;
      case LAWFLAG_TERRORISM:return 100;
      case LAWFLAG_MURDER:return 20;
      case LAWFLAG_KIDNAPPING:return 20;
      case LAWFLAG_BANKROBBERY:return 20;
      case LAWFLAG_ARSON:return 50;
      case LAWFLAG_BURNFLAG:return 0;
      case LAWFLAG_SPEECH:return 0;
      case LAWFLAG_BROWNIES:return 20;
      case LAWFLAG_ESCAPED:return 50;
      case LAWFLAG_HELPESCAPE:return 50;
      case LAWFLAG_JURY:return 0;
      case LAWFLAG_RACKETEERING:return 50;
      case LAWFLAG_EXTORTION:return 20;
      case LAWFLAG_ARMEDASSAULT:return 0;   // XXX: This is on the same level as "harmful speech"?
      case LAWFLAG_ASSAULT:return 0;        // Fox: Yes. You get too many assault charges to put heat on it.
      case LAWFLAG_CARTHEFT:return 0;
      case LAWFLAG_CCFRAUD:return 20;
      case LAWFLAG_THEFT:return 0;
      case LAWFLAG_PROSTITUTION:return 0;
      case LAWFLAG_HIREILLEGAL:return 10;
         //case LAWFLAG_GUNUSE:return 1;
         //case LAWFLAG_GUNCARRY:return 0;
      case LAWFLAG_COMMERCE:return 20;
      case LAWFLAG_INFORMATION:return 50;
      case LAWFLAG_BURIAL:return 0;
      case LAWFLAG_BREAKING:return 0;
      case LAWFLAG_VANDALISM:return 0;
      case LAWFLAG_RESIST:return 10;
      case LAWFLAG_DISTURBANCE:return 0;
      case LAWFLAG_PUBLICNUDITY:return 5;
      case LAWFLAG_ATHLETICS:return 0;
      case LAWFLAG_LOITERING:return 0;
         
         //Terra Vitae laws
       case LAWFLAG_ADULTERY: return 20;
       case LAWFLAG_HOMOSEXUALITY: return 20;
      case LAWFLAG_MAGIC: return 50;
      case LAWFLAG_SUPERHUMAN: return 100;
      case LAWFLAG_SEXUALTREASON: return 100;
         
      default:return 0;
   }
}

// Determines the number of subordinates a creature may command
int maxsubordinates(const Creature& cr)
{
   //brainwashed recruits can't recruit normally
   if(cr.flag & CREATUREFLAG_BRAINWASHED)return 0;

   int recruitcap = 0;
   //Cap based on juice and persuasion, modified from Terra Vitae mod
   recruitcap = MIN(cr.juice / 25, cr.get_skill(SKILL_PERSUASION) / 2);
   //Cap for founder
   if(cr.hireid == -1 && cr.align == 1) recruitcap += 6;
   
   return MAX(recruitcap,0);
}

// Determines the number of subordinates a creature may recruit,
// based on their max and the number they already command
int subordinatesleft(const Creature& cr)
{
   int recruitcap=maxsubordinates(cr);
   for(int p=0;p<len(pool);p++)
      // ignore seduced and brainwashed characters
      if(pool[p]->hireid==cr.id&&pool[p]->alive&&!(pool[p]->flag&(CREATUREFLAG_LOVESLAVE|CREATUREFLAG_BRAINWASHED)))
         recruitcap--;
   if(recruitcap>0) return recruitcap;
   else return 0;
}

// Determines the number of love slaves a creature has
int loveslaves(const Creature& cr)
{
   int loveslaves=0;
   for(int p=0; p<len(pool); p++)
      // If subordinate and a love slave
      if(pool[p]->hireid == cr.id && pool[p]->alive && pool[p]->flag & CREATUREFLAG_LOVESLAVE)
         loveslaves++;
   return loveslaves;
}

// Determines the number of love slaves a creature may recruit,
// based on max minus number they already command
int loveslavesleft(const Creature& cr)
{
   // Get maximum lovers
   int loveslaveseductioncap = cr.get_skill(SKILL_SEDUCTION)/2+1;
   int loveslavejuicecap = 1 + (cr.juice / 25);
   int betweenloveslavecap = 0;
   
   //Terra Vitae: sticky part, prevent the player from creating an infinite network of loveslaves!
   if ((cr.hireid == -1) || (cr.type == CREATURE_TERRAVITAE_LEADER)) //No juice limits for LCS or TV leaders!
      betweenloveslavecap = loveslaveseductioncap;
   else
      betweenloveslavecap = min(loveslavejuicecap, loveslaveseductioncap);
    
   // -1 if they're a love slave (their boss is a lover)
   if(cr.flag & CREATUREFLAG_LOVESLAVE) betweenloveslavecap--;

   // Subtract number of love slaves they have
   betweenloveslavecap -= loveslaves(cr);

   // If they can have more, return that number
   if(betweenloveslavecap > 0) return betweenloveslavecap;
   // If they're at 0 or less, return 0
   else return 0;
}

// Determines the number of recruitment meetings a creature has scheduled
int scheduledmeetings(const Creature& cr)
{
   int meetings=0;
   for(int p=len(recruit)-1;p>=0;p--)
      // If meeting is with this creature
      if(recruit[p]->recruiter_id == cr.id) meetings++;
   return meetings;
}

// Determines the number of dates a creature has scheduled
int scheduleddates(const Creature& cr)
{
   int dates=0;
   for(int p=len(date)-1;p>=0;p--)
      // Does this creature have a list of dates scheduled?
      if(date[p]->mac_id==cr.id)
      {  dates=len(date[p]->date); break; }
   return dates;
}

/* common - random issue by public interest */
int randomissue(bool core_only)
{
   int interest_array[VIEWNUM],total_interest=0;
   int numviews=core_only?VIEWNUM-6:((endgamestate>=ENDGAME_CCS_DEFEATED||!ccscherrybusted)?VIEWNUM-1:VIEWNUM);
   for(int i=0;i<numviews;i++)
   {
      interest_array[i]=public_interest[i]+total_interest+25;
      total_interest+=public_interest[i]+25;
   }
   int roll=LCSrandom(total_interest);
   for(int i=0;i<numviews;i++) if(roll<interest_array[i]) return i;
   return VIEW_MOOD;
}

// Prompt to turn new recruit into a sleeper
void sleeperize_prompt(Creature &converted, Creature &recruiter, int y)
{
   bool selection=false;
   int formeralign = converted.align;
   while(true)
   {
      move(y,0);
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      addstr("In what capacity will ");
      addstr(converted.name);
      addstr(" best serve the Liberal cause?");
      move(y+2,0);
      set_color(COLOR_WHITE,COLOR_BLACK,!selection);
      addstr(selection?"   ":"-> ");
      addstr("Come to ");
      addstr(location[recruiter.location]->getname(-1,true));
      addstr(" as a ");
      set_color(COLOR_GREEN,COLOR_BLACK,!selection);
      addstr("regular member");
      set_color(COLOR_WHITE,COLOR_BLACK,!selection);
      addstr(".");
      move(y+3,0);
      set_color(COLOR_WHITE,COLOR_BLACK,selection);
      addstr(selection?"-> ":"   ");
      addstr("Stay at ");
      addstr(location[converted.worklocation]->getname(-1,true));
      addstr(" as a ");
      set_color(COLOR_CYAN,COLOR_BLACK,selection);
      addstr("sleeper agent");
      set_color(COLOR_WHITE,COLOR_BLACK,selection);
      addstr(".");

      int c=getkey();
      
      if((c=='x'||c==ENTER||c==ESC||c==SPACEBAR)&&selection)
      {
         converted.flag |= CREATUREFLAG_SLEEPER;
         converted.location = converted.worklocation;
         location[converted.worklocation]->mapped=1;
         location[converted.worklocation]->hidden=0;
         converted.base = converted.worklocation;
         liberalize(converted,false);
         SeekRecruitSpouse(converted,1,y+6);
         break;
      }
      else if((c=='x'||c==ENTER||c==ESC||c==SPACEBAR)&&!selection)
      {
         converted.location=recruiter.location;
         converted.base=recruiter.base;
         liberalize(converted,false);
         SeekRecruitSpouse(converted,0,y+6);
         break;
      }
      else if(c==interface_pgup||c==KEY_UP  ||c==KEY_LEFT||
            c==interface_pgdn||c==KEY_DOWN||c==KEY_RIGHT) selection=!selection;
   }
}

/* common - Sort a list of creatures.*/
void sortliberals(std::vector<Creature *>& liberals, short sortingchoice, bool dosortnone)
{
   if(!dosortnone&&sortingchoice==SORTING_NONE) return;
   switch(sortingchoice)
   {
   case SORTING_NONE: sort(liberals.begin(),liberals.end(),sort_none); break;
   case SORTING_NAME: sort(liberals.begin(),liberals.end(),sort_name); break;
   case SORTING_LOCATION_AND_NAME: sort(liberals.begin(),liberals.end(),sort_locationandname); break;
   case SORTING_SQUAD_OR_NAME: sort(liberals.begin(),liberals.end(),sort_squadorname); break;
   }
}

/* The following boolean functions will return true if first is supposed to be
   before second in the list. */
bool sort_none(const Creature* first, const Creature* second) //This will sort sorted back to unsorted.
{
   for(int j=0;j<len(pool);j++)
      if(pool[j]==first) return true;
      else if(pool[j]==second) return false;
   return false;
}

bool sort_locationandname(const Creature* first, const Creature* second)
{
   return first->location<second->location
       ||(first->location==second->location
        &&sort_name(first,second));
}

bool sort_squadorname(const Creature* first, const Creature* second)
{  // Use getsquad to treat members of a new squad being assembled as if not in a squad.
   bool first_in_squad = getsquad(first->squadid)!=-1;
   bool second_in_squad = getsquad(second->squadid)!=-1;
   bool a = ((first_in_squad && !second_in_squad) //Squad member should come before squadless.
          || (first_in_squad
         && first->squadid < second->squadid) //Older squads above newer.
         || (!first_in_squad && !second_in_squad
         && sort_name(first,second))); //Sort squadless by name.
   //Sort members of same squad in the order they are in the squad.
   if(first_in_squad && first->squadid == second->squadid)
      for(int j=0;j<6;j++)
      {
         if(squad[getsquad(first->squadid)]->squad[j]->id == first->id) return true;
         else if(squad[getsquad(first->squadid)]->squad[j]->id == second->id) return false;
      }
   return a;
}

/* common - Prompt to decide how to sort liberals.*/
void sorting_prompt(short listforsorting)
{
   erase();
   move(1,1);
   set_color(COLOR_WHITE,COLOR_BLACK,0);
   addstr("Choose how to sort list of ");
   switch(listforsorting)
   {
      case SORTINGCHOICE_LIBERALS: addstr("active Liberals.");break;
      case SORTINGCHOICE_HOSTAGES: addstr("hostages.");break;
      case SORTINGCHOICE_CLINIC: addstr("Liberals in hospital.");break;
      case SORTINGCHOICE_JUSTICE: addstr("oppressed Liberals.");break;
      case SORTINGCHOICE_SLEEPERS: addstr("sleepers.");break;
      case SORTINGCHOICE_DEAD: addstr("dead people.");break;
      case SORTINGCHOICE_AWAY: addstr("people away.");break;
      case SORTINGCHOICE_ACTIVATE: addstr("Liberal activity.");break;
      case SORTINGCHOICE_ACTIVATESLEEPERS: addstr("sleeper activity.");break;
      case SORTINGCHOICE_ASSEMBLESQUAD: addstr("available Liberals.");break;
      case SORTINGCHOICE_BASEASSIGN: addstr("squadless members.");break;
      default: addstr("ERROR: INVALID VALUE FOR SORTINGCHOICE!");break;
   }
   move(3,2);
   addstr("A - No sorting.");
   move(4,2);
   addstr("B - Sort by name.");
   move(5,2);
   addstr("C - Sort by location and name.");
   move(6,2);
   addstr("D - Sort by squad or name.");

   while(true)
   {
      int c=getkey();

      if(c=='a')
      {  activesortingchoice[listforsorting]=SORTING_NONE; break; }
      else if(c=='b')
      {  activesortingchoice[listforsorting]=SORTING_NAME; break; }
      else if(c=='c')
      {  activesortingchoice[listforsorting]=SORTING_LOCATION_AND_NAME; break; }
      else if(c=='d')
      {  activesortingchoice[listforsorting]=SORTING_SQUAD_OR_NAME; break; }
      else if(c=='x'||c==ENTER||c==ESC||c==SPACEBAR) break;
   }
}

/* common - Returns appropriate sortingchoice enum value for a reviewmode enum value.
          Is currently unnecessary unless the enums are changed.*/
short reviewmodeenum_to_sortingchoiceenum(short reviewmode)
{
   switch(reviewmode)
   {
   case REVIEWMODE_LIBERALS: return SORTINGCHOICE_LIBERALS;
   case REVIEWMODE_HOSTAGES: return SORTINGCHOICE_HOSTAGES;
   case REVIEWMODE_CLINIC: return SORTINGCHOICE_CLINIC;
   case REVIEWMODE_JUSTICE: return SORTINGCHOICE_JUSTICE;
   case REVIEWMODE_SLEEPERS: return SORTINGCHOICE_SLEEPERS;
   case REVIEWMODE_DEAD: return SORTINGCHOICE_DEAD;
   case REVIEWMODE_AWAY: return SORTINGCHOICE_AWAY;
   default: return 0;//-1;
   }
}

/* common - Displays options to choose from and returns an int corresponding
          to the index of the option in the vector. */
int choiceprompt(const string &firstline, const string &secondline,
               const vector<string> &option, const string &optiontypename,
               bool allowexitwochoice, const string &exitstring)
{
   int page=0;

   while(true)
   {
      erase();
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(0,0);
      addstr(firstline);
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      move(1,0);
      addstr(secondline);

      //Write options
      for(int p=page*19,y=2; p<len(option)&&p<page*19+19; p++,y++)
      {
         mvaddchar(y,0,'A'+y-2);addstr(" - ");
         addstr(option[p]);
      }

      set_color(COLOR_WHITE,COLOR_BLACK,0);
      move(22,0);
      switch(optiontypename[0])
      {
      case 'a': case 'e': case 'i': case 'o': case 'u':
      case 'A': case 'E': case 'I': case 'O': case 'U':
         addstr("Press a Letter to select an "+optiontypename); break;
      default:
         addstr("Press a Letter to select a "+optiontypename); break;
      }
      move(23,0);
      addpagestr();
      move(24,0);
      if(allowexitwochoice) addstr("Enter - "+exitstring);

      int c=getkey();

      //PAGE UP
      if((c==interface_pgup||c==KEY_UP||c==KEY_LEFT)&&page>0) page--;
      //PAGE DOWN
      if((c==interface_pgdn||c==KEY_DOWN||c==KEY_RIGHT)&&(page+1)*19<len(option)) page++;

      if(c>='a'&&c<='s')
      {
         int p=page*19+c-'a';
         if(p<len(option)) return p;
      }

      if(allowexitwochoice&&(c=='x'||c==ENTER||c==ESC||c==SPACEBAR)) break;
   }
   return -1;
}

/* common - Displays a list of things to buy and returns an int corresponding
          to the index of the chosen thing in the nameprice vector. */
int buyprompt(const string &firstline, const string &secondline,
            const vector< pair<string,int> > &nameprice, int namepaddedlength,
            const string &producttype, const string &exitstring)
{
   int page=0;

   while(true)
   {
      erase();
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      move(0,0);
      addstr(firstline);
      move(1,0);
      addstr(secondline);

      //Write wares and prices
      for(int p=page*19,y=2; p<len(nameprice)&&p<page*19+19; p++)
      {
         if(nameprice[p].second > ledger.get_funds())
          set_color(COLOR_BLACK,COLOR_BLACK,1);
         else set_color(COLOR_WHITE,COLOR_BLACK,0);
         mvaddchar(y,0,'A'+y-2);addstr(" - ");
         addstr(nameprice[p].first);
         move(y++, namepaddedlength+4); //Add 4 for start of line, eg "A - ".
         addstr("$"+tostring(nameprice[p].second));
      }

      set_color(COLOR_WHITE,COLOR_BLACK,0);
      move(22,0);
      switch(producttype[0])
      {
      case 'a': case 'e': case 'i': case 'o': case 'u':
      case 'A': case 'E': case 'I': case 'O': case 'U':
         addstr("Press a Letter to select an "+producttype); break;
      default:
         addstr("Press a Letter to select a "+producttype); break;
      }
      move(23,0);
      addpagestr();
      move(24,0);
      addstr("Enter - "+exitstring);

      int c=getkey();

      //PAGE UP
      if((c==interface_pgup||c==KEY_UP||c==KEY_LEFT)&&page>0) page--;
      //PAGE DOWN
      if((c==interface_pgdn||c==KEY_DOWN||c==KEY_RIGHT)&&(page+1)*19<len(nameprice)) page++;

      if(c>='a'&&c<='s')
      {
         int p=page*19+c-'a';
         if(p<len(nameprice) && nameprice[p].second <= ledger.get_funds())
          return p;
      }

      if(c=='x'||c==ENTER||c==ESC||c==SPACEBAR) break;
   }
   return -1;
}

/* tells how many total members a squad has (including dead members) */
int squadsize(const squadst *st)
{
   int partysize=0;
   if(st) for(int p=0;p<6;p++) if(st->squad[p]) partysize++;
   return partysize;
}

/* tells how many members a squad has who are alive */
int squadalive(const squadst *st)
{
   int partyalive=0;
   if(st) for(int p=0;p<6;p++) if(st->squad[p]) if(st->squad[p]->alive) partyalive++;
   return partyalive;
}

/* Finds the gender of the Terra Vitae leader and returns a pronoun */
const char *tv_leader_hisher()
{
   Creature *LocalCreature = &uniqueCreatures.TV_Leader();
   
   if (LocalCreature->gender_conservative == GENDER_MALE)
      return "his";
   else if (LocalCreature->gender_conservative == GENDER_FEMALE)
      return "her";
   else
      return "its";
}

   
/* criminalizes (or not) depending on sexual freedom laws and skills */
void check_for_sexual_crimes(Creature &master, Creature &slave, char circumstance)
{
   /*
    Circumstances key: lower-case letters indicate that no permanent relationship (i.e. no love-enslavement) has taken place. They are harder for law-enforcement to find.
   Upper case letters indicate that a permanent relationship has been established. 
    Key codes are:
    v = you have returned from a vacation, and will meet tomorrow
    L = you have decided to start a permanent relationship, with no extra strings attached
    M = the 'master' is already married to the 'slave', and may be guilty ahead of time
    Q = the slave was a sleeper and is now quitting xer job
    A = the slave was a sleeper, but has been arrested for thievery on the LCS' behalf
    F = the slave was a sleeper, but has been fired for snooping
    */
   int checktreason = 1, checkaddultery = 1, checkhomo = 1;
   int difficulty;
   int chargetreason = 0, chargeadultery = 0, chargehomo = 0;
    int jealousyscore = 0;
   
   //Step 1: if the slave is a sleeper, then the law is unaware of the existence of the relationship, and will ignore it. The exception is if they are both sleepers, in which case the law is well aware of it!
   if (slave.flag & CREATUREFLAG_SLEEPER)
   {
      if (!(master.flag & CREATUREFLAG_SLEEPER))
      {
         //Both sleepers, so any secret marital relationships not explored. However, can still be guilty of sexual treason or homosexuality.
         checkaddultery = 0;
      }
      else
         return; //Nothing to see here, ociffer!
   }
   
   //Step 2: determine the difficulty of the resulting skill checks to avoid being caught (assuming that you are doing anything criminal, that is).
   switch (circumstance)
   {
      case 'v': difficulty = DIFFICULTY_VERYEASY; break;
      case 'L': difficulty = DIFFICULTY_EASY - law[LAW_PRIVACY]; break;
      case 'Q': difficulty = DIFFICULTY_EASY - law[LAW_PRIVACY]; break;
      case 'M': difficulty = DIFFICULTY_EASY - law[LAW_PRIVACY]; break;
      case 'A': difficulty = DIFFICULTY_AVERAGE; break;
      case 'F': difficulty = DIFFICULTY_AVERAGE; break;
      default:
         erase();
         move(14,1);
         addstr("Your sexual adventures have revealed that you have bed bugs!");
         move(15,1);
         addstr("check_for_sexual_crimes is being called with circumstance type ");
         addstr(circumstance);
         addstr(".");
         getch();
         difficulty = DIFFICULTY_EASY;
         break;
   }
   
   //Step 3: check for the impact of laws.
   if (law[LAW_GAY] >= 0)
      checkhomo = 0; //Homosexuality is not illegal.
   if (law[LAW_SEXUALFREEDOM] >= 0)
      checkaddultery = 0; //Adultery may or may not still be illegal, but isn't being looked for.
   if (law[LAW_SEXUALFREEDOM] > -2)
      checktreason = 0; //Sexual treason is not a crime.
   
   
   //Step 4: start running through the possible crimes...
   //Homosexuality is defined as having a sexual relationship with a person of your gender. This is the gender that the conservatives see in you, not what you choose yourself!
   if (checkhomo)
   {
      if (slave.gender_conservative == master.gender_conservative)
      {
         if (!slave.skill_check(SKILL_STREETSENSE, difficulty) || !master.skill_check(SKILL_STREETSENSE, difficulty))
         {
          //Failed to keep the cops from simply noticing
          if (!slave.skill_check(SKILL_DISGUISE, difficulty) || !master.skill_check(SKILL_DISGUISE, difficulty))
             chargehomo = 1; //Failed to disguise it as Platonic
         }
      }
   }
   
   //Adultery is defined as having a sexual relationship with more than one person. For now, only the master is capable of doing this, since the slave is freshly-recruited into the LCS.
   if (checkaddultery)
   {
      if ((master.flag & CREATUREFLAG_LOVESLAVE) || (loveslaves(master) > 1))
      {
         if (!master.skill_check(SKILL_STREETSENSE, difficulty))
         {
          //Failed to keep the cops from noticing
          if (!master.skill_check(SKILL_STEALTH, difficulty))
             chargeadultery = 1; //Failed to hide your liasons
         }
      }
   }
   
   //Sexual treason is having sex against the interests of the state. To be guilty of it, you must have native (not-juice-modified) Health and Intelligence adding up to 18 or more, and your mate must be Conservatively inappropriate. Appropriate mates include any Important Conservative, as well as any other conservative whose Health and Intelligence add up to 18 or more.
   if (checktreason)
   {
      if (((master.get_attribute(ATTRIBUTE_HEALTH, false) + master.get_attribute(ATTRIBUTE_INTELLIGENCE, false)) >= 18) || ((slave.get_attribute(ATTRIBUTE_HEALTH, false) + slave.get_attribute(ATTRIBUTE_INTELLIGENCE, false)) >= 18))
      {
         //You are of sufficient quality to be capable of sexual treason. Now let's see about your mate.
         if (slave.align == ALIGN_CONSERVATIVE)
         {
          //Either your mate is still conservative and you're still dating (legal), or your mate is a sleeper (illegal, but nobody's going to notice because they think xe's still conservative).
          if ((slave.get_attribute(ATTRIBUTE_HEALTH, false) + slave.get_attribute(ATTRIBUTE_INTELLIGENCE, false)) >= 10)
             checktreason = 0; //Your mate is appropriate! Good conservative law-abiding citizen!
          else
          {
             switch (slave.type)
             {
                case CREATURE_CORPORATE_CEO:
                case CREATURE_CORPORATE_MANAGER:
                case CREATURE_JUDGE_CONSERVATIVE:
                case CREATURE_SCIENTIST_EMINENT:
                case CREATURE_NEWSANCHOR:
                case CREATURE_RADIOPERSONALITY:
                case CREATURE_POLITICIAN:
                case CREATURE_MILITARYOFFICER:
                case CREATURE_CCS_ARCHCONSERVATIVE:
                   checktreason = 0; //Again, appropriate!
                   break;
                default:
                   break;
             }
          }
          
          if (checktreason == 0)
             chargeadultery = 0; //If it's not sexual treason because your mate is appropriate, then would-be adultery charges are waived
         }
         
         if (checktreason)
         {
          //Your mate wasn't appropriate; you're guilty. Are you found out?
          if (!master.skill_check(SKILL_STREETSENSE, difficulty) || !slave.skill_check(SKILL_STREETSENSE, difficulty))
          {
             //You weren't able to do it when nobody was looking
             if (!master.skill_check(SKILL_STEALTH, difficulty))
                chargetreason = 1; //Failed to hide your liasons
          }
         }
      }
   }
   
    //Step 5: Charge anyone caught
   if (chargehomo || chargeadultery || chargetreason)
   {
      erase();
      
      if (chargehomo)
      {
         move(4, 1);
         addstr(master.name, gamelog);
         addstr(" and ", gamelog);
         addstr(slave.name, gamelog);
         addstr(" are now wanted for ", gamelog);
         move(5, 1);
         addstr("homosexuality!", gamelog);
         criminalize(master, LAWFLAG_HOMOSEXUALITY);
         criminalize(slave, LAWFLAG_HOMOSEXUALITY);
         gamelog.newline();
      }
      
      if (chargeadultery)
      {
         move(7, 1);
         addstr(master.name, gamelog);
         addstr(" is now wanted for adultery!", gamelog);
         criminalize(master, LAWFLAG_ADULTERY);
         gamelog.newline();
      }
      
      if (chargetreason)
      {
         move(9, 1);
         if (((master.get_attribute(ATTRIBUTE_HEALTH, false) + master.get_attribute(ATTRIBUTE_INTELLIGENCE, false)) >= 18) && !master.crimes_suspected[LAWFLAG_SEXUALTREASON]) //Can only have one count of sexual treason
         {
          addstr(master.name, gamelog);
          addstr(" is now wanted for sexual treason!", gamelog);
          criminalize(master, LAWFLAG_SEXUALTREASON);
          gamelog.newline();
         }
         
         move(10, 1);
         if (((slave.get_attribute(ATTRIBUTE_HEALTH, false) + slave.get_attribute(ATTRIBUTE_INTELLIGENCE, false)) >= 18) && !slave.crimes_suspected[LAWFLAG_SEXUALTREASON]) //Can only have one count of sexual treason
         {
          addstr(slave.name, gamelog);
          addstr(" is now wanted for sexual treason!", gamelog);
          criminalize(slave, LAWFLAG_SEXUALTREASON);
          gamelog.newline();
         }
          
          getch();
      }
      
      getch();
   }
    
    //Step 6: Do murderers know who you are?
    switch (circumstance)
    {
       case 'v': difficulty = DIFFICULTY_VERYEASY; break;
       case 'L': difficulty = DIFFICULTY_EASY; break;
       case 'Q': difficulty = DIFFICULTY_EASY; break;
       case 'M': difficulty = DIFFICULTY_EASY; break;
       case 'A': difficulty = DIFFICULTY_AVERAGE; break;
       case 'F': difficulty = DIFFICULTY_AVERAGE; break;
       default:
          erase();
          move(14,1);
          addstr("Your would-be murderer got sucked dry by bed bugs!");
          getch();
          difficulty = DIFFICULTY_EASY;
          break;
    }
    
    //Step 7: Do the murderers find you?
    if (!master.skill_check(SKILL_STEALTH, difficulty))
    {
        move(12, 1);
        addstr(slave.name, gamelog);
        addstr("'s jilted would-be lover is aware of you!", gamelog);
        offended_murderers++;
    }
    else if (!LCSrandom(6))
        faction_army_weakening(SIEGE_MURDERERS, 1);
}


/* adds influence to all lobbies of the appropriate creature type directed by their influence */
void adjust_lobby_influence(int creaturetype, int magnitude)
{
   int l;
   
   for (l = 0; l < lobbies.size(); l++)
   {
      if (lobbies[l]->LobbyCreatures[creaturetype])
      {
         lobbies[l]->influence += magnitude; //Influence can go over 100 or less than 0, but lobbies can't move alignment by more than one step per month
      }
   }
   
   
}


/* finds out how often super-powered minions should spawn in a particular city */
int get_supervillain_minion_probability_by_city(int city)
{
   int i = 0;
   
   for (i = 0; i < 3; i++)
   {
      if (uniqueCreatures.Get_Supervillain_Type(i) == SUPERVILLAIN_TYPE_NOVILLAIN)
         continue;
      else if (location[uniqueCreatures.Supervillain(i).location]->city == city)
         return uniqueCreatures.Recall_Evil_Plan_Status(i);
   }
   
   return 0;
}


/* determines whether an offendable faction has been defeated / empowered by movies */
int faction_movie_victory(int factionstoryid)
{
   int genrelist[GENRENUM], protagonistlist[VIEWNUM], settinglist[VIEWNUM];
   int i = 0, j = 0, scoretally = 0, reqtally = 0, targetalignment = -1, isprotagonist = -1;
   
   for (i = 0; i < GENRENUM; i++)
      genrelist[i] = 0;
   for (i = 0; i < VIEWNUM; i++)
   {
      protagonistlist[i] = 0;
      settinglist[i] = 0;
   }
   
   //Each enemy faction has its list of genres, protagonists, and settings
   switch (factionstoryid)
   {
      case NEWSSTORY_FACTIONDEFEAT_POLICE:
         genrelist[GENRE_ACTION]++;
         genrelist[GENRE_COMEDY]++;
         genrelist[GENRE_NOIR]++;
         protagonistlist[VIEW_DEATHPENALTY]++;
         protagonistlist[VIEW_POLICEBEHAVIOR]++;
         protagonistlist[VIEW_PRISONS]++;
         protagonistlist[VIEW_JUSTICES]++;
         settinglist[VIEW_DEATHPENALTY]++;
         settinglist[VIEW_POLICEBEHAVIOR]++;
         settinglist[VIEW_JUSTICES]++;
         settinglist[VIEW_DRUGS]++;
         break;
      case NEWSSTORY_FACTIONDEFEAT_CORPORATIONS:
         genrelist[GENRE_ACTION]++;
         genrelist[GENRE_ADVENTURE]++;
         genrelist[GENRE_SCIFI]++;
         protagonistlist[VIEW_SWEATSHOPS]++;
         protagonistlist[VIEW_POLLUTION]++;
         protagonistlist[VIEW_CORPORATECULTURE]++;
         protagonistlist[VIEW_CEOSALARY]++;
         settinglist[VIEW_FOOD]++;
         settinglist[VIEW_SWEATSHOPS]++;
         settinglist[VIEW_POLLUTION]++;
         settinglist[VIEW_CORPORATECULTURE]++;
         settinglist[VIEW_CEOSALARY]++;
         settinglist[VIEW_BIODIVERSITY]++;
         break;
      case NEWSSTORY_FACTIONDEFEAT_CIA:
         genrelist[GENRE_SPY]++;
         genrelist[GENRE_SPACEOPERA]++;
         protagonistlist[VIEW_TORTURE]++;
         protagonistlist[VIEW_INTELLIGENCE]++;
         protagonistlist[VIEW_FREESPEECH]++;
         protagonistlist[VIEW_PATRIOTISM]++;
         protagonistlist[VIEW_LIBERALCRIMESQUAD]++;
         protagonistlist[VIEW_LIBERALCRIMESQUADPOS]++;
         protagonistlist[VIEW_CONSERVATIVECRIMESQUAD]++;
         settinglist[VIEW_INTELLIGENCE]++;
         settinglist[VIEW_SEXUALFREEDOM]++;
         settinglist[VIEW_UNITEDNATIONS]++;
         settinglist[VIEW_LIBERALCRIMESQUAD]++;
         settinglist[VIEW_TERRAVITAE]++;
         break;
      case NEWSSTORY_FACTIONDEFEAT_CCS:
         genrelist[GENRE_COMEDY]++;
         genrelist[GENRE_SPY]++;
         genrelist[GENRE_WAR]++;
         protagonistlist[VIEW_ATHLETICS]++;
         protagonistlist[VIEW_CIVILRIGHTS]++;
         protagonistlist[VIEW_IMMIGRATION]++;
         protagonistlist[VIEW_AMERINDIANS]++;
         protagonistlist[VIEW_LIBERALCRIMESQUAD]++;
         protagonistlist[VIEW_LIBERALCRIMESQUADPOS]++;
         protagonistlist[VIEW_TERRAVITAE]++;
         protagonistlist[VIEW_CONSERVATIVECRIMESQUAD]++;
         settinglist[VIEW_FREESPEECH]++;
         settinglist[VIEW_ELECTIONS]++;
         settinglist[VIEW_LIBERALCRIMESQUADPOS]++;
         settinglist[VIEW_CONSERVATIVECRIMESQUAD]++;
         break;
      case NEWSSTORY_FACTIONDEFEAT_SUPERHEROES:
         genrelist[GENRE_ADVENTURE]++;
         genrelist[GENRE_SCIFI]++;
         genrelist[GENRE_SPACEOPERA]++;
         genrelist[GENRE_SUPERHERO]++;
         protagonistlist[VIEW_NUCLEARPOWER]++;
         protagonistlist[VIEW_PATRIOTISM]++;
         protagonistlist[VIEW_GENETICS]++;
         protagonistlist[VIEW_MILITARY]++;
         protagonistlist[VIEW_SUPERHUMANS]++;
         settinglist[VIEW_UNITEDNATIONS]++;
         settinglist[VIEW_AMRADIO]++;
         settinglist[VIEW_SUPERHUMANS]++;
         settinglist[VIEW_TERRAVITAE]++;
         break;
      case NEWSSTORY_FACTIONDEFEAT_SUPERCRIMINALS:
         genrelist[GENRE_DISASTER]++;
         genrelist[GENRE_FANTASY]++;
         genrelist[GENRE_HORROR]++;
         genrelist[GENRE_MONSTER]++;
         genrelist[GENRE_SUPERHERO]++;
         protagonistlist[VIEW_TORTURE]++;
         protagonistlist[VIEW_SUPERHUMANS]++;
         settinglist[VIEW_NUCLEARPOWER]++;
         settinglist[VIEW_ANIMALRESEARCH]++;
         settinglist[VIEW_GENETICS]++;
         settinglist[VIEW_TORTURE]++;
         settinglist[VIEW_CABLENEWS]++;
         settinglist[VIEW_CONSERVATIVECRIMESQUAD]++;
         break;
      case NEWSSTORY_FACTIONDEFEAT_MAFIA:
         genrelist[GENRE_DRAMA]++;
         genrelist[GENRE_MARTIALARTS]++;
         genrelist[GENRE_NOIR]++;
         genrelist[GENRE_ROMANCE]++;
         protagonistlist[VIEW_TAXES]++;
         protagonistlist[VIEW_GUNCONTROL]++;
         protagonistlist[VIEW_IMMIGRATION]++;
         protagonistlist[VIEW_ELECTIONS]++;
         settinglist[VIEW_POLICEBEHAVIOR]++;
         settinglist[VIEW_CIVILRIGHTS]++;
         settinglist[VIEW_PRISONS]++;
         settinglist[VIEW_ELECTIONS]++;
         break;
      case NEWSSTORY_FACTIONDEFEAT_GANGS:
         genrelist[GENRE_MARTIALARTS]++;
         genrelist[GENRE_NOIR]++;
         genrelist[GENRE_PORNOGRAPHY]++;
         protagonistlist[VIEW_TAXES]++;
         protagonistlist[VIEW_CIVILRIGHTS]++;
         protagonistlist[VIEW_DRUGS]++;
         protagonistlist[VIEW_PRISONS]++;
         settinglist[VIEW_DEATHPENALTY]++;
         settinglist[VIEW_TAXES]++;
         settinglist[VIEW_GUNCONTROL]++;
         settinglist[VIEW_IMMIGRATION]++;
         break;
      case NEWSSTORY_FACTIONDEFEAT_AMRADIO:
         genrelist[GENRE_ROMANCE]++;
         genrelist[GENRE_WAR]++;
         genrelist[GENRE_WESTERN]++;
         protagonistlist[VIEW_GAY]++;
         protagonistlist[VIEW_WOMEN]++;
         protagonistlist[VIEW_RELIGION]++;
         protagonistlist[VIEW_AMRADIO]++;
         settinglist[VIEW_PATRIOTISM]++;
         settinglist[VIEW_WOMEN]++;
         settinglist[VIEW_ATHLETICS]++;
         settinglist[VIEW_MILITARY]++;
         settinglist[VIEW_AMRADIO]++;
         settinglist[VIEW_LIBERALCRIMESQUADPOS]++;
         break;
      case NEWSSTORY_FACTIONDEFEAT_CABLENEWS:
         genrelist[GENRE_DISASTER]++;
         genrelist[GENRE_MONSTER]++;
         genrelist[GENRE_MYSTERY]++;
         genrelist[GENRE_WAR]++;
         protagonistlist[VIEW_CEOSALARY]++;
         protagonistlist[VIEW_MILITARY]++;
         protagonistlist[VIEW_UNITEDNATIONS]++;
         protagonistlist[VIEW_ELECTIONS]++;
         protagonistlist[VIEW_CABLENEWS]++;
         settinglist[VIEW_GAY]++;
         settinglist[VIEW_CORPORATECULTURE]++;
         settinglist[VIEW_CABLENEWS]++;
         settinglist[VIEW_LIBERALCRIMESQUADPOS]++;
         break;
      case NEWSSTORY_FACTIONDEFEAT_CHURCH:
         genrelist[GENRE_FANTASY]++;
         genrelist[GENRE_HORROR]++;
         genrelist[GENRE_WESTERN]++;
         protagonistlist[VIEW_GAY]++;
         protagonistlist[VIEW_ANIMALRESEARCH]++;
         protagonistlist[VIEW_BIODIVERSITY]++;
         protagonistlist[VIEW_RELIGION]++;
         protagonistlist[VIEW_AMERINDIANS]++;
         settinglist[VIEW_GAY]++;
         settinglist[VIEW_WOMEN]++;
         settinglist[VIEW_SEXUALFREEDOM]++;
         settinglist[VIEW_ATHLETICS]++;
         settinglist[VIEW_RELIGION]++;
         settinglist[VIEW_AMERINDIANS]++;
         settinglist[VIEW_CONSERVATIVECRIMESQUAD]++;
         break;
      case NEWSSTORY_FACTIONDEFEAT_MURDERERS:
         genrelist[GENRE_DRAMA]++;
         genrelist[GENRE_MYSTERY]++;
         genrelist[GENRE_ROMANCE]++;
         genrelist[GENRE_PORNOGRAPHY]++;
           protagonistlist[VIEW_FOOD]++;
         protagonistlist[VIEW_SEXUALFREEDOM]++;
         protagonistlist[VIEW_TERRAVITAE]++;
         protagonistlist[VIEW_WOMEN]++;
         settinglist[VIEW_ATHLETICS]++;
         settinglist[VIEW_GUNCONTROL]++;
         settinglist[VIEW_WOMEN]++;
         break;
       case NEWSSTORY_FACTIONDEFEAT_SPORTSTEAMS:
         genrelist[GENRE_ACTION]++;
         genrelist[GENRE_COMEDY]++;
         genrelist[GENRE_PORNOGRAPHY]++;
         protagonistlist[VIEW_ATHLETICS]++;
         protagonistlist[VIEW_SEXUALFREEDOM]++;
         protagonistlist[VIEW_WOMEN]++;
         protagonistlist[VIEW_TERRAVITAE]++;
         settinglist[VIEW_ATHLETICS]++;
         settinglist[VIEW_FREESPEECH]++;
         settinglist[VIEW_SEXUALFREEDOM]++;
         settinglist[VIEW_WOMEN]++;
         settinglist[VIEW_TERRAVITAE]++;
         break;
      default:
         erase();
         addstr("faction_movie_victory(): defeatable faction index ");
         addstr(factionstoryid);
         addstr(" not recognized!");
         getch();
         return 0;
   }
   
   //Now set up movie requirement tally
   for (i = 0; i < GENRENUM; i++)
      reqtally += genrelist[i];
   for (i = 0; i < VIEWNUM; i++)
   {
      reqtally += protagonistlist[i];
      reqtally += settinglist[i];
   }
   switch (moviefrequency)
   {
      case MOVIENUMBER_FREQUENT: reqtally *= 64; break;
      case MOVIENUMBER_COMMON: reqtally *= 32; break;
      case MOVIENUMBER_UNCOMMON: reqtally *= 16; break;
      case MOVIENUMBER_RARE: reqtally *= 8; break;
      case MOVIENUMBER_EXOTIC: reqtally *= 4; break;
      case MOVIENUMBER_NEVER: return 0; //Only possible if the player has been using cheat commands to alter the movie frequency
      default:
         erase();
         addstr("faction_movie_victory(): movie frequency number ");
         addstr(moviefrequency);
         addstr(" not recognized!");
         getch();
         return 0;
   }
   
   //Now tally movie character scores!
   for (i = 0; i < movieactors.size(); i++)
   {
      for (j = 0; j < 2; j++)
      {
         if (j == 0) //About the genre
         {
          if (genrelist[movieactors[i]->genre])
             targetalignment = movieactors[i]->alignment;
          else
             targetalignment = -1;
         }
         else //if (j == 1) / About the protagonist or setting
         {
          if (movieactors[i]->preferredrole == CHARACTERROLE_PROTAGONIST_HENCHMAN)
             isprotagonist = 1;
          else if (movieactors[i]->preferredrole == CHARACTERROLE_LOVEINTEREST)
          {
             if (movieactors[movieactors[i]->lover]->preferredrole == CHARACTERROLE_PROTAGONIST_HENCHMAN)
                isprotagonist = 1;
             else
                isprotagonist = 0;
          }
          else
             isprotagonist = 0;
          
          if (isprotagonist)
          {
             if (protagonistlist[movieactors[i]->issue])
                targetalignment = movieactors[i]->alignment;
             else
                targetalignment = -1;
          }
          else
          {
             if (settinglist[movieactors[i]->issue])
                targetalignment = movieactors[i]->alignment;
             else
                targetalignment = -1;
          }
         }
         
         if (targetalignment >= 0)
         {
          if (movieactors[i]->alive) //Living characters count for more
          {
             switch (targetalignment)
             {
                case CHARACTERALIGN_HERO: scoretally += 16; break; //Heroes count for more
                case CHARACTERALIGN_ANTIHERO: scoretally += 8; break;
                case CHARACTERALIGN_ANTIVILLAIN: scoretally -= 2; break;
                case CHARACTERALIGN_VILLAIN: scoretally -= 8; break;
                default:
                   erase();
                   addstr("faction_movie_victory(): alignment ");
                   addstr(movieactors[i]->alignment);
                   addstr(" for movie character ");
                   addstr(i);
                   addstr(" (");
                   addstr(movieactors[i]->Name);
                   addstr(") not recognized!");
                   getch();
                   break;
             }
          }
          else
          {
             switch (targetalignment)
             {
                case CHARACTERALIGN_HERO: scoretally -= 4; break;
                case CHARACTERALIGN_ANTIHERO: scoretally -= 2; break;
                case CHARACTERALIGN_ANTIVILLAIN: scoretally++; break;
                case CHARACTERALIGN_VILLAIN: scoretally += 2; break;
                default:
                   erase();
                   addstr("faction_movie_victory(): alignment ");
                   addstr(movieactors[i]->alignment);
                   addstr(" for movie character ");
                   addstr(i);
                   addstr(" (");
                   addstr(movieactors[i]->Name);
                   addstr(") not recognized!");
                   getch();
                   break;
             }
          }
         }
      }
   }
   
   if (scoretally > (reqtally * 4))
      return 2; //Decisive heroic (liberal) victory
   else if (scoretally > reqtally)
      return 1; //Moderate heroic (liberal) victory
   else if (scoretally < (reqtally * -4))
      return -2; //Decisive villainous (conservative) victory
   else if (scoretally < (reqtally * -1))
      return -1; //Moderate villainous (conservative) victory
   else
      return 0; //Draw
}

/* Gets the law corresponding to a view for movie-to-army uses */
int get_law_from_view (int view)
{
    switch (view)
    {
        case VIEW_GAY:
          return LAW_GAY;
        case VIEW_DEATHPENALTY:
          return LAW_DEATHPENALTY;
        case VIEW_TAXES:
          return LAW_TAX;
        case VIEW_NUCLEARPOWER:
          return LAW_NUCLEARPOWER;
        case VIEW_ANIMALRESEARCH:
        case VIEW_FOOD:
          return LAW_ANIMALRESEARCH;
        case VIEW_POLICEBEHAVIOR:
        case VIEW_JUSTICES:
          return LAW_POLICEBEHAVIOR;
        case VIEW_TORTURE:
          return LAW_TORTURE;
        case VIEW_INTELLIGENCE:
          return LAW_PRIVACY;
        case VIEW_FREESPEECH:
        case VIEW_AMRADIO:
        case VIEW_CABLENEWS:
        case VIEW_LIBERALCRIMESQUADPOS:
          return LAW_FREESPEECH;
        case VIEW_PATRIOTISM:
          return LAW_FLAGBURNING;
        case VIEW_GENETICS:
        case VIEW_SUPERHUMANS:
          return LAW_SUPERHUMANS;
        case VIEW_GUNCONTROL:
        case VIEW_LIBERALCRIMESQUAD:
        case VIEW_CONSERVATIVECRIMESQUAD:
          return LAW_GUNCONTROL;
        case VIEW_SWEATSHOPS:
          return LAW_LABOR;
        case VIEW_POLLUTION:
          return LAW_POLLUTION;
        case VIEW_CORPORATECULTURE:
        case VIEW_CEOSALARY:
          return LAW_CORPORATE;
        case VIEW_WOMEN:
          return LAW_WOMEN;
        case VIEW_ATHLETICS:
          return LAW_WOMEN;
        case VIEW_SEXUALFREEDOM:
          return LAW_SEXUALFREEDOM;
        case VIEW_CIVILRIGHTS:
          return LAW_CIVILRIGHTS;
        case VIEW_DRUGS:
          return LAW_DRUGS;
        case VIEW_IMMIGRATION:
          return LAW_IMMIGRATION;
        case VIEW_MILITARY:
          return LAW_MILITARY;
        case VIEW_UNITEDNATIONS:
          return LAW_UNITEDNATIONS;
        case VIEW_PRISONS:
          return LAW_PRISONS;
        case VIEW_ELECTIONS:
          return LAW_ELECTIONS;
        case VIEW_BIODIVERSITY:
        case VIEW_TERRAVITAE:
          return LAW_BIODIVERSITY;
        case VIEW_RELIGION:
          return LAW_RELIGION;
        case VIEW_AMERINDIANS:
          return LAW_AMERINDIANS;
        default:
          erase();
          addstr("get_law_from_view(): view ");
          addstr(view);
          addstr(" bad!");
          getch();
          return -1;
    }
}


/* Finds out if murderers are offended by an action */
void check_murderer_offense(int lawflag)
{
    int maxanger = 0, maxforgiveness = 0;
    
    switch (lawflag)
    {
        case LAWFLAG_MURDER:
          maxanger = 10;
          maxforgiveness = (attitude[VIEW_LIBERALCRIMESQUAD] * attitude[VIEW_LIBERALCRIMESQUADPOS]) / 100;
          maxforgiveness += 100 - attitude[VIEW_GUNCONTROL];
          break;
        case LAWFLAG_ADULTERY:
          maxanger = 15;
          maxforgiveness = (attitude[VIEW_LIBERALCRIMESQUAD] * attitude[VIEW_LIBERALCRIMESQUADPOS]) / 100;
          maxforgiveness += attitude[VIEW_WOMEN];
          maxforgiveness += attitude[VIEW_SEXUALFREEDOM] * 2;
          break;
    }
    
    if (LCSrandom(maxanger + maxforgiveness) < maxanger)
    {
        switch (lawflag)
        {
          case LAWFLAG_MURDER:
              addstr("You may have angered the masses!");
                offended_murderers++;
              getch();
                if (!LCSrandom(8))
                    faction_army_weakening(SIEGE_MURDERERS, 1);
              break;
          case LAWFLAG_ADULTERY:
              addstr("You may have angered the masses!");
                offended_murderers++;
              getch();
                if (!LCSrandom(8))
                    faction_army_weakening(SIEGE_MURDERERS, 1);
              break;
        }
    }

    return;
}


/* common - recalls the combat strength of a revolutionary army including its local and global impacts */
int find_army_strength(int armyindex)
{
    int runningtotal = revolutionary_armies[armyindex]->strength;
    int armycolor = get_army_alignment_color(armyindex);
    
    for (int l = 0; l < LAWNUM; l++)
        runningtotal += 2 - abs(law[l] - revolutionary_armies[armyindex]->Laws[l]);
    
    for (int a = 0; a < movieactors.size(); a++)
    {
        int scaleimpact = 0;
        
        switch (movieactors[a]->preferredrole)
        {
            case CHARACTERROLE_PROTAGONIST_HENCHMAN: scaleimpact = 2; break;
            case CHARACTERROLE_MAJORANTAGONIST: scaleimpact = 4; break;
            case CHARACTERROLE_SIDEKICK: scaleimpact = 2; break;
            case CHARACTERROLE_LOVEINTEREST: scaleimpact = 1; break;
        }
        
        if (revolutionary_armies[armyindex]->MovieViews[movieactors[a]->issue])
            scaleimpact *= 4;
        if (movieactors[a]->alive)
            scaleimpact *= 4;
        else
            scaleimpact *= -1;
        
        switch (armycolor)
        {
            case COLOR_GREEN:
                if (movieactors[a]->alignment == CHARACTERALIGN_HERO)
                    scaleimpact *= 3;
                else if (movieactors[a]->alignment == CHARACTERALIGN_ANTIHERO)
                    scaleimpact *= 1;
                else
                    scaleimpact = 0;
                break;
            case COLOR_CYAN:
                if (movieactors[a]->alignment <= CHARACTERALIGN_ANTIHERO)
                    scaleimpact *= 2;
                else
                    scaleimpact = 0;
                break;
            case COLOR_BLUE:
                if (movieactors[a]->alignment == CHARACTERALIGN_HERO)
                    scaleimpact *= 1;
                else if (movieactors[a]->alignment == CHARACTERALIGN_ANTIHERO)
                    scaleimpact *= 3;
                else if (movieactors[a]->alignment == CHARACTERALIGN_ANTIVILLAIN)
                    scaleimpact *= 1;
                else
                    scaleimpact = 0;
                break;
            case COLOR_WHITE:
                if (movieactors[a]->alignment == CHARACTERALIGN_HERO)
                    scaleimpact *= 0;
                else if (movieactors[a]->alignment <= CHARACTERALIGN_ANTIVILLAIN)
                    scaleimpact *= 2;
                else
                    scaleimpact = 0;
                break;
            case COLOR_YELLOW:
                if (movieactors[a]->alignment == CHARACTERALIGN_VILLAIN)
                    scaleimpact *= 1;
                else if (movieactors[a]->alignment == CHARACTERALIGN_ANTIVILLAIN)
                    scaleimpact *= 3;
                else if (movieactors[a]->alignment == CHARACTERALIGN_ANTIHERO)
                    scaleimpact *= 1;
                else
                    scaleimpact = 0;
                break;
            case COLOR_MAGENTA:
                if (movieactors[a]->alignment >= CHARACTERALIGN_ANTIVILLAIN)
                    scaleimpact *= 2;
                else
                    scaleimpact = 0;
                break;
            case COLOR_RED:
                if (movieactors[a]->alignment == CHARACTERALIGN_VILLAIN)
                    scaleimpact *= 3;
                else if (movieactors[a]->alignment == CHARACTERALIGN_ANTIVILLAIN)
                    scaleimpact *= 1;
                else
                    scaleimpact = 0;
                break;
            default: scaleimpact = 0; break;
        }
        
        if (scaleimpact > 0)
            runningtotal += (scaleimpact + LCSrandom(16)) / 16;
        else
            runningtotal += (scaleimpact - LCSrandom(16)) / 16;
    }
    
    for (int s = 0; s < SKILLNUM; s++)
    {
        int localimpact = nec_defeats[s] - (global_difficulty_counter / 1000);
        
        if (localimpact < 0)
            runningtotal += revolutionary_armies[armyindex]->MissionSkills[s] * localimpact;
        else
            runningtotal += revolutionary_armies[armyindex]->MissionSkills[s] * sqrt(localimpact);
    }
    
    for (int l = 0; l < revolutionary_armies[armyindex]->Lobbies.size(); l++)
    {
        switch (revolutionary_armies[armyindex]->Lobbies[l]->direction)
        {
            case -1:
                if (lobbies[revolutionary_armies[armyindex]->Lobbies[l]->lobbyid]->alignment_current == lobbies[revolutionary_armies[armyindex]->Lobbies[l]->lobbyid]->alignment_max_liberal)
                    runningtotal -= 4;
                else if (lobbies[revolutionary_armies[armyindex]->Lobbies[l]->lobbyid]->alignment_current == lobbies[revolutionary_armies[armyindex]->Lobbies[l]->lobbyid]->alignment_max_conservative)
                    runningtotal += min_int(20, (100 - lobbies[revolutionary_armies[armyindex]->Lobbies[l]->lobbyid]->influence) / 4);
                break;
            case 0:
                if ((lobbies[revolutionary_armies[armyindex]->Lobbies[l]->lobbyid]->alignment_current != lobbies[revolutionary_armies[armyindex]->Lobbies[l]->lobbyid]->alignment_max_liberal) && (lobbies[revolutionary_armies[armyindex]->Lobbies[l]->lobbyid]->alignment_current != lobbies[revolutionary_armies[armyindex]->Lobbies[l]->lobbyid]->alignment_max_conservative))
                    runningtotal += 8;
                break;
            case 1:
                if (lobbies[revolutionary_armies[armyindex]->Lobbies[l]->lobbyid]->alignment_current == lobbies[revolutionary_armies[armyindex]->Lobbies[l]->lobbyid]->alignment_max_liberal)
                    runningtotal += min_int(20,  lobbies[revolutionary_armies[armyindex]->Lobbies[l]->lobbyid]->influence) / 4;
                else if (lobbies[revolutionary_armies[armyindex]->Lobbies[l]->lobbyid]->alignment_current == lobbies[revolutionary_armies[armyindex]->Lobbies[l]->lobbyid]->alignment_max_conservative)
                    runningtotal -= 4;
                break;
        }
    }
    
    for (int l = 0; l < location.size(); l++)
    {
        if ((location[l]->renting == RENTING_CCS) && (endgamestate != ENDGAME_CCS_DEFEATED))
            runningtotal += 4 * revolutionary_armies[armyindex]->ccs_alignment;
        else if ((location[l]->type == SITE_BUSINESS_CRACKHOUSE) && (location[l]->renting == RENTING_NOCONTROL))
            runningtotal += 4 * revolutionary_armies[armyindex]->gang_alignment;
        else if ((location[l]->type == SITE_BUSINESS_CRACKHOUSE) && (location[l]->renting == RENTING_PERMANENT))
            runningtotal += 2 * revolutionary_armies[armyindex]->lcs_alignment;
        else if ((location[l]->renting == RENTING_PERMANENT) && ((location[l]->type == SITE_BUSINESS_BARANDGRILL) || (location[l]->type == SITE_RESIDENTIAL_BOMBSHELTER) || (location[l]->type == SITE_OUTDOOR_BUNKER)))
            runningtotal += 4 * revolutionary_armies[armyindex]->lcs_alignment;
    }
    
    return runningtotal;
}

/* common - determines if the game/civil war has ended due to the defeat of armies */
void army_end_check(bool initial)
{
    int playercanwin = 0, playercanlose = 0, armycolor = -1;
    int stalincount = 0, totalcount = 0;
    
    for (int a = 0; a < revolutionary_armies.size(); a++)
    {
        armycolor = get_army_alignment_color(a);
        switch (armycolor)
        {
            case COLOR_GREEN:
            case COLOR_CYAN:
                playercanwin++;
                break;
            case COLOR_BLUE:
            case COLOR_WHITE:
            case COLOR_YELLOW:
                playercanwin++;
                playercanlose++;
                break;
            case COLOR_MAGENTA:
            case COLOR_RED:
                playercanlose++;
                break;
        }
    }
    
    if (playercanwin && playercanlose)
    {
        if (revolutionary_armies.size() > 1)
            return; //More than one army in play, not all friendly or hostile to LCS; civil war continues.
        else
        {
            //One army has won the civil war, but said army is neither friendly nor hostile to the player; thus, revert to democracy mode.
            erase();
            move(8, 0);
            addstr(revolutionary_armies[0]->Name);
            addstr(" has defeated all of the rival armies and now reshapes America in its image!");
            move(12, 0);
            addstr("After a period of chaos, the victorious revolutionaries install politicians of their alignment, and the laws are set to match their agenda. American democracy, such as it is, is restored.");
            
            //Constitutional amendments are cleared.
            amendnum = 0;
            termlimits = false;
            reaganified = false;
            stalinized = false;
            
            //Politics set to match army
            //Laws first, but get Stalinism level of army for politicians
            for (int l = 0; l < LAWNUM; l++)
            {
                law[l] = revolutionary_armies[0]->Laws[l];
                if (stalinview(l, true))
                {
                    if (revolutionary_armies[0]->Laws[l] == ALIGN_ELITELIBERAL)
                        stalincount++;
                }
                else
                {
                    if (revolutionary_armies[0]->Laws[l] == ALIGN_ARCHCONSERVATIVE)
                        stalincount++;
                }
                totalcount++;
            }
            
            //Now politicians
            //President must come first in order to set the party variables as appropriate.
            exec[EXEC_PRESIDENT] = army_get_politician_alignment(0, true);
            execterm = 1; //First term
            switch (exec[EXEC_PRESIDENT])
            {
                case ALIGN_ARCHCONSERVATIVE:
                case ALIGN_CONSERVATIVE:
                    presparty = CONSERVATIVE_PARTY;
                    break;
                case ALIGN_MODERATE:
                    if (!LCSrandom(2))
                        presparty = CONSERVATIVE_PARTY;
                    else
                        presparty = LIBERAL_PARTY;
                    break;
                case ALIGN_LIBERAL:
                case ALIGN_ELITELIBERAL:
                    presparty = LIBERAL_PARTY;
                    break;
                case ALIGN_STALINIST: presparty=STALINIST_PARTY; break;
            }
            if (exec[EXEC_PRESIDENT] == ALIGN_ARCHCONSERVATIVE)
                generate_name(execname[EXEC_PRESIDENT],GENDER_WHITEMALEPATRIARCH);
            else
                generate_name(execname[EXEC_PRESIDENT]);
            
            //Other politicians
            for (int h = 0; h < HOUSENUM; h++)
                house[h] = army_get_politician_alignment(0, false);
            for (int s = 0; s < SENATENUM; s++)
                senate[s] = army_get_politician_alignment(0, false);
            for (int c = 0; c < COURTNUM; c++)
            {
                court[c] = army_get_politician_alignment(0, false);
                
                if (court[c] == ALIGN_ARCHCONSERVATIVE)
                    generate_name(courtname[c],GENDER_WHITEMALEPATRIARCH);
                else
                    generate_name(courtname[c]);
            }
        }
    }
    else
    {
        if (playercanwin)
        {
            if (revolutionary_armies.size() > 1)
            {
                char endkey = -1;
                
                set_color(COLOR_GREEN,COLOR_BLACK,0);
                erase();
                move(8, 0);
                addstr("All surviving armies are friendly to the player. Unless you go out of your way to die, you can no longer lose.");
                move(12, 0);
                addstr("Press E to end game and win now. Press any other key to continue and see which liberal agenda triumphs!");
                
                endkey = getch();
                
                if (endkey == 'e')
                {
                    savehighscore(END_WON);
                    reset();
                    viewhighscores();
                    end_game();
                }
            }
            else
            {
                set_color(COLOR_GREEN,COLOR_BLACK,0);
                erase();
                move(8, 0);
                addstr(revolutionary_armies[0]->Name);
                addstr(" has defeated all of the rival armies and now reshapes America in its image!");
                move(12, 0);
                addstr("After a period of chaos, the victorious revolutionaries install politicians of their alignment, and the laws are set to match their agenda. Democracy has been restored, and ");
                if (revolutionary_armies[0]->lcs_alignment <= 0)
                    addstr("humanity enters a new future, coexisting with nature.");
                else
                    addstr("liberal sanity and justice along with it.");
                savehighscore(END_WON);
                reset();
                viewhighscores();
                end_game();
            }
        }
        else
        {
            if (revolutionary_armies.size() > 1)
            {
                char endkey = -1;
                
                set_color(COLOR_RED,COLOR_BLACK,0);
                erase();
                move(8, 0);
                addstr("All surviving armies are hostile to the player. Victory is no longer possible.");
                move(12, 0);
                addstr("Press E to end game and lose now. Press any other key to continue and see which non-liberal agenda triumphs!");
                
                endkey = getch();
                
                if (endkey == 'e')
                {
                    savehighscore(END_DEAD);
                    reset();
                    viewhighscores();
                    end_game();
                }
            }
            else
            {
                set_color(COLOR_RED,COLOR_BLACK,0);
                erase();
                move(8, 0);
                addstr(revolutionary_armies[0]->Name);
                addstr(" has defeated all of the rival armies and now reshapes America in its image!");
                move(12, 0);
                addstr("After a period of chaos, the victorious revolutionaries install politicians of their alignment, and the laws are set to match their agenda. Democracy is destroyed forever, and ");
                if (revolutionary_armies[0]->tv_alignment <= 0)
                    addstr(".");
                else
                    addstr(".");
                if (revolutionary_armies[0]->ccs_alignment == 1)
                    savehighscore(END_REAGAN);
                else
                    savehighscore(END_STALIN);
                reset();
                viewhighscores();
                end_game();
            }
        }
    }
}

/* common - determines the alignment of a politian installed by a victorious revolutionary army */
int army_get_politician_alignment(int armynum, bool ispresident)
{
    int stalincount = 0, maxaverage = 0, runningtotal = 0, runtally[7];
    
    if (ispresident)
        maxaverage = 3 + LCSrandom(4);
    else
        maxaverage = 1 + LCSrandom(3);
    
    for (int i = 0; i < maxaverage; i++)
    {
        int lawid = LCSrandom(LAWNUM);
        int stalinlaw;
        
        if (stalinview(lawid, true))
            stalinlaw = ALIGN_ELITELIBERAL;
        else
            stalinlaw = ALIGN_ARCHCONSERVATIVE;
        
        runtally[i] = revolutionary_armies[armynum]->Laws[lawid];

        if (runtally[i] == stalinlaw)
            stalincount++;
    }
    
    if (stalincount == maxaverage)
        return ALIGN_STALINIST;
    else
    {
        for (int i = 0; i < maxaverage; i++)
            runningtotal += runtally[i];
        
        return runningtotal / maxaverage;
    }
}

/* common - determines if a faction can besiege the player depending on the controlling army */
int army_can_siege(int factiontype, int factionmod, int siteid)
{
    int localarmy = get_army_for_location(siteid);
    int factionalign = 0, playeralign = 0;
    
    if (localarmy < 0) //No revolutionary army to stop sieges from happening!
        return 1;
    else
    {
        switch (factiontype)
        {
            case SIEGE_POLICE:
                if (factionmod)
                    factionalign = revolutionary_armies[localarmy]->deathsquad_alignment;
                else
                    factionalign = revolutionary_armies[localarmy]->police_alignment;
                break;
            case SIEGE_CIA: factionalign = revolutionary_armies[localarmy]->cia_alignment; break;
            case SIEGE_HICKS:
                if (factionmod)
                    factionalign = revolutionary_armies[localarmy]->cablenews_alignment;
                else
                    factionalign = revolutionary_armies[localarmy]->amradio_alignment;
                break;
            case SIEGE_CORPORATE: factionalign = revolutionary_armies[localarmy]->corp_alignment; break;
            case SIEGE_CCS: factionalign = revolutionary_armies[localarmy]->ccs_alignment; break;
            case SIEGE_FIREMEN: factionalign = revolutionary_armies[localarmy]->firemen_alignment; break;
            case SIEGE_ICA: factionalign = revolutionary_armies[localarmy]->ica_alignment; break;
            case SIEGE_CHURCH: factionalign = revolutionary_armies[localarmy]->church_alignment; break;
            case SIEGE_MAFIA: factionalign = revolutionary_armies[localarmy]->mafia_alignment; break;
            case SIEGE_GANGS: factionalign = revolutionary_armies[localarmy]->gang_alignment; break;
            case SIEGE_SUPERHEROES: factionalign = revolutionary_armies[localarmy]->superhero_alignment; break;
            case SIEGE_SUPERCRIMINALS: factionalign = revolutionary_armies[localarmy]->supercrook_alignment; break;
            case SIEGE_SUPERVILLAIN: factionalign = revolutionary_armies[localarmy]->supervillain_alignment; break;
            case SIEGE_TERRAVITAE: factionalign = revolutionary_armies[localarmy]->tv_alignment; break;
            case SIEGE_MURDERERS: factionalign = revolutionary_armies[localarmy]->murderer_alignment; break;
            case SIEGE_SPORTSTEAMS: factionalign = revolutionary_armies[localarmy]->sportsteam_alignment; break;
            case SIEGE_REVOLUTIONARYARMY: 
                if ((location[siteid]->type == SITE_RESIDENTIAL_TERRAVITAE) || (location[siteid]->type == SITE_BUSINESS_TERRAVITAE))
                    factionalign = -revolutionary_armies[localarmy]->tv_alignment;
                else
                    factionalign = -revolutionary_armies[localarmy]->lcs_alignment;
                break;
            default:
                addstr("army_can_siege: bad faction ");
                addstr(factiontype);
                getch();
                exit(1);
        }
        
        if (factionalign > 0) //Army will not stop factions it is friendly to
            return 1;
        else
        {
            if ((location[siteid]->type == SITE_RESIDENTIAL_TERRAVITAE) || (location[siteid]->type == SITE_BUSINESS_TERRAVITAE))
                playeralign = revolutionary_armies[localarmy]->tv_alignment;
            else
                playeralign = revolutionary_armies[localarmy]->lcs_alignment;
            
            if (playeralign > 0) //Army is friendly to player, so will stop sieges
                return 0;
            else if (factionalign < 0) //Army is hostile to faction, so will stop sieges
                return 0;
            else
                return 1;
        }
    }
}

/* common - finds the index of the revolutionary army that controls a location */
int get_army_for_location(int siteid)
{    
    if (location[siteid]->type <= SITE_CITY_NOCITY)
        return location[siteid]->army_controller;
    else if (location[siteid]->city < 0)
        return location[siteid]->army_controller;
    else
        return get_army_for_location(location[siteid]->parent);
}

/* common - calculates the minimum of two integer values */
int min_int(int num1, int num2)
{
    if (num1 > num2)
        return num2;
    else
        return num1;
}

/* common - calculates the maximum of two integer values */
int max_int(int num1, int num2)
{
    if (num1 > num2)
        return num1;
    else
        return num2;
}




