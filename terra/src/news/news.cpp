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

//TODO: Add logging for this file? --Addictgamer

#include <externs.h>

/* news - major newspaper reporting on lcs and other topics */
void majornewspaper(char &clearformess,char canseethings)
{
   clearformess = true;
   
   int n=0;
   
   generate_random_event_news_stories();
   
   clean_up_empty_news_stories();
   
   if(canseethings) run_television_news_stories();
   
   assign_page_numbers_to_newspaper_stories();
   if(canseethings) display_newspaper();
   
   //DELETE STORIES
   for(n=0;n<len(newsstory);n++)
      handle_public_opinion_impact(*newsstory[n], canseethings);
   delete_and_clear(newsstory);
}

void display_newspaper()
{
   int writers = liberal_guardian_writing_power();
   
   for(int n=0;n<len(newsstory);n++)
   {
      bool liberalguardian=0;
      int header = -1;
      if(writers&&newsstory[n]->type!=NEWSSTORY_MAJOREVENT)
         liberalguardian=1;
       
      switch(newsstory[n]->type)
      {
         case NEWSSTORY_SQUAD_SITE:
         case NEWSSTORY_SQUAD_KILLED_SITE:
            switch(location[newsstory[n]->loc]->type)
         {
            case SITE_LABORATORY_COSMETICS:
               header=VIEW_ANIMALRESEARCH;
               break;
            case SITE_LABORATORY_GENETIC:
               header=VIEW_GENETICS;
               break;
            case SITE_GOVERNMENT_POLICESTATION:
               header=VIEW_POLICEBEHAVIOR;
               break;
            case SITE_GOVERNMENT_COURTHOUSE:
               header=VIEW_JUSTICES;
               break;
            case SITE_GOVERNMENT_PRISON:
               header=VIEW_DEATHPENALTY;
               break;
            case SITE_GOVERNMENT_INTELLIGENCEHQ:
               header=VIEW_INTELLIGENCE;
               break;
            case SITE_INDUSTRY_SWEATSHOP:
               header=VIEW_SWEATSHOPS;
               break;
            case SITE_INDUSTRY_POLLUTER:
               header=VIEW_POLLUTION;
               break;
            case SITE_INDUSTRY_NUCLEAR:
               header=VIEW_NUCLEARPOWER;
               break;
            case SITE_CORPORATE_HEADQUARTERS:
               header=VIEW_CORPORATECULTURE;
               break;
            case SITE_CORPORATE_HOUSE:
               header=VIEW_CEOSALARY;
               break;
            case SITE_MEDIA_AMRADIO:
               header=VIEW_AMRADIO;
               break;
            case SITE_MEDIA_CABLENEWS:
               header=VIEW_CABLENEWS;
               break;
            case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
            case SITE_BUSINESS_CIGARBAR:
            case SITE_BUSINESS_BANK:
               header=VIEW_TAXES;
               break;
         }
            break;
         case NEWSSTORY_SQUAD_ESCAPED:
         case NEWSSTORY_SQUAD_FLEDATTACK:
         case NEWSSTORY_SQUAD_DEFENDED:
         case NEWSSTORY_SQUAD_BROKESIEGE:
         case NEWSSTORY_SQUAD_KILLED_SIEGEATTACK:
         case NEWSSTORY_SQUAD_KILLED_SIEGEESCAPE:
            break;
         case NEWSSTORY_CCS_NOBACKERS:
         case NEWSSTORY_CCS_DEFEATED:
            break;
      }
      if(liberalguardian)
      {
         if(newsstory[n]->type==NEWSSTORY_CCS_SITE||
            newsstory[n]->type==NEWSSTORY_CCS_KILLED_SITE)
         {
            newsstory[n]->positive=0;
         }
         displaystory(*newsstory[n],liberalguardian,header);
         if(newsstory[n]->positive)newsstory[n]->positive+=1;
      }
      else displaystory(*newsstory[n],0,-1);
   }
}

void generate_random_event_news_stories()
{
   //Conservative Crime Squad Strikes!
   if(endgamestate < ENDGAME_CCS_DEFEATED &&
      LCSrandom(30) < endgamestate)
   {
      newsstory.push_back(ccs_strikes_story());
   }
   
   // The slow defeat of the conservative crime squad...
   if(endgamestate < ENDGAME_CCS_DEFEATED &&
      ccsexposure >= CCSEXPOSURE_EXPOSED &&
      !LCSrandom(60))
   {
      advance_ccs_defeat_storyline();
   }
   
   // Random major event news stories
   if(!LCSrandom(60)) {
      newsstory.push_back(new_major_event());
   }
}

void advance_ccs_defeat_storyline()
{
   switch(ccsexposure)
   {
      default:
      case CCSEXPOSURE_NONE:
      case CCSEXPOSURE_LCSGOTDATA:
         break;
      case CCSEXPOSURE_EXPOSED:
         newsstory.push_back(ccs_exposure_story());
         break;
      case CCSEXPOSURE_NOBACKERS:
         newsstory.push_back(ccs_fbi_raid_story());
         break;
   }
}

void clean_up_empty_news_stories()
{
   // Delete stories that have no content or shouldn't be reported on
   for(int n=len(newsstory)-1;n>=0;n--)
   {
      // Squad site action stories without crimes
      if(newsstory[n]->type==NEWSSTORY_SQUAD_SITE&&
         !len(newsstory[n]->crime))
      {
         delete_and_remove(newsstory,n);
         continue;
      }
      
      // Police killed stories without police being killed
      if(newsstory[n]->type==NEWSSTORY_CARTHEFT ||
         newsstory[n]->type==NEWSSTORY_NUDITYARREST ||
         newsstory[n]->type==NEWSSTORY_WANTEDARREST ||
         newsstory[n]->type==NEWSSTORY_DRUGARREST ||
         newsstory[n]->type==NEWSSTORY_GRAFFITIARREST ||
         newsstory[n]->type==NEWSSTORY_BURIALARREST ||
         newsstory[n]->type==NEWSSTORY_ATHLETICARREST ||
         newsstory[n]->type==NEWSSTORY_JOGGERSFINDDEATH)
      {
         char conf=0;
         for(int c=0;c<len(newsstory[n]->crime);c++)
         {
            if(newsstory[n]->crime[c]==CRIME_KILLEDSOMEBODY)
            {
               conf=1;
               break;
            }
         }
         if(!conf)
         {
            delete_and_remove(newsstory,n);
            continue;
         }
      }
      
      // Sieges that aren't police or superhero actions
      if((newsstory[n]->type==NEWSSTORY_SQUAD_ESCAPED||
          newsstory[n]->type==NEWSSTORY_SQUAD_FLEDATTACK||
          newsstory[n]->type==NEWSSTORY_SQUAD_DEFENDED||
          newsstory[n]->type==NEWSSTORY_SQUAD_BROKESIEGE||
          newsstory[n]->type==NEWSSTORY_SQUAD_KILLED_SIEGEATTACK||
          newsstory[n]->type==NEWSSTORY_SQUAD_KILLED_SIEGEESCAPE)&&
         ((newsstory[n]->siegetype!=SIEGE_POLICE) && (newsstory[n]->siegetype!=SIEGE_SUPERHEROES)))
      {
         delete_and_remove(newsstory,n);
         continue;
      }
   }
}

void assign_page_numbers_to_newspaper_stories()
{
   for(int n=len(newsstory)-1;n>=0;n--)
   {
      setpriority(*newsstory[n]);
      // Suppress squad actions that aren't worth a story
      if(newsstory[n]->type==NEWSSTORY_SQUAD_SITE &&
         ((newsstory[n]->priority<50 &&
           newsstory[n]->claimed==0)||
          newsstory[n]->priority<4))
      {
         delete_and_remove(newsstory,n);
         continue;
      }
      newsstory[n]->page=-1;
   }
   char acted;
   int curpage=1,curguardianpage=1;
   do
   {
      acted=0;
      // Sort the major newspapers
      int maxn=-1,maxp=-1;
      for(int n=0;n<len(newsstory);n++)
      {
         if(newsstory[n]->priority>maxp&&
            newsstory[n]->page==-1)
         {
            maxn=n;
            maxp=newsstory[n]->priority;
         }
      }
      if(maxn!=-1)
      {
         if(newsstory[maxn]->priority<30&&curpage==1) curpage=2;
         if(newsstory[maxn]->priority<25&&curpage<3) curpage=3+LCSrandom(2);
         if(newsstory[maxn]->priority<20&&curpage<5) curpage=5+LCSrandom(5);
         if(newsstory[maxn]->priority<15&&curpage<10) curpage=10+LCSrandom(10);
         if(newsstory[maxn]->priority<10&&curpage<20) curpage=20+LCSrandom(10);
         if(newsstory[maxn]->priority<5&&curpage<30) curpage=30+LCSrandom(20);
         
         newsstory[maxn]->page=curpage;
         newsstory[maxn]->guardianpage=curguardianpage;
         curpage++;
         curguardianpage++;
         acted=1;
      }
   } while(acted);
}

void handle_public_opinion_impact(const newsstoryst &ns, char canseethings)
{
   // Check if this function is meant to handle public opinion impact
   // for this type of news story (primarily deals with squad/site actions)
   int okay_types[] = { NEWSSTORY_SQUAD_SITE, NEWSSTORY_SQUAD_ESCAPED, NEWSSTORY_SQUAD_FLEDATTACK,
      NEWSSTORY_SQUAD_DEFENDED, NEWSSTORY_SQUAD_BROKESIEGE, NEWSSTORY_SQUAD_KILLED_SIEGEATTACK,
      NEWSSTORY_SQUAD_KILLED_SIEGEESCAPE, NEWSSTORY_SQUAD_KILLED_SITE, NEWSSTORY_WANTEDARREST,
      NEWSSTORY_GRAFFITIARREST, NEWSSTORY_ATHLETICARREST, NEWSSTORY_CCS_SITE, NEWSSTORY_CCS_KILLED_SITE };
   int okay_type_num = len(okay_types);
   int moviealign = ALIGN_LIBERAL, movieprotagonist = VIEW_LIBERALCRIMESQUAD;
   
   int i;
   for(i=0; i < okay_type_num; i++)
   {
      if(okay_types[i] == ns.type)
         break;
   }
   if(i == okay_type_num) return; // No impact for this news story type
   
   int impact = ns.priority;
   
   // Magnitude of impact will be affected by which page of the newspaper the story appears on
   if(ns.page==1) impact*=5;
   else if(ns.page==2) impact*=3;
   else if(ns.page==3) impact*=2;
   
   int maxpower = 1;
   if(ns.page==1) maxpower=100;
   else if(ns.page<5) maxpower=100-10*ns.page;
   else if(ns.page<10) maxpower=40;
   else if(ns.page<20) maxpower=20;
   else if(ns.page<30) maxpower=10;
   else if(ns.page<40) maxpower=5;
   else maxpower=1;
    
    int storyviolence = 0;
    switch (ns.type)
    {
        case NEWSSTORY_PRESIDENT_BELIEVED_DEAD:
        case NEWSSTORY_PRESIDENT_FOUND_DEAD:
        case NEWSSTORY_PRESIDENT_ASSASSINATED:
            storyviolence += 25;
            break;
        case NEWSSTORY_SQUAD_DEFENDED:
        case NEWSSTORY_SQUAD_BROKESIEGE:
        case NEWSSTORY_PRESIDENT_KIDNAPPED:
        case NEWSSTORY_MASSACRE:
            storyviolence += 10;
            break;
        case NEWSSTORY_SQUAD_KILLED_SIEGEATTACK:
        case NEWSSTORY_SQUAD_KILLED_SIEGEESCAPE:
            storyviolence += 4;
            break;
        default: break;
    }
    // Keep 3.0.2's positional calculation for entries that exist. A
    // short event list must not score unrelated data past the vector.
    const auto crime_slot = [&ns](size_t pos) {
       return pos < ns.crime.size() ? ns.crime[pos] : 0;
    };
    storyviolence += min_int(crime_slot(CRIME_ATTACKED_MISTAKE), 1);
    storyviolence += min_int(crime_slot(CRIME_ATTACKED), 1);
    storyviolence += crime_slot(CRIME_KILLEDSOMEBODY);
    storyviolence += min_int(crime_slot(CRIME_ARSON), 1);
    
   
   // Twice effectiveness with the Liberal Guardian
   if(ns.positive==2)
      impact*=2;
   // Cap power
   if(impact>maxpower)
      impact=maxpower;
   
   impact/=10;
   impact++;
    
    global_violence_counter += min_int((storyviolence * maxpower) / 25, maxpower / 10);
    if (storyviolence > 0)
        global_violence_counter++; //Always increase some civil war counter if any violence.
   
   // Account for squad responsible, rampages, and Liberal Guardian bias
   int impact_direction = ALIGN_LIBERAL;
   if(ns.type==NEWSSTORY_CCS_SITE || ns.type==NEWSSTORY_CCS_KILLED_SITE)
   {
      impact_direction = ALIGN_CONSERVATIVE;
      if(ns.positive)
         change_public_opinion(VIEW_CONSERVATIVECRIMESQUAD,-impact,0); //Negative numbers = favorable for CCS
      else
         change_public_opinion(VIEW_CONSERVATIVECRIMESQUAD,impact,0);
   }
   else
   {
       if (ns.godeeplong)
       {
           change_public_opinion(VIEW_LIBERALCRIMESQUAD,2+impact);
           impact_direction = ALIGN_LIBERAL;
           if(ns.positive)
               change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,impact);
           else
               change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,-impact);
       }
       else
       {
           change_public_opinion(VIEW_LIBERALCRIMESQUAD,2+impact, 1, 50);
           impact_direction = ALIGN_LIBERAL;
           if(ns.positive)
               change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,impact, 1, 50);
           else
               change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,-impact);
       }
   }
   impact *= impact_direction;
   int squad_responsible = impact_direction;
   //if(!ns.positive) impact /= 4;  Negative impacts should be strong
   
   // Impact gun control issue
   change_public_opinion(VIEW_GUNCONTROL, ABS(impact)/10, 0, ABS(impact)*10);
   
   if(ns.loc == -1) return;
   
   // Location-specific issue impact
   std::vector<int> issues;
   switch(location[ns.loc]->type)
   {
      case SITE_LABORATORY_COSMETICS:
         issues.push_back(VIEW_ANIMALRESEARCH);
         issues.push_back(VIEW_WOMEN);
         break;
      case SITE_LABORATORY_GENETIC:
         issues.push_back(VIEW_ANIMALRESEARCH);
         issues.push_back(VIEW_GENETICS);
         break;
      case SITE_GOVERNMENT_POLICESTATION:
         issues.push_back(VIEW_POLICEBEHAVIOR);
         issues.push_back(VIEW_PRISONS);
         issues.push_back(VIEW_DRUGS);
         break;
      case SITE_GOVERNMENT_FIRESTATION:
         if (law[LAW_FREESPEECH] == -2)
            issues.push_back(VIEW_FREESPEECH);
         break;
      case SITE_GOVERNMENT_COURTHOUSE:
         issues.push_back(VIEW_DEATHPENALTY);
         issues.push_back(VIEW_JUSTICES);
         issues.push_back(VIEW_FREESPEECH);
         issues.push_back(VIEW_GAY);
         issues.push_back(VIEW_WOMEN);
         issues.push_back(VIEW_CIVILRIGHTS);
         issues.push_back(VIEW_SUPERHUMANS);
         break;
      case SITE_GOVERNMENT_PRISON:
         issues.push_back(VIEW_DEATHPENALTY);
         issues.push_back(VIEW_DRUGS);
         issues.push_back(VIEW_TORTURE);
         issues.push_back(VIEW_PRISONS);
         break;
      case SITE_GOVERNMENT_ARMYBASE:
         issues.push_back(VIEW_TORTURE);
         issues.push_back(VIEW_MILITARY);
         issues.push_back(VIEW_PATRIOTISM);
         break;
      case SITE_GOVERNMENT_WHITE_HOUSE:
         issues.push_back(VIEW_PATRIOTISM);
         issues.push_back(VIEW_ELECTIONS);
         issues.push_back(VIEW_UNITEDNATIONS);
         break;
      case SITE_GOVERNMENT_INTELLIGENCEHQ:
         issues.push_back(VIEW_INTELLIGENCE);
         issues.push_back(VIEW_TORTURE);
         issues.push_back(VIEW_PRISONS);
         break;
      case SITE_INDUSTRY_SWEATSHOP:
         issues.push_back(VIEW_SWEATSHOPS);
         issues.push_back(VIEW_IMMIGRATION);
         break;
      case SITE_INDUSTRY_POLLUTER:
         issues.push_back(VIEW_SWEATSHOPS);
         issues.push_back(VIEW_POLLUTION);
         break;
      case SITE_INDUSTRY_NUCLEAR:
         issues.push_back(VIEW_NUCLEARPOWER);
         break;
      case SITE_CORPORATE_HEADQUARTERS:
         issues.push_back(VIEW_TAXES);
         issues.push_back(VIEW_CORPORATECULTURE);
         issues.push_back(VIEW_WOMEN);
         break;
      case SITE_CORPORATE_HOUSE:
         issues.push_back(VIEW_TAXES);
         issues.push_back(VIEW_CEOSALARY);
         break;
      case SITE_MEDIA_AMRADIO:
         issues.push_back(VIEW_AMRADIO);
         issues.push_back(VIEW_FREESPEECH);
         issues.push_back(VIEW_GAY);
         issues.push_back(VIEW_WOMEN);
         issues.push_back(VIEW_CIVILRIGHTS);
         break;
      case SITE_MEDIA_CABLENEWS:
         issues.push_back(VIEW_CABLENEWS);
         issues.push_back(VIEW_FREESPEECH);
         issues.push_back(VIEW_GAY);
         issues.push_back(VIEW_WOMEN);
         issues.push_back(VIEW_CIVILRIGHTS);
         break;
      case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
         issues.push_back(VIEW_TAXES);
         issues.push_back(VIEW_CEOSALARY);
         issues.push_back(VIEW_GUNCONTROL);
         break;
      case SITE_RESIDENTIAL_APARTMENT:
         issues.push_back(VIEW_PATRIOTISM);
         issues.push_back(VIEW_SEXUALFREEDOM);
         break;
      case SITE_RESIDENTIAL_TENEMENT:
         issues.push_back(VIEW_PATRIOTISM);
         issues.push_back(VIEW_CIVILRIGHTS);
         break;
      case SITE_RESIDENTIAL_SHELTER:
         issues.push_back(VIEW_CIVILRIGHTS);
         break;
      case SITE_BUSINESS_CIGARBAR:
         issues.push_back(VIEW_TAXES);
         issues.push_back(VIEW_CEOSALARY);
         issues.push_back(VIEW_WOMEN);
         break;
      case SITE_BUSINESS_BANK:
         issues.push_back(VIEW_TAXES);
         issues.push_back(VIEW_CEOSALARY);
         issues.push_back(VIEW_CORPORATECULTURE);
         break;
      case SITE_BUSINESS_VEGANCOOP:
         issues.push_back(VIEW_FOOD);
         break;
      case SITE_BUSINESS_JUICEBAR:
         issues.push_back(VIEW_FOOD);
         issues.push_back(VIEW_ATHLETICS);
         break;
      case SITE_OUTDOOR_PUBLICPARK:
         issues.push_back(VIEW_ATHLETICS);
         break;
      case SITE_BUSINESS_LATTESTAND:
         issues.push_back(VIEW_FOOD);
         break;
         
         //Terra Vitae Locations
      case SITE_LABORATORY_SUPERHERO:
         issues.push_back(VIEW_SUPERHUMANS);
         issues.push_back(VIEW_MILITARY);
         issues.push_back(VIEW_PATRIOTISM);
         issues.push_back(VIEW_POLICEBEHAVIOR);
         issues.push_back(VIEW_UNITEDNATIONS);
         break;
      case SITE_RESIDENTIAL_RESERVATION:
         issues.push_back(VIEW_AMERINDIANS);
         issues.push_back(VIEW_CIVILRIGHTS);
         break;
      case SITE_RESIDENTIAL_MAFIA:
         issues.push_back(VIEW_DRUGS);
         issues.push_back(VIEW_ELECTIONS);
         break;
      case SITE_RESIDENTIAL_TERRAVITAE:
         issues.push_back(VIEW_SEXUALFREEDOM);
         issues.push_back(VIEW_TERRAVITAE);
         break;
      case SITE_BUSINESS_CHURCH:
         issues.push_back(VIEW_GAY);
         issues.push_back(VIEW_WOMEN);
         issues.push_back(VIEW_RELIGION);
         break;
      case SITE_BUSINESS_TERRAVITAE:
         issues.push_back(VIEW_FREESPEECH);
         issues.push_back(VIEW_RELIGION);
         issues.push_back(VIEW_BIODIVERSITY);
         issues.push_back(VIEW_TERRAVITAE);
         break;
      case SITE_OUTDOOR_PLAZA:
         issues.push_back(VIEW_SUPERHUMANS);
         break;
      case SITE_OUTDOOR_WILDERNESS:
         issues.push_back(VIEW_CORPORATECULTURE);
         issues.push_back(VIEW_BIODIVERSITY);
         break;
      case SITE_MEDIA_MOVIES:
         issues.push_back(VIEW_FREESPEECH);
   }
   for(i=0; i<len(issues); i++)
      change_public_opinion(issues[i],impact,squad_responsible,impact*10);
   
   
   //Movies
   if (ns.positive)
      moviealign = impact_direction;
   else
      moviealign = -impact_direction;
   if ((ns.type == NEWSSTORY_SQUAD_DEFENDED) || (ns.type == NEWSSTORY_SQUAD_SITE) || (ns.type == NEWSSTORY_CCS_KILLED_SITE))
      moviealign++;
   else
      moviealign--;
   if (((ns.type == NEWSSTORY_SQUAD_ESCAPED) || (ns.type == NEWSSTORY_SQUAD_SITE)) && (ns.positive))
      movieprotagonist = VIEW_LIBERALCRIMESQUADPOS;
   else if ((ns.type == NEWSSTORY_CCS_SITE) || (ns.type == NEWSSTORY_CCS_KILLED_SITE))
      movieprotagonist = VIEW_CONSERVATIVECRIMESQUAD;
   else
      movieprotagonist = VIEW_LIBERALCRIMESQUAD;
   
   for (i = 0; i < len(issues); i++)
      CheckMovieInspiration(abs(impact) * 2, movie_genre_by_location_type(location[ns.loc]->type), movieprotagonist, issues[i], moviealign, INSPIRATION_NEWS, -1, canseethings);
}

/* news - determines the priority of a news story */
void setpriority(newsstoryst &ns)
{
   // Priority is set differently based on the type of the news story
   switch(ns.type)
   {
         // Major events always muscle to the front page by having a very high priority
      case NEWSSTORY_MAJOREVENT:
       case NEWSSTORY_CIVILWAR_BATTLE:
         ns.priority=30000;
         break;
           // Civil war beginnings and army defeats even more so!
       case NEWSSTORY_CIVILWAR_STARTED:
       case NEWSSTORY_CIVILWAR_ARMYVANQUISHED:
           ns.priority=60000;
         // LCS-related news stories are more important if they involve lots of headline-grabbing
         // crimes
      case NEWSSTORY_SQUAD_SITE:
      case NEWSSTORY_SQUAD_ESCAPED:
      case NEWSSTORY_SQUAD_FLEDATTACK:
      case NEWSSTORY_SQUAD_DEFENDED:
      case NEWSSTORY_SQUAD_BROKESIEGE:
      case NEWSSTORY_SQUAD_KILLED_SIEGEATTACK:
      case NEWSSTORY_SQUAD_KILLED_SIEGEESCAPE:
      case NEWSSTORY_SQUAD_KILLED_SITE:
      case NEWSSTORY_CARTHEFT:
      case NEWSSTORY_NUDITYARREST:
      case NEWSSTORY_WANTEDARREST:
      case NEWSSTORY_DRUGARREST:
      case NEWSSTORY_GRAFFITIARREST:
      case NEWSSTORY_BURIALARREST:
      case NEWSSTORY_ATHLETICARREST:
      case NEWSSTORY_JOGGERSFINDDEATH:
      {
         ns.priority=0;
         
         int crime[CRIMENUM];
         memset(crime,0,CRIMENUM*sizeof(int));
         // Record all the crimes in this story
         for(int c=0;c<len(ns.crime);c++)
            crime[ns.crime[c]]++;
         // Cap publicity for more than ten repeats of an action of some type
         if(crime[CRIME_STOLEGROUND]>10) crime[CRIME_STOLEGROUND]=10;
         if(crime[CRIME_BROKEDOWNDOOR]>10) crime[CRIME_BROKEDOWNDOOR]=10;
         if(crime[CRIME_ATTACKED_MISTAKE]>10) crime[CRIME_ATTACKED_MISTAKE]=10;
         if(crime[CRIME_ATTACKED]>10) crime[CRIME_ATTACKED]=10;
         if(crime[CRIME_BREAK_SWEATSHOP]>10) crime[CRIME_BREAK_SWEATSHOP]=10;
         if(crime[CRIME_BREAK_FACTORY]>10) crime[CRIME_BREAK_FACTORY]=10;
         if(crime[CRIME_FREE_RABBITS]>10) crime[CRIME_FREE_RABBITS]=10;
         if(crime[CRIME_FREE_BEASTS]>10) crime[CRIME_FREE_BEASTS]=10;
         if(crime[CRIME_TAGGING]>10) crime[CRIME_TAGGING]=10;
         
         // Increase news story priority based on the number of instances of
         // various crimes, scaled by a factor dependant on the crime
         
         // Unique site crimes
         ns.priority+=crime[CRIME_BANKVAULTROBBERY ] * 100;
         ns.priority+=crime[CRIME_BANKSTICKUP      ] * 100;
         ns.priority+=crime[CRIME_SHUTDOWNREACTOR  ] * 100;
         ns.priority+=crime[CRIME_HACK_INTEL       ] * 100;
         ns.priority+=crime[CRIME_ARMORY           ] * 100;
         ns.priority+=crime[CRIME_HOUSE_PHOTOS     ] * 100;
         ns.priority+=crime[CRIME_CORP_FILES       ] * 100;
         ns.priority+=crime[CRIME_PRISON_RELEASE   ] *  50;
         ns.priority+=crime[CRIME_JURYTAMPERING    ] *  30;
         ns.priority+=crime[CRIME_POLICE_LOCKUP    ] *  30;
         ns.priority+=crime[CRIME_COURTHOUSE_LOCKUP] *  30;
         ns.priority+=crime[CRIME_BANKTELLERROBBERY] *  30;
         
         //Terra Vitae site crimes
         ns.priority+=crime[CRIME_CHURCH_FILES     ] * 50;
         ns.priority+=crime[CRIME_DISRUPT_WEDDING  ] * 25;
         ns.priority+=crime[CRIME_MAFIA_PHOTOS     ] * 25;
         ns.priority+=crime[CRIME_SAVE_TREES       ] * 50;
         
         // Common site crimes
         ns.priority+=crime[CRIME_KILLEDSOMEBODY   ] *  30;
         ns.priority+=crime[CRIME_FREE_BEASTS      ] *  12;
         ns.priority+=crime[CRIME_BREAK_SWEATSHOP  ] *   8;
         ns.priority+=crime[CRIME_BREAK_FACTORY    ] *   8;
         ns.priority+=crime[CRIME_FREE_RABBITS     ] *   8;
         ns.priority+=crime[CRIME_ATTACKED_MISTAKE ] *   7;
         ns.priority+=crime[CRIME_ATTACKED         ] *   4;
         ns.priority+=crime[CRIME_TAGGING          ] *   2;
         ns.priority+=crime[CRIME_VANDALISM        ] *   2;
         //ns.priority+=crime[CRIME_STOLEGROUND      ];
         //ns.priority+=crime[CRIME_BROKEDOWNDOOR    ];
         
         // Set story's political and violence levels for determining whether
         // a story becomes positive or negative
         if(ns.claimed) ns.politics_level=5;
         else ns.politics_level=0;
         
         ns.politics_level+=crime[CRIME_SHUTDOWNREACTOR  ] * 100;
         ns.politics_level+=crime[CRIME_HACK_INTEL       ] * 100;
         ns.politics_level+=crime[CRIME_HOUSE_PHOTOS     ] * 100;
         ns.politics_level+=crime[CRIME_CORP_FILES       ] * 100;
         ns.politics_level+=crime[CRIME_PRISON_RELEASE   ] *  50;
         ns.politics_level+=crime[CRIME_POLICE_LOCKUP    ] *  30;
         ns.politics_level+=crime[CRIME_COURTHOUSE_LOCKUP] *  30;
         ns.politics_level+=crime[CRIME_FREE_BEASTS      ] *  10;
         ns.politics_level+=crime[CRIME_BREAK_SWEATSHOP  ] *  10;
         ns.politics_level+=crime[CRIME_BREAK_FACTORY    ] *  10;
         ns.politics_level+=crime[CRIME_FREE_RABBITS     ] *  10;
         ns.politics_level+=crime[CRIME_VANDALISM        ] *   5;
         ns.politics_level+=crime[CRIME_TAGGING          ] *   3;
         
         ns.violence_level=0;
         
         ns.violence_level+=crime[CRIME_ARMORY           ] * 100;
         ns.violence_level+=crime[CRIME_KILLEDSOMEBODY   ] *  20;
         ns.violence_level+=crime[CRIME_ATTACKED_MISTAKE ] *  12;
         ns.violence_level+=crime[CRIME_ATTACKED         ] *   4;
         
         /*
          short violence_threshhold;
          if(attitude[VIEW_POLITICALVIOLENCE]+attitude[VIEW_LIBERALCRIMESQUADPOS]<5)violence_threshhold=1;
          else if(attitude[VIEW_POLITICALVIOLENCE]+attitude[VIEW_LIBERALCRIMESQUADPOS]<25)violence_threshhold=2;
          else if(attitude[VIEW_POLITICALVIOLENCE]+attitude[VIEW_LIBERALCRIMESQUADPOS]<45)violence_threshhold=3;
          else if(attitude[VIEW_POLITICALVIOLENCE]+attitude[VIEW_LIBERALCRIMESQUADPOS]<65)violence_threshhold=4;
          else if(attitude[VIEW_POLITICALVIOLENCE]+attitude[VIEW_LIBERALCRIMESQUADPOS]<85)violence_threshhold=5;
          else if(attitude[VIEW_POLITICALVIOLENCE]+attitude[VIEW_LIBERALCRIMESQUADPOS]<105)violence_threshhold=6;
          else if(attitude[VIEW_POLITICALVIOLENCE]+attitude[VIEW_LIBERALCRIMESQUADPOS]<125)violence_threshhold=7;
          else if(attitude[VIEW_POLITICALVIOLENCE]+attitude[VIEW_LIBERALCRIMESQUADPOS]<145)violence_threshhold=8;
          else if(attitude[VIEW_POLITICALVIOLENCE]+attitude[VIEW_LIBERALCRIMESQUADPOS]<165)violence_threshhold=9;
          else if(attitude[VIEW_POLITICALVIOLENCE]+attitude[VIEW_LIBERALCRIMESQUADPOS]<185)violence_threshhold=10;
          else violence_threshhold=50;
          */
         
         //if(ns.violence_level / (ns.politics_level+1) > violence_threshhold)
         //   ns.positive = 0;
         //else ns.positive = 1;
         
         // Add additional priority based on the type of news story
         // and how high profile the LCS is
         switch(ns.type)
         {
            case NEWSSTORY_SQUAD_ESCAPED:
               ns.priority+=10+attitude[VIEW_LIBERALCRIMESQUAD]/3;
               break;
            case NEWSSTORY_SQUAD_FLEDATTACK:
               ns.priority+=15+attitude[VIEW_LIBERALCRIMESQUAD]/3;
               break;
            case NEWSSTORY_SQUAD_DEFENDED:
               ns.priority+=30+attitude[VIEW_LIBERALCRIMESQUAD]/3;
               break;
            case NEWSSTORY_SQUAD_BROKESIEGE:
               ns.priority+=45+attitude[VIEW_LIBERALCRIMESQUAD]/3;
               break;
            case NEWSSTORY_SQUAD_KILLED_SIEGEATTACK:
               ns.priority+=10+attitude[VIEW_LIBERALCRIMESQUAD]/3;
               break;
            case NEWSSTORY_SQUAD_KILLED_SIEGEESCAPE:
               ns.priority+=15+attitude[VIEW_LIBERALCRIMESQUAD]/3;
               break;
            case NEWSSTORY_SQUAD_KILLED_SITE:
               ns.priority+=10+attitude[VIEW_LIBERALCRIMESQUAD]/3;
               break;
            default:
               // Suppress actions at CCS safehouses
               if(ns.loc!=-1 &&
                  location[ns.loc]->renting==RENTING_CCS)
               {
                  ns.priority = 0;
               }
               break;
         }
         
         // Double profile if the squad moved out in full battle colors
         if(ns.claimed==2) ns.priority*=2;
         
         // Modify notability by location
         if(ns.loc!=-1)
         {
            switch(location[ns.loc]->type)
            {
                  // Not even reported
               case SITE_BUSINESS_CRACKHOUSE:
               case SITE_EVIL_SUPERVILLAIN: //Not reported because of reason LCS actions at CCS bases aren't reported, not because of lack of news interest
                  if(ns.type == NEWSSTORY_SQUAD_KILLED_SITE ||
                     ns.type == NEWSSTORY_SQUAD_SITE)
                  {
                     ns.priority = 0;
                     break;
                  }
                  // Nobody cares
               case SITE_RESIDENTIAL_TENEMENT:
                  ns.priority/=8;
                  break;
                  
                  // Normal priority
               case SITE_RESIDENTIAL_SHELTER:
               case SITE_INDUSTRY_WAREHOUSE:
               case SITE_RESIDENTIAL_BOMBSHELTER:
               case SITE_DOWNTOWN:
               case SITE_COMMERCIAL:
               case SITE_UDISTRICT:
               case SITE_OUTOFTOWN:
               case SITE_INDUSTRIAL:
               case SITE_RESIDENTIAL_APARTMENT:
               case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
               case SITE_LABORATORY_COSMETICS:
               case SITE_LABORATORY_GENETIC:
               case SITE_HOSPITAL_CLINIC:
               case SITE_HOSPITAL_UNIVERSITY:
               case SITE_INDUSTRY_SWEATSHOP:
               case SITE_INDUSTRY_POLLUTER:
               case SITE_BUSINESS_PAWNSHOP:
               case SITE_BUSINESS_JUICEBAR:
               case SITE_BUSINESS_CIGARBAR:
               case SITE_BUSINESS_LATTESTAND:
               case SITE_BUSINESS_VEGANCOOP:
               case SITE_BUSINESS_INTERNETCAFE:
               case SITE_BUSINESS_DEPTSTORE:
               case SITE_BUSINESS_HALLOWEEN:
               case SITE_BUSINESS_BARANDGRILL:
               case SITE_BUSINESS_ARMSDEALER:
               case SITE_BUSINESS_CARDEALERSHIP:
               case SITE_OUTDOOR_PUBLICPARK:
               case SITE_OUTDOOR_BUNKER:
               default:
                  break;
                  
                  // WOAH OMG
               case SITE_INDUSTRY_NUCLEAR:
               case SITE_GOVERNMENT_POLICESTATION:
               case SITE_GOVERNMENT_COURTHOUSE:
               case SITE_GOVERNMENT_PRISON:
               case SITE_GOVERNMENT_INTELLIGENCEHQ:
               case SITE_GOVERNMENT_ARMYBASE:
               case SITE_GOVERNMENT_FIRESTATION:
               case SITE_CORPORATE_HEADQUARTERS:
               case SITE_CORPORATE_HOUSE:
               case SITE_MEDIA_AMRADIO:
               case SITE_MEDIA_CABLENEWS:
               case SITE_BUSINESS_BANK:
               case SITE_GOVERNMENT_WHITE_HOUSE:
               case SITE_MEDIA_MOVIES:
                  ns.priority*=2;
                  break;
            }
         }
         
         // Cap news priority, in part so it can't displace major news stories
         if(ns.priority>20000) ns.priority=20000;
         break;
      }
      case NEWSSTORY_KIDNAPREPORT:
         // Kidnappings are higher priority if they're an archconservative or otherwise prominent
         ns.priority=20;
         if(ns.cr->type==CREATURE_CORPORATE_CEO||
            ns.cr->type==CREATURE_RADIOPERSONALITY||
            ns.cr->type==CREATURE_NEWSANCHOR||
            ns.cr->type==CREATURE_SCIENTIST_EMINENT||
            ns.cr->type==CREATURE_POLITICIAN||
            ns.cr->type==CREATURE_TERRAVITAE_LEADER||
            ns.cr->type==CREATURE_JUDGE_CONSERVATIVE) ns.priority=40;
         break;
      case NEWSSTORY_MASSACRE:
         // More people massacred, higher priority (I think; not verified ns.crime[1] is people present)
         ns.priority=10 + ns.crime[1]*5;
         break;
      case NEWSSTORY_CCS_SITE:
      case NEWSSTORY_CCS_KILLED_SITE:
         // CCS actions loosely simulate LCS actions; here it adds some
         // random site crimes to the story and increases the
         // priority accordingly
         ns.crime.push_back(CRIME_BROKEDOWNDOOR);
         ns.priority=1;
         ns.politics_level+=20;
         if(ns.positive==0)
         {
            ns.crime.push_back(CRIME_ATTACKED_MISTAKE);
            ns.priority+=7;
            ns.violence_level+=12;
         }
         ns.crime.push_back(CRIME_ATTACKED);
         ns.priority+=4*(LCSrandom(10)+1);
         ns.violence_level+=LCSrandom(10) *  4;
         if(LCSrandom(endgamestate+1))
         {
            ns.crime.push_back(CRIME_KILLEDSOMEBODY);
            ns.priority+=LCSrandom(10)*30;
            ns.violence_level+=LCSrandom(10) * 20;
         }
         if(LCSrandom(endgamestate+1))
         {
            ns.crime.push_back(CRIME_STOLEGROUND);
            ns.priority+=LCSrandom(10);
         }
         if(!LCSrandom(endgamestate+4))
         {
            ns.crime.push_back(CRIME_BREAK_FACTORY);
            ns.priority+=LCSrandom(10)*2;
            ns.politics_level+=LCSrandom(10) *  10;
         }
         if(LCSrandom(2))
         {
            ns.crime.push_back(CRIME_CARCHASE);
         }
         break;
      case NEWSSTORY_CCS_DEFENDED:
      case NEWSSTORY_CCS_KILLED_SIEGEATTACK:
         ns.priority=40+attitude[VIEW_LIBERALCRIMESQUAD]/3;
         break;
      case NEWSSTORY_TV_LEADER_KILLED:
         ns.priority = 100 + attitude[VIEW_TERRAVITAE];
   }
}



/* news - show major news story */
void displaystory(newsstoryst &ns,bool liberalguardian,int header)
{
    music.play(MUSIC_NEWSPAPER);
    int it2;
    erase();
    preparepage(ns,liberalguardian);
    
    char story[5000];
    short storyx_s[25];
    short storyx_e[25];
    for(it2=0;it2<25;it2++) storyx_s[it2]=1;
    for(it2=0;it2<25;it2++) storyx_e[it2]=78;
    displayads(ns,liberalguardian,storyx_s,storyx_e,it2);
    
    int moviechance = 0, moviegenre = -1, movieprotagonist = -1, moviesetting = -1, moviealign = 0, cleararmies = 0;
    
 
    
    
    const char *city;
    if(multipleCityMode && ns.loc != -1)
    {
        Location * ns_site = find_site_in_city(location[ns.loc]->city, -1);
        switch(ns_site->type)
        {
            case SITE_CITY_MOBILE: city =  "Mobile, AL"; break;
            case SITE_CITY_ANCHORAGE: city =  "Anchorage, AK"; break;
            case SITE_CITY_LITTLE_ROCK: city =  "Little Rock, AR"; break;
            case SITE_CITY_PHOENIX: city =  "Phoenix, AZ"; break;
            case SITE_CITY_LOS_ANGELES: city =  "Los Angeles, CA"; break;
            case SITE_CITY_DENVER: city =  "Denver, CO"; break;
            case SITE_CITY_NEW_HAVEN: city =  "New Haven, CT"; break;
            case SITE_CITY_WILMINGTON: city =  "Wilmington, DE"; break;
            case SITE_CITY_MIAMI: city =  "Maimi, FL"; break;
            case SITE_CITY_ATLANTA: city =  "Atlanta, GA"; break;
            case SITE_CITY_HONOLULU: city =  "Honolulu, HI"; break;
            case SITE_CITY_BOISE: city =  "Boise, ID"; break;
            case SITE_CITY_CHICAGO: city =  "Chicago, IL"; break;
            case SITE_CITY_INDIANAPOLIS: city =  "Indianapolis, IN"; break;
            case SITE_CITY_DES_MOINES: city =  "Des Moines, IA"; break;
            case SITE_CITY_WICHITA: city =  "Witchita, KS"; break;
            case SITE_CITY_LOUISVILLE: city =  "Kentucky, KY"; break;
            case SITE_CITY_NEW_ORLEANS: city =  "New Orleans, LA"; break;
            case SITE_CITY_AUGUSTA: city =  "Augusta, ME"; break;
            case SITE_CITY_BALTIMORE: city =  "Baltimore, MD"; break;
            case SITE_CITY_BOSTON: city =  "Boston, MA"; break;
            case SITE_CITY_SAINT_LOUIS: city =  "Saint Louis, MO"; break;
            case SITE_CITY_DETROIT: city =  "Detroit, MI"; break;
            case SITE_CITY_MINNEAPOLIS: city =  "Minneapolis, MN"; break;
            case SITE_CITY_JACKSON: city =  "Jackson, MS"; break;
            case SITE_CITY_HELENA: city =  "Helena, MT"; break;
            case SITE_CITY_LINCOLN: city =  "Lincoln, NE"; break;
            case SITE_CITY_LAS_VEGAS: city =  "Las Vegas, NV"; break;
            case SITE_CITY_CONCORD: city =  "Concord, NH"; break;
            case SITE_CITY_ALBUQUERQUE: city =  "Albuquerque, NM"; break;
            case SITE_CITY_NEW_YORK: city =  "New York City, NY"; break;
            case SITE_CITY_CHARLOTTE: city =  "Charlotte, NC"; break;
            case SITE_CITY_BISMARCK: city =  "Bismarck, ND"; break;
            case SITE_CITY_CINCINNATI: city =  "Cincinnati, OH"; break;
            case SITE_CITY_OKLAHOMA: city =  "Oklahoma City, OK"; break;
            case SITE_CITY_PORTLAND: city =  "Portland, OR"; break;
            case SITE_CITY_PHILADELPHIA: city =  "Philadelphia, PA"; break;
            case SITE_CITY_PROVIDENCE: city =  "Providence, RI"; break;
            case SITE_CITY_CHARLESTON: city =  "Charleston, SC"; break;
            case SITE_CITY_SIOUX_FALLS: city =  "Sioux Falls, SD"; break;
            case SITE_CITY_MEMPHIS: city =  "Memphis, TN"; break;
            case SITE_CITY_HOUSTON: city =  "Houston, TX"; break;
            case SITE_CITY_SALT_LAKE: city =  "Salt Lake City, UT"; break;
            case SITE_CITY_BURLINGTON: city =  "Burlington, VT"; break;
            case SITE_CITY_SEATTLE: city =  "Seattle, WA"; break;
            case SITE_CITY_MORGANTOWN: city =  "Morgantown, WV"; break;
            case SITE_CITY_MILWAUKEE: city =  "Milwaukee, WI"; break;
            case SITE_CITY_CASPER: city =  "Casper, WY"; break;
            case SITE_CITY_PAGO_PAGO: city =  "Pago Pago, AS"; break;
            case SITE_CITY_DEDEDO: city =  "Dededo, GU"; break;
            case SITE_CITY_SAIPAN: city =  "Saipan, MP"; break;
            case SITE_CITY_SAN_JUAN: city =  "San Juan, PR"; break;
            case SITE_CITY_CHARLOTTE_AMALIE: city =  "Charlotte Amalie, VI"; break;
            case SITE_CITY_WASHINGTON_DC: city =  "Washington, DC"; break;
            case SITE_CITY_NOCITY: city =  "Rural America"; break;
                
            default: city = lcityname; break;
        }
    }
    else city = lcityname;
    
    switch(ns.type)
    {
        case NEWSSTORY_MAJOREVENT:
            displaymajoreventstory(ns,story,storyx_s,storyx_e);
            break;
        case NEWSSTORY_CCS_NOBACKERS:
        case NEWSSTORY_CCS_DEFEATED:
        case NEWSSTORY_SQUAD_SITE:
        case NEWSSTORY_SQUAD_ESCAPED:
        case NEWSSTORY_SQUAD_FLEDATTACK:
        case NEWSSTORY_SQUAD_DEFENDED:
        case NEWSSTORY_SQUAD_BROKESIEGE:
        case NEWSSTORY_SQUAD_KILLED_SIEGEATTACK:
        case NEWSSTORY_SQUAD_KILLED_SIEGEESCAPE:
        case NEWSSTORY_SQUAD_KILLED_SITE:
        case NEWSSTORY_CCS_SITE:
        case NEWSSTORY_CCS_KILLED_SITE:
        case NEWSSTORY_CARTHEFT:
        case NEWSSTORY_NUDITYARREST:
        case NEWSSTORY_WANTEDARREST:
        case NEWSSTORY_DRUGARREST:
        case NEWSSTORY_GRAFFITIARREST:
        case NEWSSTORY_BURIALARREST:
        case NEWSSTORY_ATHLETICARREST:
        case NEWSSTORY_JOGGERSFINDDEATH:
        case NEWSSTORY_CIVILWAR_STARTED:
        case NEWSSTORY_CIVILWAR_ARMYVANQUISHED:
        case NEWSSTORY_CIVILWAR_CITYCAPTURED:
        case NEWSSTORY_CIVILWAR_BATTLE:
        {
            int y=2;
            if((!liberalguardian&&ns.page==1)||(liberalguardian&&ns.guardianpage==1))
            {
                y=21;
                
                displaystoryheader(ns,liberalguardian,y,header);
            }
            
            strcpy(story,city);
            strcat(story," - ");
            
            switch(ns.type)
            {
                case NEWSSTORY_CCS_NOBACKERS:
                    strcat(story,"The FBI investigation into the Conservative Crime Squad's government connections has led to the arrest of more than ");
                    strcat(story,"a dozen elected officials and revealed extensive corruption in law enforcement.");
                    strcat(story,"&r");
                    strcat(story,"  \"The uphevals in the police force, and arrest of corrupt officials, are only the beginning,\" FBI Chief ");
                    strcat(story,"Roberta T. Malton said during a news conference.  \"A major focus ");
                    strcat(story,"of our efforts will be on the complete destruction of the Conservative Crime Squad. Within six months, we'll have their ");
                    strcat(story,"entire leadership, dead or alive. I personally guarantee it.\"");
                    strcat(story,"&r");
                    moviechance = 100;
                    moviegenre = GENRE_SPY;
                    movieprotagonist = VIEW_POLICEBEHAVIOR;
                    moviesetting = VIEW_ELECTIONS;
                    moviealign = ALIGN_LIBERAL;
                    break;
                case NEWSSTORY_CCS_DEFEATED:
                    strcat(story,"An elite FBI force conducted simultaneous ");
                    strcat(story,"raids on several suspected Conservative Crime Squad safehouses in the early hours. Despite resistance from ");
                    strcat(story,"CCS terrorists armed with automatic weapons and body armor, no FBI agents were killed in the raids, and all ");
                    strcat(story,"three raids were successful. Seventeen suspects were killed in the fighting, and twenty-three are ");
                    strcat(story,"now in custody.");
                    strcat(story,"&r");
                    strcat(story,"  The Conservative Crime Squad fell on hard times when the alternative newspaper Liberal Guardian published ");
                    strcat(story,"1147 pages of documents showing extensive government support for the group. The ensuing scandal ");
                    strcat(story,"led to the arrest of twenty-five members of Congress, as well as several leadership figures in the ");
                    strcat(story,"Conservative Party's National Committee.");
                    strcat(story,"&r");
                    strcat(story,"  \"I want parents to rest easy tonight,\" FBI Chief ");
                    strcat(story,"Roberta T. Malton said during a news conference to announce the raids.  \"You don't need the Liberal Crime Squad ");
                    strcat(story,"to protect you. The Government can handle it.\"");
                    strcat(story,"&r");
                    moviechance = 100;
                    moviegenre = GENRE_ACTION;
                    movieprotagonist = VIEW_POLICEBEHAVIOR;
                    moviesetting = VIEW_LIBERALCRIMESQUADPOS;
                    moviealign = ALIGN_MODERATE;
                    break;
                case NEWSSTORY_WANTEDARREST:
                case NEWSSTORY_GRAFFITIARREST:
                {
                    int crime[CRIMENUM];
                    std::memset(crime,0,sizeof(int)*CRIMENUM);
                    for(int c=0;c<len(ns.crime);c++)
                        crime[ns.crime[c]]++;
                    if(crime[CRIME_KILLEDSOMEBODY]>1)
                    {
                        if(crime[CRIME_KILLEDSOMEBODY]==2)
                            strcat(story,"Two");
                        else
                            strcat(story,"Several");
                        strcat(story," police officers were");
                    }
                    else strcat(story,"A police officer was");
                    strcat(story," killed in the line of duty yesterday, ");
                    strcat(story,"according to a spokesperson from the police department.");
                    strcat(story,"&r");
                    strcat(story,"  A suspect, identified only as a member of the ");
                    strcat(story,"radical political group known as the Liberal Crime Squad, is believed to have killed ");
                    if(crime[CRIME_KILLEDSOMEBODY]>1)
                    {
                        strcat(story,crime[CRIME_KILLEDSOMEBODY]);
                        strcat(story," officers ");
                    }
                    else strcat(story,"the police officer ");
                    strcat(story," while they were attempting to perform an arrest.  ");
                    strcat(story,"The names of the officers have not been released pending notification of their families.");
                    strcat(story,"&r");
                    moviechance = crime[CRIME_KILLEDSOMEBODY] * 5;
                    moviegenre = GENRE_MYSTERY;
                    movieprotagonist = VIEW_POLICEBEHAVIOR;
                    moviesetting = VIEW_LIBERALCRIMESQUAD;
                    moviealign = (attitude[VIEW_LIBERALCRIMESQUADPOS] - 50) / 25;
                    break;
                }
                case NEWSSTORY_NUDITYARREST:
                case NEWSSTORY_CARTHEFT:
                case NEWSSTORY_DRUGARREST:
                case NEWSSTORY_BURIALARREST:
                case NEWSSTORY_ATHLETICARREST:
                {
                    int crime[CRIMENUM];
                    std::memset(crime,0,sizeof(int)*CRIMENUM);
                    for(int c=0;c<len(ns.crime);c++)
                        crime[ns.crime[c]]++;
                    strcat(story,"A routine arrest went horribly wrong yesterday, ");
                    strcat(story,"according to a spokesperson from the police department.");
                    strcat(story,"&r");
                    strcat(story,"  A suspect, whose identity is unclear, ");
                    strcat(story,"killed ");
                    if(crime[CRIME_KILLEDSOMEBODY]>1)
                    {
                        strcat(story,crime[CRIME_KILLEDSOMEBODY]);
                        strcat(story," police officers that were");
                    }
                    else strcat(story,"a police officer that was");
                    strcat(story," attempting to perform an arrest.  ");
                    if(ns.type==NEWSSTORY_NUDITYARREST)
                        strcat(story,"The incident apparently occurred as a response to a public nudity complaint.  ");
                    else if(ns.type==NEWSSTORY_DRUGARREST)
                        strcat(story,"The suspect was allegedly selling \"pot brownies\".  ");
                    else if(ns.type==NEWSSTORY_BURIALARREST)
                    {
                        strcat(story,"A passerby allegedly called the authorities after seeing the suspect dragging what ");
                        strcat(story,"appeared to be a corpse through an empty lot.  ");
                    }
                    else if (ns.type == NEWSSTORY_CARTHEFT)
                        strcat(story,"A passerby had allegedly spotted the suspect committing a car theft.  ");
                    else //Athletic arrest
                        strcat(story,"The suspect was allegedly committing sexual athletic indecency. ");
                    
                    if(crime[CRIME_KILLEDSOMEBODY]>1)
                        strcat(story,"The names of the officers have not been released pending notification of their families.");
                    else strcat(story,"The name of the officer has not been released pending notification of the officer's family.");
                    strcat(story,"&r");
                    moviechance = crime[CRIME_KILLEDSOMEBODY] * 5;
                    moviegenre = GENRE_MYSTERY;
                    movieprotagonist = VIEW_POLICEBEHAVIOR;
                    moviesetting = VIEW_LIBERALCRIMESQUAD;
                    moviealign = (attitude[VIEW_LIBERALCRIMESQUADPOS] - 50) / 25;
                    break;
                }
                case NEWSSTORY_JOGGERSFINDDEATH:
                {
                    int crime[CRIMENUM];
                    std::memset(crime,0,sizeof(int)*CRIMENUM);
                    for(int c=0;c<len(ns.crime);c++)
                        crime[ns.crime[c]]++;
                    strcat(story, "A violent struggle between a street gang and local, ");
                    strcat(story, "joggers erupted yesterday, according to a spokesperson ");
                    strcat(story, "from the police department. ");
                    if (lcscherrybusted)
                        strcat(story, "\"We believe that the athletes may have been members of the Liberal Crime Squad,\" ");
                    else
                        strcat(story, "\"The identities of the athletes and unclear, and they did not stick around,\" ");
                    strcat(story, "said the police chief.");
                    moviechance = crime[CRIME_KILLEDSOMEBODY] * 5;
                    moviegenre = GENRE_NOIR;
                    movieprotagonist = VIEW_ATHLETICS;
                    moviesetting = -1;
                    moviealign = ALIGN_LIBERAL + lcscherrybusted;
                    break;
                }
                case NEWSSTORY_SQUAD_ESCAPED:
                    strcat(story,"Members of the Liberal Crime Squad ");
                    strcat(story,"escaped from a police siege yesterday, according ");
                    if(!liberalguardian)strcat(story,"to a spokesperson from the police department.");
                    else strcat(story,"to a Liberal Crime Squad spokesperson.");
                    strcat(story,"&r");
                    moviechance = 10;
                    moviegenre = GENRE_ACTION;
                    movieprotagonist = VIEW_POLICEBEHAVIOR;
                    moviesetting = VIEW_LIBERALCRIMESQUAD;
                    moviealign = (attitude[VIEW_LIBERALCRIMESQUADPOS] - 50) / 25;
                    break;
                case NEWSSTORY_SQUAD_FLEDATTACK:
                    strcat(story,"Members of the Liberal Crime Squad ");
                    strcat(story,"escaped from police officers during a raid yesterday, according ");
                    if(!liberalguardian)strcat(story,"to a spokesperson from the police department.");
                    else strcat(story,"to a Liberal Crime Squad spokesperson.");
                    strcat(story,"&r");
                    moviechance = 10;
                    moviegenre = GENRE_ACTION;
                    movieprotagonist = VIEW_POLICEBEHAVIOR;
                    moviesetting = VIEW_LIBERALCRIMESQUAD;
                    moviealign = (attitude[VIEW_LIBERALCRIMESQUADPOS] - 50) / 25;
                    break;
                case NEWSSTORY_SQUAD_DEFENDED:
                    strcat(story,"Members of the Liberal Crime Squad ");
                    strcat(story,"fought off a police raid yesterday, according ");
                    if(!liberalguardian)strcat(story,"to a spokesperson from the police department.");
                    else strcat(story,"to a Liberal Crime Squad spokesperson.");
                    strcat(story,"&r");
                    moviechance = 25;
                    moviegenre = GENRE_ACTION;
                    movieprotagonist = VIEW_POLICEBEHAVIOR;
                    moviesetting = VIEW_LIBERALCRIMESQUAD;
                    moviealign = (attitude[VIEW_LIBERALCRIMESQUADPOS] - 30) / 25;
                    break;
                case NEWSSTORY_SQUAD_BROKESIEGE:
                    strcat(story,"Members of the Liberal Crime Squad ");
                    strcat(story,"violently broke a police siege yesterday, according ");
                    if(!liberalguardian)strcat(story,"to a spokesperson from the police department.");
                    else strcat(story,"to a Liberal Crime Squad spokesperson.");
                    strcat(story,"&r");
                    moviechance = 25;
                    moviegenre = GENRE_ACTION;
                    movieprotagonist = VIEW_POLICEBEHAVIOR;
                    moviesetting = VIEW_LIBERALCRIMESQUAD;
                    moviealign = (attitude[VIEW_LIBERALCRIMESQUADPOS] - 50) / 25;
                    break;
                case NEWSSTORY_SQUAD_KILLED_SIEGEATTACK:
                    strcat(story,"Members of the Liberal Crime Squad were ");
                    if(!liberalguardian)
                    {
                        strcat(story,"slain during a police raid yesterday, according ");
                        strcat(story,"to a spokesperson from the police department.");
                    }
                    else
                    {
                        strcat(story,"murdered during a police raid yesterday, according ");
                        strcat(story,"to a Liberal Crime Squad spokesperson.");
                    }
                    strcat(story,"&r");
                    moviechance = 15;
                    moviegenre = GENRE_ACTION;
                    movieprotagonist = VIEW_POLICEBEHAVIOR;
                    moviesetting = VIEW_LIBERALCRIMESQUAD;
                    moviealign = (attitude[VIEW_LIBERALCRIMESQUADPOS] - 70) / 25;
                    break;
                case NEWSSTORY_SQUAD_KILLED_SIEGEESCAPE:
                    strcat(story,"Members of the Liberal Crime Squad were ");
                    if(!liberalguardian)
                    {
                        strcat(story,"slain trying to escape from a police siege yesterday, according ");
                        strcat(story,"to a spokesperson from the police department.");
                    }
                    else
                    {
                        strcat(story,"murdered trying to escape from a police siege yesterday, according ");
                        strcat(story,"to a Liberal Crime Squad spokesperson.");
                    }
                    strcat(story,"&r");
                    moviechance = 10;
                    moviegenre = GENRE_ACTION;
                    movieprotagonist = VIEW_POLICEBEHAVIOR;
                    moviesetting = VIEW_LIBERALCRIMESQUAD;
                    moviealign = (attitude[VIEW_LIBERALCRIMESQUADPOS] - 70) / 25;
                    break;
                case NEWSSTORY_CIVILWAR_STARTED:
                    strcat(story, "President ");
                    strcat(story, execname[0]);
                    strcat(story, " has declared a state of super-emergency, officially recognizing that the United States is now fighting a civil war. At this time, no fewer than ");
                    strcat(story, tostring(long(revolutionary_armies.size())).c_str());
                    strcat(story, " factions are currently recognized. Among them are the ");
                    for (int a = 0; a < revolutionary_armies.size(); a++)
                    {
                        strcat(story, revolutionary_armies[a]->Name);
                        if (a < (revolutionary_armies.size() - 2))
                            strcat(story, ", ");
                        else if (a < (revolutionary_armies.size() - 1))
                            strcat(story, ", and ");
                        else
                            strcat(story, ".");
                    }
                    break;
                case NEWSSTORY_CIVILWAR_BATTLE:
                    strcat(story, ns.AttackerArmyName);
                    switch (ns.positive)
                    {
                        case -2: strcat(story, " has suffered a decisive defeat at the hands of "); break;
                        case -1: strcat(story, " has lost a minor battle against "); break;
                        case 0: strcat(story, " has reached a bloody stalemate with "); break;
                        case 1: strcat(story, " has made minor gains against "); break;
                        case 2: strcat(story, " has won a decisive victory over "); break;
                    }
                    strcat(story, ns.DefenderArmyName);
                    strcat(story, ". According to sources, ");
                    if (ns.politics_level)
                    {
                        sprintf(story, "%s%d", story, ns.violence_level);
                        strcat(story, "% of America's land has changed hands.");
                    }
                    else
                        strcat(story, "no territory changed hands, but casualties are significant.");
                    break;
                case NEWSSTORY_CIVILWAR_CITYCAPTURED:
                    strcat(story, "In days of brutal fighting, ");
                    strcat(story, ns.AttackerArmyName);
                    strcat(story, " has captured the city of ");
                    strcat(story, location[ns.loc]->name);
                    strcat(story, " from ");
                    strcat(story, ns.DefenderArmyName);
                    strcat(story, ". According to sources, ");
                    strcat(story, ns.AttackerArmyName);
                    strcat(story, " has already begun repurposing law enforcement and local military facilities to suit its needs, while terrorist actions and mop-up remain in the background.");
                    break;
                case NEWSSTORY_CIVILWAR_ARMYVANQUISHED:
                    strcat(story, ns.DefenderArmyName);
                    strcat(story, " has been completely destroyed and its leadership executed by ");
                    strcat(story, ns.AttackerArmyName);
                    strcat(story, ". Any hope its supporters had for their cause is lost. Many have now gone into hiding, fearing the imminent final solution.");
                    cleararmies = 1;
                    break;
                default:
                {
                    bool ccs=0;
                    if(ns.type==NEWSSTORY_CCS_KILLED_SITE||ns.type==NEWSSTORY_CCS_SITE)ccs=1;
                    
                    squadstory_text_opening(ns,liberalguardian,ccs,story);
                    
                    int crime[CRIMENUM];
                    memset(crime,0,sizeof(int)*CRIMENUM);
                    int typesum=0;
                    for(int c=0;c<len(ns.crime);c++)
                    {
                        // Count crimes of each type
                        crime[ns.crime[c]]++;
                        
                        // Special crimes are described at the start or end of the article;
                        // others should be recorded in the body
                        if(ns.crime[c]==CRIME_HOUSE_PHOTOS) continue;
                        if(ns.crime[c]==CRIME_CORP_FILES) continue;
                        if(ns.crime[c]==CRIME_SHUTDOWNREACTOR) continue;
                        if(ns.crime[c]==CRIME_BANKVAULTROBBERY) continue;
                        if(ns.crime[c]==CRIME_BANKSTICKUP) continue;
                        if(ns.crime[c]==CRIME_POLICE_LOCKUP) continue;
                        if(ns.crime[c]==CRIME_COURTHOUSE_LOCKUP) continue;
                        if(ns.crime[c]==CRIME_PRISON_RELEASE) continue;
                        if(ns.crime[c]==CRIME_JURYTAMPERING) continue;
                        if(ns.crime[c]==CRIME_HACK_INTEL) continue;
                        if(ns.crime[c]==CRIME_ARMORY) continue;
                        if(ns.crime[c]==CRIME_HOUSE_PHOTOS) continue;
                        if(ns.crime[c]==CRIME_CORP_FILES) continue;
                        if(ns.crime[c]==CRIME_CARCHASE) continue;
                        if(ns.crime[c]==CRIME_CARCRASH) continue;
                        if(ns.crime[c]==CRIME_FOOTCHASE) continue;
                        //if(ns.crime[c]==CRIME_TAGGING) continue;
                        if(crime[ns.crime[c]]==1) typesum++;
                    }
                    
                    if(crime[CRIME_SHUTDOWNREACTOR])
                    {
                        if(law[LAW_NUCLEARPOWER]==2)
                        {
                            if(!liberalguardian)
                            {
                                strcat(story,"  According to sources that were at the scene, ");
                                strcat(story,"the Liberal Crime Squad contaminated the state's water supply");
                                strcat(story,"yesterday by tampering with equipment on the site.");
                                strcat(story,"&r");
                            }
                            else
                            {
                                strcat(story,"  The Liberal Crime Squad tampered with the state's water supply yesterday, ");
                                strcat(story,"demonstrating the extreme dangers of Nuclear Waste. ");
                                strcat(story,"&r");
                            }
                        }
                        else
                        {
                            if(!liberalguardian)
                            {
                                strcat(story,"  According to sources that were at the scene, ");
                                strcat(story,"the Liberal Crime Squad nearly caused a catastrophic meltdown of the nuclear ");
                                strcat(story,"reactor.");
                                strcat(story,"&r");
                            }
                            else
                            {
                                strcat(story,"  The Liberal Crime Squad brought the reactor to the verge of a nuclear meltdown, ");
                                strcat(story,"demonstrating the extreme vulnerability and danger of Nuclear Power Plants. ");
                                strcat(story,"&r");
                            }
                        }
                    }
                    if(crime[CRIME_POLICE_LOCKUP])
                    {
                        if(!liberalguardian)
                        {
                            strcat(story,"  According to sources that were at the scene, ");
                            strcat(story,"the Liberal Crime Squad allegedly freed or attempted to free prisoners from the police lockup.");
                            strcat(story,"&r");
                        }
                        else
                        {
                            strcat(story,"  The Liberal Crime Squad attempted to rescue innocent people from the police lockup, ");
                            strcat(story,"saving them from torture and brutality at the hands of Conservative police interrogators.");
                            strcat(story,"&r");
                        }
                    }
                    if(crime[CRIME_BANKVAULTROBBERY])
                    {
                        if(!liberalguardian)
                        {
                            strcat(story,"  According to sources that were at the scene, ");
                            strcat(story,"the Liberal Crime Squad opened the bank vault, which held more than $100,000 at the time.");
                            strcat(story,"&r");
                        }
                        else
                        {
                            strcat(story,"  The Liberal Crime Squad opened the bank vault, ");
                            strcat(story,"showing the triumph of Liberal ideals over Conservative economics.");
                            strcat(story,"&r");
                        }
                    }
                    else if(crime[CRIME_BANKSTICKUP])
                    {
                        if(!liberalguardian)
                        {
                            strcat(story,"  According to sources that were at the scene, ");
                            strcat(story,"the Liberal Crime Squad threatened innocent bystanders in order to rob the bank vault.");
                            strcat(story,"&r");
                        }
                        else
                        {
                            strcat(story,"  The Liberal Crime Squad demanded access to the bank vault, ");
                            strcat(story,"hoping to acquire the resources to overcome evil.");
                            strcat(story,"&r");
                        }
                    }
                    if(crime[CRIME_COURTHOUSE_LOCKUP])
                    {
                        if(!liberalguardian)
                        {
                            strcat(story,"  According to sources that were at the scene, ");
                            strcat(story,"the Liberal Crime Squad allegedly freed or attempted to free prisoners from the courthouse lockup.");
                            strcat(story,"&r");
                        }
                        else
                        {
                            strcat(story,"  The Liberal Crime Squad attempted to rescue innocent people from the courthouse lockup, ");
                            strcat(story,"saving them from the highly corrupt Conservative justice system.");
                            strcat(story,"&r");
                        }
                    }
                    if(crime[CRIME_PRISON_RELEASE])
                    {
                        if(!liberalguardian)
                        {
                            strcat(story,"  According to sources that were at the scene, ");
                            strcat(story,"the Liberal Crime Squad allegedly freed prisoners while in the facility.");
                            strcat(story,"&r");
                        }
                        else
                        {
                            strcat(story,"  The Liberal Crime Squad attempted to rescue innocent people from the abusive Conservative conditions ");
                            strcat(story,"at the prison.");
                            strcat(story,"&r");
                        }
                    }
                    if(crime[CRIME_JURYTAMPERING])
                    {
                        if(!liberalguardian)
                        {
                            strcat(story,"  According to police sources that were at the scene, ");
                            strcat(story,"the Liberal Crime Squad allegedly violated the sacred ");
                            strcat(story,"trust and attempted to influence a jury.");
                            strcat(story,"&r");
                        }
                        else
                        {
                            strcat(story,"  The Liberal Crime Squad has apologized over reports that the operation ");
                            strcat(story,"may have interfered with jury deliberations.");
                            strcat(story,"&r");
                        }
                    }
                    if(crime[CRIME_HACK_INTEL])
                    {
                        if(!liberalguardian)
                        {
                            strcat(story,"  According to police sources that were at the scene, ");
                            strcat(story,"intelligence officials seemed very nervous about something.");
                            strcat(story,"&r");
                        }
                        else
                        {
                            strcat(story,"  Liberal Crime Squad computer specialists worked to liberate information from CIA computers.");
                            strcat(story,"&r");
                        }
                    }
                    if(crime[CRIME_ARMORY])
                    {
                        if(!liberalguardian)
                        {
                            strcat(story,"  According to sources, ");
                            strcat(story,"the Liberal Crime Squad attempted to break into the armory.");
                            strcat(story,"&r");
                        }
                        else
                        {
                            strcat(story,"  Liberal Crime Squad infiltration specialists worked to liberate weapons from the oppressors.");
                            strcat(story,"&r");
                        }
                    }
                    if(crime[CRIME_HOUSE_PHOTOS])
                    {
                        if(!liberalguardian)
                        {
                            strcat(story,"  According to police sources that were at the scene, ");
                            strcat(story,"the owner of the house seemed very frantic about some missing property.");
                            strcat(story,"&r");
                        }
                        else
                        {
                            strcat(story,"  The Liberal Crime Squad was attempting to uncover the CEO's Conservative corruption.");
                            strcat(story,"&r");
                        }
                    }
                    if(crime[CRIME_CORP_FILES])
                    {
                        if(!liberalguardian)
                        {
                            strcat(story,"  According to police sources that were at the scene, ");
                            strcat(story,"executives on the scene seemed very nervous about something.");
                            strcat(story,"&r");
                        }
                        else
                        {
                            strcat(story,"  The Liberal Crime Squad was attempting to uncover the company's Conservative corruption.");
                            strcat(story,"&r");
                        }
                    }
                    
                    
                    //Terra Vitae crimes
                    if (crime[CRIME_CHURCH_FILES])
                    {
                        if(!liberalguardian)
                        {
                            strcat(story,"  According to police sources that were at the scene, ");
                            strcat(story,"church officials were very nervous about something.");
                            strcat(story,"&r");
                        }
                        else
                        {
                            strcat(story,"  The Liberal Crime Squad was attempting to expose corruption and hypocricy of religious leaders.");
                            strcat(story,"&r");
                        }
                    }
                    if (crime[CRIME_DISRUPT_WEDDING])
                    {
                        offended_church++;
                        faction_army_weakening(SIEGE_CHURCH, 1);
                        if(!liberalguardian)
                        {
                            strcat(story,"  According to witnesses, ");
                            strcat(story,"the LCS attack disrupted a wedding in progress.");
                            strcat(story,"&r");
                        }
                        else
                        {
                            strcat(story,"  The Liberal Crime Squad gallantly endeavored to save a traditional marriage from turning to sex-slavery.");
                            strcat(story,"&r");
                        }
                    }
                    if (crime[CRIME_MAFIA_PHOTOS])
                    {
                        if(!liberalguardian)
                        {
                            strcat(story," The Don and his Family seemed more secretive even than usual.");
                            strcat(story,"&r");
                        }
                        else
                        {
                            strcat(story,"  The Liberal Crime Squad attempted to liberate evidence of political corruption at the Don's hands.");
                            strcat(story,"&r");
                        }
                    }
                    if (crime[CRIME_SAVE_TREES])
                    {
                        if ((law[LAW_BIODIVERSITY] == -2) && !liberalguardian)
                            strcat(story," The LCS was trying to preserve obsolete life-forms, standing in the way of humanity's progress.");
                        else if (!liberalguardian)
                            strcat(story," The LCS engaged in vandalism of forestry equipment trying to save rare trees.");
                        else
                            strcat(story," The LCS was desperately trying to protect an endangered species from extinction before it is too late.");
                        
                        strcat(story,"&r");
                    }
                    
                    
                    if(liberalguardian&&!ccs)
                    {
                        if(crime[CRIME_ATTACKED_MISTAKE]) typesum--;
                        if(crime[CRIME_KILLEDSOMEBODY]) typesum--;
                    }
                    
                    if(typesum>0)
                    {
                        if(typesum>0)
                        {
                            if(!ccs)
                            {
                                if(!liberalguardian)
                                {
                                    strcat(story,"  Further details are sketchy, but police sources suggest that the LCS ");
                                    strcat(story,"engaged in ");
                                }
                                else
                                {
                                    strcat(story,"  The Liberal Crime Squad ");
                                }
                            }
                            else
                            {
                                strcat(story,"  Further details are sketchy, but police sources suggest that the CCS ");
                                strcat(story,"engaged in ");
                            }
                            if(crime[CRIME_ARSON])
                            {
                                if(!liberalguardian||ccs)
                                {
                                    strcat(story,"arson");
                                }
                                else
                                {
                                    strcat(story,"set fire to Conservative property");
                                }
                                
                                if(typesum>=3)strcat(story,", ");
                                else if(typesum==2)strcat(story," and ");
                                typesum--;
                            }
                            if(!liberalguardian||ccs)
                            {
                                if(crime[CRIME_KILLEDSOMEBODY])
                                {
                                    strcat(story,"murder");
                                    if(typesum>=3)strcat(story,", ");
                                    else if(typesum==2)strcat(story," and ");
                                    typesum--;
                                }
                                if(crime[CRIME_ATTACKED_MISTAKE])
                                {
                                    strcat(story,"violence");
                                    if(typesum>=3)strcat(story,", ");
                                    else if(typesum==2)strcat(story," and ");
                                    typesum--;
                                }
                                if(crime[CRIME_ATTACKED])
                                {
                                    if(crime[CRIME_ATTACKED_MISTAKE])strcat(story,"more violence");
                                    else strcat(story,"violence");
                                    if(typesum>=3)strcat(story,", ");
                                    else if(typesum==2)strcat(story," and ");
                                    typesum--;
                                }
                            }
                            else
                            {
                                if(crime[CRIME_ATTACKED])
                                {
                                    strcat(story,"engaged in combat with Conservative forces");
                                    if(typesum>=3)strcat(story,", ");
                                    else if(typesum==2)strcat(story," and ");
                                    typesum--;
                                }
                            }
                            if(crime[CRIME_STOLEGROUND]||crime[CRIME_BANKTELLERROBBERY])
                            {
                                if(!liberalguardian||ccs)
                                {
                                    strcat(story,"theft");
                                }
                                else
                                {
                                    strcat(story,"liberated enemy resources");
                                }
                                if(typesum>=3)strcat(story,", ");
                                else if(typesum==2)strcat(story," and ");
                                typesum--;
                            }
                            if(crime[CRIME_FREE_RABBITS]||crime[CRIME_FREE_BEASTS])
                            {
                                if(!liberalguardian)
                                {
                                    strcat(story,"tampering with lab animals");
                                }
                                else
                                {
                                    strcat(story,"liberated abused animals");
                                }
                                
                                if(typesum>=3)strcat(story,", ");
                                else if(typesum==2)strcat(story," and ");
                                typesum--;
                            }
                            if(crime[CRIME_BREAK_SWEATSHOP]||crime[CRIME_BREAK_FACTORY]||crime[CRIME_VANDALISM])
                            {
                                if(!liberalguardian||ccs)
                                {
                                    strcat(story,"destruction of private property");
                                }
                                else
                                {
                                    strcat(story,"damaged enemy infrastructure");
                                }
                                
                                if(typesum>=3)strcat(story,", ");
                                else if(typesum==2)strcat(story," and ");
                                typesum--;
                            }
                            if(crime[CRIME_TAGGING])
                            {
                                if(!liberalguardian||ccs)
                                {
                                    strcat(story,"vandalism");
                                }
                                else
                                {
                                    strcat(story,"marked the site for Liberation");
                                }
                                
                                if(typesum>=3)strcat(story,", ");
                                else if(typesum==2)strcat(story," and ");
                                typesum--;
                            }
                            if(crime[CRIME_BROKEDOWNDOOR])
                            {
                                if(!liberalguardian||ccs)
                                {
                                    strcat(story,"breaking and entering");
                                }
                                else
                                {
                                    strcat(story,"broke down doors");
                                }
                                
                                if(typesum>=3)strcat(story,", ");
                                else if(typesum==2)strcat(story," and ");
                                typesum--;
                            }
                            if(crime[CRIME_UNLOCKEDDOOR])
                            {
                                if(!liberalguardian||ccs)
                                {
                                    strcat(story,"unlawful entry");
                                }
                                else
                                {
                                    strcat(story,"picked locks");
                                }
                                
                                if(typesum>=3)strcat(story,", ");
                                else if(typesum==2)strcat(story," and ");
                                typesum--;
                            }
                            strcat(story,".");
                        }
                        strcat(story,"&r");
                    }
                    
                    if(crime[CRIME_CARCHASE])
                    {
                        if(!liberalguardian||ccs)
                        {
                            strcat(story,"  It is known that there was a high-speed chase ");
                            strcat(story,"following the incident.  ");
                        }
                        else
                        {
                            strcat(story,"  Conservative operatives engaged in a reckless ");
                            strcat(story,"pursuit of the LCS.  ");
                        }
                        
                        if(crime[CRIME_CARCRASH])
                        {
                            if(crime[CRIME_CARCRASH]>1)
                            {
                                strcat(story,crime[CRIME_CARCRASH]);
                                strcat(story," vehicles crashed.  ");
                            }
                            else strcat(story,"One vehicle crashed.  ");
                            if(!liberalguardian||ccs)
                                strcat(story,"Details about injuries were not released.  ");//XXX: Why not turn them into martyrs?
                        }
                        
                        if(crime[CRIME_FOOTCHASE])
                        {
                            if(!liberalguardian||ccs)
                                strcat(story,"There was also a foot chase when the suspect or suspects bailed out after the high-speed pursuit.  ");
                            else
                                strcat(story,"The Liberal Crime Squad ended the dangerous high-speed chase in order to protect the public, and attempted to escape on foot.  ");
                        }
                        strcat(story,"&r");
                    }
                    if(!ccs)
                    {
                        if(!LCSrandom(8))
                        {
                            if(crime[CRIME_TAGGING])
                            {
                                strcat(story,"  The slogan, \"");
                                strcat(story,slogan);
                                strcat(story,"\" was found painted on the walls.");
                            }
                            else
                            {
                                switch(LCSrandom(3))
                                {
                                    case 0:
                                        if (ns.type==NEWSSTORY_SQUAD_KILLED_SITE)
                                        {
                                            strcat(story,"  One uttered the words, \"");
                                            strcat(story,slogan);
                                            strcat(story,"\" before passing out.");
                                        }
                                        else
                                        {
                                            strcat(story,"  As they left, they shouted, \"");
                                            strcat(story,slogan);
                                            strcat(story,"\"");
                                        }
                                        break;
                                    case 1:
                                        strcat(story,"  One of them was rumored to have cried out, \"");
                                        strcat(story,slogan);
                                        strcat(story,"\"");
                                        break;
                                    case 2:
                                        strcat(story,"  Witnesses reported hearing the phrase, \"");
                                        strcat(story,slogan);
                                        strcat(story,"\"");
                                        break;
                                }
                            }
                            strcat(story,"&r");
                        }
                    }
                    break;
                }
            }
            
            generatefiller(story,200);
            displaynewsstory(story,storyx_s,storyx_e,y);
            
            if (ns.type==NEWSSTORY_CCS_SITE||
                ns.type==NEWSSTORY_CCS_KILLED_SITE)
                ccscherrybusted = 1;
            else if (!lcscherrybusted)
                lcscherrybusted = 1;
            break;
        }
        case NEWSSTORY_MASSACRE:
        {
            int y=3;
            if(ns.page==1)
            {
                y=21;
                if(ns.crime[0]==SIEGE_CCS)
                {
                    displaycenterednewsfont("CCS MASSACRE",5);
                }
                else if(!liberalguardian)
                {
                    displaycenterednewsfont("MYSTERIOUS",5);
                    displaycenterednewsfont("MASSACRE",13);
                }
                else
                {
                    displaycenterednewsfont("CONSERVATIVE",5);
                    displaycenterednewsfont("MASSACRE",13);
                }
            }
            
            strcpy(story,city);
            strcat(story," - ");
            if(ns.crime[1]>2)
            {
                strcat(story,ns.crime[1]);
                strcat(story," bodies were "); //Gruesome pile, large pile.
            }
            else if(ns.crime[1]>1)strcat(story," Two bodies were ");
            else strcat(story," A body was ");
            strcat(story," found in the ");
            strcat(story,location[ns.loc]->name);
            strcat(story," yesterday.");
            if(!liberalguardian)
            {
                strcat(story,"  According to a spokesperson for ");
                strcat(story,"the police department, the matter is under investigation as a homicide.");
                strcat(story,"&r");
                strcat(story,"  Privately, sources in the department confide that there aren't any leads.  ");
                strcat(story,"According to one person familiar with the case, \"");
            }
            else
            {
                strcat(story,"  The police have opened an investigation into the massacre, but seem ");
                strcat(story,"unwilling to pursue the case with any serious effort.");
                strcat(story,"&r");
                strcat(story,"  The Liberal Crime Squad has claimed that the ");
                if(ns.crime[1]>1)strcat(story,"victims were members ");
                else strcat(story,"victim was a member ");
                strcat(story,"of the LCS targeted simply due to their political beliefs.  ");
                strcat(story,"According to an LCS spokesperson, \"");
            }
            switch(ns.crime[0])
            {
                case SIEGE_CIA:
                    if(!liberalguardian)
                    {
                        if(ns.crime[1]>1)strcat(story,"The bodies had no faces or ");
                        else strcat(story,"The body had no face or ");
                        strcat(story,"fingerprints.  Like, it was all smooth.  ");
                        if(law[LAW_FREESPEECH]==-2)strcat(story,"[Craziest] thing I've ever seen");
                        else if(law[LAW_FREESPEECH]==2)strcat(story,"Damnedest thing I've ever seen");
                        else strcat(story,"D*mnd*st thing I've ever seen");
                    }
                    else
                    {
                        strcat(story,"We have strong evidence that this was an extra-judicial slaughter ");
                        strcat(story,"carried out by the Central Intelligence Agency in retaliation for our ");
                        strcat(story,"previous actions to uncover human rights abuses and corruption in the ");
                        strcat(story,"intelligence community");
                    }
                    moviechance = ns.crime[1] * 5;
                    moviegenre = GENRE_HORROR;
                    movieprotagonist = VIEW_LIBERALCRIMESQUAD;
                    moviesetting = VIEW_INTELLIGENCE;
                    moviealign = -1 - (!liberalguardian);
                    break;
                case SIEGE_POLICE:
                case SIEGE_HICKS:
                    if(!liberalguardian)
                    {
                        strcat(story,"Burned...  stabbed with, maybe, pitchforks.  There may have ");
                        strcat(story,"been bite marks.  Nothing recognizable left.  Complete carnage.");
                    }
                    else
                    {
                        strcat(story,"We have reason to believe that this brutal massacre was ");
                        strcat(story,"inspired by the Conservative media's brainwashing propaganda");
                    }
                    moviechance = ns.crime[1] * 5;
                    moviegenre = GENRE_HORROR;
                    movieprotagonist = VIEW_LIBERALCRIMESQUAD;
                    if (LCSrandom(2))
                        moviesetting = VIEW_AMRADIO;
                    else
                        moviesetting = VIEW_CABLENEWS;
                    moviealign = -1 - (!liberalguardian);
                    break;
                case SIEGE_CORPORATE:
                    if(!liberalguardian)
                    {
                        strcat(story,"It was execution style.  Professional.  We've got nothing");
                        moviechance = ns.crime[1] * 5;
                        moviegenre = GENRE_MYSTERY;
                        movieprotagonist = VIEW_PATRIOTISM;
                        moviesetting = VIEW_GUNCONTROL;
                        moviealign = ALIGN_ARCHCONSERVATIVE;
                    }
                    else
                    {
                        strcat(story,"This massacre has the signature mark of a group of mercenaries ");
                        strcat(story,"known to work with several corporations we've had confrontations ");
                        strcat(story,"with in the past.  *When* the police can't figure this one out, they're ");
                        strcat(story,"just covering it up");
                        moviechance = ns.crime[1] * 5;
                        moviegenre = GENRE_WAR;
                        movieprotagonist = VIEW_LIBERALCRIMESQUAD;
                        moviesetting = VIEW_CORPORATECULTURE;
                        moviealign = ALIGN_CONSERVATIVE;
                    }
                    break;
                case SIEGE_CCS:
                    if(!liberalguardian)
                    {
                        strcat(story,"Look, it was a Conservative Crime Squad hit, that's all we know, ");
                        strcat(story,"no names, no faces, not even where it happened really");
                    }
                    else
                    {
                        strcat(story,"This is the doing of the Conservative Crime Squad butchers.  ");
                        strcat(story,"They have to be stopped before they kill again");
                    }
                    moviechance = ns.crime[1] * 5;
                    moviegenre = GENRE_SPY;
                    movieprotagonist = VIEW_LIBERALCRIMESQUAD;
                    moviesetting = VIEW_CONSERVATIVECRIMESQUAD;
                    moviealign = -1 - (!liberalguardian);
                    break;
                case SIEGE_FIREMEN:
                    if(!liberalguardian)
                    {
                        if(ns.crime[1]>1)strcat(story,"The recovered bodies were ");
                        else strcat(story,"The recovered body was ");
                        strcat(story,"burned unrecognizable.  ");
                        strcat(story,"Scorch marks throughout the site indicate that this was no accident; ");
                        strcat(story,"we are working closely with the Fire Department to track down the arsonist.  ");
                        strcat(story,"Fortunately, firemen were able to respond before the fire could spread to other buildings");
                        moviechance = ns.crime[1] * 5;
                        moviegenre = GENRE_HORROR;
                        movieprotagonist = VIEW_FREESPEECH;
                        moviesetting = VIEW_LIBERALCRIMESQUADPOS;
                        moviealign = ALIGN_ARCHCONSERVATIVE;
                    }
                    else
                    {
                        if(ns.crime[1]>1)strcat(story,"The murdered were reporters ");
                        else strcat(story,"The murdered was a reporter ");
                        strcat(story,"working for this very paper. ");
                        strcat(story,"This is clearly the work of conservative butchers enforcing the prohibition on a free press");
                        moviechance = ns.crime[1] * 5;
                        moviegenre = GENRE_SCIFI;
                        movieprotagonist = VIEW_LIBERALCRIMESQUAD;
                        moviesetting = VIEW_FREESPEECH;
                        moviealign = ALIGN_CONSERVATIVE;
                    }
                    break;
                case SIEGE_ICA:
                    if(!liberalguardian)
                    {
                        if(ns.crime[1]>1)strcat(story,"The bodies had been ");
                        else strcat(story,"The body had been ");
                        strcat(story,"killed apparently by complete surprise. The evidence bears the mark of ");
                        strcat(story,"a legendary agency of secret assassins. Police have given up hope of ever ");
                        strcat(story,"finding the culprit");
                        moviechance = ns.crime[1] * 5;
                        moviegenre = GENRE_SPY;
                        movieprotagonist = VIEW_GUNCONTROL;
                        moviesetting = VIEW_INTELLIGENCE;
                        moviealign = ALIGN_ARCHCONSERVATIVE;
                    }
                    else
                    {
                        strcat(story,"We strongly believe that the murder");
                        if(ns.crime[1]>1)strcat(story,"s");
                        strcat(story," were the result of an international assassination company that was hired ");
                        strcat(story,"for plausible deniability by the government, corporations, or the Mafia");
                        moviechance = ns.crime[1] * 5;
                        moviegenre = GENRE_SPY;
                        movieprotagonist = VIEW_LIBERALCRIMESQUADPOS;
                        moviesetting = VIEW_INTELLIGENCE;
                        moviealign = -1 - (!liberalguardian);
                    }
                    break;
                case SIEGE_CHURCH:
                    if(!liberalguardian)
                    {
                        strcat(story, "This is the strangest crime scene I have ever witnessed. Religious symbols ");
                        strcat(story, "are everywhere. I can't figure out if it's the work of good Christians,");
                        strcat(story, "liberal Satan-worshipers - or both!");
                    }
                    else
                    {
                        strcat(story,"This is clearly the work of religious fanatics on American soil who hold ");
                        strcat(story,"our Constitution's laws of freedom of religion in utter contempt. These ");
                        strcat(story,"criminals threaten to crush all that America holds dear");
                    }
                    moviechance = ns.crime[1] * 5;
                    moviegenre = GENRE_HORROR;
                    movieprotagonist = VIEW_PATRIOTISM;
                    moviesetting = VIEW_RELIGION;
                    moviealign = -1 - (!liberalguardian);
                    break;
                case SIEGE_MAFIA:
                    if(!liberalguardian)
                    {
                        strcat(story,"The victim");
                        if(ns.crime[1]>1)strcat(story,"s");
                        strcat(story, " were rounded up, and then shot, professionally, but brutally. There is some");
                        strcat(story, " evidence that the perpetrators meant to dispose of the evidence using - ");
                        strcat(story, "cliché as it sounds - cement shoes. Obviously a Mafia job");
                    }
                    else
                    {
                        strcat(story,"The perpetrators of the massacre were clearly Mafia, based on their brutal ");
                        strcat(story,"but common criminal professionalism. Most likely, this was in retaliation for ");
                        strcat(story,"exposing corruption in the political system that benefits the Mob's criminal ");
                        strcat(story,"activities");
                    }
                    moviechance = ns.crime[1] * 5;
                    moviegenre = GENRE_NOIR;
                    movieprotagonist = VIEW_FREESPEECH;
                    moviesetting = VIEW_DRUGS;
                    moviealign = -1 - (!liberalguardian);
                    break;
                case SIEGE_GANGS:
                    if(!liberalguardian)
                    {
                        strcat(story,"The victim");
                        if(ns.crime[1]>1)strcat(story,"s");
                        strcat(story, " appear to have been raped and then sadistically murdered. Burn marks and ");
                        strcat(story, "powder burns are everywhere, and bullets of various handgun calibres. It's ");
                        strcat(story, "clear that the culprits were petty gang members eliminating a rival gang.");
                        strcat(story, " Nothing to see here, folks.");
                    }
                    else
                    {
                        strcat(story,"The murderers were gang members from local city gangs. However, we believe ");
                        strcat(story,"that the hit was carried out on behalf of another party, could be corporate, ");
                        strcat(story,"maybe even government. Either way, there's more to this than appears.");
                    }
                    moviechance = ns.crime[1] * 5;
                    moviegenre = GENRE_NOIR;
                    movieprotagonist = VIEW_DRUGS;
                    moviesetting = VIEW_GUNCONTROL;
                    moviealign = -1 - (!liberalguardian);
                    break;
                case SIEGE_SUPERHEROES:
                case SIEGE_SUPERCRIMINALS:
                case SIEGE_SUPERVILLAIN:
                    if(!liberalguardian)
                    {
                        strcat(story,"While we don't know who did this per se, we have a guess. The killers set up ");
                        strcat(story,"an elaborate deathtrap for the victim");
                        if(ns.crime[1]>1)strcat(story,"s");
                        strcat(story," to maximize the terror of oncoming death. But it could be the work of any ");
                        strcat(story,"number of costumed lunatics that the good heroes of this city fight daily.");
                        
                    }
                    else
                    {
                        strcat(story,"The killers were a group of super-powered 'heroes' who have fought for ");
                        strcat(story,"the oppression of the meek for some time, now. The police know who they are, ");
                        strcat(story,"because they're in cahoots with them. Don't believe their lies.");
                    }
                    moviechance = ns.crime[1] * 5;
                    moviegenre = GENRE_SUPERHERO;
                    movieprotagonist = VIEW_SUPERHUMANS;
                    moviesetting = VIEW_POLICEBEHAVIOR;
                    moviealign = -1 - (!liberalguardian);
                    break;
                case SIEGE_TERRAVITAE:
                    if(!liberalguardian)
                    {
                        strcat(story,"Well, the killers wanted the victim");
                        if(ns.crime[1]>1)strcat(story,"s");
                        strcat(story," dead, but weren't at all sadistic, just efficient, even dignified. I'm ");
                        strcat(story,"reminded of some past Liberal Crime Squad hits, but we think the victim");
                        if(ns.crime[1]>1)strcat(story,"s were themselves ");
                        else strcat(story,"was themself ");
                        strcat(story,"LCS. Internal struggle, maybe?");
                        
                    }
                    else
                    {
                        strcat(story,"The civilian, yet dignified, nature of the attack leaves few possibilities. ");
                        strcat(story,"They're not part of us. Three guesses who they could be.");
                    }
                    moviechance = ns.crime[1] * 5;
                    moviegenre = GENRE_SPY;
                    movieprotagonist = VIEW_LIBERALCRIMESQUAD;
                    moviesetting = VIEW_LIBERALCRIMESQUADPOS;
                    moviealign = 1 - (!liberalguardian);
                    break;
                case SIEGE_MURDERERS:
                    if(!liberalguardian)
                    {
                        strcat(story, "The killer or killers seem to have had the element of surprise, but their marksmanship was random. The victim");
                        if(ns.crime[1]>1)strcat(story,"s were");
                        else (strcat(story, "was"));
                        strcat(story, " shot repeatedly in the chest. This doesn't look professional. It looks personal.");
                    }
                    else
                    {
                        strcat(story, "The attack was unprofessional, probably carried out by random, sexist vigilantes. The killers did it because they'd been brainwashed into serving Conservative ideals.");
                    }
                    moviechance = ns.crime[1] * 5;
                    moviegenre = GENRE_MYSTERY;
                    movieprotagonist = VIEW_LIBERALCRIMESQUAD;
                    moviesetting = VIEW_GUNCONTROL;
                    moviealign = -1 - (!liberalguardian);
                    break;
                case SIEGE_REVOLUTIONARYARMY:
                    if(!liberalguardian)
                    {
                        strcat(story, "The victim");
                        if(ns.crime[1]>1)strcat(story,"s were");
                        else (strcat(story, "was"));
                        strcat(story, " shot five times in the chest and then in the head, as if by a firing squad.");
                    }
                    else
                    {
                        strcat(story, "This is clearly the work of the Conservative or Conservative-allied militia that has siezed our fair city.");
                    }
                    moviechance = ns.crime[1] * 5;
                    moviegenre = GENRE_WAR;
                    movieprotagonist = VIEW_LIBERALCRIMESQUAD;
                    moviesetting = VIEW_CONSERVATIVECRIMESQUAD;
                    moviealign = -1 - (!liberalguardian);
                    break;
            }
            strcat(story,".\"  ");
            strcat(story,"&r");
            
            generatefiller(story,200);
            displaynewsstory(story,storyx_s,storyx_e,y);
            break;
        }
        case NEWSSTORY_KIDNAPREPORT:
        {
            int y=2;
            int ccsblame, lcsblame, tvblame, gangblame, randomint;
            
            moviechance = ns.priority / 4;
            
            if (ccscherrybusted == 0)
                ccsblame = 0;
            else if (endgamestate == ENDGAME_CCS_DEFEATED)
                ccsblame = 0;
            else
                ccsblame = 50 + (attitude[VIEW_CONSERVATIVECRIMESQUAD] / 2);
            if (lcscherrybusted == 0)
                lcsblame = 0;
            else
                lcsblame = attitude[VIEW_LIBERALCRIMESQUAD] * (100 - (attitude[VIEW_LIBERALCRIMESQUADPOS] / 2)) / 50;
            if (terra_vitae_health == 0)
                tvblame = 0;
            else
                tvblame = 50 - (attitude[VIEW_TERRAVITAE] / 4);
            gangblame = 25;
            
            randomint = LCSrandom(ccsblame + lcsblame + tvblame + gangblame);
            if (randomint < ccsblame)
            {
                moviesetting = VIEW_CONSERVATIVECRIMESQUAD;
                moviealign = ALIGN_LIBERAL;
            }
            else if (randomint < (ccsblame + lcsblame))
            {
                moviesetting = VIEW_LIBERALCRIMESQUAD;
                moviealign = ALIGN_CONSERVATIVE;
            }
            else if (randomint < (ccsblame + lcsblame + tvblame))
            {
                moviesetting = VIEW_TERRAVITAE;
                moviealign = ALIGN_CONSERVATIVE;
            }
            else
            {
                moviealign = ALIGN_MODERATE;
                moviesetting = VIEW_PRISONS;
            }
            moviegenre = GENRE_NOIR;
            
            if(ns.page==1)
            {
                y=21;
                if(liberalguardian)
                {
                    displaycenterednewsfont("LCS DENIES",5);
                    displaycenterednewsfont("KIDNAPPING",13);
                    moviechance = attitude[VIEW_LIBERALCRIMESQUAD] / 10;
                    break;
                }
                else
                {
                    switch(ns.cr->type)
                    {
                        case CREATURE_POLITICIAN:
                            displaycenterednewsfont("POLITICIAN",5);
                            displaycenterednewsfont("KIDNAPPED",13);
                            movieprotagonist = VIEW_ELECTIONS;
                            moviechance = 50;
                            break;
                        case CREATURE_CORPORATE_CEO:
                            displaycenterednewsfont("CEO",5);
                            displaycenterednewsfont("KIDNAPPED",13);
                            movieprotagonist = VIEW_CEOSALARY;
                            moviechance = 50;
                            break;
                        case CREATURE_RADIOPERSONALITY:
                            displaycenterednewsfont("RADIO HOST",5);
                            displaycenterednewsfont("KIDNAPPED",13);
                            movieprotagonist = VIEW_AMRADIO;
                            moviechance = 40;
                            break;
                        case CREATURE_NEWSANCHOR:
                            displaycenterednewsfont("NEWS ANCHOR",5);
                            displaycenterednewsfont("KIDNAPPED",13);
                            movieprotagonist = VIEW_CABLENEWS;
                            moviechance = 40;
                            break;
                        case CREATURE_TERRAVITAE_LEADER:
                            displaycenterednewsfont("TV LEADER",5);
                            displaycenterednewsfont("KIDNAPPED",13);
                            movieprotagonist = VIEW_TERRAVITAE;
                            moviechance = 40;
                            break;
                        case CREATURE_SCIENTIST_EMINENT:
                            displaycenterednewsfont("SCIENTIST",5);
                            displaycenterednewsfont("KIDNAPPED",13);
                            movieprotagonist = VIEW_GENETICS;
                            moviechance = 30;
                            break;
                        case CREATURE_JUDGE_CONSERVATIVE:
                            displaycenterednewsfont("JUDGE",5);
                            displaycenterednewsfont("KIDNAPPED",13);
                            movieprotagonist = VIEW_JUSTICES;
                            moviechance = 30;
                            break;
                        case CREATURE_COP:
                        case CREATURE_GANGUNIT:
                        case CREATURE_DEATHSQUAD:
                            displaycenterednewsfont("COP",5);
                            displaycenterednewsfont("KIDNAPPED",13);
                            movieprotagonist = VIEW_POLICEBEHAVIOR;
                            moviechance = 10;
                            break;
                        default:
                            displaycenterednewsfont("SOMEONE",5);
                            displaycenterednewsfont("KIDNAPPED",13);
                            movieprotagonist = VIEW_PRISONS;
                            moviechance = 5;
                            break;
                    }
                }
            }
            
            strcpy(story,city);
            strcat(story," - The disappearance of ");
            strcat(story,ns.cr->propername);
            strcat(story," is now considered a kidnapping, ");
            strcat(story,"according to a police spokesperson.");
            if (moviesetting == VIEW_PRISONS) //Gangs blamed
                strcat(story, " Police do not believe the crime to be politically motivated.");
            else
            {
                strcat(story, " Police suspect political motivations behind the crime.");
                global_violence_counter += 1 + (moviechance / 10);
            }
            strcat(story,"&r");
            
            char dstr[200],dstr2[200];
            strcat(story,"  ");
            generate_name(dstr,dstr2);
            strcat(story,dstr);
            strcat(story," ");
            strcat(story,dstr2);
            strcat(story,", speaking on behalf of the police department, stated ");
            strcat(story,"\"We now believe that ");
            strcat(story,ns.cr->propername);
            strcat(story," was taken ");
            strcat(story,ns.cr->joindays-1);
            strcat(story," days ago, by a person or persons as yet undetermined.  ");
            strcat(story,"We have several leads and are confident that we will ");
            strcat(story,"bring ");
            strcat(story,ns.cr->propername);
            strcat(story," back home and bring the kidnappers to justice.  ");
            strcat(story,"As the investigation is ongoing, I cannot be more specific at this time.  ");
            strcat(story,"To the citizens, please contact the department if you have any additional information.");
            strcat(story,"\"");
            strcat(story,"&r");
            strcat(story,"  According to sources, ");
            strcat(story,ns.cr->propername);
            strcat(story,"'s last known location was the ");
            strcat(story,location[ns.cr->worklocation]->name);
            strcat(story,".  Police were seen searching the surrounding area yesterday.");
            strcat(story,"&r");
            
            generatefiller(story,200);
            displaynewsstory(story,storyx_s,storyx_e,y);
            break;
        }
        case NEWSSTORY_FACTIONDEFEAT_POLICE:
        {
            int y=2;
            strcpy(story,city);
            strcat(story, " ");
            if (ns.claimed == 1)
            {
                displaycenterednewsfont("LCS", 5);
                displaycenterednewsfont("PARDONED", 13);
                
                strcat(story, "President ");
                strcat(story, execname[EXEC_PRESIDENT]);
                strcat(story, " has officially pardoned any and all members of the left-wing extremist group known as the Liberal Crime Squad. \"These patriots have been tirelessly fighting for America's freedom, upholding the Constitution against ALL enemies, foreign AND domestic!\" the President said at a press conference. Protests by audiences of AM Radio and Cable News have sprung up across the nation, but despite American conservatives exercising their First Amendment rights, nobody is paying attention to them.");
            }
            else if (ns.claimed == 2)
            {
                displaycenterednewsfont("LCS", 5);
                displaycenterednewsfont("PARDONED", 13);
                
                strcat(story, "President ");
                strcat(story, execname[EXEC_PRESIDENT]);
                strcat(story, " has officially pardoned any and all members of the left-wing terrorist group known as the Liberal Crime Squad. This shocking development follows the President coming under pressure from all sides. Protests by audiences of AM Radio and Cable News have sprung up in various locations, but are limited in scope due to concern about other, existing, Liberal terrorist organizations.");
            }
            else if (ns.claimed == 3)
            {
                displaycenterednewsfont("LCS", 5);
                displaycenterednewsfont("LEGALIZED", 13);
                
                strcat(story, "After repeated triumphs of the Liberal Crime Squad and its allies (including similar organizations escaped from movies into the real world), FBI chief Roberta T. Malton has admitted that law enforcement will no longer be prosecuting the LCS, either at the federal or the state level. Public outcry has been silenced by other Liberal groups conducting their own activities. The LCS is off the hook.");
            }
            else
            {
                displaycenterednewsfont("BUGGY", 5);
                displaycenterednewsfont("STORY!", 13);
                
                strcat(story, "The Liberal Crime Squad has been exonnerated of all crimes, thanks to a horde of software bugs infesting the legal system!");
            }
            
            strcat(story,"&r");
            
            generatefiller(story,200);
            displaynewsstory(story,storyx_s,storyx_e,y);
            
            //Clean up pardons and jail sentences
            for (int p = 0; p < pool.size(); p++)
            {
                for (int c = 0; c < LAWFLAGNUM; c++)
                    pool[p]->crimes_suspected[c] = 0;
                
                if (location[pool[p]->location]->type == SITE_GOVERNMENT_PRISON)
                    pool[p]->sentence = 1; //Will be released next month
                else
                    pool[p]->sentence = 0;
                
                pool[p]->confessions = 0;
                pool[p]->deathpenalty = 0;
            }
            
            generatefiller(story,200);
            displaynewsstory(story,storyx_s,storyx_e,y);
            
            break;
        }
        case NEWSSTORY_FACTIONDEFEAT_CORPORATIONS:
        {
            char FirstName[CREATURE_NAMELEN];
            char LastName[CREATURE_NAMELEN];
            int y=2;
            
            displaycenterednewsfont("CEO", 5);
            displaycenterednewsfont("ARRESTED", 13);
            
            firstname(FirstName, GENDER_MALE);
            lastname(LastName, true);
            
            strcpy(story,city);
            strcat(story, " ");
            
            strcat(story, FirstName);
            strcat(story, " ");
            strcat(story, LastName);
            strcat(story, ", owner of ");
            strcat(story, LastName);
            strcat(story, " Industries, was arrested yesterday on charges of conspiracy to commit murder, bribery of politicians, and numerous other crimes. ");
            if (ns.claimed == 2)
            {
                strcat(story, "Mr. ");
                strcat(story, LastName);
                strcat(story, " represent the last of a once-common breed of corporate executives. With ");
                strcat(story, LastName);
                strcat(story, " gone, American corporations are embracing a shift to ownership by their employees with exectuves elected by the workforce, and not by external shareholders who care only for their own investments.");
            }
            else
            {
                strcat(story, "While this arrest marks a step in the direction of curtailing crime by big business in this country, there are many more executives where ");
                strcat(story, "Mr. ");
                strcat(story, LastName);
                strcat(story, " came from.");
            }
            
            generatefiller(story,200);
            displaynewsstory(story,storyx_s,storyx_e,y);
            
            break;
        }
        case NEWSSTORY_FACTIONDEFEAT_CIA:
        {
            char EvilFirstName[CREATURE_NAMELEN];
            char EvilLastName[CREATURE_NAMELEN];
            char GoodFirstName[CREATURE_NAMELEN];
            char GoodLastName[CREATURE_NAMELEN];
            int y=2;
            
            displaycenterednewsfont("CIA CHIEF", 5);
            displaycenterednewsfont("KILLED", 13);
            
            firstname(EvilFirstName, GENDER_MALE);
            lastname(EvilLastName, true);
            firstname(GoodFirstName, GENDER_FEMALE);
            lastname(GoodLastName, false);
            
            strcpy(story,city);
            strcat(story, " ");
            
            strcat(story, EvilFirstName);
            strcat(story, " ");
            strcat(story, EvilLastName);
            strcat(story, ", chief of the Central Intelligence Agency, was killed by a joint operation between the FBI and other CIA agents. \"We have damning evidence that Director ");
            strcat(story, EvilLastName);
            strcat(story, " was operating the CIA as a 'deep state' in the service of the Conservative Party. His office was like the lair of a classic spy movie villain!\" The new CIA chief, ");
            strcat(story, GoodFirstName);
            strcat(story, " ");
            strcat(story, GoodLastName);
            strcat(story, "said in an interview. ");
            
            generatefiller(story,200);
            displaynewsstory(story,storyx_s,storyx_e,y);
            
            break;
        }
        case NEWSSTORY_FACTIONDEFEAT_CCS:
        {
            int y=2;
            
            if (ns.claimed == 1)
            {
                displaycenterednewsfont("CCS", 5);
                displaycenterednewsfont("RAIDED", 13);
                
                strcpy(story,city);
                strcat(story, " ");
                strcat(story, "A joint raid by the FBI and state police have struck at a rural farmhouse compound suspected to have been in use by the Conservative Crime Squad. After a large firefight with heavily-armed insurgents, the SWAT team found an abundance of weapons, flags, and other paraphrenalia. However, all indications point to this CCS base being a small outpost of a much larger organization. Future CCS efforts have been weakened, but the heart of the CCS remains hidden.");
            }
            //If the CCS is fully defeated the normal FBI defeat of the CCS news story will be used.
            
            generatefiller(story,200);
            displaynewsstory(story,storyx_s,storyx_e,y);
            
            break;
        }
            //NEWSSTORY_FACTIONDEFEAT_FIREMEN: not possible (firemen are defeated automatically if free speech is not C+.
        case NEWSSTORY_FACTIONDEFEAT_SUPERHEROES:
        {
            int y=2;
            
            displaycenterednewsfont("HEROES", 5);
            displaycenterednewsfont("DEFEND LCS", 13);
            
            strcpy(story,city);
            strcat(story, " ");
            strcat(story, " Blue Wing, leader of a the Soaring Falcons, a superhero team based here in ");
            strcpy(story,city);
            strcat(story, " has stepped forward and spoken in favor of the radical terrorist organization called the Liberal Crime Squad. \"Based on the newest investigations of numerous superhero teams, the Liberal Crime Squad are actually patriots trying to restore the Constitution that America was founded on from supervillains hidden in our government and industry,\", Blue Wing said in an interview. Although acceptable speech officers are now investigating the case, the Soaring Falcons are respected enough that it is unlikely that any of them will face prosecution.");
            
            generatefiller(story,200);
            displaynewsstory(story,storyx_s,storyx_e,y);
            
            break;
        }
        case NEWSSTORY_FACTIONDEFEAT_SUPERCRIMINALS:
        {
            int y=2;
            
            displaycenterednewsfont("COSTUMED", 5);
            displaycenterednewsfont("THUGS DOWN", 13);
            
            strcpy(story,city);
            strcat(story, " ");
            strcat(story, " Yesterday marked the end of a generation of politically-Conservative superpowered criminals as multiple superhero teams coordinated an attack on the League of Injustice, the last remaining dedicated supercriminal team. Following this attack, the only criminal organizations thought to possess superpowers are the Liberal Crime Squad.");
            
            generatefiller(story,200);
            displaynewsstory(story,storyx_s,storyx_e,y);
            
            break;
        }
        case NEWSSTORY_FACTIONDEFEAT_MAFIA:
        {
            char FirstName[CREATURE_NAMELEN];
            char LastName[CREATURE_NAMELEN];
            int y=2;
            
            firstname(FirstName, GENDER_MALE);
            lastname(LastName, true);
            
            displaycenterednewsfont("MOB BOSS", 5);
            displaycenterednewsfont("DEFEATED", 13);
            
            strcpy(story,city);
            strcat(story, " ");
            strcat(story, FirstName);
            strcat(story, " ");
            strcat(story, LastName);
            strcat(story, ", a prominent Mafia Don, was killed by police along with most of his family in a shootout at his mansion. According to a spokeswoman for the police, ");
            strcat(story, LastName);
            if (ns.claimed == 1)
                strcat(story, " had a list of kill orders implicating him for the deaths of dozens if not hundreds of political activists, downtrodden minorities, and had contracts out on all known members of the Liberal Crime Squad.");
            else if (ns.claimed == 2)
                strcat(story, " was the last of the major Mafia Dons in the United States. Other members of the Mafia still exist, but are either in maximum-security prison or, best in the case of their children, have gone into legitimate, environmentally-friendly business.");
            
            generatefiller(story,200);
            displaynewsstory(story,storyx_s,storyx_e,y);
            
            break;
        }
        case NEWSSTORY_FACTIONDEFEAT_GANGS:
        {
            int y=2;
            
            displaycenterednewsfont("GANGS", 5);
            displaycenterednewsfont("BROKEN", 13);
            
            strcpy(story,city);
            strcat(story, " With the widespread demise of racism throughout much of the United States, it is no secret that gang violence has also declined as more and more of the demographics responsible for gang membership have become absorbed into the law-abiding populus. Today, our city has been made largely clean of gang activity as a concerted effort between police negotiators and former gang-members arrested and convinced the remaining gangs to give up their gangland lifestyle. Other cites across the nation are following suit.");
            
            generatefiller(story,200);
            displaynewsstory(story,storyx_s,storyx_e,y);
            
            break;
        }
            /*
             case NEWSSTORY_FACTIONDEFEAT_NEC:
             {
             int y=2;
             
             displaycenterednewsfont("NEC", 5);
             displaycenterednewsfont("BROKEN", 13);
             
             strcpy(story, "Washington, D.C. - ");
             strcat(story, "The New Earth Conspiracy, a global shadow government straight out of a spy-action-thriller, is now believed to have been entirely defeated by a joint force of Terra Vitae, United Nations, as well as CIA, Mi6, and Greenpeace agents. The attack captured or killed all of the known leadership of the NEC, and it is thought that any survivors will take years to rebuild, and that's if the forces of justice leave them alone.");
             
             generatefiller(story,200);
             displaynewsstory(story,storyx_s,storyx_e,y);
             
             break;
             }
             */
        case NEWSSTORY_FACTIONDEFEAT_AMRADIO:
        {
            int y=2;
            
            displaycenterednewsfont("AM RADIO", 5);
            displaycenterednewsfont("BANKRUPT", 13);
            attitude[VIEW_AMRADIO] = 100;
            
            strcpy(story,city);
            strcat(story, " The AM Radio company has filed for bankruptsy, following an extended period of rock-bottom ratings and plummeting viewership. A new, politically liberal, news cooperative is currently in talks to purchase AM Radio, but what was once the bulwark of Conservative media is no more.");
            
            generatefiller(story,200);
            displaynewsstory(story,storyx_s,storyx_e,y);
            
            break;
        }
        case NEWSSTORY_FACTIONDEFEAT_CABLENEWS:
        {
            int y=2;
            
            displaycenterednewsfont("CABLE NEWS", 5);
            displaycenterednewsfont("BANKRUPT", 13);
            attitude[VIEW_CABLENEWS] = 100;
            
            strcpy(story,city);
            strcat(story, " The Cable News company has filed for bankruptsy, following an extended period of rock-bottom ratings and plummeting viewership. A new, politically liberal, news cooperative is currently in talks to purchase Cable News, but what was once the bulwark of Conservative media is no more.");
            
            generatefiller(story,200);
            displaynewsstory(story,storyx_s,storyx_e,y);
            
            break;
        }
        case NEWSSTORY_FACTIONDEFEAT_CHURCH:
        {
            int y=2;
            
            displaycenterednewsfont("CHURCH", 5);
            displaycenterednewsfont("BURNED", 13);
            attitude[VIEW_CABLENEWS] = 100;
            
            strcpy(story,city);
            strcat(story, " In recent years, conservative Christian churches across the nation have seen smaller and smaller worshiper turnout. Last night, it reached a cresendo, as the United Church of Bigotry was burned by an angry mob of ex-members. Despite this brazen attack by liberal Christians, no statement, official or otherwise, has emerged from the conservative side. It would appear that Christianity has ceased to be a bulwark of conservatism.");
            
            generatefiller(story,200);
            displaynewsstory(story,storyx_s,storyx_e,y);
            
            break;
        }
        case NEWSSTORY_FACTIONDEFEAT_MURDERERS:
        {
            int y=2;
            
            displaycenterednewsfont("MURDERERS", 5);
            displaycenterednewsfont("ARRESTED", 13);
            attitude[VIEW_CABLENEWS] = 100;
            
            strcpy(story,city);
            strcat(story, " A string of multiple arrests around the city of suspected murderers and attempted murderers has been followed by a dramatic drop in the rate of domestic violence. It's as if the would-be criminals have all been caught - or are too scared of the law to commit wanton murders, even for personal reasons.");
            
            generatefiller(story,200);
            displaynewsstory(story,storyx_s,storyx_e,y);
            
            break;
        }
            
            //Terra Vitae leader is killed causes news story
        case NEWSSTORY_TV_LEADER_KILLED:
        {
            int y=2;
            
            displaycenterednewsfont("TV LEADER", 5);
            displaycenterednewsfont("KILLED", 13);
            strcpy(story,city);
            strcat(story, " ");
            
            switch (ns.deathtype)
            {
                case TVDEATH_ABANDON_LCS:
                    strcat(story, "According to police rehabilitation sources, Terra Vitae leader ");
                    strcat(story, ns.LeaderName);
                    strcat(story, " has given up the cause of conservationism in order to aid humanitarian causes. According to sources, ");
                    strcat(story, ns.LeaderName);
                    strcat(story, " was serving a term in prison and has opted to abandon ");                  if (ns.leadersex == GENDER_MALE)
                        strcat(story, "his ");
                    else
                        strcat(story, "her ");
                    strcat(story, "former compatriots who still remain at large.");
                    moviechance = 25;
                    moviegenre = GENRE_DRAMA;
                    movieprotagonist = VIEW_TERRAVITAE;
                    moviesetting = VIEW_PRISONS;
                    moviealign = ALIGN_STALINIST;
                    break;
                case TVDEATH_AIRFORCE:
                    strcat(story, "Terra Vitae leader ");
                    strcat(story, ns.LeaderName);
                    strcat(story, " was killed yesterday when United States Navy fighter jets bombed ");
                    strcat(story, location[ns.loc]->name);
                    strcat(story, ". This happened after a multi-week confrontation between law enforcement, the military, and the Liberal Crime Squad.");
                    change_public_opinion(VIEW_MILITARY, (attitude[VIEW_TERRAVITAE] - 50) / 2, 1, 75);
                    moviechance = 25;
                    moviegenre = GENRE_WAR;
                    movieprotagonist = VIEW_TERRAVITAE;
                    moviesetting = VIEW_MILITARY;
                    moviealign = ALIGN_ARCHCONSERVATIVE;
                    global_violence_counter += 5;
                    break;
                case TVDEATH_BLED_OUT:
                case TVDEATH_BURNED:
                case TVDEATH_COMBAT_SHOT_HEAD:
                case TVDEATH_COMBAT_SHOT_HEART:
                    moviechance = 50;
                    moviegenre = GENRE_SPY;
                    movieprotagonist = VIEW_TERRAVITAE;
                    moviesetting = -1;
                    moviealign = ALIGN_ARCHCONSERVATIVE;
                    strcat(story, "Terra Vitae leader ");
                    strcat(story, ns.LeaderName);
                    global_violence_counter += 5;
                    if (ns.siegetype < 0)
                    {
                        strcat(story, " died in an LCS raid at ");
                        moviesetting = VIEW_LIBERALCRIMESQUADPOS;
                    }
                    else if (ns.siegetype == SIEGE_POLICE)
                    {
                        strcat(story, " was killed in a police siege at ");
                        moviesetting = VIEW_POLICEBEHAVIOR;
                    }
                    else if ((ns.siegetype == SIEGE_CIA) || (ns.siegetype == SIEGE_ICA))
                    {
                        strcat(story, " was assassinated by mysterious agents at ");
                        moviesetting = VIEW_INTELLIGENCE;
                    }
                    else if ((ns.siegetype == SIEGE_HICKS) || (ns.siegetype == SIEGE_CHURCH))
                    {
                        strcat(story, " was killed when an angry mob stormed ");
                        moviesetting = VIEW_RELIGION;
                    }
                    else if ((ns.siegetype == SIEGE_CORPORATE) || (ns.siegetype == SIEGE_CCS))
                    {
                        strcat(story, " was killed in a violent struggle with well-armed gunmen at ");
                        moviesetting = VIEW_GUNCONTROL;
                    }
                    else if (ns.siegetype == SIEGE_FIREMEN)
                    {
                        strcat(story, " died in a major fire at ");
                        moviesetting = VIEW_FREESPEECH;
                    }
                    else if ((ns.siegetype == SIEGE_MAFIA) || (ns.siegetype == SIEGE_GANGS))
                    {
                        strcat(story, " was killed when armed gangsters attacked ");
                        moviesetting = VIEW_GUNCONTROL;
                    }
                    else if (ns.siegetype == SIEGE_SUPERHEROES)
                    {
                        strcat(story, " was killed when a well-known superhero team struck at ");
                        moviesetting = VIEW_SUPERHUMANS;
                    }
                    else if ((ns.siegetype == SIEGE_SUPERCRIMINALS) || (ns.siegetype == SIEGE_SUPERVILLAIN))
                    {
                        strcat(story, " was killed when super-powered criminals attacked ");
                        moviesetting = VIEW_SUPERHUMANS;
                    }
                    else if (ns.siegetype == SIEGE_TERRAVITAE)
                    {
                        strcat(story, " was apparently killed by ");
                        if (ns.leadersex == GENDER_MALE)
                            strcat(story, "his ");
                        else
                            strcat(story, "her ");
                        strcat(story, "own compatriots when they struck ");
                        moviesetting = VIEW_TERRAVITAE;
                    }
                    else if (ns.siegetype == SIEGE_MURDERERS)
                    {
                        strcat(story, " was murdered by jealous civilians at ");
                        moviesetting = VIEW_GUNCONTROL;
                    }
                    else if (ns.siegetype == SIEGE_SPORTSTEAMS)
                    {
                        strcat(story, " was assassinated by a politically rival sports team ");
                        moviesetting = VIEW_ATHLETICS;
                    }
                    else
                        strcat(story, " died during a bug infestation at "); //PUN!!
                    strcat(story, location[ns.loc]->name);
                    strcat(story, " yesterday. ");
                    strcat(story, ns.LeaderName);
                    if (ns.crime.size() == 2)
                    {
                        strcat(story, "is thought to have been killed accidentally by LCS lunatics. ");
                    }
                    else if (ns.crime.size() == 1)
                    {
                        if (ns.positive)
                        {
                            strcat(story, "was eliminated by the LCS as a dangerous influence on secular Liberalism. ");
                            moviesetting = VIEW_LIBERALCRIMESQUAD;
                        }
                        else
                        {
                            strcat(story, "was maliciously murdered by the LCS, probably to eliminate a rival movement. ");
                            moviesetting = VIEW_LIBERALCRIMESQUADPOS;
                        }
                        offended_terravitae++;
                    }
                    else
                    {
                        strcat(story, "fought valiantly for the LCS, tragically at the cost of ");
                        if (ns.leadersex == GENDER_MALE)
                            strcat(story, "his own life. ");
                        else
                            strcat(story, "her own life. ");
                        moviesetting = VIEW_LIBERALCRIMESQUADPOS;
                    }
                    if (ns.deathtype == TVDEATH_BLED_OUT)
                    {
                        strcat(story, "Medical examination indicates that ");
                        if (ns.leadersex == GENDER_MALE)
                            strcat(story, "he ");
                        else
                            strcat(story, "she ");
                        strcat(story, "was shot repeatedly but finally bled to death on the scene.");
                        moviegenre = GENRE_WAR;
                    }
                    else if (ns.deathtype == TVDEATH_BURNED)
                    {
                        strcat(story, ns.LeaderName);
                        strcat(story, " burned to death in a fire that was started during the fighting.");
                        moviegenre = GENRE_SPACEOPERA;
                    }
                    else if (ns.deathtype == TVDEATH_COMBAT_SHOT_HEAD)
                    {
                        strcat(story, "Witnesses report that ");
                        strcat(story, ns.LeaderName);
                        strcat(story, " was shot in the forehead in a firefight.");
                        moviegenre = GENRE_SUPERHERO;
                    }
                    else if (ns.deathtype == TVDEATH_COMBAT_SHOT_HEART)
                    {
                        strcat(story, "According to witnesses at the scene ");
                        if (ns.leadersex == GENDER_MALE)
                        {
                            strcat(story, "he was shot through the heart in a firefight.");
                            moviegenre = GENRE_ACTION;
                        }
                        else
                        {
                            strcat(story, "she was shot between her breasts in the gun battle.");
                            moviegenre = GENRE_PORNOGRAPHY;
                        }
                    }
                    if (ns.positive)
                        change_public_opinion(VIEW_TERRAVITAE, 20, 1, 75);
                    else
                        change_public_opinion(VIEW_LIBERALCRIMESQUADPOS, -20, 1, 0);
                    break;
                    
                case TVDEATH_SECRET_BLEDOUT:
                case TVDEATH_SECRET_BURNED:
                case TVDEATH_SECRET_SHOT_HEAD:
                case TVDEATH_SECRET_SHOT_HEART:
                    moviechance = 50;
                    moviegenre = GENRE_SPY;
                    movieprotagonist = VIEW_TERRAVITAE;
                    moviesetting = VIEW_BIODIVERSITY;
                    moviealign = ALIGN_ARCHCONSERVATIVE;
                    strcat(story, "Terra Vitae leader ");
                    strcat(story, ns.LeaderName);
                    strcat(story, " was killed attempting a clandestine operation some days ago. ");
                    global_violence_counter += 2; //Less civil war chance as overseas
                    if (ns.deathtype == TVDEATH_SECRET_BLEDOUT)
                    {
                        strcat(story, "Medical examination indicates that ");
                        if (ns.leadersex == GENDER_MALE)
                            strcat(story, "he ");
                        else
                            strcat(story, "she ");
                        strcat(story, "was shot repeatedly but finally bled to death on the scene.");
                        moviegenre = GENRE_WAR;
                    }
                    else if (ns.deathtype == TVDEATH_SECRET_BURNED)
                    {
                        strcat(story, ns.LeaderName);
                        strcat(story, " was killed in an explosion during the climax.");
                        moviegenre = GENRE_WAR;
                    }
                    else if (ns.deathtype == TVDEATH_SECRET_SHOT_HEAD)
                    {
                        strcat(story, "Witnesses report that ");
                        strcat(story, ns.LeaderName);
                        strcat(story, " was shot in the forehead in a firefight.");
                        moviegenre = GENRE_SPY;
                    }
                    else if (ns.deathtype == TVDEATH_SECRET_SHOT_HEART)
                    {
                        strcat(story, "According to witnesses at the scene ");
                        if (ns.leadersex == GENDER_MALE)
                        {
                            strcat(story, "he was shot through the heart in a firefight.");
                            moviegenre = GENRE_ADVENTURE;
                        }
                        else
                        {
                            strcat(story, "she was shot between her breasts in the gun battle.");
                            moviegenre = GENRE_ROMANCE;
                        }
                    }
                    change_public_opinion(VIEW_TERRAVITAE, 20, 1, 75);
                    break;
                case TVDEATH_CARBOMB:
                    moviechance = 50;
                    moviegenre = GENRE_MYSTERY;
                    movieprotagonist = VIEW_TERRAVITAE;
                    moviesetting = VIEW_CONSERVATIVECRIMESQUAD;
                    moviealign = ALIGN_ARCHCONSERVATIVE;
                    strcat(story, "Terra Vitae leader ");
                    strcat(story, ns.LeaderName);
                    strcat(story, " was killed yesterday when by a mysterious terrorist attack at ");
                    strcat(story, location[ns.loc]->name);
                    strcat(story, ". \"Look, we know this was a CCS hit. We just don't know where it came from\", said a police spokesperson.");
                    change_public_opinion(VIEW_CONSERVATIVECRIMESQUAD, (attitude[VIEW_TERRAVITAE] - 50) / 2, 1, 75);
                    global_violence_counter += 5;
                    break;
                case TVDEATH_CONVERTED:
                    moviechance = 50;
                    moviegenre = GENRE_SPY;
                    movieprotagonist = VIEW_TERRAVITAE;
                    moviesetting = VIEW_PATRIOTISM;
                    moviealign = ALIGN_STALINIST;
                    strcat(story, "Terra Vitae leader ");
                    strcat(story, ns.LeaderName);
                    strcat(story, " has abandoned the cause that");
                    if(ns.leadersex == GENDER_MALE)
                        strcat(story, " he");
                    else
                        strcat(story, " she");
                    strcat(story, " started. Apparently, ");
                    strcat(story, ns.LeaderName);
                    strcat(story, " decided that it wasn't worth it in a scuffle with the Liberal Crime Squad yesterday.");
                    change_public_opinion(VIEW_TERRAVITAE, -50, 1, 0);
                    break;
                case TVDEATH_DEAD_IN_PRISON:
                    moviechance = 50;
                    moviegenre = GENRE_DRAMA;
                    movieprotagonist = VIEW_TERRAVITAE;
                    moviesetting = VIEW_PRISONS;
                    moviealign = ALIGN_ARCHCONSERVATIVE;
                    strcat(story, "Terra Vitae leader ");
                    strcat(story, ns.LeaderName);
                    strcat(story, " has died in prison under mysterious circumstances. According to sources, ");
                    strcat(story, ns.LeaderName);
                    strcat(story, " was serving a term for crimes commited in the name of conservationist causes. The exact circumstances of the death, whether this was a murder, an accident, or necessary self-defense, is unclear. ");
                    break;
                case TVDEATH_EXECUTED_ELEGANT:
                case TVDEATH_EXECUTED_LCS:
                    moviechance = 50;
                    movieprotagonist = VIEW_TERRAVITAE;
                    moviesetting = VIEW_LIBERALCRIMESQUAD;
                    moviealign = ALIGN_ARCHCONSERVATIVE;
                    offended_terravitae++;
                    strcat(story, "Terra Vitae leader ");
                    strcat(story, ns.LeaderName);
                    strcat(story, " was executed by the LCS yesterday. ");
                    global_violence_counter += 5;
                    if (ns.deathtype == TVDEATH_EXECUTED_ELEGANT)
                    {
                        if (ns.leadersex == GENDER_MALE)
                            strcat(story, "\"He stood calmly, and they shot him in the heart.");
                        else
                            strcat(story, "\"She stood calmly, and they shot her in the heart.");
                        moviegenre = GENRE_WAR;
                    }
                    else
                    {
                        if (ns.leadersex == GENDER_MALE)
                            strcat(story, "\"They stripped him naked, then shot him in the head!");
                        else
                            strcat(story, "\"They stripped her naked, then shot her in the head!");
                        moviegenre = GENRE_NOIR;
                    }
                    strcat(story, "\", an LCS witness commented anonomously. ");
                    if (ns.positive)
                    {
                        strcat(story, "When interviewed, citizens expressed gratitude to the LCS for helping dispose of this creepy biodiversity cult.");
                        change_public_opinion(VIEW_LIBERALCRIMESQUAD, 20, 1, 75);
                        change_public_opinion(VIEW_LIBERALCRIMESQUADPOS, 20, 1, 75);
                        moviealign = ALIGN_MODERATE;
                    }
                    else
                    {
                        strcat(story, "Public outcry is mounting against the LCS for the craven murder of such a dignified ");
                        if (ns.leadersex == GENDER_MALE)
                            strcat(story, "hero.");
                        else
                            strcat(story, "heroine.");
                        change_public_opinion(VIEW_LIBERALCRIMESQUAD, 10, 1, 75);
                        change_public_opinion(VIEW_LIBERALCRIMESQUADPOS, -50, 1, 0);
                        moviealign = ALIGN_STALINIST;
                    }
                    break;
                case TVDEATH_CAR_CRASH:
                case TVDEATH_KIDNAP_CAR_CRASH:
                    moviechance = 50;
                    moviegenre = GENRE_SPY;
                    movieprotagonist = VIEW_TERRAVITAE;
                    moviesetting = VIEW_POLICEBEHAVIOR;
                    moviealign = ALIGN_ARCHCONSERVATIVE;
                    offended_terravitae++;
                    global_violence_counter += 5;
                    strcat(story, "Terra Vitae leader ");
                    strcat(story, ns.LeaderName);
                    strcat(story, " died yesterday in an automobile accident during a high-speed chase between the police and LCS. ");
                    if (ns.deathtype == TVDEATH_CAR_CRASH)
                    {
                        strcat(story, "Evidence indicates that ");
                        strcat(story, ns.LeaderName);
                        strcat(story, " was attempting to evade pursuers ");
                    }
                    else
                    {
                        strcat(story, "Evidence indicates that ");
                        strcat(story, ns.LeaderName);
                        strcat(story, " being held hostage by the LCS ");
                    }
                    strcat(story, "when the car spun out of control and collided with a ");
                    switch (LCSrandom(5))
                    {
                        case 0:
                            strcat(story, "cement truck.");
                            moviesetting = VIEW_POLLUTION;
                            break;
                        case 1:
                            strcat(story, "Bradley fighting vehicle.");
                            moviesetting = VIEW_MILITARY;
                            break;
                        case 2:
                            strcat(story, "multivortex EF5 wedge."); //That's a type of (very powerful) tornado
                            moviesetting = VIEW_BIODIVERSITY;
                            break;
                        case 3:
                            strcat(story, "crane.");
                            moviesetting = VIEW_CORPORATECULTURE;
                            break;
                        case 4:
                            strcat(story, "freight train.");
                            moviegenre = GENRE_WESTERN;
                            break;
                    }
                    break;
                case TVDEATH_EXECUTED_JUSTICE:
                    moviechance = 50;
                    moviegenre = GENRE_DRAMA;
                    movieprotagonist = VIEW_TERRAVITAE;
                    moviesetting = VIEW_DEATHPENALTY;
                    moviealign = ALIGN_ARCHCONSERVATIVE;
                    strcat(story, "Terra Vitae leader ");
                    strcat(story, ns.LeaderName);
                    global_violence_counter += 2; //Civilian executions have lower chance
                    strcat(story, " was put to death by the justice system yesterday, according to a spokesperson from the justice department. Details of the execution are forthcoming, and liberal and Terra Vitae protests are already being surpressed.");
                    change_public_opinion(VIEW_DEATHPENALTY, (attitude[VIEW_TERRAVITAE] - 50) / 2, 1, 75);
                    break;
                case TVDEATH_INJURIES:
                    moviechance = 50;
                    moviegenre = GENRE_ADVENTURE;
                    movieprotagonist = VIEW_TERRAVITAE;
                    moviesetting = -1;
                    moviealign = ALIGN_ARCHCONSERVATIVE;
                    strcat(story, "According to an anonymous LCS informat, Terra Vitae leader ");
                    strcat(story, ns.LeaderName);
                    strcat(story, " has died of ");
                    global_violence_counter += 4;
                    if(ns.leadersex == GENDER_MALE)
                        strcat(story, " his");
                    else
                        strcat(story, " her");
                    strcat(story, " injuries suffered in a previous fighting.");
                    if (attitude[VIEW_TERRAVITAE] > 60)
                    {
                        if(ns.leadersex == GENDER_MALE)
                            strcat(story, " He will be missed by all well-thinking Americans.");
                        else
                            strcat(story, " She will be missed by all well-thinking Americans.");
                    }
                    break;
                    
                case TVDEATH_INTERROGATION:
                case TVDEATH_SUICIDE:
                    moviechance = 50;
                    moviegenre = GENRE_SPY;
                    movieprotagonist = VIEW_LIBERALCRIMESQUAD;
                    moviesetting = VIEW_TERRAVITAE;
                    moviealign = ALIGN_STALINIST;
                    offended_terravitae++;
                    strcat(story, "According to an anonymous LCS informat, Terra Vitae leader ");
                    strcat(story, ns.LeaderName);
                    strcat(story, " died while being tortured by the Liberal Crime Squad.");
                    if (ns.deathtype == TVDEATH_INTERROGATION)
                    {
                        strcat(story, " \"They thought ");
                        if(ns.leadersex == GENDER_MALE)
                            strcat(story, "he");
                        else
                            strcat(story, "she");
                        strcat(story, " would be healthy enough to take whatever they gave ");
                        if(ns.leadersex == GENDER_MALE)
                            strcat(story, " him,");
                        else
                            strcat(story, " her,");
                        strcat(story, " but ");
                        if(ns.leadersex == GENDER_MALE)
                            strcat(story, "he");
                        else
                            strcat(story, "she");
                        strcat(story, " suddenly died!\", the LCS informant said. Liberal activists outside of the LCS are demanding a formal apology from the Liberal Crime Squad for what has happened.");
                    }
                    else
                    {
                        strcat(story, " \"They thought ");
                        if(ns.leadersex == GENDER_MALE)
                            strcat(story, "he");
                        else
                            strcat(story, "she");
                        strcat(story, " could take the mistreatment, but ");
                        if(ns.leadersex == GENDER_MALE)
                            strcat(story, "he");
                        else
                            strcat(story, "she");
                        strcat(story, " found a knife somewhere and stabbed ");
                        if(ns.leadersex == GENDER_MALE)
                            strcat(story, "himself\",");
                        else
                            strcat(story, "herself\",");
                        strcat(story, " the LCS informant said. Liberal activists outside of the LCS are demanding a formal apology from the Liberal Crime Squad for what has happened.");
                    }
                    change_public_opinion(VIEW_LIBERALCRIMESQUADPOS, -50, 0, 0);
                    break;
                case TVDEATH_KILLED_DURING_ARREST:
                    moviechance = 50;
                    moviegenre = GENRE_NOIR;
                    movieprotagonist = VIEW_TERRAVITAE;
                    moviesetting = VIEW_POLICEBEHAVIOR;
                    moviealign = ALIGN_ARCHCONSERVATIVE;
                    global_violence_counter += 5;
                    strcat(story, "Terra Vitae leader ");
                    strcat(story, ns.LeaderName);
                    strcat(story, " was killed resisting arrest yesterday. ");
                    if (ns.leadersex == GENDER_MALE)
                        strcat(story, "\"One witness on the scene exclaimed \"They forced him to the ground, then shot him in the head!\"");
                    else
                        strcat(story, "\"One witness on the scene exclaimed \"They forced her to the ground, then shot her in the head!\"");
                    if (ns.positive)
                    {
                        strcat(story, "The police are being commended for their heroic actions in doing what needed to be done.");
                        change_public_opinion(VIEW_POLICEBEHAVIOR, 25, 0, 75);
                    }
                    else
                    {
                        strcat(story, "Public outcry is mounting against the police for the craven murder of such a dignified ");
                        if (ns.leadersex == GENDER_MALE)
                            strcat(story, "hero.");
                        else
                            strcat(story, "heroine.");
                        change_public_opinion(VIEW_POLICEBEHAVIOR, -25, 0, 0);
                    }
                    break;
                case TVDEATH_OLD_AGE:
                    moviechance = 50;
                    moviegenre = GENRE_ADVENTURE;
                    movieprotagonist = VIEW_TERRAVITAE;
                    moviesetting = -1;
                    moviealign = ALIGN_LIBERAL;
                    strcat(story, "According to an anonymous LCS informant, Terra Vitae leader ");
                    strcat(story, ns.LeaderName);
                    strcat(story, "has died of natural causes.");
                    //Reduce civil war probability if TV leader died of natural causes!
                    if (global_violence_counter < 5)
                        global_violence_counter = 0;
                    else
                        global_violence_counter -= 5;
                    if (attitude[VIEW_TERRAVITAE] > 50)
                    {
                        if(ns.leadersex == GENDER_MALE)
                            strcat(story, " He will be missed by all well-thinking Americans.");
                        else
                            strcat(story, " She will be missed by all well-thinking Americans.");
                    }
                    break;
                case TVDEATH_RECAPTURED:
                    moviechance = 50;
                    moviegenre = GENRE_MYSTERY;
                    movieprotagonist = VIEW_TERRAVITAE;
                    moviesetting = VIEW_POLICEBEHAVIOR;
                    moviealign = ALIGN_ARCHCONSERVATIVE;
                    global_violence_counter += 5;
                    offended_terravitae++;
                    strcat(story, "Terra Vitae leader ");
                    strcat(story, ns.LeaderName);
                    strcat(story, " was kidnapped by the LCS, but then recaptured by the police yesterday. However, ");
                    if (ns.leadersex == GENDER_MALE)
                        strcat(story, "his ");
                    else
                        strcat(story, "her ");
                    strcat(story, "current whereabouts are now unknown. ");
                    if (attitude[VIEW_POLICEBEHAVIOR] > 50)
                        strcat(story, "Rumors already abound that the police engaged in extra-legal justice.");
                    else if (attitude[VIEW_TERRAVITAE] < 25)
                        strcat(story, "Perhaps the police did the right thing despite what the LCS tried.");
                    break;
                case TVDEATH_SNIPER:
                    moviechance = 50;
                    moviegenre = GENRE_WAR;
                    movieprotagonist = VIEW_TERRAVITAE;
                    moviesetting = VIEW_POLICEBEHAVIOR;
                    moviealign = ALIGN_ARCHCONSERVATIVE;
                    global_violence_counter += 5;
                    strcat(story, "An LCS source claims that Terra Vitae leader ");
                    strcat(story, ns.LeaderName);
                    strcat(story, " was shot by a police sniper during a siege of ");
                    strcat(story, location[ns.loc]->name);
                    strcat(story, " yesterday. An investigation is ongoing as to whether the sniper knew whom he was shooting, or if ");
                    strcat(story, ns.LeaderName);
                    strcat(story, " was mistaken for another LCS member.");
                    change_public_opinion(VIEW_POLICEBEHAVIOR, (attitude[VIEW_TERRAVITAE] - 50) / 2, 1, 75);
                    break;
                case TVDEATH_STARVATION:
                    moviechance = 50;
                    moviegenre = GENRE_WESTERN;
                    movieprotagonist = VIEW_TERRAVITAE;
                    moviesetting = VIEW_POLICEBEHAVIOR;
                    moviealign = ALIGN_ARCHCONSERVATIVE;
                    offended_terravitae++;
                    strcat(story, "An LCS source claims that Terra Vitae leader ");
                    strcat(story, ns.LeaderName);
                    strcat(story, " died of complications from starvation yesterday during a police siege of ");
                    strcat(story, location[ns.loc]->name);
                    strcat(story, ". ");
                    change_public_opinion(VIEW_POLICEBEHAVIOR, (attitude[VIEW_TERRAVITAE] - 50) / 2, 1, 75);
                    break;
                case TVDEATH_TRAP:
                    moviechance = 50;
                    moviegenre = GENRE_SUPERHERO;
                    movieprotagonist = VIEW_TERRAVITAE;
                    moviesetting = VIEW_SUPERHUMANS;
                    moviealign = ALIGN_ARCHCONSERVATIVE;
                    strcat(story, "Our brave hero");
                    if (ns.leadersex == GENDER_FEMALE)
                        strcat(story, "ine");
                    strcat(story, " ");
                    strcat(story, ns.LeaderName);
                    strcat(story, " died valiantly in an attempt to defeat an evil supervillain today. Reports say that ");
                    if (ns.leadersex == GENDER_MALE)
                        strcat(story, "he ");
                    else
                        strcat(story, "she ");
                    strcat(story, "was caught in a vicious trap and killed. America is mourning ");
                    if (ns.leadersex == GENDER_MALE)
                        strcat(story, "his ");
                    else
                        strcat(story, "her ");
                    strcat(story, "loss.");
                    change_public_opinion(VIEW_TERRAVITAE, 25, 1, 100);
                    break;
                default:
                    moviechance = 50;
                    moviegenre = GENRE_MYSTERY;
                    movieprotagonist = VIEW_TERRAVITAE;
                    moviesetting = VIEW_POLICEBEHAVIOR;
                    moviealign = ALIGN_ARCHCONSERVATIVE;
                    if (ns.deathtype >= TVDEATH_SIEGE_SURRENDER)
                    {
                        strcat(story, "The body of Terra Vitae leader ");
                        strcat(story, ns.LeaderName);
                        strcat(story, " was found dead in ");
                        strcat(story, location[ns.loc]->name);
                        strcat(story, " yesterday. Evidence indicates that ");
                        if (ns.leadersex == GENDER_MALE)
                            strcat(story, "he ");
                        else
                            strcat(story, "she ");
                        strcat(story, "was executed by enemies of the radical polital group known as the Liberal Crime Squad. ");
                        strcat(story, ns.LeaderName);
                        switch (ns.deathtype)
                        {
                            case TVDEATH_SIEGE_SURRENDER + SIEGE_POLICE:
                                strcat(story, " and all of the other victims had been handcuffed and then shot in the back.");
                                moviesetting = VIEW_POLICEBEHAVIOR;
                                change_public_opinion(VIEW_POLICEBEHAVIOR, (attitude[VIEW_TERRAVITAE] - 50) / 2, 1, 75);
                                break;
                            case TVDEATH_SIEGE_SURRENDER + SIEGE_CIA:
                                strcat(story, " and all of the other victims had been shot in the head. Most were unidentifiable as their facial features had been somehow removed. ");
                                moviesetting = VIEW_INTELLIGENCE;
                                strcat(story, location[ns.loc]->name);
                                strcat(story, " was identified only because of ");
                                if (ns.leadersex == GENDER_MALE)
                                    strcat(story, "his ");
                                else
                                    strcat(story, "her ");
                                strcat(story, "body.");
                                change_public_opinion(VIEW_INTELLIGENCE, (attitude[VIEW_TERRAVITAE] - 50) / 2, 1, 75);
                                break;
                            case TVDEATH_SIEGE_SURRENDER + SIEGE_HICKS:
                                moviesetting = VIEW_AMRADIO;
                                strcat(story, " was beaten, stabbed with multiple puncturing weapons, and mutilated. The weapons appear to have been various farm implments.");
                                change_public_opinion(VIEW_FOOD, (attitude[VIEW_TERRAVITAE] - 50) / 2, 1, 75); break;
                            case TVDEATH_SIEGE_SURRENDER + SIEGE_CORPORATE:
                                moviesetting = VIEW_CORPORATECULTURE;
                                strcat(story, " and all of the other victims had been shot in the back and then in the head with a medium-calibre assault rifle.");
                                change_public_opinion(VIEW_CORPORATECULTURE, (attitude[VIEW_TERRAVITAE] - 50) / 2, 1, 75);
                                break;
                            case TVDEATH_SIEGE_SURRENDER + SIEGE_CCS:
                                moviesetting = VIEW_CONSERVATIVECRIMESQUAD;
                                strcat(story, " appears to have been raped, mutilated, and then shot in the head with a large-calibre pistol.");
                                change_public_opinion(VIEW_CONSERVATIVECRIMESQUAD, (attitude[VIEW_TERRAVITAE] - 50) / 2, 1, 75);
                                break;
                            case TVDEATH_SIEGE_SURRENDER + SIEGE_FIREMEN:
                                moviesetting = VIEW_FREESPEECH;
                                strcat(story, " is unknown to have actually died in the event, because ");
                                if (ns.leadersex == GENDER_MALE)
                                    strcat(story, "his ");
                                else
                                    strcat(story, "her ");
                                strcat(story, "body was not identifiable, as all of the bodies were turned into charred meat by the fire.");
                                change_public_opinion(VIEW_FREESPEECH, (attitude[VIEW_TERRAVITAE] - 50) / 2, 1, 75);
                                break;
                            case TVDEATH_SIEGE_SURRENDER + SIEGE_ICA:
                                moviesetting = VIEW_CEOSALARY;
                                strcat(story, " was shot in the forehead at point blank range. There appears to have been no indication of a struggle.");
                                change_public_opinion(VIEW_CORPORATECULTURE, (attitude[VIEW_TERRAVITAE] - 50) / 2, 1, 75); //Agency assassins are a corporate entity.
                                break;
                            case TVDEATH_SIEGE_SURRENDER + SIEGE_CHURCH:
                                if (law[LAW_RELIGION] == -2)
                                {
                                    moviesetting = VIEW_RELIGION;
                                    strcat(story, " appears to have been sacrificed to evil powers. Religious symbols are everywhere. It looks as if someone asked the good Lord to smite ");
                                    if (ns.leadersex == GENDER_MALE)
                                        strcat(story, "him, ");
                                    else
                                        strcat(story, "her, ");
                                    strcat(story, "but, after He refused, the killer summoned up demons instead.");
                                    change_public_opinion(VIEW_RELIGION, (attitude[VIEW_TERRAVITAE] - 50) / 2, 1, 75);
                                }
                                else
                                {
                                    moviesetting = VIEW_CABLENEWS;
                                    strcat(story, " was beaten, stabbed with multiple puncturing weapons, and mutilated. The weapons appear to have been various farm implments.");
                                    change_public_opinion(VIEW_FOOD, (attitude[VIEW_TERRAVITAE] - 50) / 2, 1, 75);
                                    
                                }
                                break;
                            case TVDEATH_SIEGE_SURRENDER + SIEGE_MAFIA:
                            case TVDEATH_SIEGE_SURRENDER + SIEGE_GANGS:
                                moviesetting = VIEW_DRUGS;
                                strcat(story, " and all of the other victims were kneeling and then shot in the back of the head repeatedly with pistols, then dumped.");
                                change_public_opinion(VIEW_DRUGS, (attitude[VIEW_TERRAVITAE] - 50) / 2, 1, 75);
                                break;
                            case TVDEATH_SIEGE_SURRENDER + SIEGE_SUPERHEROES:
                            case TVDEATH_SIEGE_SURRENDER + SIEGE_SUPERCRIMINALS:
                            case TVDEATH_SIEGE_SURRENDER + SIEGE_SUPERVILLAIN:
                                moviesetting = VIEW_SUPERHUMANS;
                                strcat(story, " appears to have been beaten with superhuman strength and possibly also cooked by powerful energy.");
                                change_public_opinion(VIEW_SUPERHUMANS, (attitude[VIEW_TERRAVITAE] - 50) / 2, 1, 75);
                                break;
                            case TVDEATH_SIEGE_SURRENDER + SIEGE_TERRAVITAE:
                                moviesetting = VIEW_ATHLETICS;
                                strcat(story, " was shot cleanly with a small-caliber pistol at close range, and was apparently standing.");
                                break;
                            case TVDEATH_SIEGE_SURRENDER + SIEGE_MURDERERS:
                                moviesetting = VIEW_GUNCONTROL;
                                strcat(story, " was shot twice in the chest, and then left dead along with the other victims.");
                                change_public_opinion(VIEW_GUNCONTROL, (attitude[VIEW_TERRAVITAE] - 50) / 2, 1, 75);
                                break;
                            case TVDEATH_SIEGE_SURRENDER + SIEGE_REVOLUTIONARYARMY:
                                moviesetting = VIEW_CONSERVATIVECRIMESQUAD;
                                strcat(story, " was shot five times in the chest, and once in the side of ");
                                if (ns.leadersex == GENDER_MALE)
                                    strcat(story, "his ");
                                else
                                    strcat(story, "her ");
                                strcat(story, "head.");
                                change_public_opinion(VIEW_CONSERVATIVECRIMESQUAD, (attitude[VIEW_TERRAVITAE] - 50) / 2, 1, 75);
                                break;
                        }
                        
                        break;
                    }
                    
            }
            
            
            generatefiller(story,200);
            displaynewsstory(story,storyx_s,storyx_e,y);
            break;
        }
            
            
            break;
    }
    
    int c;
    do c=getkey(); while(c!='x'&&c!=ESC&&c!=ENTER&&c!=SPACEBAR);
    
    
    CheckMovieInspiration(moviechance, moviegenre, movieprotagonist, moviesetting, moviealign, INSPIRATION_NEWS, -1, 1);
    
    //Armies cleared here as they need to be announced!
    if (cleararmies)
    {
        for (int a = 0; a < revolutionary_armies.size(); a++)
        {
            if ((revolutionary_armies[a]->mapcoverage == 0) && (revolutionary_armies[a]->strength <= 0))
            {
                delete_and_remove(revolutionary_armies, a);
                a = -1;
            }
        }
        
        army_end_check(false);
    }
}

/* news - graphics */
void loadgraphics()
{
   int picnum,dimx,dimy;
   
   FILE *h;
   
   if((h=LCSOpenFile("largecap.cpc", "rb", LCSIO_PRE_ART))!=NULL)
   {
      
      fread(&picnum,sizeof(int),1,h);
      fread(&dimx,sizeof(int),1,h);
      fread(&dimy,sizeof(int),1,h);
      for(int p=0;p<picnum;p++)
         for(int x=0;x<dimx;x++)
            for(int y=0;y<dimy;y++)
               fread(&bigletters[p][x][y][0],sizeof(char),4,h);
      LCSCloseFile(h);
   }
   
   if((h=LCSOpenFile("newstops.cpc", "rb", LCSIO_PRE_ART))!=NULL)
   {
      
      fread(&picnum,sizeof(int),1,h);
      fread(&dimx,sizeof(int),1,h);
      fread(&dimy,sizeof(int),1,h);
      for(int p=0;p<picnum;p++)
         for(int x=0;x<dimx;x++)
            for(int y=0;y<dimy;y++)
               fread(&newstops[p][x][y][0],sizeof(char),4,h);
      LCSCloseFile(h);
   }
   
   if((h=LCSOpenFile("newspic.cpc", "rb", LCSIO_PRE_ART))!=NULL)
   {
      
      fread(&picnum,sizeof(int),1,h);
      fread(&dimx,sizeof(int),1,h);
      fread(&dimy,sizeof(int),1,h);
      for(int p=0;p<picnum;p++)
         for(int x=0;x<dimx;x++)
            for(int y=0;y<dimy;y++)
               fread(&newspic[p][x][y][0],sizeof(char),4,h);
      LCSCloseFile(h);
   }
}

void displaycenterednewsfont(const std::string& str,int y)
{
   int width=-1;
   int s;
   for(s=0;s<len(str);s++)
   {
      if(str[s]>='A'&&str[s]<='Z')width+=6;
      else if(str[s]=='\'')width+=4;
      else width+=3;
   }
   
   int x=39-width/2;
   
   for(s=0;s<len(str);s++)
   {
      if((str[s]>='A'&&str[s]<='Z')||str[s]=='\'')
      {
         int p;
         if(str[s]>='A'&&str[s]<='Z') p=str[s]-'A';
         else p=26;
         int lim=6;
         if(str[s]=='\'') lim=4;
         if(s==len(str)-1) lim--;
         for(int x2=0;x2<lim;x2++) for(int y2=0;y2<7;y2++)
         {
            move(y+y2,x+x2);
            
#ifdef NCURSES
            // Clean the square first.
            set_color(COLOR_BLACK, COLOR_BLACK, 0);
            addchar(' ');
            move(y+y2,x+x2);
#endif
            
            if(x2==5)
            {
               set_color(COLOR_WHITE,COLOR_WHITE,0);
               addchar(' ');
            }
            else
            {
               set_color(translateGraphicsColor(bigletters[p][x2][y2][1]),
                         translateGraphicsColor(bigletters[p][x2][y2][2]),
                         bigletters[p][x2][y2][3]);
               addchar(bigletters[p][x2][y2][0]);
            }
         }
         x+=lim;
      }
      else
      {
         set_color(COLOR_WHITE,COLOR_WHITE,0);
         for(int x2=0;x2<3;x2++) for(int y2=0;y2<7;y2++)
         {
            move(y+y2,x+x2);
            addchar(' ');
         }
         x+=3;
      }
   }
}

void displaycenteredsmallnews(const std::string& str,int y)
{
   int x=39-((len(str)-1)>>1);
   move(y,x);
   set_color(COLOR_BLACK,COLOR_WHITE,0);
   addstr(str);
}

void displaynewspicture(int p,int y)
{
   for(int x2=0;x2<78;x2++)
      for(int y2=0;y2<15;y2++)
      {
         if(y+y2>24) break;
         move(y+y2,1+x2);
         set_color(translateGraphicsColor(newspic[p][x2][y2][1]),
                   translateGraphicsColor(newspic[p][x2][y2][2]),
                   newspic[p][x2][y2][3]);
         addchar(newspic[p][x2][y2][0]);
      }
}

/* news - draws the specified block of text to the screen */
void displaynewsstory(char *story,short *storyx_s,short *storyx_e,int y)
{
   vector<char *> text;
   vector<char> centered;
   
   int totalwidth;
   int curpos=0;
   
   int addstrcur;
   char addstring[500];
   
   char content;
   int cury=y;
   int length;
   char endparagraph=0;
   char iscentered=0;
   int i=0;
   
   while(curpos<len(story)&&cury<25)
   {
      content=0;
      totalwidth=0;
      addstrcur=0;
      length=storyx_e[cury]-storyx_s[cury]+1;
      if(length==0){cury++;if(endparagraph>0)endparagraph--;continue;}
      
      for(i=curpos;i<len(story);i++)
      {
         if(story[i]=='&'&&story[i+1]!='&')
         {
            i++;
            if(story[i]=='c')iscentered=1;
            if(story[i]=='r')
            {
               content=1;
               i++;
               addstrcur+=1;
               addstring[addstrcur-1]=' ';
               addstring[addstrcur]='\x0';
               endparagraph=1;
               break;
            }
         }
         else
         {
            content=1;
            
            if(story[i]=='&')i++;
            addstring[addstrcur]=story[i];
            addstring[addstrcur+1]='\x0';
            totalwidth++;
            if(totalwidth>length)
            {
               while(story[i]!=' ') i--,addstrcur--;
               while(story[i]==' ') i++;
               addstring[addstrcur]='\x0';
               break;
            }
            addstrcur++;
         }
      }
      
      if(i==len(story)) addstring[addstrcur]='\x0';
      
      if(len(addstring)&&content)
      {
         int words=0;
         char silent=1;
         vector<int> spacex;
         for(int s2=0;s2<len(addstring);s2++)
         {
            if(addstring[s2]==' ')
            {
               if(!silent)
               {
                  silent=1;
                  words++;
                  spacex.push_back(s2);
               }
            }
            else
            {
               if(silent)
               {
                  words++;
                  silent=0;
               }
            }
         }
         
         while(!endparagraph&&words>1&&len(addstring)<length&&!iscentered)
         {
            int csp=pickrandom(spacex);
            
            for(int x=0;x<len(spacex);x++)
               if(spacex[x]>csp) spacex[x]++;
            
            int l=len(addstring);
            for(int s=l+1;s>csp;s--)
               addstring[s]=addstring[s-1];
         }
         
         char *news=new char[len(addstring)+1];
         strcpy(news,addstring);
         text.push_back(news);
         centered.push_back(iscentered);
         cury++;
         if(endparagraph>0)
            endparagraph--,iscentered=0;
      }
      
      curpos=i;
   }
   
   set_color(COLOR_BLACK,COLOR_WHITE,0);
   for(int t=0;t<len(text);t++)
   {
      if(y+t>=25) break;
      if(text[t][len(text[t])-1]==' ') // remove trailing space
         text[t][len(text[t])-1]='\x0'; // (necessary for proper centering and to not overwrite borders around an ad)
      if(centered[t])
         move(y+t,((storyx_s[y+t]+storyx_e[y+t]-len(text[t])+1)>>1));
      else move(y+t,storyx_s[y+t]);
      addstr(text[t]);
      
      delete[] text[t];
   }
   text.clear();
}



/* news - make some filler junk */
void generatefiller(char *story,int amount)
{  //TODO: Use text from filler.cpp
   strcat(story,"&r"+cityname()+" - ");
   for(int par=0;amount>0;amount--)
   {
      par++;
      for(int i=0;i<LCSrandom(10)+3;i++)strcat(story,"~");
      if(amount>1)strcat(story," ");
      if(par>=50&&!LCSrandom(5)&&amount>20)
      {
         par=0;
         strcat(story,"&r  ");
      }
   }
   strcat(story,"&r");
}


newsstoryst* new_major_event()
{
   newsstoryst *ns=new newsstoryst;
   ns->type=NEWSSTORY_MAJOREVENT;
   while(true)
   {
      ns->view=LCSrandom(VIEWNUM-4);
      ns->positive=LCSrandom(2);
      
      // Skip issues that we have no news stories for
      if(ns->view==VIEW_IMMIGRATION)continue;
      if(ns->view==VIEW_DRUGS)continue;
      if(ns->view==VIEW_MILITARY)continue;
      if(ns->view==VIEW_CIVILRIGHTS)continue;
      if(ns->view==VIEW_TORTURE)continue;
      // BEGIN Terra Vitae New Issues (none of these have news stories yet - we need both positive and negative)
      if(ns->view==VIEW_FOOD)continue;
      if(ns->view==VIEW_PATRIOTISM)continue;
      if(ns->view==VIEW_WOMEN)continue;
      if(ns->view==VIEW_ATHLETICS)continue;
      if(ns->view==VIEW_ELECTIONS)continue;
      if(ns->view==VIEW_BIODIVERSITY)continue;
      if(ns->view==VIEW_RELIGION)continue;
      if(ns->view==VIEW_AMERINDIANS)continue;
       if(ns->view==VIEW_SUPERHUMANS)continue;
       if(ns->view==VIEW_UNITEDNATIONS)continue;
      // END Terra Vitae New Issues (none of these have news stories yet - we need both positive and negative)
      //if(ns->view==VIEW_POLITICALVIOLENCE)continue;
      
      // News stories that don't apply when the law is extreme -- covering
      // nuclear power when it's banned, police corruption when it doesn't
      // exist, out of control pollution when it's under control, etc.
      if(ns->positive) {
         if(ns->view==VIEW_SEXUALFREEDOM&&law[LAW_SEXUALFREEDOM]==-2)continue; // Abortion banned
         if(ns->view==VIEW_DEATHPENALTY&&law[LAW_DEATHPENALTY]==2)continue; // Death penalty banned
         if(ns->view==VIEW_NUCLEARPOWER&&law[LAW_NUCLEARPOWER]==2)continue; // Nuclear power banned
         if(ns->view==VIEW_ANIMALRESEARCH&&law[LAW_ANIMALRESEARCH]==2)continue; // Animal research banned
         if(ns->view==VIEW_POLICEBEHAVIOR&&law[LAW_POLICEBEHAVIOR]==2)continue; // Police corruption eliminated
         if(ns->view==VIEW_INTELLIGENCE&&law[LAW_PRIVACY]==2)continue; // Privacy rights respected
         if(ns->view==VIEW_SWEATSHOPS&&law[LAW_LABOR]==2)continue; // Sweatshops nonexistant
         if(ns->view==VIEW_POLLUTION&&law[LAW_POLLUTION]>=1)continue; // Pollution under control
         if(ns->view==VIEW_CORPORATECULTURE&&law[LAW_CORPORATE]==2)continue; // Regulation controls corporate corruption
         if(ns->view==VIEW_CEOSALARY&&law[LAW_CORPORATE]==2)continue; // CEOs aren't rich
      } else {
         if(ns->view==VIEW_SEXUALFREEDOM&&law[LAW_SEXUALFREEDOM]<2)continue; // Partial birth abortion banned
         if(ns->view==VIEW_AMRADIO&&law[LAW_FREESPEECH]==-2)continue; // AM Radio is censored to oblivion
         if(ns->view==VIEW_ANIMALRESEARCH&&law[LAW_ANIMALRESEARCH]==2)continue; // Animal research banned
      }
      
      break;
   }
   
   if(ns->positive) change_public_opinion(ns->view,20,0);
   else change_public_opinion(ns->view,-20,0);
   public_interest[ns->view]+=50;
   return ns;
}

int liberal_guardian_writing_power()
{
   int power=0;
   for(int i=0;i<len(pool);i++)
   {
      if(pool[i]->alive&&pool[i]->activity.type==ACTIVITY_WRITE_GUARDIAN)
      {
         if(pool[i]->location!=-1&&
            location[pool[i]->location]->compound_walls & COMPOUND_PRINTINGPRESS)
         {
            pool[i]->train(SKILL_WRITING,LCSrandom(3)); // Experience gain
            power+=pool[i]->skill_roll(SKILL_WRITING); // Record the writer on this topic
            criminalize(*pool[i],LAWFLAG_SPEECH); // Record possibly illegal speech activity
         }
         else pool[i]->activity.type=ACTIVITY_NONE;
      }
   }
   return power;
}

newsstoryst* ccs_strikes_story()
{
   newsstoryst *ns=new newsstoryst;
   
   // Chance of CCS squad wipe
   if(LCSrandom(10))ns->type=NEWSSTORY_CCS_SITE;
   else ns->type=NEWSSTORY_CCS_KILLED_SITE;
   
   // Chance of positive CCS story
   ns->positive=true;
   
   do {
      ns->loc=LCSrandom(len(location));
   } while(location[ns->loc]->renting!=-1);
   
   return ns;
}

newsstoryst* ccs_strikes_plot_story(int sitetype, int city, int successful, int spin)
{
   newsstoryst *ns=new newsstoryst;
   
   int i;
   
   
   for (i = 0; i < location.size(); i++)
   {
      if ((location[i]->type == sitetype) && (location[i]->city == city))
      {
         ns->loc = i;
         break;
      }
   }
   
   //Did not find the city
   if (i == location.size())
   {
      addstr("Warning: site given for CCS plot story does not exist in city given.");
      getch();
      ns->loc=LCSrandom(len(location));
   }
   
   if (successful)
      ns->type = NEWSSTORY_CCS_SITE;
   else
      ns->type = NEWSSTORY_CCS_KILLED_SITE;
   
   if (spin > 0)
      ns->positive = true;
   else if (spin < 0)
      ns->positive = false;
   
   return ns;
}

newsstoryst* ccs_exposure_story()
{
   newsstoryst* ns=new newsstoryst;
   ns->type=NEWSSTORY_CCS_NOBACKERS;
   ns->priority=8000;
   ccsexposure=CCSEXPOSURE_NOBACKERS;
   // arrest seventeen representatives and eight senators
   int arrestsleft = 8;
   for(int i=0; i<SENATENUM; i++)
   {
      if((senate[i]==-2 || senate[i]==-1)&&!LCSrandom(4))
      {
         senate[i]=ALIGN_ELITELIBERAL;
         arrestsleft--;
         if(arrestsleft<=0) break;
      }
   }
   arrestsleft = 17;
   for(int i=0; i<HOUSENUM; i++)
   {
      if((house[i]==-2 || house[i]==-1)&&!LCSrandom(4))
      {
         house[i]=ALIGN_ELITELIBERAL;
         arrestsleft--;
         if(arrestsleft<=0) break;
      }
   }
   // change police regulation issue to be more liberal
   law[LAW_POLICEBEHAVIOR] += 2;
   if(law[LAW_POLICEBEHAVIOR] > ALIGN_ELITELIBERAL)
      law[LAW_POLICEBEHAVIOR] = ALIGN_ELITELIBERAL;
   change_public_opinion(VIEW_POLICEBEHAVIOR,50);
   change_public_opinion(VIEW_CONSERVATIVECRIMESQUAD,50);
   
   return ns;
}

newsstoryst* ccs_fbi_raid_story()
{
   newsstoryst* ns=new newsstoryst;
   ns->type=NEWSSTORY_CCS_DEFEATED;
   ns->priority=8000;
   endgamestate=ENDGAME_CCS_DEFEATED;
   // arrest or kill ccs sleepers
   for(int p=0;p<len(pool);p++)
   {
      if(pool[p]->flag&CREATUREFLAG_SLEEPER)
      {
         if(pool[p]->type==CREATURE_CCS_VIGILANTE||pool[p]->type==CREATURE_CCS_ARCHCONSERVATIVE||
            pool[p]->type==CREATURE_CCS_MOLOTOV||pool[p]->type==CREATURE_CCS_SNIPER)
         {
            pool[p]->flag&=~CREATUREFLAG_SLEEPER;
            criminalize(*pool[p],LAWFLAG_RACKETEERING);
            capturecreature(*pool[p]);
         }
      }
   }
   // hide ccs safehouses
   for(int l=0;l<len(location);l++)
   {
      if(location[l]->renting==RENTING_CCS)
      {
         location[l]->renting=RENTING_NOCONTROL;
         location[l]->hidden=true;
      }
   }
   // go militarized police
   change_public_opinion(VIEW_POLICEBEHAVIOR,-20);
   return ns;
}

// new funtion for Terra Vitae mod, not in vanilla game
newsstoryst* tv_leader_dies_story(Creature *Leader, int circumstance)
{  //Written by SlatersQuest
   newsstoryst* currentstory=new newsstoryst;
   int i = 0;
   
   currentstory->type = NEWSSTORY_TV_LEADER_KILLED;
   currentstory->view = VIEW_TERRAVITAE;
   currentstory->leadersex = Leader->gender_conservative;
   currentstory->deathtype = circumstance;
   strcpy(currentstory->LeaderName, Leader->propername);
   currentstory->loc = cursite;
   
   //Cause of death determines spin on the story.
   switch (circumstance)
   {
         //Justice-system related deaths have no choices.
      case TVDEATH_ABANDON_LCS:
      case TVDEATH_DEAD_IN_PRISON:
      case TVDEATH_EXECUTED_JUSTICE:
         break;
         //Terra Vitae leader killed in a siege by specific type
      case TVDEATH_AIRFORCE:
      case TVDEATH_CARBOMB:
      case TVDEATH_SNIPER:
      case TVDEATH_STARVATION:
         break; //no choices
         //Terra Vitae leader killed in combat
      case TVDEATH_BURNED:
      case TVDEATH_BLED_OUT:
      case TVDEATH_COMBAT_SHOT_HEAD:
      case TVDEATH_COMBAT_SHOT_HEART:
         //Is TV leader an LCS member?
         for (i = 0; i < pool.size(); i++)
         {
            if (pool[i]->id == Leader->id)
            {
               currentstory->positive = 1; //She died heroically
               break; //Yes!
            }
         }
         if (i == pool.size()) //No. Why did you kill her?
         {
            if (Leader->align == ALIGN_CONSERVATIVE)
            {
               currentstory->crime.push_back(CRIME_KILLEDSOMEBODY); //Because she was the enemy!
               currentstory->positive = ((attitude[VIEW_LIBERALCRIMESQUADPOS] + 25) > attitude[VIEW_TERRAVITAE]); //Public bias favoring LCS for potentially heroic actions
            }
            else
            {
               currentstory->crime.push_back(CRIME_ATTACKED_MISTAKE); //But we didn't mean to!
               currentstory->crime.push_back(CRIME_KILLEDSOMEBODY);
               currentstory->positive = 0; //Bad LCS!
            }
         }
         if (location[cursite]->siege.siege)
            currentstory->siegetype = location[cursite]->siege.siegetype;
         else
            currentstory->siegetype = -1;
         break;
      case TVDEATH_SECRET_BURNED:
      case TVDEATH_SECRET_BLEDOUT:
      case TVDEATH_SECRET_SHOT_HEAD:
      case TVDEATH_SECRET_SHOT_HEART:
         currentstory->positive = 0;
         break; //no choices
         
         
         //Terra Vitae leader killed in a car crash
      case TVDEATH_CAR_CRASH:
      case TVDEATH_KIDNAP_CAR_CRASH: //No variables
         break;
         //Terra Vitae leader turned conservative
      case TVDEATH_CONVERTED: //No variables
         break;
         //Terra Vitae leader executed by the LCS
      case TVDEATH_EXECUTED_ELEGANT:
      case TVDEATH_EXECUTED_LCS:
         currentstory->claimed = 1;
         currentstory->positive = ((attitude[VIEW_LIBERALCRIMESQUADPOS] - 50) > attitude[VIEW_TERRAVITAE]); //Public bias against LCS for cravenly executing TV founder
         break;
         //Terra Vitae leader dies of injuries after arriving at LCS base
      case TVDEATH_INJURIES:
         break; //No choices
         //Terra Vitae leader died while being interrogated by LCS without LCS wanting her to
      case TVDEATH_INTERROGATION:
      case TVDEATH_SUICIDE: //No choices
         break;
         
         //Terra Vitae leader killed by police during arrest
      case TVDEATH_KILLED_DURING_ARREST:
         currentstory->positive = attitude[VIEW_TERRAVITAE] > 30;
         break;
         //Terra Vitae leader dies of old age.
      case TVDEATH_OLD_AGE:
         break; //No choices.
         //Terra Vitae leader kidnapped by LCS then recaptured (should not necessarily lead to death, but currently difficult to code otherwise).
      case TVDEATH_RECAPTURED:
         break; //No choices
         
         
         
         
   }
   
   return currentstory;
}

/* Defeats the police (exonnerating all LCS members) either by presidental pardon (1), movie characters (3), or both (2), and triggers a news story */
void civil_war_police_defeated(int defeattype)
{
   newsstoryst *currentstory = new newsstoryst;
   
   currentstory->type = NEWSSTORY_FACTIONDEFEAT_POLICE;
   currentstory->claimed = defeattype;
   currentstory->priority = 7999;
   newsstory.push_back(currentstory);
}

/* news - prints a news article on the defeat of a faction; 1 for reduction, 2 for demise */
void faction_defeat_news_story(int factionid, int degree)
{
   newsstoryst *currentstory = new newsstoryst;
   
   if ((factionid == NEWSSTORY_FACTIONDEFEAT_CCS) && (degree == 2))
      newsstory.push_back(ccs_fbi_raid_story());
   else
   {
      currentstory->type = factionid;
      currentstory->claimed = degree;
      currentstory->priority = (6 + degree) * 1000; //8000 if final defeat; 7000 if not
      newsstory.push_back(currentstory);
   }
}

