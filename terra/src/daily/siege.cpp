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

// Note: this file is encoded in the PC-8 / Code Page 437 / OEM-US character set
// (The same character set used by Liberal Crime Squad when it is running)
// Certain special characters won't display correctly unless your text editor is
// set to use that character set, such as this e with an accent: ‚

// In Windows Notepad with the Terminal font, OEM/DOS encoding it should work fine.
// You can set this in Notepad by going to Format->Font and choosing the Terminal font,
// then choosing OEM/DOS in the Script dropdown box.

// In Notepad++ go to the Encoding menu, Character sets, Western European, OEM-US... easy!

// In Code::Blocks's editor go to Settings->Editor->the Other Settings tab and
// then pick WINDOWS-437 from the dropdown box and then choose the radio button
// to make this the default encoding and disable auto-detection of the encoding.
// Then close the file and reopen it (since Code::Blocks detects the encoding
// when it opens the file and it can't be changed after that; what we changed was
// how it detects encoding for files it opens in the future, not files already open).

// In Microsoft Visual C++, right-click the file in the Solution Explorer,
// select "Open With...", choose "C++ Source Code Editor (with encoding)",
// then choose "OEM United States - Codepage 437".

// In MS-DOS Editor (included with Windows as EDIT.COM in your system32 directory),
// the codepage will be correct already since it's running in a console window just
// like Liberal Crime Squad. Well OK, the encoding might be wrong, but then it's wrong
// in Liberal Crime Squad TOO, and to fix it, go to Control Panel, Regional and Language Settings,
// Advanced tab, and choose English (United States) from the dropdown box as the encoding
// for non-Unicode applications, then press OK.

// If you have a Linux or other UNIX-based system you are obviously smart enough
// to figure out for yourself how to open a file in OEM-US PC-8 codepage 437 in
// your favorite text editor. If you're on Mac OS X, well that's UNIX-based, figure
// it out for yourself.

#include <externs.h>

/* TODO
make it less likely to be raided based on:
        - the number of sleepers.
        - how effective said sleepers are.
        - what action each sleeper is doing (promoting liberalism decreases chance while promoting conservatism increases chance)
        - what the sleeper does for a living (police officers are more influential than janitors, for instance)

make it more likely to be raided:
        - when a liberal hacks or steals credit cards.
        - dead bodies in the base. [DONE]
*/


/* siege - gives up on sieges with empty locations */
/* Work in progress. It works, but needs to be called in more places. */
/* Currently, it only works when you confront a siege and then fail. */
void resolvesafehouses()
{
   for(int l=0;l<len(location);l++)
   {
      if(location[l]->lcs_renting()&&location[l]->siege.siege)
      {
         cleangonesquads();
         selectedsiege = l; // hack for calling giveup()
         giveup();
      }
   }
}


/* siege - updates upcoming sieges */
void siegecheck(char canseethings)
{
    int a = 0;
    
   if(disbanding)return;
    
   // Upkeep - even base-less should be considered.
   // XXX - candidate to create nice function?
   // Cleanse record on things that aren't illegal right now
   for(int p=0;p<len(pool);p++)
   {
      if (!strstr(pool[p]->name, "Autoexecut"))
      {
         if(law[LAW_FLAGBURNING]>0)pool[p]->crimes_suspected[LAWFLAG_BURNFLAG]=0;
         if(law[LAW_DRUGS]>0)pool[p]->crimes_suspected[LAWFLAG_BROWNIES]=0;
         if(law[LAW_IMMIGRATION]==2)pool[p]->flag &= ~CREATUREFLAG_ILLEGALALIEN;
         if(law[LAW_FREESPEECH]>-2)pool[p]->crimes_suspected[LAWFLAG_SPEECH]=0;
         if (law[LAW_SEXUALFREEDOM] > 0) pool[p]->crimes_suspected[LAWFLAG_ADULTERY] = 0;
         if (law[LAW_SEXUALFREEDOM] > -2) pool[p]->crimes_suspected[LAWFLAG_SEXUALTREASON] = 0;
      }
   }
   if(law[LAW_FREESPEECH]>-2)
      offended_firemen=0;
   if ((law[LAW_SUPERHUMANS] == 0) && (necstate == NEC_DORMANT))
   {
      offended_superheroes = 0;
      offended_supercriminals = 0;
   }
   
   //FIRST, THE COPS
   int numpres;
   for(int l=0;l<len(location);l++)
   {
      if(location[find_police_station(l)]->closed)
      {
         location[l]->heat = static_cast<int>(location[l]->heat * 0.95);
         continue;
      }
      if(location[l]->siege.siege)continue;
      if(location[l]->renting==RENTING_NOCONTROL)
      {
         int s;
         //Terra Vitae: if there are squads at the location, even if it is under no control (or even a prison or something like that), then sieges can still occur. Note that this is only possible by moving liberals around via cheat codes, so if this does happen, then the player asked for it.
         for (s = 0; s < len(squad); s++)
         {
            if (squad[s]->squad[0]->location == l)
               break;
         }
         
         if (s == len(squad)) //No squads based here
            continue;
      }
      numpres=0;

      if(location[l]->siege.timeuntillocated==-2)
      {
         //IF JUST SIEGED, BUY SOME TIME
         location[l]->siege.timeuntillocated=-1;
      }
      else
      {
         //HUNTING
         if(location[l]->siege.timeuntillocated>0)
         {
            if(location[l]->front_business==-1||LCSrandom(2))
            {
               location[l]->siege.timeuntillocated--;
               // Hunt faster if location is extremely hot
               if(location[l]->heat > 100)
               {
                  int hunt_speed;
                  hunt_speed = location[l]->heat / 50;
                  while(hunt_speed&&location[l]->siege.timeuntillocated>1)
                  {
                     location[l]->siege.timeuntillocated--;
                     hunt_speed--;
                  }
               }
            }
         }

         //CHECK FOR CRIMINALS AT THIS BASE
         int crimes=0;
         //int heatprotection=0;
         for(int p=0;p<len(pool);p++)
         {
            // Sleepers and people not at this base don't count
            if(pool[p]->location!=l || pool[p]->flag & CREATUREFLAG_SLEEPER || pool[p]->hiding)continue;

            if(!pool[p]->alive) // Corpses attract attention
            {
               crimes += 5;
               continue;
            }
            if(pool[p]->flag & CREATUREFLAG_KIDNAPPED && pool[p]->align!=1)
            {
               crimes += 5*pool[p]->joindays; // Kidnapped persons increase heat
               continue;
            }
            if(pool[p]->align!=1)continue; // Non-liberals don't count other than that
            numpres++;

            // Accumulate heat from liberals who have it, but let them bleed it off in the process
            if(pool[p]->heat > 0)
            {
               crimes += pool[p]->heat/10 + 1;
               pool[p]->heat -= MIN(4,pool[p]->heat);
            }
         }

         // Determine how effective your current safehouse
         // is at keeping the police confused
         location[l]->update_heat_protection();

         // Let the place cool off if not accumulating heat
         if(crimes < location[l]->heat)
         {
            location[l]->heat -= 1;

            if(location[l]->heat < 0)
               location[l]->heat = 0;
         }
         else
         {
            // Update location heat
            if(crimes > location[l]->heat) location[l]->heat += (crimes-location[l]->heat)/10 + 1;

            // Begin planning siege if high heat on location
            if(location[l]->heat > location[l]->heat_protection &&
               LCSrandom(500) < location[l]->heat &&
               !(location[l]->siege.timeuntillocated>=0)) //Do not re-plan siege.
            {
               // Set time until siege is carried out
               location[l]->siege.timeuntillocated += 2 + LCSrandom(6);
            }
         }

         // Sleepers at the police department may give a warning just before police raids
         if(location[l]->siege.timeuntillocated==1)
         {
            int policesleeperwarning=0;
            for(int pl=0;pl<len(pool);pl++)
            {
               if(pool[pl]->flag & CREATUREFLAG_SLEEPER &&
                  pool[pl]->location!=-1 &&
                  location[pool[pl]->location]->type==SITE_GOVERNMENT_POLICESTATION &&
                  location[pool[pl]->location]->city==location[l]->city)
               {
                  //if(pool[pl]->infiltration*100>LCSrandom(50))
                  {
                     policesleeperwarning=1;
                     break;
                  }
               }
            }
            if(policesleeperwarning)
            {
               erase();
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               addstr("You have received advance warning from your sleepers regarding ", gamelog);
               move(9,1);
               addstr("an imminent police raid on ", gamelog);
               addstr(location[l]->getname());
               addstr(".", gamelog);
               gamelog.newline();

               if(location[l]->siege.escalationstate>=1)
               {
                  move(11,1);
                  addstr("The fighting force will be composed of national guard troops.", gamelog);
               }
               if(location[l]->siege.escalationstate>=2)
               {
                  move(12,1);
                  addstr("A tank will cover the entrance to the compound.", gamelog);
               }
               if(location[l]->siege.escalationstate>=3)
               {
                  move(13,1);
                  addstr("Planes will bomb the compound during the siege, and the final ", gamelog);
                  move(14,1);
                  addstr("attack will be carried out by SEAL Team 6.", gamelog);
               }
               gamelog.nextMessage(); //Write out buffer to prepare for next message.

               move (15,1);
               addstr("Press Esc to ponder the situation...");
               int c;
               do c=getkey(); while(c!='x'&&c!=ESC);
            }
         }

         //COPS RAID THIS LOCATION
         if(!location[l]->siege.timeuntillocated)
         {
            location[l]->siege.timeuntillocated=-2;
            /*location[l]->heat-=250;
            if(location[l]->heat<0)*/location[l]->heat=0;

             if ((law[LAW_POLICEBEHAVIOR] == -2) && (law[LAW_DEATHPENALTY] == -2) && !army_can_siege(SIEGE_POLICE, 1, l))
             {
                 erase();
                 set_color(COLOR_WHITE,COLOR_BLACK,1);
                 move(8,1);
                 addstr("Death squads lose a gun battle against ", gamelog);
                 addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                 addstr(" in the neighborhood of ", gamelog);
                 addstr(location[l]->getname(), gamelog);
                 addstr("!", gamelog);
                 gamelog.newline();
                 getkey();
             }
             else if (((law[LAW_POLICEBEHAVIOR] + law[LAW_DEATHPENALTY]) > -4) && !army_can_siege(SIEGE_POLICE, 0, l))
             {
                 erase();
                 set_color(COLOR_WHITE,COLOR_BLACK,1);
                 move(8,1);
                 addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                 addstr(" meet and disuade police from besieging ", gamelog);
                 addstr(location[l]->getname(), gamelog);
                 addstr("!", gamelog);
                 gamelog.newline();
                 getkey();
             }
            else if(numpres>0)
            {
               music.play(MUSIC_SIEGE);
               erase();
               set_color(COLOR_WHITE,COLOR_BLACK,1);

               move(8,1);
               addstr("The police have surrounded the ", gamelog);
               addstr(location[l]->getname(), gamelog);
               addstr("!", gamelog);
               gamelog.newline();
               location[l]->siege.underattack=0;

               getkey();

               //MENTION ESCALATION STATE
               if(location[l]->siege.escalationstate>=1)
               {
                  move(9,1);
                  addstr("National Guard troops are replacing normal SWAT units.", gamelog);
                  gamelog.nextMessage();

                  getkey();
               }
               if(location[l]->siege.escalationstate>=2)
               {
                  move(10,1);
                  if(location[l]->compound_walls & COMPOUND_TANKTRAPS)
                     addstr("An M1 Abrams Tank is stopped by the tank traps.", gamelog);
                  else addstr("An M1 Abrams Tank takes up position outside the compound.", gamelog);
                  gamelog.nextMessage();

                  getkey();
               }
               if(location[l]->siege.escalationstate>=3)
               {
                  move(11,1);
                  addstr("You hear jet bombers streak overhead.", gamelog);
                  gamelog.nextMessage();

                  getkey();
               }

               // "You are wanted for blahblah and other crimes."
               statebrokenlaws(l);

               location[l]->siege.siege=1;
               location[l]->siege.siegetype=SIEGE_POLICE;
               location[l]->siege.lights_off=0;
               location[l]->siege.cameras_off=0;
            }
            else if ((terra_vitae_health > 0) && ((location[l]->type == SITE_BUSINESS_TERRAVITAE) || (location[l]->type == SITE_RESIDENTIAL_TERRAVITAE))) //Police will not attack the wilderness to get at Terra Vitae.
            {
               if (engendered_terravitae) //The LCS knows what TV is experiencing
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  
                  move(8,1);
                  addstr("The police have surrounded the ", gamelog);
                  addstr(location[l]->getname(), gamelog);
                  addstr("!", gamelog);
                  gamelog.newline();
                  location[l]->siege.underattack=0;
                  
                  //MENTION ESCALATION STATE
                  if(location[l]->siege.escalationstate>=1)
                  {
                     move(9,1);
                     addstr("National Guard troops are replacing normal SWAT units.", gamelog);
                     gamelog.nextMessage();
                  }
                  if(location[l]->siege.escalationstate>=2)
                  {
                     move(10,1);
                     if (location[l]->type == SITE_BUSINESS_TERRAVITAE)
                        addstr("An M1 Abrams Tank takes up position in the main parking lot.", gamelog);
                     else
                        addstr("An M1 Abrams Tank parks itself in the driveway.", gamelog);
                     gamelog.nextMessage();
                  }
                  if(location[l]->siege.escalationstate>=3)
                  {
                     move(11,1);
                     addstr("Military figther jets are converging from several vectors.", gamelog);
                     gamelog.nextMessage();
                  }
                  
                  move(13,1);
                  addstr("Because the LCS is not on hand, TV will have to fight this off themselves.", gamelog);
                  
                  move (15,1);
                  addstr("Press Esc to ponder the situation...");
                  int c;
                  do c=getkey(); while(c!='x'&&c!=ESC);
               }
            }
            else
            {
               erase();
               set_color(COLOR_WHITE,COLOR_BLACK,1);

               move(8,1);
               addstr("The cops have raided the ", gamelog);
               addstr(location[l]->getname(), gamelog);
               addstr(", an unoccupied safehouse.", gamelog);
               gamelog.newline();

               getkey();

               int y=9;

               for(int p=len(pool)-1;p>=0;p--)
               {
                  if(pool[p]->location!=l) continue;
                  if(!pool[p]->alive)
                  {
                     move(y,1);y++;
                     addstr(pool[p]->name, gamelog);
                     addstr("'s corpse has been recovered.", gamelog);
                     gamelog.newline();

                     getkey();

                     delete_and_remove(pool,p);
                     continue;
                  }
                  if(pool[p]->align!=1)
                  {
                     move(y,1);y++;
                     addstr(pool[p]->name, gamelog);
                     addstr(" has been rescued.", gamelog);
                     gamelog.newline();

                     getkey();

                     delete_and_remove(pool,p);
                     continue;
                  }
               }

               gamelog.newline();

               delete_and_clear(location[l]->loot);

               for(int v=len(vehicle)-1;v>=0;v--)
                  if(vehicle[v]->get_location()==l)
                     delete_and_remove(vehicle,v);
            }
         }

          
         //OTHER OFFENDABLE ENTITIES
            //CORPS
         if(location[l]->heat&&location[l]->siege.timeuntilcorps==-1&&!location[l]->siege.siege&&offended_corps&&!LCSrandom(60)&&numpres>0)
         {
            //Do the corporations hire international assassins, or ordinary mercenaries?
            if (LCSrandom(3 - law[LAW_CORPORATE]) > LCSrandom(6 - law[LAW_GUNCONTROL]))
            {
               contracted_ica++;
               offended_corps--;
               
               int ceosleepercount=0;
               for(int pl=0;pl<len(pool);pl++)
               {
                  if(pool[pl]->flag & CREATUREFLAG_SLEEPER&&
                     pool[pl]->type==CREATURE_CORPORATE_CEO)
                  {
                     ceosleepercount=1;
                  }
               }
               if(ceosleepercount||!LCSrandom(5))
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(8,1);
                  addstr("You have received ", gamelog);
                  if(ceosleepercount)addstr("your sleeper CEO's warning", gamelog);
                  else addstr("an anonymous tip", gamelog);
                  addstr(" that the Corporations ", gamelog);
                  move(9,1);
                  addstr("are hiring assassins to attack ", gamelog);
                  if(ceosleepercount)addstr(location[l]->getname(), gamelog);
                  else addstr("the LCS", gamelog);
                  addstr(".", gamelog);
                  gamelog.nextMessage();
                  
                  getkey();
               }
            
               continue;
            }
            
            
            location[l]->siege.timeuntilcorps=LCSrandom(3)+1;
            
            // *JDS* CEO sleepers may give a warning before corp raids
            int ceosleepercount=0;
            for(int pl=0;pl<len(pool);pl++)
            {
               if(pool[pl]->flag & CREATUREFLAG_SLEEPER&&
                  pool[pl]->type==CREATURE_CORPORATE_CEO)
               {
                  ceosleepercount=1;
               }
            }
            if(ceosleepercount||!LCSrandom(5))
            {
               erase();
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               addstr("You have received ", gamelog);
               if(ceosleepercount)addstr("your sleeper CEO's warning", gamelog);
               else addstr("an anonymous tip", gamelog);
               addstr(" that the Corporations ", gamelog);
               move(9,1);
               addstr("are hiring mercenaries to attack ", gamelog);
               if(ceosleepercount)addstr(location[l]->getname(), gamelog);
               else addstr("the LCS", gamelog);
               addstr(".", gamelog);
               gamelog.nextMessage();

               getkey();
            }
         }
         else if ((location[l]->siege.timeuntilcorps>0)&&!location[l]->siege.siege)location[l]->siege.timeuntilcorps--; // Corp raid countdown!
         else if (location[l]->siege.timeuntilcorps==0&&!location[l]->siege.siege&&offended_corps&&numpres>0)
         {
             location[l]->siege.timeuntilcorps=-1;
             
             if (!army_can_siege(SIEGE_CORPORATE, 0, l))
             {
                 erase();
                 set_color(COLOR_WHITE,COLOR_BLACK,1);
                 move(8,1);
                 addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                 addstr(" engaged in a battle against corporate mercenaries in the vacinity of ", gamelog);
                 addstr(location[l]->getname(), gamelog);
                 addstr("!", gamelog);
                 gamelog.newline();
                 getkey();
                 continue;
             }
             
            music.play(MUSIC_SIEGE);
            // Corps raid!
            erase();
            set_color(COLOR_WHITE,COLOR_BLACK,1);

            move(8,1);
            addstr("Corporate mercenaries are raiding the ", gamelog);
            addstr(location[l]->getname(), gamelog);
            addstr("!", gamelog);
            gamelog.nextMessage();

            getkey();

            location[l]->siege.siege=1;
            location[l]->siege.siegetype=SIEGE_CORPORATE;
            location[l]->siege.underattack=1;
            location[l]->siege.lights_off=0;
            location[l]->siege.cameras_off=0;
            offended_corps--;
         }
         else if (location[l]->siege.timeuntilcorps==0&&!location[l]->siege.siege&&location[l]->type == SITE_OUTDOOR_WILDERNESS)
         {
            if (engendered_terravitae) //TV lets LCS know what is going on
            {
               erase();
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               
               move(8,1);
               addstr("Corporations are harvesting the wilderness!", gamelog);
               gamelog.newline();
               location[l]->siege.siege=1;
               location[l]->siege.siegetype=SIEGE_CORPORATE;
               location[l]->siege.underattack=1;
               location[l]->siege.timeuntilcorps=-1;
               getkey();
            }
         }
         else if ((terra_vitae_health > 0) && ((location[l]->type == SITE_BUSINESS_TERRAVITAE) || (location[l]->type == SITE_RESIDENTIAL_TERRAVITAE)))
         {
            if ((location[l]->siege.timeuntilcorps == 0) && !location[l]->siege.siege)
            {
               location[l]->siege.siege=1;
               location[l]->siege.siegetype=SIEGE_CORPORATE;
               location[l]->siege.underattack=1;
               location[l]->siege.timeuntilcorps=-1;
               
               if (engendered_terravitae) //The LCS knows what TV is experiencing
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  
                  move(8,1);
                  addstr("Corporate mercenaries are attacking ", gamelog);
                  addstr(location[l]->getname(), gamelog);
                  addstr("!", gamelog);
                  gamelog.newline();
                  
                  
                  move(12,1);
                  addstr("Because the LCS is not on hand, TV will have to fight this off themselves.", gamelog);
                  
                  move (15,1);
                  addstr("Press Esc to ponder the situation...");
                  int c;
                  do c=getkey(); while(c!='x'&&c!=ESC);
               }
            }
         }
         else if(location[l]->siege.timeuntilcorps==0)location[l]->siege.timeuntilcorps=-1; // Silently call off foiled corp raids

            //CONSERVATIVE CRIME SQUAD
         bool ccs_active = endgamestate>=ENDGAME_CCS_APPEARANCE && endgamestate<ENDGAME_CCS_DEFEATED;
         bool target_interesting = endgamestate>=ENDGAME_CCS_SIEGES || location[l]->compound_walls & COMPOUND_PRINTINGPRESS || (location[l]->siege.timeuntilccs == 0) || (location[l]->type == SITE_BUSINESS_TERRAVITAE) || (location[l]->type == SITE_RESIDENTIAL_TERRAVITAE);
         if(ccs_active && target_interesting)
         {
            if(location[l]->heat&&location[l]->siege.timeuntilccs==-1&&!location[l]->siege.siege&&!LCSrandom(60)&&numpres>0)
            {
               location[l]->siege.timeuntilccs=LCSrandom(3)+1;
               // CCS sleepers may give a warning before raids
               int ccssleepercount=0;
               for(int pl=0;pl<len(pool);pl++)
               {
                  if(pool[pl]->flag & CREATUREFLAG_SLEEPER&&
                     (pool[pl]->type==CREATURE_CCS_VIGILANTE || pool[pl]->type==CREATURE_CCS_ARCHCONSERVATIVE ||
                      pool[pl]->type==CREATURE_CCS_MOLOTOV || pool[pl]->type==CREATURE_CCS_SNIPER))
                  {
                     ccssleepercount=1;
                     break;
                  }
               }
               if(ccssleepercount>0)
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(8,1);
                  addstr("You have received a sleeper warning that the CCS ", gamelog);
                  move(9,1);
                  addstr(" is gearing up to attack ", gamelog);
                  addstr(location[l]->name, gamelog);
                  addstr(".", gamelog);
                  gamelog.nextMessage();

                  getkey();
               }
            }
            else if(location[l]->siege.timeuntilccs>0)location[l]->siege.timeuntilccs--; // CCS raid countdown!
            else if(location[l]->siege.timeuntilccs==0&&!location[l]->siege.siege&&numpres>0)
            {
                location[l]->siege.timeuntilccs=-1;
                
                if (!army_can_siege(SIEGE_CCS, 0, l))
                {
                    erase();
                    set_color(COLOR_WHITE,COLOR_BLACK,1);
                    move(8,1);
                    addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                    addstr(" fought it out with the CCS in the area of ", gamelog);
                    addstr(location[l]->getname(), gamelog);
                    addstr("!", gamelog);
                    gamelog.newline();
                    getkey();
                    continue;
                }
                
               music.play(MUSIC_SIEGE);
               // CCS raid!
               erase();
               set_color(COLOR_WHITE,COLOR_BLACK,1);

               move(8,1);
               addstr("A screeching truck pulls up to ", gamelog);
               addstr(location[l]->getname(), gamelog);
               addstr("!", gamelog);
               gamelog.newline();

               getkey();

               if(!(location[l]->compound_walls & COMPOUND_TANKTRAPS) &&
                  !LCSrandom(5))
               {
                  // CCS Carbombs safehouse!!
                  erase();
                  set_color(COLOR_RED,COLOR_BLACK,1);

                  move(8,1);
                  addstr("The truck plows into the building and explodes!", gamelog);
                  gamelog.nextMessage();

                  getkey();

                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);

                  move(0,1);
                  addstr("CCS CAR BOMBING CASUALTY REPORT");

                  move(2,1);
                  addstr("KILLED: ");
                  int killed_y = 2;
                  int killed_x = 9;

                  move(6,1);
                  addstr("INJURED: ");
                  int injured_y = 6;
                  int injured_x = 10;

                  for(int i=0;i<len(pool);i++)
                  {
                     if(pool[i]->location==l)
                     {
                        if(LCSrandom(2))
                        {
                           int namelength=len(pool[i]->name);
                           pool[i]->blood-=LCSrandom(101-pool[i]->juice/10)+10;
                           if(pool[i]->blood<0)
                           {
                              if(killed_x+namelength>78)
                              {
                                 killed_y++;
                                 killed_x=1;
                                 //Add limit for killed_y.
                              }
                              move(killed_y,killed_x);
                              pool[i]->die();
                              if (pool[i]->type == CREATURE_TERRAVITAE_LEADER)
                                 newsstory.push_back(tv_leader_dies_story(pool[i], TVDEATH_CARBOMB));
                              set_alignment_color(pool[i]->align,false);
                              addstr(pool[i]->name);
                              addstr(", ");
                              killed_x+=namelength+2;
                           }
                           else
                           {
                              if(injured_x+namelength>78)
                              {
                                 injured_y++;
                                 injured_x=1;
                                 //Add limit for injured_y.
                              }
                              move(injured_y,injured_x);
                              set_alignment_color(pool[i]->align,false);
                              addstr(pool[i]->name);
                              addstr(", ");
                              injured_x+=namelength+2;
                           }
                           //set_alignment_color(pool[i]->align,false);
                           //addstr(pool[i]->name);
                        }
                     }
                  }

                  getkey();
               }
               else
               {
                  // CCS Raids safehouse
                  erase();
                  set_color(COLOR_RED,COLOR_BLACK,1);

                  move(8,1);
                  addstr("CCS members pour out of the truck and shoot in the front doors!", gamelog);
                  gamelog.nextMessage();

                  getkey();

                  location[l]->siege.siege=1;
                  location[l]->siege.siegetype=SIEGE_CCS;
                  location[l]->siege.underattack=1;
                  location[l]->siege.lights_off=0;
                  location[l]->siege.cameras_off=0;
               }
            }
            else if (location[l]->siege.timeuntilccs==0&&!location[l]->siege.siege&&location[l]->type == SITE_OUTDOOR_WILDERNESS)
            {
               if (engendered_terravitae) //TV lets LCS know what is going on
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  
                  move(8,1);
                  addstr("The Conservative Crime Squad is vandalizing the wilderness!", gamelog);
                  gamelog.newline();
                  location[l]->siege.siege=1;
                  location[l]->siege.siegetype=SIEGE_CCS;
                  location[l]->siege.underattack=1;
                  getkey();
               }
            }
            else if ((terra_vitae_health > 0) && ((location[l]->type == SITE_BUSINESS_TERRAVITAE) || (location[l]->type == SITE_RESIDENTIAL_TERRAVITAE)))
            {
               if ((location[l]->siege.timeuntilccs == 0) && !location[l]->siege.siege)
               {
                  location[l]->siege.siege=1;
                  location[l]->siege.siegetype=SIEGE_CCS;
                  location[l]->siege.underattack=1;
                  location[l]->siege.timeuntilccs=-1;
                  
                  if (engendered_terravitae) //The LCS knows what TV is experiencing
                  {
                     erase();
                     set_color(COLOR_WHITE,COLOR_BLACK,1);
                     
                     move(8,1);
                     addstr("The CCS is attacking ", gamelog);
                     addstr(location[l]->getname(), gamelog);
                     addstr("!", gamelog);
                     gamelog.newline();
                     
                     
                     move(12,1);
                     addstr("Because the LCS is not on hand, TV will have to fight this off themselves.", gamelog);
                     
                     move (15,1);
                     addstr("Press Esc to ponder the situation...");
                     int c;
                     do c=getkey(); while(c!='x'&&c!=ESC);
                  }
               }
            }
            else if(location[l]->siege.timeuntilccs==0)location[l]->siege.timeuntilccs=-1; // Silently call off foiled ccs raids
         }

            //CIA
         if(location[l]->heat&&location[l]->siege.timeuntilcia==-1&&!location[l]->siege.siege&&offended_cia&&!LCSrandom(60)&&numpres>0)
         {
            //Do they simply hire the Mafia?
            if (!LCSrandom(law[LAW_ELECTIONS] + 6))
            {
               contracted_mafia++;
               offended_cia--;
               
               
               int agentsleepercount=0;
               for(int pl=0;pl<len(pool);pl++)
               {
                  if(pool[pl]->flag & CREATUREFLAG_SLEEPER&&
                     pool[pl]->type==CREATURE_AGENT)
                  {
                     //if(pool[pl]->infiltration*100>LCSrandom(100))
                     {
                        agentsleepercount=1;
                        break;
                     }
                  }
               }
               if(agentsleepercount)
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(8,1);
                  addstr("A sleeper agent has reported that the CIA has hired ", gamelog);
                  move(9,1);
                  addstr("Mafia hitmen to attack the LCS.", gamelog);
                  gamelog.nextMessage();
                  
                  getkey();
               }
               
               continue;
            }
            //How about international assassins?
            else if (!LCSrandom(law[LAW_PRIVACY] + 6))
            {
               contracted_ica++;
               offended_cia--;
               
               
               int agentsleepercount=0;
               for(int pl=0;pl<len(pool);pl++)
               {
                  if(pool[pl]->flag & CREATUREFLAG_SLEEPER&&
                     pool[pl]->type==CREATURE_AGENT)
                  {
                     //if(pool[pl]->infiltration*100>LCSrandom(100))
                     {
                        agentsleepercount=1;
                        break;
                     }
                  }
               }
               if(agentsleepercount)
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(8,1);
                  addstr("A sleeper agent has reported that the CIA has hired ", gamelog);
                  move(9,1);
                  addstr("an international assassin agency to eliminate the LCS.", gamelog);
                  gamelog.nextMessage();
                  
                  getkey();
               }
               
               continue;
            }
            
            
            location[l]->siege.timeuntilcia=LCSrandom(3)+1;
            // *JDS* agent sleepers may give a warning before cia raids
            int agentsleepercount=0;
            for(int pl=0;pl<len(pool);pl++)
            {
               if(pool[pl]->flag & CREATUREFLAG_SLEEPER&&
                  pool[pl]->type==CREATURE_AGENT)
               {
                  //if(pool[pl]->infiltration*100>LCSrandom(100))
                  {
                     agentsleepercount=1;
                     break;
                  }
               }
            }
            if(agentsleepercount)
            {
               erase();
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               addstr("A sleeper agent has reported that the CIA is planning ", gamelog);
               move(9,1);
               addstr("to launch an attack on ", gamelog);
               addstr(location[l]->getname(), gamelog);
               addstr(".", gamelog);
               gamelog.nextMessage();

               getkey();
            }
         }
         else if(location[l]->siege.timeuntilcia>0)location[l]->siege.timeuntilcia--; // CIA raid countdown!
         else if(location[l]->siege.timeuntilcia==0&&!location[l]->siege.siege&&offended_cia&&numpres>0)
         {
             location[l]->siege.timeuntilcia=-1;
             
             if (!army_can_siege(SIEGE_CIA, 0, l))
             {
                 erase();
                 set_color(COLOR_WHITE,COLOR_BLACK,1);
                 move(8,1);
                 addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                 addstr(" has prevented a CIA attack on ", gamelog);
                 addstr(location[l]->getname(), gamelog);
                 addstr("!", gamelog);
                 gamelog.newline();
                 getkey();
                 continue;
             }
             
            music.play(MUSIC_SIEGE);
            // CIA raids!
            erase();
            set_color(COLOR_WHITE,COLOR_BLACK,1);

            move(8,1);
            addstr("Unmarked black vans are surrounding the ", gamelog);
            addstr(location[l]->getname(), gamelog);
            addstr("!", gamelog);
            gamelog.newline();

            if(location[l]->compound_walls & COMPOUND_CAMERAS)
            {
               move(9,1);
               addstr("Using some form of advanced technology, they've ", gamelog);
               move(10,1);
               addstr("shut off the lights and the cameras!", gamelog);
               gamelog.nextMessage();
            }
            else if(location[l]->compound_walls & COMPOUND_GENERATOR)
            {
               move(9,1);
               addstr("Using some form of advanced technology, they've ", gamelog);
               move(10,1);
               addstr("shut off the lights!", gamelog);
               gamelog.nextMessage();
            }
            else
            {
               move(9,1);
               addstr("They've shut off the lights!", gamelog);
               gamelog.nextMessage();
            }

            getkey();

            location[l]->siege.siege=1;
            location[l]->siege.siegetype=SIEGE_CIA;
            location[l]->siege.underattack=1;
            location[l]->siege.lights_off=1;
            location[l]->siege.cameras_off=1;
         }
         else if ((terra_vitae_health > 0) && ((location[l]->type == SITE_BUSINESS_TERRAVITAE) || (location[l]->type == SITE_RESIDENTIAL_TERRAVITAE))) //CIA won't bother with the wilderness (that's what the corporations are for)
         {
            if ((location[l]->siege.timeuntilcia == 0) && !location[l]->siege.siege)
            {
                location[l]->siege.timeuntilcia=-1;
                
                if (!army_can_siege(SIEGE_CIA, 0, l))
                {
                    erase();
                    set_color(COLOR_WHITE,COLOR_BLACK,1);
                    move(8,1);
                    addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                    addstr(" has prevented a CIA attack on ", gamelog);
                    addstr(location[l]->getname(), gamelog);
                    addstr("!", gamelog);
                    gamelog.newline();
                    getkey();
                    continue;
                }
                
               location[l]->siege.siege=1;
               location[l]->siege.siegetype=SIEGE_CIA;
               location[l]->siege.underattack=1;
               
               if (engendered_terravitae) //The LCS knows what TV is experiencing
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  
                  move(8,1);
                  addstr("the CIA is attacking ", gamelog);
                  addstr(location[l]->getname(), gamelog);
                  addstr("!", gamelog);
                  gamelog.newline();
                  
                  
                  move(12,1);
                  addstr("Because the LCS is not on hand, TV will have to fight this off themselves.", gamelog);
                  
                  move (15,1);
                  addstr("Press Esc to ponder the situation...");
                  int c;
                  do c=getkey(); while(c!='x'&&c!=ESC);
               }
            }
         }
         else if(location[l]->siege.timeuntilcia==0)location[l]->siege.timeuntilcia=-1; // Silently call off foiled cia raids
          
          
            //HICKS
         if(!location[l]->siege.siege&&offended_amradio&&attitude[VIEW_AMRADIO]<=75&&(!LCSrandom(120) || (amradioattacktarget == l))&&numpres>0)
         {
             if (!army_can_siege(SIEGE_HICKS, 0, l))
             {
                 erase();
                 set_color(COLOR_WHITE,COLOR_BLACK,1);
                 move(8,1);
                 addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                 addstr(" has prevented an attack by AM Radio listeners on ", gamelog);
                 addstr(location[l]->getname(), gamelog);
                 addstr("!", gamelog);
                 gamelog.newline();
                 getkey();
                 continue;
             }
             
            amradioattacktarget = -1;
            music.play(MUSIC_SIEGE);
            erase();
            set_color(COLOR_WHITE,COLOR_BLACK,1);

            move(8,1);
            addstr("Masses dissatisfied with your lack of respect for AM Radio ", gamelog);
            move(9,1);
            addstr("are storming the ", gamelog);
            addstr(location[l]->getname(), gamelog);
            addstr("!", gamelog);
            gamelog.nextMessage();

            getkey();

            location[l]->siege.siege=1;
            location[l]->siege.siegetype=SIEGE_HICKS;
            location[l]->siege.underattack=1;
            location[l]->siege.lights_off=0;
            location[l]->siege.cameras_off=0;
            offended_amradio--;
         }
         if(!location[l]->siege.siege&&offended_cablenews&&attitude[VIEW_CABLENEWS]<=75&&(!LCSrandom(120) || (cablenewsattacktarget == l))&&numpres>0)
         {
             if (!army_can_siege(SIEGE_HICKS, 1, l))
             {
                 erase();
                 set_color(COLOR_WHITE,COLOR_BLACK,1);
                 move(8,1);
                 addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                 addstr(" has prevented an attack by Cable News viewers against ", gamelog);
                 addstr(location[l]->getname(), gamelog);
                 addstr("!", gamelog);
                 gamelog.newline();
                 getkey();
                 continue;
             }
             
            cablenewsattacktarget = -1;
            music.play(MUSIC_SIEGE);
            erase();
            set_color(COLOR_WHITE,COLOR_BLACK,1);

            move(8,1);
            addstr("Masses dissatisfied with your lack of respect for Cable News ", gamelog);
            move(9,1);
            addstr("are storming the ", gamelog);
            addstr(location[l]->getname(), gamelog);
            addstr("!", gamelog);
            gamelog.nextMessage();

            getkey();

            location[l]->siege.siege=1;
            location[l]->siege.siegetype=SIEGE_HICKS;
            location[l]->siege.underattack=1;
            location[l]->siege.lights_off=0;
            location[l]->siege.cameras_off=0;
            offended_cablenews--;
         }
          
          
         //Firemen
         if((law[LAW_FREESPEECH]==-2) && (location[l]->siege.timeuntilfiremen==-1) && !location[l]->siege.siege && offended_firemen && (numpres>0) && location[l]->compound_walls & COMPOUND_PRINTINGPRESS && !LCSrandom(90))
         {
            location[l]->siege.timeuntilfiremen=LCSrandom(3)+1;

            // Sleeper Firemen can warn you of an impending raid
            int firemensleepercount=0;
            for(int pl=0;pl<len(pool);pl++)
               if(pool[pl]->flag & CREATUREFLAG_SLEEPER &&
                  pool[pl]->type==CREATURE_FIREFIGHTER &&
                  location[pool[pl]->location]->city==location[l]->city)
                  firemensleepercount++;
            if(LCSrandom(firemensleepercount+1)>0||!LCSrandom(10))
            {
               erase();
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               if(firemensleepercount) addstr("A sleeper Fireman has informed you that ", gamelog);
               else addstr("Word in the underground is that ", gamelog);
               move(9,1);
               addstr("the Firemen are planning to burn ", gamelog);
               addstr(location[l]->name, gamelog);
               addstr(".", gamelog);
               gamelog.nextMessage();

               getkey();
            }
            
         } else if(location[l]->siege.timeuntilfiremen>0) location[l]->siege.timeuntilfiremen--;
         else if((law[LAW_FREESPEECH]==-2) && location[l]->siege.timeuntilfiremen==0 && !location[l]->siege.siege&&numpres>0)
         {
             location[l]->siege.timeuntilfiremen=-1;
             
             if (!army_can_siege(SIEGE_FIREMEN, 0, l))
             {
                 erase();
                 set_color(COLOR_WHITE,COLOR_BLACK,1);
                 move(8,1);
                 addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                 addstr(" has stopped the Firemen from burning ", gamelog);
                 addstr(location[l]->getname(), gamelog);
                 addstr("!", gamelog);
                 gamelog.newline();
                 getkey();
                 continue;
             }
             
            music.play(MUSIC_SIEGE);
            // Firemen raid!
            erase();
            set_color(COLOR_WHITE,COLOR_BLACK,1);

            move(8,1);
            addstr("Screaming fire engines pull up to the ", gamelog);
            addstr(location[l]->getname(), gamelog);
            addstr("!", gamelog);
            gamelog.newline();

            move(9,1);
            addstr("Armored firemen swarm out, pilot lights burning.", gamelog);
            gamelog.newline();

            getkey();

            erase();

            set_color(COLOR_WHITE,COLOR_BLACK,1);
            move(1,1);
            addstr("You hear a screeching voice over the sound of fire engine sirens:", gamelog);
            gamelog.newline();

            move(3,1);
            addstr("Surrender yourselves!", gamelog);
            gamelog.newline();

            move(4,1);
            addstr("Unacceptable Speech has occurred at this location.", gamelog);
            gamelog.newline();

            move(6,1);
            addstr("Come quietly and you will not be harmed.", gamelog);
            gamelog.nextMessage();

            getkey();

            location[l]->siege.siege=1;
            location[l]->siege.siegetype=SIEGE_FIREMEN;
            location[l]->siege.underattack=1;
            location[l]->siege.lights_off=0;
            location[l]->siege.cameras_off=0;
            offended_firemen--;
         }
         //Firemen aren't interested in the wilderness except for the printing press the LCS has there, so see below
         else if ((law[LAW_FREESPEECH]==-2) && (terra_vitae_health > 0) && ((location[l]->type == SITE_BUSINESS_TERRAVITAE) || (location[l]->type == SITE_RESIDENTIAL_TERRAVITAE)))
         {
            if ((location[l]->siege.timeuntilfiremen == 0) && !location[l]->siege.siege)
            {
                location[l]->siege.timeuntilfiremen=-1;
                
                if (!army_can_siege(SIEGE_FIREMEN, 0, l))
                {
                    erase();
                    set_color(COLOR_WHITE,COLOR_BLACK,1);
                    move(8,1);
                    addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                    addstr(" has stopped the Firemen from burning ", gamelog);
                    addstr(location[l]->getname(), gamelog);
                    addstr("!", gamelog);
                    gamelog.newline();
                    getkey();
                    continue;
                }
                
               location[l]->siege.siege=1;
               location[l]->siege.siegetype=SIEGE_FIREMEN;
               location[l]->siege.underattack=1;
               
               if (engendered_terravitae) //The LCS knows what TV is experiencing
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  
                  move(8,1);
                  addstr("The Firemen are attacking ", gamelog);
                  addstr(location[l]->getname(), gamelog);
                  addstr("!", gamelog);
                  gamelog.newline();
                  
                  
                  move(12,1);
                  addstr("Because the LCS is not on hand, TV will have to fight this off themselves.", gamelog);
                  
                  move (15,1);
                  addstr("Press Esc to ponder the situation...");
                  int c;
                  do c=getkey(); while(c!='x'&&c!=ESC);
               }
            }
         }
         else if((law[LAW_FREESPEECH]==-2) && location[l]->siege.timeuntilfiremen==0)
         {
            location[l]->siege.timeuntilfiremen=-1;
            erase();
            set_color(COLOR_WHITE,COLOR_BLACK,1);

            move(8,1);
            addstr("The Firemen have raided the ", gamelog);
            addstr(location[l]->getname(), gamelog);
            addstr(", an unoccupied safehouse.", gamelog);
            gamelog.newline();

            getkey();

            int y=9;

            for(int p=len(pool)-1;p>=0;p--)
            {
               if(pool[p]->location!=l)continue;
               if(!pool[p]->alive)
               {
                  move(y++,1);
                  addstr(pool[p]->name, gamelog);
                  addstr("'s corpse has been recovered.", gamelog);
                  gamelog.newline();

                  getkey();

                  delete_and_remove(pool,p);
                  continue;
               }
               if(pool[p]->align!=1)
               {
                  move(y++,1);
                  addstr(pool[p]->name, gamelog);
                  addstr(" has been rescued.", gamelog);
                  gamelog.newline();

                  getkey();

                  delete_and_remove(pool,p);
                  continue;
               }
            }
            delete_and_clear(location[l]->loot);

            if(location[l]->compound_walls & COMPOUND_PRINTINGPRESS)
            {
               move(10,1);
               addstr("The printing press is dismantled and burned.", gamelog);
               gamelog.newline();
               location[l]->compound_walls &= ~COMPOUND_PRINTINGPRESS;
               offended_firemen--;
            }

            if(location[l]->front_business!=-1)
            {
               move(12,1);
               addstr("Materials relating to the business front have been destroyed.", gamelog);
               gamelog.newline();
               location[l]->front_business=-1;
            }
            gamelog.newline();
         }
         else if ((law[LAW_FREESPEECH] > -2) && location[l]->siege.timeuntilfiremen==0)
            location[l]->siege.timeuntilfiremen=-1,offended_firemen=0;
          
         
         //Church
         if ((churchattacktarget == l) && (offended_church || location_check_for_witchcraft(l)) && (numpres > 0))
         {
             
             if (!army_can_siege(SIEGE_CHURCH, 0, l))
             {
                 erase();
                 set_color(COLOR_WHITE,COLOR_BLACK,1);
                 move(8,1);
                 addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                 addstr(" has stopped the religious masses from burning ", gamelog);
                 addstr(location[l]->getname(), gamelog);
                 addstr("!", gamelog);
                 gamelog.newline();
                 getkey();
                 continue;
             }
             
            //location_check_for_witchcraft() must set offended_church and churchattacktarget
            churchattacktarget = -1;
            music.play(MUSIC_SIEGE);
            erase();
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            
            move(8,1);
            addstr("Masses dissatisfied with your lack of respect for Christian", gamelog);
            move(9,1);
            addstr("faith are storming the ", gamelog);
            addstr(location[l]->getname(), gamelog);
            addstr("!", gamelog);
            gamelog.nextMessage();
            
            getkey();
            
            location[l]->siege.siege=1;
            location[l]->siege.siegetype=SIEGE_CHURCH;
            location[l]->siege.underattack=1;
            location[l]->siege.lights_off=0;
            location[l]->siege.cameras_off=0;
            offended_church--;
         }
         //The church isn't interested in attacking the wilderness.
         else if ((terra_vitae_health > 0) && ((location[l]->type == SITE_BUSINESS_TERRAVITAE) || (location[l]->type == SITE_RESIDENTIAL_TERRAVITAE)))
         {
            if ((churchattacktarget == l) && !location[l]->siege.siege)
            {
                if (!army_can_siege(SIEGE_CHURCH, 0, l))
                {
                    erase();
                    set_color(COLOR_WHITE,COLOR_BLACK,1);
                    move(8,1);
                    addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                    addstr(" has stopped the religious masses from burning ", gamelog);
                    addstr(location[l]->getname(), gamelog);
                    addstr("!", gamelog);
                    gamelog.newline();
                    getkey();
                    continue;
                }
                
               location[l]->siege.siege=1;
               location[l]->siege.siegetype=SIEGE_CHURCH;
               location[l]->siege.underattack=1;
               
               if (engendered_terravitae) //The LCS knows what TV is experiencing
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  
                  move(8,1);
                  addstr("Religious bigots are attacking ", gamelog);
                  addstr(location[l]->getname(), gamelog);
                  addstr("!", gamelog);
                  gamelog.newline();
                  
                  
                  move(12,1);
                  addstr("Because the LCS is not on hand, TV will have to fight this off themselves.", gamelog);
                  
                  move (15,1);
                  addstr("Press Esc to ponder the situation...");
                  int c;
                  do c=getkey(); while(c!='x'&&c!=ESC);
               }
            }
         }
          
                   
         //Superheroes
         if(location[l]->heat&&location[l]->siege.timeuntilsuperheroes==-1&&!location[l]->siege.siege&&offended_superheroes&&location_check_for_supercriminals(l)&&numpres>0)
         {
            //location_check_for_supercriminals() must set offended_superheroes
            location[l]->siege.timeuntilsuperheroes=LCSrandom(3)+1;
            int supersleepercount=0;
            for(int pl=0;pl<len(pool);pl++)
            {
               if(pool[pl]->flag & CREATUREFLAG_SLEEPER&&
                  pool[pl]->type==CREATURE_SUPERHERO)
               {
                  //if(pool[pl]->infiltration*100>LCSrandom(100))
                  {
                     supersleepercount=1;
                     break;
                  }
               }
            }
            if(supersleepercount)
            {
               erase();
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               addstr("A sleeper super has reported that a well-known superteam", gamelog);
               move(9,1);
               addstr(" is planning to launch an attack on ", gamelog);
               addstr(location[l]->getname(), gamelog);
               addstr(".", gamelog);
               gamelog.nextMessage();
               
               getkey();
            }
         }
         else if(location[l]->siege.timeuntilsuperheroes>0)location[l]->siege.timeuntilsuperheroes--; // Superhero raid countdown!
         else if(location[l]->siege.timeuntilsuperheroes==0&&!location[l]->siege.siege&&offended_superheroes&&numpres>0)
         {
             location[l]->siege.timeuntilsuperheroes=-1;
             
             if (!army_can_siege(SIEGE_SUPERHEROES, 0, l))
             {
                 erase();
                 set_color(COLOR_WHITE,COLOR_BLACK,1);
                 move(8,1);
                 addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                 addstr(" has driven off a team of superheroes bent on attacking ", gamelog);
                 addstr(location[l]->getname(), gamelog);
                 addstr("!", gamelog);
                 gamelog.newline();
                 getkey();
                 continue;
             }
             
            music.play(MUSIC_SIEGE);
            // Superhero raid!
            erase();
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            
            move(8,1);
            addstr("A team of colorfully-costumed crime-fighters have infiltrated the ", gamelog);
            
            addstr(location[l]->getname(), gamelog);
            addstr("!", gamelog);
            gamelog.newline();
            
            if(location[l]->compound_walls & COMPOUND_CAMERAS)
            {
               move(10,1);
               addstr("Using some form of unknown power, they've ", gamelog);
               move(11,1);
               addstr("shut off the lights and the cameras!", gamelog);
               gamelog.nextMessage();
            }
            else if(location[l]->compound_walls & COMPOUND_GENERATOR)
            {
               move(10,1);
               addstr("Using some form of unknown power, they've ", gamelog);
               move(11,1);
               addstr("shut off the lights!", gamelog);
               gamelog.nextMessage();
            }
            else
            {
               move(10,1);
               addstr("They've shut off the lights!", gamelog);
               gamelog.nextMessage();
            }
            
            getkey();
            
            location[l]->siege.siege=1;
            location[l]->siege.siegetype=SIEGE_SUPERHEROES;
            location[l]->siege.underattack=1;
            location[l]->siege.lights_off=1;
            location[l]->siege.cameras_off=1;
         }
         //Even conservative superheroes won't actively destroy the wilderness.
         else if ((terra_vitae_health > 0) && ((location[l]->type == SITE_BUSINESS_TERRAVITAE) || (location[l]->type == SITE_RESIDENTIAL_TERRAVITAE)))
         {
            if ((location[l]->siege.timeuntilsuperheroes == 0) && !location[l]->siege.siege)
            {
                location[l]->siege.timeuntilsuperheroes=-1;
                
                if (!army_can_siege(SIEGE_SUPERHEROES, 0, l))
                {
                    erase();
                    set_color(COLOR_WHITE,COLOR_BLACK,1);
                    move(8,1);
                    addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                    addstr(" has driven off a team of superheroes bent on attacking ", gamelog);
                    addstr(location[l]->getname(), gamelog);
                    addstr("!", gamelog);
                    gamelog.newline();
                    getkey();
                    continue;
                }
                
               location[l]->siege.siege=1;
               location[l]->siege.siegetype=SIEGE_SUPERHEROES;
               location[l]->siege.underattack=1;
               
               if (engendered_terravitae) //The LCS knows what TV is experiencing
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  
                  move(8,1);
                  addstr("A well-known super team is attacking ", gamelog);
                  addstr(location[l]->getname(), gamelog);
                  addstr("!", gamelog);
                  gamelog.newline();
                  
                  
                  move(12,1);
                  addstr("Because the LCS is not on hand, TV will have to fight this off themselves.", gamelog);
                  
                  move (15,1);
                  addstr("Press Esc to ponder the situation...");
                  int c;
                  do c=getkey(); while(c!='x'&&c!=ESC);
               }
            }
         }
         else if(location[l]->siege.timeuntilsuperheroes==0)
         {
            //Foiled superhero raids are not so quiet.
            location[l]->siege.timeuntilsuperheroes=-1;
            move(10,1);
            addstr("A televized super-team shows up at ", gamelog);
            addstr(location[l]->getname(), gamelog);
            addstr(" but none of your liberals are there.", gamelog);
            gamelog.nextMessage();
         }
          

         //Supercriminals
         if ((location[l]->siege.timeuntilsupercriminals == -1) && !LCSrandom(120) && (offended_supercriminals || ((endgamestate == ENDGAME_CCS_SIEGES) && (abs(law[LAW_SUPERHUMANS] == 2)))))
         {
            //Do they simply hire the Mafia?
            if (!LCSrandom(law[LAW_ELECTIONS] + 6))
            {
               offended_supercriminals--;
               contracted_mafia++;
               
               int supersleepercount=0;
               for(int pl=0;pl<len(pool);pl++)
               {
                  if(pool[pl]->flag & CREATUREFLAG_SLEEPER&&
                     pool[pl]->type==CREATURE_SUPERCRIMINAL)
                  {
                     //if(pool[pl]->infiltration*100>LCSrandom(100))
                     {
                        supersleepercount=1;
                        break;
                     }
                  }
               }
               if(supersleepercount)
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(8,1);
                  addstr("A sleeper super has reported that a super-powered crimelord", gamelog);
                  move(9,1);
                  addstr("has hired the Mafia to take out the LCS.", gamelog);
                  gamelog.nextMessage();
                  
                  getkey();
               }
               
               continue;
            }
            //How about international assassins?
            else if (!LCSrandom(law[LAW_PRIVACY] + 6))
            {
               contracted_ica++;
               offended_supercriminals--;
               
               
               int supersleepercount=0;
               for(int pl=0;pl<len(pool);pl++)
               {
                  if(pool[pl]->flag & CREATUREFLAG_SLEEPER&&
                     pool[pl]->type==CREATURE_SUPERCRIMINAL)
                  {
                     //if(pool[pl]->infiltration*100>LCSrandom(100))
                     {
                        supersleepercount=1;
                        break;
                     }
                  }
               }
               if(supersleepercount)
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(8,1);
                  addstr("A sleeper super has reported that a super-powered crimelord", gamelog);
                  move(9,1);
                  addstr("has hired an international assassin agency to take you out!", gamelog);
                  gamelog.nextMessage();
                  
                  getkey();
               }
               
               continue;
            }
            
            location[l]->siege.timeuntilsupercriminals=LCSrandom(3)+1;
            int supersleepercount=0;
            for(int pl=0;pl<len(pool);pl++)
            {
               if(pool[pl]->flag & CREATUREFLAG_SLEEPER&&
                  pool[pl]->type==CREATURE_SUPERCRIMINAL)
               {
                  //if(pool[pl]->infiltration*100>LCSrandom(100))
                  {
                     supersleepercount=1;
                     break;
                  }
               }
            }
            if(supersleepercount)
            {
               erase();
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               addstr("A sleeper super has reported that a group of criminal supers", gamelog);
               move(9,1);
               addstr(" is planning to launch an attack on ", gamelog);
               addstr(location[l]->getname(), gamelog);
               addstr(".", gamelog);
               gamelog.nextMessage();
               
               getkey();
            }
         }
         else if(location[l]->siege.timeuntilsuperheroes>0)location[l]->siege.timeuntilsupercriminals--; // Supercriminal raid countdown!
         else if(location[l]->siege.timeuntilsupercriminals==0&&!location[l]->siege.siege&&(offended_supercriminals || (endgamestate == ENDGAME_CCS_SIEGES))&&numpres>0)
         {
             location[l]->siege.timeuntilsupercriminals=-1;
             
             if (!army_can_siege(SIEGE_SUPERCRIMINALS, 0, l))
             {
                 erase();
                 set_color(COLOR_WHITE,COLOR_BLACK,1);
                 move(8,1);
                 addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                 addstr(" has driven off a gang of superpowered crooks bent on attacking ", gamelog);
                 addstr(location[l]->getname(), gamelog);
                 addstr("!", gamelog);
                 gamelog.newline();
                 getkey();
                 continue;
             }
             
            music.play(MUSIC_SIEGE);
            // Supercriminal raid!
            erase();
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            
            move(8,1);
            addstr(location[l]->getname(), gamelog);
            addstr(" is being stormed by a squad of super-powered criminals!", gamelog);
            gamelog.newline();
            
            if(location[l]->compound_walls & COMPOUND_CAMERAS)
            {
               move(10,1);
               addstr("Using some form of unknown power, they've ", gamelog);
               move(11,1);
               addstr("shut off the lights and the cameras!", gamelog);
               gamelog.nextMessage();
            }
            else if(location[l]->compound_walls & COMPOUND_GENERATOR)
            {
               move(10,1);
               addstr("Using some form of unknown power, they've ", gamelog);
               move(11,1);
               addstr("shut off the lights!", gamelog);
               gamelog.nextMessage();
            }
            else
            {
               move(10,1);
               addstr("They've shut off the lights!", gamelog);
               gamelog.nextMessage();
            }
            
            getkey();
            
            location[l]->siege.siege=1;
            location[l]->siege.siegetype=SIEGE_SUPERCRIMINALS;
            location[l]->siege.underattack=1;
            location[l]->siege.lights_off=1;
            location[l]->siege.cameras_off=1;
         }
         //Super-criminals have better things to do than go for the wilderness (they're not full-on supervillains).
         else if ((terra_vitae_health > 0) && ((location[l]->type == SITE_BUSINESS_TERRAVITAE) || (location[l]->type == SITE_RESIDENTIAL_TERRAVITAE)))
         {
            if ((location[l]->siege.timeuntilsupercriminals == 0) && !location[l]->siege.siege)
            {
                location[l]->siege.timeuntilsupercriminals=-1;
                
                if (!army_can_siege(SIEGE_SUPERCRIMINALS, 0, l))
                {
                    erase();
                    set_color(COLOR_WHITE,COLOR_BLACK,1);
                    move(8,1);
                    addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                    addstr(" has driven off a gang of superpowered crooks bent on attacking ", gamelog);
                    addstr(location[l]->getname(), gamelog);
                    addstr("!", gamelog);
                    gamelog.newline();
                    getkey();
                    continue;
                }
                
               location[l]->siege.siege=1;
               location[l]->siege.siegetype=SIEGE_SUPERCRIMINALS;
               location[l]->siege.underattack=1;
               
               if (engendered_terravitae) //The LCS knows what TV is experiencing
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  
                  move(8,1);
                  addstr("A group of super-powered thugs is attacking ", gamelog);
                  addstr(location[l]->getname(), gamelog);
                  addstr("!", gamelog);
                  gamelog.newline();
                  
                  
                  move(12,1);
                  addstr("Because the LCS is not on hand, TV will have to fight this off themselves.", gamelog);
                  
                  move (15,1);
                  addstr("Press Esc to ponder the situation...");
                  int c;
                  do c=getkey(); while(c!='x'&&c!=ESC);
               }
            }
         }
         else if(location[l]->siege.timeuntilsupercriminals==0)
            location[l]->siege.timeuntilsupercriminals=-1;
         //Silently call off foiled supercriminal raits
          
         
         //Mafia
         if ((location[l]->siege.timeuntilmafia == -1) && !location[l]->siege.siege && ((location[l]->heat && offended_mafia && !LCSrandom(60)) || (!LCSrandom(30) && contracted_mafia)))
         {
            //Hire the gangs
            if (!LCSrandom(3) && offended_mafia)
            {
               offended_mafia--;
               contracted_gangs++;
               
               int mafiasleepercount=0;
               for(int pl=0;pl<len(pool);pl++)
               {
                  if(pool[pl]->flag & CREATUREFLAG_SLEEPER&&
                     ((pool[pl]->type==CREATURE_MAFIA_HITMAN) || (pool[pl]->type==CREATURE_MAFIA_LADY) || (pool[pl]->type==CREATURE_MAFIA_DON)|| (pool[pl]->type==CREATURE_MAFIA_YOYIMBO)))
                  {
                     mafiasleepercount=1;
                  }
               }
               if(mafiasleepercount||!LCSrandom(5))
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(8,1);
                  addstr("You have received ", gamelog);
                  if(mafiasleepercount)addstr("your Mobster's warning", gamelog);
                  else addstr("an anonymous tip", gamelog);
                  addstr(" that the Mafia ", gamelog);
                  move(9,1);
                  addstr("have told the local drug gangs to kill the ", gamelog);
                  move(10,1);
                  addstr("LCS or else.", gamelog);
                  gamelog.nextMessage();
                  
                  getkey();
               }
               
               continue;
            }
            //Hire the international assassins
            if (!LCSrandom(4 + law[LAW_ELECTIONS]) && offended_mafia)
            {
               offended_mafia--;
               contracted_ica++;
               
               int mafiasleepercount=0;
               for(int pl=0;pl<len(pool);pl++)
               {
                  if(pool[pl]->flag & CREATUREFLAG_SLEEPER&&
                     ((pool[pl]->type==CREATURE_MAFIA_HITMAN) || (pool[pl]->type==CREATURE_MAFIA_LADY) || (pool[pl]->type==CREATURE_MAFIA_DON)|| (pool[pl]->type==CREATURE_MAFIA_YOYIMBO)))
                  {
                     mafiasleepercount=1;
                  }
               }
               if(mafiasleepercount||!LCSrandom(5))
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(8,1);
                  addstr("You have received ", gamelog);
                  if(mafiasleepercount)addstr("your Mobster's warning", gamelog);
                  else addstr("an anonymous tip", gamelog);
                  addstr(" that the Mafia ", gamelog);
                  move(9,1);
                  addstr("are hiring an international agency to deal with the LCS ", gamelog);
                  gamelog.nextMessage();
                  
                  getkey();
               }
               
               continue;
            }
            
            
            location[l]->siege.timeuntilmafia=LCSrandom(3)+1;
            // *JDS* Mafia sleepers may give a warning before corp raids
            int mafiasleepercount=0;
            for(int pl=0;pl<len(pool);pl++)
            {
               if(pool[pl]->flag & CREATUREFLAG_SLEEPER&&
                  ((pool[pl]->type==CREATURE_MAFIA_HITMAN) || (pool[pl]->type==CREATURE_MAFIA_LADY) || (pool[pl]->type==CREATURE_MAFIA_DON)|| (pool[pl]->type==CREATURE_MAFIA_YOYIMBO)))
               {
                  mafiasleepercount=1;
               }
            }
            if(mafiasleepercount||!LCSrandom(5))
            {
               erase();
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               addstr("You have received ", gamelog);
               if(mafiasleepercount)addstr("your Mobster's warning", gamelog);
               else addstr("an anonymous tip", gamelog);
               addstr(" that the Mafia ", gamelog);
               move(9,1);
               addstr("is planning to attack ", gamelog);
               addstr(location[l]->getname(), gamelog);
               addstr(".", gamelog);
               gamelog.nextMessage();
               
               getkey();
            }
         }
         else if((location[l]->siege.timeuntilmafia>0)&&!location[l]->siege.siege)location[l]->siege.timeuntilmafia--; // Mafia raid countdown!
         else if(location[l]->siege.timeuntilmafia==0&&!location[l]->siege.siege&&(offended_mafia || contracted_mafia)&&numpres>0)
         {
             location[l]->siege.timeuntilmafia=-1;
             
             if (!army_can_siege(SIEGE_MAFIA, 0, l))
             {
                 erase();
                 set_color(COLOR_WHITE,COLOR_BLACK,1);
                 move(8,1);
                 addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                 addstr(" has convinced the Mafia to leave ", gamelog);
                 addstr(location[l]->getname(), gamelog);
                 addstr(" alone!", gamelog);
                 gamelog.newline();
                 getkey();
                 continue;
             }
             
            music.play(MUSIC_SIEGE);
            // Mafia raid!
            erase();
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            
            move(8,1);
            addstr("1930s-era cars pull up to ", gamelog);
            addstr(location[l]->getname(), gamelog);
            addstr("!", gamelog);
            gamelog.nextMessage();
            
            getkey();
            
            location[l]->siege.siege=1;
            location[l]->siege.siegetype=SIEGE_MAFIA;
            location[l]->siege.underattack=1;
            location[l]->siege.lights_off=0;
            location[l]->siege.cameras_off=0;
            if (offended_mafia > contracted_mafia)
               offended_mafia /= 2;
            else
               contracted_mafia--;
         }
         //Mobsters aren't interested in wildernesses except as a convenient place to dump bodies.
         else if ((terra_vitae_health > 0) && ((location[l]->type == SITE_BUSINESS_TERRAVITAE) || (location[l]->type == SITE_RESIDENTIAL_TERRAVITAE)))
         {
            if ((location[l]->siege.timeuntilmafia == 0) && !location[l]->siege.siege)
            {
                location[l]->siege.timeuntilmafia=-1;
                
                if (!army_can_siege(SIEGE_MAFIA, 0, l))
                {
                    erase();
                    set_color(COLOR_WHITE,COLOR_BLACK,1);
                    move(8,1);
                    addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                    addstr(" has convinced the Mafia to leave ", gamelog);
                    addstr(location[l]->getname(), gamelog);
                    addstr(" alone!", gamelog);
                    gamelog.newline();
                    getkey();
                    continue;
                }
                
               location[l]->siege.siege=1;
               location[l]->siege.siegetype=SIEGE_MAFIA;
               location[l]->siege.underattack=1;
               
               if (engendered_terravitae) //The LCS knows what TV is experiencing
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  
                  move(8,1);
                  addstr("The Mafia is attacking ", gamelog);
                  addstr(location[l]->getname(), gamelog);
                  addstr("!", gamelog);
                  gamelog.newline();
                  
                  
                  move(12,1);
                  addstr("Because the LCS is not on hand, TV will have to fight this off themselves.", gamelog);
                  
                  move (15,1);
                  addstr("Press Esc to ponder the situation...");
                  int c;
                  do c=getkey(); while(c!='x'&&c!=ESC);
               }
            }
         }
         else if(location[l]->siege.timeuntilmafia==0)location[l]->siege.timeuntilmafia=-1; // Silently call off foiled Mafia raids
          
         
         //Gangs
         if ((location[l]->siege.timeuntilgangs == -1) && !location[l]->siege.siege && ((!LCSrandom(150) && offended_gangs) || (!LCSrandom(30) && contracted_gangs)) && !location[l]->needcar)
            location[l]->siege.timeuntilgangs=0;
         else if ((LCSrandom(2000) < (4 - law[LAW_DRUGS] - law[LAW_PRISONS])) && (location[l]->type == SITE_BUSINESS_CRACKHOUSE))
         {
            //Gangs want their crackhouse back!
            offended_gangs++;
            location[l]->siege.timeuntilgangs=0;
         }
         else if((location[l]->siege.timeuntilgangs>0)&&!location[l]->siege.siege)location[l]->siege.timeuntilmafia--; // Gang raid countdown!
         else if(location[l]->siege.timeuntilgangs==0&&!location[l]->siege.siege&&(offended_gangs || contracted_gangs)&&numpres>0)
         {
             location[l]->siege.timeuntilgangs=-1;
             
             if (!army_can_siege(SIEGE_GANGS, 0, l))
             {
                 erase();
                 set_color(COLOR_WHITE,COLOR_BLACK,1);
                 move(8,1);
                 addstr("Drug gangs have lost a hopeless battle against ", gamelog);
                 addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                 addstr(" while trying to strike at ", gamelog);
                 addstr(location[l]->getname(), gamelog);
                 addstr(" alone!", gamelog);
                 gamelog.newline();
                 getkey();
                 continue;
             }
             
            music.play(MUSIC_SIEGE);
            // Gang raid!
            erase();
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            
            move(8,1);
            addstr("Baggy-clothed gang members saunter up to ", gamelog);
            addstr(location[l]->getname(), gamelog);
            addstr(" and shoot in the doors!", gamelog);
            gamelog.nextMessage();
            
            getkey();
            
            location[l]->siege.siege=1;
            location[l]->siege.siegetype=SIEGE_GANGS;
            location[l]->siege.underattack=1;
            location[l]->siege.lights_off=0;
            location[l]->siege.cameras_off=0;
            if (contracted_gangs)
               contracted_gangs--;
            else
               offended_gangs--;
         }
         //Gangbangers aren't interested in wildernesses except as a convenient place to dump bodies.
         else if ((terra_vitae_health > 0) && ((location[l]->type == SITE_BUSINESS_TERRAVITAE) || (location[l]->type == SITE_RESIDENTIAL_TERRAVITAE)))
         {
            if ((location[l]->siege.timeuntilgangs == 0) && !location[l]->siege.siege)
            {
                location[l]->siege.timeuntilgangs=-1;
                
                if (!army_can_siege(SIEGE_GANGS, 0, l))
                {
                    erase();
                    set_color(COLOR_WHITE,COLOR_BLACK,1);
                    move(8,1);
                    addstr("Drug gangs have lost a hopeless battle against ", gamelog);
                    addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                    addstr(" while trying to strike at ", gamelog);
                    addstr(location[l]->getname(), gamelog);
                    addstr(" alone!", gamelog);
                    gamelog.newline();
                    getkey();
                    continue;
                }
                
               location[l]->siege.siege=1;
               location[l]->siege.siegetype=SIEGE_GANGS;
               location[l]->siege.underattack=1;
               
               if (engendered_terravitae) //The LCS knows what TV is experiencing
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  
                  move(8,1);
                  addstr("Gangbangers are raiding ", gamelog);
                  addstr(location[l]->getname(), gamelog);
                  addstr("!", gamelog);
                  gamelog.newline();
                  
                  
                  move(12,1);
                  addstr("Because the LCS is not on hand, TV will have to fight this off themselves.", gamelog);
                  
                  move (15,1);
                  addstr("Press Esc to ponder the situation...");
                  int c;
                  do c=getkey(); while(c!='x'&&c!=ESC);
               }
            }
         }
         else if(location[l]->siege.timeuntilgangs==0)location[l]->siege.timeuntilgangs=-1; // Silently call off foiled gang raids
          
         
         //Terra Vitae
         if((location[l]->heat || location[l]->compound_walls&COMPOUND_PRINTINGPRESS)&&location[l]->siege.timeuntilterravitae==-1&&!location[l]->siege.siege&&!LCSrandom(60)&&numpres>0&&offended_terravitae)
         {
            location[l]->siege.timeuntilterravitae=LCSrandom(3)+1;
            //Terra Vitae sleepers won't let you know what's coming. THEY think THEY'RE infiltrating YOU!
         }
         else if(location[l]->siege.timeuntilterravitae>0)location[l]->siege.timeuntilterravitae--; // TV raid countdown!
         else if(location[l]->siege.timeuntilterravitae==0&&!location[l]->siege.siege&&numpres>0)
         {
             location[l]->siege.timeuntilterravitae=-1;
             
             if (!army_can_siege(SIEGE_TERRAVITAE, 0, l))
             {
                 erase();
                 set_color(COLOR_WHITE,COLOR_BLACK,1);
                 move(8,1);
                 addstr("You are pretty sure that Terra Vitae tried to attack ", gamelog);
                 addstr(location[l]->getname(), gamelog);
                 addstr(", but ", gamelog);
                 addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                 addstr(" convinced them that discretion was the better part of valor!", gamelog);
                 gamelog.newline();
                 getkey();
                 continue;
             }
             
            music.play(MUSIC_SIEGE);
            // TV raid!
            erase();
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            
            move(8,1);
            addstr("Small white cars and dirty brown pickups pull up to ", gamelog);
            addstr(location[l]->getname(), gamelog);
            addstr("!", gamelog);
            gamelog.newline();
            
            getkey();
            
            
            // Terra Vitae Raids safehouse
            erase();
            set_color(COLOR_RED,COLOR_BLACK,1);
            
            move(8,1);
            addstr("Terra Vitae members come out and break through the second-floor windows!", gamelog);
            gamelog.nextMessage();
            
            getkey();
            
            location[l]->siege.siege=1;
            location[l]->siege.siegetype=SIEGE_TERRAVITAE;
            location[l]->siege.underattack=1;
            location[l]->siege.lights_off=0;
            location[l]->siege.cameras_off=0;
         }
         //Terra Vitae won't raid itself or the wilderness, obviously
         else if(location[l]->siege.timeuntilterravitae==0)location[l]->siege.timeuntilterravitae=-1; // Silently call off foiled TV raids
          
         
         //Assassins
         if(contracted_ica&&location[l]->siege.timeuntilassassins==-1&&!location[l]->siege.siege&&!LCSrandom(30)&&numpres>0) //They don't need heat to find you!
         {
            location[l]->siege.timeuntilassassins = LCSrandom(3) + 1;
            
            int agentsleepercount=0;
            for(int pl=0;pl<len(pool);pl++)
            {
               if(pool[pl]->flag & CREATUREFLAG_SLEEPER&&
                  pool[pl]->type==CREATURE_AGENCYASSASSIN)
               {
                  //if(pool[pl]->infiltration*100>LCSrandom(100))
                  {
                     agentsleepercount=1;
                     break;
                  }
               }
            }
            if(agentsleepercount)
            {
               erase();
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               addstr("A sleeper assassin has reported that a contract is out ", gamelog);
               move(9,1);
               addstr("on you, now. They plan to catch you at ", gamelog);
               addstr(location[l]->name, gamelog);
               gamelog.nextMessage();
               
               getkey();
            }
         }
         else if((location[l]->siege.timeuntilassassins>0)&&!location[l]->siege.siege)location[l]->siege.timeuntilassassins--; // Assassin raid countdown!
         else if(location[l]->siege.timeuntilassassins==0&&!location[l]->siege.siege&&contracted_ica&&numpres>0)
         {
             //Revolutionary armies are NOT capable of stopping the international assassins. They are too good at stealth / disguise!
            music.play(MUSIC_SIEGE);
            location[l]->siege.timeuntilassassins=-1;
            // Assassin raid!
            erase();
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            
            move(8,1);
            addstr("Your liberals get the sense that something is wrong at ", gamelog);
            addstr(location[l]->getname(), gamelog);
            addstr("!", gamelog);
            gamelog.nextMessage();
             
             if (!army_can_siege(SIEGE_ICA, 0, l))
             {
                 addstr(" Even ", gamelog);
                 addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                 addstr(" cannot protect you!", gamelog);
                 gamelog.newline();
                 getkey();
                 continue;
             }
            
            getkey();
            
            location[l]->siege.siege=1;
            location[l]->siege.siegetype=SIEGE_ICA;
            location[l]->siege.underattack=1;
            location[l]->siege.lights_off=0;
            location[l]->siege.cameras_off=0;
            contracted_ica--;
         }
         //Assassins aren't interested in wildernesses.
         else if ((terra_vitae_health > 0) && ((location[l]->type == SITE_BUSINESS_TERRAVITAE) || (location[l]->type == SITE_RESIDENTIAL_TERRAVITAE)))
         {
            if ((location[l]->siege.timeuntilassassins == 0) && !location[l]->siege.siege)
            {
               location[l]->siege.siege=1;
               location[l]->siege.siegetype=SIEGE_ICA;
               location[l]->siege.underattack=1;
               location[l]->siege.timeuntilassassins=-1;
               
               if (engendered_terravitae) //The LCS knows what TV is experiencing
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  
                  move(8,1);
                  addstr(location[l]->getname(), gamelog);
                  addstr(" is under assault by assassins!", gamelog);
                  gamelog.newline();
                  
                  
                  move(12,1);
                  addstr("Because the LCS is not on hand, TV will have to fight this off themselves.", gamelog);
                  
                  move (15,1);
                  addstr("Press Esc to ponder the situation...");
                  int c;
                  do c=getkey(); while(c!='x'&&c!=ESC);
               }
            }
         }
         else if(location[l]->siege.timeuntilassassins==0)location[l]->siege.timeuntilassassins=-1; // Silently call off foiled Assassin raids
          

          //Supervillains
         for (int i = 0; (i < 3) && (necstate > NEC_DORMANT); i++)
         {
            bool lcstarget = false;
            bool tvtarget = false;
            
            if (location[l]->heat&&numpres>0)
               lcstarget = true;
            if (((terra_vitae_health > 0) && ((location[l]->type == SITE_RESIDENTIAL_TERRAVITAE) || (location[l]->type == SITE_BUSINESS_TERRAVITAE))) || (location[l]->type == SITE_OUTDOOR_WILDERNESS))
               tvtarget = true;
            
            if (location[l]->siege.timeuntilsupervillains==-1&&!LCSrandom(200)&&!location[l]->siege.siege&&(lcstarget||tvtarget))
            {
               location[l]->siege.timeuntilsupervillains=LCSrandom(3)+1;
               location[l]->siege.supervillaintypeattacking=uniqueCreatures.Get_Supervillain_Type(i);
               //Supervillains belong to one of five different types. If none of the five types are represented among the list of living supervillains, the siege will not happen (the instigator is dead).
               
               //You won't get any warning, since the minions don't know anything until they're ordered!
            }
            else if((location[l]->siege.timeuntilsupervillains>0)&&!location[l]->siege.siege)location[l]->siege.timeuntilsupervillains--; // Villain raid countdown!
            else if(location[l]->siege.timeuntilsupervillains==0&&!location[l]->siege.siege&&uniqueCreatures.Supervillain_Type_Represented(location[l]->siege.supervillaintypeattacking)&&numpres>0)
            {
               music.play(MUSIC_SIEGE);
               location[l]->siege.timeuntilsupervillains=-1;
               // Supervillain raid!
               erase();
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               
               move(8,1);
               addstr("An evil supervillain's minions are raiding the ", gamelog);
               addstr(location[l]->getname(), gamelog);
               addstr("!", gamelog);
               gamelog.nextMessage();
                
                if (!army_can_siege(SIEGE_SUPERVILLAIN, 0, l))
                {
                    addstr(" Even ", gamelog);
                    addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                    addstr(" cannot stem the onslaught!", gamelog);
                    gamelog.newline();
                    getkey();
                    continue;
                }
               
               getkey();
               
               location[l]->siege.siege=1;
               location[l]->siege.siegetype=SIEGE_SUPERVILLAIN;
               location[l]->siege.underattack=1;
               location[l]->siege.lights_off=0;
               location[l]->siege.cameras_off=0;
            }
            else if (location[l]->type == SITE_OUTDOOR_WILDERNESS)
            {
               if (engendered_terravitae) //TV lets LCS know what is going on
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  
                  move(8,1);
                  addstr("Supervillains are assaulting the wilderness for sheer kicks!", gamelog);
                  gamelog.newline();
                  location[l]->siege.siege=1;
                  location[l]->siege.siegetype=SIEGE_SUPERVILLAIN;
                  location[l]->siege.underattack=1;
                  getkey();
               }
            }
            else if ((terra_vitae_health > 0) && ((location[l]->type == SITE_BUSINESS_TERRAVITAE) || (location[l]->type == SITE_RESIDENTIAL_TERRAVITAE)))
            {
               if ((location[l]->siege.timeuntilsupervillains == 0) && !location[l]->siege.siege)
               {
                  location[l]->siege.siege=1;
                  location[l]->siege.siegetype=SIEGE_SUPERVILLAIN;
                  location[l]->siege.underattack=1;
                  location[l]->siege.timeuntilsupervillains=-1;
                  
                  if (engendered_terravitae) //The LCS knows what TV is experiencing
                  {
                     erase();
                     set_color(COLOR_WHITE,COLOR_BLACK,1);
                     
                     move(8,1);
                     addstr(" A supervillain is attacking ", gamelog);
                     addstr(location[l]->getname(), gamelog);
                     addstr("!", gamelog);
                     gamelog.newline();
                     
                     
                     move(12,1);
                     addstr("Because the LCS is not on hand, TV will have to fight this off themselves.", gamelog);
                     
                     move (15,1);
                     addstr("Press Esc to ponder the situation...");
                     int c;
                     do c=getkey(); while(c!='x'&&c!=ESC);
                  }
               }
            }
            else if(location[l]->siege.timeuntilsupervillains==0)location[l]->siege.timeuntilsupervillains=-1; // Silently call off dodged supervillain raids
         }
          
         
         //Murderers
         if(location[l]->heat&&location[l]->siege.timeuntilmurderers==-1&&!location[l]->siege.siege&&offended_murderers&&!LCSrandom(180)&&numpres>0)
         {
            location[l]->siege.timeuntilmurderers=LCSrandom(7)+1;
            erase();
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            move(8,1);
            addstr("You've heard word through the underground that someone ", gamelog);
            move(9,1);
            addstr("is gathering friends to attack the LCS.", gamelog);
             getch();
         }
         else if(location[l]->siege.timeuntilmurderers>0)location[l]->siege.timeuntilmurderers--; // Murderer raid countdown!
         else if(location[l]->siege.timeuntilmurderers==0&&!location[l]->siege.siege&&offended_murderers&&numpres>0)
         {
             location[l]->siege.timeuntilmurderers=-1;
             
             if (!army_can_siege(SIEGE_MURDERERS, 0, l))
             {
                 erase();
                 set_color(COLOR_WHITE,COLOR_BLACK,1);
                 move(8,1);
                 addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                 addstr(" has managed to keep the murderers away from ", gamelog);
                 addstr(location[l]->getname(), gamelog);
                 addstr("!", gamelog);
                 gamelog.newline();
                 getkey();
                 continue;
             }
             
            music.play(MUSIC_SIEGE);
            // Murderers raids!
            erase();
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            
            move(8,1);
            addstr("Unmarked pickup trucks drive up to the ", gamelog);
            addstr(location[l]->getname(), gamelog);
            addstr("!", gamelog);
            gamelog.newline();
            
            
            getkey();
            
            location[l]->siege.siege=1;
            location[l]->siege.siegetype=SIEGE_MURDERERS;
            location[l]->siege.underattack=1;
         }
         else if ((terra_vitae_health > 0) && ((location[l]->type == SITE_BUSINESS_TERRAVITAE) || (location[l]->type == SITE_RESIDENTIAL_TERRAVITAE))) //Murderers won't bother with the wilderness
         {
            if ((location[l]->siege.timeuntilmurderers == 0) && !location[l]->siege.siege)
            {
                location[l]->siege.timeuntilmurderers=-1;
                
                if (!army_can_siege(SIEGE_MURDERERS, 0, l))
                {
                    erase();
                    set_color(COLOR_WHITE,COLOR_BLACK,1);
                    move(8,1);
                    addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                    addstr(" has managed to keep the murderers away from ", gamelog);
                    addstr(location[l]->getname(), gamelog);
                    addstr("!", gamelog);
                    gamelog.newline();
                    getkey();
                    continue;
                }
                
               location[l]->siege.siege=1;
               location[l]->siege.siegetype=SIEGE_MURDERERS;
               location[l]->siege.underattack=1;
               
               if (engendered_terravitae) //The LCS knows what TV is experiencing
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  
                  move(8,1);
                  addstr("Murderers are attacking ", gamelog);
                  addstr(location[l]->getname(), gamelog);
                  addstr("!", gamelog);
                  gamelog.newline();
                  
                  
                  move(12,1);
                  addstr("Because the LCS is not on hand, TV will have to fight this off themselves.", gamelog);
                  
                  move (15,1);
                  addstr("Press Esc to ponder the situation...");
                  int c;
                  do c=getkey(); while(c!='x'&&c!=ESC);
               }
            }
         }
         else if(location[l]->siege.timeuntilmurderers==0)
         {
            location[l]->siege.timeuntilmurderers=-1;
            
            erase();
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            
            move(8,1);
            addstr("Murderers are attacking ", gamelog);
            addstr(location[l]->getname(), gamelog);
            addstr("!", gamelog);
            gamelog.newline();
         }
          
          
          //Sports teams
          if(location[l]->heat&&location[l]->siege.timeuntilsportsteams==-1&&!location[l]->siege.siege&&offended_sportsteams&&!LCSrandom(180)&&numpres>0)
          {
             location[l]->siege.timeuntilsportsteams=LCSrandom(7)+1;
              
              for (int p = 0; p < pool.size(); p++)
              {
                  if ((pool[p]->flag & CREATUREFLAG_SLEEPER) && ((pool[p]->type == CREATURE_ATHLETE) || (pool[p]->type == CREATURE_FOOTBALLCOACH) || (pool[p]->type == CREATURE_CHEERLEADER)))
                  {
                      erase();
                      set_color(COLOR_WHITE,COLOR_BLACK,1);
                      move(8,1);
                      addstr("Your sleeper ", gamelog);
                      addstr(pool[p]->name);
                      addstr(" has warned you that a conservative sports team and its fans ", gamelog);
                      move(9,1);
                      addstr("is organizing a \"game\" with the LCS.", gamelog);
                      getch();
                  }
              }
          }
          else if(location[l]->siege.timeuntilsportsteams>0)location[l]->siege.timeuntilsportsteams--; // Sports team raid countdown!
          else if(location[l]->siege.timeuntilsportsteams==0&&!location[l]->siege.siege&&offended_sportsteams&&numpres>0)
          {
              location[l]->siege.timeuntilsportsteams=-1;
              
              if (!army_can_siege(SIEGE_SPORTSTEAMS, 0, l))
              {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(8,1);
                  addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                  addstr(" slaughtered players, fans, and cheerleaders of a sports team trying to get at ", gamelog);
                  addstr(location[l]->getname(), gamelog);
                  addstr("!", gamelog);
                  gamelog.newline();
                  getkey();
                  continue;
              }
              
             music.play(MUSIC_SIEGE);
             // Sports teams raid!
             erase();
             set_color(COLOR_WHITE,COLOR_BLACK,1);
             
             move(8,1);
             addstr("Large busses pull up to the ", gamelog);
             addstr(location[l]->getname(), gamelog);
             addstr("!", gamelog);
             gamelog.newline();
             
             
             getkey();
             
             location[l]->siege.siege=1;
             location[l]->siege.siegetype=SIEGE_SPORTSTEAMS;
             location[l]->siege.underattack=1;
          }
          else if ((terra_vitae_health > 0) && ((location[l]->type == SITE_BUSINESS_TERRAVITAE) || (location[l]->type == SITE_RESIDENTIAL_TERRAVITAE))) //Sports Teams won't bother with the wilderness
          {
             if ((location[l]->siege.timeuntilsportsteams == 0) && !location[l]->siege.siege)
             {
                 location[l]->siege.timeuntilsportsteams=-1;
                 
                 if (!army_can_siege(SIEGE_SPORTSTEAMS, 0, l))
                 {
                     erase();
                     set_color(COLOR_WHITE,COLOR_BLACK,1);
                     move(8,1);
                     addstr(revolutionary_armies[get_army_for_location(l)]->Name, gamelog);
                     addstr(" slaughtered players, fans, and cheerleaders of a sports team trying to get at ", gamelog);
                     addstr(location[l]->getname(), gamelog);
                     addstr("!", gamelog);
                     gamelog.newline();
                     getkey();
                     continue;
                 }
                 
                location[l]->siege.siege=1;
                location[l]->siege.siegetype=SIEGE_SPORTSTEAMS;
                location[l]->siege.underattack=1;
                
                if (engendered_terravitae) //The LCS knows what TV is experiencing
                {
                   erase();
                   set_color(COLOR_WHITE,COLOR_BLACK,1);
                   
                   move(8,1);
                   addstr("A sports team is attacking ", gamelog);
                   addstr(location[l]->getname(), gamelog);
                   addstr("!", gamelog);
                   gamelog.newline();
                   
                   
                   move(12,1);
                   addstr("Because the LCS is not on hand, TV will have to fight this off themselves.", gamelog);
                   
                   move (15,1);
                   addstr("Press Esc to ponder the situation...");
                   int c;
                   do c=getkey(); while(c!='x'&&c!=ESC);
                }
             }
          }
          else if(location[l]->siege.timeuntilsportsteams==0)
          {
             location[l]->siege.timeuntilsportsteams=-1;
             
             erase();
             set_color(COLOR_WHITE,COLOR_BLACK,1);
             
             move(8,1);
             addstr("A sports team is attacking ", gamelog);
             addstr(location[l]->getname(), gamelog);
             addstr("!", gamelog);
             gamelog.newline();
          }
          
          //Revolutionary Armies
          int localarmy = get_army_for_location(l);
          if (localarmy < 0)
              continue;
          else
          {
              if ((location[l]->heat) && (location[l]->siege.timeuntilrevolutionaries== -1) && !location[l]->siege.siege && !LCSrandom(180) && (numpres > 0) && army_can_siege(SIEGE_REVOLUTIONARYARMY, 0, l))
                  location[l]->siege.timeuntilrevolutionaries=LCSrandom(4)+1; //You do not get a warning
              else if (location[l]->siege.timeuntilrevolutionaries>0)
                  location[l]->siege.timeuntilrevolutionaries--; // Revolutionary Army raid countdown!
              else if (location[l]->siege.timeuntilrevolutionaries==0&&!location[l]->siege.siege&&numpres>0)
              {
                  music.play(MUSIC_SIEGE);
                  location[l]->siege.timeuntilrevolutionaries=-1;
                  // Revel army raids!
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  
                  move(8,1);
                  addstr(revolutionary_armies[localarmy]->Name, gamelog);
                  addstr(" have surrounded ");
                  addstr(location[l]->getname(), gamelog);
                  addstr("!", gamelog);
                  gamelog.newline();
                  
                  getkey();
                  
                  location[l]->siege.siege=1;
                  location[l]->siege.siegetype=SIEGE_REVOLUTIONARYARMY;
                  location[l]->siege.underattack=1;
              }
              else
                  location[l]->siege.timeuntilrevolutionaries=-1;
          }
          
          
          
         //Any more go here
      }
   }
}



/* siege - updates sieges in progress */
void siegeturn(char clearformess)
{
   if(disbanding)return;
    
   // Count people at each location
   int l;
   //int hs=-1;
   int* liberalcount = new int[len(location)];
   char* food_prep   = new char[len(location)];

   // Clear food_prep and liberalcount lists
   std::memset(food_prep,0,len(location));
   std::memset(liberalcount,0,sizeof(int)*len(location));

   for(int p=0;p<len(pool);p++)
   {
      if(!pool[p]->alive)continue; // Dead people don't count
      if(pool[p]->align!=1)continue; // Non-liberals don't count
      if(pool[p]->location==-1)continue; // Vacationers don't count
      liberalcount[pool[p]->location]++;
   }

   for(l=0;l<len(location);l++) if(location[l]->siege.siege)
      {
         //resolve sieges with no people
         if((liberalcount[l]==0) && (location[l]->renting != RENTING_TERRAVITAE))
         {
            erase();
            set_color(COLOR_WHITE,COLOR_BLACK,1);

            if (location[l]->type == SITE_OUTDOOR_WILDERNESS)
            {
               if (resolve_wilderness_attack(location[l]->siege.siegetype, location[l]->siege.escalationstate) == 1) //If Terra Vitae defended it
                  continue;
               else
                  location[l]->siege.siege = 0;

            }
            
            move(8,1);
            addstr("Conservatives have raided the ", gamelog);
            addstr(location[l]->getname(), gamelog);
            if (location[l]->type == SITE_OUTDOOR_WILDERNESS)
               addstr(", which was unoccupied.");
            else
               addstr(", an unoccupied safehouse.", gamelog);
            gamelog.newline();

            if(location[l]->siege.siegetype==SIEGE_CCS&&location[l]->type==SITE_INDUSTRY_WAREHOUSE)
               location[l]->renting=RENTING_CCS; // CCS Captures warehouse

            getkey();

            int y=9;

            for(int p=len(pool)-1;p>=0;p--)
            {
               if(pool[p]->location!=l) continue;
               if(!pool[p]->alive)
               {
                  move(y++,1);
                  addstr(pool[p]->name);
                  addstr("'s corpse has been recovered.", gamelog);
                  gamelog.newline();

                  getkey();

                  delete_and_remove(pool,p);
                  continue;
               }
               if(pool[p]->align!=1)
               {
                  move(y++,1);
                  addstr(pool[p]->name);
                  addstr(" has been rescued.", gamelog);
                  gamelog.newline();

                  getkey();

                  delete_and_remove(pool,p);
                  continue;
               }
            }
            delete_and_clear(location[l]->loot);

            for(int v=len(vehicle)-1;v>=0;v--) if(vehicle[v]->get_location()==l) delete_and_remove(vehicle,v);

            gamelog.newline();

            location[l]->siege.siege=0;
         }
         //LCS not there, but Terra Vitae is
         else if ((liberalcount[l]==0) && (terra_vitae_health > 0) && ((location[l]->type == SITE_BUSINESS_TERRAVITAE) || (location[l]->type == SITE_RESIDENTIAL_TERRAVITAE)))
         {
            resolve_siege_terra_vitae(location[l]->type, location[l]->siege.siegetype, location[l]->siege.escalationstate);
            location[l]->siege.siege=0;
         }

         if(!location[l]->siege.underattack)
         {
            // Seperate logging message.
            gamelog.record("A day passes while under siege...");
            gamelog.newline();

            //EAT
            bool starving=false;
            int eaters=numbereating(l);
            if(location[l]->compound_stores==0&&eaters>0)
            {
               starving=true;
               if(clearformess) erase();
               else makedelimiter();
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               addstr("Your Liberals are starving!", gamelog);
               gamelog.newline();

               getkey();
            }
            if(location[l]->compound_stores>=eaters) location[l]->compound_stores-=eaters;
            else location[l]->compound_stores=0;

            //ATTACK!
            char attack=0;

            for(int p=0;p<len(pool);p++)
            {
               if(!pool[p]->alive||pool[p]->location!=l) continue;

               if(starving) pool[p]->blood-=LCSrandom(8)+4;

               // Check if liberal starved to death.
               if(pool[p]->blood<=0)
               {
                  pool[p]->die();
                  if (pool[p]->type == CREATURE_TERRAVITAE_LEADER)
                     newsstory.push_back(tv_leader_dies_story(pool[p], TVDEATH_STARVATION));

                  if(clearformess) erase();
                  else makedelimiter();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(8,1);
                  addstr(pool[p]->name , gamelog);
                  addstr(" has starved to death.", gamelog);
                  gamelog.newline();

                  getkey();
               }
            }

            if(!LCSrandom(12))attack=1;

            if(attack)
            {
               if(clearformess) erase();
               else makedelimiter();
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               addstr("The cops are coming!", gamelog);
               gamelog.newline();

               getkey();

               location[l]->siege.underattack=1;
            }
            else
            {
               char no_bad=1;

               //CUT LIGHTS
               if(!location[l]->siege.lights_off &&
                  !(location[l]->compound_walls & COMPOUND_GENERATOR) && !LCSrandom(10))
               {
                  no_bad=0;

                  if(clearformess) erase();
                  else makedelimiter();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(8,1);
                  addstr("The police have cut the lights!", gamelog);
                  gamelog.newline();

                  getkey();

                  location[l]->siege.lights_off=1;
               }

               //SNIPER
               if(!(location[l]->compound_walls & COMPOUND_BASIC) && !LCSrandom(5))
               {
                  no_bad=0;

                  vector<int> pol;
                  for(int p=0;p<len(pool);p++) if(pool[p]->alive&&pool[p]->location==l) pol.push_back(p);

                  if(len(pol))
                  {
                     if(clearformess) erase();
                     else makedelimiter();
                     set_color(COLOR_WHITE,COLOR_BLACK,1);
                     move(8,1);
                     int targ=pickrandom(pol);
                     if((int)LCSrandom(100)>pool[targ]->juice)
                     {
                        addstr("A sniper takes out ", gamelog);
                        addstr(pool[targ]->name, gamelog);
                        addstr("!", gamelog);
                        gamelog.newline();

                        if(pool[targ]->align==1) stat_dead++,liberalcount[l]--;

                        removesquadinfo(*pool[targ]);

                        pool[targ]->die();
                        if (pool[targ]->type == CREATURE_TERRAVITAE_LEADER)
                           newsstory.push_back(tv_leader_dies_story(pool[targ], TVDEATH_SNIPER));
                     }
                     else
                     {
                        addstr("A sniper nearly hits ", gamelog);
                        addstr(pool[targ]->name, gamelog);
                        addstr("!", gamelog);
                        gamelog.newline();
                     }

                     getkey();
                  }
               }

               if(location[l]->siege.escalationstate>=3 && !LCSrandom(3))
               {
                  no_bad=0;

                  //AIR STRIKE!
                  bool hit=true;

                  if(clearformess) erase();
                  else makedelimiter();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(8,1);
                  addstr("You hear planes streak overhead!", gamelog);
                  gamelog.newline();

                  getkey();

                  bool hasAAGun = location[l]->compound_walls & COMPOUND_AAGUN;
                  bool hasGenerator = location[l]->compound_walls & COMPOUND_GENERATOR;

                  if(hasAAGun)
                  {
                     if(clearformess) erase();
                     else makedelimiter();
                     move(8,1);
                     addstr("The thunder of the anti-aircraft gun shakes the compound!", gamelog);
                     gamelog.newline();

                     getkey();

                     if(clearformess) erase();
                     else makedelimiter();
                     move(8,1);
                     if(LCSrandom(5))
                     {
                        hit=false;
                        if(LCSrandom(2))
                        {
                           addstr("You didn't shoot any down, but you've made them think twice!", gamelog);
                           getkey();
                        }
                        else
                        {
                           addstr("Hit! One of the bombers slams into to the ground.", gamelog);
                           gamelog.newline();

                           getkey();

                           if(clearformess) erase();
                           else makedelimiter();
                           move(8,1);
                           addstr("It's all over the TV. Everyone in the Liberal Crime Squad gains 20 juice!", gamelog);
                           for(int p=0;p<len(pool);p++) addjuice(*pool[p],20,1000);
                           getkey();
                           //Make movie
                           CheckMovieInspiration(20, GENRE_ACTION, VIEW_LIBERALCRIMESQUAD, VIEW_POLICEBEHAVIOR, ALIGN_ELITELIBERAL, INSPIRATION_SIEGE, -1, 1);
                        }
                        gamelog.newline();

                     }
                     else
                     {
                        addstr("A skilled pilot gets through!", gamelog);
                        gamelog.newline();

                        getkey();
                     }
                  }

                  if(hit)
                  {
                     if(clearformess) erase();
                     else makedelimiter();
                     move(8,1);
                     addstr("Explosions rock the compound!", gamelog);
                     gamelog.newline();

                     getkey();

                     if(hasAAGun && !LCSrandom(3))
                     {
                        if(clearformess) erase();
                        else makedelimiter();
                        move(8,1);
                        addstr("The anti-aircraft gun takes a direct hit!", gamelog);
                        gamelog.newline();

                        getkey();

                        if(clearformess) erase();
                        else makedelimiter();
                        move(8,1);
                        addstr("There's nothing left but smoking wreckage...", gamelog);
                        gamelog.newline();

                        getkey();

                        location[l]->compound_walls&=~COMPOUND_AAGUN;
                     }
                     else if(hasGenerator && !LCSrandom(3))
                     {
                        if(clearformess) erase();
                        else makedelimiter();
                        move(8,1);
                        addstr("The generator has been destroyed!", gamelog);
                        gamelog.newline();

                        getkey();

                        if(clearformess) erase();
                        else makedelimiter();
                        move(8,1);
                        addstr("The lights fade and all is dark.", gamelog);
                        gamelog.newline();

                        getkey();

                        location[l]->compound_walls&=~COMPOUND_GENERATOR;
                        location[l]->siege.lights_off=1;
                     }
                     if(!LCSrandom(2))
                     {
                        vector<int> pol;
                        for(int p=0;p<len(pool);p++) if(pool[p]->alive&&pool[p]->location==l) pol.push_back(p);

                        if(len(pol))
                        {
                           if(clearformess) erase();
                           else makedelimiter();
                           set_color(COLOR_WHITE,COLOR_BLACK,1);
                           move(8,1);
                           int targ=pickrandom(pol);
                           if((int)LCSrandom(100)>pool[targ]->juice)
                           {
                              addstr(pool[targ]->name, gamelog);
                              addstr(" was killed in the bombing!", gamelog);
                              gamelog.newline();

                              if(pool[targ]->align==1) stat_dead++,liberalcount[l]--;

                              removesquadinfo(*pool[targ]);

                              pool[targ]->die();
                              if (pool[targ]->type == CREATURE_TERRAVITAE_LEADER)
                                 newsstory.push_back(tv_leader_dies_story(pool[targ], TVDEATH_AIRFORCE));
                           }
                           else
                           {
                              addstr(pool[targ]->name, gamelog);
                              addstr(" narrowly avoided death!", gamelog);
                              gamelog.newline();
                           }

                           getkey();
                        }
                        //Make movie
                        CheckMovieInspiration(20, GENRE_ACTION, VIEW_MILITARY, VIEW_LIBERALCRIMESQUAD, ALIGN_CONSERVATIVE, INSPIRATION_SIEGE, -1, 1);
                     }
                     else
                     {
                        if(clearformess) erase();
                        else makedelimiter();
                        move(8,1);
                        addstr("Fortunately, no one is hurt.", gamelog);
                        gamelog.newline();

                        getkey();
                     }
                  }
               }

               if((location[l]->compound_walls & COMPOUND_TANKTRAPS) &&
                  location[l]->siege.escalationstate>=3 && !LCSrandom(15))
               {
                  no_bad=0;

                  //ENGINEERS
                  if(clearformess) erase();
                  else makedelimiter();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(8,1);
                  addstr("Army engineers have removed your tank traps.", gamelog);
                  gamelog.newline();

                  getkey();

                  if(clearformess) move(9,1);
                  else
                  {
                     makedelimiter();
                     move(8,1);
                  }
                  addstr("The tank moves forward to your compound entrance.", gamelog);
                  gamelog.newline();

                  getkey();

                  location[l]->compound_walls&=~COMPOUND_TANKTRAPS;
               }

               //NEED GOOD THINGS TO BALANCE THE BAD

               // ELITE REPORTER SNEAKS IN
               if(!LCSrandom(20)&&no_bad&&liberalcount[l]>0)
               {
                  char repname[200];
                  generate_name(repname);

                  set_color(COLOR_WHITE,COLOR_BLACK,0);

                  erase();
                  move(1,1);
                  addstr("Elitist ", gamelog);
                  addstr(repname, gamelog);
                  addstr(" from the ", gamelog);
                  switch(LCSrandom(5))
                  {
                     case 0:addstr("news program", gamelog);break;
                     case 1:addstr("news magazine", gamelog);break;
                     case 2:addstr("website", gamelog);break;
                     case 3:addstr("scandal rag", gamelog);break;
                     case 4:addstr("newspaper", gamelog);break;
                  }
                  addstr(" ");
                  switch(LCSrandom(12))
                  {
                     case 0:addstr("Daily", gamelog);break;
                     case 1:addstr("Nightly", gamelog);break;
                     case 2:addstr("Current", gamelog);break;
                     case 3:addstr("Pressing", gamelog);break;
                     case 4:addstr("Socialist", gamelog);break;
                     case 5:addstr("American", gamelog);break;
                     case 6:addstr("National", gamelog);break;
                     case 7:addstr("Union", gamelog);break;
                     case 8:addstr("Foreign", gamelog);break;
                     case 9:addstr("Associated", gamelog);break;
                     case 10:addstr("International", gamelog);break;
                     case 11:addstr("County", gamelog);break;
                  }
                  addstr(" ", gamelog);
                  switch(LCSrandom(11))
                  {
                     case 0:addstr("Reporter", gamelog);break;
                     case 1:addstr("Issue", gamelog);break;
                     case 2:addstr("Take", gamelog);break;
                     case 3:addstr("Constitution", gamelog);break;
                     case 4:addstr("Times", gamelog);break;
                     case 5:addstr("Post", gamelog);break;
                     case 6:addstr("News", gamelog);break;
                     case 7:addstr("Affair", gamelog);break;
                     case 8:addstr("Statesman", gamelog);break;
                     case 9:addstr("Star", gamelog);break;
                     case 10:addstr("Inquirer", gamelog);break;
                  }
                  move(2,1);
                  addstr("got into the compound somehow!", gamelog);
                  gamelog.newline();

                  getkey();

                  int best=0;
                  for(int p=0,bestvalue=-1000;p<len(pool);p++)
                  {
                     if(!pool[p]->alive||pool[p]->align!=1||pool[p]->location!=l) continue;

                     int sum=pool[p]->get_attribute(ATTRIBUTE_INTELLIGENCE, true)
                            +pool[p]->get_attribute(ATTRIBUTE_HEART, true)
                            +pool[p]->get_skill(SKILL_PERSUASION)
                            +pool[p]->juice;

                     if(sum>bestvalue) best=p,bestvalue=sum;
                  }

                  move(4,1);
                  addstr(pool[best]->name, gamelog);
                  addstr(" decides to give an interview.", gamelog);
                  gamelog.newline();

                  getkey();

                  move(6,1);
                  addstr("The interview is wide-ranging, covering a variety of topics.", gamelog);
                  gamelog.newline();

                  getkey();

                  int segmentpower=pool[best]->attribute_roll(ATTRIBUTE_INTELLIGENCE)
                                  +pool[best]->attribute_roll(ATTRIBUTE_HEART)
                                  +pool[best]->skill_roll(SKILL_PERSUASION)
                                  +pool[best]->skill_roll(SKILL_PERSUASION)
                                  +pool[best]->skill_roll(SKILL_PERSUASION);
                  int moviealign;

                  move(8,1);
                  if(segmentpower<15)
                  {
                     addstr(repname, gamelog);
                     addstr(" canceled the interview halfway through", gamelog);
                     move(9,1);
                     addstr("and later used the material for a Broadway play called", gamelog);
                     move(10,1);
                     switch(LCSrandom(11))
                     {
                        case 0: addstr("Flaming", gamelog); break;
                        case 1: if(law[LAW_FREESPEECH]==-2) addstr("Dumb", gamelog);
                                else addstr("Retarded", gamelog); break;
                        case 2: addstr("Insane", gamelog); break;
                        case 3: addstr("Crazy", gamelog); break;
                        case 4: addstr("Loopy", gamelog); break;
                        case 5: addstr("Idiot", gamelog); break;
                        case 6: addstr("Empty-Headed", gamelog); break;
                        case 7: addstr("Nutty", gamelog); break;
                        case 8: addstr("Half-Baked", gamelog); break;
                        case 9: addstr("Pot-Smoking", gamelog); break;
                        case 10: addstr("Stoner", gamelog); break;
                     }
                     addstr(" ", gamelog);
                     switch(LCSrandom(10))
                     {
                        case 0: addstr("Liberal", gamelog); break;
                        case 1: addstr("Socialist", gamelog); break;
                        case 2: addstr("Anarchist", gamelog); break;
                        case 3: addstr("Communist", gamelog); break;
                        case 4: addstr("Marxist", gamelog); break;
                        case 5: addstr("Green", gamelog); break;
                        case 6: addstr("Elite", gamelog); break;
                        case 7: addstr("Guerrilla", gamelog); break;
                        case 8: addstr("Commando", gamelog); break;
                        case 9: addstr("Soldier", gamelog); break;
                     }
                     addstr(".", gamelog);
                     gamelog.newline();
                     moviealign = ALIGN_ARCHCONSERVATIVE;
                  }
                  else if(segmentpower<20)
                  {
                     addstr("But the interview is so boring that ", gamelog);
                     addstr(repname, gamelog);
                     addstr(" falls asleep.", gamelog);
                     gamelog.newline();
                     moviealign = ALIGN_CONSERVATIVE;
                  }
                  else if(segmentpower<25)
                  {
                     addstr("But ", gamelog);
                     addstr(pool[best]->name, gamelog);
                     addstr(" stutters nervously the whole time.", gamelog);
                     gamelog.newline();
                     moviealign = ALIGN_CONSERVATIVE;
                  }
                  else if(segmentpower<30)
                  {
                     addstr(pool[best]->name, gamelog);
                     addstr("'s verbal finesse leaves something to be desired.", gamelog);
                     gamelog.newline();
                     moviealign = ALIGN_MODERATE;
                  }
                  else if(segmentpower<45)
                  {
                     addstr(pool[best]->name, gamelog);
                     addstr(" represents the LCS well.", gamelog);
                     gamelog.newline();
                     moviealign = ALIGN_LIBERAL;
                  }
                  else if(segmentpower<60)
                  {
                     addstr("The discussion was exciting and dynamic.", gamelog);
                     move(9,1);
                     addstr("Even the Cable News and AM Radio spend days talking about it.", gamelog);
                     gamelog.newline();
                     moviealign = ALIGN_ELITELIBERAL;
                  }
                  else
                  {
                     addstr(repname);
                     addstr(" later went on to win a Pulitzer for it.", gamelog);
                     move(9,1);
                     addstr("Virtually everyone in America was moved by ", gamelog);
                     addstr(pool[best]->name, gamelog);
                     addstr("'s words.", gamelog);
                     gamelog.newline();
                     moviealign = ALIGN_ELITELIBERAL;
                  }

                  getkey();

                  //CHECK PUBLIC OPINION
                  change_public_opinion(VIEW_LIBERALCRIMESQUAD,20);
                  change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,(segmentpower-25)/2,segmentpower+50);
                  for(int v=0;v<5;v++) change_public_opinion(LCSrandom(VIEWNUM-4),(segmentpower-25)/2);
                  
                  //Check movie
                  switch (LCSrandom(2))
                  {
                     case 0: CheckMovieInspiration(10 + (segmentpower / 4), GENRE_ACTION, VIEW_LIBERALCRIMESQUADPOS, VIEW_POLICEBEHAVIOR, moviealign, INSPIRATION_SIEGE, -1, 1); break;
                     case 1: CheckMovieInspiration(10 + (segmentpower / 4), GENRE_DRAMA, VIEW_LIBERALCRIMESQUADPOS, VIEW_POLICEBEHAVIOR, moviealign, INSPIRATION_SIEGE, -1, 1); break;
                  }
               }
            }
            gamelog.newline(); // single blank line after every siege day
         } // end if(!location[l]->siege.underattack)
      } // end for(l=0;l<len(location);l++) if(location[l]->siege.siege)
   delete[] liberalcount;
   delete[] food_prep;
}



/* siege - handles giving up */
void giveup()
{
   int loc=-1;
   if(selectedsiege!=-1)loc=selectedsiege;
   if(activesquad!=NULL)loc=activesquad->squad[0]->location;
   if(loc==-1)return;

   if(location[loc]->renting>1)location[loc]->renting=RENTING_NOCONTROL;

   //IF POLICE, END SIEGE
   if(location[loc]->siege.siegetype==SIEGE_POLICE ||
      location[loc]->siege.siegetype==SIEGE_FIREMEN || location[loc]->siege.siegetype==SIEGE_SUPERHEROES)
   {
      music.play(MUSIC_SIEGE);
      int polsta=find_police_station(loc);

      //END SIEGE
      erase();
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(1,1);
      if(location[loc]->siege.siegetype==SIEGE_POLICE && location[loc]->siege.escalationstate == 0)
         addstr("The police", gamelog);
      else if(location[loc]->siege.siegetype==SIEGE_POLICE && location[loc]->siege.escalationstate >= 1)
         addstr("The soldiers", gamelog);
      else if (location[loc]->siege.siegetype==SIEGE_FIREMEN) addstr("The firemen", gamelog);
      else addstr("The superheroes", gamelog);
      addstr(" confiscate everything, including Squad weapons.", gamelog);
      gamelog.newline();
      
      int moviesetting = movie_view_by_siege_type(location[loc]->siege.siegetype, location[loc]->siege.escalationstate);

      int kcount=0,pcount=0,icount=0,p;
      char kname[100],pname[100],pcname[100];
      for(p=len(pool)-1;p>=0;p--)
      {
         if(pool[p]->location!=loc||!pool[p]->alive) continue;

         if(pool[p]->flag&CREATUREFLAG_ILLEGALALIEN) icount++;

         if(pool[p]->flag&CREATUREFLAG_MISSING&&pool[p]->align==-1)
         {
            kcount++;
            strcpy(kname,pool[p]->propername);
            if(pool[p]->type==CREATURE_RADIOPERSONALITY) offended_amradio=1;
            if(pool[p]->type==CREATURE_NEWSANCHOR) offended_cablenews=1;
            //clear interrogation data if deleted
            delete pool[p]->activity.intr();
         }
      }

      //CRIMINALIZE POOL IF FOUND WITH KIDNAP VICTIM OR ALIEN
      if(kcount) criminalizepool(LAWFLAG_KIDNAPPING,-1,loc);
      if(icount) criminalizepool(LAWFLAG_HIREILLEGAL,-1,loc);

      if(location[loc]->siege.siegetype==SIEGE_FIREMEN&&location[loc]->compound_walls&COMPOUND_PRINTINGPRESS)
         criminalizepool(LAWFLAG_SPEECH,-1,loc); // Criminalize pool for unacceptable speech

      //LOOK FOR PRISONERS (MUST BE AFTER CRIMINALIZATION ABOVE)
      for(p=len(pool)-1;p>=0;p--)
      {
         if(pool[p]->location!=loc||!pool[p]->alive) continue;

         if(iscriminal(*pool[p])&&!(pool[p]->flag&CREATUREFLAG_MISSING&&pool[p]->align==-1))
         {
            pcount++;
            strcpy(pname,pool[p]->propername);
            strcpy(pcname,pool[p]->name);
         }
      }

      if(kcount==1)
      {
         move(3,1);
         addstr(kname);
         addstr(" is rehabilitated and freed.", gamelog);
         gamelog.newline();
      }
      if(kcount>1)
      {
         move(3,1);
         addstr("The kidnap victims are rehabilitated and freed.", gamelog);
         gamelog.newline();
      }
      if(pcount==1)
      {
         move(5,1);
         addstr(pname, gamelog);
         if(strcmp(pname,pcname))
         {
            addstr(", aka ", gamelog);
            addstr(pcname, gamelog);
            addstr(",", gamelog);
         }
         move(6,1);
         addstr("is taken to the police station.", gamelog);
         gamelog.newline();
      }
      if(pcount>1)
      {
         move(5,1);
         addstr(pcount, gamelog);
         addstr(" Liberals are taken to the police station.", gamelog);
         gamelog.newline();
      }
      if(ledger.get_funds()>0)
      {
         if(ledger.get_funds()<=2000 || location[loc]->siege.siegetype==SIEGE_FIREMEN)
         {
            move(8,1);
            addstr("Fortunately, your funds remain intact.", gamelog);
            gamelog.newline();
         }
         else
         {
            move(8,1);
            int confiscated = LCSrandom(LCSrandom(ledger.get_funds()-2000)+1)+1000;
            if(ledger.get_funds()-confiscated > 50000)
               confiscated += ledger.get_funds() - 30000 - LCSrandom(20000) - confiscated;
            addstr_fl(gamelog,"Law enforcement has confiscated $%d in LCS funds.",confiscated);
            gamelog.newline();
            ledger.subtract_funds(confiscated,EXPENSE_CONFISCATED);
         }
      }
      if(location[loc]->siege.siegetype==SIEGE_FIREMEN)
      {
         if(location[loc]->compound_walls & COMPOUND_PRINTINGPRESS)
         {
            move(10,1);
            addstr("The printing press is dismantled and burned.", gamelog);
            gamelog.newline();
            location[loc]->compound_walls &= ~COMPOUND_PRINTINGPRESS;
         }
      }
      else
      {
         if(location[loc]->compound_walls)
         {
            move(10,1);
            addstr("The compound is dismantled.", gamelog);
            gamelog.newline();
            location[loc]->compound_walls=0;
         }
      }
      if(location[loc]->front_business!=-1)
      {
         move(12,1);
         addstr("Materials relating to the business front have been taken.", gamelog);
         gamelog.newline();
         location[loc]->front_business=-1;
      }

      getkey();

      if(location[loc]->siege.siegetype==SIEGE_FIREMEN)
         offended_firemen=0; // Firemen do not hold grudges

      for(p=len(pool)-1;p>=0;p--)
      {
         if(pool[p]->location!=loc) continue;

         //ALL KIDNAP VICTIMS FREED REGARDLESS OF CRIMES
         if((pool[p]->flag & CREATUREFLAG_MISSING)||
            !pool[p]->alive)
         {
            // Clear actions for anybody who was tending to this person
            for(int i=0;i<len(pool);i++)
               if(pool[i]->alive&&pool[i]->activity.type==ACTIVITY_HOSTAGETENDING&&pool[i]->activity.arg==pool[p]->id)
                  pool[i]->activity.type=ACTIVITY_NONE;

            removesquadinfo(*pool[p]);
            delete_and_remove(pool,p);
            continue;
         }

         //TAKE SQUAD EQUIPMENT
         if(pool[p]->squadid!=-1)
         {
            int sq=getsquad(pool[p]->squadid);
            if(sq!=-1)delete_and_clear(squad[sq]->loot);
         }

         pool[p]->drop_weapons_and_clips(NULL);

         if(iscriminal(*pool[p]))
         {
            removesquadinfo(*pool[p]);
            pool[p]->location=polsta;
            pool[p]->activity.type=ACTIVITY_NONE;
         }
      }

      location[loc]->siege.siege=0;
      
      //No news story, so needs movie here
      CheckMovieInspiration(icount + kcount + pcount, GENRE_DRAMA, VIEW_LIBERALCRIMESQUAD, moviesetting, ALIGN_CONSERVATIVE, INSPIRATION_SIEGE, -1, 1);
   }
   else
   {
      //OTHERWISE IT IS SUICIDE
      int killnumber=0;
      for(int p=len(pool)-1;p>=0;p--)
      {
         if(pool[p]->location!=loc) continue;

         if(pool[p]->alive&&pool[p]->align==1) stat_dead++;

         killnumber++;
         removesquadinfo(*pool[p]);
         pool[p]->die();
         if (pool[p]->type == CREATURE_TERRAVITAE_LEADER)
            newsstory.push_back(tv_leader_dies_story(pool[p], TVDEATH_SIEGE_SURRENDER + location[loc]->siege.siegetype));
         pool[p]->location=-1;
      }

      if(location[loc]->siege.siegetype==SIEGE_CCS&&location[loc]->type==SITE_INDUSTRY_WAREHOUSE)
         location[loc]->renting=RENTING_CCS; // CCS Captures warehouse

      erase();
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(1,1);
      addstr("Everyone in the ", gamelog);
      addstr(location[loc]->getname(), gamelog);
      addstr(" is slain.", gamelog);
      gamelog.newline();
      if(!endcheck(-2)) music.play(MUSIC_SIEGE); // play correct music for if we lost the game or didn't lose it

      getkey();

      newsstoryst *ns=new newsstoryst;
      ns->type=NEWSSTORY_MASSACRE;
      ns->loc=loc;
      ns->crime.push_back(location[loc]->siege.siegetype);
      ns->crime.push_back(killnumber);
      newsstory.push_back(ns);

      //MUST SET cursite TO SATISFY endcheck() CODE
      int tmp=cursite;
      cursite=loc;
      endcheck();
      cursite=tmp;

      location[loc]->siege.siege=0;
   }

   //CONFISCATE MATERIAL
   delete_and_clear(location[loc]->loot);
   for(int v=len(vehicle)-1;v>=0;v--)
      if(vehicle[v]->get_location()==loc)
         delete_and_remove(vehicle,v);

   gamelog.newline();

}



/* siege - checks how many days of food left at the site */
int fooddaysleft(int loc)
{
   int eaters=numbereating(loc);
   if(eaters==0) return -1;
   return location[loc]->compound_stores/eaters+((location[loc]->compound_stores%eaters)>eaters/2);
}



/* siege - checks how many people are eating at the site */
int numbereating(int loc)
{
   int eaters=0;
   for(int p=0;p<len(pool);p++) //Must be here, alive, Liberal, and not a sleeper, to count as an eater
      if(pool[p]->location==loc&&pool[p]->alive&&pool[p]->align==1&&!(pool[p]->flag&CREATUREFLAG_SLEEPER)) eaters++;
   return eaters;
}

// Siege -- Mass combat outside safehouse
char sally_forth_aux(int loc)
{
   int p;
   reloadparty();
   siegest siege = location[loc]->siege;
   cursite = loc;

   for(int e=0;e<ENCMAX;e++) encounter[e].exists=0;
   
   int movieodds = 20;
   for (p = 0; p < pool.size(); p++)
   {
      if(pool[p]->align==1&&pool[p]->location==cursite&&!(pool[p]->flag&CREATUREFLAG_SLEEPER))
         movieodds += 4;
   }

   switch(siege.siegetype)
   {
       case SIEGE_CIA:
       case SIEGE_HICKS:
       case SIEGE_CORPORATE:
       case SIEGE_CCS:
          case SIEGE_FIREMEN:
          case SIEGE_MURDERERS:
       default:
               break;
           case SIEGE_REVOLUTIONARYARMY:
       case SIEGE_POLICE: // Currently only police sieges should allow this
          // SWAT teams
          if(siege.escalationstate==0)
             for(int e=0;e<ENCMAX-9;e++)
                makecreature(encounter[e],CREATURE_SWAT);
          // Military
          else if(siege.escalationstate>=1)
             for(int e=0;e<ENCMAX-9;e++)
                makecreature(encounter[e],CREATURE_SOLDIER);
          // M1 Tank
          if(((siege.escalationstate>=2) || (siege.siegetype == SIEGE_REVOLUTIONARYARMY)) && !(location[loc]->compound_walls & COMPOUND_TANKTRAPS))
             makecreature(encounter[ENCMAX-9],CREATURE_TANK);
          break;
       }

   mode=GAMEMODE_CHASEFOOT;
   music.play(MUSIC_DEFENSE);
   bool ranaway = false;

   while(true)
   {
      // Count heroes
      int partysize=0,partyalive=0;
      for(p=0;p<len(pool);p++) if(pool[p]->align==1&&pool[p]->location==cursite&&!(pool[p]->flag&CREATUREFLAG_SLEEPER))
      {
         partysize++;
         if(pool[p]->alive) partyalive++;
      }

      // Count bad guys
      int encsize=0;
      for(int e=0;e<ENCMAX;e++) if(encounter[e].exists) encsize++;

      // Let's roll
      autopromote(loc);
      erase();

      set_color(COLOR_WHITE,COLOR_BLACK,0);
      move(0,0);
      addstr(location[loc]->getname());

      // Player's party
      if(partyalive==0) party_status=-1;
      printparty();

      if(partyalive>0)
      {
         // Options
         if(partysize>1)set_color(COLOR_WHITE,COLOR_BLACK,0);
         else set_color(COLOR_BLACK,COLOR_BLACK,1);
         move(9,40);
         addstr("O - Change the squad's Liberal order");
         if(partysize>0&&(party_status==-1||partysize>1))set_color(COLOR_WHITE,COLOR_BLACK,0);
         else set_color(COLOR_BLACK,COLOR_BLACK,1);
         move(10,40);
         addstr("# - Check the status of a squad Liberal");
         if(party_status!=-1)set_color(COLOR_WHITE,COLOR_BLACK,0);
         else set_color(COLOR_BLACK,COLOR_BLACK,1);
         move(11,40);
         addstr("0 - Show the squad's Liberal status");

         set_color(COLOR_WHITE,COLOR_BLACK,0);
         move(9,1);
         addstr("D - Escape");
         move(10,1);
         addstr("E - Equip");
         move(11,1);
         addstr("F - Fight!");
         move(12,1);
         addstr("H - Aim head!");
         move(12,1);
         addstr("B - Aim legs!");
         move(12,1);
         addstr("G - Surrender");
      }
      else
      {
         endcheck(-2); // play the right music in case we're dead
         set_color(COLOR_WHITE,COLOR_BLACK,0);
         move(9,1);
         addstr("C - Reflect on your Conservative judgment.");
      }

      // Enemies
      printencounter();

      // check if we fought the previous loop; if so, add a blank gamelog line
      if(foughtthisround) gamelog.newline();
      foughtthisround=0;

      int c=getkey();

      // Reflecting on your poor judgment
      if(partyalive==0&&c=='c'&&!endcheck())
      {
         CheckMovieInspiration(movieodds, movie_genre_by_location_type(location[cursite]->type), VIEW_LIBERALCRIMESQUAD, movie_view_by_siege_type(siege.siegetype, siege.escalationstate), ALIGN_ARCHCONSERVATIVE, INSPIRATION_SIEGE, -1, 1);
         mode=GAMEMODE_BASE;
         return 0;
      }

      // Providing orders
      if(partyalive>0)
      {
         // Reorder
         if(c=='o'&&partysize>1) orderparty();

         // View status
         if(c=='0') party_status=-1;

         // Character info
         if(c>='1'&&c<='6') if(activesquad->squad[c-'1']!=NULL)
         {
            if(party_status==c-'1')fullstatus(party_status);
            else party_status=c-'1';
         }

         // Surrender
         if(c=='g') giveup();

         // Run away
         if(c=='d')
         {
            if(encounter[0].exists&&encounter[0].type==CREATURE_COP)
            {
               sitestory->crime.push_back(CRIME_FOOTCHASE);
               criminalizeparty(LAWFLAG_RESIST);
            }
            evasiverun();
            enemyattack();
            creatureadvance();
            ranaway = true;
         }

         if((c=='f') || (c=='h') || (c=='b'))
         {
            youattack(c);
            enemyattack();
            creatureadvance();
         }

         if(c=='e') equip(location[loc]->loot,-1);

         // Check for victory
         partysize=0,partyalive=0;
         for(p=0;p<len(pool);p++) if(pool[p]->align==1&&pool[p]->location==cursite&&!(pool[p]->flag&CREATUREFLAG_SLEEPER))
         {
            partysize++;
            if(pool[p]->alive) partyalive++;
         }

         int baddiecount=0;
         for(int e=0;e<ENCMAX;e++) if(encounter[e].enemy()&&encounter[e].alive&&encounter[e].exists) baddiecount++;

         if(partyalive&&!baddiecount)
         {
            for(int p=0;p<len(pool);p++) for(int w=0;w<BODYPARTNUM;w++) pool[p]->wound[w]&=~WOUND_BLEEDING;
            mode=GAMEMODE_BASE;
            if(ranaway)
            {
               music.play(MUSIC_CONQUER);
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               clearmessagearea();
               move(16,1);
               addstr("You're free!", gamelog);
               gamelog.nextMessage();

               getkey();

               escapesiege(false);
               if (siege.siegetype == SIEGE_CCS) //Lost safehouse
               CheckMovieInspiration(movieodds, movie_genre_by_location_type(location[cursite]->type), VIEW_LIBERALCRIMESQUAD, movie_view_by_siege_type(siege.siegetype, siege.escalationstate), ALIGN_CONSERVATIVE, INSPIRATION_SIEGE, -1, 1);
               else
                  CheckMovieInspiration(movieodds, movie_genre_by_location_type(location[cursite]->type), VIEW_LIBERALCRIMESQUAD, movie_view_by_siege_type(siege.siegetype, siege.escalationstate), ALIGN_MODERATE, INSPIRATION_SIEGE, -1, 1);
               return 1;
            }
            else
            {
               music.play(MUSIC_CONQUER);
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               clearmessagearea();
               move(16,1);
               addstr("The siege is broken!", gamelog);
               gamelog.nextMessage();

               getkey();

               conquertext();
               escapesiege(true);
               CheckMovieInspiration(movieodds + 10, movie_genre_by_location_type(location[cursite]->type), VIEW_LIBERALCRIMESQUAD, movie_view_by_siege_type(siege.siegetype, siege.escalationstate), ALIGN_ELITELIBERAL, INSPIRATION_SIEGE, -1, 1);
               return 2;
            }
         }
      }
   }
   mode=GAMEMODE_BASE;
   return 1;
}

/* siege - prepares for exiting the siege to fight the attackers head on */
void sally_forth()
{
   //GIVE INFO SCREEN
   music.play(MUSIC_DEFENSE);
   erase();
   set_color(COLOR_RED,COLOR_BLACK,1);
   move(1,26);
   addstr("UNDER SIEGE: ESCAPE OR ENGAGE");

   set_color(COLOR_WHITE,COLOR_BLACK,0);
   move(3,16);
   addstr("You are about to exit the compound to lift the Conservative");
   move(4,11);
   addstr("siege on your safehouse.  The enemy is ready for you, and");
   move(5,11);
   addstr("you will have to defeat them all or run away to survive this");
   move(6,11);
   addstr("encounter.");
   move(8,11);
   addstr("Your Squad has filled out to six members if any were ");
   move(9,11);
   addstr("available.  If you have a larger pool of Liberals, they");
   move(10,11);
   addstr("will provide cover fire from the compound until needed.");

   int loc=-1;
   if(selectedsiege!=-1)loc=selectedsiege;
   if(activesquad!=NULL)loc=activesquad->squad[0]->location;
   if(loc==-1)return;

   set_color(COLOR_RED,COLOR_BLACK,1);
   move(23,11);
   addstr("Press any key to Confront the Conservative Aggressors");

   // Seperate logging text
   gamelog.log("Your Liberals sally forth to confront the siege.");

   getkey();

   if(location[loc]->siege.siegetype==SIEGE_CCS&&location[loc]->type==SITE_INDUSTRY_WAREHOUSE)
      location[loc]->renting=RENTING_CCS; // CCS Captures warehouse -- this will be reversed if you fight them off

   //CRIMINALIZE
   if(location[loc]->siege.siegetype==SIEGE_POLICE) criminalizepool(LAWFLAG_RESIST,-1,loc);

   //DELETE ALL SQUADS IN THIS AREA UNLESS THEY ARE THE activesquad
   for(int sq=len(squad)-1;sq>=0;sq--)
      if(squad[sq]!=activesquad&&squad[sq]->squad[0])
         if(squad[sq]->squad[0]->location==loc)
         {
            if(activesquad)
            {
               for(int p=0;p<6;p++)
               {
                  if(!squad[sq]->squad[p]) continue;
                  squad[sq]->squad[p]->squadid=-1;
               }
               delete_and_remove(squad,sq);
            }
            else activesquad=squad[sq];
         }

   // No squads at the location? Form a new one.
   if(!activesquad)
   {
      squad.push_back(new squadst);
      squad.back()->id=cursquadid++;
      strcpy(squad.back()->name,location[selectedsiege]->getname(true));
      strcat(squad.back()->name," Defense");
      int i=0;
      for(int p=0;p<len(pool);p++)
         if(pool[p]->location==selectedsiege&&pool[p]->alive&&pool[p]->align==1)
         {
            squad.back()->squad[i]=pool[p];
            pool[p]->squadid=squad.back()->id;
            if(++i>=6) break;
         }
      activesquad = squad.back();
   }

   //MAKE SURE PARTY IS ORGANIZED
   autopromote(loc);

   //START FIGHTING
   newsstoryst *ns=new newsstoryst;
   ns->type=NEWSSTORY_SQUAD_ESCAPED;
   ns->positive=1;
   ns->loc=loc;
   ns->siegetype=location[loc]->siege.siegetype;
   newsstory.push_back(ns);
   sitestory = ns;
   char result = sally_forth_aux(loc);
   if(result==2) ns->type=NEWSSTORY_SQUAD_BROKESIEGE;
   // If you fail, make sure the safehouse isn't under siege anymore by
   // forcing you to "give up".
   if(result==0)
   {
      gamelog.log("You have been defeated.");
      resolvesafehouses();
   }
   else
   {
      //If superheroes are in line with the cops (either both arch-conservative or both elite liberal), offend the superheroes
      if (abs(law[LAW_SUPERHUMANS]) == 2)
      {
         if (law[LAW_SUPERHUMANS] == law[LAW_POLICEBEHAVIOR])
         {
            if (location[loc]->siege.timeuntilsuperheroes < 0)
            {
               offended_superheroes++;
               location[loc]->siege.timeuntilsuperheroes = LCSrandom(5);
               
               move(8, 1);
               set_color(COLOR_WHITE, COLOR_BLACK, 1);
               addstr("You know that the superheroes are going to be after you now, too!", gamelog);
               getkey();
            }
         }
      }
   }
}


/* siege - prepares for entering site mode to fight the siege */
void escape_engage()
{
   music.play(MUSIC_DEFENSE);
   //GIVE INFO SCREEN
   erase();
   set_color(COLOR_RED,COLOR_BLACK,1);
   move(1,26);
   addstr("UNDER ATTACK: ESCAPE OR ENGAGE");

   set_color(COLOR_WHITE,COLOR_BLACK,0);
   move(3,16);
   addstr("You are about to engage Conservative forces in battle.");
   move(4,11);
   addstr("You will find yourself in the Liberal safehouse, and it will");
   move(5,11);
   addstr("be swarming with Conservative units.  The Liberal Crime");
   move(6,11);
   addstr("Squad will be located far from the entrance to the safehouse.");
   move(7,11);
   addstr("It is your task to bring your squad out to safety, or fight");
   move(8,11);
   addstr("off the Conservatives within the perimeter.  Either way you");
   move(9,11);
   addstr("choose, any equipment from the safehouse which isn't held by a");
   move(10,11);
   addstr("Liberal will be scattered about the compound.  Save what");
   move(11,11);
   addstr("you can.  You might notice your Squad has filled out to");
   move(12,11);
   addstr("six members if any were available.  If you have a larger pool");
   move(13,11);
   addstr("of Liberals, they will be traveling behind the Squad.");
   move(14,11);
   addstr("There is a new button, (R)eorganize, which reflects this.");
   move(15,11);
   addstr("Squad members in the back with firearms can provide cover");
   move(16,11);
   addstr("fire.  If you have at least six people total, then six must");
   move(17,11);
   addstr("be in the Squad.  If less than six, then they all must.");

   int loc=-1;
   if(selectedsiege!=-1) loc=selectedsiege;
   if(activesquad!=NULL) loc=activesquad->squad[0]->location;
   if(loc==-1) return;

   if(location[loc]->compound_walls&COMPOUND_CAMERAS)
   {
      move(18,16);
      addstr("Your security cameras let you see units on the (M)ap.");
   }
   if(location[loc]->compound_walls&COMPOUND_TRAPS)
   {
      move(19,16);
      addstr("Your traps will harass the enemy, but not the Squad.");
   }

   set_color(COLOR_RED,COLOR_BLACK,1);
   move(23,11);
   addstr("Press any key to Confront the Conservative Aggressors");

   // Seperate logging text
   gamelog.log("Your Liberals confront the Conservatives within the safehouse.");

   getkey();

   if(location[loc]->siege.siegetype==SIEGE_CCS&&location[loc]->type==SITE_INDUSTRY_WAREHOUSE)
      location[loc]->renting=RENTING_CCS; // CCS Captures warehouse -- this will be reversed if you fight them off

   //CRIMINALIZE
   if(location[loc]->siege.siegetype==SIEGE_POLICE) criminalizepool(LAWFLAG_RESIST,-1,loc);

   //DELETE ALL SQUADS IN THIS AREA UNLESS THEY ARE THE activesquad
   for(int sq=len(squad)-1;sq>=0;sq--)
      if(squad[sq]!=activesquad&&squad[sq]->squad[0])
         if(squad[sq]->squad[0]->location==loc)
         {
            if(activesquad)
            {
               for(int p=0;p<6;p++)
               {
                  if(!squad[sq]->squad[p]) continue;
                  squad[sq]->squad[p]->squadid=-1;
               }
               delete_and_remove(squad,sq);
            }
            else activesquad = squad[sq];
         }

   // No squads at the location? Form a new one.
   if(!activesquad)
   {
      squad.push_back(new squadst);
      squad.back()->id=cursquadid++;
      strcpy(squad.back()->name,location[selectedsiege]->getname(true));
      strcat(squad.back()->name," Defense");
      int i=0;
      for(int p=0;p<len(pool);p++) if(pool[p]->location==selectedsiege&&pool[p]->alive&&pool[p]->align==1)
      {
         squad.back()->squad[i]=pool[p];
         pool[p]->squadid=squad.back()->id;
         if(++i>=6) break;
      }
      activesquad = squad.back();
   }

   //MAKE SURE PARTY IS ORGANIZED
   autopromote(loc);

   //START FIGHTING
   newsstoryst *ns=new newsstoryst;
   if(location[loc]->siege.underattack) ns->type=NEWSSTORY_SQUAD_FLEDATTACK;
   else ns->type=NEWSSTORY_SQUAD_ESCAPED;
   ns->positive=1;
   ns->loc=loc;
   ns->siegetype=location[loc]->siege.siegetype;
   newsstory.push_back(ns);
   mode_site(loc);

}

/* siege - what happens when you escaped the siege */
void escapesiege(char won)
{
    addstr("Escape Siege check value ");
    addstr(won);
    getch();
    
   //TEXT IF DIDN'T WIN
   if(!won)
   {
      music.play(MUSIC_CONQUER);
      //GIVE INFO SCREEN
      erase();
      set_color(COLOR_YELLOW,COLOR_BLACK,1);
      move(1,32);
      addstr("You have escaped!", gamelog);
      gamelog.nextMessage();

      set_color(COLOR_WHITE,COLOR_BLACK,0);
      move(3,16);
      addstr("The Conservatives thought that the Liberal Crime Squad was");
      move(4,11);
      addstr("finished, but once again, Conservative Thinking has proven");
      move(5,11);
      addstr("itself to be based on Unsound Notions.");
      move(6,16);
      addstr("However, all is not well.  In your haste to escape you have");
      move(7,11);
      addstr("lost everything that you've left behind.  You'll have");
      move(8,11);
      addstr("to start from scratch in a new safe house.  Your");
      move(9,11);
      addstr("funds remain under your control, fortunately.  Your flight has");
      move(10,11);
      addstr("given you some time to regroup, but the Conservatives will");
      move(11,11);
      addstr("doubtless be preparing another assault.");

      int homes=-1;
      if(activesquad)
         if(activesquad->squad[0]!=NULL)
            homes=find_homeless_shelter(*activesquad->squad[0]);

      set_color(COLOR_YELLOW,COLOR_BLACK,1);
      move(13,11);
      addstr("Press any key to split up and lay low for a few days");

      // Seperate logging text
      gamelog.log("Your Liberals split up and lay low for a few days.");

      getkey();

      //dump retrieved loot in homeless shelter - is there anywhere better to put it?
      if(activesquad&&homes!=-1) location[homes]->getloot(activesquad->loot);

      activesquad=NULL; //active squad cannot be disbanded in removesquadinfo,
                        //but we need to disband current squad as the people are going to be 'away'.

      //GET RID OF DEAD, etc.
      if(location[cursite]->renting>1)location[cursite]->renting=RENTING_NOCONTROL;

      for(int p=len(pool)-1;p>=0;p--)
      {
         if(pool[p]->location!=cursite) continue;
         if(!pool[p]->alive)
         {
            delete_and_remove(pool,p);
            continue;
         }

         //BASE EVERYONE LEFT AT HOMELESS SHELTER
         removesquadinfo(*pool[p]);
         pool[p]->hiding=LCSrandom(3)+2;
         if(pool[p]->align==1) // not a hostage
            pool[p]->location=-1;
         else // hostages don't go into hiding, just shove em into the homeless shelter
            pool[p]->location=homes;
         pool[p]->base=homes;
      }
      delete_and_clear(location[cursite]->loot);

      for(int v=len(vehicle)-1;v>=0;v--)
         if(vehicle[v]->get_location()==cursite)
            delete_and_remove(vehicle,v);

      location[cursite]->compound_walls=0;
      location[cursite]->compound_stores=0;
      location[cursite]->front_business=-1;
      initlocation(*location[cursite]);
   }
        
   //SET UP NEW SIEGE CHARACTERISTICS, INCLUDING TIMING
   location[cursite]->siege.siege=0;
   if(won&&location[cursite]->siege.siegetype==SIEGE_POLICE)
   {
      location[cursite]->siege.timeuntillocated=LCSrandom(4)+4;
      location[cursite]->siege.escalationstate++;
      if(police_heat<4) police_heat++;
   }
}



/* siege - flavor text when you fought off the raid */
void conquertext()
{
   //GIVE INFO SCREEN
   music.play(MUSIC_CONQUER);
   erase();
   set_color(COLOR_GREEN,COLOR_BLACK,1);
   move(1,26);
   addstr("* * * * *   VICTORY   * * * * *", gamelog);
   gamelog.newline();

   if(location[cursite]->siege.siegetype==SIEGE_POLICE)
   {
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      move(3,16);
      addstr("The Conservative automatons have been driven back ÄÄ for ", gamelog);
      move(4,11);
      addstr("the time being.  While they are regrouping, you might consider ", gamelog);
      move(5,11);
      addstr("abandoning this safe house for a safer location.", gamelog);
   }
   else
   {
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      move(3,16);
      addstr("The Conservative automatons have been driven back.  ", gamelog);
      move(4,11);
      addstr("Unfortunately, you will never truly be safe from ", gamelog);
      move(5,11);
      addstr("this filth until the Liberal Agenda is realized.", gamelog);
   }
   gamelog.nextMessage();

   move(7,19);
   addstr("Press C to Continue Liberally.");
    
   while(getkey()!='c');
}



/* siege - flavor text when you crush a CCS safe house */
void conquertextccs()
{
   int baseconquer = 0;
   
   music.play(MUSIC_CONQUER);
   //GIVE INFO SCREEN
   erase();
   set_color(COLOR_GREEN,COLOR_BLACK,1);
   move(1,26);
   addstr("* * * * *   VICTORY   * * * * *", gamelog);
   gamelog.newline();

   if(ccs_kills<3)
   {
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      move(3,16);
      if(ccs_siege_kills>10)
      {
         addstr("Gunfire still ringing in their ears, the squad revels in ", gamelog);
         move(4,11);
         addstr("their victory.  ", gamelog);
      }
      else
      {
         addstr("The CCS Lieutenant lying dead at their feet, the squad ", gamelog);
         move(4,11);
         addstr("slips away.  ");
      }
      addstr("The CCS Founder wasn't here, but for now, their ", gamelog);
      move(5,11);
      addstr("power has been severely weakened.  Once the safehouse cools off, ", gamelog);
      move(6,11);
      addstr("this will make a fine base for future Liberal operations.", gamelog);
      
      baseconquer = 1;
   }
   else
   {
      move(3,16);
      if(ccs_siege_kills>10)
      {
         addstr("Gunfire still ringing in their ears, the squad revels in ", gamelog);
         move(4,11);
         addstr("their final victory.  ", gamelog);

         move(6,16);
         addstr("As your Liberals pick through the remains of the safehouse, ", gamelog);
         move(7,11);
         addstr("it is increasingly clear that this was the CCS's last safehouse.", gamelog);
      }
      else
      {
         addstr("The CCS Founder lying dead at their feet, the squad ", gamelog);
         move(4,11);
         addstr("slips away.  ", gamelog);

         move(6,16);
         addstr("With its Founder killed in the heart of their own base, ", gamelog);
         move(7,11);
         addstr("the last of the enemy's morale and confidence is shattered.", gamelog);
      }
      gamelog.newline();

      move(9,16);
      addstr("The CCS has been completely destroyed.  Now wasn't there a ", gamelog);
      move(10,16);
      addstr("revolution to attend to?", gamelog);
      gamelog.newline();

      move(12,5);
      addstr("+200 JUICE TO EVERYONE FOR ERADICATING THE CONSERVATIVE CRIME SQUAD", gamelog);

      for(int p=0;p<len(pool);p++) addjuice(*pool[p],200,1000);
      
      baseconquer = 2;
   }
   gamelog.nextMessage();

   move(15,19);
   addstr("Press C to Continue Liberally.");
    
   while(getkey()!='c');
   
   if (baseconquer == 1)
      CheckMovieInspiration(50, GENRE_ACTION, VIEW_LIBERALCRIMESQUADPOS, VIEW_CONSERVATIVECRIMESQUAD, ALIGN_ELITELIBERAL, INSPIRATION_SIEGE, -1, 1);
   else if (baseconquer == 2)
      CheckMovieInspiration(100, GENRE_SPY, VIEW_LIBERALCRIMESQUADPOS, VIEW_ELECTIONS, ALIGN_ELITELIBERAL, INSPIRATION_SIEGE, -1, 1);
}


/* siege - flavor text for when you vanquish a supervillain */
void conquertextsupervillain(int index)
{
   int villainsremaining = -1;
   int baseconquer = 0;
   
   music.play(MUSIC_CONQUER);
   //GIVE INFO SCREEN
   erase();
   set_color(COLOR_GREEN,COLOR_BLACK,1);
   move(1,26);
   addstr("* * * * *   VICTORY   * * * * *", gamelog);
   gamelog.newline();
   
   set_color(COLOR_WHITE,COLOR_BLACK,0);
   move(3,16);
   addstr("The dreaded ", gamelog);
   addstr(uniqueCreatures.Supervillain(index).name);
   addstr(" lying dead at their feet, the squad ");
   move(4,11);
   addstr("slips away. ");
   
   villainsremaining = uniqueCreatures.Foil_Evil_Plan(index);
   
   if (villainsremaining < 0)
   {
      addstr("No new secrets toward defeating the NEC");
      move(5, 11);
      addstr("were found, but for now, their evil plans would no");
      move(6, 11);
      addstr("longer threaten American lives or freedom.");
   }
   else if (villainsremaining > 0)
   {
      addstr("In searching through the wreckage of the ");
      move(5, 11);
      addstr("defeated villain's lair, the squad finds an invaluable");
      move(6, 11);
      addstr("piece of the evidence pointing to the source of the NEC's evil.");
      move(7, 11);
      if (villainsremaining == 1)
         addstr("Only one more such piece of evidence would be needed");
      else
         addstr("Only two more such pieces of evidence would be needed");
      move(8, 11);
      addstr("before a strike could defeat the NEC forever.");
      baseconquer = 1;
   }
   else
   {
      addstr("In putting the pieces together, the squad realizes");
      move(5, 11);
      addstr("that the NEC itself exists as an extension of new species");
      move(6, 11);
      addstr("created in a lab to alter human beings to supplant");
      move(7, 11);
      addstr("Earth's natural biodiversity.");
      move(8, 11);
      addstr("A single strike at this lab would allow humans to return to their");
      move(9, 11);
      addstr("natural - and liberal - state, forever ending the threats not only");
      move(10, 11);
      addstr("of the NEC but of Conservatism and Stalinism as well!");
      move(12, 11);
      addstr("It will be dangerous - but we have a world to save!");
      baseconquer = 2;
   }
   
   move(15,19);
   addstr("Press C to Continue Liberally.");
    
   while(getkey()!='c');
   
   if (baseconquer == 0)
      CheckMovieInspiration(25, GENRE_SUPERHERO, VIEW_LIBERALCRIMESQUADPOS, VIEW_SUPERHUMANS, ALIGN_ELITELIBERAL, INSPIRATION_SUPERVILLAINDEFEAT, -1, 1);
   else if (baseconquer == 1)
      CheckMovieInspiration(50, GENRE_SUPERHERO, VIEW_TERRAVITAE, VIEW_SUPERHUMANS, ALIGN_ELITELIBERAL, INSPIRATION_SUPERVILLAINDEFEAT, -1, 1);
   else if (baseconquer == 2)
      CheckMovieInspiration(100, GENRE_SUPERHERO, VIEW_TERRAVITAE, VIEW_BIODIVERSITY, ALIGN_ELITELIBERAL, INSPIRATION_SUPERVILLAINDEFEAT, -1, 1);
      
}


/* siege - "you are wanted for _______ and other crimes..." */
void statebrokenlaws(int loc)
{
   music.play(MUSIC_SIEGE);
   short breakercount[LAWFLAGNUM]={0};
   int typenum=0,criminalcount=0,kidnapped=0;
   char kname[100];

   for(int p=0;p<len(pool);p++)
   {
      if(!pool[p]->alive||pool[p]->location!=loc) continue;

      if(pool[p]->flag&CREATUREFLAG_KIDNAPPED)
      {
         strcpy(kname,pool[p]->propername);
         kidnapped++;
      }

      if(iscriminal(*pool[p])) criminalcount++;

      for(int i=0;i<LAWFLAGNUM;i++) if(pool[p]->crimes_suspected[i]) breakercount[i]++;
   }
   for(int i=0;i<LAWFLAGNUM;i++) if(breakercount[i]) typenum++;

   erase();

   set_color(COLOR_WHITE,COLOR_BLACK,1);
   move(1,1);
   if(location[loc]->siege.underattack) addstr("You hear shouts:", gamelog);
   else addstr("You hear a blaring voice on a loudspeaker:", gamelog);
   gamelog.newline();

   move(3,1);
   if(location[loc]->siege.escalationstate>=2&&publicmood(-1)<20)
      addstr("In the name of God, your campaign of terror ends here!", gamelog);
   else addstr("Surrender yourselves!", gamelog);
   gamelog.newline();

   move(4,1);

   //KIDNAP VICTIM
   if(kidnapped)
   {
      addstr("Release ", gamelog);
      addstr(kname, gamelog);
      if(kidnapped>1) addstr(" and the others", gamelog);
      addstr(" unharmed!", gamelog);
   }
   //TREASON
   else if(breakercount[LAWFLAG_TREASON])
      addstr("You are wanted for treason", gamelog);
   //TERRORISM
   else if(breakercount[LAWFLAG_TERRORISM])
      addstr("You are wanted for terrorism", gamelog);
   //MURDERER
   else if(breakercount[LAWFLAG_MURDER])
      addstr("You are wanted for first degree murder", gamelog);
   //KIDNAPPER
   else if(breakercount[LAWFLAG_KIDNAPPING])
      addstr("You are wanted for kidnapping", gamelog);
   //BANK ROBBER
   else if(breakercount[LAWFLAG_BANKROBBERY])
      addstr("You are wanted for bank robbery", gamelog);
   //ARSONIST
   else if(breakercount[LAWFLAG_ARSON])
      addstr("You are wanted for arson", gamelog);
   //BURN FLAG
   else if(breakercount[LAWFLAG_BURNFLAG])
   {
      if(law[LAW_FLAGBURNING]==-2)addstr("You are wanted for Flag Murder", gamelog);
      else if(law[LAW_FLAGBURNING]==-1)addstr("You are wanted for felony flag burning", gamelog);
      else addstr("You are wanted for flag burning", gamelog);
   }
   //SPEECH
   else if(breakercount[LAWFLAG_SPEECH])
      addstr("You are wanted for sedition", gamelog);
   //BROWNIES
   else if(breakercount[LAWFLAG_BROWNIES])
      addstr("You are wanted for sale and distribution of a controlled substance", gamelog);
   //ESCAPED
   else if(breakercount[LAWFLAG_ESCAPED])
      addstr("You are wanted for escaping prison", gamelog);
   //HELP ESCAPED
   else if(breakercount[LAWFLAG_HELPESCAPE])
      addstr("You are wanted for aiding a prison escape", gamelog);
   //JURY
   else if(breakercount[LAWFLAG_JURY])
      addstr("You are wanted for jury tampering", gamelog);
   //RACKETEERING
   else if(breakercount[LAWFLAG_RACKETEERING])
      addstr("You are wanted for racketeering", gamelog);
   //EXTORTION
   else if(breakercount[LAWFLAG_EXTORTION])
      addstr("You are wanted for extortion", gamelog);
   //ASSAULT
   else if(breakercount[LAWFLAG_ARMEDASSAULT])
      addstr("You are wanted for assault with a deadly weapon", gamelog);
   //ASSAULT
   else if(breakercount[LAWFLAG_ASSAULT])
      addstr("You are wanted for misdemeanor assault", gamelog);
   //CAR THEFT
   else if(breakercount[LAWFLAG_CARTHEFT])
      addstr("You are wanted for grand theft auto", gamelog);
   //CC FRAUD
   else if(breakercount[LAWFLAG_CCFRAUD])
      addstr("You are wanted for credit card fraud", gamelog);
   //THIEF
   else if(breakercount[LAWFLAG_THEFT])
      addstr("You are wanted for petty larceny", gamelog);
   //PROSTITUTION
   else if(breakercount[LAWFLAG_PROSTITUTION])
      addstr("You are wanted for prostitution", gamelog);
   //HIRE ILLEGAL
   else if(breakercount[LAWFLAG_HIREILLEGAL])
      addstr((law[LAW_IMMIGRATION]<1?"You are wanted for hiring an illegal alien":"You are wanted for hiring an undocumented worker"), gamelog);
   //GUN USE
   /*else if(breakercount[LAWFLAG_GUNUSE])
      addstr("You are wanted for firing an illegal weapon", gamelog);
   //GUN CARRY
   else if(breakercount[LAWFLAG_GUNCARRY])
      addstr("You are wanted for possession of an illegal weapon", gamelog);*/
   //COMMERCE
   else if(breakercount[LAWFLAG_COMMERCE])
      addstr("You are wanted for interference with interstate commerce", gamelog);
   //INFORMATION
   else if(breakercount[LAWFLAG_INFORMATION])
      addstr("You are wanted for unlawful access of an information system", gamelog);
   //UNLAWFUL BURIAL
   else if(breakercount[LAWFLAG_BURIAL])
      addstr("You are wanted for unlawful burial", gamelog);
   //BREAKING
   else if(breakercount[LAWFLAG_BREAKING])
      addstr("You are wanted for breaking and entering", gamelog);
   //VANDALISM
   else if(breakercount[LAWFLAG_VANDALISM])
      addstr("You are wanted for vandalism", gamelog);
   //RESIST
   else if(breakercount[LAWFLAG_RESIST])
      addstr("You are wanted for resisting arrest", gamelog);
   //DISTURBANCE
   else if(breakercount[LAWFLAG_DISTURBANCE])
      addstr("You are wanted for disturbing the peace", gamelog);
   //PUBLIC NUDITY
   else if(breakercount[LAWFLAG_PUBLICNUDITY])
      addstr("You are wanted for indecent exposure", gamelog);
   //ATHLETICS
   else if(breakercount[LAWFLAG_ATHLETICS])
      addstr("You are wanted for sexually suggestive athletic behavior", gamelog);
   //LOITERING
   else if(breakercount[LAWFLAG_LOITERING])
      addstr("You are wanted for loitering", gamelog);
   //THEY WERE LOOKING FOR SOMEONE ELSE
   else addstr("You are wanted for harboring a fugitive from justice", gamelog);

   if(!kidnapped)
   {
      if(typenum>1) addstr(" and other crimes", gamelog);
      addstr(".", gamelog);
   }
   gamelog.nextMessage();

   getkey();
}


void statebrokenlaws(Creature & cr)
{
   bool kidnapped=(cr.flag&CREATUREFLAG_KIDNAPPED),criminal=false,breakercount[LAWFLAGNUM];

   for(int i=0;i<LAWFLAGNUM;i++)
      if(cr.crimes_suspected[i]) breakercount[i]=true,criminal=true;
      else breakercount[i]=false;

   if(!criminal&&!kidnapped) return;

   set_color(COLOR_YELLOW,COLOR_BLACK,1);
   addstr("WANTED FOR ");

   //KIDNAP VICTIM
   if(kidnapped)
      addstr("REHABILITATION");
   //SEXUAL TREASON (Terra Vitae addition)
   else if(breakercount[LAWFLAG_SEXUALTREASON])
      addstr("SEXUAL TREASON");
   //TREASON
   else if(breakercount[LAWFLAG_TREASON])
      addstr("TREASON");
   //SUPERHUMAN TREASON (Terra Vitae addition)
   else if(breakercount[LAWFLAG_SUPERHUMAN])
      addstr("SUPERHUMAN TREASON");
   //TERRORISM
   else if(breakercount[LAWFLAG_TERRORISM])
      addstr("TERRORISM");
   //MURDERER
   else if(breakercount[LAWFLAG_MURDER])
      addstr("MURDER");
   //KIDNAPPER
   else if(breakercount[LAWFLAG_KIDNAPPING])
      addstr("KIDNAPPING");
   //BANK ROBBER
   else if(breakercount[LAWFLAG_BANKROBBERY])
      addstr("BANK ROBBERY");
   //ARSONIST
   else if(breakercount[LAWFLAG_BANKROBBERY])
      addstr("ARSON");
   //WITCHCRAFT (Terra Vitae addition)
   else if(breakercount[LAWFLAG_MAGIC])
      addstr("WITCHCRAFT");
   //BURN FLAG
   else if(breakercount[LAWFLAG_BURNFLAG])
      addstr(law[LAW_FLAGBURNING]==-2?"FLAG MURDER":"FLAG BURNING");
   //SPEECH
   else if(breakercount[LAWFLAG_SPEECH])
      addstr("HARMFUL SPEECH");
   //BROWNIES
   else if(breakercount[LAWFLAG_BROWNIES])
      addstr("DRUG DEALING");
   //ESCAPED
   else if(breakercount[LAWFLAG_ESCAPED])
      addstr("ESCAPING PRISON");
   //HELP ESCAPED
   else if(breakercount[LAWFLAG_HELPESCAPE])
      addstr("RELEASING PRISONERS");
   //JURY
   else if(breakercount[LAWFLAG_JURY])
      addstr("JURY TAMPERING");
   //RACKETEERING
   else if(breakercount[LAWFLAG_RACKETEERING])
      addstr("RACKETEERING");
   //EXTORTION
   else if(breakercount[LAWFLAG_EXTORTION])
      addstr("EXTORTION");
   //ASSAULT
   else if(breakercount[LAWFLAG_ARMEDASSAULT])
      addstr("ARMED ASSAULT");
   //ASSAULT
   else if(breakercount[LAWFLAG_ASSAULT])
      addstr("ASSAULT");
   //CAR THEFT
   else if(breakercount[LAWFLAG_CARTHEFT])
      addstr("GRAND THEFT AUTO");
   //CC FRAUD
   else if(breakercount[LAWFLAG_CCFRAUD])
      addstr("CREDIT CARD FRAUD");
   //THIEF
   else if(breakercount[LAWFLAG_THEFT])
      addstr("THEFT");
   //PROSTITUTION
   else if(breakercount[LAWFLAG_PROSTITUTION])
      addstr("PROSTITUTION");
   //ADULTERY (Terra Vitae addition)
   else if(breakercount[LAWFLAG_ADULTERY])
      addstr("ADULTERY");
   //HOMOSEXUALITY (Terra Vitae addition)
   else if(breakercount[LAWFLAG_HOMOSEXUALITY])
      addstr("HOMOSEXUALITY");
   //HIRE ILLEGAL
   else if(breakercount[LAWFLAG_HIREILLEGAL])
      addstr(law[LAW_IMMIGRATION]<1?"HIRING ILLEGAL ALIENS":"HIRING UNDOCUMENTED WORKERS");
   //GUN USE
   /*else if(breakercount[LAWFLAG_GUNUSE])
      addstr("FIRING ILLEGAL WEAPONS");
   //GUN CARRY
   else if(breakercount[LAWFLAG_GUNCARRY])
      addstr("CARRYING ILLEGAL WEAPONS");*/
   //COMMERCE
   else if(breakercount[LAWFLAG_COMMERCE])
      addstr("ELECTRONIC SABOTAGE");
   //INFORMATION
   else if(breakercount[LAWFLAG_INFORMATION])
      addstr("HACKING");
   //UNLAWFUL BURIAL
   else if(breakercount[LAWFLAG_BURIAL])
      addstr("UNLAWFUL BURIAL");
   //BREAKING
   else if(breakercount[LAWFLAG_BREAKING])
      addstr("BREAKING AND ENTERING");
   //VANDALISM
   else if(breakercount[LAWFLAG_VANDALISM])
      addstr("VANDALISM");
   //RESIST
   else if(breakercount[LAWFLAG_RESIST])
      addstr("RESISTING ARREST");
   //DISTURBANCE
   else if(breakercount[LAWFLAG_DISTURBANCE])
      addstr("DISTURBING THE PEACE");
   //PUBLIC NUDITY
   else if(breakercount[LAWFLAG_PUBLICNUDITY])
      addstr("PUBLIC NUDITY");
   //PUBLIC NUDITY
   else if(breakercount[LAWFLAG_ATHLETICS])
      addstr("ATHLETIC IDECENCY");
   //LOITERING
   else if(breakercount[LAWFLAG_LOITERING])
      addstr("LOITERING");
}

/* - checks to see if Terra Vitae is besieged by conservatives independent of the LCS */
void tvsiegecheck(char canseethings)
{
   int policeattack = 0; //0 = no police attack, 1 = probable target office, 2 = probable target house
   int logthewilderness = 0, corporatecorruption = 0;
   int ciashutdowns = 0, mafiashutdowns = 0;
   int target, i;
   
   if (terra_vitae_health == 0)
      return; //Can't attack Terra Vitae if already not there!
   
   
   //FIRST THE COPS
    if (!LCSrandom(360) && (law[LAW_BIODIVERSITY] == -2)) //Protecting biodiversity is illegal
      policeattack = 1;
   else if (!LCSrandom(360) && (law[LAW_RELIGION] == -2)) //Non-Biblical beliefs are illegal
      policeattack = 2;
   else if (!LCSrandom(360) && (law[LAW_AMERINDIANS] == -2) && (law[LAW_DEATHPENALTY] == -2)) //Persons of Injun extraction (which includes the TV founder) are subject to genocide
      policeattack = 2;
   else if (!LCSrandom(360) && (law[LAW_FREESPEECH] == -2)) //Terra Vitae publications are illegal
      policeattack = 1;
   if (policeattack)
   {
      //Do not warn the player yet; police sleepers warn players the day before the attack.
      if ((policeattack == 1) && !LCSrandom(4))
         target = SITE_BUSINESS_TERRAVITAE;
      else if (policeattack == 1)
         target = SITE_RESIDENTIAL_TERRAVITAE;
      else if (!LCSrandom(4))
         target = SITE_RESIDENTIAL_TERRAVITAE;
      else
         target = SITE_BUSINESS_TERRAVITAE;
      
      target = find_global_site(target);
      
      if ((location[target]->siege.siege == 0) && (location[target]->siege.timeuntillocated < 0))
         location[target]->siege.timeuntillocated = 2 + LCSrandom(6);
   }
   
   
   //CORPORATIONS
   //Corporations will first check to see if they hit the wilderness. If they don't, then they may hit Terra Vitae if TV has offended them.
   logthewilderness = max(0, 1 - law[LAW_BIODIVERSITY]); //If biodiversity laws are not at least liberal, then it is legal to harvest the wilderness.
   corporatecorruption = max(0, 1 - law[LAW_CORPORATE]); //Corporations may try to log the wilderness legal or not if they're corrupt
   logthewilderness = logthewilderness + corporatecorruption + (logthewilderness * corporatecorruption);
   if (LCSrandom(300) < logthewilderness)
   {
      if (LCSrandom(10 + corps_versus_tv) < corps_versus_tv) //Corps are so fed up with Terra Vitae defending the wilderness that they'll go for them instead.
      {
         if (LCSrandom(20 + corps_versus_tv) < corps_versus_tv) //Corps are REALLY fed up, and are going for Terra Vitae leader's house!
            target = find_global_site(SITE_RESIDENTIAL_TERRAVITAE);
         else
            target = find_global_site(SITE_BUSINESS_TERRAVITAE);
      }
      else
         target = find_global_site(SITE_OUTDOOR_WILDERNESS);
      
      if ((location[target]->siege.siege == 0) && (location[target]->siege.timeuntilcorps < 0))
      {
         location[target]->siege.timeuntilcorps = LCSrandom(3)+1;
         
         int ceosleepercount=0;
         for(int pl=0;pl<len(pool);pl++)
         {
            if(pool[pl]->flag & CREATUREFLAG_SLEEPER&&
               pool[pl]->type==CREATURE_CORPORATE_CEO)
            {
               ceosleepercount=1;
            }
         }
         if(ceosleepercount||(!LCSrandom(5) && (location[target]->type != SITE_OUTDOOR_WILDERNESS))) //No word in the underground for routine wilderness exploitation
         {
            erase();
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            move(8,1);
            addstr("You have received ", gamelog);
            if(ceosleepercount)addstr("your sleeper CEO's warning", gamelog);
            else addstr("an anonymous tip", gamelog);
            addstr(" that the Corporations ", gamelog);
            move(9,1);
            if (location[target]->type != SITE_OUTDOOR_WILDERNESS)
            {
               addstr("are hiring mercenaries to attack ", gamelog);
               if(ceosleepercount)addstr(location[target]->getname(), gamelog);
               else addstr("Terra Vitae", gamelog);
               addstr(".", gamelog);
               gamelog.nextMessage();
               
               getkey();
            }
         }
         
         if (location[target]->type != SITE_OUTDOOR_WILDERNESS)
            corps_versus_tv--;
      }
   }
   
   
   //CIA AND MAFIA
   //CIA less likely to attack if shut down
   for (i = 0; i < location.size(); i++)
   {
      if ((location[i]->type == SITE_GOVERNMENT_INTELLIGENCEHQ) && (location[i]->closed))
         ciashutdowns++;
   }
   //CIA sees Terra Vitae as an enemy to the future ideology of the U.S.
    if (LCSrandom(300) < (3 - (law[LAW_PRIVACY] + (ciashutdowns * 2))))
   {
      if (LCSrandom(6) < (3 + law[LAW_PRIVACY]))
         target = find_global_site(SITE_BUSINESS_TERRAVITAE);
      else
         target = find_global_site(SITE_RESIDENTIAL_TERRAVITAE);
      
      location[target]->siege.timeuntilcia=LCSrandom(3)+1;
      int agentsleepercount=0;
      for(int pl=0;pl<len(pool);pl++)
      {
         if(pool[pl]->flag & CREATUREFLAG_SLEEPER&&
            pool[pl]->type==CREATURE_AGENT)
         {
            //if(pool[pl]->infiltration*100>LCSrandom(100))
            {
               agentsleepercount=1;
               break;
            }
         }
      }
      if(agentsleepercount)
      {
         erase();
         set_color(COLOR_WHITE,COLOR_BLACK,1);
         move(8,1);
         addstr("A sleeper agent has reported that the CIA is planning ", gamelog);
         move(9,1);
         addstr("to launch an attack on ", gamelog);
         addstr(location[target]->getname(), gamelog);
         addstr(".", gamelog);
         gamelog.nextMessage();
         
         getkey();
      }
   }
   //If the CIA can't hit Terra Vitae for some reason, they may send the Mafia or the gangbangers instead.
   else
   {
      for (i = 0; i < location.size(); i++)
      {
         if ((location[i]->type == SITE_RESIDENTIAL_MAFIA) && (location[i]->closed))
            mafiashutdowns++;
      }
      if (LCSrandom(300) < (3 - (law[LAW_ELECTIONS] + (2 * mafiashutdowns))))
      {
         //The Mafia will handle this themselves if they think they're strong
         if (LCSrandom(6) < (3 - law[LAW_ELECTIONS]))
         {
            if (LCSrandom(6) < (5 - law[LAW_PRIVACY])) //If the CIA can find the TV leader's house
               target = find_global_site(SITE_RESIDENTIAL_TERRAVITAE);
            else
               target = find_global_site(SITE_BUSINESS_TERRAVITAE);
            
            
            location[target]->siege.timeuntilmafia=LCSrandom(3)+1;
            int mafiasleepercount=0;
            for(int pl=0;pl<len(pool);pl++)
            {
               if(pool[pl]->flag & CREATUREFLAG_SLEEPER&&
                  ((pool[pl]->type==CREATURE_MAFIA_HITMAN) || (pool[pl]->type==CREATURE_MAFIA_LADY) || (pool[pl]->type==CREATURE_MAFIA_DON) || (pool[pl]->type==CREATURE_MAFIA_YOYIMBO)))
               {
                  mafiasleepercount=1;
               }
            }
            if(mafiasleepercount||!LCSrandom(5))
            {
               erase();
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               addstr("You have received ", gamelog);
               if(mafiasleepercount)addstr("your Mobster's warning", gamelog);
               else addstr("an anonymous tip", gamelog);
               addstr(" that the Mafia ", gamelog);
               move(9,1);
               addstr("is planning to attack ", gamelog);
               addstr(location[target]->getname(), gamelog);
               addstr(".", gamelog);
               gamelog.nextMessage();
               
               getkey();
            }
         }
         else //Or else will send the gangs
         {
            target = find_global_site(SITE_BUSINESS_TERRAVITAE); //Gangs can't reach the house as it's out of town
            
            location[target]->siege.timeuntilgangs=LCSrandom(3)+1;
            int gangsleepercount=0;
            for(int pl=0;pl<len(pool);pl++)
            {
               if(pool[pl]->flag & CREATUREFLAG_SLEEPER&&
                  ((pool[pl]->type==CREATURE_PROSTITUTE) || (pool[pl]->type==CREATURE_GANGMEMBER) || (pool[pl]->type==CREATURE_MAFIA_DON)))
               {
                  gangsleepercount=1;
               }
            }
            if(gangsleepercount||!LCSrandom(5))
            {
               erase();
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               addstr("You have received ", gamelog);
               if(gangsleepercount)addstr("your Gangster's warning", gamelog);
               else addstr("an anonymous tip", gamelog);
               addstr(" that the Mafia ", gamelog);
               move(9,1);
               addstr("is sending drug gangs to attack ", gamelog);
               addstr(location[target]->getname(), gamelog);
               addstr(".", gamelog);
               gamelog.nextMessage();
               
               getkey();
            }
         }
      }
   }
   
   
   //CONSERVATIVE CRIME SQUAD
   if ((LCSrandom(150) < endgamestate) && (endgamestate != ENDGAME_CCS_DEFEATED) && (endgamestate >= ENDGAME_CCS_APPEARANCE))
   {
      //CCS is equally likely to attack the TV House, Office, or Wilderness, just for Conservative giggles.
      if (!LCSrandom(3))
         target = find_global_site(SITE_RESIDENTIAL_TERRAVITAE);
      else if (LCSrandom(2))
         target = find_global_site(SITE_BUSINESS_TERRAVITAE);
      else
         target = find_global_site(SITE_OUTDOOR_WILDERNESS);
      
      location[target]->siege.timeuntilccs=LCSrandom(3)+1;
      // CCS sleepers may give a warning before raids
      int ccssleepercount=0;
      for(int pl=0;pl<len(pool);pl++)
      {
         if(pool[pl]->flag & CREATUREFLAG_SLEEPER&&
            (pool[pl]->type==CREATURE_CCS_VIGILANTE || pool[pl]->type==CREATURE_CCS_ARCHCONSERVATIVE ||
             pool[pl]->type==CREATURE_CCS_MOLOTOV || pool[pl]->type==CREATURE_CCS_SNIPER))
         {
            ccssleepercount=1;
            break;
         }
      }
      if(ccssleepercount>0)
      {
         erase();
         set_color(COLOR_WHITE,COLOR_BLACK,1);
         move(8,1);
         addstr("You have received a sleeper warning that the CCS ", gamelog);
         move(9,1);
         addstr(" is gearing up to attack ", gamelog);
         addstr(location[target]->name, gamelog);
         addstr(".", gamelog);
         gamelog.nextMessage();
         
         getkey();
      }
   }
   
   
   //THE CHURCH
   if (!LCSrandom(200) && (LCSrandom(20) < attitude[VIEW_RELIGION]))
   {
      if (LCSrandom(15) < (3 - law[LAW_PRIVACY])) //Is this information available?
         target = find_global_site(SITE_RESIDENTIAL_TERRAVITAE);
      else
         target = find_global_site(SITE_BUSINESS_TERRAVITAE);
      
      
      int lcspresent = 0;
      for (int pl = 0; pl < pool.size(); pl++)
      {
         if (pool[pl]->location == target)
         {
            lcspresent = 1;
            break;
         }
      }
      
      if (lcspresent)
      {
         music.play(MUSIC_SIEGE);
         erase();
         set_color(COLOR_WHITE,COLOR_BLACK,1);
         
         move(8,1);
         addstr("Masses dissatisfied with Terra Vitae's lack of respect for", gamelog);
         move(9,1);
         addstr("Christian faith are storming the ", gamelog);
         addstr(location[target]->getname(), gamelog);
         addstr("!", gamelog);
         gamelog.nextMessage();
         
         getkey();
      }
      
      location[target]->siege.siege=1;
      location[target]->siege.siegetype=SIEGE_CHURCH;
      location[target]->siege.underattack=1;
      location[target]->siege.lights_off=0;
      location[target]->siege.cameras_off=0;
   }
   
   
   //Firemen
   if (!LCSrandom(60) && (law[LAW_FREESPEECH] == -2))
   {
      target = find_global_site(SITE_BUSINESS_TERRAVITAE);
      location[target]->siege.timeuntilfiremen=LCSrandom(3)+1;
      
      int firemensleepercount=0;
      for(int pl=0;pl<len(pool);pl++)
         if(pool[pl]->flag & CREATUREFLAG_SLEEPER &&
            pool[pl]->type==CREATURE_FIREFIGHTER &&
            location[pool[pl]->location]->city==location[target]->city)
            firemensleepercount++;
      if(LCSrandom(firemensleepercount+1)>0||!LCSrandom(10))
      {
         erase();
         set_color(COLOR_WHITE,COLOR_BLACK,1);
         move(8,1);
         if(firemensleepercount) addstr("A sleeper Fireman has informed you that ", gamelog);
         else addstr("Word in the underground is that ", gamelog);
         move(9,1);
         addstr("the Firemen are planning to burn ", gamelog);
         addstr(location[target]->name, gamelog);
         addstr(".", gamelog);
         gamelog.nextMessage();
         
         getkey();
      }
   }
   
   //Supervillains are handled by regular LCS base code.
}

/* siege - checks to see if you have religious infidels at the base that need to be burned at the stake */
bool location_check_for_witchcraft(int loc)
{
   int i, witches;
   
   if (attitude[VIEW_RELIGION] >= 20)
   {
      //The religious masses are not fervent enough to persecute heretics.
      return false;
   }
   else
   {
      for (i = 0, witches = 0; i < pool.size(); i++)
      {
         if (pool[i]->location == loc)
         {
            if (!(pool[i]->flag & CREATUREFLAG_SLEEPER))
               witches += pool[i]->get_skill(SKILL_MAGIC);
         }
      }
      
      if (location[loc]->type == SITE_BUSINESS_TERRAVITAE)
         witches += 10;
      
      if (location[loc]->heat > location[loc]->heat_protection) //Found you!
      {
         if (LCSrandom(500) < witches) //And we pay attention to you magic-using liberal scum! Mwa ha ha!
         {
            offended_church++;
            churchattacktarget = loc;
            return true;
         }
      }
   }
   
   //If we've gotten here, we didn't get found.
   return false;
}


/* siege - checks to see if you super-powered criminals at the base */
bool location_check_for_supercriminals(int loc)
{
   int i, supercrooks;
   
   if (abs(law[LAW_SUPERHUMANS]) < 2)
      return false; //No superheroes to hunt you down
   else
   {
      for (i = 0, supercrooks = 0; i < pool.size(); i++)
      {
         if (pool[i]->location == loc)
         {
            if (!(pool[i]->flag & CREATUREFLAG_SLEEPER))
            {
               if (pool[i]->heat)
               {
                   //You're criminal, but are you super?
                  if (pool[i]->type == CREATURE_SUPERHERO)
                     supercrooks++;
                  else if (pool[i]->type == CREATURE_SUPERCRIMINAL)
                     supercrooks++;
                  else if (pool[i]->type == CREATURE_SUPERMINION)
                     supercrooks++;
                  else if (pool[i]->type == CREATURE_SUPERVILLAIN)
                     supercrooks++;
                  else if (pool[i]->type == CREATURE_POWERSOLDIER)
                     supercrooks++;
                  else if (pool[i]->type == CREATURE_MUTANT)
                     supercrooks++;
                  else if (pool[i]->get_skill(SKILL_POWERS))
                     supercrooks++;
               }
            }
         }
      }
      
      
      if (location[loc]->heat > location[loc]->heat_protection) //Found you!
      {
         if (LCSrandom(200) < supercrooks) //And you're super enough to warrant attention!
         {
            offended_superheroes++;
            return true;
         }
      }
   }
   
   //If we've gotten here, we didn't get found.
   return false;
}

/* siege - checks to see if Terra Vitae defends against an attack on the wilderness */
bool resolve_wilderness_attack(int attacktype, int escalation)
{
   //OH NOES - SOMEONE IS ATTACKING THE WILDERNESS!!
   switch (attacktype)
   {
         //These factions are a genuine threat to the wilderness.
      case SIEGE_CORPORATE:
      case SIEGE_CCS:
      case SIEGE_SUPERVILLAIN:
         break;
      default:
         return false; //The rest don't care (or are actively there to protect it, in the case of Terra Vitae)
   }
   
   //How desperate is the situation (for both Terra Vitae and the wilderness?)
   if (terra_vitae_health >= (wilderness_health * 20 / WILDERNESS_HEALTH_MAXIMUM))
      //Terra Vitae will not allow the wilderness to be destroyed, but may decide that discretion is the better part of valor if the wilderness is still healthy enough to take care of itself.
   {
      if (resolve_siege_terra_vitae(SITE_OUTDOOR_WILDERNESS, attacktype, escalation))
         return true; //Terra Vitae has defended the wilderness from Conservative assault!
   }
   
   
   
   erase();
   set_color(COLOR_WHITE,COLOR_BLACK,1);
   move(7,1);
   if (attacktype == SIEGE_CORPORATE)
      addstr("Evil Corporations have ravaged the land!", gamelog);
   else if (attacktype == SIEGE_CCS)
   {
      addstr("The Conservative Crime Squad has cravenly struck at defenseless wildlife!", gamelog);
      ccs_strikes_plot_story(SITE_OUTDOOR_WILDERNESS, location[find_global_site(SITE_OUTDOOR_WILDERNESS)]->city, 1, 0);
   }
   else if (attacktype == SIEGE_SUPERVILLAIN)
      addstr("A nefarious supervillain is destroying nature's beauty for some terrible plan - or, perhaps, just for the fun of it!", gamelog);
   else
      addstr("A swarm of software bugs is eating all of the vegetation!", gamelog);
   
   wilderness_health -= 1 + LCSrandom(4);
   
   move(10,1);
   if (wilderness_health <= 0)
   {
      set_color(COLOR_RED,COLOR_BLACK,1);
      addstr("Nothing of nature or humanity remains in this world to be saved.", gamelog);
      gamelog.nextMessage();
      music.play(MUSIC_DEFEAT); // we were defeated, so play the right music
      getkey();
      savehighscore(END_EXTINCTION);
      reset();
      viewhighscores();
      end_game();
      exit(1); //We shouldn't be able to get here.
   }
   else if (wilderness_health <= (WILDERNESS_HEALTH_MAXIMUM / 4))
   {
      set_color(COLOR_RED,COLOR_BLACK,1);
      addstr("The once-beautiful Earth is quickly becoming a blasted wasteland!", gamelog);
      gamelog.nextMessage();
      getkey();
      CheckMovieInspiration(100, GENRE_FANTASY, movie_view_by_siege_type(attacktype, 0), VIEW_BIODIVERSITY, ALIGN_ARCHCONSERVATIVE, INSPIRATION_NATUREDESTRUCTION, -1, 1);
   }
   else if (wilderness_health <= (WILDERNESS_HEALTH_MAXIMUM / 2))
   {
      set_color(COLOR_MAGENTA,COLOR_BLACK,1);
      addstr("Species are rapidly becoming extinct faster than evolution can replace them!", gamelog);
      gamelog.nextMessage();
      getkey();
      CheckMovieInspiration(50, GENRE_SCIFI, movie_view_by_siege_type(attacktype, 0), VIEW_BIODIVERSITY, ALIGN_ARCHCONSERVATIVE, INSPIRATION_NATUREDESTRUCTION, -1, 1);
   }
   else if (wilderness_health <= (WILDERNESS_HEALTH_MAXIMUM * 3/ 4))
   {
      set_color(COLOR_YELLOW,COLOR_BLACK,1);
      addstr("Many species are in grave danger, but so far relatively few have become extinct.", gamelog);
      gamelog.nextMessage();
      getkey();
      CheckMovieInspiration(25, GENRE_SUPERHERO, movie_view_by_siege_type(attacktype, 0), VIEW_BIODIVERSITY, ALIGN_ARCHCONSERVATIVE, INSPIRATION_NATUREDESTRUCTION, -1, 1);
   }
   else
   {
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      addstr("While the scars of The Man's depredations on Nature are an eyesore, only species that were already endangered before human activity are at significant risk of extinction.", gamelog);
      gamelog.nextMessage();
      getkey();
      CheckMovieInspiration(10, GENRE_ADVENTURE, movie_view_by_siege_type(attacktype, 0), VIEW_BIODIVERSITY, ALIGN_ARCHCONSERVATIVE, INSPIRATION_NATUREDESTRUCTION, -1, 1);
   }
   
   return false;
}

/* siege - besieges Terra Vitae, and checks to see if it defends successfully */
bool resolve_siege_terra_vitae(int battlefield, int attacker, int escalation)
{
   int assaultpower, assassinpower, assaultresistance, assassinresistance;
   
   //Mechanic: each siege has two componants: an assault power that reduces Terra Vitae's health, and assassin power, that has a chance of killing the TV leader. The TV leader is additionally protected by Terra Vitae's health; as a result, factions will need to wear down Terra Vitae's health before they can take the leader.
   
   
   //Calculate assault power first
   switch (attacker)
   {
      case SIEGE_POLICE:
         if (escalation == 3) //Navy
            assaultpower = 14;
         else if (escalation == 2) //Army
            assaultpower = 12;
         else if (escalation == 1) //National Guard
            assaultpower = 10;
         else if ((law[LAW_DEATHPENALTY] == -2) && (law[LAW_POLICEBEHAVIOR] == -2))
            assaultpower = 8; //Death squads
         else if (law[LAW_POLICEBEHAVIOR] <= -2)
            assaultpower = 7; //Gang units
         else
            assaultpower = 6; //Ordinary SWAT teams
         break;
      case SIEGE_CIA: assaultpower = 11; break;
      case SIEGE_HICKS: assaultpower = 5; break;
      case SIEGE_CORPORATE: assaultpower = 11 - law[LAW_CORPORATE]; break;
      case SIEGE_CCS: assaultpower = 8 + endgamestate; break;
      case SIEGE_FIREMEN: assaultpower = 7; break;
      case SIEGE_ICA: assaultpower = 10; break;
      case SIEGE_CHURCH: assaultpower = 5 + (4 * (law[LAW_RELIGION] == -2)); break; //The church is a lot more dangerous if the priests have magical powers
      case SIEGE_MAFIA: assaultpower = 7; break;
      case SIEGE_GANGS: assaultpower = (6 - (law[LAW_DRUGS] + law[LAW_PRISONS])) / 2; break;
      case SIEGE_SUPERHEROES: assaultpower = 14; break;
      case SIEGE_SUPERCRIMINALS: assaultpower = 14; break;
      case SIEGE_SUPERVILLAIN: assaultpower = 15; break;
      case SIEGE_TERRAVITAE: return true; //Terra Vitae will not harm the wilderness, or itself
      case SIEGE_MURDERERS: assaultpower = 4; break;
      case SIEGE_REVOLUTIONARYARMY: assaultpower = 11; break;
      default:
         assaultpower = 0;
         break;
   }
   
   //Now, specific enemies are better assassins than others.
   switch (attacker)
   {
      case SIEGE_POLICE:
           assassinpower = assaultpower - escalation;
           break; //Killing the TV leader isn't the military's job.
      case SIEGE_CIA: //It is the CIA/assassins'/Mafia's job!
      case SIEGE_ICA:
      case SIEGE_MAFIA:
         assassinpower = assaultpower + 2;
         break;
      case SIEGE_GANGS: //And the gangs, too, but they aren't any good at it.
      case SIEGE_SUPERCRIMINALS: //Supercriminals want to as well, but can't resist good mayhem.
      case SIEGE_SUPERVILLAIN: //And supervillains
         assassinpower = assaultpower;
         break;
      default: assassinpower = assaultpower - 2; break; //The others aren't there for it.
   }
   
   //Where the attack is taking place is very important!
   if (battlefield == SITE_BUSINESS_TERRAVITAE)
   {
      //The office - more likely to kill Terra Vitae members in general, but more likely for the leader to escape if things go sour
      assaultpower += 1;
      assassinpower -= 1;
   }
   else if (battlefield == SITE_RESIDENTIAL_TERRAVITAE)
   {
      //The house - more likely to assassinate the founder
      assaultpower -= 1;
      assassinpower += 1;
   }
   //No special modifiers for the Wilderness

   
   erase();
   move(7, 1);
   set_color(COLOR_RED,COLOR_BLACK,1);
   switch (attacker)
   {
      case SIEGE_POLICE:
         if (escalation == 3)
            addstr("The Navy ", gamelog);
         else if (escalation == 2)
            addstr("The Army ", gamelog);
         else if (escalation == 1)
            addstr("The National Guard ", gamelog);
         else if ((law[LAW_DEATHPENALTY] == -2) && (law[LAW_POLICEBEHAVIOR] == -2))
            addstr("Death Squads ", gamelog);
         else
            addstr("The Police ", gamelog);
         break;
      case SIEGE_CIA: addstr("Secret Government Agents ", gamelog); break;
      case SIEGE_HICKS: addstr("Conservative masses ", gamelog); break;
      case SIEGE_CORPORATE: addstr("The Corporations and their mercenaries ", gamelog); break;
      case SIEGE_CCS: addstr("The CCS ", gamelog);; break;
      case SIEGE_FIREMEN: addstr("The Firemen ", gamelog); break;
      case SIEGE_ICA: addstr("Silent assassins ", gamelog); break;
      case SIEGE_CHURCH: addstr("Religious bigots ", gamelog); break;
      case SIEGE_MAFIA: addstr("Mafia hitmen ", gamelog); break;
      case SIEGE_GANGS: addstr("Drug and prison gangs ", gamelog); break;
      case SIEGE_SUPERHEROES: addstr("Colorfully-costumed Government Super-\"heroes\" ", gamelog); break;
      case SIEGE_SUPERCRIMINALS: addstr("Costumed super-crooks ", gamelog); break;
      case SIEGE_SUPERVILLAIN: addstr("The evil forces of supervillainy ", gamelog); break;
      case SIEGE_MURDERERS: addstr("Angry, murderous citizens ", gamelog); break;
      default: addstr("A horde of bugs ", gamelog); break;
   }
   
   addstr("are attacking ", gamelog);
   if (battlefield == SITE_BUSINESS_TERRAVITAE)
      addstr("the Terra Vitae office!", gamelog);
   else if (battlefield == SITE_RESIDENTIAL_TERRAVITAE)
   {
      Creature *LocalCreature = &uniqueCreatures.TV_Leader();
      addstr(LocalCreature->name, gamelog);
      addstr("'s house!", gamelog);
   }
   else
      addstr("the Wilderness!");
   
   getkey();

   
   //Juice matters more to the capability of the TV leader; health matters more for the rest.
   assaultresistance = terra_vitae_health + (terra_vitae_juice / 200);
   assassinresistance = ((terra_vitae_health * 3) / 4) + (terra_vitae_juice / 100);
   assaultresistance += (law[LAW_BIODIVERSITY] == 2) + (law[LAW_RELIGION] == 2) + (law[LAW_AMERINDIANS] == 2) + (law[LAW_SUPERHUMANS] == 2); //Stronger if defended by rare superheroes
   assassinresistance += (law[LAW_BIODIVERSITY] == 2) + (law[LAW_RELIGION] == 2) + (law[LAW_AMERINDIANS] == 2) + (law[LAW_SUPERHUMANS] == 2); //Stronger if defended by rare superheroes

    
    if (global_difficulty_counter < 180) //TV cannot lose in first six months
    {
        assassinresistance += 100;
        if (terra_vitae_health <= 4)
            assaultresistance += 100;
    }
    
   
   move(8, 1);
   //Step 1: the combat outcome
   assaultpower += LCSrandom(8);
   assaultresistance += LCSrandom(8);
   
   if ((terra_vitae_health > 1) && (attacker == SIEGE_POLICE) && (!LCSrandom(2)))
   {
      set_color(COLOR_YELLOW, COLOR_BLACK, 1);
      addstr("The police storm the location, but Terra Vitae has evacuated hastily!", gamelog);
      move(10, 1);
      addstr("Still, materials are confiscated and the organization is weakened.", gamelog);
      terra_vitae_health--;
      getkey();
      CheckMovieInspiration(25, GENRE_SPY, VIEW_TERRAVITAE, VIEW_POLICEBEHAVIOR, ALIGN_CONSERVATIVE, INSPIRATION_SIEGE, -1, 1);
      return false; //No stopping the attackers, but nobody in danger
   }
   else if (assaultpower > assaultresistance)
   {
      set_color(COLOR_MAGENTA, COLOR_BLACK, 1);
      addstr("The Conservatives claim the lives of Terra Vitae martyrs!", gamelog);
      terra_vitae_health -= (1 + LCSrandom(4));
      getkey();
      CheckMovieInspiration(75, GENRE_SCIFI, movie_view_by_siege_type(attacker, escalation), VIEW_TERRAVITAE, ALIGN_ARCHCONSERVATIVE, INSPIRATION_SIEGE, -1, 1);
   }
   else
   {
      set_color(COLOR_GREEN, COLOR_BLACK, 1);
      addstr("Terra Vitae students, agents, and lovers have valiantly driven back the Conservative menace!", gamelog);
      getkey();
      assassinresistance += max(4, assaultresistance / 2); //Much less likely to kill the founder if otherwise won
       
      //More juice if defended against attack in the wilderness
      if (battlefield == SITE_OUTDOOR_WILDERNESS)
      {
         terra_vitae_juice = max(terra_vitae_juice + 50, 1000);
         CheckMovieInspiration(75, GENRE_SUPERHERO, VIEW_TERRAVITAE, movie_view_by_siege_type(attacker, escalation), ALIGN_ELITELIBERAL, INSPIRATION_SIEGE, -1, 1);
      }
      else
      {
         terra_vitae_juice = max(terra_vitae_juice + 25, 1000);
         CheckMovieInspiration(50, GENRE_SPY, movie_view_by_siege_type(attacker, escalation), VIEW_TERRAVITAE, ALIGN_ELITELIBERAL, INSPIRATION_SIEGE, -1, 1);
      }
   }
   
   move(11, 1);
   //Step 2: the assassination outcome
   assassinpower += LCSrandom(8);
   assassinresistance += LCSrandom(8);
   if ((assassinpower > assassinresistance) || (terra_vitae_health <= 0))
   {
      //Kill the Terra Vitae leader if available
      switch (uniqueCreatures.TV_Leader_state)
      {
         case UNIQUECREATURE_LIBERAL: break; //TV leader is in active LCS and therefore not assailable by sieges!
         case UNIQUECREATURE_DEAD: break; //This is a bug, if it happens - TV should not become besieged if the Terra Vitae leader is dead.
         default:
            //First substep: news story - this has to go first before names are changed!
            if ((attacker == SIEGE_POLICE) && (escalation == 3))
               tv_leader_dies_story(&uniqueCreatures.TV_Leader(), TVDEATH_AIRFORCE);
            else if (attacker == SIEGE_FIREMEN)
               tv_leader_dies_story(&uniqueCreatures.TV_Leader(), TVDEATH_BURNED);
            else if (assassinpower >= (assassinresistance + LCSrandom(12)))
               tv_leader_dies_story(&uniqueCreatures.TV_Leader(), TVDEATH_COMBAT_SHOT_HEAD);
            else
               tv_leader_dies_story(&uniqueCreatures.TV_Leader(), TVDEATH_COMBAT_SHOT_HEART);
            
            //Second substep: announcement and housekeeping.
            set_color(COLOR_RED, COLOR_BLACK, 1);
            addstr("Terra Vitae leader ", gamelog);
            addstr(uniqueCreatures.TV_Leader().name, gamelog);
            addstr(" was killed in the attack!", gamelog);
            uniqueCreatures.TV_Leader().die();
            uniqueCreatures.TV_Leader_Death();
            getkey();
            
            //UniqueCreatures::TV_Leader_Death() handles succession and/or disintigration of Terra Vitae
            break;
      }
   }
   else
   {
      //No more messages needed; TV gets more juice.
      terra_vitae_juice = max(terra_vitae_juice + 25, 1000);
   }
   
    //Clear sieges
    for (int l = 0; l < location.size(); l++)
    {
        if (location[l]->type == battlefield)
            location[l]->siege.siege = 0;
    }
   
   //End consequences for the wilderness: did TV stop the attack?
   if (assaultpower > assaultresistance)
      return false;
   else
      return true;
   
}

/* siege - makes sure that a besieging attacker is armed and conservative */
void ensure_is_armed(Creature &Enemy)
{
   int lightgun = 8, mediumgun = 4, heavygun = 0, randomint = 0;
   
   //Step one - besiegers conservative
   Enemy.align = ALIGN_CONSERVATIVE;
   
   //Now, find out if we need a weapon for this enemy
   if (Enemy.is_armed())
   {
      return; //No, already armed!
   }
   else
   {
      //Enemy is not armed, so we need to find out if the enemy has any weaponess abilities
      if (Enemy.get_armor().get_itemtypename()=="ARMOR_BATTLESUIT")
      {
         return; //Armored battlesuits have blasters
      }
      else if (Enemy.get_skill(SKILL_MAGIC))
      {
         return; //Magic is a weapon
      }
      else if (Enemy.get_skill(SKILL_POWERS))
      {
         return; //Powers are a weapon
      }
      else
      {
         lightgun = MAX(0, lightgun - law[LAW_GUNCONTROL]);
         mediumgun = MAX(0, mediumgun - law[LAW_GUNCONTROL]);
         heavygun = MAX(0, heavygun - law[LAW_GUNCONTROL]);
          
          randomint = LCSrandom(lightgun + mediumgun + heavygun);
          if (randomint < lightgun)
          {
              switch (LCSrandom(2))
              {
                 case 0:
                     Enemy.give_weapon(*weapontype[getweapontype("WEAPON_SEMIPISTOL_9MM")], NULL);
                     Enemy.take_clips(*cliptype[getcliptype("CLIP_9")], 4);
                     Enemy.reload(false);
                     break;
                 case 1:
                     Enemy.give_weapon(*weapontype[getweapontype("WEAPON_REVOLVER_38")], NULL);
                     Enemy.take_clips(*cliptype[getcliptype("CLIP_38")], 4);
                     Enemy.reload(false);
                     break;
              }
          }
          else if (randomint < (lightgun + mediumgun))
          {
              switch (LCSrandom(4))
              {
                 case 0:
                     Enemy.give_weapon(*weapontype[getweapontype("WEAPON_REVOLVER_44")], NULL);
                     Enemy.take_clips(*cliptype[getcliptype("CLIP_44")], 4);
                     Enemy.reload(false);
                     break;
                 case 1:
                     Enemy.give_weapon(*weapontype[getweapontype("WEAPON_SEMIPISTOL_45")], NULL);
                     Enemy.take_clips(*cliptype[getcliptype("CLIP_45")], 4);
                     Enemy.reload(false);
                     break;
                case 2:
                    Enemy.give_weapon(*weapontype[getweapontype("WEAPON_SEMIRIFLE_AR15")], NULL);
                    Enemy.take_clips(*cliptype[getcliptype("CLIP_ASSAULT")], 4);
                    Enemy.reload(false);
                    break;
                case 3:
                    Enemy.give_weapon(*weapontype[getweapontype("WEAPON_SHOTGUN_PUMP")], NULL);
                    Enemy.take_clips(*cliptype[getcliptype("CLIP_BUCKSHOT")], 4);
                    Enemy.reload(false);
                    break;
              }
          }
          else
          {
              switch (LCSrandom(5))
              {
                 case 0:
                     Enemy.give_weapon(*weapontype[getweapontype("WEAPON_AUTORIFLE_AK47")], NULL);
                     Enemy.take_clips(*cliptype[getcliptype("CLIP_ASSAULT")], 4);
                     Enemy.reload(false);
                     break;
                case 1:
                    Enemy.give_weapon(*weapontype[getweapontype("WEAPON_DESERT_EAGLE")], NULL);
                    Enemy.take_clips(*cliptype[getcliptype("CLIP_50AE")], 4);
                    Enemy.reload(false);
                    break;
                case 2:
                    Enemy.give_weapon(*weapontype[getweapontype("WEAPON_CARBINE_M4")], NULL);
                    Enemy.take_clips(*cliptype[getcliptype("CLIP_ASSAULT")], 4);
                    Enemy.reload(false);
                    break;
                case 3:
                    Enemy.give_weapon(*weapontype[getweapontype("WEAPON_AUTORIFLE_M16")], NULL);
                    Enemy.take_clips(*cliptype[getcliptype("CLIP_ASSAULT")], 4);
                    Enemy.reload(false);
                    break;
                case 4:
                    Enemy.give_weapon(*weapontype[getweapontype("WEAPON_SMG_MP5")], NULL);
                    Enemy.take_clips(*cliptype[getcliptype("CLIP_SMG")], 4);
                    Enemy.reload(false);
                    break;
              }
          }
       }
    }
 }

