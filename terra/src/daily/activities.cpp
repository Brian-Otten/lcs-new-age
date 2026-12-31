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

void doActivitySolicitDonations(vector<Creature *> &solicit, char &clearformess);
void doActivitySellTshirts(vector<Creature *> &tshirts, char &clearformess);
void doActivitySellArt(vector<Creature *> &art, char &clearformess);
void doActivitySellMusic(vector<Creature *> &music, char &clearformess);
void doActivitySellLiterature(vector<Creature *> &literature, char &clearformess);
void doActivitySellBrownies(vector<Creature *> &brownies, char &clearformess);
void doActivityHacking(vector<Creature *> &hack, char &clearformess);
void doActivityGraffiti(vector<Creature *> &graffiti, char &clearformess);
void doActivityProstitution(vector<Creature *> &prostitutes, char &clearformess);
void doActivityLearn(vector<Creature *> &students, char &clearformess);
void doActivityTrouble(vector<Creature *> &trouble, char &clearformess);
void doActivityTeach(vector<Creature *> &teachers, char &clearformess);
void doActivityBury(vector<Creature *> &bury, char &clearformess);
void doActivityAthletics(vector<Creature *> &athletes, char &clearformess);
void doActivityPlanSecretMission(vector<Creature *> &agents);


void adjustblogpower(int &power)
{
   if(power<20)
   {
      switch(LCSrandom(20))
      {
      case 0:addstr("a sub-Liberal");break;
      case 1:addstr("a really bad");break;
      case 2:addstr("a pathetic");break;
      case 3:addstr("a dreadful");break;
      case 4:addstr("a god-awful");break;
      case 5:addstr("a Conservative");break;
      case 6:addstr("a heinous");break;
      case 7:addstr("an embarrassing");break;
      case 8:addstr("a shameful");break;
      case 9:addstr("a counter-productive");break;
      case 10:addstr("a sad");break;
      case 11:addstr("a vapid");break;
      case 12:addstr("a weak");break;
      case 13:addstr("a brainless");break;
      case 14:addstr("a repellant");break;
      case 15:addstr("a nonsensical");break;
      case 16:addstr("a ludicrous");break;
      case 17:addstr("a half-baked");break;
      case 18:addstr("a laughable");break;
      case 19:addstr("an insane");break;
      }
      power = -signed(LCSrandom(2));
   }
   else if(power<35)
   {
      //switch(LCSrandom(1))
      //{
      //case 0:addstr("a fair");break;
      //case 1:addstr("a mainstream");break;
      //case 2:addstr("a mediocre");break;
      //case 3:addstr("a middling");break;
      //case 4:addstr("a passable");break;
      //case 5:addstr("a regular");break;
      //case 6:addstr("a normal");break;
      //case 7:addstr("a standard");break;
      //case 9:addstr("a reasonable");break;
      //case 0:addstr("a typical");break;
      //case 11:addstr("a vanilla");break;
      //case 12:addstr("a basic");break;
      //case 13:addstr("a plain");break;
      //case 14:addstr("a simple");break;
      /*case 0:*/addstr("a standard");//break;
      //case 16:addstr("an everyday");break;
      //case 17:addstr("a stock");break;
      //case 18:addstr("a stereotypical");break;
      //case 19:addstr("an okay");break;
      //case 8:addstr("a respectable");break;
      //}
      power = 1;
   }
   else if(power<50)
   {
      switch(LCSrandom(11))
      {
      //case 0:addstr("a solid");break;
      case 0:addstr("a good");break;
      //case 2:addstr("an intelligent");break;
      case 1:addstr("a satisfying");break;
      //case 4:addstr("an impressive");break;
      case 2:addstr("a sound");break;
      //case 6:addstr("a splendid");break;
      case 3:addstr("a competent");break;
      case 4:addstr("a clever");break;
      //case 10:addstr("a skillful");break;
      //case 11:addstr("a talented");break;
      case 5:addstr("a persuasive");break;
      case 6:addstr("a thorough");break;
      case 7:addstr("a bold");break;
      //case 15:addstr("a clever");break;
      case 8:addstr("a fresh");break;
      case 9:addstr("a pointed");break;
      case 10:addstr("a sassy");break;
      //case 19:addstr("a sharp");break;
      case 11:addstr("a Liberal");break;
      }
      power = 2;
   }
   else
   {
      switch(LCSrandom(10))
      {
      case 0:addstr("a great");break;
      //case 1:addstr("a masterful");break;
      //case 2:addstr("a penetrating");break;
      //case 3:addstr("a profound");break;
      case 1:addstr("a top-quality");break;
      //case 5:addstr("a very sound");break;
      case 2:addstr("an excellent");break;
      //case 7:addstr("a competent");break;
      case 3:addstr("a brilliant");break;
      case 4:addstr("a powerful");break;
      //case 10:addstr("a slick");break;
      //case 11:addstr("a winning");break;
      case 5:addstr("an inspiring");break;
      case 6:addstr("a touching");break;
      case 7:addstr("an eloquent");break;
      case 8:addstr("a forceful");break;
      case 9:addstr("a compelling");break;
      //case 17:addstr("an impelling");break;
      //case 18:addstr("a smooth");break;
      case 10:addstr("an Elite Liberal");break;
      }
      power = 3;
   }
}


/* armor repair */
void repairarmor(Creature &cr,char &clearformess)
{
   Armor *armor=NULL;
   Item *pile=NULL;
   vector<Item *> *pilelist=NULL;
   int pileindex = 0;

   // Clean yourself up first
   if(cr.get_armor().is_bloody() || cr.get_armor().is_damaged())
      armor=&cr.get_armor();
   else if(cr.squadid!=-1)
   {
      int sq=getsquad(cr.squadid);
      for(int l=0;l<len(squad[sq]->loot);l++)
         if(squad[sq]->loot[l]->is_armor())
         {
            Armor* a = static_cast<Armor*>(squad[sq]->loot[l]); //cast -XML
            if (a->is_bloody() || a->is_damaged())
            {
               armor=a;
               pile=squad[sq]->loot[l];
               pileindex=l;
               pilelist=&squad[sq]->loot;
               break;
            }
         }
   }
   // Multiple passes, to find the best item to work on
   bool dothis = false;
   for (int passnum=0; passnum < 3 && !dothis; passnum++)
      if(armor==NULL&&cr.location!=-1)
         for(int l=0;l<len(location[cr.location]->loot);l++)
            if(location[cr.location]->loot[l]->is_armor())
            {
               Armor* a = static_cast<Armor*>(location[cr.location]->loot[l]);//cast -XML
               switch (passnum)
               {
                  case 0: // Guaranteed to accomplish something
                     dothis = (a->is_bloody() && a->is_damaged());
                     break;
                  case 1: // Find something to clean if low skill, repair if high
                     dothis =  (a->is_bloody() && armor_makedifficulty(*a,&cr)>4)
                            || (a->is_damaged() && armor_makedifficulty(*a,&cr)<=4);
                     break;
                  case 2: // Anything that needs work
                     dothis = (a->is_bloody() || a->is_damaged());
                     break;
               }
               if(dothis)
               {
                  armor=a;
                  pile=location[cr.location]->loot[l];
                  pileindex=l;
                  pilelist=&location[cr.location]->loot;
                  break;
               }
            }

   if(clearformess) erase();
   else makedelimiter();

   if(armor==NULL)
   {
      move(8,1);
      addstr(cr.name, gamelog);
      switch (LCSrandom(4))
      {
         case 0: addstr(" tidies up the safehouse.", gamelog); break;
         case 1: addstr(" reorganizes the armor closet.", gamelog); break;
         case 2: addstr(" cleans the kitchen.", gamelog); break;
         case 3:
            addstr(" peruses some sewing magazines.", gamelog);
            cr.train(SKILL_TAILORING,1);
            break;
      }
      gamelog.nextMessage();

      getkey();
   }
   else
   {
      string armorname = armor->get_name();// Get name before we maybe destroy it
      bool repairfailed=false;
      bool qualityReduction=!LCSrandom(10);
      bool armorDestroyed=!armor->decrease_quality(0);

      if(armor->is_damaged())
      {
         long dif=armor_makedifficulty(*armor,&cr);
         dif>>=(armor->get_quality()-1);  // it is easy to patch up rags
         cr.train(SKILL_TAILORING,dif/2+1);

         if(LCSrandom(1+dif/2)) repairfailed=true;
      }else{
         repairfailed=true;
      }
      if (armorDestroyed)
         repairfailed = false;  // Its dead, Jim; stop trying to fix it
      if (repairfailed)
         qualityReduction = false; // Low skill repairers shredding your shirts seem too harsh

      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(8,1);

      std::string result = "";
      result += cr.name;

      if (armorDestroyed)
      {
         set_color(COLOR_RED,COLOR_BLACK,1);
         result += " disposes of ";
      }else if(repairfailed && armor->is_bloody())
      {
         set_color(COLOR_CYAN,COLOR_BLACK,1);
         result += " cleans ";
      }else if(repairfailed)
      {
         set_color(COLOR_WHITE,COLOR_BLACK,1);
         result += " is working to repair ";
      }else
      {
         if(!qualityReduction)
         {
            set_color(COLOR_GREEN,COLOR_BLACK,1);
            result += " repairs ";
         }else
         {
            armorDestroyed = !armor->decrease_quality(1);
            if(armorDestroyed)
            {
               set_color(COLOR_RED,COLOR_BLACK,1);
               result += " finds there is no hope of repairing ";
            }else
            {
               set_color(COLOR_YELLOW,COLOR_BLACK,1);
               result += " repairs what little can be fixed of ";
            }
         }
      }

      if (pile)
      {
         result += armor->aan();
      }
      else
         result += cr.hisher();

      if (armorDestroyed)
         result += " ruined";

      result += " " + armorname + ".";

      addstr(result,gamelog);
      gamelog.nextMessage();

      if(pile)
      {
         if(pile->get_number()>1)
         {
            Item *newpile=pile->split(pile->get_number()-1);
            pilelist->push_back(newpile);
         }
      }

      armor->set_bloody(false);
      if(!repairfailed)
      {
         armor->set_damaged(false);
      }
      if (armorDestroyed)
      {
         if (!pile) // repairer was wearing it
         {
            cr.strip(NULL);
         }
         else // scrap from stockpile
         {
            delete_and_remove(*pilelist, pileindex);
         }
      }

      getkey();
   }
}



/* armor manufacture */
void makearmor(Creature &cr,char &clearformess)
{
   int at=cr.activity.arg;

   int cost=armortype[at]->get_make_price();
   int hcost=(cost>>1)+1;
   int dif=armor_makedifficulty(*armortype[at],&cr);

   if(ledger.get_funds()<hcost)
   {
      if(clearformess) erase();
      else makedelimiter();

      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(8,1);
      addstr(cr.name, gamelog);
      addstr(" cannot afford material for clothing.", gamelog);
      gamelog.nextMessage();

      getkey();
      return;
   }
   else
   {
      char foundcloth=0;

      if(cr.squadid!=-1)
      {
         int sq=getsquad(cr.squadid);
         for(int l=0;l<len(squad[sq]->loot);l++)
            if(squad[sq]->loot[l]->is_loot()&&
               static_cast<Loot*>(squad[sq]->loot[l])->is_cloth()) //cast -XML
            {
               if(squad[sq]->loot[l]->get_number()==1)
                  delete_and_remove(squad[sq]->loot,l);
               else squad[sq]->loot[l]->decrease_number(1);
               foundcloth=1;
               break;
            }
      }
      if(!foundcloth) for(int l=0;l<len(location[cr.location]->loot);l++)
         if(location[cr.location]->loot[l]->is_loot()&&
            static_cast<Loot*>(location[cr.location]->loot[l])->is_cloth()) //cast -XML
         {
            if(location[cr.location]->loot[l]->get_number()==1)
               delete_and_remove(location[cr.location]->loot,l);
            else location[cr.location]->loot[l]->decrease_number(1);
            foundcloth=1;
            break;
         }

      if(!foundcloth&&ledger.get_funds()<cost)
      {
         if(clearformess) erase();
         else makedelimiter();

         set_color(COLOR_WHITE,COLOR_BLACK,1);
         move(8,1);
         addstr(cr.name, gamelog);
         addstr(" cannot find enough cloth to reduce clothing costs.", gamelog);
         gamelog.nextMessage();

         getkey();
      }
      else
      {
         if(foundcloth) ledger.subtract_funds(hcost,EXPENSE_MANUFACTURE);
         else ledger.subtract_funds(cost,EXPENSE_MANUFACTURE);

         cr.train(SKILL_TAILORING,dif*2+1);

         int quality = 1;
         while (LCSrandom(10)<dif && quality <= armortype[at]->get_quality_levels())
            quality++;

         if(clearformess) erase();
         else makedelimiter();

         Item *it=new Armor(*armortype[at],quality);

         set_color(COLOR_WHITE,COLOR_BLACK,1);
         move(8,1);
         addstr(cr.name, gamelog);
         if(quality <= ((Armor*)it)->get_quality_levels() )
         {
            addstr(" has made a ", gamelog);
            switch(quality)
            {
               case 1:addstr("first-rate", gamelog);break;
               case 2:addstr("second-rate", gamelog);break;
               case 3:addstr("third-rate", gamelog);break;
               case 4:addstr("fourth-rate", gamelog);break;
               default:addstr(quality,gamelog);addstr("th-rate", gamelog); break;
            }
            location[cr.location]->loot.push_back(it);
         }
         else
         {
            addstr(" wasted the materials for a", gamelog);
         }
         addstr(" ", gamelog);
         addstr(armortype[at]->get_name(), gamelog);
         addstr(".", gamelog);
         gamelog.nextMessage();

         getkey();
      }
   }
}



/* search for polls */
void survey(Creature *cr)
{
   music.play(MUSIC_ELECTIONS);
   static const char SURVEY_PAGE_SIZE=14;

   int v,creatureskill=cr->skill_roll(SKILL_COMPUTERS);
   int misschance=30-creatureskill,noise;
   if(misschance<5)misschance=5;
   if(creatureskill<1) noise=18+LCSrandom(3); // 18 to 20
   else if(creatureskill<2) noise=16+LCSrandom(2); // 16 or 17
   else if(creatureskill<3) noise=14+LCSrandom(2); // 14 or 15
   else if(creatureskill<4) noise=12+LCSrandom(2); // 12 or 13
   else if(creatureskill<5) noise=10+LCSrandom(2); // 10 or 11
   else if(creatureskill<6) noise=8+LCSrandom(2); // 8 or 9
   else if(creatureskill<7) noise=7;
   else if(creatureskill<9) noise=6;
   else if(creatureskill<11) noise=5;
   else if(creatureskill<14) noise=4;
   else if(creatureskill<18) noise=3;
   else noise=2;

   int survey[VIEWNUM];

   int maxview=-1;
   for(v=0;v<VIEWNUM;v++)
   {
      survey[v]=attitude[v];
      if(v!=VIEW_LIBERALCRIMESQUAD&&v!=VIEW_LIBERALCRIMESQUADPOS/*&&v!=VIEW_POLITICALVIOLENCE*/)
      {
         if(maxview!=-1) { if(public_interest[v]>public_interest[maxview]) maxview=v; }
         else { if(public_interest[v]>0) maxview=v; }
      }

      //MAKE SURVEY ACCURATE IF DEBUGGING
      #ifndef SHOWMECHANICS
      do { survey[v]+=LCSrandom(noise*2+1)-noise; } while(!LCSrandom(20));
      #endif

      if(survey[v]<0) survey[v]=0;
      if(survey[v]>100) survey[v]=100;

      #ifndef SHOWMECHANICS
      if(LCSrandom(public_interest[v]+100)<int(misschance)) survey[v]=-1;
      #endif

      if(v==VIEW_LIBERALCRIMESQUAD&&attitude[v]==0) survey[v]=-1;
      if(v==VIEW_LIBERALCRIMESQUADPOS&&survey[VIEW_LIBERALCRIMESQUAD]<=0) survey[v]=-1;
   }

   erase();

   //TODO: Sort out the gamelog for this.
   set_color(COLOR_WHITE,COLOR_BLACK,1);
   move(0,0);
   addstr("Survey of Public Opinion, According to Recent Polls");

   int y=8,approval=presidentapproval();
   move(2,0);
   set_color(COLOR_WHITE,COLOR_BLACK,0);
   addstr(approval/10+(LCSrandom(noise*2+1)-noise), gamelog);
   addstr("% had a favorable opinion of ");
   set_alignment_color(exec[EXEC_PRESIDENT],true);
   addstr("President ");
   addstr(execname[EXEC_PRESIDENT]);
   set_color(COLOR_WHITE,COLOR_BLACK,0);
   addstr(".");

   //Top excitement issue
   if(maxview!=-1)
   {
      move(4,0);
      addstr("The people are most concerned about ");
      switch(maxview)
      {
         case VIEW_GAY:
            if(attitude[VIEW_GAY]>50) addstr("protecting gay rights.");
            else addstr("protecting the traditional family.");
            break;
         case VIEW_DEATHPENALTY:
            if(attitude[VIEW_DEATHPENALTY]>50) addstr("the unjust death penalty.");
            else
            {
               if(law[LAW_DEATHPENALTY]==2) addstr("restoring the death penalty.");
               else addstr("protecting the death penalty.");
            }
            break;
         case VIEW_TAXES:
            if(attitude[VIEW_TAXES]>50) addstr("the oppressive tax structure.");
            else addstr("the excessive tax burden.");
            break;
         case VIEW_NUCLEARPOWER:
            if(attitude[VIEW_NUCLEARPOWER]>50) addstr("the dangers of nuclear power.");
            else
            {
               if(law[LAW_NUCLEARPOWER]==2) addstr("legalizing nuclear power.");
               else  addstr("threats to nuclear power.");
            }
            break;
         case VIEW_ANIMALRESEARCH:
            if(attitude[VIEW_ANIMALRESEARCH]>50) addstr("brutal animal research practices.");
            else addstr("excessive regulation of animal research.");
            break;
         case VIEW_FOOD: // Terra Vitae addition
            if(attitude[VIEW_FOOD]>50) addstr("abuse of domestic animals.");
            else addstr("protecting the livestock industry.");
            break;
         case VIEW_POLICEBEHAVIOR:
            if(attitude[VIEW_POLICEBEHAVIOR]>50) addstr("preventing police brutality.");
            else addstr("expanding police powers.");
            break;
         case VIEW_INTELLIGENCE:
            if(attitude[VIEW_INTELLIGENCE]>50) addstr("civil liberties and personal privacy.");
            else addstr("national security and intelligence.");
            break;
         case VIEW_FREESPEECH:
            if(attitude[VIEW_FREESPEECH]>50) addstr("protecting free speech.");
            else addstr("ending hate speech.");
            break;
         case VIEW_PATRIOTISM: // Terra Vitae addition
            if(attitude[VIEW_PATRIOTISM]>50) addstr("encouraging diverse patriotic viewpoints.");
            else addstr("promoting patriotism.");
            break;
         case VIEW_GENETICS:
            if(attitude[VIEW_GENETICS]>50) addstr("the dangers of genetic engineering.");
            else addstr("excessive regulation of genetic research.");
            break;
         case VIEW_JUSTICES:
            if(attitude[VIEW_JUSTICES]>50) addstr("appointing proper Liberal justices.");
            else addstr("appointing proper Conservative justices.");
            break;
         case VIEW_SWEATSHOPS:
            if(attitude[VIEW_SWEATSHOPS]>50) addstr("threats to labor rights.");
            else addstr("corrupt union thugs.");
            break;
         case VIEW_POLLUTION:
            if(attitude[VIEW_POLLUTION]>50) addstr("threats to the environment.");
            else addstr("excessive regulation of industry.");
            break;
         case VIEW_CORPORATECULTURE:
            if(attitude[VIEW_CORPORATECULTURE]>50) addstr("corporate corruption.");
            else addstr("excessive regulation of corporations.");
            break;
         case VIEW_CEOSALARY:
            if(attitude[VIEW_CEOSALARY]>50) addstr("severe income inequality.");
            else addstr("resisting communist wage limits.");
            break;
         case VIEW_PRISONS:
            if(attitude[VIEW_PRISONS]>50) addstr("stopping the prisoners' suffering.");
            else addstr("putting the prisoners in line.");
            break;
         //case VIEW_POLITICALVIOLENCE:
         //   if(attitude[VIEW_POLITICALVIOLENCE]>50) addstr("taking strong action.");
         //   else addstr("political terrorism.");
         //   break;
         case VIEW_IMMIGRATION:
            if(attitude[VIEW_IMMIGRATION]>50) addstr("immigrant rights.");
            else
            {
               if(law[LAW_IMMIGRATION]>=1) addstr("uncontrolled immigration.");
               else addstr("illegal immigration.");
            }
            break;
         case VIEW_DRUGS:
            if(attitude[VIEW_DRUGS]>50) addstr("drug rights.");
            else addstr("drug abuse.");
            break;
         case VIEW_WOMEN:
            if(attitude[VIEW_WOMEN]>50) addstr("women's equality.");
            else addstr("women.");
            break;
         case VIEW_SEXUALFREEDOM: // Terra Vitae addition
            if(attitude[VIEW_SEXUALFREEDOM]>50) addstr("freedom of reproductive destiny.");
            else addstr("curbing sins of the flesh.");
            break;
         case VIEW_ATHLETICS: // Terra Vitae addition
            if(attitude[VIEW_ATHLETICS]>50) addstr("protecting athletic freedom.");
            else addstr("curbing indecent exposure.");
            break;
         case VIEW_CIVILRIGHTS:
            if(attitude[VIEW_CIVILRIGHTS]>50) addstr("civil rights.");
            else addstr("troublemaking minorities.");
            break;
         case VIEW_GUNCONTROL:
            if(attitude[VIEW_GUNCONTROL]>50) addstr("gun violence.");
            else addstr("protecting the Second Amendment.");
            break;
         case VIEW_MILITARY:
            if(attitude[VIEW_MILITARY]>50) addstr("military imperialism.");
            else addstr("defending the nation.");
            break;
         case VIEW_UNITEDNATIONS: // Terra Vitae addition
            if(attitude[VIEW_MILITARY]>50) addstr("U.N. oppression.");
            else addstr("supporting the international community.");
            break;
         case VIEW_ELECTIONS: // Terra Vitae addition
            if(attitude[VIEW_ELECTIONS]>50) addstr("election campaign finance reform.");
            else addstr("ending volatile mob voting.");
            break;
         case VIEW_BIODIVERSITY: // Terra Vitae addition
            if(attitude[VIEW_BIODIVERSITY]>50) addstr("protecting endangered species.");
            else addstr("expanding resource development.");
            break;
         case VIEW_AMERINDIANS: // Terra Vitae addition
            if(attitude[VIEW_AMERINDIANS]>50) addstr("the rights of indigenous peoples.");
            else if(law[LAW_DEATHPENALTY]==-2&&law[LAW_AMERINDIANS]==-2)
               addstr("realizing a Final Solution to the Injun problem.");
            else addstr("keeping America white.");
            break;
         case VIEW_RELIGION: // Terra Vitae addition
            if(attitude[VIEW_RELIGION]>50) addstr("preserving freedom of religion.");
            else addstr("persecuting religious infidels.");
            break;
         case VIEW_SUPERHUMANS: // Terra Vitae addition
            if(attitude[VIEW_SUPERHUMANS]>50) addstr("protecting mutant rights.");
            else addstr("superhuman terrorists.");
            break;
         case VIEW_LIBERALCRIMESQUAD:
         case VIEW_LIBERALCRIMESQUADPOS:
            if(attitude[VIEW_LIBERALCRIMESQUAD]<50) addstr("activist political groups.");
            else
            {
               if(attitude[VIEW_LIBERALCRIMESQUADPOS]>50) addstr("the Liberal Crime Squad.");
               else addstr("the LCS terrorists.");
            }
            break;
         case VIEW_CONSERVATIVECRIMESQUAD:
            if(attitude[VIEW_CONSERVATIVECRIMESQUAD]<50) addstr("the Conservative Crime Squad.");
            else addstr("the CCS terrorists.");
            break;
         case VIEW_TORTURE:
            if(attitude[VIEW_TORTURE]>50)addstr("ending the use of torture.");
            else addstr("enhancing interrogations.");
            break;
         case VIEW_AMRADIO:
         case VIEW_CABLENEWS:
            if(attitude[VIEW_AMRADIO]+attitude[VIEW_CABLENEWS]>100) addstr("Conservative Media Bias.");
            else addstr("Liberal Media Bias.");
            break;
         case VIEW_TERRAVITAE: // Terra Vitae addition
            if(attitude[VIEW_TERRAVITAE]>50)addstr("Terra Vitae heroes.");
            else addstr("the Terra Vitae cultists.");
            break;
      }
   }
   else
   {
      move(4,0);
      addstr("The public is not concerned with politics right now.");
   }

   //Header for issue box
   move(6,0);
   addstr("Additional notable findings:");
   move(7,0);
   addstr("XX% Issue ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ Public Interest");

   //Footer
   set_color(COLOR_WHITE,COLOR_BLACK,0);
   move(23,0);
   addstr("Results are +/- ");
   addstr(noise);
   addstr(" Liberal percentage points.");
   move(24,0);
   addstr("Enter - Done");
   move(24,40);
   addprevpagestr();
   addstr("    ");
   addnextpagestr();

   int page=0;
   const int maxpage=VIEWNUM/SURVEY_PAGE_SIZE;
   while(true)
   {
      //Keep pages within bounds
      if(page<0) page=maxpage;
      if(page>maxpage) page=0;
      //Start from the top
      y=8;
      //Draw each line
      for(v=page*SURVEY_PAGE_SIZE;v<(page+1)*SURVEY_PAGE_SIZE;v++,y++)
      {
         if(v>=VIEWNUM || (v==VIEW_CONSERVATIVECRIMESQUAD && (endgamestate>=ENDGAME_CCS_DEFEATED||!ccscherrybusted)))
         {
            move(y,0);
            addstr("                                                                                ");
            continue;
         }
         set_color(COLOR_WHITE,COLOR_BLACK,0);
         move(y,4);
         addstr("........................................................");
         if(noise>=7||survey[v]==-1) addstr("Unknown  ");
         else if(noise>=4)
         {
            if(public_interest[v]>50) addstr("High     ");
            else addstr("Low      ");
         }
         else
         {
            if(public_interest[v]>100) addstr("Very High");
            else if(public_interest[v]>50) addstr("High     ");
            else if(public_interest[v]>10) addstr("Moderate ");
            else if(public_interest[v]) addstr("Low      ");
            else addstr("None     ");
         }

         if(survey[v]==-1)set_color(COLOR_BLACK,COLOR_BLACK,1);
         else if(survey[v]<10)set_color(COLOR_RED,COLOR_BLACK,1);
         else if(survey[v]<30)set_color(COLOR_MAGENTA,COLOR_BLACK,1);
         else if(survey[v]<50)set_color(COLOR_YELLOW,COLOR_BLACK,1);
         else if(survey[v]<70)set_color(COLOR_BLUE,COLOR_BLACK,1);
         else if(survey[v]<90)set_color(COLOR_CYAN,COLOR_BLACK,1);
         else set_color(COLOR_GREEN,COLOR_BLACK,1);

         move(y,0);
         if(survey[v]==-1) addstr("??");
         else
         {
            if(survey[v]<10)addchar('0');
            addstr(survey[v]);
         }
         addstr("% ");

         switch(v)
         {
         case VIEW_GAY: addstr("were in favor of equal rights for homosexuals"); break;
         case VIEW_DEATHPENALTY: addstr("opposed the death penalty"); break;
         case VIEW_TAXES: addstr("support progressive taxes"); break;
         case VIEW_NUCLEARPOWER: addstr("were terrified of nuclear power"); break;
         case VIEW_ANIMALRESEARCH: addstr("deplored animal research"); break;
         case VIEW_FOOD: addstr("thought treatment of farm animals was cruel"); break; // Terra Vitae addition
         case VIEW_POLICEBEHAVIOR: addstr("were critical of the police"); break;
         case VIEW_TORTURE: addstr("wanted stronger measures to prevent torture"); break;
         case VIEW_INTELLIGENCE: addstr("thought the intelligence community invades privacy"); break;
         case VIEW_FREESPEECH: addstr("believed in unfettered free speech"); break;
         case VIEW_PATRIOTISM: addstr("distinguished loyalty to country from loyalty to state"); break; // Terra Vitae addition
         case VIEW_GENETICS: addstr("abhorred genetically altered food products"); break;
         case VIEW_JUSTICES: addstr("were for the appointment of Liberal justices"); break;
         case VIEW_SWEATSHOPS: addstr("would boycott companies that used sweatshops"); break;
         case VIEW_POLLUTION: addstr("thought industry should lower pollution"); break;
         case VIEW_CORPORATECULTURE: addstr("were disgusted by corporate malfeasance"); break;
         case VIEW_CEOSALARY: addstr("believed that CEO salaries are too great"); break;
         case VIEW_WOMEN: addstr("favored doing more for gender equality"); break;
         case VIEW_SEXUALFREEDOM: addstr("opposed laws restricting sexual behavior"); break; // Terra Vitae addition
         case VIEW_ATHLETICS: addstr("supported freedom to publically engage in athletics"); break; // Terra Vitae addition
         case VIEW_CIVILRIGHTS: addstr("felt more work was needed for racial equality"); break;
         case VIEW_GUNCONTROL: addstr("are concerned about gun violence"); break;
         case VIEW_DRUGS: if(law[LAW_DRUGS]>=1) addstr("supported keeping marijuana legal");
                          else addstr("believed in legalizing marijuana"); break;
         case VIEW_IMMIGRATION: if(law[LAW_IMMIGRATION]>=1) addstr("condemned unnecessary immigration regulations");
                                else addstr("wanted amnesty for illegal immigrants"); break;
            case VIEW_MILITARY: addstr("opposed increasing military spending"); break;
            case VIEW_UNITEDNATIONS: addstr("supported United Nations justice"); break;
         case VIEW_LIBERALCRIMESQUAD: addstr("respected the power of the Liberal Crime Squad"); break;
         case VIEW_LIBERALCRIMESQUADPOS: addstr("of these held the Liberal Crime Squad in high regard"); break;
         case VIEW_CONSERVATIVECRIMESQUAD: addstr("held the Conservative Crime Squad in contempt"); break;
         case VIEW_PRISONS: addstr("wanted to end prisoner abuse and torture"); break;
         case VIEW_ELECTIONS: addstr("thought elections were unfair"); break; // Terra Vitae addition
         case VIEW_BIODIVERSITY: addstr("care about endangered species"); break; // Terra Vitae addition
         case VIEW_RELIGION: addstr("support separation of church and state"); break; // Terra Vitae addition
         case VIEW_AMERINDIANS: addstr("care about "+AmerindianName()+" rights"); break; // Terra Vitae addition
         case VIEW_SUPERHUMANS: addstr("oppose government conscription of superhumans"); break; // Terra Vitae addition
         case VIEW_AMRADIO: addstr("do not like AM radio"); break;
         case VIEW_CABLENEWS: addstr("have a negative opinion of cable news programs"); break;
         //case VIEW_POLITICALVIOLENCE: addstr("thought political violence was justified");break;
         case VIEW_TERRAVITAE: addstr("think of Terra Vitae as heroes"); break; // Terra Vitae addition
         }
      }

      while(true)
      {
         int c=getkey();

         if(c=='x'||c==ENTER||c==ESC||c==SPACEBAR) return;
         else if(c==interface_pgup||c==KEY_UP||c==KEY_LEFT) { page--; break; }
         else if(c==interface_pgdn||c==KEY_DOWN||c==KEY_RIGHT) { page++; break; }
      }
   }


}

// Police accost your liberal!
void attemptarrest(Creature & liberal,const char* string,int clearformess)
{
   if(string)
   {
      if(clearformess) erase();
      else makedelimiter();

      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(8,1);
      addstr(liberal.name, gamelog);
      addstr(" is accosted by police while ", gamelog);
      addstr(string, gamelog);
      addstr("!", gamelog);
      gamelog.nextMessage();

      getkey();
   }

   // Chase sequence! Wee!
   makechasers(-1,5);

   if(!sitestory)
   {
      newsstoryst *ns=new newsstoryst;
      ns->type=NEWSSTORY_WANTEDARREST; // TODO: Make a more generic catch-all arrest story
      ns->loc=-1;
      newsstory.push_back(ns);
      sitestory=ns;
   }

   chaseseq.clean();
   chaseseq.location=location[liberal.location]->parent;
   footchase(liberal);
}

// While galavanting in public, your liberals may be ambushed by police
int checkforarrest(Creature & liberal,const char* string,int clearformess)
{
   bool arrest=false;

   if(!liberal.animalgloss && (liberal.is_naked() || liberal.is_indecent()) && LCSrandom(2))
   {
      criminalize(liberal,LAWFLAG_DISTURBANCE);

      newsstoryst *ns=new newsstoryst;
      ns->type=NEWSSTORY_NUDITYARREST;
      ns->loc=-1;
      newsstory.push_back(ns);
      sitestory=ns;

      arrest=true;
   }
   else if(liberal.heat>liberal.get_skill(SKILL_STREETSENSE)*10)
   {
      if(!LCSrandom(50))
      {
         newsstoryst *ns=new newsstoryst;
         ns->type=NEWSSTORY_WANTEDARREST;
         ns->loc=-1;
         newsstory.push_back(ns);
         sitestory=ns;

         arrest=true;
      }
   }

   if(arrest) attemptarrest(liberal,string,clearformess);
   return arrest;
}



/* misc activation related things */
// *JDSRETURN*
void funds_and_trouble(char &clearformess)
{  //ACTIVITIES FOR INDIVIDUALS
   vector<Creature *> trouble,hack,bury,solicit,tshirts,art,music,literature,graffiti,brownies,prostitutes,teachers,students,athletes,agents;

   for(int p=0;p<len(pool);p++)
   {
      if(!pool[p]->alive) continue;
      if(pool[p]->location==-1)
      {
         pool[p]->activity.type=ACTIVITY_NONE;
         continue;
      }
      switch(pool[p]->activity.type)
      {
         case ACTIVITY_TEACH_FIGHTING:
         case ACTIVITY_TEACH_POLITICS:
         case ACTIVITY_TEACH_COVERT:
            teachers.push_back(pool[p]);
            break;
         case ACTIVITY_CCFRAUD:
         case ACTIVITY_DOS_RACKET:
         case ACTIVITY_DOS_ATTACKS:
         case ACTIVITY_HACKING:
            hack.push_back(pool[p]);
            break;
         case ACTIVITY_GRAFFITI:
            graffiti.push_back(pool[p]);
            break;
         case ACTIVITY_TROUBLE:
            trouble.push_back(pool[p]);
            break;
         case ACTIVITY_COMMUNITYSERVICE:
            addjuice(*pool[p],1,0);
            change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,1,0,80);
            break;
         case ACTIVITY_SELL_TSHIRTS:
            tshirts.push_back(pool[p]);
            break;
         case ACTIVITY_SELL_ART:
            art.push_back(pool[p]);
            break;
         case ACTIVITY_SELL_MUSIC:
            music.push_back(pool[p]);
            break;
         case ACTIVITY_SELL_LITERATURE:
            literature.push_back(pool[p]);
            break;
         case ACTIVITY_DONATIONS:
            solicit.push_back(pool[p]);
            break;
         case ACTIVITY_SELL_DRUGS:
            brownies.push_back(pool[p]);
            break;
         case ACTIVITY_PROSTITUTION:
            prostitutes.push_back(pool[p]);
            break;
         case ACTIVITY_BURY:
            bury.push_back(pool[p]);
            pool[p]->activity.type=ACTIVITY_NONE;
            break;
         case ACTIVITY_CLINIC:
            hospitalize(find_clinic(*pool[p]),*pool[p]);
            pool[p]->activity.type=ACTIVITY_NONE;
            break;
         case ACTIVITY_STUDY_DEBATING:
         case ACTIVITY_STUDY_MARTIAL_ARTS:
         case ACTIVITY_STUDY_DRIVING:
         case ACTIVITY_STUDY_PSYCHOLOGY:
         case ACTIVITY_STUDY_FIRST_AID:
         case ACTIVITY_STUDY_LAW:
         case ACTIVITY_STUDY_DISGUISE:
         case ACTIVITY_STUDY_SCIENCE:
         case ACTIVITY_STUDY_BUSINESS:
            //case ACTIVITY_STUDY_COOKING:
         case ACTIVITY_STUDY_GYMNASTICS:
         case ACTIVITY_STUDY_ART:
         case ACTIVITY_STUDY_TEACHING:
         case ACTIVITY_STUDY_MUSIC:
         case ACTIVITY_STUDY_WRITING:
         case ACTIVITY_STUDY_LOCKSMITHING:
         case ACTIVITY_STUDY_COMPSCI:
         case ACTIVITY_STUDY_WEAVING:
         case ACTIVITY_STUDY_RELIGION:
         case ACTIVITY_STUDY_FENCING:
         case ACTIVITY_STUDY_MAGIC:
            students.push_back(pool[p]);
            break;
         case ACTIVITY_SLEEPER_JOINLCS:
            if(!location[find_homeless_shelter(*pool[p])]->siege.siege)
            {
               pool[p]->activity.type=ACTIVITY_NONE;
               pool[p]->flag &= ~CREATUREFLAG_SLEEPER;
               pool[p]->location = pool[p]->base = find_homeless_shelter(*pool[p]);
               if (pool[p]->flag & CREATUREFLAG_LOVESLAVE)
               {
                  //Terra Vitae: your sexual relationship is no longer secret, so you may be criminalized
                  for (int i = 0; i < pool.size(); i++)
                  {
                     if (pool[i]->id == pool[p]->hireid)
                        check_for_sexual_crimes(*pool[i], *pool[p], 'Q');
                  }
               }
               
               //Remove sleeper directors and stars for movies
               for (int f = 0; f < films.size(); f++)
               {
                  if (films[f]->leadid == pool[p]->id)
                  {
                     films[f]->leadid = -1;
                     films[f]->directorid = -1;
                     films[f]->releasestage = MOVIERELEASE_INSPIRED;
                     move(12, 0);
                     addstr("A movie (# ", gamelog);
                     addstr(films[f]->identifier);
                     addstr(") has been moved back to the drawing board thanks to ", gamelog);
                     addstr(pool[p]->name, gamelog);
                     addstr("'s withdrawl as the lead actor", gamelog);
                     gamelog.newline();
                     getch();
                  }
                  if (films[f]->directorid == pool[p]->id)
                  {
                     films[f]->leadid = -1;
                     films[f]->directorid = -1;
                     films[f]->releasestage = MOVIERELEASE_INSPIRED;
                     move(12, 0);
                     addstr("A movie (# ", gamelog);
                     addstr(films[f]->identifier);
                     addstr(") has been moved back to the drawing board thanks to ", gamelog);
                     addstr(pool[p]->name, gamelog);
                     addstr("'s withdrawl as the director", gamelog);
                     gamelog.newline();
                     getch();
                  }
               }
            }
            //Letters to the editor
         case ACTIVITY_WRITE_LETTERS:
            background_liberal_influence[randomissue()]+= pool[p]->skill_roll(SKILL_WRITING);
            pool[p]->train(SKILL_WRITING,LCSrandom(5)+1);
            break;
            //Guardian Essays
            //Basically letters to the editor, but four times as potent, and can backfire
         case ACTIVITY_WRITE_GUARDIAN:
            background_liberal_influence[randomissue()] += 4 * (pool[p]->skill_roll(SKILL_WRITING) - 5);
            pool[p]->train(SKILL_WRITING,LCSrandom(5)+1);
            break;
         case ACTIVITY_ATHLETICS: //Athletics; Terra Vitae mod
            athletes.push_back(pool[p]);
            break;
         case ACTIVITY_SECRETMISSION: //Secret mission, Terra Vitae mod
            agents.push_back(pool[p]);
            break;
      }
   }

	doActivitySolicitDonations(solicit, clearformess);
	doActivitySellTshirts(tshirts, clearformess);
	doActivitySellArt(art, clearformess);
   doActivitySellMusic(music, clearformess);
   doActivitySellLiterature(literature, clearformess);
	doActivitySellBrownies(brownies, clearformess);
  	doActivityHacking(hack, clearformess);
	doActivityGraffiti(graffiti, clearformess);
  	doActivityProstitution(prostitutes, clearformess);
  	doActivityLearn(students, clearformess);
  	doActivityTrouble(trouble, clearformess);
  	doActivityTeach(teachers, clearformess);
  	doActivityBury(bury, clearformess);
   doActivityAthletics(athletes, clearformess); //Athletics; Terra Vitae mod
   doActivityPlanSecretMission(agents); //Terra Vitae secret missions
}

void doActivitySolicitDonations(vector<Creature *> &solicit, char &clearformess)
{  //SOLICITORS
   long total_income=0;
   for(int s=0;s<len(solicit);s++)
   {
      if(!checkforarrest(*solicit[s],"soliciting donations",clearformess))
      {
         int clothingprofessionalism=solicit[s]->get_armor().get_professionalism()+1;
         //Terra Vitae: Supers get a bonus while wearing their costumes are more professional.
         if(solicit[s]->type==CREATURE_SUPERHERO||solicit[s]->type==CREATURE_SUPERCRIMINAL||solicit[s]->get_skill(SKILL_POWERS))
            if(solicit[s]->get_armor().get_itemtypename()=="ARMOR_BATTLESUIT"||solicit[s]->get_armor().get_itemtypename()=="ARMOR_COSTUME")
               clothingprofessionalism+=4;
         int income=solicit[s]->skill_roll(SKILL_PERSUASION)*clothingprofessionalism;

         // Country's alignment dramatically affects effectiveness
         // The more conservative the country, the more effective
         if(publicmood(-1)>90) income/=2;
         if(publicmood(-1)>65) income/=2;
         if(publicmood(-1)>35) income/=2;
         if(publicmood(-1)>10) income/=2;

         solicit[s]->income=income;

         total_income += income;

         solicit[s]->train(SKILL_PERSUASION,max(5-solicit[s]->get_skill(SKILL_PERSUASION),2));
      }
   }
   ledger.add_funds(total_income,INCOME_DONATIONS);
}

void doActivitySellTshirts(vector<Creature *> &tshirts, char &clearformess)
{
   for(int s=0;s<len(tshirts);s++)
   {
      if(!checkforarrest(*tshirts[s],"selling shirts",clearformess))
      {
         long money = (tshirts[s]->skill_roll(SKILL_TAILORING) +
                       tshirts[s]->skill_roll(SKILL_BUSINESS))/2;
         
         int issueid = randomissue();

         // Country's alignment affects effectiveness
         // In a Liberal country, there are many competing vendors
         if(publicmood(-1)>65) money/=2;
         if(publicmood(-1)>35) money/=2;

         //If you're selling epic shirts enough they'll have some political impact
         if(tshirts[s]->skill_check(SKILL_TAILORING,DIFFICULTY_FORMIDABLE))
         {
            background_liberal_influence[issueid]+=5;
            switch (LCSrandom(11))
            {
               case 0: CheckMovieInspiration(1, GENRE_ADVENTURE, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_TSHIRTSALES, tshirts[s]->id, 1); break;
               case 1: CheckMovieInspiration(1, GENRE_COMEDY, -1, issueid, ALIGN_ELITELIBERAL, INSPIRATION_TSHIRTSALES, tshirts[s]->id, 1); break;
               case 2: CheckMovieInspiration(1, GENRE_NOIR, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_TSHIRTSALES, tshirts[s]->id, 1); break;
               case 3: CheckMovieInspiration(1, GENRE_FANTASY, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_TSHIRTSALES, tshirts[s]->id, 1); break;
               case 4: CheckMovieInspiration(1, GENRE_MARTIALARTS, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_TSHIRTSALES, tshirts[s]->id, 1); break;
               case 5: CheckMovieInspiration(1, GENRE_MONSTER, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_TSHIRTSALES, tshirts[s]->id, 1); break;
               case 6: CheckMovieInspiration(1, GENRE_SPACEOPERA, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_TSHIRTSALES, tshirts[s]->id, 1); break;
               case 7: CheckMovieInspiration(1, GENRE_SPY, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_TSHIRTSALES, tshirts[s]->id, 1); break;
               case 8: CheckMovieInspiration(1, GENRE_SUPERHERO, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_TSHIRTSALES, tshirts[s]->id, 1); break;
               case 9: CheckMovieInspiration(1, GENRE_WESTERN, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_TSHIRTSALES, tshirts[s]->id, 1); break;
               case 10: CheckMovieInspiration(1, GENRE_DISASTER, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_TSHIRTSALES, tshirts[s]->id, 1); break;
            }
         }

         tshirts[s]->income=money;
         ledger.add_funds(money,INCOME_TSHIRTS);

         tshirts[s]->train(SKILL_TAILORING,max(7-tshirts[s]->get_skill(SKILL_TAILORING),2));
         tshirts[s]->train(SKILL_BUSINESS,max(7-tshirts[s]->get_skill(SKILL_BUSINESS),2));
      }
   }
}

void doActivitySellArt(vector<Creature *> &art, char &clearformess)
{
	for(int s=0;s<len(art);s++)
   {
      if(!checkforarrest(*art[s],"sketching portraits",clearformess))
      {
         long money = art[s]->skill_roll(SKILL_ART);
         
         int issueid = randomissue();

         // Country's alignment affects effectiveness
         // In a Liberal country, there are many competing vendors
         if(publicmood(-1)>65) money/=2;
         if(publicmood(-1)>35) money/=2;

         //Epic Liberal art may have positive political effect
         if(art[s]->skill_check(SKILL_ART,DIFFICULTY_FORMIDABLE))
         {
            background_liberal_influence[issueid]+=5;
            switch (LCSrandom(8))
            {
               case 0: CheckMovieInspiration(1, GENRE_ADVENTURE, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_ARTSALES, art[s]->id, 1); break;
               case 1: CheckMovieInspiration(1, GENRE_DRAMA, -1, issueid, ALIGN_ELITELIBERAL, INSPIRATION_ARTSALES, art[s]->id, 1); break;
               case 2: CheckMovieInspiration(1, GENRE_FANTASY, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_ARTSALES, art[s]->id, 1); break;
               case 3: CheckMovieInspiration(1, GENRE_MONSTER, -1, issueid, ALIGN_ELITELIBERAL, INSPIRATION_ARTSALES, art[s]->id, 1); break;
               case 4: CheckMovieInspiration(1, GENRE_NOIR, -1, issueid, ALIGN_ELITELIBERAL, INSPIRATION_ARTSALES, art[s]->id, 1); break;
               case 5: CheckMovieInspiration(1, GENRE_PORNOGRAPHY, -1, issueid, ALIGN_ELITELIBERAL, INSPIRATION_ARTSALES, art[s]->id, 1); break;
               case 6: CheckMovieInspiration(1, GENRE_WAR, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_ARTSALES, art[s]->id, 1); break;
               case 7: CheckMovieInspiration(1, GENRE_WESTERN, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_ARTSALES, art[s]->id, 1); break;
            }
         }

         art[s]->income=money;
         ledger.add_funds(money,INCOME_SKETCHES);

         art[s]->train(SKILL_ART,max(7-art[s]->get_skill(SKILL_ART),4));
      }
   }
}

void doActivitySellMusic(vector<Creature *> &music, char &clearformess)
{
   for(int s=0;s<len(music);s++)
   {
      if(!checkforarrest(*music[s],"playing music",clearformess))
      {
         long money = music[s]->skill_roll(SKILL_MUSIC)/2;
         bool has_instrument = music[s]->get_weapon().is_instrument();
         
         int issueid = randomissue();
         
         if(has_instrument) money*=4;
         
         // Country's alignment affects effectiveness
         // In a Liberal country, there are many competing vendors
         if(publicmood(-1)>65) money/=2;
         if(publicmood(-1)>35) money/=2;
         
         //Epic Liberal protest songs
         if(music[s]->skill_check(SKILL_MUSIC,DIFFICULTY_FORMIDABLE))
         {
            background_liberal_influence[randomissue()]+=has_instrument ? 10 : 5;
            switch (LCSrandom(8))
            {
               case 0: CheckMovieInspiration(1, GENRE_ACTION, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_MUSICSALES, music[s]->id, 1); break;
               case 1: CheckMovieInspiration(1, GENRE_ADVENTURE, -1, issueid, ALIGN_ELITELIBERAL, INSPIRATION_MUSICSALES, music[s]->id, 1); break;
               case 2: CheckMovieInspiration(1, GENRE_COMEDY, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_MUSICSALES, music[s]->id, 1); break;
               case 3: CheckMovieInspiration(1, GENRE_DISASTER, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_MUSICSALES, music[s]->id, 1); break;
               case 4: CheckMovieInspiration(1, GENRE_DRAMA, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_MUSICSALES, music[s]->id, 1); break;
               case 5: CheckMovieInspiration(1, GENRE_MYSTERY, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_MUSICSALES, music[s]->id, 1); break;
               case 6: CheckMovieInspiration(1, GENRE_ROMANCE, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_MUSICSALES, music[s]->id, 1); break;
               case 7: CheckMovieInspiration(1, GENRE_WESTERN, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_MUSICSALES, music[s]->id, 1); break;
            }
         }
         
         ledger.add_funds(money,INCOME_BUSKING);
         music[s]->income=money;
         
         if(has_instrument) music[s]->train(SKILL_MUSIC,max(7-music[s]->get_skill(SKILL_MUSIC),4));
         else music[s]->train(SKILL_MUSIC,max(5-music[s]->get_skill(SKILL_MUSIC),2));
      }
   }
}


void doActivitySellLiterature(vector<Creature *> &literature, char &clearformess)
{
   for(int s=0;s<len(literature);s++)
   {
      if(!checkforarrest(*literature[s],"selling books",clearformess))
      {
         long money = literature[s]->skill_roll(SKILL_WRITING);
         
         int issueid = randomissue();
         
         // Country's alignment affects effectiveness
         // In a Liberal country, there are many competing vendors
         if(publicmood(-1)>65) money/=2;
         if(publicmood(-1)>35) money/=2;
         
         //Epic Liberal novels
         if(literature[s]->skill_check(SKILL_WRITING,DIFFICULTY_SUPERHEROIC))
         {
            background_liberal_influence[randomissue()]+=5;
            switch (LCSrandom(10))
            {
               case 0: CheckMovieInspiration(25, GENRE_ADVENTURE, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_BOOKSALES, literature[s]->id, 1); break;
               case 1: CheckMovieInspiration(25, GENRE_COMEDY, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_BOOKSALES, literature[s]->id, 1); break;
               case 2: CheckMovieInspiration(25, GENRE_DRAMA, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_BOOKSALES, literature[s]->id, 1); break;
               case 3: CheckMovieInspiration(25, GENRE_FANTASY, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_BOOKSALES, literature[s]->id, 1); break;
               case 4: CheckMovieInspiration(25, GENRE_MYSTERY, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_BOOKSALES, literature[s]->id, 1); break;
               case 5: CheckMovieInspiration(25, GENRE_NOIR, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_BOOKSALES, literature[s]->id, 1); break;
               case 6: CheckMovieInspiration(25, GENRE_ROMANCE, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_BOOKSALES, literature[s]->id, 1); break;
               case 7: CheckMovieInspiration(25, GENRE_SCIFI, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_BOOKSALES, literature[s]->id, 1); break;
               case 8: CheckMovieInspiration(25, GENRE_SPACEOPERA, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_BOOKSALES, literature[s]->id, 1); break;
               case 9: CheckMovieInspiration(25, GENRE_WESTERN, issueid, -1, ALIGN_ELITELIBERAL, INSPIRATION_BOOKSALES, literature[s]->id, 1); break;
            }
         }
         
         ledger.add_funds(money,INCOME_NOVELS);
         literature[s]->income=money;
         
       literature[s]->train(SKILL_WRITING,max(5-literature[s]->get_skill(SKILL_WRITING),2));
      }
   }
}

void doActivitySellBrownies(vector<Creature *> &brownies, char &clearformess)
{
   for(int s=0;s<len(brownies);s++)
   {
      //Check for police search
      int dodgelawroll=LCSrandom(1+30*law[LAW_DRUGS]+3);

      //Saved by street sense?
      if(dodgelawroll==0)
         dodgelawroll=brownies[s]->skill_check(SKILL_STREETSENSE,DIFFICULTY_AVERAGE);

      if(dodgelawroll==0 && law[LAW_DRUGS]<=0) // Busted!
      {
         newsstoryst *ns=new newsstoryst;
         ns->type=NEWSSTORY_DRUGARREST;
         ns->loc=-1;
         newsstory.push_back(ns);
         sitestory=ns;

         criminalize(*brownies[s],LAWFLAG_BROWNIES);
         attemptarrest(*brownies[s],"selling brownies",clearformess);
      }

      long money = brownies[s]->skill_roll(SKILL_PERSUASION) +
                   brownies[s]->skill_roll(SKILL_BUSINESS) +
                   brownies[s]->skill_roll(SKILL_STREETSENSE);

      // more money when more illegal
      if(law[LAW_DRUGS]==-2) money*=4;
      if(law[LAW_DRUGS]==-1) money*=2;
      if(law[LAW_DRUGS]==1) money/=4;
      if(law[LAW_DRUGS]==2) money/=8;

      brownies[s]->income=money;
      ledger.add_funds(money,INCOME_BROWNIES);

      // Make the sale
      brownies[s]->train(SKILL_PERSUASION,max(4-brownies[s]->get_skill(SKILL_PERSUASION),1));
      // Know the streets
      brownies[s]->train(SKILL_STREETSENSE,max(7-brownies[s]->get_skill(SKILL_STREETSENSE),3));
      // Manage your money
      brownies[s]->train(SKILL_BUSINESS,max(10-brownies[s]->get_skill(SKILL_BUSINESS),3));
   }

}

void doActivityHacking(vector<Creature *> &hack, char &clearformess)
{
   
   if(len(hack))
   {
      vector<Creature *> cc,web,ddos,truehack;
      int movieodds[VIEWNUM];
      int criminalcheck = 0;
      
      for (int i = 0; i < VIEWNUM; i++)
         movieodds[i] = 0;

      //First, do accounting to figure out who's doing what
      for(int h=0;h<len(hack);h++)
      {
         switch(hack[h]->activity.type)
         {
         case ACTIVITY_CCFRAUD:
            hack[h]->train(SKILL_COMPUTERS,2);
            cc.push_back(hack[h]);
            break;
         case ACTIVITY_DOS_ATTACKS:
            hack[h]->train(SKILL_COMPUTERS,2);
            web.push_back(hack[h]);
            break;
         case ACTIVITY_DOS_RACKET:
            hack[h]->train(SKILL_COMPUTERS,4);
            ddos.push_back(hack[h]);
            break;
         case ACTIVITY_HACKING:
            hack[h]->train(SKILL_COMPUTERS,4);
            truehack.push_back(hack[h]);
            break;
         }
      }

      char msg[200] = {0};

      //MAJOR HACKING
      int hack_skill=0;
      for(int h=0;h<len(truehack);h++)
         hack_skill=MAX(hack_skill,truehack[h]->skill_roll(SKILL_COMPUTERS));

      if(DIFFICULTY_FORMIDABLE<=hack_skill+len(truehack)-1)
      {
         if(len(truehack)>1) strcpy(msg,"Your Hackers have ");
         else { strcpy(msg,truehack[0]->name); strcat(msg," has "); }

         int trackdif=0,juiceval=0;
         int short crime=0;

         switch(LCSrandom(12))
         {
            case 0:
            {
               strcat(msg,"pilfered files from a Corporate server.");

               Item *it=new Loot(*loottype[getloottype("LOOT_CORPFILES")]);
               location[hack[0]->location]->loot.push_back(it);

               trackdif=DIFFICULTY_FORMIDABLE;
               crime=LAWFLAG_INFORMATION;
               juiceval=10;
               break;
            }
            case 1: // *JDS* Penetrated government networks; don't get any loot, but do scare the info community
               strcat(msg,"caused a scare by breaking into a CIA network.");

               trackdif=DIFFICULTY_HEROIC;
               crime=LAWFLAG_INFORMATION;
               juiceval=25;
               change_public_opinion(VIEW_INTELLIGENCE,10,0,75);
               movieodds[VIEW_INTELLIGENCE] += trackdif;
               break;
            case 2:
               strcat(msg,"sabotaged a genetics research company's network.");

               trackdif=DIFFICULTY_FORMIDABLE;
               crime=LAWFLAG_INFORMATION;
               juiceval=10;
               change_public_opinion(VIEW_GENETICS,2,0,75);
               movieodds[VIEW_GENETICS] += trackdif / 2;
               movieodds[VIEW_CORPORATECULTURE] += trackdif / 4;
               break;
            case 3:
            {
               strcat(msg,"intercepted internal media emails.");

               Item *it;
               if(LCSrandom(2))it=new Loot(*loottype[getloottype("LOOT_CABLENEWSFILES")]);
               else it=new Loot(*loottype[getloottype("LOOT_AMRADIOFILES")]);
               location[hack[0]->location]->loot.push_back(it);

               trackdif=DIFFICULTY_FORMIDABLE;
               crime=LAWFLAG_INFORMATION;
               juiceval=10;
               break;
            }
            case 4:
               strcat(msg,"broke into military networks leaving LCS slogans.");

               trackdif=DIFFICULTY_HEROIC;
               crime=LAWFLAG_INFORMATION;
               juiceval=10;
               change_public_opinion(VIEW_LIBERALCRIMESQUAD,5,0,75);
               movieodds[VIEW_MILITARY] += trackdif;
               break;
            case 5:
            {
               strcat(msg,"uncovered information on dangerous research.");

               Item *it=new Loot(*loottype[getloottype("LOOT_RESEARCHFILES")]);
               location[hack[0]->location]->loot.push_back(it);

               trackdif=DIFFICULTY_FORMIDABLE;
               crime=LAWFLAG_INFORMATION;
               juiceval=10;
               break;
            }
            case 6:
            {
               strcat(msg,"discovered evidence of judicial corruption.");

               Item *it=new Loot(*loottype[getloottype("LOOT_JUDGEFILES")]);
               location[hack[0]->location]->loot.push_back(it);

               trackdif=DIFFICULTY_FORMIDABLE;
               crime=LAWFLAG_INFORMATION;
               juiceval=10;
               break;
            }
            case 7:
            {
               strcat(msg,"subverted a Conservative family forum.");

               trackdif=DIFFICULTY_FORMIDABLE;
               crime=LAWFLAG_INFORMATION;
               juiceval=10;
               change_public_opinion(VIEW_GAY,2,0,75);
               change_public_opinion(VIEW_WOMEN,2,0,75);
               change_public_opinion(VIEW_SEXUALFREEDOM,2,0,75);
               movieodds[VIEW_GAY] += trackdif / 2;
               movieodds[VIEW_WOMEN] += trackdif / 2;
               movieodds[VIEW_SEXUALFREEDOM] += trackdif / 2;
               break;
            }
            case 8:
            {
               strcat(msg,"spread videos of racist police brutality.");

               trackdif=DIFFICULTY_FORMIDABLE;
               crime=LAWFLAG_INFORMATION;
               juiceval=10;
               change_public_opinion(VIEW_POLICEBEHAVIOR,2,0,75);
               change_public_opinion(VIEW_CIVILRIGHTS,2,0,75);
               movieodds[VIEW_POLICEBEHAVIOR] += trackdif / 2;
               movieodds[VIEW_CIVILRIGHTS] += trackdif / 3;
               movieodds[VIEW_AMERINDIANS] += trackdif / 4;
               break;
            }
            case 9:
            {
               strcat(msg,"published emails revealing CEO tax evasion.");
               //Scambaiting, except you're baiting a CEO

               trackdif=DIFFICULTY_FORMIDABLE;
               crime=LAWFLAG_INFORMATION;
               juiceval=10;
               change_public_opinion(VIEW_CEOSALARY,2,0,75);
               change_public_opinion(VIEW_TAXES,2,0,75);
               movieodds[VIEW_CEOSALARY] += trackdif / 4;
               movieodds[VIEW_TAXES] += trackdif / 2;
               break;
            }
            case 10:
            {
               strcat(msg,"revealed huge political bias in INS processes.");

               trackdif=DIFFICULTY_FORMIDABLE;
               crime=LAWFLAG_INFORMATION;
               juiceval=10;
               change_public_opinion(VIEW_IMMIGRATION,2,0,75);
               change_public_opinion(VIEW_FREESPEECH,2,0,75);
               movieodds[VIEW_IMMIGRATION] += trackdif;
               break;
            }
            case 11:
            {
               strcat(msg,"published government research on mutant powers.");

               trackdif=DIFFICULTY_HEROIC;
               crime=LAWFLAG_INFORMATION;
               juiceval=25;
               change_public_opinion(VIEW_SUPERHUMANS,10,0,75);
               change_public_opinion(VIEW_GENETICS,10,0,75);
               movieodds[VIEW_SUPERHUMANS] += 10;
               break;
            }
         }

         if(trackdif>hack_skill + LCSrandom(5)-2)
         {
            for(int h=0;h<len(truehack);h++)
               criminalize(*hack[h],crime);
            criminalcheck = 1;
         }

         // Award juice to the hacking team for a job well done
         for(int h=0;h<len(truehack);h++)
            addjuice(*truehack[h],juiceval,200);
      }
      else if(DIFFICULTY_HARD<=hack_skill+len(truehack)-1)
      {
         int issue=LCSrandom(VIEWNUM-6),crime=LAWFLAG_INFORMATION,trackdif=DIFFICULTY_HEROIC;

         // Maybe do a switch on issue here to specify which website it was, but I don't feel like
         // doing that right now

         if(len(truehack)>1) strcpy(msg,"Your hackers have ");
         else { strcpy(msg,truehack[0]->name); strcat(msg," has "); }

         switch(LCSrandom(4))
         {
         case 0: strcat(msg,"defaced");crime=LAWFLAG_INFORMATION; break;
         case 1: strcat(msg,"knocked out");crime=LAWFLAG_COMMERCE; break;
         case 2: strcat(msg,"threatened");crime=LAWFLAG_SPEECH; break;
         case 3: strcat(msg,"hacked");crime=LAWFLAG_INFORMATION; break;
         }
         strcat(msg," a ");
         switch(LCSrandom(5))
         {
            case 0: strcat(msg,"corporate website"); movieodds[VIEW_CORPORATECULTURE] += trackdif; break;
         case 1: strcat(msg,"Conservative forum"); movieodds[VIEW_AMRADIO] += trackdif / 2; break;
         case 2: strcat(msg,"Conservative blog");  movieodds[VIEW_CABLENEWS] += trackdif / 2; break;
         case 3: strcat(msg,"news website"); movieodds[VIEW_CABLENEWS] += trackdif; break;
         case 4: strcat(msg,"government website"); movieodds[VIEW_ELECTIONS] += trackdif / 2; break;
         }
         strcat(msg,".");

         change_public_opinion(issue,1);
         movieodds[issue] += trackdif / 4;

         if(trackdif>hack_skill+LCSrandom(5)-2)
         {
            for(int h=0;h<len(truehack);h++)
               criminalize(*truehack[h],crime);
            criminalcheck = 1;
         }

         // Award juice to the hacking team for a job well done
         for(int h=0;h<len(truehack);h++)
            addjuice(*truehack[h],5,100);
      }

      if(msg[0])
      {
         if(clearformess) erase();
         else makedelimiter();

         set_color(COLOR_WHITE,COLOR_BLACK,1);
         move(8,1);

         addstr(msg, gamelog);
         gamelog.nextMessage();
         msg[0]=0;

         getkey();
      }

      //CREDIT CARD FRAUD
      for(int h=0;h<len(cc);h++)
      {
         hack_skill = cc[h]->skill_roll(SKILL_COMPUTERS);
         int difficulty = DIFFICULTY_CHALLENGING;

         if(difficulty<=hack_skill)
         {
            // *JDS* You get between $1 and $100, plus an extra $1-50 every
            // time you pass a check against your hacking skill, where chance of
            // failure is one over the adjusted hackers' skill divided by four. Once
            // a check fails, no more money is gained. This check will be made
            // up to 20 times, at which point the loop breaks. The skill check
            // here doesn't take into account funding.
            int fundgain=LCSrandom(101);
            while(difficulty<hack_skill)
            {
               fundgain+=LCSrandom(51);
               difficulty+=2;
            }
            ledger.add_funds(fundgain,INCOME_CCFRAUD);

            cc[h]->income = fundgain / len(cc);

            if(fundgain/25>LCSrandom(hack_skill+1))
               criminalize(*cc[h],LAWFLAG_CCFRAUD);
         }

         if(msg[0])
         {
            if(clearformess) erase();
            else makedelimiter();

            set_color(COLOR_WHITE,COLOR_BLACK,1);
            move(8,1);

            addstr(msg, gamelog); //TODO: Log this?
            gamelog.nextMessage();
            msg[0]=0;

            getkey();
         }
      }
      
      for (int i = 0; i < VIEWNUM; i++)
      {
         int randomgenre;
         
         if (LCSrandom(3))
            randomgenre = GENRE_SCIFI;
         else if (LCSrandom(2))
            randomgenre = GENRE_SUPERHERO;
         else
            randomgenre = GENRE_ACTION;
         
         if (criminalcheck)
            CheckMovieInspiration(movieodds[i], randomgenre, VIEW_LIBERALCRIMESQUAD, i, ALIGN_LIBERAL, INSPIRATION_HACKING, -1, 1);
         else
            CheckMovieInspiration(movieodds[i], randomgenre, VIEW_LIBERALCRIMESQUADPOS, i, ALIGN_ELITELIBERAL, INSPIRATION_HACKING, -1, 1);
      }
   }

}

void doActivityGraffiti(vector<Creature *> &graffiti, char &clearformess)
{
	int s;

   if(len(graffiti))
   {
      for(s=0;s<len(graffiti);s++)
      {
         if(!graffiti[s]->get_weapon().can_graffiti())
         {

            if(clearformess) erase();
            else makedelimiter();

            set_color(COLOR_WHITE,COLOR_BLACK,1);
            move(8,1);
            addstr(graffiti[s]->name, gamelog);

            //Check base inventory for a spraycan
            bool foundone=false;
            for(int i=0;i<len(location[graffiti[s]->base]->loot);i++)
            {
               if(location[graffiti[s]->base]->loot[i]->is_weapon())
               {
                  Weapon *w = static_cast<Weapon*>(location[graffiti[s]->base]->loot[i]); //cast -XML
                  if(w->can_graffiti())
                  {
                     addstr(" grabbed a ", gamelog);
                     addstr(w->get_name(), gamelog);
                     addstr(" from ", gamelog);
                     addstr(location[graffiti[s]->base]->getname()); //TODO: Explicitly log it, or will the game log it?
                     addstr(".", gamelog);

                     getkey();

                     graffiti[s]->give_weapon(*w,&(location[graffiti[s]->base]->loot));

                     if(location[graffiti[s]->base]->loot[i]->empty())
                        delete_and_remove(location[graffiti[s]->base]->loot,i);
                     foundone = true;
                     break;
                  }
               }
            }

            if(!foundone && ledger.get_funds()>=20)
            {
               ledger.subtract_funds(20,EXPENSE_SHOPPING);
               addstr(" bought spraypaint for graffiti.", gamelog);

               getkey();

               Weapon spray(*weapontype[getweapontype("WEAPON_SPRAYCAN")]);
               graffiti[s]->give_weapon(spray,&location[graffiti[s]->base]->loot);
            }
            else if (!foundone)
            {
               addstr(" needs a spraycan equipped to do graffiti.", gamelog);
               graffiti[s]->activity.type=ACTIVITY_NONE;

               getkey();
            }
            gamelog.nextMessage(); //Next message now so that we don't have to type it for every case.
         }

         int issue=VIEW_LIBERALCRIMESQUAD,power=1;

         if(clearformess) erase();
         else makedelimiter();

         if(!LCSrandom(10) &&
            !(graffiti[s]->skill_check(SKILL_STREETSENSE,DIFFICULTY_AVERAGE)))
         {
            if(clearformess) erase();
            else makedelimiter();

            set_color(COLOR_WHITE,COLOR_BLACK,1);
            move(8,1);

            addstr(graffiti[s]->name, gamelog);
            addstr(" was spotted by the police", gamelog);
            criminalize(*graffiti[s],LAWFLAG_VANDALISM);
            graffiti[s]->train(SKILL_STREETSENSE,20);

            if(graffiti[s]->activity.arg!=-1)
            {
               addstr(" while working on the mural!", gamelog);
               graffiti[s]->activity.arg=-1;
            }
            else addstr(" while spraying an LCS tag!", gamelog);
            gamelog.nextMessage();

            newsstoryst *ns=new newsstoryst;
            ns->type=NEWSSTORY_GRAFFITIARREST;
            ns->loc=-1;
            ns->positive=0;
            newsstory.push_back(ns);
            sitestory=ns;

            getkey();

            attemptarrest(*graffiti[s],NULL,clearformess);
         }
         else if(graffiti[s]->activity.arg!=-1)
         {
            power=0;
            if(!LCSrandom(3))
            {
               issue=graffiti[s]->activity.arg;
               power=graffiti[s]->skill_roll(SKILL_ART)/3;

               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               addstr(graffiti[s]->name, gamelog);
               addstr(" has completed a", gamelog);
               if(power>3)addstr(" beautiful", gamelog);
               addstr(" mural about ", gamelog);
               addstr(getview(issue,false), gamelog);
               addstr(".", gamelog);
               gamelog.nextMessage();
               
               graffiti[s]->activity.arg=-1;
               addjuice(*graffiti[s],power,power*20);
               change_public_opinion(issue,power);
               graffiti[s]->train(SKILL_ART,MAX(10-graffiti[s]->get_skill(SKILL_ART)/2,1));

               getkey();
               
               switch (LCSrandom(4))
               {
                  case 0: CheckMovieInspiration(power, GENRE_DRAMA, issue, -1, ALIGN_ELITELIBERAL, INSPIRATION_GRAFFITI, graffiti[s]->id, 1); break;
                  case 1: CheckMovieInspiration(power, GENRE_NOIR, issue, -1, ALIGN_ELITELIBERAL, INSPIRATION_GRAFFITI, graffiti[s]->id, 1); break;
                  case 2: CheckMovieInspiration(power, GENRE_ROMANCE, issue, -1, ALIGN_ELITELIBERAL, INSPIRATION_GRAFFITI, graffiti[s]->id, 1); break;
                  case 3: CheckMovieInspiration(power, GENRE_SUPERHERO, issue, -1, ALIGN_ELITELIBERAL, INSPIRATION_GRAFFITI, graffiti[s]->id, 1); break;
               }
            }
            else
            {
               power=0;
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               addstr(graffiti[s]->name, gamelog);
               addstr(" works through the night on a large mural.", gamelog);
               gamelog.nextMessage();
               graffiti[s]->train(SKILL_ART,MAX(10-graffiti[s]->get_skill(SKILL_ART)/2,1));

               getkey();
            }
         }
         else if(!LCSrandom(MAX(30-graffiti[s]->get_skill(SKILL_ART)*2,5)))
         {
            issue=randomissue();
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            move(8,1);
            addstr(graffiti[s]->name, gamelog);
            addstr(" has begun work on a large mural about ", gamelog);
            addstr(getview(issue,false), gamelog);
            addstr(".", gamelog);
            gamelog.nextMessage();
            graffiti[s]->activity.arg=issue;
            power=0;
            graffiti[s]->train(SKILL_ART,MAX(10-graffiti[s]->get_skill(SKILL_ART)/2,1));

            getkey();
         }

         graffiti[s]->train(SKILL_ART,MAX(4-graffiti[s]->get_skill(SKILL_ART),0));
         if(issue==VIEW_LIBERALCRIMESQUAD)
         {
            change_public_opinion(VIEW_LIBERALCRIMESQUAD,LCSrandom(2),0,65);
            change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,!LCSrandom(8),0,65);
            public_interest[issue]+=power;
         }
         else
         {
            change_public_opinion(VIEW_LIBERALCRIMESQUAD,LCSrandom(2)+1,0,85);
            change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,!LCSrandom(4),0,65);
            public_interest[issue]+=power;
            background_liberal_influence[issue]+=power;
         }
      }
   }
}

void doActivityProstitution(vector<Creature *> &prostitutes, char &clearformess)
{
   for(int p=len(prostitutes)-1;p>=0;p--)
   {
      // Business once every three days or so
      if(LCSrandom(3)) continue;

      //char num[20];

      long fundgain=0;
      char caught=0;

      // Skill determies how much money you get
      int performance = prostitutes[p]->skill_roll(SKILL_SEDUCTION);
      if(performance>DIFFICULTY_HEROIC)
         fundgain=LCSrandom(201)+200;
      else
         fundgain=LCSrandom(10*performance)+10*performance;

      // Street sense check or deal with slimy people that reduce dignity and juice
      if(!LCSrandom(3) &&
         !(prostitutes[p]->skill_check(SKILL_STREETSENSE,DIFFICULTY_AVERAGE)))
      {
         addjuice(*prostitutes[p],-!LCSrandom(3), -20);
      }

      // Gain seduction and street sense
      prostitutes[p]->train(SKILL_SEDUCTION,MAX(10-prostitutes[p]->get_skill(SKILL_SEDUCTION),0));
      prostitutes[p]->train(SKILL_STREETSENSE,MAX(10-prostitutes[p]->get_skill(SKILL_STREETSENSE),0));


      if(!LCSrandom(50)) // Police sting?
      {
         if(!(prostitutes[p]->skill_check(SKILL_STREETSENSE,DIFFICULTY_AVERAGE))) // Street sense to avoid
         {
            if(clearformess) erase();
            else makedelimiter();

            set_color(COLOR_WHITE,COLOR_BLACK,1);
            move(8,1);
            addstr(prostitutes[p]->name, gamelog);
            addstr(" has been arrested in a prostitution sting.", gamelog);
            gamelog.nextMessage();

            addjuice(*prostitutes[p],-7,-30);

            getkey();

            caught=1;

            removesquadinfo(*prostitutes[p]);
            prostitutes[p]->carid=-1;
            prostitutes[p]->location=find_police_station(*prostitutes[p]);
            prostitutes[p]->drop_weapons_and_clips(NULL);
            prostitutes[p]->activity.type=ACTIVITY_NONE;
            criminalize(*prostitutes[p],LAWFLAG_PROSTITUTION);
         }
         else
         {
            if(clearformess) erase();
            else makedelimiter();

            set_color(COLOR_WHITE,COLOR_BLACK,1);
            move(8,1);
            addstr(prostitutes[p]->name, gamelog);
            addstr(" was nearly caught in a prostitution sting.", gamelog);
            gamelog.nextMessage();
            
            addjuice(*prostitutes[p],5,0);

            getkey();
         }
      }

      if(!caught)
      {
         prostitutes[p]->train(SKILL_STREETSENSE,MAX(5-prostitutes[p]->get_skill(SKILL_STREETSENSE),0));
         ledger.add_funds(fundgain,INCOME_PROSTITUTION);
         prostitutes[p]->income = fundgain;
      }
   }
}

void doActivityLearn(vector<Creature *> &students, char &clearformess)
{
   for(int s=len(students)-1;s>=0;s--)
   {
	   if(ledger.get_funds()<60) break;
	   ledger.subtract_funds(60,EXPENSE_TRAINING);
	   int skill[2] = {-1, -1};
	   int effectiveness[2] = {40, 40};
      switch(students[s]->activity.type)
      {
         case ACTIVITY_STUDY_DEBATING:
            skill[0] = SKILL_PERSUASION;
            break;
         case ACTIVITY_STUDY_MARTIAL_ARTS:
            skill[0] = SKILL_HANDTOHAND;
            break;
         case ACTIVITY_STUDY_DRIVING:
            skill[0] = SKILL_DRIVING;
            break;
         case ACTIVITY_STUDY_PSYCHOLOGY:
            skill[0] = SKILL_PSYCHOLOGY;
            break;
         case ACTIVITY_STUDY_FIRST_AID:
            skill[0] = SKILL_FIRSTAID;
            break;
         case ACTIVITY_STUDY_LAW:
            skill[0] = SKILL_LAW;
            break;
         case ACTIVITY_STUDY_DISGUISE:
            skill[0] = SKILL_DISGUISE;
            break;
         case ACTIVITY_STUDY_SCIENCE:
            skill[0] = SKILL_SCIENCE;
            break;
         case ACTIVITY_STUDY_BUSINESS:
            skill[0] = SKILL_BUSINESS;
            break;
            //case ACTIVITY_STUDY_COOKING:
            //   skill[0] = SKILL_COOKING;
            //   break;
         case ACTIVITY_STUDY_GYMNASTICS:
            skill[0] = SKILL_DODGE;
            break;
         case ACTIVITY_STUDY_LOCKSMITHING:
            skill[0] = SKILL_SECURITY;
            break;
         case ACTIVITY_STUDY_MUSIC:
            skill[0] = SKILL_MUSIC;
            break;
         case ACTIVITY_STUDY_ART:
            skill[0] = SKILL_ART;
            break;
         case ACTIVITY_STUDY_TEACHING:
            skill[0] = SKILL_TEACHING;
            break;
         case ACTIVITY_STUDY_WRITING:
            skill[0] = SKILL_WRITING;
            break;
         case ACTIVITY_STUDY_COMPSCI:
            skill[0] = SKILL_COMPUTERS;
            break;
         case ACTIVITY_STUDY_WEAVING:
            skill[0] = SKILL_TAILORING;
            break;
         case ACTIVITY_STUDY_RELIGION:
            skill[0] = SKILL_RELIGION;
            break;
         case ACTIVITY_STUDY_FENCING:
            skill[0] = SKILL_SWORD;
            break;
         case ACTIVITY_STUDY_MAGIC:
            skill[0] = SKILL_MAGIC;
            break;
      }
      
      
	   bool worthcontinuing=false;
	   for(int i=0; i<2; i++)
		   if(skill[i]!=-1)
		   {  // rapid decrease in effectiveness as your skill gets higher.
            effectiveness[i] /= (students[s]->get_skill(skill[i])+1);
			   if(effectiveness[i]<1)
               effectiveness[i]=1;
		      students[s]->train(skill[i],effectiveness[i]);
            if(students[s]->get_skill(skill[i]) < students[s]->skill_cap(skill[i],true))
				   worthcontinuing=true;
		   }
	   if (!worthcontinuing)
	   {
		   students[s]->activity.type=ACTIVITY_NONE;
         set_color(COLOR_WHITE,COLOR_BLACK,1);
         move(8,1);
         addstr(students[s]->name, gamelog);
         addstr(" has learned as much as ", gamelog);
         addstr(students[s]->heshe(), gamelog);
         addstr(" can.", gamelog);
         gamelog.nextMessage();

         getkey();
	   }
   }
}

void doActivityTrouble(vector<Creature *> &trouble, char &clearformess)
{
   if(len(trouble))
   {
      long juiceval=0;
      char done=0;
      short crime=0;
      int issueid = -1;

      if(clearformess) erase();
      else makedelimiter();

      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(8,1);
      if(len(trouble)>1) addstr("Your Activists have ",gamelog);
      else { addstr(trouble[0]->name,gamelog); addstr(" has ",gamelog); }

      int power=0;
      for(int t=0;t<len(trouble);t++)
         power+=trouble[t]->skill_roll(SKILL_PERSUASION)+
                trouble[t]->skill_roll(SKILL_STREETSENSE);

      int mod=1;
      if(LCSrandom(10)<power) mod++;
      if(LCSrandom(20)<power) mod++;
      if(LCSrandom(40)<power) mod++;
      if(LCSrandom(60)<power) mod++;
      if(LCSrandom(80)<power) mod++;
      if(LCSrandom(100)<power) mod++;

      do
      {
         switch(LCSrandom(11))
         {
            case 0:
               addstr("run around uptown splashing paint on fur coats!", gamelog);
               juiceval=2;
               crime=LAWFLAG_ASSAULT;
               change_public_opinion(VIEW_LIBERALCRIMESQUAD,mod);
               change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,mod>>1,0,70);
               public_interest[VIEW_ANIMALRESEARCH]+=mod;
               background_liberal_influence[VIEW_ANIMALRESEARCH]+=mod;
               crime=LAWFLAG_DISTURBANCE;
               done=1;
               CheckMovieInspiration(mod, GENRE_MONSTER, VIEW_LIBERALCRIMESQUAD, VIEW_ANIMALRESEARCH, ALIGN_LIBERAL + (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50), INSPIRATION_TROUBLE, -1, 1);
               issueid = VIEW_ANIMALRESEARCH;
               break;
            case 1:
            {
               if(law[LAW_GAY]<2)
               {
                  addstr("disrupted a traditional wedding at a church!", gamelog);
                  change_public_opinion(VIEW_LIBERALCRIMESQUAD,mod);
                  change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,mod,0,70);
                  public_interest[VIEW_GAY]+=mod;
                  background_liberal_influence[VIEW_GAY]+=mod;
                  juiceval=2;
                  crime=LAWFLAG_DISTURBANCE;
                  done=1;
                  CheckMovieInspiration(mod, GENRE_COMEDY, VIEW_LIBERALCRIMESQUAD, VIEW_GAY, ALIGN_LIBERAL + (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50), INSPIRATION_TROUBLE, -1, 1);
                  issueid = VIEW_GAY;
               }
               break;
            }
            case 2:
            {
               if(law[LAW_SEXUALFREEDOM]<2)
               {
                  addstr("posted horrifying dead abortion doctor pictures downtown!", gamelog);
                  change_public_opinion(VIEW_LIBERALCRIMESQUAD,mod);
                  change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,mod,0,70);
                  public_interest[VIEW_SEXUALFREEDOM]+=mod;
                  background_liberal_influence[VIEW_SEXUALFREEDOM]+=mod;
                  issueid = VIEW_SEXUALFREEDOM;
                  if (law[LAW_FREESPEECH] == -2)
                  {
                     juiceval = 2;
                     crime = LAWFLAG_SPEECH;
                     CheckMovieInspiration(mod, GENRE_HORROR, VIEW_LIBERALCRIMESQUAD, VIEW_SEXUALFREEDOM, ALIGN_LIBERAL + (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50), INSPIRATION_TROUBLE, -1, 1);
                  }
                  else
                     juiceval = 1;
                  CheckMovieInspiration(mod / 2, GENRE_HORROR, VIEW_SEXUALFREEDOM, -1, ALIGN_LIBERAL + (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50), INSPIRATION_TROUBLE, -1, 1);
                  done=1;
               }
               break;
            }
            case 3:
            {
               if(law[LAW_POLICEBEHAVIOR]<2)
               {
                  addstr("gone downtown and reenacted a police beating!", gamelog);
                  change_public_opinion(VIEW_LIBERALCRIMESQUAD,mod);
                  change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,mod,0,70);
                  public_interest[VIEW_POLICEBEHAVIOR]+=mod;
                  background_liberal_influence[VIEW_POLICEBEHAVIOR]+=mod;
                  issueid = VIEW_POLICEBEHAVIOR;
                  juiceval=2;
                  crime=LAWFLAG_DISTURBANCE;
                  done=1;
                  CheckMovieInspiration(mod, GENRE_NOIR, VIEW_LIBERALCRIMESQUAD, VIEW_POLICEBEHAVIOR, ALIGN_LIBERAL + (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50), INSPIRATION_TROUBLE, -1, 1);
               }
               break;
            }
            case 4:
            {
               if(law[LAW_NUCLEARPOWER]<2)
               {
                  if(len(trouble)>1)addstr("dressed up and pretended to be radioactive mutants!", gamelog);
                  else addstr("dressed up and pretended to be a radioactive mutant!", gamelog);
                  change_public_opinion(VIEW_LIBERALCRIMESQUAD,mod);
                  change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,mod,0,70);
                  public_interest[VIEW_NUCLEARPOWER]+=mod;
                  background_liberal_influence[VIEW_NUCLEARPOWER]+=mod;
                  issueid = VIEW_NUCLEARPOWER;
                  juiceval=2;
                  crime=LAWFLAG_DISTURBANCE;
                  done=1;
                  CheckMovieInspiration(mod, GENRE_HORROR, VIEW_LIBERALCRIMESQUAD, VIEW_NUCLEARPOWER, ALIGN_LIBERAL + (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50), INSPIRATION_TROUBLE, -1, 1);
                  CheckMovieInspiration(mod, GENRE_SCIFI, VIEW_LIBERALCRIMESQUAD, VIEW_NUCLEARPOWER, ALIGN_LIBERAL + (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50), INSPIRATION_TROUBLE, -1, 1);
                  CheckMovieInspiration(mod / 2, GENRE_SUPERHERO, VIEW_NUCLEARPOWER, -1, ALIGN_LIBERAL + (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50), INSPIRATION_TROUBLE, -1, 1);
               }
               break;
            }
            case 5:
            {
               if(law[LAW_POLLUTION]<2)
               {
                  addstr("squirted business people with fake polluted water!", gamelog);
                  change_public_opinion(VIEW_LIBERALCRIMESQUAD,mod);
                  change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,mod,0,70);
                  public_interest[VIEW_POLLUTION]+=mod;
                  background_liberal_influence[VIEW_POLLUTION]+=mod;
                  issueid = VIEW_POLLUTION;
                  juiceval=2;
                  crime=LAWFLAG_DISTURBANCE;
                  done=1;
                  CheckMovieInspiration(mod, GENRE_DISASTER, VIEW_LIBERALCRIMESQUAD, VIEW_POLLUTION, ALIGN_LIBERAL + (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50), INSPIRATION_TROUBLE, -1, 1);
               }
               break;
            }
            case 6:
            {
               if(law[LAW_DEATHPENALTY]<2)
               {
                  addstr("distributed fliers graphically illustrating executions!", gamelog);
                  change_public_opinion(VIEW_LIBERALCRIMESQUAD,mod);
                  change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,mod,0,70);
                  public_interest[VIEW_DEATHPENALTY]+=mod;
                  background_liberal_influence[VIEW_DEATHPENALTY]+=mod;
                  issueid = VIEW_DEATHPENALTY;
                  if (law[LAW_FREESPEECH] == -2)
                  {
                     juiceval = 2;
                     crime = LAWFLAG_SPEECH;
                     CheckMovieInspiration(mod, GENRE_HORROR, VIEW_LIBERALCRIMESQUAD, VIEW_DEATHPENALTY, ALIGN_LIBERAL + (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50), INSPIRATION_TROUBLE, -1, 1);
                  }
                  else
                     juiceval = 1;
                  CheckMovieInspiration(mod / 2, GENRE_DRAMA, VIEW_DEATHPENALTY, -1, ALIGN_LIBERAL + (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50), INSPIRATION_TROUBLE, -1, 1);
                  done=1;
               }
               break;
            }
            case 7:
            {
               addstr("distributed fliers graphically illustrating CIA torture!", gamelog);
               change_public_opinion(VIEW_LIBERALCRIMESQUAD,mod);
               change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,mod,0,70);
               public_interest[VIEW_TORTURE]+=mod;
               background_liberal_influence[VIEW_TORTURE]+=mod;
               issueid = VIEW_TORTURE;
               if (law[LAW_FREESPEECH] == -2)
               {
                  juiceval = 2;
                  crime = LAWFLAG_SPEECH;
                  CheckMovieInspiration(mod, GENRE_SPY, VIEW_LIBERALCRIMESQUAD, VIEW_TORTURE, ALIGN_LIBERAL + (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50), INSPIRATION_TROUBLE, -1, 1);
                  CheckMovieInspiration(mod, GENRE_HORROR, VIEW_LIBERALCRIMESQUAD, VIEW_TORTURE, ALIGN_LIBERAL + (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50), INSPIRATION_TROUBLE, -1, 1);
               }
               else
                  juiceval = 1;
               CheckMovieInspiration(mod / 2, GENRE_SPY, VIEW_TORTURE, -1, ALIGN_LIBERAL + (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50), INSPIRATION_TROUBLE, -1, 1);
               CheckMovieInspiration(mod / 2, GENRE_HORROR, VIEW_TORTURE, -1, ALIGN_LIBERAL + (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50), INSPIRATION_TROUBLE, -1, 1);
               done=1;
               break;
            }
            case 8:
            {
               addstr("burned a corporate symbol and denounced capitalism!", gamelog);
               change_public_opinion(VIEW_LIBERALCRIMESQUAD,mod);
               change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,mod,0,70);
               public_interest[VIEW_CORPORATECULTURE]+=mod;
               background_liberal_influence[VIEW_CORPORATECULTURE]+=mod;
               issueid = VIEW_CORPORATECULTURE;
               if(law[LAW_CORPORATE]==-2)
               {               // In extreme corporate culture cases this should give a flag burning charge! -- kviiri
                  juiceval=2;  // Done -- SlatersQuest
                  crime=LAWFLAG_BURNFLAG;
                  CheckMovieInspiration(mod, GENRE_SCIFI, VIEW_LIBERALCRIMESQUAD, VIEW_CORPORATECULTURE, ALIGN_LIBERAL + (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50), INSPIRATION_TROUBLE, -1, 1);
               }
               else juiceval=1;
               done=1;
               CheckMovieInspiration(mod / 2, GENRE_SCIFI, VIEW_CORPORATECULTURE, -1, ALIGN_LIBERAL + (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50), INSPIRATION_TROUBLE, -1, 1);
               break;
            }
            case 9:
            {
               addstr("set up a mock sweatshop in the middle of the mall!", gamelog);
               change_public_opinion(VIEW_LIBERALCRIMESQUAD,mod);
               change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,mod,0,70);
               public_interest[VIEW_SWEATSHOPS]+=mod;
               background_liberal_influence[VIEW_SWEATSHOPS]+=mod;
               issueid = VIEW_SWEATSHOPS;
               juiceval+=1;
               done=1;
               CheckMovieInspiration(mod / 2, GENRE_DRAMA, VIEW_LIBERALCRIMESQUAD, VIEW_SWEATSHOPS, ALIGN_LIBERAL + (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50), INSPIRATION_TROUBLE, -1, 1);
               break;
            }
            case 10:
            {
               if(abs(law[LAW_SUPERHUMANS]) < 2)
                  addstr("sold comic books about superheroes fighting Conservative evil!");
               else
                  addstr("sold newspapers about real superheroes!");
               change_public_opinion(VIEW_LIBERALCRIMESQUAD,mod);
               change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,mod,0,70);
               public_interest[VIEW_SUPERHUMANS]+=mod;
               background_liberal_influence[VIEW_SUPERHUMANS]+=mod;
               issueid = VIEW_SUPERHUMANS;
               if (law[LAW_FREESPEECH] == -2)
               {
                  juiceval = 2;
                  crime = LAWFLAG_SPEECH;
               }
               else
                  juiceval = 1;
               done = 1;
               CheckMovieInspiration((mod * juiceval) / 2, GENRE_SUPERHERO, VIEW_LIBERALCRIMESQUAD, VIEW_SUPERHUMANS, ALIGN_LIBERAL + (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50), INSPIRATION_TROUBLE, -1, 1);
               CheckMovieInspiration((mod * juiceval) / 4, GENRE_SUPERHERO, VIEW_SUPERHUMANS, -1, ALIGN_LIBERAL + (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50), INSPIRATION_TROUBLE, -1, 1);
               break;
            }
         }
      } while(!done);

      gamelog.nextMessage(); //Do this now so that it doesn't have to be done in every case up there.

      getkey();

      if(crime!=0)
      {
         for(int t=0;t<len(trouble);t++)
         {
            if(!LCSrandom(30) &&
               !(trouble[t]->skill_check(SKILL_STREETSENSE,DIFFICULTY_AVERAGE)))
            {
               if(clearformess) erase();
               else makedelimiter();

               if(!LCSrandom(4))
               {
                  newsstoryst *ns=new newsstoryst;
                  ns->type=NEWSSTORY_WANTEDARREST; // should probably create a NEWSSTORY_TROUBLEARREST and implement it fully
                  ns->loc=-1;                      // but this will have to do for now
                  ns->positive=0;
                  newsstory.push_back(ns);
                  sitestory=ns;
                  attemptarrest(*trouble[t],"causing trouble",clearformess);
               }
               else
               {
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(8,1);
                  addstr(trouble[t]->name, gamelog);
                  addstr(" is cornered by a mob of angry rednecks.", gamelog);
                  gamelog.nextMessage();

                  getkey();

                  bool wonfight = false;

                  if(trouble[t]->get_weapon().is_threatening())
                  {
                     if(clearformess) erase();
                     else makedelimiter();

                     set_color(COLOR_WHITE,COLOR_BLACK,1);
                     move(8,1);
                     addstr(trouble[t]->name, gamelog);
                     addstr(" brandishes the ", gamelog);
                     addstr(trouble[t]->get_weapon().get_name(), gamelog);
                     addstr("!", gamelog);
                     gamelog.nextMessage();

                     getkey();

                     if(clearformess) erase();
                     else makedelimiter();

                     set_color(COLOR_WHITE,COLOR_BLACK,1);
                     move(8,1);
                     addstr("The mob scatters!", gamelog);
                     gamelog.nextMessage();

                     getkey();

                     addjuice(*trouble[t],5,20);

                     wonfight = true;
                  }
                  else
                  {
                     for(int count=0;count<=LCSrandom(5)+2;count++)
                     {
                        if(clearformess) erase();
                        else makedelimiter();
                        if(trouble[t]->skill_roll(SKILL_HANDTOHAND)>LCSrandom(6)+count)
                        {
                           set_color(COLOR_CYAN,COLOR_BLACK,1);
                           move(8,1);
                           addstr(trouble[t]->name, gamelog);
                           switch(LCSrandom(8))
                           {
                           case 0:addstr(" breaks the arm of the nearest person!", gamelog);break;
                           case 1:addstr(" knees a guy in the balls!", gamelog);break;
                           case 2:addstr(" knocks one out with a fist to the face!", gamelog);break;
                           case 3:addstr(" bites some hick's ear off!", gamelog);break;
                           case 4:addstr(" smashes one of them in the jaw!", gamelog);break;
                           case 5:addstr(" shakes off a grab from behind!", gamelog);break;
                           case 6:addstr(" yells the slogan!", gamelog);break;
                           case 7:addstr(" knocks two of their heads together!", gamelog);break;
                           }

                           gamelog.nextMessage();

                           getkey();

                           wonfight=true;
                        }
                        else
                        {
                           set_color(COLOR_YELLOW,COLOR_BLACK,1);
                           move(8,1);
                           addstr(trouble[t]->name, gamelog);
                           switch(LCSrandom(8))
                           {
                           case 0:addstr(" is held down and kicked by three guys!", gamelog);break;
                           case 1:addstr(" gets pummeled!", gamelog);break;
                           case 2:addstr(" gets hit by a sharp rock!", gamelog);break;
                           case 3:addstr(" is thrown against the sidewalk!", gamelog);break;
                           case 4:addstr(" is bashed in the face with a shovel!", gamelog);break;
                           case 5:addstr(" is forced into a headlock!", gamelog);break;
                           case 6:addstr(" crumples under a flurry of blows!", gamelog);break;
                           case 7:addstr(" is hit in the chest with a pipe!", gamelog);break;
                           }

                           gamelog.nextMessage();

                           getkey();

                           count++; // fight goes faster when you're losing

                           wonfight=false;
                        }
                     }

                     if(wonfight)
                     {
                        if(clearformess) erase();
                        else makedelimiter();
                        set_color(COLOR_GREEN,COLOR_BLACK,1);
                        move(8,1);
                        addstr(trouble[t]->name, gamelog);
                        addstr(" beat the ", gamelog);
                        if(law[LAW_FREESPEECH]==-2)
                           addstr("[tar]", gamelog);
                        else addstr("shit", gamelog);
                        addstr(" out of everyone who got close!", gamelog);

                        gamelog.nextMessage();

                        getkey();

                        addjuice(*trouble[t],30,300);
                        if(trouble[t]->blood>70)trouble[t]->blood=70;
                        
                        CheckMovieInspiration(5, GENRE_ACTION, VIEW_LIBERALCRIMESQUAD, issueid, ALIGN_ELITELIBERAL, INSPIRATION_TROUBLEFIGHT, trouble[t]->id, 1);
                        CheckMovieInspiration(5, GENRE_MARTIALARTS, VIEW_LIBERALCRIMESQUAD, issueid, ALIGN_ELITELIBERAL, INSPIRATION_TROUBLEFIGHT, trouble[t]->id, 1);
                        CheckMovieInspiration(5, GENRE_NOIR, VIEW_LIBERALCRIMESQUAD, issueid, ALIGN_ELITELIBERAL, INSPIRATION_TROUBLEFIGHT, trouble[t]->id, 1);
                     }
                  }

                  if(!wonfight)
                  {
                     if(clearformess) erase();
                     else makedelimiter();
                     set_color(COLOR_RED,COLOR_BLACK,1);
                     move(8,1);
                     addstr(trouble[t]->name, gamelog);
                     addstr(" is severely beaten before the mob is broken up.", gamelog);
                     gamelog.nextMessage();

                     trouble[t]->activity.type=ACTIVITY_CLINIC;

                     getkey();

                     addjuice(*trouble[t],-10,-50);
                     if(trouble[t]->blood>10)trouble[t]->blood=10;
                     
                     CheckMovieInspiration(10, GENRE_ACTION, VIEW_LIBERALCRIMESQUAD, issueid, ALIGN_CONSERVATIVE, INSPIRATION_TROUBLEFIGHT, trouble[t]->id, 1);
                     CheckMovieInspiration(10, GENRE_MARTIALARTS, VIEW_LIBERALCRIMESQUAD, issueid, ALIGN_CONSERVATIVE, INSPIRATION_TROUBLEFIGHT, trouble[t]->id, 1);
                     CheckMovieInspiration(10, GENRE_NOIR, VIEW_LIBERALCRIMESQUAD, issueid, ALIGN_CONSERVATIVE, INSPIRATION_TROUBLEFIGHT, trouble[t]->id, 1);

                     if(!LCSrandom(5))
                     {
                        if(clearformess) erase();
                        else makedelimiter();
                        switch(LCSrandom(10))
                        {
                           case 0:
                              if(trouble[t]->special[SPECIALWOUND_LOWERSPINE]==1)
                              {
                                 move(8,1);
                                 addstr(trouble[t]->name, gamelog);
                                 addstr("'s lower spine has been broken!", gamelog);
                                 gamelog.nextMessage();
                                 trouble[t]->special[SPECIALWOUND_LOWERSPINE]=0;

                                 getkey();
                              }
                              break;
                           case 1:
                              if(trouble[t]->special[SPECIALWOUND_UPPERSPINE]==1)
                              {
                                 move(8,1);
                                 addstr(trouble[t]->name, gamelog);
                                 addstr("'s upper spine has been broken!", gamelog);
                                 gamelog.nextMessage();
                                 trouble[t]->special[SPECIALWOUND_UPPERSPINE]=0;

                                 getkey();
                              }
                              break;
                           case 2:
                              if(trouble[t]->special[SPECIALWOUND_NECK]==1)
                              {
                                 move(8,1);
                                 addstr(trouble[t]->name, gamelog);
                                 addstr("'s neck has been broken!", gamelog);
                                 gamelog.nextMessage();
                                 trouble[t]->special[SPECIALWOUND_NECK]=0;

                                 getkey();
                              }
                              break;
                           case 3:
                              if(trouble[t]->special[SPECIALWOUND_TEETH]>0)
                              {
                                 move(8,1);
                                 addstr(trouble[t]->name);
                                 if(trouble[t]->special[SPECIALWOUND_TEETH]>1)addstr("'s teeth have been smashed out on the curb.", gamelog);
                                 else addstr("'s tooth has been pulled out with pliers!", gamelog);
                                 gamelog.nextMessage();
                                 trouble[t]->special[SPECIALWOUND_TEETH]=0;

                                 getkey();
                              }
                              break;
                           default:
                           {
                              if(trouble[t]->special[SPECIALWOUND_RIBS]>0)
                              {
                                 int ribminus=LCSrandom(RIBNUM)+1;
                                 if(ribminus>trouble[t]->special[SPECIALWOUND_RIBS])ribminus=trouble[t]->special[SPECIALWOUND_RIBS];

                                 move(8,1);
                                 if(ribminus>1)
                                 {
                                    if(ribminus==trouble[t]->special[SPECIALWOUND_RIBS])
                                       addstr("All ", gamelog);
                                    addstr(ribminus, gamelog);
                                    addstr(" of ", gamelog);
                                    addstr(trouble[t]->name, gamelog);
                                    addstr("'s ribs are ", gamelog);
                                 }
                                 else if(trouble[t]->special[SPECIALWOUND_RIBS]>1)
                                 {
                                    addstr("One of ", gamelog);
                                    addstr(trouble[t]->name, gamelog);
                                    addstr("'s rib is ", gamelog);
                                 }
                                 else
                                 {
                                    addstr(trouble[t]->name);
                                    addstr("'s last unbroken rib is ", gamelog);
                                 }

                                 addstr("broken!", gamelog);
                                 gamelog.nextMessage();

                                 getkey();

                                 trouble[t]->special[SPECIALWOUND_RIBS]-=ribminus;
                              }
                              break;
                           }
                        }
                     }
                  }
               }
            }
         }
      }

      for(int h=0;h<len(trouble);h++)
         addjuice(*trouble[h],juiceval,40);
      
      background_liberal_influence[VIEW_LIBERALCRIMESQUAD]+=mod / 3;
   }
}

void doActivityTeach(vector<Creature *> &teachers, char &clearformess)
{
   for(int t=0;t<len(teachers);t++)
   {
      int skillarray[SKILLNUM];
      int cost=0, students=0;
      //Build a list of skills to train and determine the cost for running
      //a class depending on what the teacher is teaching
      switch(teachers[t]->activity.type)
      {
      case ACTIVITY_TEACH_POLITICS:
         cost=2;
         skillarray[0]=SKILL_LAW;
         skillarray[1]=SKILL_PERSUASION;
         skillarray[2]=SKILL_WRITING;
         skillarray[3]=SKILL_RELIGION;
         skillarray[4]=SKILL_BUSINESS;
         skillarray[5]=SKILL_SCIENCE;
         skillarray[6]=SKILL_STREETSENSE;
         skillarray[7]=SKILL_MUSIC;
         skillarray[8]=SKILL_ART;
         skillarray[9]=-1;
         break;
      case ACTIVITY_TEACH_COVERT:
         cost=6;
         skillarray[0]=SKILL_SECURITY;
         skillarray[1]=SKILL_COMPUTERS;
         skillarray[2]=SKILL_DISGUISE;
         skillarray[3]=SKILL_TAILORING;
         skillarray[4]=SKILL_STEALTH;
         skillarray[5]=SKILL_SEDUCTION;
         skillarray[6]=SKILL_PSYCHOLOGY;
         skillarray[7]=SKILL_DRIVING;
         skillarray[8]=-1;
         break;
      case ACTIVITY_TEACH_FIGHTING:
         cost=10;
         skillarray[0]=SKILL_KNIFE;
         skillarray[1]=SKILL_SWORD;
         skillarray[2]=SKILL_CLUB;
         skillarray[3]=SKILL_PISTOL;
         skillarray[4]=SKILL_RIFLE;
         skillarray[5]=SKILL_SHOTGUN;
         skillarray[6]=SKILL_HEAVYWEAPONS;
         skillarray[7]=SKILL_AXE;
         skillarray[8]=SKILL_SMG;
         skillarray[9]=SKILL_THROWING;
         skillarray[10]=SKILL_HANDTOHAND;
         skillarray[11]=SKILL_DODGE;
         skillarray[12]=SKILL_FIRSTAID;
         skillarray[13]=SKILL_BATTLESUIT; // Terra Vitae addition
         skillarray[14]=SKILL_MAGIC; // Terra Vitae addition
            // note that SKILL_POWERS (Terra Vitae addition) cannot be taught; you're either superhuman or you aren't.
         skillarray[15]=-1;
         break;
      }

      //Count potential students for this teacher to get an idea of efficiency
      for(int p=0;p<len(pool);p++)
      {
         //If they're at the location
         if(pool[p]->location==teachers[t]->location &&
            pool[p]->align==ALIGN_LIBERAL &&
            pool[p]->alive)
         {
            //Step through the array of skills to train
            for(int i=0;i<SKILLNUM;i++)           //Any reason why we aren't using a while(true) loop or something even more dynamic? --kviiri
            {
               //If no more skills to train, stop
               if(skillarray[i]==-1) break;
               //Otherwise, if the student has less skill than the teacher, train the student
               //proportional to the difference in skill between teacher and student times the
               //teacher's ability at teaching
               if(pool[p]->get_skill(skillarray[i])<teachers[t]->get_skill(skillarray[i])-1&&
                  pool[p]->get_skill(skillarray[i])<teachers[t]->get_skill(SKILL_TEACHING)+2&&
                  pool[p]->get_skill(skillarray[i])<pool[p]->skill_cap(skillarray[i],true))
               {
                  students++;
               }
            }
         }
      }

      //Check funds.
      if(ledger.get_funds()<min(students,10)*cost)
         continue; //Can't afford to teach them. Continue with next teacher.

      //Walk through and train people
      for(int p=0;p<len(pool);p++)
      {
         //If they're at the location
         if(pool[p]->location==teachers[t]->location &&
            pool[p]->align==ALIGN_LIBERAL &&
            pool[p]->alive)
         {
            //Step through the array of skills to train
            for(int i=0;i<SKILLNUM;i++)
            {
               //If no more skills to train, stop
               if(skillarray[i]==-1)break;
               //Otherwise, if the student has less skill than the teacher, train the student
               //proportional to the difference in skill between teacher and student times the
               //teacher's ability at teaching
               if(pool[p]->get_skill(skillarray[i])<teachers[t]->get_skill(skillarray[i])-1&&
                  pool[p]->get_skill(skillarray[i])<teachers[t]->get_skill(SKILL_TEACHING)+2&&
                  pool[p]->get_skill(skillarray[i])<pool[p]->skill_cap(skillarray[i],true))
               {
                  // Teach based on teacher's skill in the topic plus skill in teaching, minus
                  // student's skill in the topic
                  int teach=teachers[t]->get_skill(skillarray[i])+
                            teachers[t]->get_skill(SKILL_TEACHING)-
                            pool[p]->get_skill(skillarray[i]);
                  //at ten students, cost no longer goes up, but effectiveness goes down.
                  if (students > 10)
                  {
                     //teach = (teach * 10) / students; //teach at 50% speed with twice as many students.
                     teach = ((teach * 30 / students) + teach)/4; //62.5% speed with twice as many students.
                  }
                  if(teach<1)
                     teach=1;
                  // Cap at 10 points per day
                  if(teach>10)
                     teach=10;

                  pool[p]->train(skillarray[i],teach);

                  /*if(students<10)
                  {
                     students++;
                     ledger.subtract_funds(cost,EXPENSE_TRAINING);
                     if(students==10)cost=0;
                  }*/
               }
            }
         }
      }

      ledger.subtract_funds( cost*min(students, 10), EXPENSE_TRAINING );
      teachers[t]->train(SKILL_TEACHING,min(students, 10));
   }
}

void doActivityBury(vector<Creature *> &bury, char &clearformess)
{
   if(len(bury))
   {
      for(int p=len(pool)-1;p>=0;p--)
      {
         if(pool[p]->alive) continue;

         bool arrest_attempted = false;

         //MAKE BASE LOOT
         makeloot(*pool[p],location[bury[0]->base]->loot);

         for(int b=0;b<len(bury);b++)
         {
            if(!arrest_attempted && !(bury[b]->skill_check(SKILL_STREETSENSE,DIFFICULTY_EASY)))
            {
               arrest_attempted = true; // Only attempt one burial arrest per body

               newsstoryst *ns=new newsstoryst;
               ns->type=NEWSSTORY_BURIALARREST;
               ns->loc=-1;
               newsstory.push_back(ns);
               sitestory=ns;

               criminalize(*bury[b],LAWFLAG_BURIAL);
               char str[100] = "burying ";
               strcat(str, pool[p]->name);
               strcat(str, "'s body");
               attemptarrest(*bury[b],str,clearformess);

               // If a liberal is spotted they should not do more burials.
               bury.erase(bury.begin() + b--);

               break;
            }
         }

         //BURY (even if interrupted)
         delete_and_remove(pool,p);

         if(!len(bury)) break; //Stop burials if none are left doing them.
      }
   }

}


/* Conduct athletic activism */
void doActivityAthletics(vector<Creature *> &athletic, char &clearformess)
{
   int i;
   
   if(len(athletic))
   {
      int juicebase = 0;
      int juicemult = 1;
      int crime = -1;
      int power = 0;
      int mod = 0;
      int checkresult, sport, policeprob, gangprob;
      
      if(clearformess) erase();
      else makedelimiter();
      
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(8,1);
      if(len(athletic)>1) addstr("Your Athletes have ",gamelog);
      else { addstr(athletic[0]->name,gamelog); addstr(" has ",gamelog); }
      
      //Select the sport
      sport = LCSrandom(11);
      
      //Gender - women undertaking athletics when prison, drug, and womens' rights laws are conservative are under additional threat from gangs and police, respectively. This has the additional effects of increasing the juice that female athletes get by engaging in potentially dangerous athletic sports, and increases the effect on public opinion that they have.
      if ((law[LAW_PRISONS] + law[LAW_DRUGS]) <= -2)
         juicemult++;
      if (law[LAW_WOMEN] == -2)
         juicemult++;

      //Determine the attributes/skills needed to do well in this sport, then create the modifier
      for (i = 0; i < len(athletic); i++)
      {
         switch (sport)
         {
            case 3: //Sexy athletic outfits
               power = (athletic[i]->skill_roll(SKILL_SEDUCTION) + athletic[i]->attribute_roll(ATTRIBUTE_HEALTH) + athletic[i]->attribute_roll(ATTRIBUTE_AGILITY)) / 3;
               athletic[i]->train(SKILL_SEDUCTION, 1 + LCSrandom(athletic[i]->attribute_roll(ATTRIBUTE_HEALTH) / 4));
               break;
            case 6: //Golden retriever
               power = (athletic[i]->skill_roll(SKILL_DODGE) + athletic[i]->attribute_roll(ATTRIBUTE_HEALTH) + athletic[i]->attribute_roll(ATTRIBUTE_HEART)) / 3;
               athletic[i]->train(SKILL_DODGE, 1 + LCSrandom(athletic[i]->attribute_roll(ATTRIBUTE_AGILITY) / 6));
               break;
            case 8: //Endangered seedlings
               power = (athletic[i]->skill_roll(SKILL_SCIENCE) + athletic[i]->attribute_roll(ATTRIBUTE_HEALTH) + athletic[i]->attribute_roll(ATTRIBUTE_AGILITY)) / 3;
               athletic[i]->train(SKILL_SCIENCE, 1 + LCSrandom(athletic[i]->skill_roll(SKILL_HANDTOHAND) / 4));
               athletic[i]->train(SKILL_HANDTOHAND, 1 + LCSrandom(athletic[i]->attribute_roll(ATTRIBUTE_HEALTH) / 6));
               break;
            case 9: //Moch-military shootout
               power = (athletic[i]->skill_roll(SKILL_RIFLE) + athletic[i]->attribute_roll(ATTRIBUTE_HEALTH) + athletic[i]->attribute_roll(ATTRIBUTE_AGILITY)) / 3;
               athletic[i]->train(SKILL_PISTOL, 1 + LCSrandom(athletic[i]->attribute_roll(ATTRIBUTE_AGILITY) / 6));
               athletic[i]->train(SKILL_RIFLE, 1 + LCSrandom(athletic[i]->attribute_roll(ATTRIBUTE_HEALTH) / 6));
               break;
            default:
               power = (athletic[i]->skill_roll(SKILL_DODGE) + athletic[i]->attribute_roll(ATTRIBUTE_HEALTH)) / 2;
               athletic[i]->train(SKILL_DODGE, 1 + LCSrandom(athletic[i]->skill_roll(SKILL_HANDTOHAND) / 4));
               athletic[i]->train(SKILL_HANDTOHAND, 1 + LCSrandom(athletic[i]->attribute_roll(ATTRIBUTE_HEALTH) / 6));
               break;
         }
         
         if (power >= DIFFICULTY_AVERAGE)
         {
            if (athletic[i]->gender_conservative == GENDER_FEMALE)
               mod += 1 + ((power - DIFFICULTY_CHALLENGING) / 2) + juicemult;
            else
               mod += 1 + ((power - DIFFICULTY_CHALLENGING) / 2);
         }
      }
      
      //Athletics is always modified
      public_interest[VIEW_ATHLETICS]+=mod;
      background_liberal_influence[VIEW_ATHLETICS]+=mod;
      
      //As is something else, depending on what you did
      switch (sport)
      {
         case 0:
         case 1:
         case 2:
            addstr("gone running in the park wearing tee-shirts ",gamelog);
            crime = LAWFLAG_SPEECH;
            juicebase = 1;
            switch (LCSrandom(8))
         {
            case 0:
               addstr("with rainbows symbolizing racial diversity!",gamelog);
               gamelog.nextMessage();
               getkey();
               public_interest[VIEW_CIVILRIGHTS]+=mod;
               background_liberal_influence[VIEW_CIVILRIGHTS]+=mod;
               CheckMovieInspiration(mod, GENRE_DRAMA, VIEW_ATHLETICS, VIEW_CIVILRIGHTS, (attitude[VIEW_ATHLETICS] > 50) + ALIGN_LIBERAL, INSPIRATION_ATHLETICS, -1, 1);
               break;
            case 1:
               addstr("showing pictures of non-exploitative, Liberal food items!",gamelog);
               gamelog.nextMessage();
               getkey();
               public_interest[VIEW_FOOD]+=mod;
               background_liberal_influence[VIEW_FOOD]+=mod;
               CheckMovieInspiration(mod, GENRE_DRAMA, VIEW_ATHLETICS, VIEW_FOOD, (attitude[VIEW_ATHLETICS] > 50) + ALIGN_LIBERAL, INSPIRATION_ATHLETICS, -1, 1);
               break;
            case 2:
               addstr("showing solidarity by wearing \"traditionally gay\" colors!",gamelog);
               gamelog.nextMessage();
               getkey();
               public_interest[VIEW_GAY]+=mod;
               background_liberal_influence[VIEW_GAY]+=mod;
               CheckMovieInspiration(mod, GENRE_DRAMA, VIEW_ATHLETICS, VIEW_GAY, (attitude[VIEW_ATHLETICS] > 50) + ALIGN_LIBERAL, INSPIRATION_ATHLETICS, -1, 1);
               break;
            case 3:
               addstr("bearing flags of many different countries!",gamelog);
               gamelog.nextMessage();
               getkey();
               public_interest[VIEW_PATRIOTISM]+=mod;
               background_liberal_influence[VIEW_PATRIOTISM]+=mod;
               CheckMovieInspiration(mod, GENRE_WAR, VIEW_ATHLETICS, VIEW_PATRIOTISM, (attitude[VIEW_ATHLETICS] > 50) + ALIGN_LIBERAL, INSPIRATION_ATHLETICS, -1, 1);
               crime = LAWFLAG_BURNFLAG; //Replace free speech with flag-burning charge
               juicebase = 2;
               break;
            case 4:
               addstr("with pictures of chromosomes, saying \"Nature made me what I am, not some lab!\"",gamelog);
               gamelog.nextMessage();
               getkey();
               public_interest[VIEW_GENETICS]+=mod;
               background_liberal_influence[VIEW_GENETICS]+=mod;
               CheckMovieInspiration(mod, GENRE_SUPERHERO, VIEW_ATHLETICS, VIEW_GENETICS, (attitude[VIEW_ATHLETICS] > 50) + ALIGN_LIBERAL, INSPIRATION_ATHLETICS, -1, 1);
               break;
            case 5:
               addstr("saying \"Breathing is fun! Don't hide the sun!\"");
               gamelog.nextMessage();
               getkey();
               public_interest[VIEW_POLLUTION]+=mod;
               background_liberal_influence[VIEW_POLLUTION]+=mod;
               CheckMovieInspiration(mod, GENRE_DISASTER, VIEW_ATHLETICS, VIEW_POLLUTION, (attitude[VIEW_ATHLETICS] > 50) + ALIGN_LIBERAL, INSPIRATION_ATHLETICS, -1, 1);
               break;
            case 6:
               addstr("inscribed with \"We're sexy 'cause we're healthy, not because we're wealthy!\"",gamelog);
               gamelog.nextMessage();
               getkey();
               if (law[LAW_SEXUALFREEDOM] > law[LAW_CORPORATE])
               {
                  public_interest[VIEW_CORPORATECULTURE]+=mod;
                  background_liberal_influence[VIEW_CORPORATECULTURE]+=mod;
                  CheckMovieInspiration(mod, GENRE_MARTIALARTS, VIEW_ATHLETICS, VIEW_CORPORATECULTURE, ALIGN_ELITELIBERAL, INSPIRATION_ATHLETICS, -1, 1);
               }
               else
               {
                  public_interest[VIEW_SEXUALFREEDOM]+=mod;
                  background_liberal_influence[VIEW_SEXUALFREEDOM]+=mod;
                  CheckMovieInspiration(mod, GENRE_MARTIALARTS, VIEW_ATHLETICS, VIEW_SEXUALFREEDOM, ALIGN_LIBERAL, INSPIRATION_ATHLETICS, -1, 1);
               }
               break;
            case 7:
               addstr("proudly declaring ",gamelog);
               addstr(slogan,gamelog);
               gamelog.nextMessage();
               getkey();
               public_interest[VIEW_LIBERALCRIMESQUAD]+=mod;
               background_liberal_influence[VIEW_LIBERALCRIMESQUAD]+=mod;
               CheckMovieInspiration(mod / 2, GENRE_SUPERHERO, VIEW_ATHLETICS, VIEW_LIBERALCRIMESQUAD, ALIGN_LIBERAL, INSPIRATION_ATHLETICS, -1, 1);
               if (lcscherrybusted)
               {
                  crime = LAWFLAG_RACKETEERING;
                  juicebase = 2;
                  CheckMovieInspiration(mod, GENRE_NOIR, VIEW_ATHLETICS, VIEW_LIBERALCRIMESQUAD, ALIGN_ELITELIBERAL, INSPIRATION_ATHLETICS, -1, 1);
               }
               break;
         }
            break;
         case 3:
            addstr("gone running in the park in sexy athletic clothing!",gamelog);
            gamelog.nextMessage();
            getkey();
            crime = LAWFLAG_ATHLETICS;
            public_interest[VIEW_SEXUALFREEDOM]+=mod;
            background_liberal_influence[VIEW_SEXUALFREEDOM]+=mod;
            CheckMovieInspiration(mod, GENRE_PORNOGRAPHY, VIEW_ATHLETICS, VIEW_SEXUALFREEDOM, (attitude[VIEW_ATHLETICS] > 50) + ALIGN_LIBERAL, INSPIRATION_ATHLETICS, -1, 1);
            if (law[LAW_SEXUALFREEDOM] < 0)
               juicebase = 2;
            else
               juicebase = 1;
            for (i = 0; i < len(athletic); i++)
            {
               if (athletic[i]->gender_conservative == GENDER_FEMALE)
               {
                  public_interest[VIEW_WOMEN]+=mod;
                  background_liberal_influence[VIEW_WOMEN]+=mod;
                  CheckMovieInspiration(athletic[i]->get_attribute(ATTRIBUTE_HEALTH, true) / 5, GENRE_PORNOGRAPHY, VIEW_WOMEN, VIEW_SEXUALFREEDOM, (attitude[VIEW_ATHLETICS] > 50) + ALIGN_LIBERAL, INSPIRATION_ATHLETICS, -1, 1);
                  break;
               }
            }
            break;
         case 4:
            addstr("held a race, the looser of which was \"executed\" (with a squirt gun) at the end!",gamelog);
            gamelog.nextMessage();
            getkey();
            crime = LAWFLAG_ATHLETICS;
            public_interest[VIEW_DEATHPENALTY]+=mod;
            background_liberal_influence[VIEW_DEATHPENALTY]+=mod;
            CheckMovieInspiration(mod, GENRE_MARTIALARTS, VIEW_ATHLETICS, VIEW_DEATHPENALTY, (attitude[VIEW_ATHLETICS] > 50) + ALIGN_LIBERAL, INSPIRATION_ATHLETICS, -1, 1);
            juicebase = 1;
            break;
         case 5:
            addstr("pretended to be running away from and being savaged by police persuers!",gamelog);
            gamelog.nextMessage();
            getkey();
            crime = LAWFLAG_DISTURBANCE;
            public_interest[VIEW_POLICEBEHAVIOR]+=mod;
            background_liberal_influence[VIEW_POLICEBEHAVIOR]+=mod;
            CheckMovieInspiration(mod, GENRE_ACTION, VIEW_ATHLETICS, VIEW_POLICEBEHAVIOR, (attitude[VIEW_ATHLETICS] > 50) + ALIGN_LIBERAL, INSPIRATION_ATHLETICS, -1, 1);
            juicebase = 1;
            break;
         case 6:
            addstr("held a swim-meet with someone's golden retriever!",gamelog); //No crimes or juice for this one - it's safe!
            gamelog.nextMessage();
            getkey();
            public_interest[VIEW_ANIMALRESEARCH]+=mod;
            background_liberal_influence[VIEW_ANIMALRESEARCH]+=mod;
            CheckMovieInspiration(mod, GENRE_MONSTER, VIEW_ATHLETICS, VIEW_ANIMALRESEARCH, ALIGN_LIBERAL, INSPIRATION_ATHLETICS, -1, 1); //Goldens are wonderful monsters
            break;
         case 7:
            addstr("played tennis with stock models of cities, with a nuclear weapon symbol on the ball!",gamelog);
            gamelog.nextMessage();
            getkey();
            crime = LAWFLAG_SPEECH;
            public_interest[VIEW_NUCLEARPOWER]+=mod;
            background_liberal_influence[VIEW_NUCLEARPOWER]+=mod;
            juicebase = 1;
            CheckMovieInspiration(mod, GENRE_WAR, VIEW_ATHLETICS, VIEW_NUCLEARPOWER, (attitude[VIEW_ATHLETICS] > 50) + ALIGN_LIBERAL, INSPIRATION_ATHLETICS, -1, 1);
            break;
         case 8:
            addstr("held a contest to see who could plant endangered tree seedlings the fastest!",gamelog);
            gamelog.nextMessage();
            getkey();
            if (law[LAW_BIODIVERSITY] == -2)
            {
               crime = LAWFLAG_TREASON;
               juicebase = 3;
               CheckMovieInspiration(mod * 3, GENRE_SUPERHERO, VIEW_ATHLETICS, VIEW_BIODIVERSITY, (attitude[VIEW_BIODIVERSITY] > 50) + ALIGN_LIBERAL, INSPIRATION_ATHLETICS, -1, 1);
            }
            else
            {
               crime = LAWFLAG_VANDALISM;
               juicebase = 1;
               CheckMovieInspiration(mod, GENRE_MONSTER, VIEW_ATHLETICS, VIEW_BIODIVERSITY, (attitude[VIEW_BIODIVERSITY] > 50) + ALIGN_LIBERAL, INSPIRATION_ATHLETICS, -1, 1);
            }
            public_interest[VIEW_BIODIVERSITY]+=mod;
            background_liberal_influence[VIEW_BIODIVERSITY]+=mod;
            break;
         case 9:
            addstr("re-enacted a botched U.S. military campaign in Nicaragua, but with water-guns!",gamelog);
            gamelog.nextMessage();
            getkey();
            crime = LAWFLAG_ATHLETICS;
            public_interest[VIEW_MILITARY]+=mod;
            background_liberal_influence[VIEW_MILITARY]+=mod;
            juicebase = 1;
            CheckMovieInspiration(mod, GENRE_WAR, VIEW_ATHLETICS, VIEW_MILITARY, (attitude[VIEW_ATHLETICS] > 50) + ALIGN_LIBERAL, INSPIRATION_ATHLETICS, -1, 1);
            break;
         case 10:
            addstr("participated in an archery tournament with Native American bows!",gamelog);
            gamelog.nextMessage();
            getkey();
            crime = LAWFLAG_ATHLETICS;
            public_interest[VIEW_AMERINDIANS]+=mod;
            background_liberal_influence[VIEW_AMERINDIANS]+=mod;
            juicebase = 1;
            CheckMovieInspiration(mod, GENRE_WAR, VIEW_ATHLETICS, VIEW_AMERINDIANS, (attitude[VIEW_ATHLETICS] > 50) + ALIGN_LIBERAL, INSPIRATION_ATHLETICS, -1, 1);
            break;
      }
      
      //Juice our Liberal athletes!
      for (i = 0; i < len(athletic); i++)
      {
         if (athletic[i]->gender_conservative == GENDER_FEMALE)
            addjuice(*athletic[i], juicebase * juicemult, 20 + (10 * (juicebase * juicemult)));
         else
            addjuice(*athletic[i], juicebase * juicemult, 20 + (10 * juicebase));
      }
      
      
      
      
      
      //Set up the probability of encountering police or gangs.
      switch (crime)
      {
         case -1:
            //Action is completely safe!
            return;
         case LAWFLAG_SPEECH:
            policeprob = 2 * (1 + (law[LAW_FREESPEECH] == -2));
            gangprob = 2;
            break;
         case LAWFLAG_RACKETEERING:
            policeprob = 8;
            gangprob = 1;
            break;
         case LAWFLAG_ATHLETICS:
            policeprob = MAX(0, 1 - law[LAW_WOMEN]) - MIN(0, law[LAW_SEXUALFREEDOM]);
            gangprob = 3;
            break;
         case LAWFLAG_DISTURBANCE:
            policeprob = 4;
            gangprob = 2;
            break;
         case LAWFLAG_TREASON:
         case LAWFLAG_VANDALISM:
            policeprob = 4 - law[LAW_BIODIVERSITY];
            gangprob = 1;
            break;
         case LAWFLAG_BURNFLAG:
            policeprob = 1 + ((law[LAW_FLAGBURNING] == -2) * 2);
            gangprob = 1;
            break;
         default:
         {
            addstr("doActivityAthletics: Crime ");
            addstr(crime);
            addstr(" has not been defined!");
            getkey();
            break;
         }
      }
      
      gangprob = (gangprob * (4 - (law[LAW_DRUGS] + law[LAW_PRISONS]))) / 4;
      if (LCSrandom(5))
         gangprob = 0;
      
      
      //Now, loop through the liberal athletes to see who encounters police, or gangs
      for (i = 0; i < len(athletic); i++)
      {
         //Police first
         if ((LCSrandom(150 * (1 + (athletic[i]->gender_conservative != GENDER_FEMALE))) < policeprob) && !(athletic[i]->skill_check(SKILL_STREETSENSE, DIFFICULTY_EASY + policeprob)))
         {
         if(clearformess) erase();
         else makedelimiter();
            
            newsstoryst *ns = new newsstoryst;
            ns->type = NEWSSTORY_ATHLETICARREST;
            ns->loc = -1;
            ns->positive = 0;
            newsstory.push_back(ns);
            sitestory = ns;
            criminalize(*athletic[1], crime);
            attemptarrest(*athletic[i], "performing athletic activity", clearformess);
         }
         else if (!athletic[i]->skill_check(SKILL_STREETSENSE, gangprob)) //gangs
         {
         if(clearformess) erase();
         else makedelimiter();
            
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            move(8,1);

            addstr(athletic[i]->name, gamelog);
            addstr(" is attacked by gangbangers while working out!");
            gamelog.nextMessage();
            
            getkey();
            global_disable_criminalization = 1;
            
            makechasers(SITE_BUSINESS_CRACKHOUSE,5);
            newsstoryst *ns = new newsstoryst;
            ns->type = NEWSSTORY_JOGGERSFINDDEATH;
            ns->loc = -1;
            ns->positive = 0;
            newsstory.push_back(ns);
            sitestory = ns;
            
            footchase(*athletic[i]);
            global_disable_criminalization = 0;
         }
         athletic[i]->train(SKILL_STREETSENSE, policeprob + gangprob);
      }
   }
}


/* Plan a secret mission for Terra Vitae */
void doActivityPlanSecretMission(vector<Creature *> &agents)
{
   int missionskill, i, j, k, momentaryskill, findmission, minskill;
   int nomission = 1;
    char minskillname;
   
   //Search for missions
   if (len(agents))
   {
      int bestsciencevalue = 0;
      int bestscienceagent = -1;
      int bestreligionvalue = 0;
      int bestreligionagent = -1;
      int bestcomputervalue = 0;
      int bestcomputeragent = -1;
      int bestmissionvalue = 5;
      int bestmissionagent = -1;
      int missiontime = 8 + LCSrandom(13);
      
      /*
       Design: the LCS-TV agents identified to participate in secret missions will first try to locate a mission that they can attempt, using their science, religion, and computer skills. The one with the best skill currently in the activity will then do a skill roll. If the three skill rolls are good enough, then a mission will be located.
       The mission located will also have a skill associated with it. The agent with the best skill will be deployed on the mission, along with all other agents with at least half of that skill value. 
       The mission will take between eight and twenty days, unless it's the game-winning mission, in which case another twelve to thirty days will be added.
       */
      
      
      for (int i = 0; i < 3; i++)
      {
         for (int j = 0; j < len(agents); j++)
         {
            if (i == 0)
            {
               if (agents[j]->get_skill(SKILL_SCIENCE) > bestsciencevalue)
               {
                  bestsciencevalue = agents[j]->get_skill(SKILL_SCIENCE);
                  bestscienceagent = j;
               }
            }
            else if (i == 1)
            {
               if (agents[j]->get_skill(SKILL_RELIGION) > bestsciencevalue)
               {
                  bestreligionvalue = agents[j]->get_skill(SKILL_RELIGION);
                  bestreligionagent = j;
               }
            }
            else
            {
               if (agents[j]->get_skill(SKILL_COMPUTERS) > bestsciencevalue)
               {
                  bestcomputervalue = agents[j]->get_skill(SKILL_COMPUTERS);
                  bestcomputeragent = j;
               }
            }
         }
      }
      
      
      j = 2;
      erase();
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(j, 1);
      if (uniqueCreatures.Can_Defeat_NEC())
         addstr("Your Agents do research looking to weaken and destroy the New Earth Conspiracy!");
      else
         addstr("Your Agents do library, internet, and field research for possible mission goals.", gamelog);
      j++;
      getch();
      
      if (bestscienceagent >= 0)
      {
         bestsciencevalue = agents[bestscienceagent]->skill_roll(SKILL_SCIENCE);
         agents[bestscienceagent]->train(SKILL_SCIENCE, 1 + LCSrandom(6));
      }
      else
         bestsciencevalue = 0;
      if (bestreligionagent >= 0)
      {
         bestreligionvalue = agents[bestreligionagent]->skill_roll(SKILL_RELIGION);
         agents[bestreligionagent]->train(SKILL_RELIGION, 1 + LCSrandom(6));
      }
      else
         bestreligionvalue = 0;
      if (bestcomputeragent >= 0)
      {
         bestcomputervalue = agents[bestcomputeragent]->skill_roll(SKILL_COMPUTERS);
         agents[bestcomputeragent]->train(SKILL_COMPUTERS, 1 + LCSrandom(6));
      }
      else
         bestcomputervalue = 0;
       
       
      
      
      if (((bestsciencevalue >= DIFFICULTY_SUPERHEROIC) || (bestreligionvalue >= DIFFICULTY_SUPERHEROIC) || (bestcomputervalue >= DIFFICULTY_SUPERHEROIC) || (((2 * bestsciencevalue) + bestreligionvalue + bestcomputervalue) >= (4 * DIFFICULTY_HARD))) && (j > 4) && uniqueCreatures.Can_Defeat_NEC())
         findmission = 2; //Game-winning secret mission: needs all three pieces of supervillain evidence, and at least four secret missions must be complete
      else if (((bestsciencevalue >= DIFFICULTY_HEROIC) || (bestreligionvalue >= DIFFICULTY_HEROIC) || (bestcomputervalue >= DIFFICULTY_HEROIC) || (((2 * bestsciencevalue) + bestreligionvalue + bestcomputervalue) >= (4 * DIFFICULTY_CHALLENGING))) && (j <= 4))
         findmission = 1; //Regular secret mission
      else
         findmission = 0;
      
      //Need the Terra Vitae leader to do the final mission
      if (findmission == 2)
      {
         for (i = 0; i < len(agents); i++)
         {
            if (agents[i]->type == CREATURE_TERRAVITAE_LEADER)
            {
               i = -1;
               missiontime += 12 + LCSrandom(31); //This is where the extra twelve to thirty days comes in
               break;
            }
         }
         
         if (i >= 0)
            findmission = 1;
      }
      
      //Get the mission
      if (findmission)
      {
         
         set_color(COLOR_CYAN,COLOR_BLACK,1);
         move(j, 1);
         j += 4;
         if (findmission == 1) //Regular missions
         {
            
            switch (LCSrandom(14))
            {
               case 0: //KI
                  addstr("An expedition to a remote rainforest is planned to rescue endangered animals before poachers get to them. The relevant non-combat skill is Science.", gamelog);
                  missionskill = SKILL_SCIENCE;
                  break;
               case 1: //PoM(?)
                  addstr("They plan to subvert a Creationist stronghold by teaching the congregation the elegant (and liberal!) truth of the scientific method. The relevant non-combat skill is Teaching.", gamelog);
                  missionskill = SKILL_TEACHING;
                  break;
               case 2: //RS/FoS
                  addstr("The group sets up to infiltrate the NSA's anti-terrorist computer database and erase records of people targeted for loving botany too much. The relevant non-combat skill is Computers.", gamelog);
                  missionskill = SKILL_COMPUTERS;
                  break;
               case 3: //?
                  addstr("The goal is to shut down corporate consumer-influence propaganda that leads to the \"tragedy of the commons\" by appealing to baser human nature. The relevant non-combat skill is Psychology.", gamelog);
                  missionskill = SKILL_PSYCHOLOGY;
                  break;
               case 4: //FoS
                  addstr("Their efforts will be to identify people biologically inclined to value nature and its beauty and make sure they and their children survive. The relevant non-combat skill is Seduction.", gamelog);
                  missionskill = SKILL_SEDUCTION;
                  break;
               case 5: //ISW
                  addstr("They will instigate a counter-revolution to overthrow a CIA-sponsored drug-lord dictator overseas. The relevant non-combat skill is Persuasion.", gamelog);
                  missionskill = SKILL_PERSUASION;
                  break;
               case 6: //ISW
                  addstr("An agro-company is intentionally creating invasive species in its genetics labs - but your agents have identified a weakness in their security. The relevant non-combat skill is Security.", gamelog);
                  missionskill = SKILL_SECURITY;
                  break;
               case 7: //PoM/Fos?
                  addstr("One of your agents pieces together a treasure map to a sacred First Nations relic, possibly a lost technology that could save their modern descendents. The relevant non-combat skill is Religion.", gamelog);
                  missionskill = SKILL_RELIGION;
                  break;
               case 8: //GEC
                  addstr("You find evidence of a street gang planning to engineer a new breed of super-gangster that will supplant existing human beings. The relevant non-combat skill is Street Sense.", gamelog);
                  missionskill = SKILL_STREETSENSE;
                  break;
               case 9: //OHMSS
                  addstr("Your agents must scramble to stop a plot using bio-engineered diseases to wipe out flagship endangered wildlife and thereby justify dissolving national parks. The relevant non-combat skill is Medicine.", gamelog);
                  missionskill = SKILL_FIRSTAID;
                  break;
               case 10: //VPEH
                  addstr("A massive international syndicate is about to bribe a government into dissolving its national park system! The relevant non-combat skill is Business.", gamelog);
                  missionskill = SKILL_BUSINESS;
                  break;
               case 11: //NoB
                  addstr("An island nation with lush coral reefs needs pilots to defend itself from a rogue Air Force commander being paid off by a mega-corp. The relevant non-combat skill is Driving.", gamelog);
                  missionskill = SKILL_DRIVING;
                  break;
                case 12: //LSF
                   addstr("You must infiltrate a foreign nation's government and assassinate a leader committing crimes against nature and the U.N.! The relevant non-combat skill is Stealth.", gamelog);
                   missionskill = SKILL_STEALTH;
                   break;
                case 13: //NHB
                    addstr("A sports media-driven conspiracy is trying to divorce the beauty of the human body from that of nature! The relevant non-combat skill is Tailoring.", gamelog);
                    missionskill = SKILL_TAILORING;
                   break;
            }
         }
         else if (findmission == 2) //LSF
         {
            addstr("You find the heart of the NEC: an effort to create a new super-species that will supplant all other life on Earth! The relevant non-combat skill is Science.", gamelog);
            missionskill = SKILL_SCIENCE;
         }
          
          move(j, 1);
          j += 3;
          addstr("How skilled must your agents be to attempt the mission (0 through 9)?");
          minskill = -1;
          while (minskill < 0)
          {
              minskillname = getch();
              switch (minskillname)
              {
                  case '0': minskill = 0; break;
                  case '1': minskill = 1; break;
                  case '2': minskill = 2; break;
                  case '3': minskill = 3; break;
                  case '4': minskill = 4; break;
                  case '5': minskill = 5; break;
                  case '6': minskill = 6; break;
                  case '7': minskill = 7; break;
                  case '8': minskill = 8; break;
                  case '9': minskill = 9; break;
                  default: break;
              }
          }
         
         
         for (i = 0, bestmissionvalue = minskill; i < len(agents); i++)
         {
            //Give a bonus to actual agents
            momentaryskill = agents[i]->get_skill(missionskill);
            momentaryskill += agents[i]->juice / 100;
            switch (agents[i]->type)
            {
                  //True agents always get a bonus
               case CREATURE_TERRAVITAE_LEADER:
                  if (findmission == 2)
                     momentaryskill++;
               case CREATURE_AGENT:
               case CREATURE_TERRAVITAE_AGENT:
               case CREATURE_AGENCYASSASSIN:
               case CREATURE_SECRET_SERVICE:
                  momentaryskill++;
                  break;
                  //Academics get boni to scientific expeditions
               case CREATURE_COLLEGESTUDENT:
               case CREATURE_GRADUATESTUDENT:
               case CREATURE_TERRAVITAE_STUDENT:
               case CREATURE_SCIENTIST_LABTECH:
               case CREATURE_SCIENTIST_EMINENT:
                  if ((missionskill == SKILL_SCIENCE) || (missionskill == SKILL_SECURITY) || (missionskill == SKILL_FIRSTAID))
                     momentaryskill += 2;
                  break;
                  //Teachers get boni to, well, teaching
               case CREATURE_TEACHER:
                  if (missionskill == SKILL_TEACHING)
                     momentaryskill += 2;
                  break;
                  //Marriage specialists are good at finding quality mates
               case CREATURE_TERRAVITAE_SPOUSE:
               case CREATURE_BRIDE:
               case CREATURE_GROOM:
               case CREATURE_BESTMAN:
               case CREATURE_MAIDOFHONOR:
                  if (missionskill == SKILL_SEDUCTION)
                     momentaryskill += 2;
                  break;
                  //Military men and women are good at fighting wars
               case CREATURE_SOLDIER:
               case CREATURE_MILITARYOFFICER:
               case CREATURE_MILITARYPOLICE:
               case CREATURE_POWERSOLDIER:
               case CREATURE_VETERAN:
                  if ((missionskill == SKILL_PERSUASION) || (missionskill == SKILL_DRIVING))
                     momentaryskill += 2;
                  break;
                  //Amerindians are good at finding Amerindian relics
               case CREATURE_AMERINDIAN_CITIZEN:
               case CREATURE_AMERINDIAN_SHAMAN:
               case CREATURE_AMERINDIAN_POLICE:
                  if (missionskill == SKILL_RELIGION)
                     momentaryskill += 2;
                  break;
                  //Athletes are good at performance
               case CREATURE_ATHLETE:
               case CREATURE_MARTIALARTIST:
                case CREATURE_YOGAINSTRUCTOR:
                  if (missionskill == SKILL_STREETSENSE)
                     momentaryskill += 2;
                  break;
               default:
                  break;
            }
             
             //Separate switch statement for university athletics
             switch (agents[i]->type)
             {
                 case CREATURE_ATHLETE:
                 case CREATURE_YOGAINSTRUCTOR:
                 case CREATURE_COLLEGESTUDENT:
                 case CREATURE_GRADUATESTUDENT:
                 case CREATURE_TERRAVITAE_STUDENT:
                 case CREATURE_FOOTBALLCOACH:
                     if (missionskill == SKILL_DODGE)
                         momentaryskill += 2;
                      break;
                   default:
                      break;
             }
            
            if (momentaryskill > bestmissionvalue)
            {
               bestmissionvalue = momentaryskill;
               bestmissionagent = i;
            }
         }
         
         if (bestmissionagent < 0)
         {
            set_color(COLOR_MAGENTA,COLOR_BLACK,1);
            move(j, 1);
            j += 2;
            addstr("Sadly, none of your agents has sufficient skill to attempt the mission.", gamelog);
         }
         else
         {
            //Announce the characters.
            set_color(COLOR_CYAN,COLOR_BLACK,1);
            move(j, 1);
            j += 2;
            addstr(agents[bestmissionagent]->name, gamelog);
            addstr(" will lead the mission.", gamelog);
            nomission = 0;
            
            for (i = 0, k = 0; i < len(agents); i++)
            {
               if (i == bestmissionagent)
                  continue;
               else
               {
                  if (agents[i]->get_skill(missionskill) >= minskill)
                  {
                     if (k == 0)
                     {
                        if (agents[bestmissionagent]->gender_liberal == GENDER_MALE)
                           addstr(" With him will be ", gamelog);
                        else if (agents[bestmissionagent]->gender_liberal == GENDER_FEMALE)
                           addstr(" With her will be ", gamelog);
                        else
                           addstr(" With xer will be ", gamelog);
                         
                         k++;
                     }
                     else
                        addstr(", ", gamelog);
                     
                     addstr(agents[i]->name);
                  }
               }
            }
            
            addstr(". Press Y to dispatch these agents on a secret mission!", gamelog);
            
            int choice = getkey();
            
            
            if (choice == 'y')
            {
               //Dispatch the agents
               if (findmission == 1) //Regular mission
                  agents[bestmissionagent]->secretmission = missionskill + 1; //+1 needed to account for zero meaning no action
               else if (findmission == 2) //Game-winning mission
                  agents[bestmissionagent]->secretmission = SKILLNUM + 1;
               agents[bestmissionagent]->hiding = missiontime;
               removesquadinfo(*agents[bestmissionagent]);
               agents[bestmissionagent]->location=-1;
               
               for (i = 0, k = 0; i < len(agents); i++)
               {
                  if (i == bestmissionagent)
                     continue;
                  else
                  {
                     if (agents[i]->get_skill(missionskill) > (bestmissionvalue / 2))
                     {
                        if (findmission == 1) //Regular mission
                           agents[i]->secretmission = missionskill + 1; //+1 needed to account for zero meaning no action
                        else if (findmission == 2) //Game-winning mission
                           agents[i]->secretmission = SKILLNUM + 1;
                        agents[i]->hiding = missiontime;
                        removesquadinfo(*agents[i]);
                        agents[i]->location=-1;
                     }
                  }
               }
            }
         }
      }
      else
      {
          //Find most appropriate agent before it blows up
          if (bestreligionagent >= 0)
             j = bestreligionagent;
          else if (bestcomputeragent >= 0)
             j = bestcomputeragent;
          else if (bestscienceagent >= 0)
             j = bestscienceagent;
          else
             j = 0;
          
          set_color(COLOR_RED,COLOR_BLACK,1);
          move(2, 1);
          addstr(agents[j]->name, gamelog);
          addstr(" thinks something evil is happening, but that they can't find it.", gamelog);
      }
      
      
      gamelog.nextMessage();
      
      getch();
   }
}


/* steal a car */
bool stealcar(Creature &cr,char &clearformess)
{
   music.play(MUSIC_CARTHEFT);
   clearformess=1;

   short cartype;

   if(carselect(cr,cartype))
   {
      int diff=vehicletype[cartype]->steal_difficultytofind()*2;

      Vehicle *v=NULL;

      int old=cartype;

      cr.train(SKILL_STREETSENSE,5);

      //THEFT SEQUENCE
      erase();
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(0,0);
      addstr("Adventures in Liberal Car Theft", gamelog);
      gamelog.nextMessage();
      printcreatureinfo(&cr);
      makedelimiter();

      set_color(COLOR_WHITE,COLOR_BLACK,0);
      move(10,0);
      addstr(cr.name, gamelog);
      addstr(" looks around for an accessible vehicle...", gamelog);

      getkey();

      //ROUGH DAY
      if(!cr.skill_check(SKILL_STREETSENSE,diff))
         do cartype=LCSrandom(len(vehicletype));
         while(cartype==old||LCSrandom(10)<vehicletype[cartype]->steal_difficultytofind());

      string carname=(v=new Vehicle(*vehicletype[cartype]))->fullname();

      move(11,0);
      addstr(cr.name, gamelog);
      if(old!=cartype)
      {
         addstr(" was unable to find a ", gamelog);
         addstr(vehicletype[old]->longname(), gamelog);
         addstr(" but did find a ", gamelog);
      }
      else addstr(" found a ", gamelog);
      addstr(v->longname(), gamelog);
      addstr(".", gamelog);
      gamelog.nextMessage();

      getkey();

      //APPROACH?
      erase();
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(0,0);
      addstr("Adventures in Liberal Car Theft");
      printcreatureinfo(&cr);
      makedelimiter();

      set_color(COLOR_WHITE,COLOR_BLACK,0);
      move(10,0);
      addstr(cr.name, gamelog);
      addstr(" looks from a distance at an empty ", gamelog);
      addstr(carname, gamelog);
      addstr(".", gamelog);

      gamelog.nextMessage();

      move(12,0);
      addstr("A - Approach the driver's side door.");
      move(13,0);
      addstr("Enter - Call it a day.");

      while(true)
      {
         int c=getkey();
         if(c=='a')break;
         if(c=='x'||c==ENTER||c==ESC||c==SPACEBAR){delete v;return false;}
      }

      //SECURITY?
      bool alarmon=false,sensealarm=LCSrandom(100)<v->sensealarmchance(),
           touchalarm=LCSrandom(100)<v->touchalarmchance();
      char windowdamage=0;

      for(bool entered=false;!entered;)
      {
         erase();
         set_color(COLOR_WHITE,COLOR_BLACK,1);
         move(0,0);
         addstr("Adventures in Liberal Car Theft");
         printcreatureinfo(&cr);
         makedelimiter();

         if(alarmon)
         {
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            move(10,0);
            if(sensealarm)addstr("THE VIPER");
            else addstr(carname);
            addstr(":   ");
            set_color(COLOR_RED,COLOR_BLACK,1);
            if(sensealarm)addstr("STAND AWAY FROM THE VEHICLE!   <BEEP!!> <BEEP!!>");
            else addstr("<BEEP!!> <BEEP!!> <BEEP!!> <BEEP!!>");
         }
         else if(sensealarm)
         {
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            move(10,0);
            addstr("THE VIPER:   ");
            set_color(COLOR_RED,COLOR_BLACK,1);
            addstr("THIS IS THE VIPER!   STAND AWAY!", gamelog);
            gamelog.nextMessage();
         }
         else
         {
            set_color(COLOR_WHITE,COLOR_BLACK,0);
            move(10,0);
            addstr(cr.name, gamelog);
            addstr(" stands by the ", gamelog);
            addstr(carname, gamelog);
            addstr(".", gamelog);
            gamelog.nextMessage();
         }

         move(12,0);
         set_color(COLOR_WHITE,COLOR_BLACK,0);
         addstr("A - Pick the lock.");
         set_color(COLOR_WHITE,COLOR_BLACK,0);
         move(13,0);
         addstr("B - Break the window.");
         move(14,0);
         if(!sensealarm)addstr("Enter - Call it a day.");
         else
         {
            if(!alarmon)
            {
               addstr("Enter - The Viper?   ");
               addstr(cr.name);
               addstr(" is deterred.");
            }
            else
            {
               addstr("Enter - Yes, the Viper has deterred ");
               addstr(cr.name);
               addstr(".");
            }
         }

         char method=-1;
         while(method==-1)
         {
            int c=getkey();
            if(c=='a')method=0;
            if(c=='b')method=1;
            if(c=='x'||c==ENTER||c==ESC||c==SPACEBAR){delete v;return false;} /* try again tomorrow */
         }

         //PICK LOCK
         if(method==0)
         {
            if(cr.skill_check(SKILL_SECURITY,DIFFICULTY_AVERAGE))
            {
               switch (fieldskillrate)
               {
                  case FIELDSKILLRATE_FAST:
                     cr.train(SKILL_SECURITY, 25);break;
                  case FIELDSKILLRATE_CLASSIC:
                     cr.train(SKILL_SECURITY, MAX(5 - cr.get_skill(SKILL_SECURITY), 0));break;
                  case FIELDSKILLRATE_HARD:
                     cr.train(SKILL_SECURITY, 0);break;
               }
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(16,0);
               addstr(cr.name, gamelog);
               addstr(" jimmies the car door open.", gamelog);
               gamelog.nextMessage();

               getkey();

               entered=true;
            }
            else
            {
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(16,0);
               addstr(cr.name, gamelog);
               addstr(" fiddles with the lock with no luck.", gamelog);
               gamelog.nextMessage();

               getkey();
            }
         }
         //BREAK WINDOW
         if(method==1)
         {
            int difficulty = static_cast<int>(DIFFICULTY_EASY / cr.get_weapon().get_bashstrengthmod()) - windowdamage;

            if(cr.attribute_check(ATTRIBUTE_STRENGTH,difficulty))
            {
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(16,0);
               addstr(cr.name, gamelog);
               addstr(" smashes the window", gamelog);
               if(cr.get_weapon().get_bashstrengthmod()>1)
               {
                  addstr(" with a ", gamelog);
                  addstr(cr.get_weapon().get_name(2), gamelog);
               }
               addstr(".", gamelog);
               gamelog.nextMessage();
               windowdamage=10;

               getkey();

               entered=true;
            }
            else
            {
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(16,0);
               addstr(cr.name, gamelog);
               addstr(" cracks the window", gamelog);
               if(cr.get_weapon().get_bashstrengthmod()>1)
               {
                  addstr(" with a ", gamelog);
                  addstr(cr.get_weapon().get_name(2), gamelog);
               }
               addstr(" but it is still somewhat intact.", gamelog);
               gamelog.nextMessage();
               windowdamage++;

               getkey();
            }
         }

         //ALARM CHECK
         int y=17;

         if(touchalarm||sensealarm)
         {
            if(!alarmon)
            {
               set_color(COLOR_YELLOW,COLOR_BLACK,1);
               move(y++,0);
               addstr("An alarm suddenly starts blaring!", gamelog);
               gamelog.nextMessage();

               getkey();

               alarmon=true;
            }
         }

         //NOTICE CHECK
         if(!LCSrandom(50)||(!LCSrandom(5)&&alarmon))
         {
            set_color(COLOR_RED,COLOR_BLACK,1);
            move(y++,0);
            addstr(cr.name, gamelog);
            addstr(" has been spotted by a passerby!", gamelog);
            gamelog.nextMessage();

            getkey();

            //FOOT CHASE
            chaseseq.clean();
            chaseseq.location=location[cr.location]->parent;
            newsstoryst *ns=new newsstoryst;
            ns->type=NEWSSTORY_CARTHEFT;
            newsstory.push_back(ns);
            sitestory=ns;
            makechasers(-1,5);

            if(footchase(cr)){
               mode=GAMEMODE_BASE;
               delete v;return false;} // Switched to return false; this will cause you to try again tomorrow
            else {
               mode=GAMEMODE_BASE;
               delete v;return false;}
         }
      }

      //START CAR
      char keys_in_car=LCSrandom(5)>0,key_search_total=0;
      int key_location=LCSrandom(5),nervous_counter=0;
      //char ignition_progress=0;

      for(bool started=false;!started;)
      {
         nervous_counter++;
         erase();
         set_color(COLOR_WHITE,COLOR_BLACK,1);
         move(0,0);
         addstr("Adventures in Liberal Car Theft");
         printcreatureinfo(&cr);
         makedelimiter();

         int y=10;

         set_color(COLOR_WHITE,COLOR_BLACK,0);
         move(y++,0);
         addstr(cr.name, gamelog);
         addstr(" is behind the wheel of a ", gamelog);
         addstr(carname, gamelog);
         addstr(".", gamelog);
         gamelog.nextMessage();

         if(alarmon)
         {
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            move(y++,0);
            if(sensealarm)addstr("THE VIPER");
            else addstr(carname);
            addstr(":   ");
            set_color(COLOR_RED,COLOR_BLACK,1);
            if(sensealarm)addstr("REMOVE YOURSELF FROM THE VEHICLE!   <BEEP!!> <BEEP!!>");
            else addstr("<BEEP!!> <BEEP!!> <BEEP!!> <BEEP!!>");
         }

         move((++y)++,0);
         set_color(COLOR_WHITE,COLOR_BLACK,0);
         addstr("A - Hotwire the car.");
         set_color(COLOR_WHITE,COLOR_BLACK,0);
         move(y++,0);
         addstr("B - Desperately search for keys.");
         move(y++,0);
         if(!sensealarm)addstr("Enter - Call it a day.");
         else {addstr("Enter - The Viper has finally deterred ");addstr(cr.name);addstr(".");}
         y++;

         char method=-1;
         while(method==-1)
         {
            int c=getkey();
            if(c=='a') method=0;
            if(c=='b') method=1;
            if(c=='x'||c==ENTER||c==ESC||c==SPACEBAR){delete v;return false;} // Call it a day and try again tomorrow
         }

         //HOTWIRE CAR
         if(method==0)
         {
            if(cr.skill_check(SKILL_SECURITY,DIFFICULTY_CHALLENGING))
            {
               switch (fieldskillrate)
               {
                  case FIELDSKILLRATE_FAST:
                     cr.train(SKILL_SECURITY, 50);break;
                  case FIELDSKILLRATE_CLASSIC:
                     cr.train(SKILL_SECURITY, MAX(10 - cr.get_skill(SKILL_SECURITY), 0));break;
                  case FIELDSKILLRATE_HARD:
                     cr.train(SKILL_SECURITY, 0);break;
               }
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(y++,0);
               addstr(cr.name, gamelog);
               addstr(" hotwires the car!", gamelog);
               gamelog.nextMessage();

               getkey();

               started=true;
            }
            else
            {
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(y++,0);
               addstr(cr.name, gamelog);
               int flavor_text;
               if(cr.get_skill(SKILL_SECURITY) < 4)
                  flavor_text = LCSrandom(3);
               else flavor_text = LCSrandom(5);
               switch(flavor_text)
               {
                  case 0:addstr(" fiddles with the ignition, but the car doesn't start.", gamelog);break;
                  case 1:addstr(" digs around in the steering column, but the car doesn't start.", gamelog);break;
                  case 2:addstr(" touches some wires together, but the car doesn't start.", gamelog);break;
                  case 3:addstr(" makes something in the engine click, but the car doesn't start.", gamelog);break;
                  case 4:addstr(" manages to turn on some dash lights, but the car doesn't start.", gamelog);break;
               }
               gamelog.nextMessage();

               getkey();
            }
         }
         //KEYS
         if(method==1)
         {
            int difficulty;
            const char * location;

            if(!keys_in_car)
            {
               difficulty = DIFFICULTY_IMPOSSIBLE;
               location   = "in SPACE. With ALIENS. Seriously.";
            }
            else switch(key_location)
            {
            case 0:
            default:
               difficulty = DIFFICULTY_AUTOMATIC;
               location   = "in the ignition.  Damn.";
               break;
            case 1:
               difficulty = DIFFICULTY_EASY;
               location   = "above the pull-down sunblock thingy!";
               break;
            case 2:
               difficulty = DIFFICULTY_EASY;
               location   = "in the glove compartment!";
               break;
            case 3:
               difficulty = DIFFICULTY_AVERAGE;
               location   = "under the front seat!";
               break;
            case 4:
               difficulty = DIFFICULTY_HARD;
               location   = "under the back seat!";
               break;
            }
            if(cr.attribute_check(ATTRIBUTE_INTELLIGENCE,difficulty))
            {
               set_color(COLOR_GREEN,COLOR_BLACK,1);
               move(y++,0);
               if(law[LAW_FREESPEECH]==-2)addstr("Holy [Car Keys]!  ", gamelog); // Holy car keys Batman!
               else addstr("Holy shit!  ", gamelog);
               addstr(cr.name, gamelog);
               addstr(" found the keys ", gamelog);
               addstr(location, gamelog);
               gamelog.nextMessage();

               getkey();

               started=true;
            }
            else
            {
               key_search_total++;
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(y++,0);
               addstr(cr.name, gamelog);
               addstr(": <rummaging> ", gamelog);
               set_color(COLOR_GREEN,COLOR_BLACK,1);
               if(key_search_total==5)
                  addstr("Are they even in here?", gamelog);
               else if(key_search_total==10)
                  addstr("I don't think they're in here...", gamelog);
               else if(key_search_total==15)
                  addstr("If they were here, I'd have found them by now.", gamelog);
               else if (key_search_total>15)
               {
                  switch(LCSrandom(5))
                  {
                  case 0:addstr("This isn't working!", gamelog);break;
                  case 1:addstr("Why me?", gamelog);break;
                  case 2:addstr("What do I do now?", gamelog);break;
                  case 3:addstr("Oh no...", gamelog);break;
                  case 4:addstr("I'm going to get arrested, aren't I?", gamelog);break;
                  }
               }
               else
               {
                  switch(LCSrandom(5))
                  {
                     case 0:addstr("Please be in here somewhere...", gamelog);break;
                     case 1:
                        if(law[LAW_FREESPEECH]==-2)addstr("[Shoot]!  Where are they?!", gamelog);
                        else addstr("Fuck!  Where are they?!", gamelog);
                        break;
                     case 2:addstr("Come on, baby, come to me...", gamelog);break;
                     case 3:
                        if(law[LAW_FREESPEECH]==-2)addstr("[Darn] it...", gamelog);
                        else addstr("Dammit...", gamelog);
                        break;
                     case 4:addstr("I wish I could hotwire this thing...", gamelog);break;
                  }
               }
               gamelog.nextMessage();

               getkey();
            }
         }

         //NOTICE CHECK
         if(!started&&(!LCSrandom(50)||(!LCSrandom(5)&&alarmon)))
         {
            set_color(COLOR_RED,COLOR_BLACK,1);
            move(y++,0);
            addstr(cr.name, gamelog);
            addstr(" has been spotted by a passerby!", gamelog);
            gamelog.nextMessage();

            getkey();

            //FOOT CHASE
            chaseseq.clean();
            chaseseq.location=location[cr.location]->parent;
            newsstoryst *ns=new newsstoryst;
            ns->type=NEWSSTORY_CARTHEFT;
            newsstory.push_back(ns);
            sitestory=ns;
            makechasers(-1,5);

            if(footchase(cr)){
               mode=GAMEMODE_BASE;
               delete v;return 0;}
            else {
               mode=GAMEMODE_BASE;
               delete v;return 0;}
         }

         // Nervous message check
         else if (!started&&(LCSrandom(7)+5)<nervous_counter)
         {
            nervous_counter=0;
            move(++y,0);y++;
            set_color(COLOR_YELLOW,COLOR_BLACK,1);
            addstr(cr.name, gamelog);
            switch(LCSrandom(3))
            {
               case 0:addstr(" hears someone nearby making a phone call.", gamelog);break;
               case 1:addstr(" is getting nervous being out here this long.", gamelog);break;
               case 2:addstr(" sees a police car driving around a few blocks away.", gamelog);break;
            }
            gamelog.nextMessage();

            getkey();
         }
      }

      //CHASE SEQUENCE
         //CAR IS OFFICIAL, THOUGH CAN BE DELETE BY chasesequence()
      addjuice(cr,v->steal_juice(),100);

      vehicle.push_back(v);
      v->add_heat(14+v->steal_extraheat());
      v->set_location(cr.base);
      // Automatically assign this car to this driver, if no other one is present
      if(cr.pref_carid==-1)
      {
         cr.pref_carid = v->id();
         cr.pref_is_driver = true;
      }

      chaseseq.clean();
      chaseseq.location=location[cr.location]->parent;
      int chaselev=!LCSrandom(13-windowdamage);
      if(chaselev>0||(v->vtypeidname()=="POLICECAR"&&LCSrandom(2))) //Identify police cruiser. Temporary solution? -XML
      {
         v->add_heat(10);
         chaselev=1;
         newsstoryst *ns=new newsstoryst;
         ns->type=NEWSSTORY_CARTHEFT;
         newsstory.push_back(ns);
         sitestory=ns;
         makechasers(-1,chaselev);
         if(!chasesequence(cr,*v)) // Caught or killed in the chase. Do not need to delete vehicle.
            return 0;
      }

      return 1;
   }

   return 0;
}

bool carselect(Creature &cr,short &cartype)
{
   cartype=-1;

   vector<int> cart;
   for(int a=0;a<len(vehicletype);a++)
      if(vehicletype[a]->steal_difficultytofind()<10) cart.push_back(a);

   int page=0;

   while(true)
   {
      erase();

      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(0,0);
      addstr("What type of car will ");
      addstr(cr.name);
      addstr(" try to find and steal today?");
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      move(1,0);
      addstr("ÄÄÄÄTYPEÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄDIFFICULTY TO FIND UNATTENDEDÄÄ");

      int y=2,difficulty;
      for(int p=page*19;p<len(cart)&&p<page*19+19;p++)
      {
         set_color(COLOR_WHITE,COLOR_BLACK,0);
         move(y,0);
         addchar(y+'A'-2);addstr(" - ");
         addstr(vehicletype[cart[p]]->longname());

         move(y++,49);
         difficulty=vehicletype[cart[p]]->steal_difficultytofind();
         switch(difficulty)
         {
            case 0:
               set_color(COLOR_GREEN,COLOR_BLACK,1);
               addstr("Simple");
               break;
            case 1:
               set_color(COLOR_CYAN,COLOR_BLACK,1);
               addstr("Very Easy");
               break;
            case 2:
               set_color(COLOR_CYAN,COLOR_BLACK,0);
               addstr("Easy");
               break;
            case 3:
               set_color(COLOR_BLUE,COLOR_BLACK,1);
               addstr("Below Average");
               break;
            case 4:
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               addstr("Average");
               break;
            case 5:
               set_color(COLOR_WHITE,COLOR_BLACK,0);
               addstr("Above Average");
               break;
            case 6:
               set_color(COLOR_YELLOW,COLOR_BLACK,1);
               addstr("Hard");
               break;
            case 7:
               set_color(COLOR_MAGENTA,COLOR_BLACK,0);
               addstr("Very Hard");
               break;
            case 8:
               set_color(COLOR_MAGENTA,COLOR_BLACK,1);
               addstr("Extremely Difficult");
               break;
            case 9:
               set_color(COLOR_RED,COLOR_BLACK,0);
               addstr("Nearly Impossible");
               break;
            default:
               set_color(COLOR_RED,COLOR_BLACK,1);
               addstr("Impossible");
               break;
         }
      }

      set_color(COLOR_WHITE,COLOR_BLACK,0);
      move(22,0);
      addstr("Press a Letter to select a Type of Car");
      move(23,0);
      addpagestr();

      int c=getkey();

      //PAGE UP
      if((c==interface_pgup||c==KEY_UP||c==KEY_LEFT)&&page>0) page--;
      //PAGE DOWN
      if((c==interface_pgdn||c==KEY_DOWN||c==KEY_RIGHT)&&(page+1)*19<len(cart)) page++;

      if(c>='a'&&c<='s')
      {
         int p=page*19+c-'a';
         if(p<len(cart))
         {
            cartype=cart[p];
            return true;
         }
      }

      // Too easy to accidentally back out
      // Not a big problem if this page isn't skippable
      // (There's no immediate risk in picking a car)
      // - JDS
      //if(c=='x'||c==ENTER||c==ESC||c==SPACEBAR)break;
   }

   return false;
}

/* get a wheelchair */
void getwheelchair(Creature &cr,char &clearformess)
{
   if(clearformess) erase();
   else makedelimiter();

   if(LCSrandom(2))
   {
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(8,1);
      addstr(cr.name, gamelog);
      addstr(" has procured a wheelchair.", gamelog);

      cr.flag|=CREATUREFLAG_WHEELCHAIR;
   }
   else
   {
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(8,1);
      addstr(cr.name, gamelog);
      addstr(" was unable to get a wheelchair.  Maybe tomorrow...", gamelog);
   }
   gamelog.nextMessage();

   getkey();
}
