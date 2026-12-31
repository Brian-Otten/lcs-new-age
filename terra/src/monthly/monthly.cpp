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

/* does end of month actions */
void passmonth(char &clearformess,char canseethings)
{
   short oldlaw[LAWNUM];
   memmove(oldlaw,law,sizeof(short)*LAWNUM);
   int l, v, p;
   
   //TIME ADVANCE
   day=1;
   month++;
   if(month==13)
   {
      month=1;
      year++;
   }
   
   switch(endgamestate)
   {
      case ENDGAME_NONE:
         if(publicmood(-1)>60)
         {
            endgamestate=ENDGAME_CCS_APPEARANCE;
            attitude[VIEW_CONSERVATIVECRIMESQUAD]=0;
         }
         break;
      case ENDGAME_CCS_APPEARANCE:
         if(publicmood(-1)>80)
            endgamestate=ENDGAME_CCS_ATTACKS;
         break;
      case ENDGAME_CCS_ATTACKS:
         if(publicmood(-1)>90)
            endgamestate=ENDGAME_CCS_SIEGES;
         break;
      case ENDGAME_CCS_SIEGES:
      case ENDGAME_CCS_DEFEATED:
         //if(publicmood(-1)>85&&presparty!=LIBERAL_PARTY)
         //   endgamestate=ENDGAME_MARTIALLAW;
         break;
   }
   
   //NEC becomes more desperate if it figures it can't stop the LCS and Terra Vitae, so switches to its other plan (namely supervillains).
   switch (necstate)
   {
      case NEC_DORMANT: break; //NEC not exposed. No NEC activity.
      case NEC_AWAKE:
         if ((publicmood(-1) > 80) || (wilderness_health >= (WILDERNESS_HEALTH_MAXIMUM - (2 * WILDERNESS_HEALTH_MAXIMUM / 12))))
            necstate++;
         break;
      case NEC_ACTIVE:
         if ((publicmood(-1) > 90) || (wilderness_health >= WILDERNESS_HEALTH_MAXIMUM))
            necstate++;
         break;
      default:
         break;
   }
   
   
   //CLEAR RENT EXEMPTIONS
   for(l=0;l<len(location);l++) location[l]->newrental=0;
   
   //YOUR PAPER AND PUBLIC OPINION AND STUFF
   vector<int> nploc;
   for(l=0;l<len(location);l++)
   {
      if((location[l]->compound_walls & COMPOUND_PRINTINGPRESS)&&
         !location[l]->siege.siege&&
         location[l]->renting!=RENTING_CCS) nploc.push_back(l);
   }
   
   // Check for game over
   endcheck(END_DEAD);
   dispersalcheck(clearformess);
   
   int guardianpower=0;
   if(len(nploc)&&!disbanding)
   {
      //DO SPECIAL EDITIONS
      int loottypeindex=choosespecialedition(clearformess);
      
      if(loottypeindex!=-1)
      {
         guardianpower+=10*len(nploc);
         printnews(loottypeindex,len(nploc));
         
         if(loottype[loottypeindex]->get_idname()=="LOOT_INTHQDISK"|| //For special edition xml file? -XML
            loottype[loottypeindex]->get_idname()=="LOOT_SECRETDOCUMENTS")
         {
            for(int l=0;l<len(nploc);l++)
               criminalizepool(LAWFLAG_TREASON,-1,nploc[l]);
         }
      }
   }
   
   int libpower[VIEWNUM]={0};
   
   //STORIES STALE EVEN IF NOT PRINTED
   for(v=0;v<VIEWNUM;v++)public_interest[v]/=2;
   
   int conspower=200-attitude[VIEW_AMRADIO]-attitude[VIEW_CABLENEWS];
   
   //HAVING SLEEPERS
   for(int pl=len(pool)-1;pl>0;pl--)
      if(pool[pl]->alive&&(pool[pl]->flag & CREATUREFLAG_SLEEPER))
         sleepereffect(*pool[pl],clearformess,canseethings,libpower);
   
   //Manage graffiti
   for(int l=0;l<len(location);l++) // Check each location
   {
      for(int c=len(location[l]->changes)-1;c>=0;c--) // Each change to the map
      {
         if(location[l]->changes[c].flag==SITEBLOCK_GRAFFITI||
            location[l]->changes[c].flag==SITEBLOCK_GRAFFITI_CCS||
            location[l]->changes[c].flag==SITEBLOCK_GRAFFITI_OTHER) // Find changes that refer specifically to graffiti
         {
            int power=0,align=0;
            
            if(location[l]->changes[c].flag==SITEBLOCK_GRAFFITI) align=1;
            if(location[l]->changes[c].flag==SITEBLOCK_GRAFFITI_CCS) align=-1;
            
            //Purge graffiti from more secure sites (or from non-secure
            //sites about once every five years), but these will
            //influence people more for the current month
            if(securityable(location[l]->type))
            {
               location[l]->changes.erase(location[l]->changes.begin()+c);
               power=5;
            }
            else
            {
               if(location[l]->renting==RENTING_CCS)
                  location[l]->changes[c].flag=SITEBLOCK_GRAFFITI_CCS; // Convert to CCS tags
               else if(location[l]->renting==RENTING_PERMANENT)
                  location[l]->changes[c].flag=SITEBLOCK_GRAFFITI; // Convert to LCS tags
               else
               {
                  power=1;
                  if(!LCSrandom(10))
                     location[l]->changes[c].flag=SITEBLOCK_GRAFFITI_OTHER; // Convert to other tags
                  if(!LCSrandom(10)&&endgamestate<ENDGAME_CCS_DEFEATED&&endgamestate>0)
                     location[l]->changes[c].flag=SITEBLOCK_GRAFFITI_CCS; // Convert to CCS tags
                  if(!LCSrandom(30))
                     location[l]->changes.erase(location[l]->changes.begin()+c); // Clean up
               }
            }
            if(align==1)
            {
               background_liberal_influence[VIEW_LIBERALCRIMESQUAD]+=power;
               background_liberal_influence[VIEW_CONSERVATIVECRIMESQUAD]+=power;
            }
            else if(align==-1)
            {
               background_liberal_influence[VIEW_LIBERALCRIMESQUAD]-=power;
               background_liberal_influence[VIEW_CONSERVATIVECRIMESQUAD]-=power;
            }
         }
      }
   }
   
   int mediabalance=0;
   // The Terra Vitae view also runs through this calculation. Keep only the current value.
   //int stimulus=0;
   //double cost=0;
   //double tax=0;
   
   //PUBLIC OPINION NATURAL MOVES
   for(v=0;v<VIEWNUM;v++)
   {
      // Liberal essays add their power to the effect of sleepers
      libpower[v]+=background_liberal_influence[v];
      background_liberal_influence[v]=static_cast<short>(background_liberal_influence[v]*0.66);
      
      if(v==VIEW_LIBERALCRIMESQUADPOS) continue;
      if(v==VIEW_LIBERALCRIMESQUAD) continue;
      //if(v==VIEW_POLITICALVIOLENCE)
      //{
      //   change_public_opinion(VIEW_POLITICALVIOLENCE,-1,0);
      //   continue;
      //}
      if(v==VIEW_CONSERVATIVECRIMESQUAD) continue;
      if(v!=VIEW_AMRADIO&&v!=VIEW_CABLENEWS)
      {
         const int issuebalance = libpower[v] - conspower;
         mediabalance += issuebalance;
         
         // Heavy randomization -- balance of power just biases the roll
         int roll = issuebalance + LCSrandom(400)-200;
         
         // If +/-50 to either side, that side wins the tug-of-war
         //Terra Vitae: adjusted to account for strength of other factors
         while (abs(roll) >= 100)
         {
            roll /= 2;
            if(roll < 0)
               change_public_opinion(v,-1,0);
            else if(roll > 0)
               change_public_opinion(v,1,0);
         }
         //Random movement after loop
         change_public_opinion(v,LCSrandom(2)*2-1,0);
         
      }
      // AM Radio and Cable News popularity slowly shift to reflect public
      // opinion over time -- if left unchecked, their subtle influence
      // on society will become a self-perpetuating Conservative nightmare!
      else if(v==VIEW_AMRADIO||v==VIEW_CABLENEWS)
      {
         if(publicmood(-1)<attitude[v])change_public_opinion(v,-1);
         else change_public_opinion(v,1);
      }
      
   }
   
   // Temporary Stalinizing Code (TODO: Implement the Stalinist Comrade Squad for changing public opinion, then remove this)
   if(stalinmode) for(int v=0;v<VIEWNUM-3;v++)
   {
      if(stalinview(v,false)) { if((attitude[v]+=3)>100) attitude[v]=100; }
      else { if(--attitude[v]<0) attitude[v]=0; }
   }
   // End Temporary Stalinizing Code (TODO: Implement the Stalinist Comrade Squad for changing public opinion, then remove this)
   
   
   //Movies from AM Radio, Cable News, and Terra Vitae
   int amradiogenre, cablenewsgenre, terravitaegenre, ccsgenre, necgenre, stalingenre, necstrength, i;
   switch (LCSrandom(10))
   {
      case 0: amradiogenre = GENRE_ADVENTURE; break;
      case 1: amradiogenre = GENRE_COMEDY; break;
      case 2: amradiogenre = GENRE_MARTIALARTS; break;
      case 3: amradiogenre = GENRE_MONSTER; break;
      case 4: amradiogenre = GENRE_MYSTERY; break;
      case 5: amradiogenre = GENRE_NOIR; break;
      case 6: amradiogenre = GENRE_ROMANCE; break;
      case 7: amradiogenre = GENRE_SCIFI; break;
      case 8: amradiogenre = GENRE_SUPERHERO; break;
      case 9: amradiogenre = GENRE_WESTERN; break;
   }
   switch (LCSrandom(9))
   {
      case 0: cablenewsgenre = GENRE_ACTION; break;
      case 1: cablenewsgenre = GENRE_DISASTER; break;
      case 2: cablenewsgenre = GENRE_DRAMA; break;
      case 3: cablenewsgenre = GENRE_FANTASY; break;
      case 4: cablenewsgenre = GENRE_HORROR; break;
      case 5: cablenewsgenre = GENRE_PORNOGRAPHY; break;
      case 6: cablenewsgenre = GENRE_SPACEOPERA; break;
      case 7: cablenewsgenre = GENRE_SPY; break;
      case 8: cablenewsgenre = GENRE_WAR; break;
   }
   //Note that AM Radio and Cable News split the genres evenly.
    switch (LCSrandom(11))
    {
       case 0: terravitaegenre = GENRE_ACTION; break;
       case 1: terravitaegenre = GENRE_ADVENTURE; break;
       case 2: terravitaegenre = GENRE_DISASTER; break;
       case 3: terravitaegenre = GENRE_FANTASY; break;
       case 4: terravitaegenre = GENRE_MARTIALARTS; break;
       case 5: terravitaegenre = GENRE_PORNOGRAPHY; break;
       case 6: terravitaegenre = GENRE_SCIFI; break;
       case 7: terravitaegenre = GENRE_SPACEOPERA; break;
       case 8: terravitaegenre = GENRE_SPY; break;
       case 9: terravitaegenre = GENRE_SUPERHERO; break;
       case 10: terravitaegenre = GENRE_WESTERN; break;
    }
    switch (LCSrandom(7))
    {
        case 0: ccsgenre = GENRE_ACTION; break;
        case 1: ccsgenre = GENRE_COMEDY; break;
        case 2: ccsgenre = GENRE_HORROR; break;
        case 3: ccsgenre = GENRE_MYSTERY; break;
        case 4: ccsgenre = GENRE_SPY; break;
        case 5: ccsgenre = GENRE_WAR; break;
        case 6: ccsgenre = GENRE_WESTERN; break;
    }
   switch (LCSrandom(9))
   {
      case 0: necgenre = GENRE_DISASTER; break;
      case 1: necgenre = GENRE_FANTASY; break;
      case 2: necgenre = GENRE_ROMANCE; break;
      case 3: necgenre = GENRE_PORNOGRAPHY; break;
      case 4: necgenre = GENRE_SCIFI; break;
      case 5: necgenre = GENRE_SPACEOPERA; break;
      case 6: necgenre = GENRE_SPY; break;
      case 7: necgenre = GENRE_SUPERHERO; break;
      case 8: necgenre = GENRE_WAR; break;
   }
   if (stalinmode)
   {
      switch (LCSrandom(6))
      {
         case 0: stalingenre = GENRE_COMEDY; break;
         case 1: stalingenre = GENRE_NOIR; break;
         case 2: stalingenre = GENRE_ROMANCE; break;
         case 3: stalingenre = GENRE_SPY; break;
         case 4: stalingenre = GENRE_WAR; break;
         case 5: stalingenre = GENRE_WESTERN; break;
      }
   }
   //AM Radio and Cable News inspire movies in inverse probability to their popularity. Terra Vitae inspires movies based on its health. The Stalinist Comrade Squad inspires movies inversely in proportion to how close the Liberals are to winning.
    
    for (i = 0, necstrength = 0; i < SKILLNUM; i++)
        necstrength += nec_defeats[i]; //Inverse for now; it becomes negative in the next step
    necstrength = -sqrt(necstrength);
    necstrength = MAX(0, MIN(24, (global_difficulty_counter / 60) - necstrength));
    
   CheckMovieInspiration((100 - attitude[VIEW_AMRADIO]) / 4, amradiogenre, -1, -1, ALIGN_ARCHCONSERVATIVE, INSPIRATION_MONTHLY, VIEW_AMRADIO, canseethings);
   CheckMovieInspiration((100 - attitude[VIEW_CABLENEWS]) / 4, cablenewsgenre, -1, -1, ALIGN_ARCHCONSERVATIVE, INSPIRATION_MONTHLY, VIEW_CABLENEWS, canseethings);
   CheckMovieInspiration(terra_vitae_health, terravitaegenre, -1, -1, ALIGN_ELITELIBERAL, INSPIRATION_MONTHLY, VIEW_TERRAVITAE, canseethings);
   if (stalinmode)
      CheckMovieInspiration(publicmood(VIEW_MOOD) / 4, stalingenre, -1, -1, ALIGN_STALINIST, INSPIRATION_MONTHLY, VIEW_STALIN, canseethings);
   CheckMovieInspiration(2 * necstrength, necgenre, -1, -1, ALIGN_ARCHCONSERVATIVE, INSPIRATION_MONTHLY, VIEW_CONSERVATIVECRIMESQUAD, canseethings);
   
   
   int tally = 0;
   for (int i = 0; i < VIEWNUM; i++)
      tally += background_liberal_influence[i];
   // guardianupdate(1, (tally * 4) / VIEWNUM);
   
   // Seduction monthly experience stipends for those liberals
   // who have been getting it on with their love slaves/masters
   // in the background
   for(int s=0;s<len(pool);s++)
   {
      int stipendsize = 0, localgenre = -1;
      
      stipendsize = loveslaves(*pool[s])*pool[s]->get_attribute(ATTRIBUTE_HEALTH, true);
      if(pool[s]->flag & CREATUREFLAG_LOVESLAVE)
      {
         stipendsize += pool[s]->get_attribute(ATTRIBUTE_HEALTH, true);
         localgenre = get_dating_movie_genre(4, 1, true, true, pool[s], pool[s]);
      }
      else
          localgenre = localgenre = get_dating_movie_genre(1, 4, false, true, pool[s], pool[s]);;
      
      pool[s]->train(SKILL_SEDUCTION,stipendsize);
      
      CheckMovieInspiration(stipendsize / 10, localgenre, get_movie_view_for_creature(*pool[s]), VIEW_LIBERALCRIMESQUAD, ALIGN_ELITELIBERAL, INSPIRATION_REGULARLOVE, pool[s]->id, true);
   }
   
   /*******************************************************
    *                 INTELLIGENCE REPORT                  *
    *     ONLY IF SHOWMECHANICS OR SHOWWAIT IS DEFINED     *
    *        EYES ONLY - LCS PROPERTY - TOP SECRET         *
    *******************************************************/
#if defined(SHOWMECHANICS) || defined(SHOWWAIT)
   if(canseethings && cheat_show_pools)
   {
      music.play(MUSIC_ELECTIONS);
      erase();
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      mvaddstr(0,23,"LCS MONTHLY INTELLIGENCE REPORT");
      mvaddstr(1,27,"CURRENT POLITICAL TRENDS"); // moved things up 1 line to fit Terra Vitae issues
      int numviews=(endgamestate>=ENDGAME_CCS_DEFEATED||!ccscherrybusted)?VIEWNUM-1:VIEWNUM;
      for(int v=-1-stalinmode,y=3,x=0,pip;v<numviews;v++) // moved things up 1 line to fit Terra Vitae issues
      {
         if((y-3)*2>=numviews+1+stalinmode) y=3,x=40; // moved things up 1 line to fit Terra Vitae issues
         for(pip=2;pip>=-2;pip--)
         {
            set_alignment_color(pip,true);
            if(pip==2) mvaddchar(y,x+22,'\x11');
            addstr("ÄÄÄ");
            if(pip==-2) addchar('\x10');
         }
         if(v>=0) pip=14-(attitude[v]*14)/100;
         else pip=14-(publicmood(v)*14)/100;
         set_alignment_color((14-pip)/3-2,true);
         mvaddstr(y,x,getview(v,false));
         mvaddchar(y++,x+23+pip,'O');
      }
      set_color(COLOR_GREEN,COLOR_BLACK,1);
      mvaddstr(23,0,"Elite Liberal ");
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      addstr("-  ");
      set_color(COLOR_CYAN,COLOR_BLACK,1);
      addstr("Liberal  ");
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      addstr("-  ");
      set_color(COLOR_YELLOW,COLOR_BLACK,1);
      addstr("moderate  ");
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      addstr("-  ");
      set_color(COLOR_MAGENTA,COLOR_BLACK,1);
      addstr("Conservative  ");
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      addstr("-  ");
      set_color(COLOR_RED,COLOR_BLACK,1);
      addstr("Arch-Conservative");
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      mvaddstr(24,0,"Press any key to reflect on these poll numbers.");
      clearformess=1;
      
      getkey();
   }
#endif
   /*******************************************************
    *                                                      *
    *               END INTELLIGENCE REPORT                *
    *                                                      *
    *******************************************************/
   
    //Regular legislation does not happen if constitution has been repealed.
    if (!reaganified && !stalinized)
    {
        //SUPREME COURT
        if(month==6||auto_court){supremecourt(clearformess,canseethings);clearformess=1;}
        
        //CONGRESS
        congress(clearformess,canseethings);clearformess=1;
        
        //ELECTIONS
        if(month==11||auto_election){elections(clearformess,canseethings);clearformess=1;}
        
        //LOBBIES
        monthly_adjust_lobby_influence_by_laws();
        for (int l = 0; l < lobbies.size(); l++)
            monthly_update_lobby(lobbies[l], canseethings);
        
        
        //DID YOU WIN?
        if(wincheck())
        {
            liberalagenda(1);
            savehighscore(END_WON);
            reset();
            viewhighscores();
            end_game();
        }
    }
   
   //CONTROL LONG DISBANDS
   if(disbanding&&year-disbandtime>=50)
   {
      music.play(MUSIC_DEFEAT);
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      
      erase();
      move(12,10);
      addstr("The Liberal Crime Squad is now just a memory.", gamelog);
      gamelog.newline();
      
      getkey();
      
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      erase();
      move(12,12);
      addstr("The last LCS members have all been hunted down.", gamelog);
      gamelog.newline();
      
      getkey();
      
      set_color(COLOR_BLACK,COLOR_BLACK,1);
      erase();
      move(12,14);
      addstr("They will never see the utopia they dreamed of...", gamelog);
      gamelog.newline();
      gamelog.nextMessage();
      
      getkey();
      
      savehighscore(END_DISBANDLOSS);
      reset();
      viewhighscores();
      end_game();
   }
   
   //UPDATE THE WORLD IN CASE THE LAWS HAVE CHANGED
   updateworld_laws(law,oldlaw);
   
   //THE SYSTEM!
   for(p=len(pool)-1;p>=0;p--)
   {
      if(disbanding) break;
      
      if(!pool[p]->alive) continue;
      if(pool[p]->flag & CREATUREFLAG_SLEEPER) continue;
      if(pool[p]->location==-1) continue;
      
      if(location[pool[p]->location]->type==SITE_GOVERNMENT_POLICESTATION)
      {
         if(clearformess) erase();
         else makedelimiter();
         
         if(pool[p]->flag & CREATUREFLAG_MISSING)
         {
            set_color(COLOR_MAGENTA,COLOR_BLACK,1);
            move(8,1);
            addstr("Cops re-polluted ", gamelog);
            addstr(pool[p]->name, gamelog);
            addstr("'s mind with Conservatism!", gamelog);
            gamelog.nextMessage();
            
            getkey();
            
            removesquadinfo(*pool[p]);
            delete_and_remove(pool,p);
            continue;
         }
         else if(pool[p]->flag & CREATUREFLAG_ILLEGALALIEN && law[LAW_IMMIGRATION]!=2)
         {
            set_color(COLOR_MAGENTA,COLOR_BLACK,1);
            move(8,1);
            addstr(pool[p]->name, gamelog);
            addstr(" has been shipped out to the INS to face ", gamelog);
            if(law[LAW_IMMIGRATION]==-2 && law[LAW_DEATHPENALTY]==-2)
               addstr("execution.", gamelog);
            else addstr("deportation.", gamelog);
            gamelog.newline();
            
            getkey();
            
            removesquadinfo(*pool[p]);
            delete_and_remove(pool,p);
            continue;
         }
         else
         {
            //TRY TO GET RACKETEERING CHARGE
            int copstrength = 100, libstrength = 100;
             
            if(law[LAW_POLICEBEHAVIOR]==-2) copstrength=200;
            if(law[LAW_POLICEBEHAVIOR]==-1) copstrength=150;
            if(law[LAW_POLICEBEHAVIOR]==1) copstrength=75;
            if(law[LAW_POLICEBEHAVIOR]==2) copstrength=50;
            
            copstrength=(copstrength*pool[p]->heat)/4;
             for (int i = 0; i < LAWFLAGNUM; i++)
                 copstrength += pool[p]->crimes_suspected[i] * 5;
             
             if (law[LAW_DEATHPENALTY] == -2)
                 copstrength += 200;
             
            if(copstrength>200)copstrength=200;
             
             libstrength =pool[p]->juice + (pool[p]->get_attribute(ATTRIBUTE_HEART,true)*5)  - (pool[p]->get_attribute(ATTRIBUTE_WISDOM,true)*5) +  (pool[p]->get_skill(SKILL_PSYCHOLOGY)*5);
             
             if (libstrength < 0)
                 libstrength = 0;
            
            //Confession check
            if((LCSrandom(copstrength)>libstrength) && (pool[p]->hireid!=-1) && (strstr(pool[p]->name, "Autoexecut") == 0))
            {
               int nullify=0;
               int p2=getpoolcreature(pool[p]->hireid);
               
               if(pool[p2]->alive && (pool[p2]->location==-1 || location[pool[p2]->location]->type!=SITE_GOVERNMENT_PRISON))
               {  //Charge the boss with racketeering!
                  criminalize(*pool[p2],LAWFLAG_RACKETEERING);
                  //Rack up testimonies against the boss in court!
                  pool[p2]->confessions++;
               }
               if(!nullify)
               {  //Issue a raid on this guy's base!
                  if(pool[p]->base>=0)location[pool[p]->base]->heat+=300;
                  
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(8,1);
                  addstr(pool[p]->name, gamelog);
                  addstr(" has broken under the pressure and ratted you out!", gamelog);
                  gamelog.newline();
                  
                  getkey();
                  
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(9,1);
                  addstr("The traitor will testify in court, and safehouses may be compromised.", gamelog);
                  gamelog.nextMessage();
                  
                  getkey();
                  
                  removesquadinfo(*pool[p]);
                  
                  delete_and_remove(pool,p);
                  continue; //no trial for this person; skip to next person
               }
               //else continue to trial
            }
            
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            move(8,1);
            if (strstr(pool[p]->name, "Autoexecut"))
               addstr(pool[p]->propername, gamelog);
            else
               addstr(pool[p]->name, gamelog);
            addstr(" is moved to the courthouse for trial.", gamelog);
            gamelog.nextMessage();
            
            getkey();
            
            pool[p]->location=find_courthouse(*pool[p]);
            Armor prisoner(*armortype[getarmortype("ARMOR_PRISONER")]);
            pool[p]->give_armor(prisoner,NULL);
         }
      }
      else if(location[pool[p]->location]->type==SITE_GOVERNMENT_COURTHOUSE)
      { trial(*pool[p]); clearformess=1; }
      else if(location[pool[p]->location]->type==SITE_GOVERNMENT_PRISON)
         if(prison(*pool[p])) clearformess=1;
   }
   
   //NUKE EXECUTION VICTIMS
   for(p=len(pool)-1;p>=0;p--)
   {
      if(pool[p]->location==-1) continue;
      
      if(location[pool[p]->location]->type==SITE_GOVERNMENT_PRISON&&!pool[p]->alive)
      {
         removesquadinfo(*pool[p]);
         pool[p]->die();
         pool[p]->location=-1;
      }
   }
   
   //MUST DO AN END OF GAME CHECK HERE BECAUSE OF EXECUTIONS
   endcheck(END_EXECUTED);
   
   //DISPERSAL CHECK
   dispersalcheck(clearformess);
   
   //FUND REPORTS
   if(canseethings)fundreport(clearformess);
   ledger.resetMonthlyAmounts();
   if(clearformess) erase();
   
   //HEAL CLINIC PEOPLE
   for(p=0;p<len(pool);p++)
   {
      if(disbanding) break;
      if(!(pool[p]->alive)) continue;
      
      if(pool[p]->clinic>0)
      {
         pool[p]->clinic--;
         
         for(int w=0;w<BODYPARTNUM;w++)
         {
            if((pool[p]->wound[w]&WOUND_NASTYOFF)||(pool[p]->wound[w]&WOUND_CLEANOFF))
               pool[p]->wound[w]=(char)WOUND_CLEANOFF;
            else pool[p]->wound[w]=0;
         }
         
         int healthdamage = 0;
         
         if(pool[p]->special[SPECIALWOUND_RIGHTLUNG]!=1)
         {
            pool[p]->special[SPECIALWOUND_RIGHTLUNG]=1;
            if(LCSrandom(2)) healthdamage++;
         }
         if(pool[p]->special[SPECIALWOUND_LEFTLUNG]!=1)
         {
            pool[p]->special[SPECIALWOUND_LEFTLUNG]=1;
            if(LCSrandom(2)) healthdamage++;
         }
         if(pool[p]->special[SPECIALWOUND_HEART]!=1)
         {
            pool[p]->special[SPECIALWOUND_HEART]=1;
            if(LCSrandom(3)) healthdamage++;
         }
         pool[p]->special[SPECIALWOUND_LIVER]=1;
         pool[p]->special[SPECIALWOUND_STOMACH]=1;
         pool[p]->special[SPECIALWOUND_RIGHTKIDNEY]=1;
         pool[p]->special[SPECIALWOUND_LEFTKIDNEY]=1;
         pool[p]->special[SPECIALWOUND_SPLEEN]=1;
         pool[p]->special[SPECIALWOUND_RIBS]=RIBNUM;
         
         if(!pool[p]->special[SPECIALWOUND_NECK])
            pool[p]->special[SPECIALWOUND_NECK]=2;
         if(!pool[p]->special[SPECIALWOUND_UPPERSPINE])
            pool[p]->special[SPECIALWOUND_UPPERSPINE]=2;
         if(!pool[p]->special[SPECIALWOUND_LOWERSPINE])
            pool[p]->special[SPECIALWOUND_LOWERSPINE]=2;
         
         // Inflict permanent health damage
         pool[p]->set_attribute(ATTRIBUTE_HEALTH,pool[p]->get_attribute(ATTRIBUTE_HEALTH,0)-healthdamage);
         if(pool[p]->get_attribute(ATTRIBUTE_HEALTH,0)<=0)
            pool[p]->set_attribute(ATTRIBUTE_HEALTH,1);
         
         if(pool[p]->blood<=20&&pool[p]->clinic<=2)pool[p]->blood=50;
         if(pool[p]->blood<=50&&pool[p]->clinic<=1)pool[p]->blood=75;
         
         // If at clinic and in critical condition, transfer to university hospital
         if(pool[p]->clinic > 2 &&
            pool[p]->location > -1 &&
            location[pool[p]->location]->type==SITE_HOSPITAL_CLINIC)
         {
            int hospital=find_hospital(*pool[p]);
            if(hospital!=-1)
            {
               pool[p]->location=hospital;
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               addstr(pool[p]->name, gamelog);
               addstr(" has been transferred to ", gamelog);
               addstr(location[hospital]->name, gamelog);
               addstr(".", gamelog);
               gamelog.nextMessage();
               
               getkey();
            }
         }
         
         // End treatment
         if(pool[p]->clinic==0)
         {
            pool[p]->blood=100;
            if(clearformess) erase();
            else makedelimiter();
            
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            move(8,1);
            addstr(pool[p]->name, gamelog);
            addstr(" has left ", gamelog);
            addstr(location[pool[p]->location]->name, gamelog);
            addstr(".", gamelog);
            gamelog.nextMessage();
            
            int hs=find_homeless_shelter(*pool[p]);
            if(hs==-1) hs=0; //TODO: Error unable to find location
            
            if(location[pool[p]->base]->siege.siege||
               location[pool[p]->base]->renting==RENTING_NOCONTROL)
               pool[p]->base=hs;
            
            pool[p]->location=pool[p]->base;
            
            getkey();
         }
      }
   }
   
   //Evil secret NEC stuff!
   secret_nec_behavior(canseethings);
   
   //Supervillains and evil plans
   for (int i = 0; i < 3; i++)
   {
      switch (necstate)
      {
         case NEC_DORMANT: break; //No supervillain plans
         case NEC_AWAKE:
            if (LCSrandom(4) == 0)
               uniqueCreatures.Advance_Evil_Plan(i, canseethings);
            break;
         case NEC_ACTIVE:
            if (LCSrandom(2) == 0)
               uniqueCreatures.Advance_Evil_Plan(i, canseethings);
            break;
         case NEC_EMPOWERED:
            uniqueCreatures.Advance_Evil_Plan(i, canseethings);
            break;
         default:
            break;
      }
   }
   
   //Wilderness recovery
   if (LCSrandom(8 + law[LAW_BIODIVERSITY]) >= 4) //Funds are being put in to restoration
      wilderness_health++;
   //Terra Vitae recovery
   int tvmaximum = 12 + (law[LAW_BIODIVERSITY] + law[LAW_RELIGION]);
   if ((terra_vitae_health > 0) && (terra_vitae_health < tvmaximum))
   {
      if (attitude[VIEW_TERRAVITAE] > LCSrandom(100))
         terra_vitae_health++;
   }
   else if (terra_vitae_health > tvmaximum)
      terra_vitae_health--;
   
   //Release movies
   for (int f = 0; f < films.size(); f++)
   {
      Advance_Movie(films[f], canseethings);
   }
   //Nuke movies that have been forgotten
   for (int f = films.size() - 1; f >= 0; f--)
   {
      if (films[f]->releasestage == MOVIERELEASE_FORGOTTEN)
         delete_and_remove(films, f);
   }
    
    //If we are not at civil war, check to see if we start one!
    if (!civilwarcherry) //Cannot start civil war if already in one (or if it's been disabled at game start)
    {
        if (global_violence_counter >= global_violence_threshold) //CIVIL WAR!!
        {
            newsstoryst *CivilWarStory = new newsstoryst;
            CivilWarStory->type = NEWSSTORY_CIVILWAR_STARTED;
            newsstory.push_back(CivilWarStory);
            initialize_revolutionary_armies("Revolutionary_Armies.txt");
        }
        else
            //Global violence counter decays exponentially with a half-life of one year. This equates to a monthly percentage of 94.4% retained into the next month.
            global_violence_counter = (global_violence_counter * 944) / 1000;
    }
    else if (civilwarcherry == 1) //Civil war is already ongoing!
    {
        vector <int> hasfought;
        hasfought.resize(revolutionary_armies.size());
        for (int a = 0; a < revolutionary_armies.size(); a++)
            hasfought[a] = 0;

        //Every revolutionary army will be involved in at least one battle per month, unless it is defeated (having zero coverage) or randomly selects an enemy that is defeated.
        for (int a = 0; a < revolutionary_armies.size(); a++)
        {
            // With one army left there is no opponent to draw. Continue to the
            // original end-of-war announcement below.
            if (revolutionary_armies.size() > 1 && !hasfought[a] &&
                revolutionary_armies[a]->mapcoverage > 0 && revolutionary_armies[a]->strength > 0)
            {
                int targetarmy = a;
                while (targetarmy == a)
                    targetarmy = LCSrandom(revolutionary_armies.size());
                while ((revolutionary_armies[targetarmy]->mapcoverage <= 0) && (revolutionary_armies[targetarmy]->strength <= 0))
                    targetarmy = LCSrandom(revolutionary_armies.size());

                army_combat(a, targetarmy);
                
                hasfought[a] = 1;
                hasfought[targetarmy] = 1;
            }
        }
                
        if (revolutionary_armies.size() == 1)
        {
            int armycolor = get_army_alignment_color(0);
            
            if ((armycolor == COLOR_GREEN) || (armycolor == COLOR_CYAN))
            {
                addstr("The game is over - the player has won, but for now the victory isn't coded, so exiting!");
                getch();
                exit(1);
            }
            else if ((armycolor == COLOR_RED) || (armycolor == COLOR_MAGENTA))
            {
                addstr("The game is over - the player has lost, but for now the defeat isn't coded, so exiting!");
                getch();
                exit(1);
            }
            else
            {
                addstr("The civil war has ended and the player has neither won nor lost, but for now the defeat isn't coded, so exiting!");
                getch();
                exit(1);
            }
        }
        else
        {
            int armycolor = -1, playerwins = 0, playerlosses = 0;
            
            for (int a = 0; a < revolutionary_armies.size(); a++)
            {
                armycolor = get_army_alignment_color(a);
                if ((armycolor == COLOR_GREEN) || (armycolor == COLOR_CYAN))
                    playerwins++;
                else if ((armycolor == COLOR_RED) || (armycolor == COLOR_MAGENTA))
                    playerlosses++;
            }
            
            if (playerwins == revolutionary_armies.size())
            {
                addstr("The game is determined - the player has won, but for now the victory isn't coded, so exiting!");
                getch();
                exit(1);
            }
            else if (playerlosses == revolutionary_armies.size())
            {
                addstr("The game is determined - the player has lost, but for now the victory isn't coded, so exiting!");
                getch();
                exit(1);
            }
            else
            {
                //Revolutionary armies lose strength modifiers toward zero with time, forcing the player to keep acting on their behalf.
                for (int a = 0; a < revolutionary_armies.size(); a++)
                    revolutionary_armies[a]->strength = (revolutionary_armies[a]->strength * 944) / 1000;
            }
        }
    }
   
    TVRecordMonth();
}

/* rename various buildings according to the new laws */
void updateworld_laws(short *law,short *oldlaw)
{
   // NOTE: make sure to keep code here matching code in initlocation() in locations.cpp for when names are changed
   if(((law[   LAW_POLICEBEHAVIOR]==-2&&law[   LAW_DEATHPENALTY]==-2)||
       (oldlaw[LAW_POLICEBEHAVIOR]==-2&&oldlaw[LAW_DEATHPENALTY]==-2))&&
      (law[LAW_POLICEBEHAVIOR]   !=    oldlaw[LAW_POLICEBEHAVIOR]||
       law[LAW_DEATHPENALTY  ]   !=    oldlaw[LAW_DEATHPENALTY  ]))
      for(int l=0;l<len(location);l++)
         if(location[l]->type==SITE_GOVERNMENT_POLICESTATION) // Police Station or Death Squad HQ?
            initlocation(*location[l]);
   
   if((law[LAW_DEATHPENALTY]==-2||oldlaw[LAW_DEATHPENALTY]==-2)&&
      law[LAW_DEATHPENALTY]  !=  oldlaw[LAW_DEATHPENALTY])
      for(int l=0;l<len(location);l++)
         if(location[l]->type==SITE_GOVERNMENT_COURTHOUSE) // Courthouse or judge hall?
            initlocation(*location[l]);
   
   if((law[LAW_FREESPEECH]==-2||oldlaw[LAW_FREESPEECH]==-2)&&
      law[LAW_FREESPEECH]  !=  oldlaw[LAW_FREESPEECH])
      for(int l=0;l<len(location);l++)
         if(location[l]->type==SITE_GOVERNMENT_FIRESTATION) // Fire station or Fireman HQ?
            initlocation(*location[l]);
   
   if((law[LAW_PRISONS]==-2||oldlaw[LAW_PRISONS]==-2)&&
      law[LAW_PRISONS]  !=  oldlaw[LAW_PRISONS])
      for(int l=0;l<len(location);l++)
         if(location[l]->type==SITE_GOVERNMENT_PRISON) // Prison or re-ed camp?
            initlocation(*location[l]);
   
   if((law[LAW_NUCLEARPOWER]==2||oldlaw[LAW_NUCLEARPOWER]==2)&&
      law[LAW_NUCLEARPOWER] !=  oldlaw[LAW_NUCLEARPOWER])
      for(int l=0;l<len(location);l++)
         if(location[l]->type==SITE_INDUSTRY_NUCLEAR) // Nuclear Power Plant, or Nuclear Waste Center?
            initlocation(*location[l]);
   
   if(((law[   LAW_PRIVACY]==-2&&law[   LAW_POLICEBEHAVIOR]==-2)||
       (oldlaw[LAW_PRIVACY]==-2&&oldlaw[LAW_POLICEBEHAVIOR]==-2))&&
      (law[LAW_PRIVACY       ]!=oldlaw[LAW_PRIVACY       ]||
       law[LAW_POLICEBEHAVIOR]!=oldlaw[LAW_POLICEBEHAVIOR]))
      for(int l=0;l<len(location);l++)
         if(location[l]->type==SITE_GOVERNMENT_INTELLIGENCEHQ) // Intelligence HQ or ministry of love?
            initlocation(*location[l]);
   
   if((law[LAW_MILITARY]==-2||oldlaw[LAW_MILITARY]==-2)&&
      law[LAW_MILITARY]  !=  oldlaw[LAW_MILITARY])
      for(int l=0;l<len(location);l++)
         if(location[l]->type==SITE_GOVERNMENT_ARMYBASE) // Army Base or Ministry of Peace?
            initlocation(*location[l]);
   
   if((law[LAW_GUNCONTROL]==2||oldlaw[LAW_GUNCONTROL]==2)&&
      law[LAW_GUNCONTROL] !=  oldlaw[LAW_GUNCONTROL])
      for(int l=0;l<len(location);l++)
         if(location[l]->type==SITE_BUSINESS_PAWNSHOP) // Do they mention guns in the title?
            initlocation(*location[l]);
   
   if(((law[   LAW_CORPORATE]==-2&&law[   LAW_TAX]==-2)||
       (oldlaw[LAW_CORPORATE]==-2&&oldlaw[LAW_TAX]==-2))&&
      (law[LAW_CORPORATE]   !=    oldlaw[LAW_CORPORATE]||
       law[LAW_TAX      ]   !=    oldlaw[LAW_TAX      ]))
      for(int l=0;l<len(location);l++)
         if(location[l]->type==SITE_CORPORATE_HOUSE) // CEO house or CEO Castle?
            initlocation(*location[l]);
   
   if((law[LAW_DRUGS]==2||oldlaw[LAW_DRUGS]==2)&&
      law[LAW_DRUGS] !=  oldlaw[LAW_DRUGS])
      for(int l=0;l<len(location);l++)
         if(location[l]->type==SITE_BUSINESS_CRACKHOUSE  // Crack House, or Recreational Drugs Center?
            &&!location[l]->lcs_renting()) // Only rename locations not under LCS control, to avoid switching names around under the player
            initlocation(*location[l]);
}


/* alters lobby influence for each creature type based on what creature types are available to spawn */
void monthly_adjust_lobby_influence_by_laws()
{
   int i = 0;
   for (i = 0; i < CREATURENUM; i++)
      adjust_lobby_influence(i, -1);
   
   
   //Creatures that can't appear don't force the laws back to make them appear
   if (law[LAW_LABOR] == 2)
      adjust_lobby_influence(CREATURE_WORKER_FACTORY_NONUNION, 4);
   if (law[LAW_LABOR] > -1)
      adjust_lobby_influence(CREATURE_WORKER_FACTORY_CHILD, 4);
   if (law[LAW_LABOR] < 0)
      adjust_lobby_influence(CREATURE_WORKER_FACTORY_UNION, -4);
   if ((law[LAW_POLICEBEHAVIOR] > -2) || (law[LAW_DEATHPENALTY] > -2))
      adjust_lobby_influence(CREATURE_DEATHSQUAD, 4);
   if (law[LAW_PRISONS] > -2)
      adjust_lobby_influence(CREATURE_EDUCATOR, 4);
   if (law[LAW_POLICEBEHAVIOR] > 1)
      adjust_lobby_influence(CREATURE_GANGUNIT, 4);
   if ((law[LAW_POLLUTION] > -2) && (law[LAW_NUCLEARPOWER] > -2))
      adjust_lobby_influence(CREATURE_MUTANT, 4);
   if (endgamestate == ENDGAME_CCS_DEFEATED)
   {
      adjust_lobby_influence(CREATURE_CCS_VIGILANTE, 4);
      adjust_lobby_influence(CREATURE_CCS_ARCHCONSERVATIVE, 4);
      adjust_lobby_influence(CREATURE_CCS_MOLOTOV, 4);
      adjust_lobby_influence(CREATURE_CCS_SNIPER, 4);
   }
   if ((law[LAW_AMERINDIANS] == -2) && (law[LAW_DEATHPENALTY] == -2))
      adjust_lobby_influence(CREATURE_AMERINDIAN_CITIZEN, -4);
   if (law[LAW_AMERINDIANS] == -2)
      adjust_lobby_influence(CREATURE_AMERINDIAN_POLICE, -4);
   if ((law[LAW_AMERINDIANS] == -2) && (law[LAW_RELIGION] == -2))
      adjust_lobby_influence(CREATURE_AMERINDIAN_SHAMAN, -4);
   if (law[LAW_NUCLEARPOWER] > -2)
      adjust_lobby_influence(CREATURE_POWERSOLDIER, 3);
   if (law[LAW_SUPERHUMANS] < 2)
      adjust_lobby_influence(CREATURE_POWERSOLDIER, -3);
   if (terra_vitae_health <= 0)
   {
      adjust_lobby_influence(CREATURE_TERRAVITAE_AGENT, -4);
      adjust_lobby_influence(CREATURE_TERRAVITAE_LEADER, -4);
      adjust_lobby_influence(CREATURE_TERRAVITAE_SPOUSE, -4);
      adjust_lobby_influence(CREATURE_TERRAVITAE_STUDENT, -4);
   }
   //Superheroes and supercriminals don't get any because their appearance is when laws are extreme on both sides!
   if (necstate <= NEC_DORMANT)
   {
      adjust_lobby_influence(CREATURE_SUPERMINION, 4);
      adjust_lobby_influence(CREATURE_SUPERVILLAIN, 4);
   }
}


void army_combat(int attacker, int defender)
{
    int astrength = find_army_strength(attacker);
    int dstrength = find_army_strength(defender);
    int combatroll = astrength + LCSrandom(20) + LCSrandom(20) - (dstrength + LCSrandom(20) + LCSrandom(20));
    int territorychange = 0;
    
    newsstoryst *CivilWarStory = new newsstoryst;
    CivilWarStory->type = NEWSSTORY_CIVILWAR_BATTLE;
    
    strcpy(CivilWarStory->AttackerArmyName, revolutionary_armies[attacker]->Name);
    strcpy(CivilWarStory->DefenderArmyName, revolutionary_armies[defender]->Name);
    
    
    if (combatroll > 30)
    {
        CivilWarStory->positive = 2;
        if (dstrength > 0)
        {
            revolutionary_armies[defender]->strength -= (LCSrandom(12) + LCSrandom(12));
            revolutionary_armies[attacker]->strength += (LCSrandom(4) + LCSrandom(4));
            CivilWarStory->politics_level = 0;
        }
        else
        {
            territorychange = min_int(LCSrandom(8) + LCSrandom(8), revolutionary_armies[defender]->mapcoverage);
            CivilWarStory->politics_level = 1;
            CivilWarStory->violence_level = territorychange;
        }
    }
    else if (combatroll > 10)
    {
        CivilWarStory->positive = 1;
        if (dstrength > 0)
        {
            revolutionary_armies[defender]->strength -= (LCSrandom(6) + LCSrandom(6));
            revolutionary_armies[attacker]->strength += (LCSrandom(2) + LCSrandom(2));
            CivilWarStory->politics_level = 0;
        }
        else
        {
            territorychange = min_int(LCSrandom(4) + LCSrandom(4), revolutionary_armies[defender]->mapcoverage);
            CivilWarStory->politics_level = 1;
            CivilWarStory->violence_level = territorychange;
        }
    }
    else if (combatroll < -30)
    {
        CivilWarStory->positive = -2;
        if (astrength > 0)
        {
            revolutionary_armies[attacker]->strength -= (LCSrandom(12) + LCSrandom(12));
            revolutionary_armies[defender]->strength += (LCSrandom(4) + LCSrandom(4));
            CivilWarStory->politics_level = 0;
        }
        else
        {
            territorychange = min_int(LCSrandom(8) + LCSrandom(8), revolutionary_armies[attacker]->mapcoverage);
            CivilWarStory->politics_level = 1;
            CivilWarStory->violence_level = territorychange;
        }
    }
    else if (combatroll < -10)
    {
        CivilWarStory->positive = -1;
        if (astrength > 0)
        {
            revolutionary_armies[attacker]->strength -= (LCSrandom(6) + LCSrandom(6));
            revolutionary_armies[defender]->strength += (LCSrandom(2) + LCSrandom(2));
            CivilWarStory->politics_level = 0;
        }
        else
        {
            territorychange = min_int(LCSrandom(8) + LCSrandom(8), revolutionary_armies[attacker]->mapcoverage);
            CivilWarStory->politics_level = 1;
            CivilWarStory->violence_level = territorychange;
        }
    }
    else // -10 <= combatroll <= 10
    {
        CivilWarStory->positive = 0;
        CivilWarStory->politics_level = 0;
        revolutionary_armies[attacker]->strength -= (LCSrandom(6) + LCSrandom(6));
        revolutionary_armies[defender]->strength -= (LCSrandom(6) + LCSrandom(6));
    }
    
    newsstory.push_back(CivilWarStory);
    
    
    if (combatroll > 0)
    {
        for (int l = 0; l < location.size(); l++)
        {
            if (location[l]->army_controller == defender)
            {
                if (LCSrandom(revolutionary_armies[defender]->mapcoverage) < territorychange)
                {
                    newsstoryst *CityCaptureStory = new newsstoryst;
                    CityCaptureStory->type = NEWSSTORY_CIVILWAR_CITYCAPTURED;
                    strcpy(CityCaptureStory->AttackerArmyName, revolutionary_armies[attacker]->Name);
                    strcpy(CityCaptureStory->DefenderArmyName, revolutionary_armies[defender]->Name);
                    CityCaptureStory->loc = l;
                    newsstory.push_back(CityCaptureStory);
                    location[l]->army_controller = attacker;
                }
            }
        }
        
        //Territory changes hands now, now that cities have been marked.
        revolutionary_armies[attacker]->mapcoverage += territorychange;
        revolutionary_armies[defender]->mapcoverage -= territorychange;
        
        if (revolutionary_armies[defender]->mapcoverage == 0)
        {
            newsstoryst *ArmyDefeatedStory = new newsstoryst;
            ArmyDefeatedStory->type = NEWSSTORY_CIVILWAR_ARMYVANQUISHED;
            strcpy(ArmyDefeatedStory->AttackerArmyName, revolutionary_armies[attacker]->Name);
            strcpy(ArmyDefeatedStory->DefenderArmyName, revolutionary_armies[defender]->Name);
            newsstory.push_back(ArmyDefeatedStory);
        }
    }
    else
    {
        for (int l = 0; l < location.size(); l++)
        {
            if (location[l]->army_controller == attacker)
            {
                if (LCSrandom(revolutionary_armies[attacker]->mapcoverage) < territorychange)
                {
                    newsstoryst *CityCaptureStory = new newsstoryst;
                    CityCaptureStory->type = NEWSSTORY_CIVILWAR_CITYCAPTURED;
                    strcpy(CityCaptureStory->AttackerArmyName, revolutionary_armies[defender]->Name);
                    strcpy(CityCaptureStory->DefenderArmyName, revolutionary_armies[attacker]->Name);
                    CityCaptureStory->loc = l;
                    newsstory.push_back(CityCaptureStory);
                    location[l]->army_controller = defender;
                }
            }
        }
        
        //Territory changes hands now, now that cities have been marked.
        revolutionary_armies[defender]->mapcoverage += territorychange;
        revolutionary_armies[attacker]->mapcoverage -= territorychange;
        
        if ((revolutionary_armies[attacker]->mapcoverage == 0) && (revolutionary_armies[attacker]->strength <= 0))
        {
            newsstoryst *ArmyDefeatedStory = new newsstoryst;
            ArmyDefeatedStory->type = NEWSSTORY_CIVILWAR_ARMYVANQUISHED;
            strcpy(ArmyDefeatedStory->AttackerArmyName, revolutionary_armies[defender]->Name);
            strcpy(ArmyDefeatedStory->DefenderArmyName, revolutionary_armies[attacker]->Name);
            ArmyDefeatedStory->siegetype = attacker;
            newsstory.push_back(ArmyDefeatedStory);
        }
    }
    
    
    //News story for army defeated!
    //If an army is reduced to zero, it is defeated!
    
    
    
    
    
}
