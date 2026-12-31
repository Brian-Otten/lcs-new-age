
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

/* select new game options */
void setup_newgame()
{
   music.play(MUSIC_NEWGAME);
   bool classicmode   = false;
   bool strongccs     = false;
   bool nightmarelaws = false;
   multipleCityMode   = false;
   stalinmode         = false;
   
   clear();
   while(true)
   {
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(4,6);
      addstr("New Game of Liberal Crime Squad: Advanced Gameplay Options");
      move(7,0);
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      if(classicmode)
         addstr("[X]");
      else addstr("[ ]");
      addstr(" A - Classic Mode: No Conservative Crime Squad.");
      move(9,0);
      if(!classicmode)
         set_color(COLOR_WHITE,COLOR_BLACK,0);
      else set_color(COLOR_BLACK,COLOR_BLACK,1);
      if(strongccs)
         addstr("[X]");
      else addstr("[ ]");
      addstr(" B - We Didn't Start The Fire: The CCS starts active and extremely strong.");
      move(11,0);
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      if(nightmarelaws)
         addstr("[X]");
      else addstr("[ ]");
      addstr(" C - Nightmare Mode: Liberalism is forgotten. Is it too late to fight back?");
      move(13,0);
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      if(multipleCityMode)
         addstr("[X]");
      else addstr("[ ]");
      addstr(" D - National LCS: Advanced play across multiple cities.");
      move(15,0);
      if(nocourtpurge)
         addstr("[X]");
      else addstr("[ ]");
      addstr(" E - Marathon Mode: Prevent Liberals from amending the Constitution.");
#ifdef ALLOWSTALIN
      move(17,0);
      if(stalinmode)
         addstr("[X]");
      else addstr("[ ]");
      addstr(" F - Stalinist Mode: Enable Stalinist Comrade Squad (not fully implemented).");
      move(21,4);
#else // ALLOWSTALIN
      move(19,4);
#endif // ALLOWSTALIN
      addstr("Press any other key to continue...");
      
      int c=getkey();
      
      if(c=='a')
      {
         classicmode=!classicmode;
         continue;
      }
      if(c=='b')
      {
         strongccs=!strongccs;
         continue;
      }
      if(c=='c')
      {
         nightmarelaws=!nightmarelaws;
         continue;
      }
      if(c=='d')
      {
         multipleCityMode=!multipleCityMode;
         continue;
      }
      if(c=='e')
      {
         nocourtpurge=!nocourtpurge;
         notermlimit=!notermlimit;
         continue;
      }
#ifdef ALLOWSTALIN
      if(c=='f')
      {
         stalinmode=!stalinmode;
         continue;
      }
#endif
      break;
   }
   
   //Set up Terra Vitae to have medium health, but increase if initial difficulty is high
   terra_vitae_health = 8;
   
   if(nightmarelaws)
   {
      for(int l=0;l<LAWNUM;l++)
         law[l]=ALIGN_ARCHCONSERVATIVE;
      for(int a=0;a<VIEWNUM-4;a++)
         attitude[a]=LCSrandom(20);
      for(int s=0;s<SENATENUM;s++)
      {
         if(s<55) senate[s]=ALIGN_ARCHCONSERVATIVE;
         else if(s<70) senate[s]=ALIGN_CONSERVATIVE;
         else if(s<80) senate[s]=ALIGN_MODERATE;
         else if(s<97) senate[s]=ALIGN_LIBERAL;
         else senate[s]=ALIGN_ELITELIBERAL;
      }
      
      for(int h=0;h<HOUSENUM;h++)
      {
         if(h<220) house[h]=ALIGN_ARCHCONSERVATIVE;
         else if(h<350) house[h]=ALIGN_CONSERVATIVE;
         else if(h<400) house[h]=ALIGN_MODERATE;
         else if(h<425) house[h]=ALIGN_LIBERAL;
         else house[h]=ALIGN_ELITELIBERAL;
      }
      
      for(int c=0;c<COURTNUM;c++)
      {
         if(c<5) court[c]=ALIGN_ARCHCONSERVATIVE;
         else if(c<7) court[c]=ALIGN_CONSERVATIVE;
         else if(c<8) court[c]=ALIGN_MODERATE;
         else if(c<8) court[c]=ALIGN_LIBERAL;
         else court[c]=ALIGN_ELITELIBERAL;
         do
         {
            if(court[c]==ALIGN_ARCHCONSERVATIVE)
               generate_name(courtname[c],GENDER_WHITEMALEPATRIARCH);
            else generate_name(courtname[c]);
         } while(len(courtname[c])>20);
      }
      
      terra_vitae_health += 4;
   }
   if(classicmode)
   {
      endgamestate=ENDGAME_CCS_DEFEATED;
      terra_vitae_health -= 2;
   }
   else if(strongccs)
   {
      endgamestate=ENDGAME_CCS_ATTACKS;
      //attitude[VIEW_POLITICALVIOLENCE]=90;
      terra_vitae_health += 4;
   }
   
   clear();
   while(true)
   {
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(2,6);
      addstr("New Game of Liberal Crime Squad: Your Agenda");
      move(6,0);
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      if(wincondition==WINCONDITION_ELITE)
         addstr("[X]");
      else addstr("[ ]");
      addstr(" A - No Compromise Classic - I will make all our laws Elite Liberal!");
      move(8,0);
      if(!classicmode)
         set_color(COLOR_WHITE,COLOR_BLACK,0);
      else set_color(COLOR_BLACK,COLOR_BLACK,1);
      if(wincondition==WINCONDITION_EASY)
         addstr("[X]");
      else addstr("[ ]");
      addstr(" B - Democrat Mode - Most laws must be Elite Liberal, some can be Liberal.");
      move(10,0);
      if(!classicmode)
         set_color(COLOR_WHITE,COLOR_BLACK,0);
      else set_color(COLOR_BLACK,COLOR_BLACK,1);
      move(13,4);
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      addstr("Press any other key to continue...");
      
      int c=getkey();
      
      if(c=='a')
      {
         wincondition=WINCONDITION_ELITE;
         continue;
      }
      if(c=='b')
      {
         wincondition=WINCONDITION_EASY;
         terra_vitae_health -= 2;
         continue;
      }
      break;
   }
    
    
    clear();
    while(true)
    {
        set_color(COLOR_WHITE,COLOR_BLACK,1);
        move(2,6);
        addstr("New Game of Liberal Crime Squad: the Fires of Civil War");
        
        move(6,0);
        set_color(COLOR_WHITE,COLOR_BLACK,0);
        if((global_violence_threshold==VIOLENCE_CIVILWAR_LIKELY) && !civilwarcherry)
           addstr("[X]");
        else addstr("[ ]");
        addstr("A - Civil war hasn't started yet, but the country is a powder keg!");
        
        move(8,0);
        set_color(COLOR_WHITE,COLOR_BLACK,0);
        if((global_violence_threshold==VIOLENCE_CIVILWAR_NORMAL) && !civilwarcherry)
           addstr("[X]");
        else addstr("[ ]");
        addstr("B - Most Americans aren't considering civil war... yet.");
        
        move(10,0);
        set_color(COLOR_WHITE,COLOR_BLACK,0);
        if((global_violence_threshold==VIOLENCE_CIVILWAR_UNLIKELY) && !civilwarcherry)
           addstr("[X]");
        else addstr("[ ]");
        addstr("C - The LCS (and CCS) will have to work to start a civil war!");
        
        move(12,0);
        set_color(COLOR_WHITE,COLOR_BLACK,0);
        if(civilwarcherry > 0)
           addstr("[X]");
        else addstr("[ ]");
        addstr("D - The civil war has already begun! Watch the country burn!");
        
        move(14,0);
        set_color(COLOR_WHITE,COLOR_BLACK,0);
        if(civilwarcherry < 0)
           addstr("[X]");
        else addstr("[ ]");
        addstr("E - Classic mode; civil war can never happen!");
        
        move(18,4);
        set_color(COLOR_WHITE,COLOR_BLACK,0);
        addstr("Press any other key to continue...");
        
        int c=getkey();
        
        if(c=='a')
        {
            global_violence_threshold = VIOLENCE_CIVILWAR_LIKELY;
            civilwarcherry = 0;
            continue;
        }
        if(c=='b')
        {
            global_violence_threshold = VIOLENCE_CIVILWAR_NORMAL;
            civilwarcherry = 0;
            continue;
        }
        if(c=='c')
        {
            global_violence_threshold = VIOLENCE_CIVILWAR_UNLIKELY;
            civilwarcherry = 0;
            continue;
        }
        if(c=='d')
        {
            global_violence_threshold = VIOLENCE_CIVILWAR_NORMAL;
            civilwarcherry = 1;
            continue;
        }
        if(c=='e')
        {
            global_violence_threshold = VIOLENCE_CIVILWAR_NORMAL;
            civilwarcherry = -1;
            continue;
        }
        break;
    }
    
    
   
   clear();
   while(true)
   {
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(4,6);
      addstr("New Game of Liberal Crime Squad: Field Learning");
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      move(5,6);
      addstr("(affects Security, Stealth, Disguise, & Driving)");
      move(8,0);
      if(fieldskillrate==FIELDSKILLRATE_FAST)
         addstr("[X]");
      else addstr("[ ]");
      addstr(" A - Fast skills - Grinding is Conservative!");
      move(10,0);
      if(fieldskillrate==FIELDSKILLRATE_CLASSIC)
         addstr("[X]");
      else addstr("[ ]");
      addstr(" B - Classic - Excellence requires practice.");
      move(12,0);
      if(fieldskillrate==FIELDSKILLRATE_HARD)
         addstr("[X]");
      else addstr("[ ]");
      addstr(" C - Hard Mode - Learn from the best, or face arrest!");
      move(16,4);
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      addstr("Press any other key to continue...");
      
      int c=getkey();
      
      if(c=='a')
      {
         fieldskillrate=FIELDSKILLRATE_FAST;
         terra_vitae_health -= 2;
         continue;
      }
      if(c=='b')
      {
         fieldskillrate=FIELDSKILLRATE_CLASSIC;
         continue;
      }
      if(c=='c')
      {
         fieldskillrate=FIELDSKILLRATE_HARD;
         terra_vitae_health += 4;
         continue;
      }
      break;
   }
   
   
   clear();
   while(true)
   {
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(4,6);
      addstr("New Game of Liberal Crime Squad: Movie frequency");
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      move(5,6);
      addstr("(how often movies happen)");
      move(8,0);
      if(moviefrequency==MOVIENUMBER_FREQUENT)
         addstr("[X]");
      else addstr("[ ]");
      addstr(" A - Frequent movies - the more the merrier!");
      move(10,0);
      if(moviefrequency==MOVIENUMBER_COMMON)
         addstr("[X]");
      else addstr("[ ]");
      addstr(" B - Common movies - half as many as frequent");
      move(12,0);
      if(moviefrequency==MOVIENUMBER_UNCOMMON)
         addstr("[X]");
      else addstr("[ ]");
      addstr(" C - Uncommon movies - half as many as common");
      move(14,0);
      if(moviefrequency==MOVIENUMBER_RARE)
         addstr("[X]");
      else addstr("[ ]");
      addstr(" D - Rare movies - half as many as uncommon");
      move(16,0);
      if(moviefrequency==MOVIENUMBER_EXOTIC)
         addstr("[X]");
      else addstr("[ ]");
      addstr(" E - Exotic movies - half as many as rare");
      move(18,0);
      if(moviefrequency==MOVIENUMBER_NEVER)
         addstr("[X]");
      else addstr("[ ]");
      addstr(" F - no movies - movies will not trigger ever");
      
      move(20,4);
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      addstr("Press any other key to continue...");
      
      int c=getkey();
      
      if(c=='a')
      {
         moviefrequency=MOVIENUMBER_FREQUENT;
         continue;
      }
      if(c=='b')
      {
         moviefrequency=MOVIENUMBER_COMMON;
         continue;
      }
      if(c=='c')
      {
         moviefrequency=MOVIENUMBER_UNCOMMON;
         continue;
      }
      if(c=='d')
      {
         moviefrequency=MOVIENUMBER_RARE;
         continue;
      }
      if(c=='e')
      {
         moviefrequency=MOVIENUMBER_EXOTIC;
         continue;
      }
      if(c=='f')
      {
         moviefrequency=MOVIENUMBER_NEVER;
         continue;
      }
      break;
   }
    
   
   if (!nightmarelaws)
      wilderness_health = (WILDERNESS_HEALTH_MAXIMUM * 3) / 4;
   else
      wilderness_health = WILDERNESS_HEALTH_MAXIMUM / 2;
   necstate=NEC_DORMANT;
    for (int i = 0; i < SKILLNUM; i++)
        nec_defeats[i] = 0;
    
   initialize_lobbies("Lobbies.txt");
}

enum recruits
{
   RECRUITS_GANG,
   RECRUITS_NONE
};

/* creates your founder */
void makecharacter()
{
   Creature *newcr=new Creature;
   int movieodds = 10 * (endgamestate + 4 - law[LAW_FREESPEECH]);
   newcr->align=1;
   
#ifdef BLIND
   newcr->special[SPECIALWOUND_RIGHTEYE]=1;
   newcr->special[SPECIALWOUND_LEFTEYE]=1;
#endif
#ifdef SPINE
   newcr->special[SPECIALWOUND_UPPERSPINE]=1;
   newcr->special[SPECIALWOUND_LOWERSPINE]=1;
#endif
#ifdef NOFACE
   newcr->special[SPECIALWOUND_TONGUE]=1;
   newcr->special[SPECIALWOUND_RIGHTEYE]=1;
   newcr->special[SPECIALWOUND_LEFTEYE]=1;
   newcr->special[SPECIALWOUND_NOSE]=1;
#endif
#ifdef NOWALK
   newcr->special[SPECIALWOUND_UPPERSPINE]=1;
   newcr->special[SPECIALWOUND_LOWERSPINE]=1;
   newcr->special[SPECIALWOUND_NECK]=1;
   newcr->wound[BODYPART_LEG_RIGHT]=1;
   newcr->wound[BODYPART_LEG_LEFT]=1;
#endif
#ifdef INTERNAL
   newcr->special[SPECIALWOUND_RIGHTLUNG]=1;
   newcr->special[SPECIALWOUND_LEFTLUNG]=1;
   newcr->special[SPECIALWOUND_HEART]=1;
   newcr->special[SPECIALWOUND_LIVER]=1;
   newcr->special[SPECIALWOUND_STOMACH]=1;
   newcr->special[SPECIALWOUND_LEFTKIDNEY]=1;
   newcr->special[SPECIALWOUND_RIGHTKIDNEY]=1;
   newcr->special[SPECIALWOUND_SPLEEN]=1;
#endif
   
   newcr->set_attribute(ATTRIBUTE_HEART,8);
   newcr->set_attribute(ATTRIBUTE_WISDOM,1);
   newcr->set_attribute(ATTRIBUTE_INTELLIGENCE,3);
   newcr->set_attribute(ATTRIBUTE_AGILITY,5);
   newcr->set_attribute(ATTRIBUTE_STRENGTH,4);
   newcr->set_attribute(ATTRIBUTE_HEALTH,6);
   newcr->set_attribute(ATTRIBUTE_CHARISMA,4);
   for(int sk=0;sk<SKILLNUM;sk++)newcr->set_skill(sk,0);
   
   char first[3][80];
   char last[80];
   bool male = LCSrandom(2); // whether or not starting gender is male
   char gender = newcr->gender_liberal = newcr->gender_conservative = (male ? GENDER_MALE : GENDER_FEMALE);
   do {
      firstname(first[0], GENDER_NEUTRAL);
      firstname(first[1], GENDER_MALE);
      firstname(first[2], GENDER_FEMALE);
      lastname(last);
   } while(strcmp(first[0],last) == 0 && strcmp(first[1],last) == 0 && strcmp(first[2],last) == 0);
   
   {
      Armor a(*armortype[getarmortype("ARMOR_CLOTHES")]);
      newcr->give_armor(a,NULL);
   }
   
   bool choices=true;
   
   while(true)
   {
      erase();
      
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(4,6);
      addstr("The Founder of the Liberal Crime Squad");
      
      move(7,2);
      addstr("FIRST NAME: ");
      addstr(first[(int)gender]);
      move(7,30);
      set_color(COLOR_BLACK,COLOR_BLACK,1);
      addstr(" (Press A to have your parents reconsider)");
      
      move(9,2);
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      addstr("LAST NAME: ");
      addstr(last);
      move(9,30);
      set_color(COLOR_BLACK,COLOR_BLACK,1);
      addstr(" (Press B to be born to a different family)");
      
      move(11,2);
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      addstr("SEX: ");
      if(newcr->gender_conservative == GENDER_MALE)
      {
         set_color(COLOR_CYAN,COLOR_BLACK,1);
         addstr("Male");
      }
      else if(newcr->gender_conservative == GENDER_FEMALE)
      {
         set_color(COLOR_MAGENTA,COLOR_BLACK,1);
         addstr("Female");
      }
      else
      {
         set_color(COLOR_YELLOW,COLOR_BLACK,1);
         addstr("It's Complicated");
      }
      move(11,30);
      set_color(COLOR_BLACK,COLOR_BLACK,1);
      addstr(" (Press C to change your sex at birth)");
      
      move(13,2);
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      addstr("HISTORY: ");
      if(choices)
      {
         set_color(COLOR_GREEN,COLOR_BLACK,1);
         addstr("Let Me Choose");
      }
      else
      {
         set_color(COLOR_RED,COLOR_BLACK,1);
         addstr("Let Fate Decide");
      }
      move(13,30);
      set_color(COLOR_BLACK,COLOR_BLACK,1);
      addstr(" (Press D to toggle childhood)");
      
      if(!multipleCityMode)
      {
         move(15,2);
         set_color(COLOR_WHITE,COLOR_BLACK,1);
         addstr("CITY: ");
         addstr(lcityname);
         move(15,30);
         set_color(COLOR_BLACK,COLOR_BLACK,1);
         addstr(" (Press E to relocate)");
      }
      
      move(19-multipleCityMode*2,4);
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      addstr("Press any other key when ready to begin...");
      
      int c=getkey();
      
      if(c=='a')
      {
         do {
            firstname(first[(int)gender],newcr->gender_conservative);
         } while(strcmp(first[(int)gender],last) == 0);
         continue;
      }
      if(c=='b')
      {
         do {
            lastname(last);
         } while(strcmp(first[0],last) == 0 && strcmp(first[1],last) == 0 && strcmp(first[2],last) == 0);
         continue;
      }
      if(c=='c')
      {
         if((newcr->gender_conservative == GENDER_FEMALE && !male) ||
            (newcr->gender_conservative == GENDER_NEUTRAL && male))
            newcr->gender_conservative = GENDER_MALE;
         else if((newcr->gender_conservative == GENDER_MALE && !male) ||
                 (newcr->gender_conservative == GENDER_FEMALE && male))
            newcr->gender_conservative = GENDER_NEUTRAL;
         else
            newcr->gender_conservative = GENDER_FEMALE;
         
         gender = newcr->gender_liberal = newcr->gender_conservative;
         continue;
      }
      if(c=='d')
      {
         choices = !choices;
         continue;
      }
      if(c=='e' && !multipleCityMode)
      {
         strcpy(lcityname,cityname());
         continue;
      }
      break;
   }
   
   strcpy(newcr->propername,first[(int)gender]);
   strcat(newcr->propername," ");
   strcat(newcr->propername,last);
   
   int c;
   bool hasmaps=false;
   bool makelawyer=false;
   bool gaylawyer=false;
   Vehicle * startcar = NULL;
   char recruits = RECRUITS_NONE;
   char base = SITE_RESIDENTIAL_SHELTER;
   
   for(int q=0;q<10;q++)
   {
      erase();
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(0,0);
      addstr("Insight into a Revolution:  My Traumatic Childhood");
      set_color(COLOR_WHITE,COLOR_BLACK,0);
      
      //A - Thief
      //B - Fighter
      //C - Student
      //D - Generalist/Sleepers
      //E - Recruiter
      
      char selection = LCSrandom(5);
      
      switch(q)
      {
            
            /*
             - The anniversary of Hitler's suicide. - SKILL_PISTOL 1 (lol)
             - Indira Gandhi Killed
             */
            
         case 0:
            move(2,0);addstr("The day I was born in 1984...");
            
            move(5,0);
            if(choices || selection == 0)
               addstr("A - the Polish priest Popieluszko was kidnapped by government agents.");
            //ATTRIBUTE_AGILITY 2
            // Oct. 19, 1984
            move(7,0);
            if(choices || selection == 1)
               addstr("B - was the 3rd anniversary of the assassination attempt on Ronald Reagan.");
            //ATTRIBUTE_STRENGTH 2
            // Mar. 3, 1984
            move(9,0);
            if(choices || selection == 2)
               addstr("C - the Macintosh was introduced.");
            //ATTRIBUTE_INTELLIGENCE 2
            // Jan. 24, 1984
            move(11,0);
            if(choices || selection == 3)
               addstr("D - the Nobel Peace Prize went to Desmond Tutu for opposition to apartheid.");
            //ATTRIBUTE_HEART 2
            // Oct. 16, 1984
            move(13,0);
            if(choices || selection == 4)
               addstr("E - the Sandanista Front won the elections in Nicaragua.");
            //ATTRIBUTE_CHARISMA 2
            // Sept. 4, 1984
            //move(14,0);
            //if(choices || selection == 5)
            //addstr("F - the United Nations condemned Iraq's use of chemical weapons.");
            //ATTRIBUTE_HEALTH 2
            //March 30, 1984
            
            move(17,0);
            addstr("The doctor said I was ");
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            if(newcr->gender_conservative == GENDER_MALE)
               addstr("a boy");
            else if(newcr->gender_conservative == GENDER_FEMALE)
               addstr("a girl");
            else
               addstr("an intersex baby");
            set_color(COLOR_WHITE,COLOR_BLACK,0);
            addstr(".");
            
            move(19,0);
            addstr("My parents ");
            if(newcr->gender_conservative == GENDER_NEUTRAL)
            {
               addstr("insisted otherwise.");
               move(20,0);
               addstr("They ");
            }
            
            addstr("named me ");
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            addstr(newcr->propername);
            set_color(COLOR_WHITE,COLOR_BLACK,0);
            addstr(".");
            
            break;
            
            // My first memory was...
            // my father burning my back with a cigarette
            // When he was really into the sauce...
            //
            // XXX: Needs an option to have the founder have been in the Army -- LK
            // XXX: Something I forgot.
            
         case 1:
            move(2,0);addstr("When I was bad...");
            move(5,0);
            if(choices || selection == 0)
               addstr("A - my parents grounded me and hid my toys, but I knew where they put them."); // Toy box
            //SKILL_SECURITY 1
            //ATTRIBUTE_AGILITY 1
            move(7,0);
            if(choices || selection == 1)
               addstr("B - my father beat me.  I learned to take a punch earlier than most.");
            //SKILL_HANDTOHAND 1
            //ATTRIBUTE_HEALTH 1
            move(9,0);
            if(choices || selection == 2)
               addstr("C - I was sent to my room, where I studied quietly by myself, alone.");
            //SKILL_WRITING 1
            //ATTRIBUTE_INTELLIGENCE 1
            move(11,0);
            if(choices || selection == 3)
               addstr("D - my parents argued with each other about me, but I was never punished.");
            //SKILL_PERSUASION 1
            //ATTRIBUTE_HEART 1
            move(13,0);
            if(choices || selection == 4)
               addstr("E - my father lectured me endlessly, trying to make me think like him.");
            //SKILL_PSYCHOLOGY 1
            //ATTRIBUTE_CHARISMA 1
            
            /*switch(c)
             {
             case 'e':
             move(17,4);
             addstr("\"The worst has happened. Someone wanted to kill and killed");
             move(18,4);
             addstr("not only the a man, not only a Pole, not only a priest.");
             move(19,4);
             addstr("Someone wanted to kill the hope that it is possible to avoid");
             move(20,4);
             addstr("violence in Polish political life.\"");
             move(21,8);
             addstr("- Solidarity Leader Lech Walesa");
             break;
             default:
             break;
             }*/
            break;
         case 2:
            move(2,0);addstr("In elementary school...");
            move(5,0);
            if(choices || selection == 0)
               addstr("A - I was mischievous, and always up to something.");
            //SKILL_DISGUISE 1
            //ATTRIBUTE_AGILITY 1
            move(7,0);
            if(choices || selection == 1)
               addstr("B - I had a lot of repressed anger.  I hurt animals.");
            //SKILL_PSYCHOLOGY 1
            //ATTRIBUTE_STRENGTH 1
            //ATTRIBUTE_AGILITY 1
            //ATTRIBUTE_HEART -1 <--- !
            move(9,0);
            if(choices || selection == 2)
               addstr("C - I was at the head of the class, and I worked very hard.");
            //ATTRIBUTE_INTELLIGENCE 1
            //SKILL_WRITING 1
            move(11,0);
            if(choices || selection == 3)
               addstr("D - I was unruly and often fought with the other children.");
            //SKILL_HANDTOHAND 1
            //ATTRIBUTE_STRENGTH 1
            move(13,0);
            if(choices || selection == 4)
               addstr("E - I was the class clown.  I even had some friends.");
            //SKILL_PERSUASION 1
            //ATTRIBUTE_CHARISMA 1
            break;
         case 3:
            move(2,0);addstr("When I turned 10...");
            move(5,0);
            if(choices || selection == 0)
               addstr("A - my parents divorced.  Whenever I talked, they argued, so I stayed quiet.");
            //SKILL_STEALTH 1
            move(7,0);
            if(choices || selection == 1)
               addstr("B - my parents divorced.  Violently.");
            //SKILL_HANDTOHAND 1
            move(9,0);
            if(choices || selection == 2)
               addstr("C - my parents divorced.  Acrimoniously.  I once tripped over the paperwork!");
            //SKILL_LAW 1
            move(11,0);
            if(choices || selection == 3)
               addstr("D - my parents divorced.  Mom slept with the divorce lawyer.");
            //SKILL_SEDUCTION 1
            move(13,0);
            if(choices || selection == 4)
               addstr("E - my parents divorced.  It still hurts to read my old diary.");
            //SKILL_WRITING 1
            break;
         case 4:
            move(2,0);addstr("In junior high school...");
            move(5,0);
            if(choices || selection == 0)
               addstr("A - I was into chemistry.  I wanted to know what made the world tick.");
            //SKILL_SCIENCE 2
            //ATTRIBUTE_INTELLIGENCE 2
            move(7,0);
            if(choices || selection == 1)
               addstr("B - I played guitar in a grunge band.  We sucked, but so did life.");
            //SKILL_MUSIC 2
            //ATTRIBUTE_CHARISMA 2
            move(9,0);
            if(choices || selection == 2)
               addstr("C - I drew things, a lot.  I was drawing a world better than this.");
            //SKILL_ART 2
            //ATTRIBUTE_HEART 2
            move(11,0);
            if(choices || selection == 3)
               addstr("D - I played violent video games at home.  I was a total outcast.");
            //SKILL_COMPUTERS 2
            //ATTRIBUTE_AGILITY 2
            move(13,0);
            if(choices || selection == 4)
               addstr("E - I was obsessed with swords, and started lifting weights.");
            //SKILL_SWORD 2
            //ATTRIBUTE_STRENGTH 2
            break;
         case 5:
            move(2,0);addstr("Things were getting really bad...");
            move(5,0);
            if(choices || selection == 0)
               addstr("A - when I stole my first car.  I got a few blocks before I totaled it.");
            //SKILL_DRIVING 1
            //SKILL_SECURITY 1
            move(7,0);
            if(choices || selection == 1)
               addstr("B - and I went to live with my dad.  He had been in Nam and he still drank.");
            //SKILL_SHOTGUN 1
            //SKILL_RIFLE 1
            //SKILL_PSYCHOLOGY 1
            move(9,0);
            if(choices || selection == 2)
               addstr("C - and I went completely goth.  I had no friends and made costumes by myself.");
            //SKILL_TAILORING 2
            move(11,0);
            if(choices || selection == 3)
               addstr("D - when I was sent to religious counseling, just stressing me out more.");
            //SKILL_RELIGION 1
            //SKILL_PSYCHOLOGY 1
            move(13,0);
            if(choices || selection == 4)
               addstr("E - and I tried being a teacher's assistant.  It just made me a target.");
            //SKILL_TEACHING 2
            break;
         case 6:
            move(2,0);addstr("Well, I knew it had reached a crescendo when...");
            move(5,0);
            if(choices || selection == 0)
               addstr("A - I stole a cop car when I was only 14.  I went to juvie for 6 months.");
            //SKILL_DRIVING 1
            //SKILL_SECURITY 1
            //ATTRIBUTE_INTELLIGENCE 1
            move(7,0);
            if(choices || selection == 1)
               addstr("B - my step mom shot her ex-husband, my dad, with a shotgun.  She got off.");//XXX: Sounds... Sexual...
            //SKILL_SHOTGUN 2
            //ATTRIBUTE_AGILITY 1
            move(9,0);
            if(choices || selection == 2)
               addstr("C - I tried wrestling for a quarter, desperate to fit in.");
            //ATTRIBUTE_STRENGTH 1
            //SKILL_HANDTOHAND 2
            move(11,0);
            if(choices || selection == 3)
               addstr("D - I got caught making out, and now I needed to be 'cured' of homosexuality.");
            //SKILL_SEDUCTION 1
            //SKILL_RELIGION 1
            //ATTRIBUTE_HEART 1
            move(13,0);
            if(choices || selection == 4)
               addstr("E - I resorted to controlling people.  Had my own clique of outcasts.");
            //SKILL_PERSUASION 2
            //ATTRIBUTE_CHARISMA 1
            break;
         case 7:
            move(2,0);addstr("I was only 15 when I ran away, and...");
            move(5,0);
            if(choices || selection == 0)
               addstr("A - I started robbing houses:  rich people only.  I was fed up with their crap.");
            //SKILL_SECURITY 1
            //SKILL_STEALTH 1
            //ATTRIBUTE_AGILITY 1
            move(7,0);
            if(choices || selection == 1)
               addstr("B - I hung out with thugs and beat the shit out of people.");
            //ATTRIBUTE_STRENGTH 1
            //SKILL_HANDTOHAND 2
            move(9,0);
            if(choices || selection == 2)
               addstr("C - I got a horrible job working fast food, smiling as people fed the man.");
            //ATTRIBUTE_CHARISMA 1
            //SKILL_BUSINESS 2
            move(11,0);
            if(choices || selection == 3)
               addstr("D - I let people pay me for sex.  I needed the money to survive.");
            //ATTRIBUTE_HEART -1
            //ATTRIBUTE_CHARISMA 2
            //SKILL_SEDUCTION 2
            move(13,0);
            if(choices || selection == 4)
               addstr("E - I volunteered for a left-wing candidate. It wasn't *real*, though, you know?");
            //ATTRIBUTE_INTELLIGENCE 1
            //SKILL_LAW 1
            //SKILL_PERSUASION 1
            break;
         case 8:
            move(2,0);addstr("Life went on.  On my 18th birthday...");
            move(5,0);
            if(choices || selection == 0)
               addstr("A - I got my hands on a sports car. The owner must have been pissed.");
            move(7,0);
            if(choices || selection == 1)
               addstr("B - I bought myself an assault rifle.");
            move(9,0);
            if(choices || selection == 2)
               addstr("C - I celebrated.  I'd saved a thousand bucks!");
            move(11,0);
            if(choices || selection == 3)
               addstr("D - I went to a party and met a cool law student.  We've been dating since.");//XXX: No Seduction?
            move(13,0);
            if(choices || selection == 4)
               addstr("E - I managed to acquire secret maps of several major buildings downtown.");
            break;
         case 9:
            move(2,0);addstr("For the past few years, I've been...");
            move(5,0);
            if(choices || selection == 0)
               addstr("A - stealing from Corporations.  I know they're still keeping more secrets.");
            //ATTRIBUTE_INTELLIGENCE 2
            //ATTRIBUTE_AGILITY 2
            //SKILL_SECURITY 2
            //SKILL_STEALTH 2
            // +Downtown apartment
            // +$500 (one month rent)
            move(7,0);
            if(choices || selection == 1)
               addstr("B - a violent criminal.  Nothing can change me, or stand in my way.");
            //SKILL_RIFLE 2
            //SKILL_PISTOL 2
            //SKILL_STREETSENSE 2
            //ATTRIBUTE_AGILITY 2
            //ATTRIBUTE_HEALTH 2
            //ATTRIBUTE_STRENGTH 2
            // +Crack house (with stockpiled rations)
            // +A crew (four gang members with knives and pistols)
            move(9,0);
            if(choices || selection == 2)
               addstr("C - taking college courses.  I can see how much the country needs help.");
            //SKILL_SCIENCE 2
            //SKILL_COMPUTERS 2
            //SKILL_WRITING 2
            //SKILL_TEACHING 2
            //SKILL_BUSINESS 1
            //SKILL_LAW 1
            //ATTRIBUTE_INTELLIGENCE 4
            // +University apartment
            // +$200 (one month rent)
            move(11,0);
            if(choices || selection == 3)
               addstr("D - surviving alone, just like anyone.  But we can't go on like this.");
            //SKILL_FIRSTAID 2
            //SKILL_STREETSENSE 2
            //ATTRIBUTE_INTELLIGENCE 1
            //ATTRIBUTE_AGILITY 1
            //ATTRIBUTE_HEALTH 2
            // +Homeless shelter
            // +1 all stats (except Wisdom)
            move(13,0);
            if(choices || selection == 4)
               addstr("E - writing my manifesto and refining my image.  I'm ready to lead.");
            //ATTRIBUTE_CHARISMA 2
            //ATTRIBUTE_INTELLIGENCE 2
            //SKILL_LAW 1
            //SKILL_PERSUASION 2
            //SKILL_WRITING 1
            // +Industrial apartment
            // +$100 (one month rent)
            // +50 juice
            move(17,0);
            addstr("I live in ");
            if(!multipleCityMode) addstr(lcityname);
            else addstr("Seattle, WA");
            addstr(", and it's about to experience real change.");
            break;
      }
      
      do
      {
         c=getkey();
         if(!choices) c='a'+selection;
      } while(c<'a'||c>'e');
      
      switch(q)
      {
         case 0:
            // Oct. 19, 1984
            if(c=='a')
            {
               newcr->adjust_attribute(ATTRIBUTE_AGILITY,+2);
               newcr->birthday_month = 10;
               newcr->birthday_day = 19;
               erase();
               CheckMovieInspiration(movieodds, GENRE_SPY, VIEW_RELIGION, VIEW_INTELLIGENCE, ALIGN_STALINIST, INSPIRATION_BEGINNING, q, 1);
            }
            // Mar. 3, 1984
            if(c=='b')
            {
               newcr->adjust_attribute(ATTRIBUTE_STRENGTH,+2);
               newcr->birthday_month = 3;
               newcr->birthday_day = 3;
               erase();
               CheckMovieInspiration(movieodds, GENRE_SPY, VIEW_INTELLIGENCE, VIEW_TAXES, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            // Jan. 24, 1984
            if(c=='c')
            {
               newcr->adjust_attribute(ATTRIBUTE_INTELLIGENCE,+2);
               newcr->birthday_month = 1;
               newcr->birthday_day = 24;
               erase();
               CheckMovieInspiration(movieodds, GENRE_SCIFI, VIEW_CEOSALARY, VIEW_CORPORATECULTURE, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            // Oct. 16, 1984
            if(c=='d')
            {
               newcr->adjust_attribute(ATTRIBUTE_HEART,+2);
               newcr->birthday_month = 10;
               newcr->birthday_day = 16;
               erase();
               CheckMovieInspiration(movieodds, GENRE_DRAMA, VIEW_CIVILRIGHTS, VIEW_MILITARY, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            // Sep. 4, 1984
            if(c=='e')
            {
               newcr->adjust_attribute(ATTRIBUTE_CHARISMA,+2);
               newcr->birthday_month = 9;
               newcr->birthday_day = 4;
               erase();
               CheckMovieInspiration(movieodds, GENRE_SPY, VIEW_CIVILRIGHTS, VIEW_ELECTIONS, ALIGN_STALINIST, INSPIRATION_BEGINNING, q, 1);
            }
            newcr->age = year - 1984;
            // Don't count this year in founder's age if starting before birthday
            if(month < newcr->birthday_month ||
               (month==newcr->birthday_month && day<newcr->birthday_day))
            {
               newcr->age--;
            }
            break;
         case 1:
            if(c=='a')
            {
               newcr->set_skill(SKILL_SECURITY,newcr->get_skill(SKILL_SECURITY)+(1));
               newcr->adjust_attribute(ATTRIBUTE_AGILITY,+1);
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_SPY, VIEW_LIBERALCRIMESQUAD, VIEW_INTELLIGENCE, ALIGN_STALINIST, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='b')
            {
               newcr->set_skill(SKILL_HANDTOHAND,newcr->get_skill(SKILL_HANDTOHAND)+(1));
               newcr->adjust_attribute(ATTRIBUTE_HEALTH,+1);
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_WESTERN, VIEW_GUNCONTROL, VIEW_WOMEN, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='c')
            {
               newcr->adjust_attribute(ATTRIBUTE_INTELLIGENCE,+1);
               newcr->set_skill(SKILL_WRITING,newcr->get_skill(SKILL_WRITING)+(1));
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_SCIFI, VIEW_NUCLEARPOWER, VIEW_FREESPEECH, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='d')
            {
               newcr->set_skill(SKILL_PERSUASION,newcr->get_skill(SKILL_PERSUASION)+(1));
               newcr->adjust_attribute(ATTRIBUTE_HEART,+1);
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_DRAMA, VIEW_WOMEN, VIEW_SEXUALFREEDOM, ALIGN_STALINIST, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='e')
            {
               newcr->set_skill(SKILL_PSYCHOLOGY,newcr->get_skill(SKILL_PSYCHOLOGY)+(1));
               newcr->adjust_attribute(ATTRIBUTE_CHARISMA,+1);
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_DRAMA, VIEW_PATRIOTISM, VIEW_FREESPEECH, ALIGN_STALINIST, INSPIRATION_BEGINNING, q, 1);
            }
            break;
         case 2:
            if(c=='a')
            {
               newcr->set_skill(SKILL_DISGUISE,newcr->get_skill(SKILL_DISGUISE)+(1));
               newcr->adjust_attribute(ATTRIBUTE_AGILITY,+1);
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_SPY, VIEW_RELIGION, VIEW_FREESPEECH, ALIGN_STALINIST, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='b')
            {
               newcr->set_skill(SKILL_PSYCHOLOGY,newcr->get_skill(SKILL_PSYCHOLOGY)+(1));
               newcr->adjust_attribute(ATTRIBUTE_AGILITY,+1);
               newcr->adjust_attribute(ATTRIBUTE_HEART,-1);
               newcr->adjust_attribute(ATTRIBUTE_STRENGTH,+1);
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_HORROR, VIEW_ANIMALRESEARCH, VIEW_GUNCONTROL, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='c')
            {
               newcr->adjust_attribute(ATTRIBUTE_INTELLIGENCE,+1);
               newcr->set_skill(SKILL_WRITING,newcr->get_skill(SKILL_WRITING)+(1));
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_SPY, VIEW_FREESPEECH, VIEW_INTELLIGENCE, ALIGN_STALINIST, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='d')
            {
               newcr->adjust_attribute(ATTRIBUTE_STRENGTH,+1);
               newcr->set_skill(SKILL_HANDTOHAND,newcr->get_skill(SKILL_HANDTOHAND)+(1));
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_NOIR, VIEW_PRISONS, VIEW_GUNCONTROL, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='e')
            {
               newcr->set_skill(SKILL_PERSUASION,newcr->get_skill(SKILL_PERSUASION)+(1));
               newcr->adjust_attribute(ATTRIBUTE_CHARISMA,+1);
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_SCIFI, VIEW_POLLUTION, VIEW_NUCLEARPOWER, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            break;
         case 3:
            if(c=='a')
            {
               newcr->set_skill(SKILL_STEALTH,newcr->get_skill(SKILL_STEALTH)+(1));
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_DRAMA, VIEW_FREESPEECH, VIEW_WOMEN, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='b')
            {
               newcr->set_skill(SKILL_HANDTOHAND,newcr->get_skill(SKILL_HANDTOHAND)+(1));
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_DRAMA, VIEW_WOMEN, VIEW_SEXUALFREEDOM, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='c')
            {
               newcr->set_skill(SKILL_LAW,newcr->get_skill(SKILL_LAW)+(1));
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_DRAMA, VIEW_WOMEN, VIEW_JUSTICES, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='d')
            {
               newcr->set_skill(SKILL_SEDUCTION,newcr->get_skill(SKILL_SEDUCTION)+(1));
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_ROMANCE, VIEW_WOMEN, VIEW_SEXUALFREEDOM, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='e')
            {
               newcr->set_skill(SKILL_WRITING,newcr->get_skill(SKILL_WRITING)+1);
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_DRAMA, VIEW_FREESPEECH, VIEW_WOMEN, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            break;
         case 4:
            if(c=='a')
            {
               newcr->set_skill(SKILL_SCIENCE,newcr->get_skill(SKILL_SCIENCE)+(2));
               newcr->adjust_attribute(ATTRIBUTE_INTELLIGENCE,+2);
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_SCIFI, VIEW_GENETICS, VIEW_SUPERHUMANS, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='b')
            {
               newcr->set_skill(SKILL_MUSIC,newcr->get_skill(SKILL_MUSIC)+(2));
               newcr->adjust_attribute(ATTRIBUTE_CHARISMA,+2);
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_DRAMA, VIEW_FREESPEECH, -1, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='c')
            {
               newcr->set_skill(SKILL_ART,newcr->get_skill(SKILL_ART)+(2));
               newcr->adjust_attribute(ATTRIBUTE_HEART,+2);
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_DRAMA, VIEW_FREESPEECH, VIEW_PATRIOTISM, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='d')
            {
               newcr->set_skill(SKILL_COMPUTERS,newcr->get_skill(SKILL_COMPUTERS)+(2));
               newcr->adjust_attribute(ATTRIBUTE_AGILITY,+2);
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_ACTION, VIEW_GUNCONTROL, -1, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='e')
            {
               newcr->adjust_attribute(ATTRIBUTE_STRENGTH,+2);
               newcr->set_skill(SKILL_SWORD,newcr->get_skill(SKILL_SWORD)+(2));
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_FANTASY, -1, -1, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            break;
         case 5:
            if(c=='a')
            {
               newcr->set_skill(SKILL_DRIVING,newcr->get_skill(SKILL_DRIVING)+(1));
               newcr->set_skill(SKILL_SECURITY,newcr->get_skill(SKILL_SECURITY)+(1));
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_NOIR, -1, -1, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='b')
            {
               newcr->set_skill(SKILL_SHOTGUN,newcr->get_skill(SKILL_SHOTGUN)+(1));
               newcr->set_skill(SKILL_RIFLE,newcr->get_skill(SKILL_RIFLE)+(1));
               erase();
               newcr->set_skill(SKILL_PSYCHOLOGY,newcr->get_skill(SKILL_PSYCHOLOGY)+(1));
               CheckMovieInspiration(movieodds / 2, GENRE_WAR, VIEW_MILITARY, VIEW_DRUGS, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='c')
            {
               newcr->set_skill(SKILL_TAILORING,newcr->get_skill(SKILL_TAILORING)+(2));
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_DRAMA, VIEW_FREESPEECH, VIEW_RELIGION, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='d')
            {
               newcr->set_skill(SKILL_RELIGION,newcr->get_skill(SKILL_RELIGION)+(1));
               newcr->set_skill(SKILL_PSYCHOLOGY,newcr->get_skill(SKILL_PSYCHOLOGY)+(1));
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_DRAMA, VIEW_RELIGION, VIEW_FREESPEECH, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='e')
            {
               newcr->set_skill(SKILL_TEACHING,newcr->get_skill(SKILL_TEACHING)+(2));
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_DRAMA, VIEW_FREESPEECH, -1, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            break;
         case 6:
            if(c=='a')
            {
               newcr->set_skill(SKILL_DRIVING,newcr->get_skill(SKILL_DRIVING)+(1));
               newcr->set_skill(SKILL_SECURITY,newcr->get_skill(SKILL_SECURITY)+(1));
               newcr->adjust_attribute(ATTRIBUTE_INTELLIGENCE,+1);
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_NOIR, VIEW_PRISONS, VIEW_POLICEBEHAVIOR, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='b')
            {
               newcr->set_skill(SKILL_SHOTGUN,newcr->get_skill(SKILL_SHOTGUN)+(2));
               newcr->adjust_attribute(ATTRIBUTE_AGILITY,+1);
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_NOIR, VIEW_GUNCONTROL, VIEW_WOMEN, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='c')
            {
               newcr->adjust_attribute(ATTRIBUTE_STRENGTH,+1);
               newcr->set_skill(SKILL_HANDTOHAND,newcr->get_skill(SKILL_HANDTOHAND)+(2));
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_NOIR, -1, VIEW_DRUGS, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='d')
            {
               newcr->set_skill(SKILL_SEDUCTION,newcr->get_skill(SKILL_SEDUCTION)+(1));
               newcr->set_skill(SKILL_RELIGION,newcr->get_skill(SKILL_RELIGION)+(1));
               newcr->adjust_attribute(ATTRIBUTE_HEART,+1);
               gaylawyer=true;
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_ROMANCE, VIEW_GAY, -1, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='e')
            {
               newcr->set_skill(SKILL_PERSUASION,newcr->get_skill(SKILL_PERSUASION)+(2));
               newcr->adjust_attribute(ATTRIBUTE_CHARISMA,+1);
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_DRAMA, -1, VIEW_PATRIOTISM, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            break;
         case 7:
            if(c=='a')
            {
               newcr->set_skill(SKILL_SECURITY,newcr->get_skill(SKILL_SECURITY)+(1));
               newcr->set_skill(SKILL_STEALTH,newcr->get_skill(SKILL_STEALTH)+(1));
               newcr->adjust_attribute(ATTRIBUTE_AGILITY,+1);
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_NOIR, VIEW_TAXES, VIEW_CEOSALARY, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='b')
            {
               newcr->adjust_attribute(ATTRIBUTE_STRENGTH,+1);
               newcr->set_skill(SKILL_HANDTOHAND,newcr->get_skill(SKILL_HANDTOHAND)+(2));
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_NOIR, -1, VIEW_DRUGS, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='c')
            {
               newcr->adjust_attribute(ATTRIBUTE_CHARISMA,+1);
               newcr->set_skill(SKILL_BUSINESS,newcr->get_skill(SKILL_BUSINESS)+(2));
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_DRAMA, VIEW_FOOD, VIEW_CORPORATECULTURE, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='d')
            {
               newcr->adjust_attribute(ATTRIBUTE_HEART,-1);
               newcr->adjust_attribute(ATTRIBUTE_CHARISMA,+2);
               newcr->set_skill(SKILL_SEDUCTION,newcr->get_skill(SKILL_SEDUCTION)+(2));
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_NOIR, VIEW_SEXUALFREEDOM, VIEW_CORPORATECULTURE, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='e')
            {
               newcr->adjust_attribute(ATTRIBUTE_INTELLIGENCE,+1);
               newcr->set_skill(SKILL_LAW,newcr->get_skill(SKILL_LAW)+(1));
               newcr->set_skill(SKILL_PERSUASION,newcr->get_skill(SKILL_PERSUASION)+(1));
               erase();
               CheckMovieInspiration(movieodds / 2, GENRE_DRAMA, VIEW_ELECTIONS, -1, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            break;
         case 8:
            if(c=='a')
            {
               startcar = new Vehicle(*vehicletype[getvehicletype("SPORTSCAR")]);
               // Add heat to the starting vehicle because it is stolen.
               // This is so that you can't immediately sell it at full price.
               startcar->add_heat(10);
               vehicle.push_back(startcar);
               newcr->pref_carid = startcar->id();
               erase();
               CheckMovieInspiration(movieodds, GENRE_NOIR, VIEW_POLICEBEHAVIOR, VIEW_CEOSALARY, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='b')
            {
               Weapon neww(*weapontype[getweapontype("WEAPON_AUTORIFLE_AK47")]);
               Clip newc(*cliptype[getcliptype("CLIP_ASSAULT")],9);
               newcr->give_weapon(neww,NULL);
               newcr->take_clips(newc,9);
               erase();
               CheckMovieInspiration(movieodds, GENRE_ACTION, VIEW_GUNCONTROL, -1, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='c')
            {
               ledger.force_funds(1000);
               erase();
               CheckMovieInspiration(movieodds, GENRE_NOIR, VIEW_TAXES, VIEW_CEOSALARY, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='d')
            {
               makelawyer=true;
               erase();
               CheckMovieInspiration(movieodds, GENRE_ROMANCE, VIEW_SEXUALFREEDOM, VIEW_JUSTICES, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='e')
            {
               hasmaps=true;
               erase();
               CheckMovieInspiration(movieodds, GENRE_SPY, VIEW_LIBERALCRIMESQUAD, VIEW_JUSTICES, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            break;
         case 9:
            if(c=='a')
            {
               newcr->adjust_attribute(ATTRIBUTE_INTELLIGENCE,+2);
               newcr->adjust_attribute(ATTRIBUTE_AGILITY,+2);
               newcr->set_skill(SKILL_SECURITY,newcr->get_skill(SKILL_SECURITY)+(2));
               newcr->set_skill(SKILL_STEALTH,newcr->get_skill(SKILL_STEALTH)+(2));
               newcr->type = CREATURE_THIEF;
               newcr->type_idname = "CREATURE_THIEF";
               base = SITE_RESIDENTIAL_APARTMENT_UPSCALE;
               ledger.force_funds(ledger.get_funds()+500);
               
               Armor newa(*armortype[getarmortype("ARMOR_BLACKCLOTHES")]);
               newcr->give_armor(newa,NULL);
               erase();
               CheckMovieInspiration((movieodds * 4) / 2, GENRE_SPY, VIEW_CEOSALARY, VIEW_CORPORATECULTURE, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='b')
            {
               newcr->set_skill(SKILL_RIFLE,newcr->get_skill(SKILL_RIFLE)+(2));
               newcr->set_skill(SKILL_PISTOL,newcr->get_skill(SKILL_PISTOL)+(2));
               newcr->set_skill(SKILL_STREETSENSE,newcr->get_skill(SKILL_STREETSENSE)+(2));
               newcr->adjust_attribute(ATTRIBUTE_AGILITY,+2);
               newcr->adjust_attribute(ATTRIBUTE_HEALTH,+2);
               newcr->adjust_attribute(ATTRIBUTE_STRENGTH,+2);
               newcr->type = CREATURE_GANGMEMBER;
               newcr->type_idname = "CREATURE_GANGMEMBER";
               base = SITE_BUSINESS_CRACKHOUSE;
               recruits = RECRUITS_GANG;
               erase();
               CheckMovieInspiration((movieodds * 4) / 2, GENRE_NOIR, VIEW_GUNCONTROL, VIEW_PRISONS, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='c')
            {
               newcr->adjust_attribute(ATTRIBUTE_INTELLIGENCE,+4);
               newcr->set_skill(SKILL_SCIENCE,newcr->get_skill(SKILL_SCIENCE)+(2));
               newcr->set_skill(SKILL_COMPUTERS,newcr->get_skill(SKILL_COMPUTERS)+(2));
               newcr->set_skill(SKILL_WRITING,newcr->get_skill(SKILL_WRITING)+(2));
               newcr->set_skill(SKILL_TEACHING,newcr->get_skill(SKILL_TEACHING)+(2));
               newcr->set_skill(SKILL_BUSINESS,newcr->get_skill(SKILL_BUSINESS)+(1));
               newcr->set_skill(SKILL_LAW,newcr->get_skill(SKILL_LAW)+(1));
               newcr->type = CREATURE_COLLEGESTUDENT;
               newcr->type_idname = "CREATURE_COLLEGESTUDENT";
               base = SITE_RESIDENTIAL_APARTMENT;
               ledger.force_funds(ledger.get_funds()+200);
               erase();
               CheckMovieInspiration((movieodds * 4) / 2, GENRE_SPACEOPERA, VIEW_GENETICS, VIEW_PATRIOTISM, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='d')
            {
               newcr->adjust_attribute(ATTRIBUTE_INTELLIGENCE,+1);
               newcr->adjust_attribute(ATTRIBUTE_AGILITY,+1);
               newcr->adjust_attribute(ATTRIBUTE_HEALTH,+2);
               newcr->set_skill(SKILL_FIRSTAID,newcr->get_skill(SKILL_FIRSTAID)+(2));
               newcr->set_skill(SKILL_STREETSENSE,newcr->get_skill(SKILL_STREETSENSE)+(2));
               newcr->type = CREATURE_HSDROPOUT;
               newcr->type_idname = "CREATURE_HSDROPOUT";
               base = SITE_RESIDENTIAL_SHELTER;
               
               newcr->adjust_attribute(ATTRIBUTE_HEART,+1);
               newcr->adjust_attribute(ATTRIBUTE_INTELLIGENCE,+1);
               newcr->adjust_attribute(ATTRIBUTE_AGILITY,+1);
               newcr->adjust_attribute(ATTRIBUTE_STRENGTH,+1);
               newcr->adjust_attribute(ATTRIBUTE_HEALTH,+1);
               newcr->adjust_attribute(ATTRIBUTE_CHARISMA,+1);
               erase();
               CheckMovieInspiration((movieodds * 4) / 2, GENRE_NOIR, VIEW_SEXUALFREEDOM, VIEW_PATRIOTISM, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            if(c=='e')
            {
               newcr->adjust_attribute(ATTRIBUTE_CHARISMA,+2);
               newcr->adjust_attribute(ATTRIBUTE_INTELLIGENCE,+2);
               newcr->set_skill(SKILL_LAW,newcr->get_skill(SKILL_LAW)+(1));
               newcr->set_skill(SKILL_WRITING,newcr->get_skill(SKILL_WRITING)+(1));
               newcr->set_skill(SKILL_PERSUASION,newcr->get_skill(SKILL_PERSUASION)+(2));
               newcr->type = CREATURE_POLITICALACTIVIST;
               newcr->type_idname = "CREATURE_POLITICALACTIVIST";
               base = SITE_RESIDENTIAL_TENEMENT;
               ledger.force_funds(ledger.get_funds()+50);
               newcr->juice+=50;
               erase();
               CheckMovieInspiration((movieodds * 4) / 2, GENRE_WAR, VIEW_FREESPEECH, VIEW_ELECTIONS, ALIGN_ARCHCONSERVATIVE, INSPIRATION_BEGINNING, q, 1);
            }
            break;
      }
   }
   
   erase();
   set_color(COLOR_WHITE,COLOR_BLACK,1);
   move(2,2);
   addstr("A NEW CONSERVATIVE ERA", gamelog);
   gamelog.newline();
   
   set_color(COLOR_WHITE,COLOR_BLACK,0);
   move(4,2);
   addstr("The Year is ", gamelog);
   addstr(year, gamelog);
   addstr(".", gamelog);
   move(6,2);
   gamelog.newline();
   addstr("Conservative President ", gamelog);
   char president[80];
   generate_name(president,GENDER_WHITEMALEPATRIARCH);
   addstr(president, gamelog);
   addstr(" ends his second term with approval", gamelog);
   move(7,2);
   gamelog.newline();
   addstr("ratings in the high 70s, and is succeeded by hardcore Arch-Conservative", gamelog);
   move(8,2);
   gamelog.newline();
   addstr(execname[EXEC_PRESIDENT], gamelog);
   addstr(".", gamelog);
   gamelog.nextMessage();
   
   move(10,2);
   addstr("With Conservatives sweeping into power in the House of Representatives", gamelog);
   move(11,2);
   gamelog.newline();
   addstr("and Senate, and a Conservative majority in the Supreme Court of the", gamelog);
   move(12,2);
   gamelog.newline();
   addstr("United States, commentators are hailing it as the beginning of a new", gamelog);
   move(13,2);
   gamelog.newline();
   addstr("Conservative era.", gamelog);
   gamelog.nextMessage();
   
   move(15,2);
   set_color(COLOR_RED,COLOR_BLACK,1);
   addstr("President ", gamelog);
   addstr(execname[EXEC_PRESIDENT], gamelog);
   addstr(" has asked the new Congress to move quickly", gamelog);
   move(16,2);
   gamelog.newline();
   addstr("to rubber stamp his radical Arch-Conservative agenda. ", gamelog);
   set_color(COLOR_WHITE,COLOR_BLACK,0);
   addstr("The left seems", gamelog);
   gamelog.newline();
   move(17,2);
   addstr("powerless to stop this imminent trampling of Liberal Sanity and Justice.", gamelog);
   gamelog.nextMessage();
   
   move(19,2);
   addstr("In this dark time, the Liberal Crime Squad is born...", gamelog);
   gamelog.nextMessage();
   
   getkey();
   
   erase();
   set_color(COLOR_WHITE,COLOR_BLACK,1);
   move(0,0);
   addstr("What is your name to the People?");
   set_color(COLOR_WHITE,COLOR_BLACK,0);
   move(1,0);
   addstr("Press enter to be known by your real name instead.");
   
   enter_name(2,0,newcr->name,CREATURE_NAMELEN,newcr->propername);
   
   pool.push_back(newcr);
   
   make_world(hasmaps);
   
   if (endgamestate && (law[LAW_BIODIVERSITY] == -2)) //Nightmare mode and We Didn't Start the Fire
   {
      for (int l = 0; l < location.size(); l++)
      {
         if (location[l]->type == SITE_INDUSTRY_WAREHOUSE)
            location[l]->renting = RENTING_CCS;
      }
   }
    
    if (civilwarcherry > 0)
        initialize_revolutionary_armies("Revolutionary_Armies.txt");
   
   squadst *newsq=new squadst;
   newsq->id=0;cursquadid++;
   newsq->squad[0]=newcr;
   newcr->squadid=0;
   strcpy(newsq->name,"The Liberal Crime Squad");
   for(int l=0;l<len(location);l++)
   {
      if(location[l]->type==base)
      {
         newcr->base=l;
         newcr->location=l;
         if(startcar) startcar->set_location(l);
         switch(base)
         {
            case SITE_RESIDENTIAL_APARTMENT_UPSCALE:location[l]->renting=500;break;
            case SITE_RESIDENTIAL_APARTMENT:location[l]->renting=200;break;
            case SITE_RESIDENTIAL_TENEMENT:location[l]->renting=100;break;
            case SITE_BUSINESS_CRACKHOUSE:
               location[l]->renting=RENTING_PERMANENT;
               location[l]->compound_stores+=100;
               break;
         }
         location[l]->newrental=1;
         
         switch(recruits)
         {
            case RECRUITS_GANG:
               for(int i=0;i<4;i++)
               {
                  Creature* recruit = new Creature;
                  makecreature(*recruit,CREATURE_GANGMEMBER);
                  if(recruit->get_weapon().get_itemtypename() == "WEAPON_AUTORIFLE_AK47" ||
                     recruit->get_weapon().get_itemtypename() == "WEAPON_SMG_MP5" ||
                     !recruit->is_armed())
                  {
                     Weapon w(*weapontype[getweapontype("WEAPON_SEMIPISTOL_9MM")]);
                     recruit->give_weapon(w,NULL);
                     Clip c(*cliptype[getcliptype("CLIP_9")],4);
                     recruit->take_clips(c,4);
                     recruit->reload(false);
                  }
                  
                  recruit->align=ALIGN_LIBERAL;
                  recruit->set_attribute(ATTRIBUTE_HEART,
                                         recruit->get_attribute(ATTRIBUTE_HEART,false)+
                                         recruit->get_attribute(ATTRIBUTE_WISDOM,false)/2);
                  recruit->set_attribute(ATTRIBUTE_WISDOM,
                                         recruit->get_attribute(ATTRIBUTE_WISDOM,false)/2);
                  
                  recruit->namecreature();
                  strcpy(recruit->name,recruit->propername);
                  
                  recruit->location=l;
                  recruit->base=l;
                  
                  recruit->hireid=newcr->id;
                  
                  newsq->squad[i+1]=recruit;
                  recruit->squadid=newsq->id;
                  pool.push_back(recruit);
               }
               break;
         }
         
#ifdef GIVEBLOODYARMOR
         Armor *newa= new Armor(*armortype[getarmortype("ARMOR_CLOTHES")]);
         newa->set_bloody(true);
         location[l]->loot.push_back(newi);
#endif
         
#ifdef HIGHFUNDS
         ledger.force_funds(100000);
#endif
         
         break;
      }
   }
   //newcr->juice=0;
   squad.push_back(newsq);
   activesquad=newsq;
   
   if(makelawyer)
   {
      Creature* lawyer=new Creature;
      makecreature(*lawyer,CREATURE_LAWYER);
      // Make sure lawyer is of the appropriate gender for dating the main character;
      // opposite sex by default, same sex if the option was chosen that mentions
      // homosexuality
      if(gaylawyer)
      {
         lawyer->gender_conservative=lawyer->gender_liberal=newcr->gender_conservative;
         
         // neutral founder gets neutral partner
      }
      else
      {
         if(newcr->gender_conservative==GENDER_MALE)
            lawyer->gender_liberal=lawyer->gender_conservative=GENDER_FEMALE;
         
         if(newcr->gender_conservative==GENDER_FEMALE)
            lawyer->gender_liberal=lawyer->gender_conservative=GENDER_MALE;
         
         // neutral founder gets random partner
      }
      
      // Ensure the lawyer has good heart/wisdom stats
      if(lawyer->get_attribute(ATTRIBUTE_HEART,false)<newcr->get_attribute(ATTRIBUTE_HEART,false)-2)
         lawyer->adjust_attribute(ATTRIBUTE_HEART,-2);
      
      lawyer->set_attribute(ATTRIBUTE_WISDOM,1);
      
      lawyer->namecreature();
      lawyer->flag|=CREATUREFLAG_SLEEPER;
      lawyer->flag|=CREATUREFLAG_LOVESLAVE;
      lawyer->align=ALIGN_LIBERAL;
      lawyer->infiltration=0.3f;
      lawyer->age=28;
      
      location[lawyer->worklocation]->mapped=1;
      lawyer->hireid=newcr->id;
      pool.push_back(lawyer);
      lawyer->location=lawyer->base=lawyer->worklocation;
   }
   
   uniqueCreatures.initialize();
   terra_vitae_juice=0;
}


void initialize_lobbies(const char *filename)
{
   char FilePath[1000];
   char line[10000];
   char CurrentName[200];
   FILE *lobbyfile = 0;
   int i = 0, j = 0, k = 0;
   int lobbystarted = 0, currentid = -1, hascreatures = 0, haslocations = 0, haslaws = 0, hasmaxliberal = 0, hasspectrum = 0, hasmaxcons = 0;
   int nightmarelobbies = 0, alignsteps = 0, conssteps = 0, linelength = 0;
   Lobby *NewLobby = 0;
    
   sprintf(FilePath, "%s%s", artdir, filename);
   lobbyfile = fopen(FilePath, "r");
   
   if (lobbyfile == 0) //Lobby file doesn't exist - possible if player has moved or renamed it
      return;
   
   while (fgets(line , 9000, lobbyfile))
   {
      linelength = strlen(line);
      
      for (i = 0; i < 200; i++)
         CurrentName[i] = 0;
      
      for (i = 0, j = 0, lobbystarted = 0; i < linelength; i++)
      {
         if ((line[i] != ' ') && (line[i] != '\t'))
         {
            CurrentName[j] = line[i];
            j++;
         }
         else
         {
            CurrentName[j] = 0;
            j = 0;
            
            if (lobbystarted == 0)
            {
               NewLobby = new Lobby;
               strcpy(NewLobby->LobbyName, CurrentName);
               lobbystarted = 1;
               hascreatures = 0;
               haslocations = 0;
               haslaws = 0;
               hasmaxliberal = 0;
               hasmaxcons = 0;
               hasspectrum = 0;
                
                //Removing underscores from lobby names
                for (k = 0; k < CREATURE_NAMELEN; k++)
                {
                    if (NewLobby->LobbyName[k] == '_')
                        NewLobby->LobbyName[k] = ' ';
                }
               
                //Housekeeping
               for (k = 0; k < CREATURENUM; k++)
                  NewLobby->LobbyCreatures[k] = 0;
               for (k = 0; k < SITENUM; k++)
                  NewLobby->LobbyLocations[k] = 0;
               for (k = 0; k < LAWNUM; k++)
                  NewLobby->LobbyLaws[k] = 0;
            }
            else
            {
               if (strcmp(CurrentName, "L+") == 0)
               {
                  if (hasmaxliberal == 0)
                  {
                     NewLobby->alignment_max_liberal = ALIGN_ELITELIBERAL;
                     hasmaxliberal = 1;
                  }
                  else if ((hasmaxcons == 0) && (NewLobby->alignment_max_liberal == ALIGN_ELITELIBERAL))
                  {
                     NewLobby->alignment_max_conservative = ALIGN_ELITELIBERAL;
                     hasmaxcons = 1;
                  }
                  else
                  {
                     NewLobby->spectrum = SPECTRUM_MODERATE;
                     hasspectrum = 1;
                  }
               }
               else if (strcmp(CurrentName, "L") == 0)
               {
                  if (hasmaxliberal == 0)
                  {
                     NewLobby->alignment_max_liberal = ALIGN_LIBERAL;
                     hasmaxliberal = 1;
                     NewLobby->spectrum = SPECTRUM_MODERATE;
                     hasspectrum = 1;
                  }
                  else if ((hasmaxcons == 0) && (NewLobby->alignment_max_liberal >= ALIGN_LIBERAL))
                  {
                     NewLobby->alignment_max_conservative = ALIGN_LIBERAL;
                     hasmaxcons = 1;
                     NewLobby->spectrum = SPECTRUM_MODERATE;
                     hasspectrum = 1;
                  }
                  else
                  {
                     NewLobby->spectrum = SPECTRUM_MODERATE;
                     hasspectrum = 1;
                  }
               }
               else if (strcmp(CurrentName, "m") == 0)
               {
                  if (hasmaxliberal == 0)
                  {
                     NewLobby->alignment_max_liberal = ALIGN_MODERATE;
                     hasmaxliberal = 1;
                     NewLobby->spectrum = SPECTRUM_MODERATE;
                     hasspectrum = 1;
                  }
                  else if ((hasmaxcons == 0) && (NewLobby->alignment_max_liberal >= ALIGN_MODERATE))
                  {
                     NewLobby->alignment_max_conservative = ALIGN_MODERATE;
                     hasmaxcons = 1;
                     NewLobby->spectrum = SPECTRUM_MODERATE;
                     hasspectrum = 1;
                  }
                  else
                  {
                     NewLobby->spectrum = SPECTRUM_MODERATE;
                     hasspectrum = 1;
                  }
               }
               else if (strcmp(CurrentName, "C") == 0)
               {
                  if (hasmaxliberal == 0)
                  {
                     NewLobby->alignment_max_liberal = ALIGN_CONSERVATIVE;
                     hasmaxliberal = 1;
                     NewLobby->spectrum = SPECTRUM_MODERATE;
                     hasspectrum = 1;
                  }
                  else if ((hasmaxcons == 0) && (NewLobby->alignment_max_liberal >= ALIGN_CONSERVATIVE))
                  {
                     NewLobby->alignment_max_conservative = ALIGN_CONSERVATIVE;
                     hasmaxcons = 1;
                     NewLobby->spectrum = SPECTRUM_MODERATE;
                     hasspectrum = 1;
                  }
                  else
                  {
                     NewLobby->spectrum = SPECTRUM_MODERATE;
                     hasspectrum = 1;
                  }
               }
               else if (strcmp(CurrentName, "C+") == 0)
               {
                  if (hasmaxliberal == 0)
                  {
                     NewLobby->alignment_max_liberal = ALIGN_ARCHCONSERVATIVE;
                     hasmaxliberal = 1;
                  }
                  else if (hasmaxcons == 0)
                  {
                     NewLobby->alignment_max_conservative = ALIGN_ARCHCONSERVATIVE;
                     hasmaxcons = 1;
                  }
                  else
                  {
                     NewLobby->spectrum = SPECTRUM_MODERATE;
                     hasspectrum = 1;
                  }
               }
               else if (strcmp(CurrentName, "S") == 0)
               {
                  if (hasmaxliberal == 0)
                  {
                     NewLobby->alignment_max_liberal = ALIGN_STALINIST;
                     hasmaxliberal = 1;
                     NewLobby->spectrum = SPECTRUM_STALINIST;
                     hasspectrum = 1;
                  }
                  else if ((hasmaxcons == 0) && (NewLobby->alignment_max_liberal != ALIGN_ARCHCONSERVATIVE))
                  {
                     NewLobby->alignment_max_conservative = ALIGN_STALINIST;
                     hasmaxcons = 1;
                     NewLobby->spectrum = SPECTRUM_STALINIST;
                     hasspectrum = 1;
                  }
                  else
                  {
                     NewLobby->spectrum = SPECTRUM_STALINIST;
                     hasspectrum = 1;
                  }
               }
               else if (strstr(CurrentName, "CREATURE"))
               {
                  currentid = creaturetype_string_to_enum(CurrentName);
                  if (currentid < 0)
                  {
                     addstr("Bug alert! initialize_lobbies: bad creature type ");
                     addstr(CurrentName);
                     addstr(" for lobby ");
                     addstr(NewLobby->LobbyName);
                     getch();
                  }
                  else
                  {
                     NewLobby->LobbyCreatures[currentid] = 1;
                     hascreatures = 1;
                  }
               }
               else if (strstr(CurrentName, "SITE") || strstr(CurrentName, "Site") || strstr(CurrentName, "Location"))
               {
                  currentid = -1;
                  
                  if (strstr(CurrentName, "RESIDENTIAL_SHELTER") || strstr(CurrentName, "Homeless") || strstr(CurrentName, "Homeless"))
                     currentid = SITE_RESIDENTIAL_SHELTER;
                  else if (strstr(CurrentName, "RESIDENTIAL_TENEMENT") || strstr(CurrentName, "Projects"))
                     currentid = SITE_RESIDENTIAL_TENEMENT;
                  else if (strstr(CurrentName, "RESIDENTIAL_APARTMENT") || strstr(CurrentName, "University") || (strstr(CurrentName, "Apartment") && !strstr(CurrentName, "Upscale")))
                     currentid = SITE_RESIDENTIAL_APARTMENT;
                  else if (strstr(CurrentName, "RESIDENTIAL_APARTMENT_UPSCALE") || strstr(CurrentName, "Upscale"))
                     currentid = SITE_RESIDENTIAL_APARTMENT_UPSCALE;
                  else if (strstr(CurrentName, "RESIDENTIAL_BOMBSHELTER") || strstr(CurrentName, "Fallout"))
                     currentid = SITE_RESIDENTIAL_BOMBSHELTER;
                  else if (strstr(CurrentName, "LABORATORY_COSMETICS") || strstr(CurrentName, "Cosmetics"))
                     currentid = SITE_LABORATORY_COSMETICS;
                  else if (strstr(CurrentName, "LABORATORY_GENETIC") || strstr(CurrentName, "Genetics"))
                     currentid = SITE_LABORATORY_GENETIC;
                  else if (strstr(CurrentName, "GOVERNMENT_POLICESTATION") || strstr(CurrentName, "Police"))
                     currentid = SITE_GOVERNMENT_POLICESTATION;
                  else if (strstr(CurrentName, "GOVERNMENT_COURTHOUSE") || strstr(CurrentName, "Courthouse"))
                     currentid = SITE_GOVERNMENT_COURTHOUSE;
                  else if (strstr(CurrentName, "GOVERNMENT_PRISON") || strstr(CurrentName, "Prison"))
                     currentid = SITE_GOVERNMENT_PRISON;
                  else if (strstr(CurrentName, "GOVERNMENT_INTELLIGENCEHQ") || strstr(CurrentName, "Intelligence"))
                     currentid = SITE_GOVERNMENT_INTELLIGENCEHQ;
                  else if (strstr(CurrentName, "GOVERNMENT_FIRESTATION") || strstr(CurrentName, "Fire"))
                     currentid = SITE_GOVERNMENT_FIRESTATION;
                  else if (strstr(CurrentName, "INDUSTRY_SWEATSHOP") || strstr(CurrentName, "Sweatshop"))
                     currentid = SITE_INDUSTRY_SWEATSHOP;
                  else if (strstr(CurrentName, "INDUSTRY_POLLUTER") || strstr(CurrentName, "Factory"))
                     currentid = SITE_INDUSTRY_POLLUTER;
                  else if (strstr(CurrentName, "INDUSTRY_NUCLEAR") || strstr(CurrentName, "Nuclear"))
                     currentid = SITE_INDUSTRY_NUCLEAR;
                  else if (strstr(CurrentName, "INDUSTRY_WAREHOUSE") || strstr(CurrentName, "Warehouse"))
                     currentid = SITE_INDUSTRY_WAREHOUSE;
                  else if (strstr(CurrentName, "CORPORATE_HEADQUARTERS") || strstr(CurrentName, "Corporate"))
                     currentid = SITE_CORPORATE_HEADQUARTERS;
                  else if (strstr(CurrentName, "CORPORATE_HOUSE") || strstr(CurrentName, "CEO"))
                     currentid = SITE_CORPORATE_HOUSE;
                  else if (strstr(CurrentName, "MEDIA_AMRADIO") || strstr(CurrentName, "AM Radio"))
                     currentid = SITE_MEDIA_AMRADIO;
                  else if (strstr(CurrentName, "MEDIA_CABLENEWS") || strstr(CurrentName, "Cable") || strstr(CurrentName, "News"))
                     currentid = SITE_MEDIA_CABLENEWS;
                  else if (strstr(CurrentName, "BUSINESS_CRACKHOUSE") || strstr(CurrentName, "Crack"))
                     currentid = SITE_BUSINESS_CRACKHOUSE;
                  else if (strstr(CurrentName, "BUSINESS_JUICEBAR") || strstr(CurrentName, "Juice"))
                     currentid = SITE_BUSINESS_JUICEBAR;
                  else if (strstr(CurrentName, "BUSINESS_CIGARBAR") || strstr(CurrentName, "Gentlemen"))
                     currentid = SITE_BUSINESS_CIGARBAR;
                  else if (strstr(CurrentName, "BUSINESS_LATTESTAND") || strstr(CurrentName, "Latte"))
                     currentid = SITE_BUSINESS_LATTESTAND;
                  else if (strstr(CurrentName, "BUSINESS_VEGANCOOP") || strstr(CurrentName, "Vegan") || strstr(CurrentName, "Coop") || strstr(CurrentName, "Co-op"))
                     currentid = SITE_BUSINESS_VEGANCOOP;
                  else if (strstr(CurrentName, "BUSINESS_INTERNETCAFE") || strstr(CurrentName, "Internet"))
                     currentid = SITE_BUSINESS_INTERNETCAFE;
                  else if (strstr(CurrentName, "BUSINESS_BARANDGRILL") || strstr(CurrentName, "Desert"))
                     currentid = SITE_BUSINESS_BARANDGRILL;
                  else if (strstr(CurrentName, "OUTDOOR_PUBLICPARK") || strstr(CurrentName, "Park"))
                     currentid = SITE_OUTDOOR_PUBLICPARK;
                  else if (strstr(CurrentName, "OUTDOOR_BUNKER") || strstr(CurrentName, "Bunker"))
                     currentid = SITE_OUTDOOR_BUNKER;
                  else if (strstr(CurrentName, "GOVERNMENT_ARMYBASE") || strstr(CurrentName, "Army") || strstr(CurrentName, "Military"))
                     currentid = SITE_GOVERNMENT_ARMYBASE;
                  else if (strstr(CurrentName, "BUSINESS_BANK") || strstr(CurrentName, "Bank"))
                     currentid = SITE_BUSINESS_BANK;
                  else if (strstr(CurrentName, "GOVERNMENT_LIBERAL_PARTY_HQ") || strstr(CurrentName, "Liberal"))
                     currentid = SITE_GOVERNMENT_LIBERAL_PARTY_HQ;
                  else if (strstr(CurrentName, "GOVERNMENT_WHITE_HOUSE") || strstr(CurrentName, "White"))
                     currentid = SITE_GOVERNMENT_WHITE_HOUSE;
                  else if (strstr(CurrentName, "LABORATORY_SUPERHERO") || strstr(CurrentName, "Super"))
                     currentid = SITE_LABORATORY_SUPERHERO;
                  else if (strstr(CurrentName, "RESIDENTIAL_RESERVATION") || strstr(CurrentName, "Reservation") || strstr(CurrentName, "Native") || strstr(CurrentName, "Amerindian") || strstr(CurrentName, "Indian"))
                     currentid = SITE_RESIDENTIAL_RESERVATION;
                  else if (strstr(CurrentName, "RESIDENTIAL_MAFIA") || strstr(CurrentName, "Mafia"))
                     currentid = SITE_RESIDENTIAL_MAFIA;
                  else if (strstr(CurrentName, "RESIDENTIAL_TERRAVITAE") || strstr(CurrentName, "Vivian") || strstr(CurrentName, "Pines") || (strstr(CurrentName, "Terra") && strstr(CurrentName, "House")))
                     currentid = SITE_RESIDENTIAL_TERRAVITAE;
                  else if (strstr(CurrentName, "BUSINESS_CHURCH") || strstr(CurrentName, "Church"))
                     currentid = SITE_BUSINESS_CHURCH;
                  else if (strstr(CurrentName, "BUSINESS_TERRAVITAE") || strstr(CurrentName, "Office"))
                     currentid = SITE_BUSINESS_TERRAVITAE;
                  else if (strstr(CurrentName, "OUTDOOR_PLAZA") || strstr(CurrentName, "Plaza"))
                     currentid = SITE_OUTDOOR_PLAZA;
                  else if (strstr(CurrentName, "OUTDOOR_WILDERNESS") || strstr(CurrentName, "Wilderness"))
                     currentid = SITE_OUTDOOR_WILDERNESS;
                  else if (strstr(CurrentName, "EVIL_SUPERVILLAIN") || strstr(CurrentName, "Supervillain"))
                     currentid = SITE_EVIL_SUPERVILLAIN;
                  else if (strstr(CurrentName, "MEDIA_MOVIES") || strstr(CurrentName, "Movies"))
                     currentid = SITE_MEDIA_MOVIES;
                   else
                     currentid = -1;
                  
                  if (currentid < 0)
                  {
                     addstr("Bug alert! initialize_lobbies: bad location type ");
                     addstr(CurrentName);
                     addstr(" for lobby ");
                     addstr(NewLobby->LobbyName);
                     getch();
                  }
                  else
                  {
                     NewLobby->LobbyLocations[currentid] = 1;
                     haslocations = 1;
                  }
                  
               }
               else if (strcmp(CurrentName, "End") == 0)
                  break;
               else //Law
               {
                  if (haslaws == 0)
                     haslaws = -1;
                  
                  if (strstr(CurrentName, "SEXUALFREEDOM") || strstr(CurrentName, "Sex"))
                     NewLobby->LobbyLaws[LAW_SEXUALFREEDOM] = 1;
                  else if (strstr(CurrentName, "ANIMALRESEARCH") || strstr(CurrentName, "Animal"))
                     NewLobby->LobbyLaws[LAW_ANIMALRESEARCH] = 1;
                  else if (strstr(CurrentName, "POLICEBEHAVIOR") || strstr(CurrentName, "Police"))
                     NewLobby->LobbyLaws[LAW_POLICEBEHAVIOR] = 1;
                  else if (strstr(CurrentName, "PRIVACY") || strstr(CurrentName, "Privacy"))
                     NewLobby->LobbyLaws[LAW_PRIVACY] = 1;
                  else if (strstr(CurrentName, "DEATHPENALTY") || strstr(CurrentName, "Death"))
                     NewLobby->LobbyLaws[LAW_DEATHPENALTY] = 1;
                  else if (strstr(CurrentName, "NUCLEARPOWER") || strstr(CurrentName, "Nuclear"))
                     NewLobby->LobbyLaws[LAW_NUCLEARPOWER] = 1;
                  else if (strstr(CurrentName, "POLLUTION") || strstr(CurrentName, "Pollution"))
                     NewLobby->LobbyLaws[LAW_POLLUTION] = 1;
                  else if (strstr(CurrentName, "LABOR") || strstr(CurrentName, "Labor"))
                     NewLobby->LobbyLaws[LAW_LABOR] = 1;
                  else if (strstr(CurrentName, "GAY") || strstr(CurrentName, "LGBT") || strstr(CurrentName, "Gay"))
                     NewLobby->LobbyLaws[LAW_GAY] = 1;
                  else if (strstr(CurrentName, "CORPORATE") || strstr(CurrentName, "Corporate"))
                     NewLobby->LobbyLaws[LAW_CORPORATE] = 1;
                  else if (strstr(CurrentName, "FREESPEECH") || strstr(CurrentName, "Speech"))
                     NewLobby->LobbyLaws[LAW_FREESPEECH] = 1;
                  else if (strstr(CurrentName, "FLAGBURNING") || strstr(CurrentName, "Flag"))
                     NewLobby->LobbyLaws[LAW_FLAGBURNING] = 1;
                  else if (strstr(CurrentName, "GUNCONTROL") || strstr(CurrentName, "Gun"))
                     NewLobby->LobbyLaws[LAW_GUNCONTROL] = 1;
                  else if (strstr(CurrentName, "TAX") || strstr(CurrentName, "Tax"))
                     NewLobby->LobbyLaws[LAW_TAX] = 1;
                  else if (strstr(CurrentName, "WOMEN") || strstr(CurrentName, "Women"))
                     NewLobby->LobbyLaws[LAW_WOMEN] = 1;
                  else if (strstr(CurrentName, "CIVILRIGHTS") || strstr(CurrentName, "Civil"))
                     NewLobby->LobbyLaws[LAW_CIVILRIGHTS] = 1;
                  else if (strstr(CurrentName, "DRUGS") || strstr(CurrentName, "Drug"))
                     NewLobby->LobbyLaws[LAW_DRUGS] = 1;
                  else if (strstr(CurrentName, "IMMIGRATION") || strstr(CurrentName, "Immigration"))
                     NewLobby->LobbyLaws[LAW_IMMIGRATION] = 1;
                  else if (strstr(CurrentName, "ELECTIONS") || strstr(CurrentName, "Election"))
                     NewLobby->LobbyLaws[LAW_ELECTIONS] = 1;
                  else if (strstr(CurrentName, "MILITARY") || strstr(CurrentName, "Military"))
                     NewLobby->LobbyLaws[LAW_MILITARY] = 1;
                  else if (strstr(CurrentName, "UNITEDNATIONS") || strstr(CurrentName, "United") || strstr(CurrentName, "UN"))
                     NewLobby->LobbyLaws[LAW_UNITEDNATIONS] = 1;
                  else if (strstr(CurrentName, "PRISONS") || strstr(CurrentName, "Prison"))
                     NewLobby->LobbyLaws[LAW_PRISONS] = 1;
                  else if (strstr(CurrentName, "TORTURE") || strstr(CurrentName, "Human"))
                     NewLobby->LobbyLaws[LAW_TORTURE] = 1;
                  else if (strstr(CurrentName, "BIODIVERSITY") || strstr(CurrentName, "Biodiversity"))
                     NewLobby->LobbyLaws[LAW_BIODIVERSITY] = 1;
                  else if (strstr(CurrentName, "RELIGION") || strstr(CurrentName, "Religi"))
                     NewLobby->LobbyLaws[LAW_RELIGION] = 1;
                  else if (strstr(CurrentName, "AMERINDIANS") || strstr(CurrentName, "Amerindian") || strstr(CurrentName, "Native") || strstr(CurrentName, "Indian"))
                     NewLobby->LobbyLaws[LAW_AMERINDIANS] = 1;
                  else if (strstr(CurrentName, "SUPERHUMANS") || strstr(CurrentName, "Super"))
                     NewLobby->LobbyLaws[LAW_SUPERHUMANS] = 1;
                  else
                  {
                     addstr("Bug alert! initialize_lobbies: bad law (or other command) ");
                     addstr(CurrentName);
                     addstr(" for lobby ");
                     addstr(NewLobby->LobbyName);
                     getch();
                     if (haslaws == -1) //If we have no laws yet, we still don't
                        haslaws = 0;
                  }
                  
                  if (haslaws == -1) //If we didn't get a bug, now we have laws
                     haslaws = 1;
               }
            }
         }
      }
      
      if ((hascreatures || haslocations) && haslaws && hasmaxliberal && hasmaxcons && hasspectrum && lobbystarted)
      {
          lobbies.push_back(NewLobby);
      }
      else if (lobbystarted)
      {
         addstr("Bug alert! initialize_lobbies: lobby ");
         addstr(NewLobby->LobbyName);
         addstr(" is missing the following elements: ");
         if (hascreatures == 0)
            addstr("creatures, ");
         if (haslocations == 0)
            addstr("locations, ");
         if (haslaws == 0)
            addstr("laws, ");
         if (hasmaxliberal == 0)
            addstr("max liberal alignment, ");
         if (hasmaxcons == 0)
            addstr("max conservative alignment ");
         if (hasspectrum == 0)
            addstr("alignment spectrum ");
         getch();
      }
      //Else lobby was never started, i.e. not necessarily a bug
   }
   
   
   
   //Now that all lobbies are loaded, set their starting alignments and values
   
   //First, determine if we are playing in nightmare mode
   nightmarelobbies = 1;
   for (i = 0; i < LAWNUM; i++)
   {
      if (law[i] != ALIGN_ARCHCONSERVATIVE)
      {
         nightmarelobbies = 0;
         break;
      }
   }
   
   //Initialize the lobbies!
   for (i = 0; i < lobbies.size(); i++)
   {
      //If nightmare, then everything is max conservative
      if (nightmarelobbies)
      {
         lobbies[i]->alignment_current = lobbies[i]->alignment_max_conservative;
         lobbies[i]->influence = 0;
      }
      else
      {
         lobbies[i]->influence = 20 + LCSrandom(40);
         if (lobbies[i]->spectrum == SPECTRUM_MODERATE)
         {
            alignsteps = lobbies[i]->alignment_max_liberal - lobbies[i]->alignment_max_conservative;
            for (j = 0, conssteps = 0; j < alignsteps; j++)
               conssteps += (!LCSrandom(4));
            lobbies[i]->alignment_current = lobbies[i]->alignment_max_liberal - conssteps;
         }
         else //SPECTRUM_STALINIST
         {
            int localmax = -1, localmin = -1, localtarget = -1, localresult = -1;
            
            for (j = 0; j < 2; j++)
            {
               if (j == 0)
                  localtarget = lobbies[i]->alignment_max_liberal;
               else
                  localtarget = lobbies[i]->alignment_max_conservative;
               
               switch (localtarget)
               {
                  case ALIGN_ELITELIBERAL: localresult = 2; break;
                  case ALIGN_STALINIST: localresult = 1; break;
                  case ALIGN_ARCHCONSERVATIVE: localresult = 0; break;
                  default:
                     addstr("initialize_lobbies: lobby ");
                     addstr(lobbies[i]->LobbyName);
                     addstr(" is of L+ - S - C+ spectrum, but a max or min aligment not on this spectrum!");
                     getch();
                     exit(1);
               }
               
               if (j == 0)
                  localmax = localresult;
               else
                  localmin = localresult;
            }
            
            alignsteps = localmax - localmin;
            for (j = 0, conssteps = 0; j < alignsteps; j++)
               conssteps += (!LCSrandom(4));
            
            switch (localmax - conssteps)
            {
               case 2: lobbies[i]->alignment_current = ALIGN_ELITELIBERAL; break;
               case 1: lobbies[i]->alignment_current = ALIGN_STALINIST; break;
               case 0: lobbies[i]->alignment_current = ALIGN_ARCHCONSERVATIVE; break;
               default:
                  addstr("initialize_lobbies: lobby ");
                  addstr(lobbies[i]->LobbyName);
                  addstr(" is of L+ - S - C+ spectrum, but a max or min aligment not on this spectrum!");
                  exit(1);
            }
         }
      }
   }
}


void initialize_revolutionary_armies(const char *filename)
{
    char FilePath[1000];
    char line[10000];
    char CurrentName[200];
    char StoredName[200];
    FILE *armyfile = 0;
    RevolutionaryArmy *NewArmy = 0;
    ArmyLobbyUse *CurrentLobbyUse = 0;
    int errorcount = 0, a = 0, totalpercent = 0;
    
    
    sprintf(FilePath, "%s%s", artdir, filename);
    armyfile = fopen(FilePath, "r");
    
    
    
    
    if (armyfile == 0)
    {
        addstr("Civil War mode armies cannot be initialized. Army file ");
        addstr(filename);
        addstr(" not found!");
        exit(1);
    }
    

    //If we're still here, then there are softcoded armies
    while (fgets(line, 9000, armyfile))
    {
        if (line[0] == '#')
            continue;
        else if (strcmp(line, "") == 0)
            continue;
        else if (strstr(line, "NewArmy "))
        {
            int i = 0, l = 0;
            NewArmy = new RevolutionaryArmy;
            
            //Bookkeeping
            bzero(NewArmy, sizeof(RevolutionaryArmy));
            
            strcpy(NewArmy->Name, line + strlen("NewArmy XX "));
            if (NewArmy->Name[strlen(NewArmy->Name) - 1] == '\n')
                NewArmy->Name[strlen(NewArmy->Name) - 1] = '\0';
                        
            
            if (strstr(line, "C+"))
            {
                for (l = 0; l < LAWNUM; l++)
                    NewArmy->Laws[l] = ALIGN_ARCHCONSERVATIVE;
                NewArmy->lcs_alignment = -1;
                NewArmy->ccs_alignment = 1;
                NewArmy->tv_alignment = -1;
            }
            else if (strstr(line, "C="))
            {
                for (l = 0; l < LAWNUM; l++)
                    NewArmy->Laws[l] = ALIGN_CONSERVATIVE;
            }
            else if (strstr(line, "m="))
            {
                for (l = 0; l < LAWNUM; l++)
                    NewArmy->Laws[l] = ALIGN_MODERATE;
            }
            else if (strstr(line, "L="))
            {
                for (l = 0; l < LAWNUM; l++)
                    NewArmy->Laws[l] = ALIGN_LIBERAL;
            }
            else if (strstr(line, "L+"))
            {
                for (l = 0; l < LAWNUM; l++)
                    NewArmy->Laws[l] = ALIGN_ELITELIBERAL;
                NewArmy->lcs_alignment = 1;
                NewArmy->ccs_alignment = -1;
            }
            else if (strstr(line, "S+"))
            {
                for (l = 0; l < LAWNUM; l++)
                {
                    if (stalinview(l, true))
                        NewArmy->Laws[l] = ALIGN_ELITELIBERAL;
                    else
                        NewArmy->Laws[l] = ALIGN_ARCHCONSERVATIVE;
                }
                NewArmy->lcs_alignment = -1;
                NewArmy->ccs_alignment = -1;
                NewArmy->tv_alignment = -1;
            }
            else if (strstr(line, "S="))
            {
                for (l = 0; l < LAWNUM; l++)
                {
                    if (stalinview(l, true))
                        NewArmy->Laws[l] = ALIGN_LIBERAL;
                    else
                        NewArmy->Laws[l] = ALIGN_CONSERVATIVE;
                }
            }
            else if (strstr(line, "S-"))
            {
                for (l = 0; l < LAWNUM; l++)
                {
                    if (stalinview(l, true))
                        NewArmy->Laws[l] = ALIGN_ARCHCONSERVATIVE;
                    else
                        NewArmy->Laws[l] = ALIGN_ELITELIBERAL;
                }
            }
            else if (strstr(line, "C/"))
            {
                for (l = 0; l < LAWNUM; l++)
                    NewArmy->Laws[l] = ALIGN_CONSERVATIVE;
                if ((l = LAW_FREESPEECH) || (l = LAW_FLAGBURNING) || (l == LAW_RELIGION))
                    NewArmy->Laws[l]++;
                else if (l == LAW_GUNCONTROL)
                    NewArmy->Laws[l]--;
            }
            else if (strstr(line, "m/"))
            {
                for (l = 0; l < LAWNUM; l++)
                    NewArmy->Laws[l] = ALIGN_MODERATE;
                if ((l = LAW_FREESPEECH) || (l = LAW_FLAGBURNING) || (l == LAW_RELIGION))
                    NewArmy->Laws[l]++;
                else if (l == LAW_GUNCONTROL)
                    NewArmy->Laws[l]--;
            }
            else if (strstr(line, "L/"))
            {
                for (l = 0; l < LAWNUM; l++)
                    NewArmy->Laws[l] = ALIGN_LIBERAL;
                if ((l = LAW_FREESPEECH) || (l = LAW_FLAGBURNING) || (l == LAW_RELIGION))
                    NewArmy->Laws[l]++;
                else if (l == LAW_GUNCONTROL)
                    NewArmy->Laws[l]--;
            }
            else if (strstr(line, "N+"))
            {
                for (l = 0; l < LAWNUM; l++)
                {
                    if ((l == LAW_GUNCONTROL) || (l == LAW_MILITARY) || (l == LAW_NUCLEARPOWER))
                        NewArmy->Laws[l] = ALIGN_ARCHCONSERVATIVE;
                    else
                        NewArmy->Laws[l] = ALIGN_ELITELIBERAL;
                }
                NewArmy->ccs_alignment = -1;
                NewArmy->corp_alignment = -1;
                NewArmy->tv_alignment = 1;
            }
            else if (strstr(line, "N="))
            {
                for (l = 0; l < LAWNUM; l++)
                {
                    if ((l == LAW_GUNCONTROL) || (l == LAW_MILITARY) || (l == LAW_NUCLEARPOWER))
                        NewArmy->Laws[l] = ALIGN_CONSERVATIVE;
                    else
                        NewArmy->Laws[l] = ALIGN_LIBERAL;
                }
            }
            else if (strstr(line, "N-"))
            {
                for (l = 0; l < LAWNUM; l++)
                {
                    if ((l == LAW_GUNCONTROL) || (l == LAW_MILITARY) || (l == LAW_NUCLEARPOWER))
                        NewArmy->Laws[l] = ALIGN_ELITELIBERAL;
                    else
                        NewArmy->Laws[l] = ALIGN_ARCHCONSERVATIVE;
                }
                NewArmy->ccs_alignment = 1;
                NewArmy->corp_alignment = 1;
                NewArmy->tv_alignment = -1;
            }
            else if (strstr(line, "R="))
            {
                for (l = 0; l < LAWNUM; l++)
                    NewArmy->Laws[l] = ALIGN_ARCHCONSERVATIVE + LCSrandom(5);
            }
            else if (strstr(line, "R+"))
            {
                for (l = 0; l < LAWNUM; l++)
                {
                    if (LCSrandom(2))
                        NewArmy->Laws[l] = ALIGN_ARCHCONSERVATIVE;
                    else
                        NewArmy->Laws[l] = ALIGN_ELITELIBERAL;
                }
            }
            else
            {
                addstr("NewArmy command ");
                addstr(line);
                addstr(" has bad starting alignment.");
                errorcount++;
                getch();
                for (l = 0; l < LAWNUM; l++)
                    NewArmy->Laws[l] = ALIGN_ARCHCONSERVATIVE + LCSrandom(5);
            }
        }
        else if (strstr(line, "LAW_"))
        {
            int newlaw = -1, lawvalue = LAWNUM + 666;
            
            if (strstr(line, "LAW_SEXUALFREEDOM"))
                newlaw = LAW_SEXUALFREEDOM;
            else if (strstr(line, "LAW_ANIMALRESEARCH"))
                newlaw = LAW_ANIMALRESEARCH;
            else if (strstr(line, "LAW_POLICEBEHAVIOR"))
                newlaw = LAW_POLICEBEHAVIOR;
            else if (strstr(line, "LAW_PRIVACY"))
                newlaw = LAW_PRIVACY;
            else if (strstr(line, "LAW_DEATHPENALTY"))
                newlaw = LAW_DEATHPENALTY;
            else if (strstr(line, "LAW_NUCLEARPOWER"))
                newlaw = LAW_NUCLEARPOWER;
            else if (strstr(line, "LAW_POLLUTION"))
                newlaw = LAW_POLLUTION;
            else if (strstr(line, "LAW_LABOR"))
                newlaw = LAW_LABOR;
            else if (strstr(line, "LAW_GAY"))
                newlaw = LAW_GAY;
            else if (strstr(line, "LAW_CORPORATE"))
                newlaw = LAW_CORPORATE;
            else if (strstr(line, "LAW_FREESPEECH"))
                newlaw = LAW_FREESPEECH;
            else if (strstr(line, "LAW_FLAGBURNING"))
                newlaw = LAW_FLAGBURNING;
            else if (strstr(line, "LAW_GUNCONTROL"))
                newlaw = LAW_GUNCONTROL;
            else if (strstr(line, "LAW_TAX"))
                newlaw = LAW_TAX;
            else if (strstr(line, "LAW_WOMEN"))
                newlaw = LAW_WOMEN;
            else if (strstr(line, "LAW_CIVILRIGHTS"))
                newlaw = LAW_CIVILRIGHTS;
            else if (strstr(line, "LAW_DRUGS"))
                newlaw = LAW_DRUGS;
            else if (strstr(line, "LAW_IMMIGRATION"))
                newlaw = LAW_IMMIGRATION;
            else if (strstr(line, "LAW_ELECTIONS"))
                newlaw = LAW_ELECTIONS;
            else if (strstr(line, "LAW_MILITARY"))
                newlaw = LAW_MILITARY;
            else if (strstr(line, "LAW_UNITEDNATIONS"))
                newlaw = LAW_UNITEDNATIONS;
            else if (strstr(line, "LAW_PRISONS"))
                newlaw = LAW_PRISONS;
            else if (strstr(line, "LAW_TORTURE"))
                newlaw = LAW_TORTURE;
            else if (strstr(line, "LAW_BIODIVERSITY"))
                newlaw = LAW_BIODIVERSITY;
            else if (strstr(line, "LAW_RELIGION"))
                newlaw = LAW_RELIGION;
            else if (strstr(line, "LAW_AMERINDIANS"))
                newlaw = LAW_AMERINDIANS;
            else if (strstr(line, "LAW_SUPERHUMANS"))
                newlaw = LAW_SUPERHUMANS;
            else
            {
                addstr("Revolutionary_Armies.txt has bad law name in ");
                addstr(line);
                errorcount++;
                getch();
            }
            
            if (strstr(line, "C+"))
                lawvalue = ALIGN_ARCHCONSERVATIVE;
            else if (strstr(line, "C="))
                lawvalue = ALIGN_CONSERVATIVE;
            else if (strstr(line, "m="))
                lawvalue = ALIGN_MODERATE;
            else if (strstr(line, "L="))
                lawvalue = ALIGN_LIBERAL;
            else if (strstr(line, "L+"))
                lawvalue = ALIGN_ELITELIBERAL;
            else
            {
                addstr("Revolutionary_Armies.txt has bad law alignment in ");
                addstr(line);
                errorcount++;
                getch();
            }
            
            if ((newlaw < 0) || (lawvalue >= LAWNUM))
                continue;
            else
                NewArmy->Laws[newlaw] = lawvalue;
        }
        else if (strstr(line, "CREATURE_"))
        {
            char CreatureName[10000];
            int i = 0, creatureid = -1, viewid = -1;
            
            for (i = 0; (line[i] != ' ') && (line[i] != 0); i++)
                CreatureName[i] = line[i];
            
            CreatureName[i] = 0;
            
            creatureid = creaturetype_string_to_enum(CreatureName);
            
            if ((creatureid < 0) || (creatureid >= CREATURENUM))
            {
                addstr("Revolutionary_Armies.txt has bad creature type in ");
                addstr(line);
                errorcount++;
                getch();
                continue;
            }
            
            if (strchr(line, '+'))
                NewArmy->Creatures[creatureid] = 1;
            else if (strchr(line, '-'))
                NewArmy->Creatures[creatureid] = 0;
            else
            {
                addstr("Revolutionary_Armies.txt has bad creature influence in ");
                addstr(line);
                errorcount++;
                getch();
                continue;
            }
        }
        else if (strstr(line, "FACTION_"))
        {
            int direction = 666;
            
            if (strchr(line, '+'))
                direction = 1;
            else if (strchr(line, '='))
                direction = 0;
            else if (strchr(line, '-'))
                direction = -1;
            else
            {
                addstr("Revolutionary_Armies.txt has bad faction influence in ");
                addstr(line);
                errorcount++;
                getch();
                continue;
            }
            
            if (strstr(line, "LCS"))
            {
                NewArmy->lcs_alignment = direction;
                NewArmy->MovieViews[VIEW_LIBERALCRIMESQUAD] = 1;
                NewArmy->MovieViews[VIEW_LIBERALCRIMESQUADPOS] = 1;
            }
            else if (strstr(line, "CCS"))
            {
                NewArmy->ccs_alignment = direction;
                NewArmy->Creatures[CREATURE_CCS_VIGILANTE] = 1;
                NewArmy->Creatures[CREATURE_CCS_MOLOTOV] = 1;
                NewArmy->Creatures[CREATURE_CCS_SNIPER] = 1;
                NewArmy->MovieViews[VIEW_GUNCONTROL] = 1;
                NewArmy->MovieViews[VIEW_CONSERVATIVECRIMESQUAD] = 1;
                NewArmy->MovieViews[VIEW_INTELLIGENCE] = 1;
            }
            else if (strstr(line, "CHURCH"))
            {
                NewArmy->church_alignment = direction;
                NewArmy->Creatures[CREATURE_HICK] = 1;
                NewArmy->Creatures[CREATURE_BRIDE] = 1;
                NewArmy->Creatures[CREATURE_GROOM] = 1;
                NewArmy->MovieViews[VIEW_GAY] = 1;
                NewArmy->MovieViews[VIEW_RELIGION] = 1;
            }
            else if (strstr(line, "CIA"))
            {
                NewArmy->cia_alignment = direction;
                NewArmy->Creatures[CREATURE_AGENT] = 1;
                NewArmy->MovieViews[VIEW_INTELLIGENCE] = 1;
                NewArmy->MovieViews[VIEW_TORTURE] = 1;
                NewArmy->MovieViews[VIEW_PATRIOTISM] = 1;
            }
            else if (strstr(line, "CORP"))
            {
                NewArmy->corp_alignment = direction;
                NewArmy->Creatures[CREATURE_MERC] = 1;
                NewArmy->MovieViews[VIEW_CORPORATECULTURE] = 1;
                NewArmy->MovieViews[VIEW_CEOSALARY] = 1;
                NewArmy->MovieViews[VIEW_TAXES] = 1;
            }
            else if (strstr(line, "FIRE"))
            {
                NewArmy->firemen_alignment = direction;
                NewArmy->Creatures[CREATURE_FIREFIGHTER] = 1;
                NewArmy->MovieViews[VIEW_FREESPEECH] = 1;
                NewArmy->MovieViews[VIEW_ELECTIONS] = 1;
            }
            else if (strstr(line, "GANG"))
            {
                NewArmy->gang_alignment = direction;
                NewArmy->Creatures[CREATURE_GANGMEMBER] = 1;
                NewArmy->MovieViews[VIEW_DRUGS] = 1;
                NewArmy->MovieViews[VIEW_GUNCONTROL] = 1;
                NewArmy->MovieViews[VIEW_CIVILRIGHTS] = 1;
            }
            else if (strstr(line, "RADIO"))
            {
                NewArmy->amradio_alignment = direction;
                NewArmy->Creatures[CREATURE_HICK] = 1;
                NewArmy->MovieViews[VIEW_FREESPEECH] = 1;
                NewArmy->MovieViews[VIEW_AMRADIO] = 1;
                NewArmy->MovieViews[VIEW_CIVILRIGHTS] = 1;
            }
            else if (strstr(line, "CABLE"))
            {
                NewArmy->cablenews_alignment = direction;
                NewArmy->Creatures[CREATURE_HICK] = 1;
                NewArmy->MovieViews[VIEW_FREESPEECH] = 1;
                NewArmy->MovieViews[VIEW_CABLENEWS] = 1;
                NewArmy->MovieViews[VIEW_WOMEN] = 1;
            }
            else if (strstr(line, "ICA"))
            {
                NewArmy->ica_alignment = direction;
                NewArmy->Creatures[CREATURE_AGENCYASSASSIN] = 1;
                NewArmy->MovieViews[VIEW_CORPORATECULTURE] = 1;
                NewArmy->MovieViews[VIEW_GUNCONTROL] = 1;
                NewArmy->MovieViews[VIEW_DEATHPENALTY] = 1;
            }
            else if (strstr(line, "MAFIA"))
            {
                NewArmy->mafia_alignment = direction;
                NewArmy->Creatures[CREATURE_MAFIA_GOON] = 1;
                NewArmy->Creatures[CREATURE_MAFIA_HITMAN] = 1;
                NewArmy->Creatures[CREATURE_MAFIA_YOYIMBO] = 1;
                NewArmy->Creatures[CREATURE_MAFIA_LADY] = 1;
                NewArmy->MovieViews[VIEW_ELECTIONS] = 1;
                NewArmy->MovieViews[VIEW_DRUGS] = 1;
                NewArmy->MovieViews[VIEW_CIVILRIGHTS] = 1;
            }
            else if (strstr(line, "POLICE"))
            {
                NewArmy->police_alignment = direction;
                NewArmy->Creatures[CREATURE_SWAT] = 1;
                NewArmy->Creatures[CREATURE_SEAL] = 1;
                NewArmy->Creatures[CREATURE_SOLDIER] = 1;
                NewArmy->MovieViews[VIEW_POLICEBEHAVIOR] = 1;
                NewArmy->MovieViews[VIEW_JUSTICES] = 1;
                NewArmy->MovieViews[VIEW_PRISONS] = 1;
            }
            else if (strstr(line, "DEATH"))
            {
                NewArmy->deathsquad_alignment = direction;
                NewArmy->Creatures[CREATURE_DEATHSQUAD] = 1;
                NewArmy->Creatures[CREATURE_SEAL] = 1;
                NewArmy->Creatures[CREATURE_SOLDIER] = 1;
                NewArmy->MovieViews[VIEW_POLICEBEHAVIOR] = 1;
                NewArmy->MovieViews[VIEW_DEATHPENALTY] = 1;
                NewArmy->MovieViews[VIEW_JUSTICES] = 1;
            }
            else if (strstr(line, "SUPERHERO"))
            {
                NewArmy->superhero_alignment = direction;
                NewArmy->Creatures[CREATURE_SUPERHERO] = 1;
                NewArmy->MovieViews[VIEW_POLICEBEHAVIOR] = 1;
                NewArmy->MovieViews[VIEW_SUPERHUMANS] = 1;
                NewArmy->MovieViews[VIEW_PRISONS] = 1;
            }
            else if (strstr(line, "SUPERCRIME") || strstr(line, "SUPERCRIMINAL"))
            {
                NewArmy->supercrook_alignment = direction;
                NewArmy->Creatures[CREATURE_SUPERCRIMINAL] = 1;
                NewArmy->MovieViews[VIEW_SUPERHUMANS] = 1;
                NewArmy->MovieViews[VIEW_GUNCONTROL] = 1;
            }
            else if (strstr(line, "SUPERVILLAIN"))
            {
                NewArmy->supervillain_alignment = direction;
                NewArmy->Creatures[CREATURE_SUPERCRIMINAL] = 1;
                NewArmy->Creatures[CREATURE_SUPERMINION] = 1;
                NewArmy->MovieViews[VIEW_SUPERHUMANS] = 1;
                NewArmy->MovieViews[VIEW_CONSERVATIVECRIMESQUAD] = 1;
                NewArmy->MovieViews[VIEW_GENETICS] = 1;
            }
            else if (strstr(line, "SPORT"))
            {
                NewArmy->sportsteam_alignment = direction;
                NewArmy->Creatures[CREATURE_COLLEGESTUDENT] = 1;
                NewArmy->Creatures[CREATURE_CHEERLEADER] = 1;
                NewArmy->Creatures[CREATURE_FOOTBALLCOACH] = 1;
                NewArmy->Creatures[CREATURE_MARTIALARTIST] = 1;
                NewArmy->MovieViews[VIEW_ATHLETICS] = 1;
                NewArmy->MovieViews[VIEW_GENETICS] = 1;
                NewArmy->MovieViews[VIEW_ANIMALRESEARCH] = 1;
            }
            else if (strstr(line, "TV"))
            {
                NewArmy->tv_alignment = direction;
                NewArmy->Creatures[CREATURE_TERRAVITAE_AGENT] = 1;
                NewArmy->Creatures[CREATURE_TERRAVITAE_SPOUSE] = 1;
                NewArmy->Creatures[CREATURE_TERRAVITAE_STUDENT] = 1;
                NewArmy->MovieViews[VIEW_TERRAVITAE] = 1;
                NewArmy->MovieViews[VIEW_BIODIVERSITY] = 1;
                NewArmy->MovieViews[VIEW_SEXUALFREEDOM] = 1;
                NewArmy->MovieViews[VIEW_AMERINDIANS] = 1;
            }
            else if (strstr(line, "MURDER"))
            {
                NewArmy->murderer_alignment = direction;
                NewArmy->Creatures[CREATURE_MURDERER] = 1;
                NewArmy->MovieViews[VIEW_GUNCONTROL] = 1;
                NewArmy->MovieViews[VIEW_SEXUALFREEDOM] = 1;
            }
            else
            {
                addstr("Revolutionary_Armies.txt has bad faction name in ");
                addstr(line);
                errorcount++;
                getch();
                continue;
            }
        }
        else if (strstr(line, "Lobby"))
        {
            int direction = 666, lobbyid = -1, c = 0, l = 0; //Referencing Stalin's quote again
            char LocalLobbyName[10000];
            
            if (strchr(line, '+'))
                direction = 1;
            else if (strchr(line, '='))
                direction = 0;
            else if (strchr(line, '-'))
                direction = -1;
            else
            {
                addstr("Revolutionary_Armies.txt has bad lobby influence in ");
                addstr(line);
                errorcount++;
                getch();
                continue;
            }
            
            strcpy(LocalLobbyName, line + strlen("Lobby X "));
            
            //Cleaning out extra characters after a lobby's name in a revolutionary army (get rid of extra spaces, new lines, underscores, etc.)
            for (int i = 0; i < strlen(LocalLobbyName); i++)
            {
                if (LocalLobbyName[i] == '_')
                    LocalLobbyName[i] = ' ';
            }
            for (char finalchar = 0;;)
            {
                finalchar = LocalLobbyName[strlen(LocalLobbyName) - 1];
                if ((finalchar == ' ') || (finalchar == '\n') || (finalchar == '\r'))
                    LocalLobbyName[strlen(LocalLobbyName) - 1] = 0;
                else
                    break;
            }
            
            for (l = 0; l < lobbies.size(); l++)
            {
                
                if (strcmp(lobbies[l]->LobbyName, LocalLobbyName) == 0)
                {
                    
                    lobbyid = l;
                    break;
                }
            }
            if (lobbyid < 0)
            {
                addstr("Revolutionary_Armies.txt does not match lobby requested: ");
                addstr(line);
                errorcount++;
                getch();
                continue;
            }
            
            CurrentLobbyUse = new ArmyLobbyUse;
            CurrentLobbyUse->lobbyid = lobbyid;
            CurrentLobbyUse->direction = direction;
            NewArmy->Lobbies.push_back(CurrentLobbyUse);
            
            for (c = 0; c < CREATURENUM; c++)
            {
                if (lobbies[lobbyid]->LobbyCreatures[c])
                    NewArmy->Creatures[c] = 1;
            }
        }
        else if (strstr(line, "Mission") || strstr(line, "Skill"))
        {
            int targetskill = -1, direction = 0;
            
            if (strstr(line, "Science"))
                targetskill = SKILL_SCIENCE;
            else if (strstr(line, "Teaching"))
                targetskill = SKILL_TEACHING;
            else if (strstr(line, "Computers"))
                targetskill = SKILL_COMPUTERS;
            else if (strstr(line, "Psychology"))
                targetskill = SKILL_PSYCHOLOGY;
            else if (strstr(line, "Seduction"))
                targetskill = SKILL_SEDUCTION;
            else if (strstr(line, "Persuasion"))
                targetskill = SKILL_PERSUASION;
            else if (strstr(line, "Security"))
                targetskill = SKILL_SECURITY;
            else if (strstr(line, "Religion"))
                targetskill = SKILL_RELIGION;
            else if (strstr(line, "Street Sense"))
                targetskill = SKILL_STREETSENSE;
            else if (strstr(line, "First Aid"))
                targetskill = SKILL_FIRSTAID;
            else if (strstr(line, "Business"))
                targetskill = SKILL_BUSINESS;
            else if (strstr(line, "Driving"))
                targetskill = SKILL_DRIVING;
            else if (strstr(line, "Stealth"))
                targetskill = SKILL_STEALTH;
            else if (strstr(line, "Tailoring"))
                targetskill = SKILL_TAILORING;
            else
            {
                addstr("Revolutionary_Armies.txt secret mission command ");
                addstr(line);
                addstr(" does not match valid secret mission skill.");
                errorcount++;
                getch();
                continue;
            }
            
            if (strchr(line, '+'))
                direction = 1;
            else if (strchr(line, '-'))
                direction = -1;
            else
            {
                addstr("Revolutionary_Armies.txt secret mission command ");
                addstr(line);
                addstr(" has no direction.");
                errorcount++;
                getch();
                continue;
            }
            
            NewArmy->MissionSkills[targetskill] = direction;
        }
        else if (strstr(line, "EndArmy"))
        {
            int i = 0, movieview = -1;
            Creature *LocalCreature = 0x0;
            
            //Creature classes
            for (i = 0; i < CREATURENUM; i++)
            {
                if (NewArmy->Creatures[i])
                {
                    LocalCreature = new Creature;
                    makecreature(*LocalCreature, i);
                    movieview = get_movie_view_for_creature(*LocalCreature);
                    if (movieview >= 0)
                        NewArmy->MovieViews[movieview] = 1;
                }
            }
            
            
            revolutionary_armies.push_back(NewArmy);
        }
    }
    
    if (errorcount)
    {
        char choice = 0;
        
        erase();
        move(6, 0);
        addstr("There were ");
        addstr(errorcount);
        addstr(" errors in revolutionary army loading! Would you like to exit the game so that Revolutionary_Armies.txt can be corrected? (y/n)");
        while (choice != 'n')
        {
            choice = getch();
            if (choice == 'y')
                exit(1);
        }
    }
    
    for (a = 0, totalpercent = 0; a < revolutionary_armies.size(); a++)
    {
        revolutionary_armies[a]->mapcoverage = 100 / revolutionary_armies.size();
        revolutionary_armies[a]->strength = revolutionary_armies.size();
        totalpercent++;
    }
    
    while (totalpercent < 100)
    {
        revolutionary_armies[LCSrandom(revolutionary_armies.size())]->mapcoverage++;
        totalpercent++;
    }
    
    for (int f = 0; f < films.size(); f++)
    {
        if (films[f]->releasestage >= MOVIERELEASE_THEATERS)
            movie_impact_armies(films[f]);
    }
    
    //Assign cities to armies
    for (int l = 0; l < location.size(); l++)
    {
        switch (location[l]->type)
        {
            case SITE_CITY_MOBILE:
            case SITE_CITY_ANCHORAGE:
            case SITE_CITY_LITTLE_ROCK:
            case SITE_CITY_PHOENIX:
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
            case SITE_CITY_MORGANTOWN:
            case SITE_CITY_MILWAUKEE:
            case SITE_CITY_CASPER:
            case SITE_CITY_PAGO_PAGO:
            case SITE_CITY_DEDEDO:
            case SITE_CITY_SAIPAN:
            case SITE_CITY_SAN_JUAN:
            case SITE_CITY_CHARLOTTE_AMALIE:
                location[l]->army_controller = LCSrandom(revolutionary_armies.size());
                break;
                
                //If we are starting, then Seattle is under liberal control
            case SITE_CITY_SEATTLE:
                if (global_difficulty_counter == 0)
                {
                    for (int a = 0; a < revolutionary_armies.size(); a++)
                    {
                        if (revolutionary_armies[a]->lcs_alignment > 0)
                        {
                            location[l]->army_controller = a;
                            break;
                        }
                    }
                    
                    if (a == revolutionary_armies.size())
                        location[l]->army_controller = LCSrandom(revolutionary_armies.size());
                }
                else
                    location[l]->army_controller = LCSrandom(revolutionary_armies.size());
                break;
                
                //If we are starting, then Los Angeles is aligned with Terra Vitae
            case SITE_CITY_LOS_ANGELES:
                if (global_difficulty_counter == 0)
                {
                    for (int a = 0; a < revolutionary_armies.size(); a++)
                    {
                        if (revolutionary_armies[a]->tv_alignment > 0)
                        {
                            location[l]->army_controller = a;
                            break;
                        }
                    }
                    
                    if (a == revolutionary_armies.size())
                        location[l]->army_controller = LCSrandom(revolutionary_armies.size());
                }
                else
                    location[l]->army_controller = LCSrandom(revolutionary_armies.size());
                break;
                
                //Washington D.C. will be aligned depending on the president.
            case SITE_CITY_WASHINGTON_DC:
            {
                vector <int> misfit;
                int minmisfit = LAWNUM * 5;
                misfit.resize(revolutionary_armies.size());
                for (int a = 0; a < revolutionary_armies.size(); a++)
                {
                    misfit[a] = 0;
                    if (exec[0] != ALIGN_STALINIST)
                    {
                        for (int l2 = 0; l2 < LAWNUM; l2++)
                            misfit[a] += abs(revolutionary_armies[a]->Laws[l2] - exec[0]);
                    }
                    else
                    {
                        for (int l2 = 0; l2 < LAWNUM; l2++)
                        {
                            if (stalinview(l2, true))
                                misfit[a] += abs(revolutionary_armies[a]->Laws[l2]) - ALIGN_ELITELIBERAL;
                            else
                                misfit[a] += abs(revolutionary_armies[a]->Laws[l2]) - ALIGN_ARCHCONSERVATIVE;
                        }
                    }
                }
                for (int a = 0; a < revolutionary_armies.size(); a++)
                {
                    if (misfit[a] < minmisfit)
                        minmisfit = misfit[a];
                }
                for (int a = 0; a < revolutionary_armies.size(); a++)
                {
                    if (misfit[a] == minmisfit)
                    {
                        location[l]->army_controller = a;
                        break;
                    }
                }
                break;
            }
            default: break;
        }
    }
    
    army_end_check(true);
}





