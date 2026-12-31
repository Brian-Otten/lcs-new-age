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

//TODO: Log the monthly report? --Addictgamer

/* monthly - reports the guardian's power to the player */
void guardianupdate(char size, int power)
{
   music.play(MUSIC_NEWSPAPER);
   erase();

   set_color(COLOR_WHITE,COLOR_BLACK,0);
   move(5,2);
   if(size)
   {
      addstr("The monthly Liberal Guardian newspaper", gamelog);
   }
   else
   {
      addstr("The monthly Liberal Guardian online newsletter", gamelog);
   }

   addstr(" is published.", gamelog);
   gamelog.newline();

   move(7,2);
   if(power<0)
   {
      addstr("The only readers are Conservatives, who seem to think it's funny.", gamelog);
   }
   else if(power==0)
   {
      addstr("Unfortunately, nobody seems interested.", gamelog);
   }
   else if(power<5)
   {
      addstr("Very few people seem to be interested.", gamelog);
   }
   else if(power<50)
   {
      addstr("A fair number of people are reading it.", gamelog);
   }
   else if(power<100)
   {
      addstr("Many people are reading it.", gamelog);
   }
   else if(power<250)
   {
      addstr("The response is very strong. People are changing their minds.", gamelog);
   }
   else
   {
      addstr("The response is electric. Everyone is talking about this month's ", gamelog);
      move(8,2);
      addstr("Liberal Guardian.",  gamelog);
   }
   gamelog.nextMessage();

   getkey();

   return;
}



/* monthly - lets the player choose a special edition for the guardian */
int choosespecialedition(char &clearformess)
{
   //Temporary, maybe put special edition definition into an xml file. -XML
	static const string document_types[] =
	{  // This list MUST be in alphabetical order for binary_search() to work right
      "LOOT_AMRADIOFILES",
      "LOOT_CABLENEWSFILES",
      "LOOT_CCS_BACKERLIST",
      "LOOT_CEOLOVELETTERS",
      "LOOT_CEOPHOTOS",
      "LOOT_CEOTAXPAPERS",
      "LOOT_CHURCHFILES", //Terra Vitae loot
      "LOOT_CORPFILES",
      "LOOT_INTHQDISK",
      "LOOT_JUDGEFILES",
      "LOOT_MAFIAFILES", //Terra Vitae loot
      "LOOT_MAFIAPHOTOS", //Terra Vitae loot
      "LOOT_NEC_REPORTS", //Terra Vitae loot
      "LOOT_POLICERECORDS",
      "LOOT_PRISONFILES",
      "LOOT_RESEARCHFILES",
      "LOOT_SECRETDOCUMENTS",
      "LOOT_TERRAVITAESECRETS" //Terra Vitae loot
	};
	static const vector<string> dox(document_types,document_types+len(document_types));

   int page=0;

   //char havetype[LOOTNUM];
   //for(int l=0;l<LOOTNUM;l++)havetype[l]=0;
   vector<bool> havetype(len(loottype),false);
   vector<int> loottypeindex;
   

   //FIND ALL LOOT TYPES
   for(int loc=0;loc<len(location);loc++)
   {
      if(location[loc]->renting==RENTING_NOCONTROL) continue;

      consolidateloot(location[loc]->loot);
      for(int l=0;l<len(location[loc]->loot);l++)
      {
         if(!location[loc]->loot[l]->is_loot()) continue;
         if(!binary_search(dox.begin(),dox.end(),location[loc]->loot[l]->get_itemtypename())) continue;

         if(!havetype[getloottype(location[loc]->loot[l]->get_itemtypename())])
         {
            loottypeindex.push_back(getloottype(location[loc]->loot[l]->get_itemtypename()));
            havetype[getloottype(location[loc]->loot[l]->get_itemtypename())]=true;
         }
      }
   }
   for(int sq=0;sq<len(squad);sq++)
   {
      consolidateloot(squad[sq]->loot);
      for(int l=0;l<len(squad[sq]->loot);l++)
      {
         if(!squad[sq]->loot[l]->is_loot()) continue;
         if(!binary_search(dox.begin(),dox.end(),squad[sq]->loot[l]->get_itemtypename())) continue;

         if(!havetype[getloottype(squad[sq]->loot[l]->get_itemtypename())])
         {
            loottypeindex.push_back(getloottype(squad[sq]->loot[l]->get_itemtypename()));
            havetype[getloottype(squad[sq]->loot[l]->get_itemtypename())]=true;
         }
      }
   }

   if(!len(loottypeindex)) return -1;

   clearformess=1;

   //PICK ONE
   while(true)
   {
      music.play(MUSIC_NEWSPAPER);
      erase();

      set_color(COLOR_WHITE,COLOR_BLACK,0);
      move(0,0);
      addstr("Do you want to run a special edition?");

      int x=1,y=10;
      char str[200];

      for(int l=page*18;l<len(loottypeindex)&&l<page*18+18;l++)
      {
         str[0]=l-page*18+'A';
         str[1]='\x0';
         strcat(str," - ");
         strcat(str,loottype[loottypeindex[l]]->get_name());

         move(y,x);
         addstr(str);

         x+=26;
         if(x>53) x=1,y++;
      }

      //PAGE UP
      if(page>0)
      {
         move(17,1);
         addprevpagestr();
      }
      //PAGE DOWN
      if((page+1)*18<len(loottype))
      {
         move(17,53);
         addnextpagestr();
      }

      move(24,1);
      addstr("Enter - Not in this month's Liberal Guardian");

      int c=getkey();

      if(c>='a'&&c<='r')
      {
         int slot=c-'a'+page*18;

         if(slot>=0&&slot<len(loottypeindex))
         {
            //DELETE THE ITEM
            for(int loc=0;loc<len(location);loc++)
            {
               if(location[loc]->renting==RENTING_NOCONTROL) continue;

               for(int l=0;l<len(location[loc]->loot);l++)
               {
                  if(!location[loc]->loot[l]->is_loot()) continue;

                  if(getloottype(location[loc]->loot[l]->get_itemtypename())==loottypeindex[slot])
                  {
                     location[loc]->loot[l]->decrease_number(1);
                     if(location[loc]->loot[l]->empty())
                     	delete_and_remove(location[loc]->loot,l);
                     return loottypeindex[slot];
                  }
               }
            }
            for(int sq=0;sq<len(squad);sq++)
            {
               for(int l=0;l<len(squad[sq]->loot);l++)
               {
                  if(!squad[sq]->loot[l]->is_loot()) continue;

                  if(getloottype(squad[sq]->loot[l]->get_itemtypename())==loottypeindex[slot])
                  {
                     squad[sq]->loot[l]->decrease_number(1);
                     if(squad[sq]->loot[l]->empty())
                        delete_and_remove(squad[sq]->loot,l);
                     return loottypeindex[slot];
                  }
               }
            }

            //WHOOPS!
            return loottypeindex[slot];
         }
      }

      if(c=='x'||c==ENTER||c==ESC||c==SPACEBAR) return -1;

      //PAGE UP
      if((c==interface_pgup||c==KEY_UP||c==KEY_LEFT)&&page>0) page--;
      //PAGE DOWN
      if((c==interface_pgdn||c==KEY_DOWN||c==KEY_RIGHT)&&(page+1)*18<len(loottype)) page++;

   }

   return -1;
}



/* monthly - guardian - prints liberal guardian special editions */
void printnews(short li,short newspaper)
{
   //Movie setup
   int i, j, k;
   int genrelist[GENRENUM];
   int protagonistlist[VIEWNUM];
   int settinglist[VIEWNUM];
   
   for (i = 0; i < GENRENUM; i++)
      genrelist[i] = 0;
   for (i = 0; i < VIEWNUM; i++)
   {
      protagonistlist[i] = 0;
      settinglist[i] = 0;
   }
   
   //LCS is always involved
   protagonistlist[VIEW_LIBERALCRIMESQUAD] = 1;
   protagonistlist[VIEW_LIBERALCRIMESQUADPOS] = 1;
   //As is freedom of the press
   protagonistlist[VIEW_FREESPEECH] = 1;
   settinglist[VIEW_FREESPEECH] = 1;
   
   
   music.play(MUSIC_NEWSPAPER);
   if(law[LAW_FREESPEECH]==-2)
      offended_firemen++;
    faction_army_weakening(SIEGE_FIREMEN, 1);
   erase();
   set_color(COLOR_WHITE,COLOR_BLACK,1);

   if(loottype[li]->get_idname()=="LOOT_CEOPHOTOS") // Tmp -XML
   {
      move(6,1);
      addstr("The Liberal Guardian runs a story featuring photos of a major CEO ", gamelog);
      move(7,1);
      change_public_opinion(VIEW_LIBERALCRIMESQUAD,10);
      change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,10);
      switch(LCSrandom(10))
      {
         case 0:
            addstr("engaging in lewd behavior with animals.", gamelog);
            change_public_opinion(VIEW_ANIMALRESEARCH,15);
            genrelist[GENRE_MONSTER] += 1;
            genrelist[GENRE_PORNOGRAPHY] += 1;
            break;
         case 1:addstr("digging up graves and sleeping with the dead.", gamelog);
            genrelist[GENRE_HORROR] += 1;
            genrelist[GENRE_PORNOGRAPHY] += 1;
            break;
         case 2:
            addstr("participating in a murder.", gamelog);
            change_public_opinion(VIEW_POLICEBEHAVIOR,15);
            change_public_opinion(VIEW_JUSTICES,10);
            genrelist[GENRE_MYSTERY] += 1;
            settinglist[VIEW_JUSTICES] += 1;
            break;
         case 3:
            addstr("engaging in heavy bondage.  A cucumber was involved in some way.", gamelog);
            genrelist[GENRE_MARTIALARTS] += 1;
            genrelist[GENRE_PORNOGRAPHY] += 1;
            break;
         case 4:
            addstr("tongue-kissing an infamous dictator.", gamelog);
            genrelist[GENRE_SPY] += 1;
            genrelist[GENRE_PORNOGRAPHY] += 1;
            break;
         case 5:
            addstr("making out with an FDA official overseeing the CEO's products.", gamelog);
            change_public_opinion(VIEW_GENETICS,10);
            change_public_opinion(VIEW_POLLUTION,10);
            genrelist[GENRE_DISASTER] += 1;
            genrelist[GENRE_PORNOGRAPHY] += 1;
            settinglist[VIEW_POLICEBEHAVIOR] += 1;
            protagonistlist[VIEW_GENETICS]++;
            settinglist[VIEW_POLLUTION]++;
            break;
         case 6:
            addstr("castrating himself.", gamelog);
            genrelist[GENRE_PORNOGRAPHY]++;
            break;
         case 7:
            addstr("waving a Nazi flag at a supremacist rally.", gamelog);
            settinglist[VIEW_CIVILRIGHTS]++;
            genrelist[GENRE_SPY]++;
            genrelist[GENRE_SUPERHERO]++;
            break;
         case 8:
            addstr("torturing an employee with a hot iron.", gamelog);
            genrelist[GENRE_HORROR]++;
            genrelist[GENRE_MARTIALARTS]++;
            change_public_opinion(VIEW_SWEATSHOPS,10);
            break;
         case 9:
            addstr("playing with feces and urine.", gamelog);
            genrelist[GENRE_PORNOGRAPHY]++;
            break;
      }
      gamelog.newline();
      move(9,1);
      addstr("The major networks and publications take it up and run it for weeks.", gamelog);
      gamelog.newline();

      change_public_opinion(VIEW_CEOSALARY,50);
      change_public_opinion(VIEW_CORPORATECULTURE,50);
      protagonistlist[VIEW_CEOSALARY] += 2;
      settinglist[VIEW_CORPORATECULTURE] += 2;
       
       if (faction_movie_victory(NEWSSTORY_FACTIONDEFEAT_CORPORATIONS) <= 0)
       {
           offended_corps++;
           faction_army_weakening(SIEGE_CORPORATE, 1);
           move(10,1);
           addstr("This is bound to get the Corporations a little riled up.", gamelog);
           gamelog.nextMessage();
       }
       else if (offended_corps > 1)
           offended_corps--;
   }
   else if(loottype[li]->get_idname()=="LOOT_CEOLOVELETTERS")
   {
      move(6,1);
      addstr("The Liberal Guardian runs a story featuring love letters from a major CEO ", gamelog);
      move(7,1);
      change_public_opinion(VIEW_LIBERALCRIMESQUAD,10);
      change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,10);
      genrelist[GENRE_ROMANCE]++;
      switch(LCSrandom(9))
      {
         case 0:
            addstr("addressed to his pet dog.  Yikes.", gamelog);
            change_public_opinion(VIEW_ANIMALRESEARCH,15);
            genrelist[GENRE_COMEDY]++;
            genrelist[GENRE_HORROR]++;
            genrelist[GENRE_MONSTER]++;
            protagonistlist[VIEW_ANIMALRESEARCH]++;
            break;
         case 1:
            addstr("to the judge that acquit him in a corruption trial.", gamelog);
            change_public_opinion(VIEW_JUSTICES,15);
            settinglist[VIEW_JUSTICES]++;
            genrelist[GENRE_MYSTERY]++;
            break;
         case 2:
            addstr("to an illicit gay lover.", gamelog);
            change_public_opinion(VIEW_GAY,15);
            protagonistlist[VIEW_GAY]++;
            break;
         case 3:
            addstr("to himself.  They're very steamy.", gamelog);
            genrelist[GENRE_COMEDY]++;
            genrelist[GENRE_HORROR]++;
            break;
         case 4:
            addstr("implying that he has enslaved his houseservants.", gamelog);
            change_public_opinion(VIEW_SWEATSHOPS,10);
            settinglist[VIEW_CIVILRIGHTS]++;
            genrelist[GENRE_HORROR]++;
            genrelist[GENRE_MYSTERY]++;
            genrelist[GENRE_WESTERN]++;
            break;
         case 5:
            addstr("to the FDA official overseeing the CEO's products.", gamelog);
            change_public_opinion(VIEW_GENETICS,10);
            change_public_opinion(VIEW_POLLUTION,10);
            settinglist[VIEW_POLICEBEHAVIOR] += 1;
            protagonistlist[VIEW_GENETICS]++;
            settinglist[VIEW_POLLUTION]++;
            break;
         case 6:
            addstr("that seem to touch on every fetish known to man.", gamelog);
            genrelist[GENRE_PORNOGRAPHY]++;
            break;
         case 7:
            addstr("promising someone company profits in exchange for sexual favors.", gamelog);
            genrelist[GENRE_DRAMA]++;
            protagonistlist[VIEW_WOMEN]++;
            break;
         case 8:
            addstr("demanding sexual favors from a Terra Vitae activist.", gamelog);
            change_public_opinion(VIEW_TERRAVITAE, 20);
            genrelist[GENRE_DRAMA]++;
            genrelist[GENRE_SPY]++;
            genrelist[GENRE_SUPERHERO]++;
            protagonistlist[VIEW_WOMEN]++;
            protagonistlist[VIEW_TERRAVITAE] += 2;
            settinglist[VIEW_WOMEN]++;
            break;
      }
      gamelog.newline();
      move(9,1);
      addstr("The major networks and publications take it up and run it for weeks.", gamelog);
      gamelog.newline();

      change_public_opinion(VIEW_CEOSALARY,50);
      change_public_opinion(VIEW_CORPORATECULTURE,50);
      settinglist[VIEW_CEOSALARY] += 2;
      protagonistlist[VIEW_CORPORATECULTURE] += 1;
      settinglist[VIEW_CORPORATECULTURE] += 1;
       
       if (faction_movie_victory(NEWSSTORY_FACTIONDEFEAT_CORPORATIONS) <= 0)
       {
           offended_corps++;
           faction_army_weakening(SIEGE_CORPORATE, 1);
           move(10,1);
           addstr("This is bound to get the Corporations a little riled up.", gamelog);
           gamelog.nextMessage();
       }
       else if (offended_corps > 1)
           offended_corps--;
   }
   else if(loottype[li]->get_idname()=="LOOT_CEOTAXPAPERS")
   {
      move(6,1);
      addstr("The Liberal Guardian runs a story featuring a major CEO's tax papers ", gamelog);
      move(7,1);
      change_public_opinion(VIEW_LIBERALCRIMESQUAD,10);
      change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,10);
      genrelist[GENRE_COMEDY]++;
      switch(LCSrandom(1))
      {
         default:
            addstr("showing that he has engaged in consistent tax evasion.", gamelog);
            change_public_opinion(VIEW_TAXES,25);
            protagonistlist[VIEW_TAXES]++;
            settinglist[VIEW_TAXES]++;
            break;
      }
      gamelog.newline();
      move(9,1);
      addstr("The major networks and publications take it up and run it for weeks.", gamelog);
      gamelog.newline();

      change_public_opinion(VIEW_CEOSALARY,50);
      change_public_opinion(VIEW_CORPORATECULTURE,50);
      protagonistlist[VIEW_CEOSALARY] += 2;
      settinglist[VIEW_CORPORATECULTURE] += 2;
       
       if (faction_movie_victory(NEWSSTORY_FACTIONDEFEAT_CORPORATIONS) <= 0)
       {
           offended_corps++;
           faction_army_weakening(SIEGE_CORPORATE, 1);
           move(10,1);
           addstr("This is bound to get the Corporations a little riled up.", gamelog);
           gamelog.nextMessage();
       }
       else if (offended_corps > 1)
           offended_corps--;
   }
   else if(loottype[li]->get_idname()=="LOOT_CORPFILES")
   {
      move(6,1);
      addstr("The Liberal Guardian runs a story featuring Corporate files ", gamelog);
      move(7,1);
      // genrelist[GENRE_ACTION]++;

      change_public_opinion(VIEW_LIBERALCRIMESQUAD,newspaper*10);
      change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,newspaper*10);
      genrelist[GENRE_NOIR]++;
      switch(LCSrandom(8))
      {
         case 0:
            addstr("describing a genetic monster created in a lab.", gamelog);
            change_public_opinion(VIEW_GENETICS,50);
            genrelist[GENRE_HORROR]++;
            genrelist[GENRE_MONSTER]++;
            genrelist[GENRE_SCIFI]++;
            genrelist[GENRE_SUPERHERO]++;
            settinglist[VIEW_GENETICS] += 2;
            break;
         case 1:
            addstr("with a list of gay employees entitled \"Homo-workers\".", gamelog);
            change_public_opinion(VIEW_GAY,50);
            genrelist[GENRE_DRAMA]++;
            settinglist[VIEW_GAY] += 2;
            break;
         case 2:
            addstr("containing a memo: \"Terminate the pregnancy, I terminate you.\"", gamelog);
            change_public_opinion(VIEW_SEXUALFREEDOM,50);
            genrelist[GENRE_MYSTERY]++;
            genrelist[GENRE_MONSTER]++;
            genrelist[GENRE_SCIFI]++;
            genrelist[GENRE_SPY]++;
            protagonistlist[VIEW_SEXUALFREEDOM] += 2;
            break;
         case 3:
            addstr("cheerfully describing foreign corporate sweatshops.", gamelog);
            change_public_opinion(VIEW_SWEATSHOPS,50);
            genrelist[GENRE_SPY]++;
            genrelist[GENRE_WAR]++;
            genrelist[GENRE_SPACEOPERA]++;
            settinglist[VIEW_SWEATSHOPS] += 2;
            break;
         case 4:
            addstr("describing an intricate tax scheme.", gamelog);
            change_public_opinion(VIEW_TAXES,50);
            genrelist[GENRE_COMEDY]++;
            genrelist[GENRE_SPY]++;
            settinglist[VIEW_TAXES] += 2;
            break;
         case 5:
            addstr("describing a plan to log a national park.", gamelog);
            change_public_opinion(VIEW_BIODIVERSITY, 50);
            genrelist[GENRE_ADVENTURE]++;
            genrelist[GENRE_DISASTER]++;
            genrelist[GENRE_WESTERN]++;
            settinglist[VIEW_BIODIVERSITY] += 2;
            break;
         case 6:
            addstr("planning the murder of a Terra Vitae activist.", gamelog);
            change_public_opinion(VIEW_TERRAVITAE, 50);
            genrelist[GENRE_NOIR]++;
            genrelist[GENRE_SPY]++;
            genrelist[GENRE_SUPERHERO]++;
            protagonistlist[VIEW_TERRAVITAE] += 2;
            break;
         case 7:
            addstr("documenting the results of a secret supervillain creation program.", gamelog);
            change_public_opinion(VIEW_SUPERHUMANS, 50);
            genrelist[GENRE_SUPERHERO]++;
            settinglist[VIEW_SUPERHUMANS] += 2;
            break;
      }
      gamelog.newline();
      move(9,1);
      addstr("The major networks and publications take it up and run it for weeks.", gamelog);
      gamelog.newline();

      change_public_opinion(VIEW_CEOSALARY,50);
      change_public_opinion(VIEW_CORPORATECULTURE,50);
      protagonistlist[VIEW_CEOSALARY]++;
      settinglist[VIEW_CORPORATECULTURE] += 3;
       
       if (faction_movie_victory(NEWSSTORY_FACTIONDEFEAT_CORPORATIONS) <= 0)
       {
           offended_corps++;
           faction_army_weakening(SIEGE_CORPORATE, 1);
           move(10,1);
           addstr("This is bound to get the Corporations a little riled up.", gamelog);
           gamelog.nextMessage();
       }
       else if (offended_corps > 1)
           offended_corps--;
   }
   else if(loottype[li]->get_idname()=="LOOT_CCS_BACKERLIST")
   {
      move(5,1);
      addstr("The Liberal Guardian runs more than one thousand pages of documents about ", gamelog);
      gamelog.newline();
      move(6,1);
      addstr("the CCS organization, also revealing in extreme detail the names and ", gamelog);
      gamelog.newline();
      move(7,1);
      addstr("responsibilities of Conservative Crime Squad sympathizers and supporters", gamelog);
      gamelog.newline();
      move(8,1);
      addstr("in the state and federal governments. Sections precisely document the", gamelog);
      gamelog.newline();
      move(9,1);
      addstr("extensive planning to create an extra-judicial death squad that would be", gamelog);
      gamelog.newline();
      move(10,1);
      addstr("above prosecution, and could hunt down law-abiding Liberals and act", gamelog);
      gamelog.newline();
      move(11,1);
      addstr("as a foil when no other enemies were present to direct public energy", gamelog);
      gamelog.newline();
      move(12,1);
      addstr("against.", gamelog);

      move(14,1);
      addstr("The scandal reaches into the heart of the Conservative leadership in the", gamelog);
      gamelog.newline();
      move(15,1);
      addstr("country, and the full ramifications of this revelation may not be felt", gamelog);
      gamelog.newline();
      move(16,1);
      addstr("for months. One thing is clear, however, from the immediate public reaction", gamelog);
      gamelog.newline();
      move(17,1);
      addstr("toward the revelations, and the speed with which even AM Radio and Cable", gamelog);
      gamelog.newline();
      move(18,1);
      addstr("News denounce the CCS.", gamelog);
      gamelog.newline();

      move(20,1);
      addstr("This is the beginning of the end for the Conservative Crime Squad.", gamelog);
      gamelog.nextMessage();

      change_public_opinion(VIEW_INTELLIGENCE,50);
      change_public_opinion(VIEW_CONSERVATIVECRIMESQUAD,100);
      ccsexposure = CCSEXPOSURE_EXPOSED;
      
      genrelist[GENRE_ACTION] += 1;
      genrelist[GENRE_MARTIALARTS] += 1;
      genrelist[GENRE_SPY] += 2;
      genrelist[GENRE_WESTERN]++;
      protagonistlist[VIEW_LIBERALCRIMESQUAD] += 1;
      protagonistlist[VIEW_LIBERALCRIMESQUADPOS] += 1;
      settinglist[VIEW_INTELLIGENCE] += 2;
      settinglist[VIEW_CONSERVATIVECRIMESQUAD] += 3;
      
   }
   else if(loottype[li]->get_idname()=="LOOT_INTHQDISK"
           || loottype[li]->get_idname()=="LOOT_SECRETDOCUMENTS")
   {
      move(6,1);
      addstr("The Liberal Guardian runs a story featuring CIA and other intelligence files ", gamelog);
      move(7,1);
      
      if (loottype[li]->get_idname()=="LOOT_INTHQDISK")
      {
         genrelist[GENRE_SCIFI]++;
         genrelist[GENRE_SPY]++;
      }
      else
         genrelist[GENRE_SPY]++;

      change_public_opinion(VIEW_LIBERALCRIMESQUAD,10);
      change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,10);
      switch(LCSrandom(10))
      {
         case 0:
            addstr("documenting the overthrow of a government.", gamelog);
            genrelist[GENRE_SPACEOPERA]++;
            genrelist[GENRE_WAR]++;
            settinglist[VIEW_MILITARY]++;
            break;
         case 1:
            addstr("documenting the planned assassination of a Liberal federal judge.", gamelog);
            change_public_opinion(VIEW_JUSTICES,50);
            protagonistlist[VIEW_JUSTICES]++;
            genrelist[GENRE_MYSTERY]++;
            genrelist[GENRE_NOIR]++;
            break;
         case 2:
            addstr("containing private information on innocent citizens.", gamelog);
            genrelist[GENRE_MYSTERY]++;
            break;
         case 3:
            addstr("documenting \"harmful speech\" made by innocent citizens.", gamelog);
            change_public_opinion(VIEW_FREESPEECH,50);
            protagonistlist[VIEW_FREESPEECH] += 2;
            genrelist[GENRE_SCIFI]++;
            genrelist[GENRE_SPACEOPERA]++;
            break;
         case 4:
            addstr("used to keep tabs on gay citizens.", gamelog);
            change_public_opinion(VIEW_GAY,50);
            protagonistlist[VIEW_GAY]++;
            genrelist[GENRE_ROMANCE]++;
            break;
         case 5:
            addstr("documenting the infiltration of a pro-choice group.", gamelog);
            change_public_opinion(VIEW_SEXUALFREEDOM,50);
            protagonistlist[VIEW_SEXUALFREEDOM]++;
            genrelist[GENRE_SCIFI]++;
            break;
         case 6:
            addstr("describing plans for the extermination of Terra Vitae.", gamelog);
            change_public_opinion(VIEW_TERRAVITAE, 50);
            protagonistlist[VIEW_TERRAVITAE]++;
            genrelist[GENRE_SPACEOPERA]++;
            genrelist[GENRE_SUPERHERO]++;
            break;
         case 7:
            addstr("documenting the murders of "+AmerindianName()+" tribal leaders.", gamelog);
            change_public_opinion(VIEW_AMERINDIANS, 50);
            protagonistlist[VIEW_AMERINDIANS] += 2;
            break;
         case 8:
            addstr("describing a secret supervillain creation program.", gamelog);
            change_public_opinion(VIEW_SUPERHUMANS, 50);
            genrelist[GENRE_MONSTER]++;
            genrelist[GENRE_SUPERHERO]++;
            settinglist[VIEW_SUPERHUMANS]++;
            break;
         case 9:
            addstr("describing the \"genetic\" threat posed by the Terra Vitae founder.", gamelog);
            change_public_opinion(VIEW_TERRAVITAE, 50);
            change_public_opinion(VIEW_SEXUALFREEDOM, 50);
            change_public_opinion(VIEW_BIODIVERSITY, 20);
            change_public_opinion(VIEW_GENETICS, 50);
            genrelist[GENRE_SCIFI]++;
            genrelist[GENRE_SUPERHERO]++;
            protagonistlist[VIEW_GENETICS]++;
            protagonistlist[VIEW_SEXUALFREEDOM]++;
            protagonistlist[VIEW_TERRAVITAE] += 2;
            settinglist[VIEW_BIODIVERSITY]++;
            settinglist[VIEW_GENETICS]++;
            settinglist[VIEW_SEXUALFREEDOM]++;
            break;
              }
      gamelog.newline();
      move(9,1);
      addstr("The major networks and publications take it up and run it for weeks.", gamelog);
      gamelog.newline();

      change_public_opinion(VIEW_INTELLIGENCE,50);
      settinglist[VIEW_INTELLIGENCE] += 2;
       
       if (faction_movie_victory(NEWSSTORY_FACTIONDEFEAT_CIA) <= 0)
       {
           offended_cia++;
           faction_army_weakening(SIEGE_CIA, 1);
           move(10,1);
           addstr("This is bound to get the Government a little riled up.", gamelog);
           gamelog.nextMessage();
       }
       else if (offended_cia > 1)
           offended_cia--;
   }
   else if(loottype[li]->get_idname()=="LOOT_POLICERECORDS")
   {
      move(6,1);
      addstr("The Liberal Guardian runs a story featuring police records ", gamelog);
      move(7,1);
      genrelist[GENRE_NOIR]++;

      change_public_opinion(VIEW_LIBERALCRIMESQUAD,10);
      change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,10);
      switch(LCSrandom(8))
      {
         case 0:
            addstr("documenting human rights abuses by the force.", gamelog);
            change_public_opinion(VIEW_TORTURE,15);
            genrelist[GENRE_MARTIALARTS]++;
            genrelist[GENRE_WESTERN]++;
            settinglist[VIEW_JUSTICES]++;
            break;
         case 1:
            addstr("documenting a police torture case.", gamelog);
            change_public_opinion(VIEW_TORTURE,50);
            genrelist[GENRE_MARTIALARTS]++;
            settinglist[VIEW_TORTURE] += 2;
            break;
         case 2:
            addstr("documenting a systematic invasion of privacy by the force.", gamelog);
            change_public_opinion(VIEW_INTELLIGENCE,15);
            settinglist[VIEW_INTELLIGENCE]++;
            break;
         case 3:
            addstr("documenting a forced confession.", gamelog);
            genrelist[GENRE_MYSTERY]++;
            settinglist[VIEW_JUSTICES]++;
            break;
         case 4:
            addstr("documenting widespread corruption in the force.", gamelog);
            genrelist[GENRE_SUPERHERO]++;
            genrelist[GENRE_WESTERN]++;
            break;
         case 5:
            addstr("documenting gladiatorial matches held between prisoners by guards.", gamelog);
            change_public_opinion(VIEW_DEATHPENALTY,50);
            change_public_opinion(VIEW_PRISONS,20);
            genrelist[GENRE_SCIFI]++;
            protagonistlist[VIEW_DEATHPENALTY] += 2;
            settinglist[VIEW_PRISONS]++;
            break;
         case 6:
            addstr("documenting harassment of "+AmerindianName()+"s by police.", gamelog);
            change_public_opinion(VIEW_AMERINDIANS, 20);
            genrelist[GENRE_DRAMA]++;
            protagonistlist[VIEW_AMERINDIANS]++;
            break;
         case 7:
            addstr("planning the murder of Liberal religious figures.", gamelog);
            change_public_opinion(VIEW_RELIGION, 20);
            genrelist[GENRE_MYSTERY]++;
            genrelist[GENRE_SUPERHERO]++;
            protagonistlist[VIEW_RELIGION]++;
            break;
      }
      move(9,1);
      gamelog.newline();
      addstr("The major networks and publications take it up and run it for weeks.", gamelog);
      gamelog.nextMessage();

      change_public_opinion(VIEW_POLICEBEHAVIOR,50);
      protagonistlist[VIEW_POLICEBEHAVIOR]++;
      settinglist[VIEW_POLICEBEHAVIOR]++;
   }
   else if(loottype[li]->get_idname()=="LOOT_JUDGEFILES")
   {
      move(6,1);
      addstr("The Liberal Guardian runs a story with evidence of a Conservative judge ", gamelog);
      move(7,1);
      genrelist[GENRE_MYSTERY]++;

      change_public_opinion(VIEW_LIBERALCRIMESQUAD,10);
      change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,10);
      switch(LCSrandom(2))
      {
         case 0:
            addstr("taking bribes to acquit murderers.", gamelog);
            genrelist[GENRE_WESTERN]++;
            break;
         case 1:
            addstr("promising Conservative rulings in exchange for appointments.", gamelog);
            genrelist[GENRE_NOIR]++;
            break;
      }
      gamelog.newline();
      move(8,1);
      addstr("The major networks and publications take it up and run it for weeks.", gamelog);
      gamelog.nextMessage();

      change_public_opinion(VIEW_JUSTICES,50);
      settinglist[VIEW_JUSTICES] += 2;
   }
   else if(loottype[li]->get_idname()=="LOOT_RESEARCHFILES")
   {
      move(6,1);
      addstr("The Liberal Guardian runs a story featuring research papers ", gamelog);
      move(7,1);
      genrelist[GENRE_SCIFI]++;

      change_public_opinion(VIEW_LIBERALCRIMESQUAD,10);
      change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,10);
      switch(LCSrandom(5))
      {
         case 0:addstr("documenting horrific animal rights abuses.", gamelog);
            change_public_opinion(VIEW_ANIMALRESEARCH,50);
            settinglist[VIEW_ANIMALRESEARCH]++;
            protagonistlist[VIEW_ANIMALRESEARCH]++;
            genrelist[GENRE_MONSTER]++;
            break;
         case 1:addstr("studying the effects of torture on cats.", gamelog);
            change_public_opinion(VIEW_ANIMALRESEARCH,50);
            settinglist[VIEW_ANIMALRESEARCH]++;
            genrelist[GENRE_HORROR]++;
            break;
         case 2:addstr("covering up the accidental creation of a genetic monster.", gamelog);
            change_public_opinion(VIEW_GENETICS,50);
            genrelist[GENRE_HORROR]++;
            genrelist[GENRE_MONSTER]++;
            genrelist[GENRE_SPACEOPERA]++;
            settinglist[VIEW_GENETICS]++;
            break;
         case 3:addstr("showing human test subjects dying under genetic research.", gamelog);
            change_public_opinion(VIEW_GENETICS,50);
            genrelist[GENRE_NOIR]++;
            genrelist[GENRE_SPACEOPERA]++;
            genrelist[GENRE_SPY]++;
            genrelist[GENRE_SUPERHERO]++;
            settinglist[VIEW_GENETICS]++;
            break;
         case 4:addstr("about genetic data illegally taken from Terra Vitae members.", gamelog);
             change_public_opinion(VIEW_TERRAVITAE,40);
             change_public_opinion(VIEW_INTELLIGENCE, 40);
            genrelist[GENRE_SPACEOPERA]++;
            genrelist[GENRE_SPY]++;
            genrelist[GENRE_SUPERHERO]++;
            protagonistlist[VIEW_TERRAVITAE]++;
            settinglist[VIEW_INTELLIGENCE]++;
             break;
      }
      gamelog.newline();
      move(9,1);
      addstr("The major networks and publications take it up and run it for weeks.", gamelog);
      gamelog.nextMessage();
               
        if (faction_movie_victory(NEWSSTORY_FACTIONDEFEAT_SPORTSTEAMS) <= 0)
        {
            offended_sportsteams++;
            faction_army_weakening(SIEGE_SPORTSTEAMS, 1);
            move(10,1);
            addstr("Conservative athletes rely on this research. This is sure to get them and their fans a little riled up.", gamelog);
            gamelog.nextMessage();
        }
        else if (offended_sportsteams > 1)
            offended_sportsteams--;
   }
   else if(loottype[li]->get_idname()=="LOOT_PRISONFILES")
   {
      move(6,1);
      addstr("The Liberal Guardian runs a story featuring prison documents ", gamelog);
      move(7,1);

      change_public_opinion(VIEW_LIBERALCRIMESQUAD,10);
      change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,10);
      change_public_opinion(VIEW_PRISONS,50);
      genrelist[GENRE_DRAMA]++;
      protagonistlist[VIEW_PRISONS] += 2;
      settinglist[VIEW_PRISONS]++;
      switch(LCSrandom(4))
      {
         case 0:
            addstr("documenting human rights abuses by prison guards.", gamelog);
            genrelist[GENRE_HORROR]++;
            settinglist[VIEW_TORTURE]++;
            break;
         case 1:
            addstr("documenting a prison torture case.", gamelog);
            change_public_opinion(VIEW_TORTURE,50);
            settinglist[VIEW_TORTURE]++;
            genrelist[GENRE_HORROR]++;
            break;
         case 2:
            addstr("documenting widespread corruption among prison employees.", gamelog);
            settinglist[VIEW_JUSTICES]++;
            break;
         case 3:
            addstr("documenting gladiatorial matches held between prisoners by guards.", gamelog);
            change_public_opinion(VIEW_DEATHPENALTY,25);
            protagonistlist[VIEW_DEATHPENALTY]++;
            genrelist[GENRE_ACTION]++;
            genrelist[GENRE_HORROR]++;
            genrelist[GENRE_MARTIALARTS]++;
            genrelist[GENRE_SCIFI]++;
            genrelist[GENRE_WESTERN]++;
            break;
      }
      gamelog.newline();
      move(9,1);
      addstr("The major networks and publications take it up and run it for weeks.", gamelog);
      gamelog.nextMessage();

      change_public_opinion(VIEW_DEATHPENALTY,25);
      settinglist[VIEW_DEATHPENALTY]++;
   }
   else if(loottype[li]->get_idname()=="LOOT_CABLENEWSFILES")
   {
      move(6,1);
      addstr("The Liberal Guardian runs a story featuring cable news memos ", gamelog);
      move(7,1);
      genrelist[GENRE_DISASTER]++;
      genrelist[GENRE_SPY]++; //For the movie Tomorrow Never Dies (1997)

      change_public_opinion(VIEW_LIBERALCRIMESQUAD,10);
      change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,10);
      switch(LCSrandom(4))
      {
         case 0:addstr("calling their news 'the vanguard of Conservative thought'.", gamelog);break;
         case 1:
            addstr("mandating negative coverage of Liberal politicians.", gamelog);
            protagonistlist[VIEW_ELECTIONS]++;
            break;
         case 2:
            addstr("planning to drum up a false scandal about a Liberal figure.", gamelog);
            protagonistlist[VIEW_ELECTIONS]++;
            break;
         case 3:addstr("instructing a female anchor to 'get sexier or get a new job'.", gamelog);
            change_public_opinion(VIEW_WOMEN, 20);
            genrelist[GENRE_PORNOGRAPHY]++;
            protagonistlist[VIEW_WOMEN]++;
            break;
      }
      gamelog.newline();
      move(9,1);
      addstr("The major networks and publications take it up and run it for weeks.", gamelog);
      gamelog.newline();

      change_public_opinion(VIEW_CABLENEWS,50);
      settinglist[VIEW_CABLENEWS] += 2;
             
       if (faction_movie_victory(NEWSSTORY_FACTIONDEFEAT_CABLENEWS) <= 0)
       {
           offended_cablenews++;
           faction_army_weakening(SIEGE_HICKS, 1);
           move(10,1);
           addstr("This is bound to get the Conservative masses a little riled up.", gamelog);
           gamelog.nextMessage();
       }
       else if (offended_cablenews > 1)
           offended_cablenews--;
   }
   else if(loottype[li]->get_idname()=="LOOT_AMRADIOFILES")
   {
      move(6,1);
      addstr("The Liberal Guardian runs a story featuring AM radio plans ", gamelog);
      move(7,1);
      genrelist[GENRE_NOIR]++;
      genrelist[GENRE_SCIFI]++; //Orson Wells!

      change_public_opinion(VIEW_LIBERALCRIMESQUAD,10);
      change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,10);
      switch(LCSrandom(4))
      {
         case 0:addstr("calling listeners 'sheep to be told what to think'.", gamelog);break;
         case 1:addstr("saying 'it's okay to lie, they don't need the truth'.", gamelog);break;
         case 2:
            addstr("planning to drum up a false scandal about a Liberal figure.", gamelog);
            protagonistlist[VIEW_ELECTIONS]++;
            break;
         case 3:addstr("calling for the mass murder of non-Christians.", gamelog);
            change_public_opinion(VIEW_RELIGION, 20);
            protagonistlist[VIEW_RELIGION]++;
            genrelist[GENRE_SPACEOPERA]++;
            genrelist[GENRE_WESTERN]++;
            break;
      }
      gamelog.newline();
      move(9,1);
      addstr("The major networks and publications take it up and run it for weeks.", gamelog);
      gamelog.newline();

      change_public_opinion(VIEW_AMRADIO,50);
      settinglist[VIEW_AMRADIO] += 2;
       
       if (faction_movie_victory(NEWSSTORY_FACTIONDEFEAT_AMRADIO) <= 0)
       {
           offended_amradio++;
           faction_army_weakening(SIEGE_HICKS, 1);
           move(10,1);
           addstr("This is bound to get the Conservative masses a little riled up.", gamelog);
           gamelog.nextMessage();
       }
       else if (offended_amradio > 1)
           offended_amradio--;
   }
   else if (loottype[li]->get_idname() == "LOOT_CHURCHFILES")
   {
      move(6,1);
      addstr("The Liberal Guardian runs a story featuring church records  ", gamelog);
      move(7,1);
      
      change_public_opinion(VIEW_LIBERALCRIMESQUAD,10);
      change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,10);
      change_public_opinion(VIEW_RELIGION,50);
      genrelist[GENRE_FANTASY]++;
      genrelist[GENRE_HORROR]++;
      settinglist[VIEW_RELIGION] += 2;
      switch(LCSrandom(7))
      {
         case 0:
            addstr("describing a priest's marital infidelity.", gamelog);
            genrelist[GENRE_PORNOGRAPHY]++;
            genrelist[GENRE_ROMANCE]++;
            settinglist[VIEW_WOMEN]++;
            break;
         case 1:
            addstr("documenting a coverup in a pedophilia case.", gamelog);
            genrelist[GENRE_NOIR]++;
            break;
         case 2:
            addstr("including sermons directed at lynching homosexuals.", gamelog);
            change_public_opinion(VIEW_GAY,30);
            genrelist[GENRE_WESTERN]++;
            protagonistlist[VIEW_GAY]++;
            break;
         case 3:
            addstr("of telling churchgoers to go ahead and rape female athletes who 'ask for it'.", gamelog);
            change_public_opinion(VIEW_ATHLETICS,30);
            genrelist[GENRE_PORNOGRAPHY]++;
            protagonistlist[VIEW_ATHLETICS]++;
            break;
         case 4:addstr("accusing Vivian Pines of enjoying her marital bed too much.", gamelog);
            change_public_opinion(VIEW_SEXUALFREEDOM,15);
            change_public_opinion(VIEW_TERRAVITAE,15);
            genrelist[GENRE_PORNOGRAPHY]++;
            settinglist[VIEW_SEXUALFREEDOM]++;
            protagonistlist[VIEW_TERRAVITAE]++;
            break;
         case 5:
            addstr("depicting whites as the only race that God loves.", gamelog);
            change_public_opinion(VIEW_CIVILRIGHTS,10);
            change_public_opinion(VIEW_IMMIGRATION,10);
            change_public_opinion(VIEW_AMERINDIANS,10);
            protagonistlist[VIEW_CIVILRIGHTS]++;
            protagonistlist[VIEW_IMMIGRATION]++;
            protagonistlist[VIEW_AMERINDIANS]++;
            genrelist[GENRE_DISASTER]++;
            genrelist[GENRE_WESTERN]++;
            break;
         case 6:
            addstr("implying that the preachers don't themselves believe in God.", gamelog);
            genrelist[GENRE_NOIR]++;
            genrelist[GENRE_SCIFI]++;
            settinglist[VIEW_FREESPEECH]++;
            break;
      }
      gamelog.newline();
      move(9,1);
      addstr("The major networks and publications take it up and run it for weeks.", gamelog);
      gamelog.newline();
       
       if (faction_movie_victory(NEWSSTORY_FACTIONDEFEAT_CHURCH) <= 0)
       {
           offended_church++;
           faction_army_weakening(SIEGE_CHURCH, 1);
           move(10,1);
           addstr("This is bound to get the Conservative churches a little riled up.", gamelog);
           gamelog.nextMessage();
       }
       else if (offended_church > 1)
           offended_church--;
   }
   else if (loottype[li]->get_idname() == "LOOT_MAFIAFILES")
   {
      move(6,1);
      addstr("The Liberal Guardian runs a story featuring record books of revealing a mob boss ", gamelog);
      move(7,1);
      
      change_public_opinion(VIEW_LIBERALCRIMESQUAD,10);
      change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,10);
      genrelist[GENRE_MARTIALARTS]++;
      genrelist[GENRE_NOIR]++;
      
      switch(LCSrandom(6))
      {
         case 0:addstr("consistently avoiding paying taxes.", gamelog);
            change_public_opinion(VIEW_TAXES,50);
            settinglist[VIEW_TAXES] += 2;
            break;
         case 1:addstr("abusing prostitutes and threatening his own daughter with sex-slavery.", gamelog);
            change_public_opinion(VIEW_WOMEN,50);
            protagonistlist[VIEW_WOMEN]++;
            settinglist[VIEW_WOMEN]++;
            genrelist[GENRE_PORNOGRAPHY]++;
            genrelist[GENRE_WESTERN]++;
            break;
         case 2:addstr("bribing the entire legal system to execute a rival mobster.", gamelog);
            change_public_opinion(VIEW_DEATHPENALTY,15);
            change_public_opinion(VIEW_POLICEBEHAVIOR,15);
            change_public_opinion(VIEW_JUSTICES,15);
            protagonistlist[VIEW_POLICEBEHAVIOR]++;
            settinglist[VIEW_JUSTICES]++;
            settinglist[VIEW_DEATHPENALTY]++;
            genrelist[GENRE_ACTION]++;
            genrelist[GENRE_WESTERN]++;
            break;
         case 3:addstr("fixing elections to keep drug laws opressive to narrow the market.", gamelog);
            change_public_opinion(VIEW_ELECTIONS,40);
            change_public_opinion(VIEW_DRUGS,40);
            settinglist[VIEW_ELECTIONS] += 2;
            settinglist[VIEW_DRUGS] += 2;
            break;
         case 4:addstr("maintaining a strict racially-segregated gang hierarchy.", gamelog);
            change_public_opinion(VIEW_CIVILRIGHTS,40);
            protagonistlist[VIEW_CIVILRIGHTS]++;
            settinglist[VIEW_CIVILRIGHTS]++;
            genrelist[GENRE_ACTION]++;
            break;
         case 5:addstr("smuggling U.S. military weapons to a foriegn government.", gamelog);
            change_public_opinion(VIEW_MILITARY,40);
            settinglist[VIEW_MILITARY]++;
            genrelist[GENRE_WAR]++;
            genrelist[GENRE_SPY]++;
            break;
      }
      gamelog.newline();
      move(9,1);
      addstr("The major networks and publications take it up and run it for weeks.", gamelog);
      gamelog.newline();
      
      change_public_opinion(VIEW_ELECTIONS,20);
      change_public_opinion(VIEW_DRUGS,20);
      change_public_opinion(VIEW_PRISONS,10);
      protagonistlist[VIEW_POLICEBEHAVIOR]++;
       
       if (faction_movie_victory(NEWSSTORY_FACTIONDEFEAT_MAFIA) <= 0)
       {
           offended_mafia++;
           faction_army_weakening(SIEGE_MAFIA, 1);
           move(10,1);
           addstr("This is bound to get the Mafia a little riled up.", gamelog);
           gamelog.nextMessage();
       }
       else if (offended_mafia > 1)
           offended_mafia--;
   }
   else if (loottype[li]->get_idname() == "LOOT_MAFIAPHOTOS")
   {
      move(6,1);
      addstr("The Liberal Guardian runs a story photos of a prominent mobster ", gamelog);
      move(7,1);
      
      change_public_opinion(VIEW_LIBERALCRIMESQUAD,10);
      change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,10);
      genrelist[GENRE_NOIR]++;
      genrelist[GENRE_PORNOGRAPHY]++;
      
      switch(LCSrandom(5))
      {
         case 0:
            addstr("attending a dog-fighting ring.", gamelog);
            change_public_opinion(VIEW_ANIMALRESEARCH,25);
            protagonistlist[VIEW_ANIMALRESEARCH]++;
            genrelist[GENRE_MONSTER]++;
            break;
         case 1:
            addstr("torturing prostitutes for fun.", gamelog);
            change_public_opinion(VIEW_WOMEN,30);
            protagonistlist[VIEW_WOMEN]++;
            genrelist[GENRE_HORROR]++;
            genrelist[GENRE_WESTERN]++;
            break;
         case 2:
            addstr("hunting endangered animals in African national parks.", gamelog);
            change_public_opinion(VIEW_BIODIVERSITY,30);
            protagonistlist[VIEW_BIODIVERSITY]++;
            genrelist[GENRE_ADVENTURE]++;
            genrelist[GENRE_MONSTER]++;
            break;
         case 3:
            addstr("offering lavish bribes to the city mayor.", gamelog);
            change_public_opinion(VIEW_ELECTIONS,40);
            settinglist[VIEW_ELECTIONS]++;
            genrelist[GENRE_NOIR]++;
            break;
         case 4:
            addstr("performing genetic experiments to give himself super-powers.", gamelog);
            change_public_opinion(VIEW_GENETICS,30);
            change_public_opinion(VIEW_SUPERHUMANS,20);
            genrelist[GENRE_SUPERHERO]++;
            settinglist[VIEW_GENETICS]++;
            settinglist[VIEW_SUPERHUMANS]++;
            break;
      }
      gamelog.newline();
      move(9,1);
      addstr("The major networks and publications take it up and run it for weeks.", gamelog);
      gamelog.newline();
      
      change_public_opinion(VIEW_ELECTIONS,20);
      change_public_opinion(VIEW_DRUGS,20);
      change_public_opinion(VIEW_PRISONS,10);
      protagonistlist[VIEW_GUNCONTROL]++;
      settinglist[VIEW_ELECTIONS]++;
      settinglist[VIEW_DRUGS]++;
       
       if (faction_movie_victory(NEWSSTORY_FACTIONDEFEAT_MAFIA) <= 0)
       {
           offended_mafia++;
           faction_army_weakening(SIEGE_MAFIA, 1);
           move(10,1);
           addstr("This is bound to get the Mafia a little riled up.", gamelog);
           gamelog.nextMessage();
       }
       else if (offended_mafia > 1)
           offended_mafia--;
   }
   else if(loottype[li]->get_idname()=="LOOT_NEC_REPORTS")
   {
      move(5,1);
      addstr("The Liberal Guardian runs more than one thousand pages of documents revealing ", gamelog);
      gamelog.newline();
      move(6,1);
      addstr("a vast conspiracy designed at transforming the Earth itself into a nightmare ", gamelog);
      gamelog.newline();
      move(7,1);
      addstr("whereby every scrap of individuality among humans and nature alike is replaced", gamelog);
      gamelog.newline();
      move(8,1);
      addstr("with a single, oppressive civilization run by super-powered beings who harvest", gamelog);
      gamelog.newline();
      move(9,1);
      addstr("the ignorance of ordinary humans to create their eternal super-state. Until now,", gamelog);
      gamelog.newline();
      move(10,1);
      addstr("the conservationist organization Terra Vitae has been the only force trying to", gamelog);
      gamelog.newline();
      move(11,1);
      addstr("stop this deliberate effort to cause the next great mass extinction borne out of", gamelog);
      gamelog.newline();
      move(12,1);
      addstr("pure malice.", gamelog);
      
      move(14,1);
      addstr("The conspiracy reaches into the very heart of nearly all aspects of Conservative", gamelog);
      gamelog.newline();
      move(15,1);
      addstr("society, using religion, business, politics, and even genetics to manipulate the", gamelog);
      gamelog.newline();
      move(16,1);
      addstr("future of both humans and the Earth. One thing is clear, however, from the immediate", gamelog);
      gamelog.newline();
      move(17,1);
      addstr("public outcry and the speed with which even the Conservative and Stalinist parties", gamelog);
      gamelog.newline();
      move(18,1);
      addstr("denounce the NEC.", gamelog);
      gamelog.newline();
      
      move(20,1);
      addstr("No longer do good, honest Liberals stand alone.", gamelog);
      gamelog.nextMessage();
      
      change_public_opinion(VIEW_TERRAVITAE,100);
      change_public_opinion(VIEW_SUPERHUMANS,50);
      change_public_opinion(VIEW_BIODIVERSITY,50);
      offended_supercriminals++;
       faction_army_weakening(SIEGE_SUPERCRIMINALS, 1);
      necstate = NEC_AWAKE;
      
      genrelist[GENRE_SUPERHERO] += 2;
      genrelist[GENRE_SPY] += 1;
      genrelist[GENRE_SCIFI] += 1;
      genrelist[GENRE_SPACEOPERA] += 1;
      protagonistlist[VIEW_TERRAVITAE] += 2;
      protagonistlist[VIEW_SUPERHUMANS] += 1;
      settinglist[VIEW_SUPERHUMANS] += 1;
      settinglist[VIEW_BIODIVERSITY] += 2;
   }
   else if(loottype[li]->get_idname()=="LOOT_TERRAVITAESECRETS")
   {
      move(6,1);
      addstr("The Liberal Guardian runs a story featuring files leaked by Terra Vitae agents ", gamelog);
      move(7,1);
      
      int enemyupset = -1;
      //0 = CIA
      //1 = Church
      //2 = Corporations
      //3 = Superheroes
      //4 = Mafia
      
      change_public_opinion(VIEW_TERRAVITAE,40);
      protagonistlist[VIEW_TERRAVITAE] += 2;
      genrelist[GENRE_SPY]++;
      switch(LCSrandom(8))
      {
         case 0:
            addstr("documenting a plot to control humanity's future by restricting reproductive choice.");
            change_public_opinion(VIEW_SEXUALFREEDOM, 50);
            enemyupset = 0;
            genrelist[GENRE_PORNOGRAPHY]++;
            genrelist[GENRE_SCIFI]++;
            genrelist[GENRE_SPACEOPERA]++;
            settinglist[VIEW_SEXUALFREEDOM]++;
            break;
         case 1:
            addstr("illustrating the worldwide ecological consequences of enslaving women.");
            change_public_opinion(VIEW_WOMEN, 50);
            enemyupset = 1;
            genrelist[GENRE_DISASTER]++;
            genrelist[GENRE_WAR]++;
            settinglist[VIEW_WOMEN]++;
            break;
         case 2:
            addstr("revealing corporate plans to wipe out newly-discovered species before they can be protected.");
            change_public_opinion(VIEW_CORPORATECULTURE, 40);
            change_public_opinion(VIEW_BIODIVERSITY, 25);
            enemyupset = 2;
            genrelist[GENRE_SPACEOPERA]++;
            settinglist[VIEW_CORPORATECULTURE]++;
            settinglist[VIEW_BIODIVERSITY]++;
            genrelist[GENRE_ADVENTURE]++;
            break;
         case 3:
            addstr("containing a list of American college students summarily executed for their beliefs.");
            change_public_opinion(VIEW_FREESPEECH, 30);
            change_public_opinion(VIEW_DEATHPENALTY, 30);
            enemyupset = 0;
            genrelist[GENRE_SCIFI]++;
            protagonistlist[VIEW_FREESPEECH]++;
            settinglist[VIEW_DEATHPENALTY]++;
            break;
         case 4:
            addstr("describing a plot to summon super-soldiers from another reality.");
            change_public_opinion(VIEW_SUPERHUMANS, 40);
            change_public_opinion(VIEW_MILITARY, 20);
            enemyupset = 3;
            genrelist[GENRE_DISASTER]++;
            genrelist[GENRE_FANTASY]++;
            genrelist[GENRE_SCIFI]++;
            genrelist[GENRE_SPACEOPERA]++;
            genrelist[GENRE_WAR]++;
            settinglist[VIEW_SUPERHUMANS]++;
            break;
         case 5:
            addstr("documenting empirical verification of Native American magic.");
            change_public_opinion(VIEW_RELIGION, 30);
            change_public_opinion(VIEW_AMERINDIANS, 30);
            enemyupset = 1;
            genrelist[GENRE_DISASTER]++;
            genrelist[GENRE_FANTASY]++;
            genrelist[GENRE_WESTERN]++;
            protagonistlist[VIEW_AMERINDIANS]++;
            settinglist[VIEW_RELIGION]++;
            break;
         case 6:
            addstr("featuring examples of how humans can be in fact part of nature's beauty.");
            change_public_opinion(VIEW_SEXUALFREEDOM, 25);
            change_public_opinion(VIEW_ATHLETICS, 25);
            change_public_opinion(VIEW_BIODIVERSITY, 25);
            enemyupset = 1;
            protagonistlist[VIEW_ATHLETICS]++;
            settinglist[VIEW_SEXUALFREEDOM]++;
            genrelist[GENRE_ADVENTURE]++;
            genrelist[GENRE_MARTIALARTS]++;
            genrelist[GENRE_PORNOGRAPHY]++;
            genrelist[GENRE_SPACEOPERA]++;
            genrelist[GENRE_WESTERN]++;
            break;
         case 7:
            addstr("describing how a drug lord cut down rainforests to grow crops.");
            change_public_opinion(VIEW_DRUGS, 25);
            change_public_opinion(VIEW_BIODIVERSITY, 50);
            genrelist[GENRE_ADVENTURE]++;
            genrelist[GENRE_WAR]++;
            protagonistlist[VIEW_DRUGS]++;
            settinglist[VIEW_BIODIVERSITY]++;
            enemyupset = 4;
            break;
      }
      gamelog.newline();
      move(9,1);
      addstr("The major networks and publications take it up and run it for weeks.", gamelog);
       gamelog.newline();
        
//        if (faction_movie_victory(NEWSSTORY_FACTIONDEFEAT_NEC) <= 0)
//        {
            move(10,1);
            switch (enemyupset)
            {
               case 0:
                  addstr("This is bound to get the Government a little riled up.", gamelog);
                  offended_cia++;
                    faction_army_weakening(SIEGE_CIA, 1);
                  break;
               case 1:
                  addstr("This is bound to get the Churches a little riled up.", gamelog);
                  offended_church++;
                    faction_army_weakening(SIEGE_CHURCH, 1);
                  break;
               case 2:
                  addstr("This is bound to get the Corporations a little riled up.", gamelog);
                  offended_corps++;
                    faction_army_weakening(SIEGE_CORPORATE, 1);
                  break;
               case 3:
                  addstr("This is bound to get the Supervillains a little riled up.", gamelog);
                  offended_superheroes++;
                  offended_supercriminals++;
                    faction_army_weakening(SIEGE_SUPERHEROES, 1);
                    faction_army_weakening(SIEGE_SUPERCRIMINALS, 1);
                  break;
               case 4:
                  addstr("This is bound to get the Drug Lords a little riled up.", gamelog);
                  offended_mafia++;
                    faction_army_weakening(SIEGE_MAFIA, 1);
                  break;
               default: break;
            }
//        }
      
      gamelog.nextMessage();
   }

   getkey();
   
   //Movie making time!
   for (i = 0; i < GENRENUM; i++)
   {
      for (j = 0; j < VIEWNUM; j++)
      {
         for (k = 0; k < VIEWNUM; k++)
         {
            CheckMovieInspiration(5 * genrelist[i] * protagonistlist[j] * settinglist[k], i, j, k, ALIGN_ELITELIBERAL, INSPIRATION_NEWS, -1, 1);
         }
      }
   }
}


/* monthly - LCS finances report */
void fundreport(char &clearformess)
{
   if(disbanding) return;
   music.play(MUSIC_FINANCES);

   clearformess=true;

   int page=0;
   bool showledger=false;
   std::string num;
   static const char dotdotdot[]=". . . . . . . . . . . . . . . . . . . . . . . . . . . . . . ";

   int expenselines = 0;
   for(int i=0;i<EXPENSETYPENUM;i++)
      if (ledger.expense[i])
         expenselines++;

   while(true)
   {
      erase();

      int y=2,totalmoney=0,dailymoney=0,numpages=1;

      set_color(COLOR_WHITE,COLOR_BLACK,1);
      mvaddstr(0,0,"Liberal Crime Squad: Funding Report");

      for(int i=0;i<INCOMETYPENUM;i++)
      {
         if(ledger.income[i])
         {
            showledger=true;
            if(page==numpages-1)
            {
               set_color(COLOR_WHITE,COLOR_BLACK,0);
               mvaddstr(y,0,dotdotdot);
               set_color(COLOR_GREEN,COLOR_BLACK,0);
               num="+$"+tostring(ledger.income[i]);
               mvaddstr(y,60-len(num),num);
               if(ledger.dailyIncome[i])
                  num=" (+$"+tostring(ledger.dailyIncome[i])+")";
               else
               {
                  set_color(COLOR_WHITE,COLOR_BLACK,0);
                  num=" ($0)";
               }
               mvaddstr(y,73-len(num),num);
               set_color(COLOR_WHITE,COLOR_BLACK,0);
               switch(i)
               {
                  case INCOME_BROWNIES: mvaddstr(y,0,"Brownies"); break;
                  case INCOME_CARS: mvaddstr(y,0,"Car Sales"); break;
                  case INCOME_CCFRAUD: mvaddstr(y,0,"Credit Card Fraud"); break;
                  case INCOME_DONATIONS: mvaddstr(y,0,"Donations"); break;
                  case INCOME_SKETCHES: mvaddstr(y,0,"Drawing Sales"); break;
                  case INCOME_EMBEZZLEMENT: mvaddstr(y,0,"Embezzlement"); break;
                  case INCOME_EXTORTION: mvaddstr(y,0,"Extortion"); break;
                  case INCOME_HUSTLING: mvaddstr(y,0,"Hustling"); break;
                  case INCOME_PAWN: mvaddstr(y,0,"Pawning Goods"); break;
                  case INCOME_PROSTITUTION: mvaddstr(y,0,"Prostitution"); break;
                  case INCOME_BUSKING: mvaddstr(y,0,"Street Music"); break;
                  case INCOME_NOVELS: mvaddstr(y,0,"Novels"); break;
                  case INCOME_THIEVERY: mvaddstr(y,0,"Thievery"); break;
                  case INCOME_TSHIRTS: mvaddstr(y,0,"T-Shirt Sales"); break;
                  default: mvaddstr(y,0,"Other Income"); break;
               }
            }
            totalmoney+=ledger.income[i];
            dailymoney+=ledger.dailyIncome[i];

            if(++y>=23) y=2,numpages++;
         }
      }

      // If expenses are too long to fit on this page, start them on the next page so it isn't broken in half unnecessarily
      if(y+expenselines>=23 && y>2) y=2,numpages++;

      for(int i=0;i<EXPENSETYPENUM;i++)
      {
         if(ledger.expense[i])
         {
            showledger=true;
            if(page==numpages-1)
            {
               set_color(COLOR_WHITE,COLOR_BLACK,0);
               mvaddstr(y,0,dotdotdot);
               set_color(COLOR_RED,COLOR_BLACK,0);
               num="-$"+tostring(ledger.expense[i]);
               mvaddstr(y,60-len(num),num);
               if(ledger.dailyExpense[i])
                  num=" (-$"+tostring(ledger.dailyExpense[i])+")";
               else
               {
                  set_color(COLOR_WHITE,COLOR_BLACK,0);
                  num=" ($0)";
               }
               mvaddstr(y,73-len(num),num);
               set_color(COLOR_WHITE,COLOR_BLACK,0);
               switch(i)
               {
               case EXPENSE_TROUBLEMAKING: mvaddstr(y,0,"Activism"); break;
               case EXPENSE_CONFISCATED: mvaddstr(y,0,"Confiscated"); break;
               case EXPENSE_DATING: mvaddstr(y,0,"Dating"); break;
               case EXPENSE_SKETCHES: mvaddstr(y,0,"Drawing Materials"); break;
               case EXPENSE_FOOD: mvaddstr(y,0,"Groceries"); break;
               case EXPENSE_HOSTAGE: mvaddstr(y,0,"Hostage Tending"); break;
               case EXPENSE_LEGAL: mvaddstr(y,0,"Legal Fees"); break;
               case EXPENSE_MANUFACTURE: mvaddstr(y,0,"Manufacturing"); break;
               case EXPENSE_CARS: mvaddstr(y,0,"New Cars"); break;
               case EXPENSE_SHOPPING: mvaddstr(y,0,"Purchasing Goods"); break;
               case EXPENSE_RECRUITMENT: mvaddstr(y,0,"Recruitment"); break;
               case EXPENSE_RENT: mvaddstr(y,0,"Rent"); break;
               case EXPENSE_COMPOUND: mvaddstr(y,0,"Safehouse Investments"); break;
               case EXPENSE_TRAINING: mvaddstr(y,0,"Training"); break;
               case EXPENSE_TRAVEL: mvaddstr(y,0,"Travel"); break;
               case EXPENSE_TSHIRTS: mvaddstr(y,0,"T-Shirt Materials"); break;
               default: mvaddstr(y,0,"Other Expenses"); break;
               }
            }
            totalmoney-=ledger.expense[i];
            dailymoney-=ledger.dailyExpense[i];

            if(++y>=23) y=2,numpages++;
         }
      }

      if(showledger)
      {
         if(page==numpages-1) makedelimiter(y);

         if(++y>=23) y=2,numpages++;

         if(page==numpages-1)
         {
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            mvaddstr(y,0,"Net Change This Month (Day):");
            if(totalmoney>0) { set_color(COLOR_GREEN,COLOR_BLACK,1); num="+"; }
            else if(totalmoney<0) { set_color(COLOR_RED,COLOR_BLACK,1); num="-"; }
            else { set_color(COLOR_WHITE,COLOR_BLACK,1); num=""; }
            num+="$"+tostring(abs(totalmoney));
            mvaddstr(y,60-len(num),num);
            if(dailymoney>0)
            {
               set_color(COLOR_GREEN,COLOR_BLACK,1);
               num=" (+$"+tostring(abs(dailymoney))+")";
            }
            else if(dailymoney<0)
            {
               set_color(COLOR_RED,COLOR_BLACK,1);
               num=" (-$"+tostring(abs(dailymoney))+")";
            }
            else
            {
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               num=" ($0)";
            }
            mvaddstr(y,73-len(num),num);
         }

         if(++y>=23) y=2,numpages++;
      }

      if (y>2) y++; // Blank line between income/expenses and assets if not starting a new page
      if (y+7>=23) y=2, numpages++; //Start a new page if the liquid assets won't fit on the rest of the current page.
      // tally up liquid assets
      long weaponValue=0,armorValue=0,clipValue=0,lootValue=0;
      for(int j=0;j<len(location);j++)
         for(int i=0;i<len(location[j]->loot);i++)
         {
            Item* item=location[j]->loot[i];
            if(item->is_weapon()) weaponValue+=item->get_fencevalue()*item->get_number();
            if(item->is_armor()) armorValue+=item->get_fencevalue()*item->get_number();
            if(item->is_clip()) clipValue+=item->get_fencevalue()*item->get_number();
            if(item->is_loot()) lootValue+=item->get_fencevalue()*item->get_number();
         }

      if(page==numpages-1)
      {
         set_color(COLOR_WHITE,COLOR_BLACK,0);
         mvaddstr(y,0,dotdotdot);
         mvaddstr(y,0,"Cash");
         set_color(ledger.get_funds()?COLOR_GREEN:COLOR_WHITE,COLOR_BLACK,0);
         num="$"+tostring(ledger.get_funds());
         mvaddstr(y,60-len(num),num);
      }

      if(++y>=23) y=2,numpages++;

      if(page==numpages-1)
      {
         set_color(COLOR_WHITE,COLOR_BLACK,0);
         mvaddstr(y,0,dotdotdot);
         mvaddstr(y,0,"Tools and Weapons");
         set_color(weaponValue?COLOR_GREEN:COLOR_WHITE,COLOR_BLACK,0);
         num="$"+tostring(weaponValue);
         mvaddstr(y,60-len(num),num);
      }

      if(++y>=23) y=2,numpages++;

      if(page==numpages-1)
      {
         set_color(COLOR_WHITE,COLOR_BLACK,0);
         mvaddstr(y,0,dotdotdot);
         mvaddstr(y,0,"Clothing and Armor");
         set_color(armorValue?COLOR_GREEN:COLOR_WHITE,COLOR_BLACK,0);
         num="$"+tostring(armorValue);
         mvaddstr(y,60-len(num),num);
      }

      if(++y>=23) y=2,numpages++;

      if(page==numpages-1)
      {
         set_color(COLOR_WHITE,COLOR_BLACK,0);
         mvaddstr(y,0,dotdotdot);
         mvaddstr(y,0,"Ammunition");
         set_color(clipValue?COLOR_GREEN:COLOR_WHITE,COLOR_BLACK,0);
         num="$"+tostring(clipValue);
         mvaddstr(y,60-len(num),num);
      }

      if(++y>=23) y=2,numpages++;

      if(page==numpages-1)
      {
         set_color(COLOR_WHITE,COLOR_BLACK,0);
         mvaddstr(y,0,dotdotdot);
         mvaddstr(y,0,"Miscellaneous Loot");
         set_color(lootValue?COLOR_GREEN:COLOR_WHITE,COLOR_BLACK,0);
         num="$"+tostring(lootValue);
         mvaddstr(y,60-len(num),num);
      }

      if(++y>=23) y=2,numpages++;

      if(page==numpages-1) makedelimiter(y);

      if(++y>=23) y=2,numpages++;

      if(page==numpages-1)
      {
         set_color(COLOR_WHITE,COLOR_BLACK,1);
         mvaddstr(y,0,"Total Liquid Assets:");
         long netWorth=ledger.get_funds()+weaponValue+armorValue+clipValue+lootValue;
         set_color(netWorth?COLOR_GREEN:COLOR_WHITE,COLOR_BLACK,1);
         num="$"+tostring(netWorth);
         mvaddstr(y,60-len(num),num);
      }

      set_color(COLOR_WHITE,COLOR_BLACK,0);
      if(numpages>1)
      {
         mvaddstr(24,0,"Press Enter to reflect on the report.  ");
         addpagestr();

         while(true)
         {
            int c=getkey();

            if(c=='x'||c==ENTER||c==ESC||c==SPACEBAR)
            {
               music.play(MUSIC_PREVIOUS);
               return;
            }

            //PAGE UP
            if(c==interface_pgup||c==KEY_UP||c==KEY_LEFT) { page--; if(page<0) page=numpages-1; break; }
            //PAGE DOWN
            if(c==interface_pgdn||c==KEY_DOWN||c==KEY_RIGHT) { page++; if(page>=numpages) page=0; break; }
         }
      }
      else
      {
         mvaddstr(24,0,"Press any key to reflect on the report.");

         getkey();

         music.play(MUSIC_PREVIOUS);
         return;
      }
   }
}
