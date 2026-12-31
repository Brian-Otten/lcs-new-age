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

/* generates a new random encounter */
void prepareencounter(short type,char sec)
{
   int encslot=0;

   for(int e=0;e<ENCMAX;e++)encounter[e].exists=0;

   int creaturearray[CREATURENUM];
   memset(creaturearray,0,CREATURENUM*sizeof(int));

   if(postalarmtimer>80)
   {
      switch(sitetype)
      {
         case SITE_GOVERNMENT_ARMYBASE:
            creaturearray[CREATURE_SOLDIER]=1000;
            creaturearray[CREATURE_MILITARYPOLICE]=300;
            creaturearray[CREATURE_MILITARYOFFICER]=150;
            creaturearray[CREATURE_SEAL]=150;
            creaturearray[CREATURE_GUARDDOG]=100;
            creaturearray[CREATURE_TANK]=100;

            creaturearray[CREATURE_POWERSOLDIER]=100*((law[LAW_NUCLEARPOWER]==-2)+(abs(law[LAW_SUPERHUMANS])==2)); //Terra Vitae mod powered soldiers
            creaturearray[CREATURE_SUPERHERO]=50*(abs(law[LAW_SUPERHUMANS])==2);
            break;
         case SITE_GOVERNMENT_WHITE_HOUSE:
            creaturearray[CREATURE_SECRET_SERVICE]=1000;
            creaturearray[CREATURE_MILITARYOFFICER]=100;

            creaturearray[CREATURE_SUPERHERO]=50*(abs(law[LAW_SUPERHUMANS])==2);
            if(attitude[VIEW_SUPERHUMANS]<=20*law[LAW_SUPERHUMANS])
               creaturearray[CREATURE_SUPERCRIMINAL]=25*MAX(0,exec[EXEC_PRESIDENT]);
            break;
         case SITE_GOVERNMENT_INTELLIGENCEHQ:
            creaturearray[CREATURE_AGENT]=1000;
            creaturearray[CREATURE_MILITARYOFFICER]=100;
            creaturearray[CREATURE_GUARDDOG]=50;

            creaturearray[CREATURE_SUPERHERO]=50*(law[LAW_SUPERHUMANS]==-2);
            break;
         case SITE_CORPORATE_HEADQUARTERS:
         case SITE_CORPORATE_HOUSE:
            creaturearray[CREATURE_MERC]=1000;
            break;
         case SITE_MEDIA_AMRADIO:
         case SITE_MEDIA_CABLENEWS:
            creaturearray[CREATURE_HICK]=1000;
            break;
         case SITE_GOVERNMENT_POLICESTATION:
            if(law[LAW_DEATHPENALTY]==-2&&
               law[LAW_POLICEBEHAVIOR]==-2)creaturearray[CREATURE_DEATHSQUAD]=1000;
            else creaturearray[CREATURE_SWAT]=1000;

            creaturearray[CREATURE_SUPERHERO]=50*(abs(law[LAW_SUPERHUMANS])==2);
            break;
         case SITE_RESIDENTIAL_MAFIA:
            creaturearray[CREATURE_MAFIA_GOON] = 400;
              creaturearray[CREATURE_MAFIA_HITMAN] = 150;
              creaturearray[CREATURE_MAFIA_YOYIMBO] = 50;
            break;
         case SITE_BUSINESS_TERRAVITAE:
         case SITE_RESIDENTIAL_TERRAVITAE:
            creaturearray[CREATURE_TERRAVITAE_AGENT] += terra_vitae_juice / 10;
            creaturearray[CREATURE_AGENT] += 10;
            creaturearray[CREATURE_SOLDIER] += 5;
            creaturearray[CREATURE_SUPERHERO] += (5 + terra_vitae_juice / 100) * (abs(law[LAW_SUPERHUMANS]) == 2);
            break;
         case SITE_RESIDENTIAL_RESERVATION:
            if (law[LAW_AMERINDIANS] >= 0)
               creaturearray[CREATURE_AMERINDIAN_POLICE] += 100;
            else
               if(law[LAW_DEATHPENALTY]==-2&&
                  law[LAW_POLICEBEHAVIOR]==-2)creaturearray[CREATURE_DEATHSQUAD]=100;
               else if(law[LAW_POLICEBEHAVIOR]<=-1)creaturearray[CREATURE_GANGUNIT]=100;
               else creaturearray[CREATURE_COP]=100;
            break;
         case SITE_BUSINESS_CHURCH:
            creaturearray[CREATURE_HICK] += 50;
            if(law[LAW_DEATHPENALTY]==-2&&
               law[LAW_POLICEBEHAVIOR]==-2)creaturearray[CREATURE_DEATHSQUAD]=50;
            else if(law[LAW_POLICEBEHAVIOR]<=-1)creaturearray[CREATURE_GANGUNIT]=50;
            else creaturearray[CREATURE_COP]=50;
            
            creaturearray[CREATURE_SUPERHERO]=10*(abs(law[LAW_SUPERHUMANS])==2);
            break;
         case SITE_EVIL_SUPERVILLAIN: break; //ALWAYS at high security!
         default:
            if(law[LAW_DEATHPENALTY]==-2&&
               law[LAW_POLICEBEHAVIOR]==-2)creaturearray[CREATURE_DEATHSQUAD]=1000;
            else if(law[LAW_POLICEBEHAVIOR]<=-1)creaturearray[CREATURE_GANGUNIT]=1000;
            else creaturearray[CREATURE_COP]=1000;

            creaturearray[CREATURE_SUPERHERO]=10*(abs(law[LAW_SUPERHUMANS])==2);
            break;
      }
      if(siteonfire && law[LAW_FREESPEECH]!=-2)creaturearray[CREATURE_FIREFIGHTER]=1000;
   }

   if(location[cursite]->renting==RENTING_CCS)
   {
       creaturearray[CREATURE_CCS_VIGILANTE]+=50;
       creaturearray[CREATURE_CCS_SNIPER]+=10;
       creaturearray[CREATURE_CCS_MOLOTOV]+=10;
      creaturearray[CREATURE_PROSTITUTE]+=5;
      creaturearray[CREATURE_CRACKHEAD]+=5;
      creaturearray[CREATURE_PRIEST]+=5;
      creaturearray[CREATURE_RADIOPERSONALITY]+=5;
       
       if ((location[cursite]->type != SITE_BUSINESS_BARANDGRILL) && (location[cursite]->type != SITE_RESIDENTIAL_BOMBSHELTER) && (location[cursite]->type != SITE_OUTDOOR_BUNKER))
           creaturearray[CREATURE_CCS_ARCHCONSERVATIVE]+=5;

      for(int n=0;n<LCSrandom(6)+1;n++)
      {
         makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
         conservatise(encounter[encslot]);
         encslot++;
      }
   }
   else
   {
      switch(type)
      {
         case SITE_BUSINESS_CRACKHOUSE:
         {
            creaturearray[CREATURE_TEENAGER]+=100;
            creaturearray[CREATURE_MUSICIAN]+=1;
            creaturearray[CREATURE_MATHEMATICIAN]+=1;
            creaturearray[CREATURE_HSDROPOUT]+=30;
            creaturearray[CREATURE_BUM]+=200;
            if((law[LAW_NUCLEARPOWER]==-2)&&(law[LAW_POLLUTION]!=2))creaturearray[CREATURE_MUTANT]+=2;
            if(law[LAW_POLLUTION]==-2)creaturearray[CREATURE_MUTANT]+=2;
            if(law[LAW_POLLUTION]==-2&&
               law[LAW_NUCLEARPOWER]==-2)creaturearray[CREATURE_MUTANT]+=50;
            creaturearray[CREATURE_GANGMEMBER]+=200;
            creaturearray[CREATURE_CRACKHEAD]+=200;
            creaturearray[CREATURE_PROSTITUTE]+=200;
            creaturearray[CREATURE_BIKER]+=5;
            creaturearray[CREATURE_PAINTER]+=1;
            creaturearray[CREATURE_SCULPTOR]+=1;
            creaturearray[CREATURE_THIEF]+=3;
            creaturearray[CREATURE_ACTOR]+=1;
            creaturearray[CREATURE_JOURNALIST]+=2;
            if(endgamestate<ENDGAME_CCS_DEFEATED && endgamestate>ENDGAME_NONE)
               creaturearray[CREATURE_CCS_VIGILANTE]+=5;

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_BUSINESS_JUICEBAR:
         {
            creaturearray[CREATURE_TEENAGER]+=10;
            creaturearray[CREATURE_JUDGE_LIBERAL]+=1;
            creaturearray[CREATURE_COLLEGESTUDENT]+=10;
            creaturearray[CREATURE_GRADUATESTUDENT]+=3;
            creaturearray[CREATURE_MUSICIAN]+=2;
            creaturearray[CREATURE_MATHEMATICIAN]+=1;
            creaturearray[CREATURE_TEACHER]+=1;
            creaturearray[CREATURE_HSDROPOUT]+=1;
            creaturearray[CREATURE_ENGINEER]+=1;
            creaturearray[CREATURE_FASTFOODWORKER]+=1;
            creaturearray[CREATURE_BAKER]+=1;
            creaturearray[CREATURE_BARISTA]+=1;
            creaturearray[CREATURE_BARTENDER]+=1;
            creaturearray[CREATURE_TELEMARKETER]+=1;
            creaturearray[CREATURE_CARSALESMAN]+=1;
            creaturearray[CREATURE_OFFICEWORKER]+=1;
            creaturearray[CREATURE_MAILMAN]+=1;
            creaturearray[CREATURE_CHEF]+=1;
            creaturearray[CREATURE_NURSE]+=1;
            creaturearray[CREATURE_AMATEURMAGICIAN]+=1;
            creaturearray[CREATURE_HIPPIE]+=6;
            creaturearray[CREATURE_CRITIC_ART]+=1;
            creaturearray[CREATURE_CRITIC_MUSIC]+=1;
            creaturearray[CREATURE_AUTHOR]+=1;
            creaturearray[CREATURE_JOURNALIST]+=1;
            creaturearray[CREATURE_SOCIALITE]+=2;
            creaturearray[CREATURE_PROGRAMMER]+=1;
            creaturearray[CREATURE_RETIREE]+=1;
            creaturearray[CREATURE_PAINTER]+=1;
            creaturearray[CREATURE_SCULPTOR]+=1;
            creaturearray[CREATURE_DANCER]+=1;
            creaturearray[CREATURE_PHOTOGRAPHER]+=1;
            creaturearray[CREATURE_CAMERAMAN]+=1;
            creaturearray[CREATURE_HAIRSTYLIST]+=1;
            creaturearray[CREATURE_FASHIONDESIGNER]+=1;
            creaturearray[CREATURE_CLERK]+=1;
            creaturearray[CREATURE_THIEF]+=1;
            creaturearray[CREATURE_ACTOR]+=1;
            creaturearray[CREATURE_YOGAINSTRUCTOR]+=1;
            creaturearray[CREATURE_MARTIALARTIST]+=1;
             creaturearray[CREATURE_ATHLETE]+=2;
             creaturearray[CREATURE_CHEERLEADER]+=2;
            creaturearray[CREATURE_LOCKSMITH]+=1;

            creaturearray[CREATURE_TERRAVITAE_STUDENT]+=terra_vitae_health/4;
            creaturearray[CREATURE_TERRAVITAE_AGENT]+=(LCSrandom(500)<terra_vitae_juice)+(LCSrandom(20)<terra_vitae_health);
            creaturearray[CREATURE_TERRAVITAE_SPOUSE] += (creaturearray[CREATURE_TERRAVITAE_STUDENT] / 2) + creaturearray[CREATURE_TERRAVITAE_AGENT];
            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_BUSINESS_CIGARBAR:
         {
            if(sec||sitealarm==1)creaturearray[CREATURE_BOUNCER]+=100;
            else creaturearray[CREATURE_BOUNCER]+=10;
            if(sec)creaturearray[CREATURE_GUARDDOG]+=25;
            creaturearray[CREATURE_SCIENTIST_EMINENT]+=1;
            creaturearray[CREATURE_CORPORATE_MANAGER]+=30;
            creaturearray[CREATURE_COP]=+5;
            if(law[LAW_DEATHPENALTY]==-2&&
               law[LAW_POLICEBEHAVIOR]==-2)creaturearray[CREATURE_DEATHSQUAD]+=2;
            if(law[LAW_POLICEBEHAVIOR]<=-1)creaturearray[CREATURE_GANGUNIT]+=2;
            creaturearray[CREATURE_JUDGE_CONSERVATIVE]+=1;
            creaturearray[CREATURE_RADIOPERSONALITY]+=1;
            creaturearray[CREATURE_NEWSANCHOR]+=1;
            creaturearray[CREATURE_MILITARYOFFICER]+=1;
            creaturearray[CREATURE_LAWYER]+=15;
            creaturearray[CREATURE_DOCTOR]+=10;
            creaturearray[CREATURE_PSYCHOLOGIST]+=1;
            creaturearray[CREATURE_MUSICIAN]+=1;
            creaturearray[CREATURE_ENGINEER]+=10;
            creaturearray[CREATURE_BARTENDER]+=10;
            creaturearray[CREATURE_FOOTBALLCOACH]+=1;
            creaturearray[CREATURE_CRITIC_ART]+=1;
            creaturearray[CREATURE_CRITIC_MUSIC]+=1;
            creaturearray[CREATURE_AUTHOR]+=1;
            creaturearray[CREATURE_JOURNALIST]+=1;
            creaturearray[CREATURE_SOCIALITE]+=2;
            creaturearray[CREATURE_RETIREE]+=1;
            creaturearray[CREATURE_PAINTER]+=1;
            creaturearray[CREATURE_SCULPTOR]+=1;
            creaturearray[CREATURE_DANCER]+=1;
            creaturearray[CREATURE_PHOTOGRAPHER]+=1;
            creaturearray[CREATURE_FASHIONDESIGNER]+=1;
            creaturearray[CREATURE_THIEF]+=1;
            creaturearray[CREATURE_ACTOR]+=1;
            creaturearray[CREATURE_ATHLETE]+=1;
            creaturearray[CREATURE_FIREFIGHTER]+=1;
            creaturearray[CREATURE_LOCKSMITH]+=1;
            if(endgamestate<ENDGAME_CCS_DEFEATED && endgamestate>ENDGAME_NONE)
               creaturearray[CREATURE_CCS_VIGILANTE]+=5;

            creaturearray[CREATURE_MAFIA_DON]+=2;
            creaturearray[CREATURE_MAFIA_GOON]+=10;
             creaturearray[CREATURE_MAFIA_HITMAN]+=5;
             creaturearray[CREATURE_MAFIA_YOYIMBO]+=3;

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_GOVERNMENT_WHITE_HOUSE:
         {
            creaturearray[CREATURE_SCIENTIST_EMINENT]+=1;
            creaturearray[CREATURE_WORKER_JANITOR]+=2;
            creaturearray[CREATURE_WORKER_SECRETARY]+=2;
            creaturearray[CREATURE_TEENAGER]+=1;
            creaturearray[CREATURE_JUDGE_LIBERAL]+=1;
            creaturearray[CREATURE_JUDGE_CONSERVATIVE]+=1;
            creaturearray[CREATURE_AGENT]+=2;
            if(sec)creaturearray[CREATURE_SECRET_SERVICE]+=100;
            else creaturearray[CREATURE_SECRET_SERVICE]+=5;
            if(endgamestate<ENDGAME_CCS_DEFEATED && endgamestate>ENDGAME_NONE && exec[EXEC_PRESIDENT] < ALIGN_CONSERVATIVE)
               creaturearray[CREATURE_CCS_ARCHCONSERVATIVE]+=1;
            creaturearray[CREATURE_MILITARYOFFICER]+=3;
            creaturearray[CREATURE_LAWYER]+=3;
            creaturearray[CREATURE_DOCTOR]+=1;
            creaturearray[CREATURE_COLLEGESTUDENT]+=1;
            creaturearray[CREATURE_TEACHER]+=1;
            creaturearray[CREATURE_OFFICEWORKER]+=5;
            creaturearray[CREATURE_FOOTBALLCOACH]+=1;
            creaturearray[CREATURE_CHEF]+=1;
            creaturearray[CREATURE_VETERAN]+=1;
            creaturearray[CREATURE_JOURNALIST]+=2;
            creaturearray[CREATURE_SOCIALITE]+=1;
            creaturearray[CREATURE_PHOTOGRAPHER]+=2;
            creaturearray[CREATURE_CAMERAMAN]+=1;
            creaturearray[CREATURE_HAIRSTYLIST]+=1;
            creaturearray[CREATURE_CLERK]+=5;
            creaturearray[CREATURE_ACTOR]+=1;
            creaturearray[CREATURE_ATHLETE]+=1;
             creaturearray[CREATURE_CHEERLEADER]+=1;

            creaturearray[CREATURE_AGENCYASSASSIN]+=1;
            if(exec[EXEC_PRESIDENT]<ALIGN_MODERATE)
               creaturearray[CREATURE_SUPERHERO]+=2*(law[LAW_SUPERHUMANS]==-2);
            else if(exec[EXEC_PRESIDENT]>ALIGN_MODERATE)
               creaturearray[CREATURE_SUPERHERO]+=2*(law[LAW_SUPERHUMANS]==2)+necstate*wilderness_health/(WILDERNESS_HEALTH_MAXIMUM / 2);
            if(abs(attitude[VIEW_SUPERHUMANS]-(50+20*law[LAW_SUPERHUMANS]))>50)
               creaturearray[CREATURE_SUPERCRIMINAL]+=1;
            creaturearray[CREATURE_SUPERCRIMINAL]+=necstate;

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_OUTDOOR_PUBLICPARK:
         case SITE_BUSINESS_LATTESTAND:
         case SITE_OUTDOOR_PLAZA:
         {
            creaturearray[CREATURE_SECURITYGUARD]+=5;
            creaturearray[CREATURE_SCIENTIST_LABTECH]+=10;
            creaturearray[CREATURE_SCIENTIST_EMINENT]+=1;
            creaturearray[CREATURE_CORPORATE_MANAGER]+=10;
            creaturearray[CREATURE_WORKER_JANITOR]+=5;
            if(law[LAW_LABOR]<2)creaturearray[CREATURE_WORKER_FACTORY_NONUNION]+=5;
            creaturearray[CREATURE_WORKER_SECRETARY]+=15;
            if(law[LAW_LABOR]>=0)creaturearray[CREATURE_WORKER_FACTORY_UNION]+=5;
            creaturearray[CREATURE_TEENAGER]+=5;
            creaturearray[CREATURE_COP]+=5;
            if(law[LAW_DEATHPENALTY]==-2&&
                law[LAW_POLICEBEHAVIOR]==-2)creaturearray[CREATURE_DEATHSQUAD]+=2;
            if(law[LAW_POLICEBEHAVIOR]<=-1)creaturearray[CREATURE_GANGUNIT]+=2;
            creaturearray[CREATURE_JUDGE_LIBERAL]+=1;
            creaturearray[CREATURE_JUDGE_CONSERVATIVE]+=1;
            creaturearray[CREATURE_AGENT]+=1;
            if(endgamestate<ENDGAME_CCS_DEFEATED && endgamestate>ENDGAME_NONE)
               creaturearray[CREATURE_CCS_VIGILANTE]+=endgamestate*4;
            creaturearray[CREATURE_RADIOPERSONALITY]+=1;
            creaturearray[CREATURE_NEWSANCHOR]+=1;
            creaturearray[CREATURE_MILITARYOFFICER]+=1;
            creaturearray[CREATURE_LAWYER]+=5;
            creaturearray[CREATURE_DOCTOR]+=5;
            creaturearray[CREATURE_PSYCHOLOGIST]+=1;
            creaturearray[CREATURE_NURSE]+=5;
            creaturearray[CREATURE_SEWERWORKER]+=1;
            creaturearray[CREATURE_COLLEGESTUDENT]+=30;
            creaturearray[CREATURE_GRADUATESTUDENT]+=3;
            creaturearray[CREATURE_MUSICIAN]+=5;
            creaturearray[CREATURE_MATHEMATICIAN]+=5;
            creaturearray[CREATURE_TEACHER]+=5;
            creaturearray[CREATURE_HSDROPOUT]+=1;
            creaturearray[CREATURE_BUM]+=1;
            if((law[LAW_NUCLEARPOWER]==-2)&&(law[LAW_POLLUTION]!=2))creaturearray[CREATURE_MUTANT]+=1;
            if(law[LAW_POLLUTION]==-2)creaturearray[CREATURE_MUTANT]+=1;
            if(law[LAW_POLLUTION]==-2&&
               law[LAW_NUCLEARPOWER]==-2)creaturearray[CREATURE_MUTANT]+=2;
            creaturearray[CREATURE_GANGMEMBER]+=5-law[LAW_DRUGS]-law[LAW_PRISONS]; // Is this backwards? Should they appear more often with L+ laws or C+ laws?
            creaturearray[CREATURE_CRACKHEAD]+=1;
            creaturearray[CREATURE_PRIEST]+=1;
            creaturearray[CREATURE_ENGINEER]+=5;
            creaturearray[CREATURE_FASTFOODWORKER]+=5;
            creaturearray[CREATURE_BAKER]+=1;
            creaturearray[CREATURE_BARISTA]+=10;
            creaturearray[CREATURE_BARTENDER]+=1;
            creaturearray[CREATURE_TELEMARKETER]+=5;
            creaturearray[CREATURE_CARSALESMAN]+=3;
            creaturearray[CREATURE_OFFICEWORKER]+=10;
            creaturearray[CREATURE_FOOTBALLCOACH]+=1;
            creaturearray[CREATURE_PROSTITUTE]+=1;
            creaturearray[CREATURE_MAILMAN]+=1;
            creaturearray[CREATURE_GARBAGEMAN]+=1;
            creaturearray[CREATURE_PLUMBER]+=1;
            creaturearray[CREATURE_CHEF]+=1;
            creaturearray[CREATURE_CONSTRUCTIONWORKER]+=3;
            creaturearray[CREATURE_AMATEURMAGICIAN]+=1;
            creaturearray[CREATURE_MERC]+=1;
            creaturearray[CREATURE_SOLDIER]+=1;
            creaturearray[CREATURE_VETERAN]+=3;
            if(law[LAW_DEATHPENALTY]==-2&&
               law[LAW_POLICEBEHAVIOR]==-2)creaturearray[CREATURE_EDUCATOR]+=1;
            else creaturearray[CREATURE_PRISONGUARD]+=1;
            creaturearray[CREATURE_HIPPIE]+=1;
            creaturearray[CREATURE_CRITIC_ART]+=1;
            creaturearray[CREATURE_CRITIC_MUSIC]+=1;
            creaturearray[CREATURE_AUTHOR]+=1;
            creaturearray[CREATURE_JOURNALIST]+=1;
            creaturearray[CREATURE_SOCIALITE]+=1;
            creaturearray[CREATURE_BIKER]+=1;
            creaturearray[CREATURE_TRUCKER]+=1;
            creaturearray[CREATURE_TAXIDRIVER]+=1;
            creaturearray[CREATURE_PROGRAMMER]+=5;
            creaturearray[CREATURE_RETIREE]+=3;
            creaturearray[CREATURE_PAINTER]+=1;
            creaturearray[CREATURE_SCULPTOR]+=1;
            creaturearray[CREATURE_DANCER]+=1;
            creaturearray[CREATURE_PHOTOGRAPHER]+=1;
            creaturearray[CREATURE_CAMERAMAN]+=1;
            creaturearray[CREATURE_HAIRSTYLIST]+=1;
            creaturearray[CREATURE_FASHIONDESIGNER]+=1;
            creaturearray[CREATURE_CLERK]+=1;
            creaturearray[CREATURE_THIEF]+=1;
            creaturearray[CREATURE_ACTOR]+=1;
            creaturearray[CREATURE_YOGAINSTRUCTOR]+=1;
            creaturearray[CREATURE_MARTIALARTIST]+=1;
            creaturearray[CREATURE_ATHLETE]+=1;
             creaturearray[CREATURE_CHEERLEADER]+=2;
            creaturearray[CREATURE_FIREFIGHTER]+=1;
            creaturearray[CREATURE_LOCKSMITH]+=1;

            creaturearray[CREATURE_MAFIA_GOON]+=2-law[LAW_DRUGS]/2;
             creaturearray[CREATURE_MAFIA_HITMAN]+=1+(type==SITE_OUTDOOR_PUBLICPARK);
             creaturearray[CREATURE_MAFIA_YOYIMBO]+=1;
            if(type==SITE_OUTDOOR_PUBLICPARK)
            {
               creaturearray[CREATURE_AMERINDIAN_SHAMAN]+=law[LAW_AMERINDIANS]>0&&law[LAW_RELIGION]>0;
               creaturearray[CREATURE_TERRAVITAE_AGENT]+=(LCSrandom(500)<terra_vitae_juice)+(LCSrandom(20)<terra_vitae_health);
               creaturearray[CREATURE_TERRAVITAE_STUDENT]+=terra_vitae_health/4;
               creaturearray[CREATURE_TERRAVITAE_SPOUSE]+=terra_vitae_health/8;
            }
            
            creaturearray[CREATURE_SUPERHERO]+=necstate+2*(abs(law[LAW_SUPERHUMANS])==2);
            if(abs(attitude[VIEW_SUPERHUMANS]-(50+20*law[LAW_SUPERHUMANS]))>50)
               creaturearray[CREATURE_SUPERCRIMINAL]+=1;
            creaturearray[CREATURE_SUPERCRIMINAL]+=necstate;
            creaturearray[CREATURE_SUPERMINION]+=get_supervillain_minion_probability_by_city(location[cursite]->city);
            
            if (type==SITE_OUTDOOR_PLAZA)
            {
               creaturearray[CREATURE_SUPERHERO] *= 5;
               creaturearray[CREATURE_SUPERCRIMINAL] *= 2;
            }

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_BUSINESS_VEGANCOOP:
         {
            creaturearray[CREATURE_TEENAGER]+=5;
            creaturearray[CREATURE_JUDGE_LIBERAL]+=1;
            creaturearray[CREATURE_COLLEGESTUDENT]+=50;
            creaturearray[CREATURE_GRADUATESTUDENT]+=10;
            creaturearray[CREATURE_MUSICIAN]+=20;
            creaturearray[CREATURE_MATHEMATICIAN]+=1;
            creaturearray[CREATURE_TEACHER]+=1;
            creaturearray[CREATURE_HSDROPOUT]+=10;
            creaturearray[CREATURE_BUM]+=1;
            if((law[LAW_NUCLEARPOWER]==-2)&&(law[LAW_POLLUTION]!=2))creaturearray[CREATURE_MUTANT]+=1;
            if(law[LAW_POLLUTION]==-2)creaturearray[CREATURE_MUTANT]+=1;
            if(law[LAW_POLLUTION]==-2&&
               law[LAW_NUCLEARPOWER]==-2)creaturearray[CREATURE_MUTANT]+=2;
            creaturearray[CREATURE_HIPPIE]+=50;
            creaturearray[CREATURE_CRITIC_ART]+=1;
            creaturearray[CREATURE_CRITIC_MUSIC]+=1;
            creaturearray[CREATURE_AUTHOR]+=1;
            creaturearray[CREATURE_JOURNALIST]+=1;
            creaturearray[CREATURE_RETIREE]+=1;
            creaturearray[CREATURE_PAINTER]+=1;
            creaturearray[CREATURE_SCULPTOR]+=1;
            creaturearray[CREATURE_DANCER]+=1;
            creaturearray[CREATURE_PHOTOGRAPHER]+=1;
            creaturearray[CREATURE_YOGAINSTRUCTOR]+=2;
            
            creaturearray[CREATURE_TERRAVITAE_STUDENT]+=terra_vitae_health / 2;
            creaturearray[CREATURE_TERRAVITAE_SPOUSE]+=terra_vitae_health / 4;

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_BUSINESS_INTERNETCAFE:
         {
            creaturearray[CREATURE_SCIENTIST_LABTECH]+=5;
            creaturearray[CREATURE_CORPORATE_MANAGER]+=3;
            creaturearray[CREATURE_TEENAGER]+=15;
            creaturearray[CREATURE_LAWYER]+=3;
            creaturearray[CREATURE_COLLEGESTUDENT]+=25;
            creaturearray[CREATURE_GRADUATESTUDENT]+=5;
            creaturearray[CREATURE_MUSICIAN]+=2;
            creaturearray[CREATURE_MATHEMATICIAN]+=1;
            creaturearray[CREATURE_TEACHER]+=5;
            creaturearray[CREATURE_ENGINEER]+=15;
            creaturearray[CREATURE_DOCTOR]+=1;
            creaturearray[CREATURE_BARISTA]+=10;
            creaturearray[CREATURE_CARSALESMAN]+=3;
            creaturearray[CREATURE_OFFICEWORKER]+=15;
            creaturearray[CREATURE_WORKER_SECRETARY]+=5;
            creaturearray[CREATURE_HIPPIE]+=1;
            creaturearray[CREATURE_PROGRAMMER]+=15;
            creaturearray[CREATURE_RETIREE]+=5;
            creaturearray[CREATURE_PAINTER]+=1;
            creaturearray[CREATURE_SCULPTOR]+=1;
            creaturearray[CREATURE_DANCER]+=1;
            creaturearray[CREATURE_PHOTOGRAPHER]+=1;
            creaturearray[CREATURE_CAMERAMAN]+=1;
            creaturearray[CREATURE_CLERK]+=1;
            creaturearray[CREATURE_LOCKSMITH]+=1;

            creaturearray[CREATURE_TERRAVITAE_STUDENT]+=terra_vitae_health/4;

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         default:
         case SITE_RESIDENTIAL_SHELTER:
         {
            creaturearray[CREATURE_WORKER_JANITOR]+=5;
            creaturearray[CREATURE_TEENAGER]+=20;
            creaturearray[CREATURE_MUSICIAN]+=3;
            creaturearray[CREATURE_MATHEMATICIAN]+=1;
            creaturearray[CREATURE_BUM]+=200;
            if((law[LAW_NUCLEARPOWER]==-2)&&(law[LAW_POLLUTION]!=2))creaturearray[CREATURE_MUTANT]+=2;
            if(law[LAW_POLLUTION]==-2)creaturearray[CREATURE_MUTANT]+=2;
            if(law[LAW_POLLUTION]==-2&&
               law[LAW_NUCLEARPOWER]==-2)creaturearray[CREATURE_MUTANT]+=50;
            creaturearray[CREATURE_GANGMEMBER]+=5;
            creaturearray[CREATURE_CRACKHEAD]+=50;
            creaturearray[CREATURE_PROSTITUTE]+=10;
            creaturearray[CREATURE_AMATEURMAGICIAN]+=1;
            creaturearray[CREATURE_HIPPIE]+=1;
            creaturearray[CREATURE_NURSE]+=5;
            creaturearray[CREATURE_BIKER]+=1;
            creaturearray[CREATURE_PAINTER]+=1;
            creaturearray[CREATURE_SCULPTOR]+=1;
            creaturearray[CREATURE_DANCER]+=1;
            creaturearray[CREATURE_PHOTOGRAPHER]+=1;
            creaturearray[CREATURE_THIEF]+=5;
            creaturearray[CREATURE_ACTOR]+=1;

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_RESIDENTIAL_TENEMENT:
         {
            creaturearray[CREATURE_SECURITYGUARD]+=1;
            creaturearray[CREATURE_SCIENTIST_LABTECH]+=1;
            creaturearray[CREATURE_WORKER_JANITOR]+=3;
            if(law[LAW_LABOR]<2)creaturearray[CREATURE_WORKER_FACTORY_NONUNION]+=1;
            creaturearray[CREATURE_WORKER_SECRETARY]+=2;
            if(law[LAW_LABOR]>=0)creaturearray[CREATURE_WORKER_FACTORY_UNION]+=1;
            creaturearray[CREATURE_TEENAGER]+=5;
            creaturearray[CREATURE_SEWERWORKER]+=1;
            creaturearray[CREATURE_COLLEGESTUDENT]+=1;
            creaturearray[CREATURE_GRADUATESTUDENT]+=1;
            creaturearray[CREATURE_MUSICIAN]+=1;
            creaturearray[CREATURE_MATHEMATICIAN]+=1;
            creaturearray[CREATURE_TEACHER]+=1;
            creaturearray[CREATURE_HSDROPOUT]+=3;
            creaturearray[CREATURE_BUM]+=3;
            if((law[LAW_NUCLEARPOWER]==-2)&&(law[LAW_POLLUTION]!=2))creaturearray[CREATURE_MUTANT]+=2;
            if(law[LAW_POLLUTION]==-2)creaturearray[CREATURE_MUTANT]+=2;
            if(law[LAW_POLLUTION]==-2&&
               law[LAW_NUCLEARPOWER]==-2)creaturearray[CREATURE_MUTANT]+=5;
            creaturearray[CREATURE_GANGMEMBER]+=3;
            creaturearray[CREATURE_CRACKHEAD]+=3;
            creaturearray[CREATURE_FASTFOODWORKER]+=1;
            creaturearray[CREATURE_BARISTA]+=1;
            creaturearray[CREATURE_BARTENDER]+=1;
            creaturearray[CREATURE_TELEMARKETER]+=1;
            creaturearray[CREATURE_CARSALESMAN]+=1;
            creaturearray[CREATURE_OFFICEWORKER]+=1;
            creaturearray[CREATURE_PROSTITUTE]+=3;
            creaturearray[CREATURE_MAILMAN]+=1;
            creaturearray[CREATURE_GARBAGEMAN]+=1;
            creaturearray[CREATURE_CONSTRUCTIONWORKER]+=1;
            creaturearray[CREATURE_AMATEURMAGICIAN]+=1;
            creaturearray[CREATURE_HICK]+=1;
            creaturearray[CREATURE_SOLDIER]+=1;
            creaturearray[CREATURE_VETERAN]+=2;
            if(law[LAW_DEATHPENALTY]==-2&&
               law[LAW_POLICEBEHAVIOR]==-2)creaturearray[CREATURE_EDUCATOR]+=1;
            else creaturearray[CREATURE_PRISONGUARD]+=1;
            creaturearray[CREATURE_HIPPIE]+=1;
            creaturearray[CREATURE_BIKER]+=1;
            creaturearray[CREATURE_TAXIDRIVER]+=1;
            creaturearray[CREATURE_RETIREE]+=1;
            creaturearray[CREATURE_PAINTER]+=1;
            creaturearray[CREATURE_SCULPTOR]+=1;
            creaturearray[CREATURE_DANCER]+=1;
            creaturearray[CREATURE_PHOTOGRAPHER]+=1;
            creaturearray[CREATURE_HAIRSTYLIST]+=1;
            creaturearray[CREATURE_CLERK]+=1;
            creaturearray[CREATURE_THIEF]+=1;
            creaturearray[CREATURE_ACTOR]+=1;
            creaturearray[CREATURE_FIREFIGHTER]+=1;
            creaturearray[CREATURE_LOCKSMITH]+=1;

            creaturearray[CREATURE_MAFIA_GOON]+=2;
            if(law[LAW_AMERINDIANS]==-1||law[LAW_AMERINDIANS]==0)
               creaturearray[CREATURE_AMERINDIAN_CITIZEN]+=4;

            int encnum=1;
            if(mode==GAMEMODE_SITE && !(levelmap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED))
               encnum=4;
            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_RESIDENTIAL_APARTMENT:
         {
            creaturearray[CREATURE_SECURITYGUARD]+=1;
            creaturearray[CREATURE_SCIENTIST_LABTECH]=1;
            creaturearray[CREATURE_CORPORATE_MANAGER]=1;
            creaturearray[CREATURE_WORKER_JANITOR]=1;
            if(law[LAW_LABOR]<2)creaturearray[CREATURE_WORKER_FACTORY_NONUNION]=1;
            creaturearray[CREATURE_WORKER_SECRETARY]=1;
            if(law[LAW_LABOR]>=0)creaturearray[CREATURE_WORKER_FACTORY_UNION]=1;
            creaturearray[CREATURE_TEENAGER]=3;
            creaturearray[CREATURE_COP]+=1;
            if(law[LAW_DEATHPENALTY]==-2&&
               law[LAW_POLICEBEHAVIOR]==-2)creaturearray[CREATURE_DEATHSQUAD]+=1;
            if(law[LAW_POLICEBEHAVIOR]<=-1)creaturearray[CREATURE_GANGUNIT]+=1;
            creaturearray[CREATURE_LAWYER]=1;
            creaturearray[CREATURE_SEWERWORKER]=1;
            creaturearray[CREATURE_COLLEGESTUDENT]=1;
            creaturearray[CREATURE_GRADUATESTUDENT]=1;
            creaturearray[CREATURE_MUSICIAN]=1;
            creaturearray[CREATURE_MATHEMATICIAN]=1;
            creaturearray[CREATURE_TEACHER]=1;
            creaturearray[CREATURE_PRIEST]=1;
            creaturearray[CREATURE_ENGINEER]=1;
            creaturearray[CREATURE_FASTFOODWORKER]=1;
            creaturearray[CREATURE_BAKER]=1;
            creaturearray[CREATURE_BARISTA]=1;
            creaturearray[CREATURE_BARTENDER]=1;
            creaturearray[CREATURE_TELEMARKETER]=1;
            creaturearray[CREATURE_CARSALESMAN]=1;
            creaturearray[CREATURE_OFFICEWORKER]=1;
            creaturearray[CREATURE_FOOTBALLCOACH]=1;
            creaturearray[CREATURE_MAILMAN]=1;
            creaturearray[CREATURE_DOCTOR]=1;
            creaturearray[CREATURE_PSYCHOLOGIST]+=1;
            creaturearray[CREATURE_NURSE]=1;
            creaturearray[CREATURE_GARBAGEMAN]=1;
            creaturearray[CREATURE_PLUMBER]=1;
            creaturearray[CREATURE_CHEF]=1;
            creaturearray[CREATURE_CONSTRUCTIONWORKER]=1;
            creaturearray[CREATURE_AMATEURMAGICIAN]=1;
            creaturearray[CREATURE_SOLDIER]=1;
            creaturearray[CREATURE_VETERAN]=2;
            if(law[LAW_DEATHPENALTY]==-2&&
               law[LAW_POLICEBEHAVIOR]==-2)creaturearray[CREATURE_EDUCATOR]+=1;
            else creaturearray[CREATURE_PRISONGUARD]+=1;
            creaturearray[CREATURE_HIPPIE]=1;
            creaturearray[CREATURE_CRITIC_ART]=1;
            creaturearray[CREATURE_CRITIC_MUSIC]=1;
            creaturearray[CREATURE_AUTHOR]=1;
            creaturearray[CREATURE_JOURNALIST]=1;
            creaturearray[CREATURE_TAXIDRIVER]=1;
            creaturearray[CREATURE_PROGRAMMER]=1;
            creaturearray[CREATURE_RETIREE]=1;
            creaturearray[CREATURE_PAINTER]=1;
            creaturearray[CREATURE_SCULPTOR]=1;
            creaturearray[CREATURE_DANCER]=1;
            creaturearray[CREATURE_PHOTOGRAPHER]=1;
            creaturearray[CREATURE_CAMERAMAN]=1;
            creaturearray[CREATURE_HAIRSTYLIST]=1;
            creaturearray[CREATURE_CLERK]=1;
            creaturearray[CREATURE_THIEF]=1;
            creaturearray[CREATURE_ACTOR]=1;
            creaturearray[CREATURE_YOGAINSTRUCTOR]=1;
            creaturearray[CREATURE_MARTIALARTIST]+=1;
            creaturearray[CREATURE_ATHLETE]=1;
             creaturearray[CREATURE_CHEERLEADER]+=1;
            creaturearray[CREATURE_FIREFIGHTER]+=1;
            creaturearray[CREATURE_LOCKSMITH]+=1;

            if(abs(attitude[VIEW_SUPERHUMANS]-(50+20*law[LAW_SUPERHUMANS]))>50)
               creaturearray[CREATURE_SUPERCRIMINAL]+=1;
            creaturearray[CREATURE_SUPERCRIMINAL]+=necstate;
            if(law[LAW_AMERINDIANS]==1)
               creaturearray[CREATURE_AMERINDIAN_CITIZEN]+=2;
            creaturearray[CREATURE_TERRAVITAE_STUDENT] = terra_vitae_health / 4;
            creaturearray[CREATURE_TERRAVITAE_SPOUSE] = terra_vitae_health / 4;

            int encnum=1;
            if(mode==GAMEMODE_SITE && !(levelmap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED))
               encnum=4;
            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_BUSINESS_BANK:
         {
            if(mode==GAMEMODE_SITE && !(levelmap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED))
            {
               if(sec) creaturearray[CREATURE_MERC]=100;
               else creaturearray[CREATURE_SECURITYGUARD]=50;
               creaturearray[CREATURE_BANK_MANAGER]=20;
               creaturearray[CREATURE_SCIENTIST_LABTECH]=1;
               creaturearray[CREATURE_WORKER_JANITOR]=1;
               if(law[LAW_LABOR]<2)creaturearray[CREATURE_WORKER_FACTORY_NONUNION]=1;
               creaturearray[CREATURE_WORKER_SECRETARY]=1;
               if(law[LAW_LABOR]>=0)creaturearray[CREATURE_WORKER_FACTORY_UNION]=1;
               creaturearray[CREATURE_TEENAGER]=3;
               creaturearray[CREATURE_COP]+=1;
               if(law[LAW_DEATHPENALTY]==-2&&
                  law[LAW_POLICEBEHAVIOR]==-2)creaturearray[CREATURE_DEATHSQUAD]+=1;
               if(law[LAW_POLICEBEHAVIOR]<=-1)creaturearray[CREATURE_GANGUNIT]+=1;
               creaturearray[CREATURE_LAWYER]=1;
               creaturearray[CREATURE_SEWERWORKER]=1;
               creaturearray[CREATURE_COLLEGESTUDENT]=1;
               creaturearray[CREATURE_MUSICIAN]=1;
               creaturearray[CREATURE_MATHEMATICIAN]=1;
               creaturearray[CREATURE_TEACHER]=1;
               creaturearray[CREATURE_PRIEST]=1;
               creaturearray[CREATURE_ENGINEER]=1;
               creaturearray[CREATURE_FASTFOODWORKER]=1;
               creaturearray[CREATURE_BAKER]=1;
               creaturearray[CREATURE_BARISTA]=1;
               creaturearray[CREATURE_BARTENDER]=1;
               creaturearray[CREATURE_TELEMARKETER]=1;
               creaturearray[CREATURE_CARSALESMAN]=1;
               creaturearray[CREATURE_OFFICEWORKER]=1;
               creaturearray[CREATURE_FOOTBALLCOACH]=1;
               creaturearray[CREATURE_MAILMAN]=1;
               creaturearray[CREATURE_DOCTOR]=1;
               creaturearray[CREATURE_PSYCHOLOGIST]+=1;
               creaturearray[CREATURE_NURSE]=1;
               creaturearray[CREATURE_GARBAGEMAN]=1;
               creaturearray[CREATURE_PLUMBER]=1;
               creaturearray[CREATURE_CHEF]=1;
               creaturearray[CREATURE_CONSTRUCTIONWORKER]=1;
               creaturearray[CREATURE_AMATEURMAGICIAN]=1;
               creaturearray[CREATURE_SOLDIER]=1;
               creaturearray[CREATURE_VETERAN]=2;
               if(law[LAW_DEATHPENALTY]==-2&&
                  law[LAW_POLICEBEHAVIOR]==-2)creaturearray[CREATURE_EDUCATOR]+=1;
               else creaturearray[CREATURE_PRISONGUARD]+=1;
               creaturearray[CREATURE_HIPPIE]=1;
               creaturearray[CREATURE_CRITIC_ART]=1;
               creaturearray[CREATURE_CRITIC_MUSIC]=1;
               creaturearray[CREATURE_AUTHOR]=1;
               creaturearray[CREATURE_JOURNALIST]=1;
               creaturearray[CREATURE_TAXIDRIVER]=1;
               creaturearray[CREATURE_PROGRAMMER]=1;
               creaturearray[CREATURE_RETIREE]=1;
               creaturearray[CREATURE_PAINTER]=1;
               creaturearray[CREATURE_SCULPTOR]=1;
               creaturearray[CREATURE_DANCER]=1;
               creaturearray[CREATURE_PHOTOGRAPHER]=1;
               creaturearray[CREATURE_CAMERAMAN]=1;
               creaturearray[CREATURE_HAIRSTYLIST]=1;
               creaturearray[CREATURE_CLERK]=1;
               creaturearray[CREATURE_THIEF]=1;
               creaturearray[CREATURE_ACTOR]=1;
               creaturearray[CREATURE_YOGAINSTRUCTOR]=1;
               creaturearray[CREATURE_MARTIALARTIST]+=1;
               creaturearray[CREATURE_ATHLETE]=1;
               creaturearray[CREATURE_FIREFIGHTER]+=1;
               creaturearray[CREATURE_LOCKSMITH]+=1;

               creaturearray[CREATURE_SUPERHERO]+=necstate+2*(abs(law[LAW_SUPERHUMANS])==2);
               if(abs(attitude[VIEW_SUPERHUMANS]-(50+20*law[LAW_SUPERHUMANS]))>50)
                  creaturearray[CREATURE_SUPERCRIMINAL]+=5;
               creaturearray[CREATURE_SUPERCRIMINAL]+=necstate*5;
               creaturearray[CREATURE_SUPERMINION]+=2*get_supervillain_minion_probability_by_city(location[cursite]->city);
            }
            else
            {
               if(sec) creaturearray[CREATURE_MERC]=2000;
               else creaturearray[CREATURE_SECURITYGUARD]=1000;
               creaturearray[CREATURE_BANK_MANAGER]=200;
               creaturearray[CREATURE_THIEF]=5;

               creaturearray[CREATURE_SUPERHERO]+=(necstate+2*(abs(law[LAW_SUPERHUMANS])==2))*50;
               if(abs(attitude[VIEW_SUPERHUMANS]-(50+20*law[LAW_SUPERHUMANS]))>50)
                  creaturearray[CREATURE_SUPERCRIMINAL]+=10;
               creaturearray[CREATURE_SUPERCRIMINAL]+=necstate*10;
               creaturearray[CREATURE_SUPERMINION]+=2*get_supervillain_minion_probability_by_city(location[cursite]->city);
            }

            int encnum=1;
            if(mode==GAMEMODE_SITE && !(levelmap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED))
               encnum=4;
            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
         {
            if(mode==GAMEMODE_SITE && !(levelmap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED))
            {
               if(sec)creaturearray[CREATURE_SECURITYGUARD]+=100;
               else creaturearray[CREATURE_SECURITYGUARD]+=10;
               if(sec)creaturearray[CREATURE_GUARDDOG]+=50;
            }
               else if(mode==GAMEMODE_SITE && sec)
               {
                   //inside someone's room when security is high. Might meet a policeman.
                   if(law[LAW_DEATHPENALTY]==-2&&law[LAW_POLICEBEHAVIOR]==-2)
                       creaturearray[CREATURE_DEATHSQUAD]+=5;
                   if(law[LAW_POLICEBEHAVIOR]<=-1)
                       creaturearray[CREATURE_GANGUNIT]+=10;
                   creaturearray[CREATURE_COP]+=15;
               }
            creaturearray[CREATURE_SCIENTIST_EMINENT]+=1;
            creaturearray[CREATURE_CORPORATE_MANAGER]+=5;
            creaturearray[CREATURE_WORKER_JANITOR]=5;
            creaturearray[CREATURE_WORKER_SECRETARY]=1;
            creaturearray[CREATURE_TEENAGER]=3;
            creaturearray[CREATURE_JUDGE_LIBERAL]=1;
            creaturearray[CREATURE_JUDGE_CONSERVATIVE]=1;
            creaturearray[CREATURE_RADIOPERSONALITY]=1;
            creaturearray[CREATURE_NEWSANCHOR]=1;
            creaturearray[CREATURE_LAWYER]=5;
            creaturearray[CREATURE_DOCTOR]=5;
            creaturearray[CREATURE_PSYCHOLOGIST]+=1;
            creaturearray[CREATURE_NURSE]=1;
            creaturearray[CREATURE_COLLEGESTUDENT]=1;
            creaturearray[CREATURE_GRADUATESTUDENT]=1;
            creaturearray[CREATURE_MUSICIAN]=1;
            creaturearray[CREATURE_PROSTITUTE]=3;
            creaturearray[CREATURE_MAILMAN]=1;
            creaturearray[CREATURE_CRITIC_ART]=1;
            creaturearray[CREATURE_CRITIC_MUSIC]=1;
            creaturearray[CREATURE_AUTHOR]=1;
            creaturearray[CREATURE_JOURNALIST]=1;
            creaturearray[CREATURE_SOCIALITE]=2;
            creaturearray[CREATURE_PAINTER]=1;
            creaturearray[CREATURE_SCULPTOR]=1;
            creaturearray[CREATURE_DANCER]=1;
            creaturearray[CREATURE_PHOTOGRAPHER]=1;
            creaturearray[CREATURE_FASHIONDESIGNER]=1;
            creaturearray[CREATURE_THIEF]=1;
            creaturearray[CREATURE_ACTOR]=1;
            creaturearray[CREATURE_ATHLETE]=1;
            creaturearray[CREATURE_LOCKSMITH]+=1;
            creaturearray[CREATURE_MAFIA_HITMAN]+=1;
            creaturearray[CREATURE_MAFIA_LADY]+=1;
             creaturearray[CREATURE_MAFIA_YOYIMBO]+=1;
            creaturearray[CREATURE_AGENCYASSASSIN]+=1;
            if(law[LAW_AMERINDIANS]==2)
               creaturearray[CREATURE_AMERINDIAN_CITIZEN]+=6;
            if(abs(attitude[VIEW_SUPERHUMANS]-(50+20*law[LAW_SUPERHUMANS]))>50)
               creaturearray[CREATURE_SUPERCRIMINAL]+=3;
            creaturearray[CREATURE_SUPERCRIMINAL]+=necstate*3;
            creaturearray[CREATURE_TERRAVITAE_AGENT] = terra_vitae_juice / 250;
            creaturearray[CREATURE_TERRAVITAE_SPOUSE] = (terra_vitae_juice + (100 * terra_vitae_health)) / 800;

            int encnum=1;
            if(mode==GAMEMODE_SITE && !(levelmap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED))
            {
               encnum=4;
            }
            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_LABORATORY_COSMETICS:
         {
            if(sec)creaturearray[CREATURE_SECURITYGUARD]+=100;
            else creaturearray[CREATURE_SECURITYGUARD]+=3;
            creaturearray[CREATURE_SCIENTIST_LABTECH]=10;
            creaturearray[CREATURE_SCIENTIST_EMINENT]=1;
            creaturearray[CREATURE_CORPORATE_MANAGER]=1;
            creaturearray[CREATURE_WORKER_JANITOR]=10;
            creaturearray[CREATURE_WORKER_SECRETARY]=10;
            creaturearray[CREATURE_OFFICEWORKER]=10;

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_INDUSTRY_NUCLEAR:
         {
            if(sec)creaturearray[CREATURE_SECURITYGUARD]+=100;
            else creaturearray[CREATURE_SECURITYGUARD]+=10;
            creaturearray[CREATURE_SCIENTIST_LABTECH]=10;
            creaturearray[CREATURE_SCIENTIST_EMINENT]=1;
            creaturearray[CREATURE_CORPORATE_MANAGER]=1;
            creaturearray[CREATURE_WORKER_JANITOR]=10;
            creaturearray[CREATURE_WORKER_SECRETARY]=10;
            creaturearray[CREATURE_OFFICEWORKER]=10;

            if(abs(attitude[VIEW_SUPERHUMANS]-(50+20*law[LAW_SUPERHUMANS]))>50)
               creaturearray[CREATURE_SUPERCRIMINAL]+=1;
            creaturearray[CREATURE_SUPERCRIMINAL]+=necstate;
            creaturearray[CREATURE_SUPERMINION]+=2*get_supervillain_minion_probability_by_city(location[cursite]->city);

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_LABORATORY_GENETIC:
         {
            if(sec)creaturearray[CREATURE_GUARDDOG]+=25;
            if(sec)creaturearray[CREATURE_SECURITYGUARD]+=100;
            else creaturearray[CREATURE_SECURITYGUARD]+=3;
            creaturearray[CREATURE_SCIENTIST_LABTECH]=10;
            creaturearray[CREATURE_SCIENTIST_EMINENT]=1;
            creaturearray[CREATURE_CORPORATE_MANAGER]=1;
            creaturearray[CREATURE_DOCTOR]=1;
            creaturearray[CREATURE_WORKER_JANITOR]=10;
            creaturearray[CREATURE_WORKER_SECRETARY]=10;
            creaturearray[CREATURE_OFFICEWORKER]=10;

            creaturearray[CREATURE_SUPERHERO]+=necstate+2*(abs(law[LAW_SUPERHUMANS])==2);
            if(abs(attitude[VIEW_SUPERHUMANS]-(50+20*law[LAW_SUPERHUMANS]))>50)
               creaturearray[CREATURE_SUPERCRIMINAL]+=1;
            creaturearray[CREATURE_SUPERCRIMINAL]+=necstate;
            creaturearray[CREATURE_SUPERMINION]+=get_supervillain_minion_probability_by_city(location[cursite]->city);

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_GOVERNMENT_POLICESTATION:
         {
            creaturearray[CREATURE_SCIENTIST_LABTECH]=1;
            creaturearray[CREATURE_CORPORATE_MANAGER]=1;
            creaturearray[CREATURE_WORKER_JANITOR]=50;
            if(law[LAW_LABOR]<2)creaturearray[CREATURE_WORKER_FACTORY_NONUNION]=1;
            creaturearray[CREATURE_WORKER_SECRETARY]=1;
            if(law[LAW_LABOR]>=0)creaturearray[CREATURE_WORKER_FACTORY_UNION]=1;
            creaturearray[CREATURE_TEENAGER]=5;
            if(sec)creaturearray[CREATURE_COP]+=1000;
            else creaturearray[CREATURE_COP]+=500;
            if(law[LAW_DEATHPENALTY]==-2&&
               law[LAW_POLICEBEHAVIOR]==-2)creaturearray[CREATURE_DEATHSQUAD]+=400;
            if(law[LAW_POLICEBEHAVIOR]<=-1)creaturearray[CREATURE_GANGUNIT]+=400;
            creaturearray[CREATURE_JUDGE_LIBERAL]=1;
            creaturearray[CREATURE_JUDGE_CONSERVATIVE]=1;
            creaturearray[CREATURE_AGENT]=1;
            creaturearray[CREATURE_RADIOPERSONALITY]=1;
            creaturearray[CREATURE_NEWSANCHOR]=1;
            creaturearray[CREATURE_MILITARYOFFICER]=1;
            creaturearray[CREATURE_LAWYER]=1;
            creaturearray[CREATURE_DOCTOR]=1;
            creaturearray[CREATURE_PSYCHOLOGIST]+=1;
            creaturearray[CREATURE_NURSE]=1;
            creaturearray[CREATURE_SEWERWORKER]=1;
            creaturearray[CREATURE_COLLEGESTUDENT]=1;
            creaturearray[CREATURE_MUSICIAN]=1;
            creaturearray[CREATURE_MATHEMATICIAN]=1;
            creaturearray[CREATURE_TEACHER]=1;
            creaturearray[CREATURE_HSDROPOUT]=10;
            creaturearray[CREATURE_BUM]=10;
            if((law[LAW_NUCLEARPOWER]==-2)&&(law[LAW_POLLUTION]!=2))creaturearray[CREATURE_MUTANT]+=2;
            if(law[LAW_POLLUTION]==-2)creaturearray[CREATURE_MUTANT]+=2;
            if(law[LAW_POLLUTION]==-2&&
               law[LAW_NUCLEARPOWER]==-2)creaturearray[CREATURE_MUTANT]+=5;
            creaturearray[CREATURE_GANGMEMBER]=10;
            creaturearray[CREATURE_CRACKHEAD]=10;
            creaturearray[CREATURE_PRIEST]=5;
            creaturearray[CREATURE_ENGINEER]=1;
            creaturearray[CREATURE_FASTFOODWORKER]=1;
            creaturearray[CREATURE_BAKER]=1;
            creaturearray[CREATURE_BARISTA]=1;
            creaturearray[CREATURE_BARTENDER]=1;
            creaturearray[CREATURE_TELEMARKETER]=1;
            creaturearray[CREATURE_CARSALESMAN]=1;
            creaturearray[CREATURE_OFFICEWORKER]=1;
            creaturearray[CREATURE_FOOTBALLCOACH]=1;
            creaturearray[CREATURE_PROSTITUTE]=10;
            creaturearray[CREATURE_MAILMAN]=1;
            creaturearray[CREATURE_GARBAGEMAN]=1;
            creaturearray[CREATURE_PLUMBER]=1;
            creaturearray[CREATURE_CHEF]=1;
            creaturearray[CREATURE_CONSTRUCTIONWORKER]=1;
            creaturearray[CREATURE_AMATEURMAGICIAN]=1;
            creaturearray[CREATURE_HICK]=1;
            creaturearray[CREATURE_SOLDIER]+=1;
            creaturearray[CREATURE_VETERAN]+=2;
            if(law[LAW_DEATHPENALTY]==-2&&
               law[LAW_POLICEBEHAVIOR]==-2)creaturearray[CREATURE_EDUCATOR]=1;
            else creaturearray[CREATURE_PRISONGUARD]=1;
            creaturearray[CREATURE_HIPPIE]=1;
            creaturearray[CREATURE_CRITIC_ART]=1;
            creaturearray[CREATURE_CRITIC_MUSIC]=1;
            creaturearray[CREATURE_AUTHOR]=1;
            creaturearray[CREATURE_JOURNALIST]=1;
            creaturearray[CREATURE_SOCIALITE]=1;
            creaturearray[CREATURE_BIKER]=5;
            creaturearray[CREATURE_TRUCKER]=1;
            creaturearray[CREATURE_TAXIDRIVER]=1;
            creaturearray[CREATURE_PROGRAMMER]=1;
            creaturearray[CREATURE_NUN]=1;
            creaturearray[CREATURE_RETIREE]=1;
            creaturearray[CREATURE_PAINTER]=1;
            creaturearray[CREATURE_SCULPTOR]=1;
            creaturearray[CREATURE_DANCER]=1;
            creaturearray[CREATURE_PHOTOGRAPHER]=1;
            creaturearray[CREATURE_CAMERAMAN]=1;
            creaturearray[CREATURE_HAIRSTYLIST]=1;
            creaturearray[CREATURE_FASHIONDESIGNER]=1;
            creaturearray[CREATURE_CLERK]=1;
            creaturearray[CREATURE_THIEF]=10;
            creaturearray[CREATURE_ACTOR]=1;
            creaturearray[CREATURE_YOGAINSTRUCTOR]=1;
            creaturearray[CREATURE_MARTIALARTIST]=1;
            creaturearray[CREATURE_ATHLETE]=1;
             creaturearray[CREATURE_CHEERLEADER]+=1;
            creaturearray[CREATURE_FIREFIGHTER]+=1;
            creaturearray[CREATURE_LOCKSMITH]+=5;       //Forensic locksmiths


            creaturearray[CREATURE_MAFIA_LADY]+=10;
            creaturearray[CREATURE_SUPERHERO]+=(necstate+2*(abs(law[LAW_SUPERHUMANS])==2))*10;
            if(abs(attitude[VIEW_SUPERHUMANS]-(50+20*law[LAW_SUPERHUMANS]))>50)
               creaturearray[CREATURE_SUPERCRIMINAL]+=10;
            creaturearray[CREATURE_SUPERCRIMINAL]+=necstate*10;
            creaturearray[CREATURE_SUPERMINION]+=get_supervillain_minion_probability_by_city(location[cursite]->city);

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_GOVERNMENT_COURTHOUSE:
         {
            if(sec)creaturearray[CREATURE_COP]=2000;
            else creaturearray[CREATURE_COP]=200;
            creaturearray[CREATURE_SCIENTIST_LABTECH]=1;
            creaturearray[CREATURE_SCIENTIST_EMINENT]=1;
            creaturearray[CREATURE_CORPORATE_MANAGER]=1;
            creaturearray[CREATURE_WORKER_JANITOR]=50;
            if(law[LAW_LABOR]<2)creaturearray[CREATURE_WORKER_FACTORY_NONUNION]=1;
            creaturearray[CREATURE_WORKER_SECRETARY]=50;
            if(law[LAW_LABOR]>=0)creaturearray[CREATURE_WORKER_FACTORY_UNION]=1;
            creaturearray[CREATURE_TEENAGER]=1;
            if(law[LAW_DEATHPENALTY]==-2&&
               law[LAW_POLICEBEHAVIOR]==-2)creaturearray[CREATURE_DEATHSQUAD]=80;
            if(law[LAW_POLICEBEHAVIOR]<=-1)creaturearray[CREATURE_GANGUNIT]=80;
            creaturearray[CREATURE_JUDGE_LIBERAL]=20;
            creaturearray[CREATURE_JUDGE_CONSERVATIVE]=20;
            creaturearray[CREATURE_AGENT]=1;
            creaturearray[CREATURE_RADIOPERSONALITY]=1;
            creaturearray[CREATURE_NEWSANCHOR]=1;
            creaturearray[CREATURE_MILITARYOFFICER]=1;
            creaturearray[CREATURE_LAWYER]=200;
            creaturearray[CREATURE_PSYCHOLOGIST]+=20;
            creaturearray[CREATURE_SEWERWORKER]=1;
            creaturearray[CREATURE_COLLEGESTUDENT]=1;
            creaturearray[CREATURE_MUSICIAN]=1;
            creaturearray[CREATURE_MATHEMATICIAN]=1;
            creaturearray[CREATURE_TEACHER]=1;
            creaturearray[CREATURE_HSDROPOUT]=1;
            creaturearray[CREATURE_BUM]=1;
            if((law[LAW_NUCLEARPOWER]==-2)&&(law[LAW_POLLUTION]!=2))creaturearray[CREATURE_MUTANT]+=1;
            if(law[LAW_POLLUTION]==-2)creaturearray[CREATURE_MUTANT]+=1;
            if(law[LAW_POLLUTION]==-2&&
               law[LAW_NUCLEARPOWER]==-2)creaturearray[CREATURE_MUTANT]+=2;
            creaturearray[CREATURE_GANGMEMBER]=1;
            creaturearray[CREATURE_CRACKHEAD]=1;
            creaturearray[CREATURE_PRIEST]=1;
            creaturearray[CREATURE_ENGINEER]=1;
            creaturearray[CREATURE_FASTFOODWORKER]=1;
            creaturearray[CREATURE_BAKER]=1;
            creaturearray[CREATURE_BARISTA]=1;
            creaturearray[CREATURE_BARTENDER]=1;
            creaturearray[CREATURE_TELEMARKETER]=1;
            creaturearray[CREATURE_CARSALESMAN]=2;
            creaturearray[CREATURE_OFFICEWORKER]=50;
            creaturearray[CREATURE_FOOTBALLCOACH]=1;
            creaturearray[CREATURE_PROSTITUTE]=1;
            creaturearray[CREATURE_MAILMAN]=1;
            creaturearray[CREATURE_GARBAGEMAN]=1;
            creaturearray[CREATURE_PLUMBER]=1;
            creaturearray[CREATURE_CHEF]=1;
            creaturearray[CREATURE_CONSTRUCTIONWORKER]=1;
            creaturearray[CREATURE_AMATEURMAGICIAN]=1;
            creaturearray[CREATURE_HICK]=1;
            creaturearray[CREATURE_SOLDIER]=1;
            creaturearray[CREATURE_VETERAN]=2;
            if(law[LAW_DEATHPENALTY]==-2&&
               law[LAW_POLICEBEHAVIOR]==-2)creaturearray[CREATURE_EDUCATOR]=1;
            else creaturearray[CREATURE_PRISONGUARD]=1;
            creaturearray[CREATURE_HIPPIE]=1;
            creaturearray[CREATURE_CRITIC_ART]=1;
            creaturearray[CREATURE_CRITIC_MUSIC]=1;
            creaturearray[CREATURE_AUTHOR]=1;
            creaturearray[CREATURE_JOURNALIST]=1;
            creaturearray[CREATURE_SOCIALITE]=1;
            creaturearray[CREATURE_BIKER]=1;
            creaturearray[CREATURE_TRUCKER]=1;
            creaturearray[CREATURE_TAXIDRIVER]=1;
            creaturearray[CREATURE_PROGRAMMER]=1;
            creaturearray[CREATURE_NUN]=1;
            creaturearray[CREATURE_RETIREE]=1;
            creaturearray[CREATURE_PAINTER]=1;
            creaturearray[CREATURE_SCULPTOR]=1;
            creaturearray[CREATURE_DANCER]=1;
            creaturearray[CREATURE_PHOTOGRAPHER]=1;
            creaturearray[CREATURE_CAMERAMAN]=1;
            creaturearray[CREATURE_HAIRSTYLIST]=1;
            creaturearray[CREATURE_FASHIONDESIGNER]=1;
            creaturearray[CREATURE_CLERK]=1;
            creaturearray[CREATURE_THIEF]=3;
            creaturearray[CREATURE_ACTOR]=1;
            creaturearray[CREATURE_YOGAINSTRUCTOR]=1;
            creaturearray[CREATURE_MARTIALARTIST]=1;
            creaturearray[CREATURE_ATHLETE]=1;
            creaturearray[CREATURE_CHEERLEADER]+=1;
            creaturearray[CREATURE_FIREFIGHTER]+=1;
            creaturearray[CREATURE_LOCKSMITH]+=5;

            creaturearray[CREATURE_MAFIA_LADY]+=2;
            creaturearray[CREATURE_SUPERHERO]+=(necstate+2*(abs(law[LAW_SUPERHUMANS])==2))*5;
            if(abs(attitude[VIEW_SUPERHUMANS]-(50+20*law[LAW_SUPERHUMANS]))>50)
               creaturearray[CREATURE_SUPERCRIMINAL]+=5;
            creaturearray[CREATURE_SUPERCRIMINAL]+=necstate*5;

            creaturearray[CREATURE_TERRAVITAE_SPOUSE] += terra_vitae_health / 4;
            
            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_GOVERNMENT_FIRESTATION:
         {
            creaturearray[CREATURE_WORKER_JANITOR]=5;
            creaturearray[CREATURE_WORKER_SECRETARY]=2;
            if(sec)
            {
               if(law[LAW_DEATHPENALTY]==-2&&
                  law[LAW_POLICEBEHAVIOR]==-2)creaturearray[CREATURE_DEATHSQUAD]+=50;
               else if(law[LAW_POLICEBEHAVIOR]<=-1)creaturearray[CREATURE_GANGUNIT]+=50;
               else creaturearray[CREATURE_COP]+=50;
            }
            creaturearray[CREATURE_NURSE]=2;
            creaturearray[CREATURE_PRIEST]=5;
            creaturearray[CREATURE_JOURNALIST]=1;
            creaturearray[CREATURE_PHOTOGRAPHER]=1;
            creaturearray[CREATURE_FIREFIGHTER]+=100;

            creaturearray[CREATURE_SUPERHERO]+=(necstate+2*(abs(law[LAW_SUPERHUMANS])==2))*3;

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }

         case SITE_GOVERNMENT_PRISON:
         {
            if(levelmap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED)
               creaturearray[CREATURE_PRISONER]=8; // prisoners only in restricted areas
            if(sec)
            {
               if(law[LAW_DEATHPENALTY]==-2&&
                  law[LAW_POLICEBEHAVIOR]==-2)creaturearray[CREATURE_EDUCATOR]+=3;
               else creaturearray[CREATURE_PRISONGUARD]+=3;
            }
            else
            {
               if(law[LAW_DEATHPENALTY]==-2&&
                  law[LAW_POLICEBEHAVIOR]==-2)creaturearray[CREATURE_EDUCATOR]+=2;
               else creaturearray[CREATURE_PRISONGUARD]+=2;
            }

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_GOVERNMENT_INTELLIGENCEHQ:
         {
            if(sec)creaturearray[CREATURE_AGENT]+=1000;
            else creaturearray[CREATURE_AGENT]+=100;
            creaturearray[CREATURE_WORKER_JANITOR]+=50;
            creaturearray[CREATURE_WORKER_SECRETARY]+=50;
            if(sec)creaturearray[CREATURE_GUARDDOG]+=450;
            creaturearray[CREATURE_GUARDDOG]+=50;
            creaturearray[CREATURE_MATHEMATICIAN]+=5;
            creaturearray[CREATURE_PROGRAMMER]+=5;
            creaturearray[CREATURE_MILITARYOFFICER]+=5;

            creaturearray[CREATURE_AGENCYASSASSIN]+=5;
            creaturearray[CREATURE_SUPERHERO]+=(necstate+2*(abs(law[LAW_SUPERHUMANS])==2))*5;
            creaturearray[CREATURE_SUPERMINION]+=get_supervillain_minion_probability_by_city(location[cursite]->city);
            creaturearray[CREATURE_MAFIA_GOON] = 10;
            creaturearray[CREATURE_MAFIA_HITMAN] = 5;
            creaturearray[CREATURE_MAFIA_LADY] = 5;

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_GOVERNMENT_ARMYBASE:
         {
            creaturearray[CREATURE_SOLDIER]+=750;
            if(sec)creaturearray[CREATURE_GUARDDOG]+=230;
            creaturearray[CREATURE_GUARDDOG]+=20;
            creaturearray[CREATURE_MILITARYPOLICE]+=100;
            if(sec)creaturearray[CREATURE_MILITARYPOLICE]+=100;
            creaturearray[CREATURE_MILITARYOFFICER]+=20;
            creaturearray[CREATURE_SEAL]+=20;

            creaturearray[CREATURE_POWERSOLDIER]+=20*((law[LAW_NUCLEARPOWER]==-2)+(abs(law[LAW_SUPERHUMANS])==2)); 
            creaturearray[CREATURE_SUPERHERO]+=(necstate+2*(abs(law[LAW_SUPERHUMANS])==2))*5;
            creaturearray[CREATURE_SUPERMINION]+=2*get_supervillain_minion_probability_by_city(location[cursite]->city);

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_INDUSTRY_SWEATSHOP:
         {
            if(sec)creaturearray[CREATURE_SECURITYGUARD]+=1000;
            else creaturearray[CREATURE_SECURITYGUARD]+=100;
            creaturearray[CREATURE_CORPORATE_MANAGER]+=5;
            creaturearray[CREATURE_WORKER_SWEATSHOP]+=800;

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_INDUSTRY_POLLUTER:
         {
            if(sec)creaturearray[CREATURE_SECURITYGUARD]+=100;
            creaturearray[CREATURE_CORPORATE_MANAGER]+=1;
            creaturearray[CREATURE_WORKER_JANITOR]+=10;
            creaturearray[CREATURE_WORKER_SECRETARY]+=10;
            if(law[LAW_LABOR]==-2)
            {
               creaturearray[CREATURE_WORKER_FACTORY_NONUNION]+=20;
               creaturearray[CREATURE_WORKER_FACTORY_CHILD]+=140;
            }
            else if(law[LAW_LABOR]==-1)
            {
               creaturearray[CREATURE_WORKER_FACTORY_NONUNION]+=160;
               creaturearray[CREATURE_WORKER_FACTORY_CHILD]+=1;
            }
            else if(law[LAW_LABOR]==0)
            {
               creaturearray[CREATURE_WORKER_FACTORY_NONUNION]+=80;
               creaturearray[CREATURE_WORKER_FACTORY_UNION]+=80;
            }
            else if(law[LAW_LABOR]==1)
            {
               creaturearray[CREATURE_WORKER_FACTORY_NONUNION]=50;
               creaturearray[CREATURE_WORKER_FACTORY_UNION]=110;
            }
            else creaturearray[CREATURE_WORKER_FACTORY_UNION]=160;

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_CORPORATE_HEADQUARTERS:
         {
            if(sec)creaturearray[CREATURE_GUARDDOG]+=100;
            if(sec)creaturearray[CREATURE_SECURITYGUARD]=400;
            else creaturearray[CREATURE_SECURITYGUARD]=40;
            creaturearray[CREATURE_CORPORATE_MANAGER]=20;
            creaturearray[CREATURE_WORKER_JANITOR]=20;
            creaturearray[CREATURE_WORKER_SECRETARY]=40;
            creaturearray[CREATURE_JUDGE_CONSERVATIVE]=1;
            creaturearray[CREATURE_LAWYER]=20;
            creaturearray[CREATURE_PRIEST]=1;
            creaturearray[CREATURE_OFFICEWORKER]=80;
            creaturearray[CREATURE_PROSTITUTE]=1;

            creaturearray[CREATURE_AGENCYASSASSIN]+=4;

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_CORPORATE_HOUSE:
         {
            if(sec)creaturearray[CREATURE_MERC]=100;
            if(sec)creaturearray[CREATURE_GUARDDOG]=50;
            else creaturearray[CREATURE_GUARDDOG]=5;
            creaturearray[CREATURE_WORKER_SERVANT]=30;
            creaturearray[CREATURE_WORKER_SECRETARY]=5;
            creaturearray[CREATURE_TEENAGER]=5;
            creaturearray[CREATURE_GENETIC]=1;
            creaturearray[CREATURE_LAWYER]=5;
            creaturearray[CREATURE_PRIEST]=1;
            creaturearray[CREATURE_PROSTITUTE]=1;

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_MEDIA_AMRADIO:
         {
            if(sec)creaturearray[CREATURE_SECURITYGUARD]=100;
            else creaturearray[CREATURE_SECURITYGUARD]=10;
            creaturearray[CREATURE_CORPORATE_MANAGER]=2;
            creaturearray[CREATURE_WORKER_JANITOR]=10;
            creaturearray[CREATURE_WORKER_SECRETARY]=10;
            creaturearray[CREATURE_RADIOPERSONALITY]=2;
            creaturearray[CREATURE_ENGINEER]=20;
            creaturearray[CREATURE_OFFICEWORKER]=40;

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_MEDIA_CABLENEWS:
         {
            if(sec)creaturearray[CREATURE_SECURITYGUARD]=100;
            else creaturearray[CREATURE_SECURITYGUARD]=10;
            creaturearray[CREATURE_CORPORATE_MANAGER]=5;
            creaturearray[CREATURE_WORKER_JANITOR]=20;
            creaturearray[CREATURE_WORKER_SECRETARY]=20;
            creaturearray[CREATURE_NEWSANCHOR]=2;
            creaturearray[CREATURE_ENGINEER]=40;
            creaturearray[CREATURE_OFFICEWORKER]=40;
            creaturearray[CREATURE_PHOTOGRAPHER]=5;
            creaturearray[CREATURE_CAMERAMAN]=5;

            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         }
         case SITE_RESIDENTIAL_RESERVATION:
            /*
             The Rez is complicated because the Amerindian laws affect who can live here and who can't.
             The rationale:
             If LAW_AMERINDIANS is 0 or greater, then there are some middle-class Amerindian citizens and thus normal jobs.
             if LAW_AMERINDIANS is 0 or lower, then there are some low-class and out of society people.
             if LAW_AMERINDIANS is -1 or -2, then they don't have the right to police themselves.
             if LAW_AMERINDIANS is -1 or -2 or if LAW_RELIGION is -1 or -2, then there are non-Amerindian priests brought in to forcibly convert them.
             if LAW_AMERINDIANS and LAW_DEATHPENALTY are both -2, then the Rez is a holocaust-style death-camp.
             */
            creaturearray[CREATURE_AMERINDIAN_CITIZEN] = 100 * ((law[LAW_AMERINDIANS] != -2) || (law[LAW_DEATHPENALTY] != -2));
            creaturearray[CREATURE_AMERINDIAN_SHAMAN] = 5 * ((law[LAW_AMERINDIANS] >= 0) && (law[LAW_RELIGION] >= 0));
            creaturearray[CREATURE_AMERINDIAN_POLICE] = 10 * (law[LAW_AMERINDIANS] != -2);
            creaturearray[CREATURE_TEENAGER] = 20;
            creaturearray[CREATURE_COP] = 5;
            creaturearray[CREATURE_FIREFIGHTER] = 5;
            creaturearray[CREATURE_EDUCATOR] = 5 * (law[LAW_PRISONS] == -2);
            creaturearray[CREATURE_GANGUNIT] = 5 * (law[LAW_POLICEBEHAVIOR] < 0);
            creaturearray[CREATURE_JUDGE_LIBERAL] = 4 + (2 * law[LAW_AMERINDIANS]);
            creaturearray[CREATURE_JUDGE_CONSERVATIVE] = 2 - (1 * law[LAW_AMERINDIANS]);
            creaturearray[CREATURE_GENETIC] = 10 * ((law[LAW_AMERINDIANS] == -2) && (law[LAW_DEATHPENALTY] == -2) && (law[LAW_BIODIVERSITY] == -2)); //Invasive species have overrun America!
            creaturearray[CREATURE_GUARDDOG] = 10 * (law[LAW_AMERINDIANS] == -2);
            creaturearray[CREATURE_COLLEGESTUDENT] = MAX(0, 5 * (1 + law[LAW_AMERINDIANS]));
            creaturearray[CREATURE_GRADUATESTUDENT] = MAX(0, 1 * (1 + law[LAW_AMERINDIANS]));
            creaturearray[CREATURE_TEACHER] = 5 * (law[LAW_AMERINDIANS] > -2);
            creaturearray[CREATURE_BUM] = 10 * (law[LAW_AMERINDIANS] < 0);
            creaturearray[CREATURE_BUM] = 10 * (law[LAW_AMERINDIANS] < 0);
            creaturearray[CREATURE_GANGMEMBER] = 5 * (law[LAW_AMERINDIANS] < 1);
            creaturearray[CREATURE_PROSTITUTE] = 5 * (law[LAW_AMERINDIANS] < 1);
            creaturearray[CREATURE_HSDROPOUT] = 5 * (law[LAW_AMERINDIANS] < 1);
            creaturearray[CREATURE_CRACKHEAD] = 10 * (law[LAW_AMERINDIANS] < 0);
            creaturearray[CREATURE_PRIEST] = 10 * (law[LAW_RELIGION] < 0);
            creaturearray[CREATURE_SOLDIER] = 3 * (law[LAW_AMERINDIANS] == -2);
            creaturearray[CREATURE_JOURNALIST] = attitude[VIEW_AMERINDIANS] / 10;
            creaturearray[CREATURE_DEATHSQUAD] = 10 * (1 + (law[LAW_AMERINDIANS] == -2)) * ((law[LAW_DEATHPENALTY] == -2) && (law[LAW_POLICEBEHAVIOR] == -2));
            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
            
         case SITE_BUSINESS_CHURCH:
            creaturearray[CREATURE_PRIEST] = 20;
            creaturearray[CREATURE_NUN] = 40;
            creaturearray[CREATURE_HICK] = 40;
            creaturearray[CREATURE_BESTMAN] = 8;
            creaturearray[CREATURE_MAIDOFHONOR] = 8;
            creaturearray[CREATURE_BRIDE] = 8;
            creaturearray[CREATURE_GROOM] = 8;
            creaturearray[CREATURE_MAFIA_GOON] = 5;
            creaturearray[CREATURE_MAFIA_HITMAN] = 2;
            creaturearray[CREATURE_MAFIA_LADY] = 3;
            creaturearray[CREATURE_AGENCYASSASSIN] = 1;
            creaturearray[CREATURE_SECURITYGUARD] = 2;
            creaturearray[CREATURE_CORPORATE_MANAGER] = 2;
            creaturearray[CREATURE_WORKER_SERVANT] = 2;
            creaturearray[CREATURE_WORKER_JANITOR] = 5;
            creaturearray[CREATURE_WORKER_SECRETARY] = 2;
            creaturearray[CREATURE_TEENAGER] = 10;
            creaturearray[CREATURE_COP] = 2;
            creaturearray[CREATURE_FIREFIGHTER] = 2;
            creaturearray[CREATURE_JUDGE_CONSERVATIVE] = 5;
            creaturearray[CREATURE_RADIOPERSONALITY] = 2;
            creaturearray[CREATURE_NEWSANCHOR] = 2;
            creaturearray[CREATURE_LAWYER] = 2;
            creaturearray[CREATURE_COLLEGESTUDENT] = 5;
            creaturearray[CREATURE_MUSICIAN] = 2;
            creaturearray[CREATURE_TEACHER] = 5;
            creaturearray[CREATURE_HSDROPOUT] = 5;
            creaturearray[CREATURE_BUM] = 5;
            creaturearray[CREATURE_BAKER] = 2;
            creaturearray[CREATURE_TELEMARKETER] = 2;
            creaturearray[CREATURE_CARSALESMAN] = 2;
            creaturearray[CREATURE_OFFICEWORKER] = 2;
            creaturearray[CREATURE_FOOTBALLCOACH] = 2;
            creaturearray[CREATURE_MAILMAN] = 2;
            creaturearray[CREATURE_RETIREE] = 5;
            creaturearray[CREATURE_AUTHOR] = 3;
            creaturearray[CREATURE_CAMERAMAN] = 2;
            creaturearray[CREATURE_CLERK] = 2;
            creaturearray[CREATURE_ACTOR] = 2;
            creaturearray[CREATURE_MARTIALARTIST] = 2;
            creaturearray[CREATURE_ATHLETE] = 2;
            creaturearray[CREATURE_TRUCKER] = 2;
            creaturearray[CREATURE_TAXIDRIVER] = 2;
            creaturearray[CREATURE_DOCTOR] = 2;
            creaturearray[CREATURE_NURSE] = 5;
            creaturearray[CREATURE_CCS_VIGILANTE] = 2 * endgamestate * (endgamestate != ENDGAME_CCS_DEFEATED);
            creaturearray[CREATURE_SUPERHERO] = 2 * (abs(law[LAW_SUPERHUMANS]) == 2);
            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
            
         case SITE_RESIDENTIAL_MAFIA:
            creaturearray[CREATURE_MAFIA_GOON] = 100;
            creaturearray[CREATURE_MAFIA_HITMAN] = 30;
            creaturearray[CREATURE_MAFIA_LADY] = 40;
              creaturearray[CREATURE_MAFIA_YOYIMBO] = 15;
            creaturearray[CREATURE_AGENCYASSASSIN] = 5;
            creaturearray[CREATURE_BOUNCER] = 5;
            creaturearray[CREATURE_WORKER_JANITOR] = 3;
            creaturearray[CREATURE_WORKER_FACTORY_UNION] = 2 + law[LAW_LABOR];
            creaturearray[CREATURE_TEENAGER] = 10;
            creaturearray[CREATURE_COP] = 4;
            creaturearray[CREATURE_JUDGE_LIBERAL] = 1;
            creaturearray[CREATURE_JUDGE_CONSERVATIVE] = 1;
            creaturearray[CREATURE_RADIOPERSONALITY] = 1;
            creaturearray[CREATURE_LAWYER] = 5;
            creaturearray[CREATURE_MUSICIAN] = 3;
            creaturearray[CREATURE_HSDROPOUT] = 7;
            creaturearray[CREATURE_GANGMEMBER] = 10;
            creaturearray[CREATURE_CRACKHEAD] = 3;
            creaturearray[CREATURE_PRIEST] = 3;
            creaturearray[CREATURE_BAKER] = 2;
            creaturearray[CREATURE_BARISTA] = 2;
            creaturearray[CREATURE_BARTENDER] = 2;
            creaturearray[CREATURE_CARSALESMAN] = 2;
            creaturearray[CREATURE_OFFICEWORKER] = 5;
            creaturearray[CREATURE_FOOTBALLCOACH] = 3;
            creaturearray[CREATURE_PROSTITUTE] = 5;
            creaturearray[CREATURE_MAILMAN] = 2;
            creaturearray[CREATURE_GARBAGEMAN] = 2;
            creaturearray[CREATURE_PLUMBER] = 2;
            creaturearray[CREATURE_CHEF] = 5;
            creaturearray[CREATURE_CONSTRUCTIONWORKER] = 4;
            creaturearray[CREATURE_AMATEURMAGICIAN] = 4;
            creaturearray[CREATURE_MERC] = 3;
            creaturearray[CREATURE_SOCIALITE] = 4;
            creaturearray[CREATURE_PAINTER] = 2;
            creaturearray[CREATURE_SCULPTOR] = 2;
            creaturearray[CREATURE_PHOTOGRAPHER] = 2;
            creaturearray[CREATURE_THIEF] = 7;
            creaturearray[CREATURE_MARTIALARTIST] = 3;
            creaturearray[CREATURE_ATHLETE] = 3;
            creaturearray[CREATURE_BIKER] = 2;
            creaturearray[CREATURE_TRUCKER] = 3;
            creaturearray[CREATURE_TAXIDRIVER] = 3;
            creaturearray[CREATURE_NUN] = 3;
            creaturearray[CREATURE_LOCKSMITH] = 3;
            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
            
         case SITE_BUSINESS_TERRAVITAE:
            if (terra_vitae_health > 0) //Occupied by Terra Vitae
            {
               creaturearray[CREATURE_TERRAVITAE_STUDENT] = 25;
               creaturearray[CREATURE_TERRAVITAE_AGENT] = terra_vitae_juice / 50;
               creaturearray[CREATURE_TERRAVITAE_SPOUSE] = 10 + terra_vitae_health;
               creaturearray[CREATURE_SCIENTIST_LABTECH] = 10;
               creaturearray[CREATURE_SCIENTIST_EMINENT] = 2;
               creaturearray[CREATURE_WORKER_SECRETARY] = 5;
               creaturearray[CREATURE_GANGUNIT] = 20 * (law[LAW_POLICEBEHAVIOR] < 0);
               creaturearray[CREATURE_AGENT] = 10;
               creaturearray[CREATURE_LAWYER] = 20;
               creaturearray[CREATURE_COLLEGESTUDENT] = 50;
               creaturearray[CREATURE_GRADUATESTUDENT] = 10;
               creaturearray[CREATURE_MATHEMATICIAN] = 5;
               creaturearray[CREATURE_TEACHER] = 10;
               creaturearray[CREATURE_HIPPIE] = 20;
               creaturearray[CREATURE_PROGRAMMER] = 5;
               creaturearray[CREATURE_JOURNALIST] = 15;
               creaturearray[CREATURE_YOGAINSTRUCTOR] = 20;
               creaturearray[CREATURE_MARTIALARTIST] = 10;
               creaturearray[CREATURE_ATHLETE] = 20;
               creaturearray[CREATURE_CHEERLEADER] = 10;
               creaturearray[CREATURE_CCS_VIGILANTE] = 8 * endgamestate * (endgamestate != ENDGAME_CCS_DEFEATED);
               creaturearray[CREATURE_AMERINDIAN_CITIZEN] = 20;
               creaturearray[CREATURE_AMERINDIAN_POLICE] = 5;
               creaturearray[CREATURE_AMERINDIAN_SHAMAN] = 5;
               creaturearray[CREATURE_BRIDE] = 5;
               creaturearray[CREATURE_GROOM] = 5;
               creaturearray[CREATURE_MAFIA_HITMAN] = 5;
               creaturearray[CREATURE_MAFIA_LADY] = 5;
                creaturearray[CREATURE_MAFIA_YOYIMBO] = 3;
               creaturearray[CREATURE_AGENCYASSASSIN] = 3;
               creaturearray[CREATURE_SUPERHERO]+=(necstate+2*(abs(law[LAW_SUPERHUMANS])==2))*5;
               if(abs(attitude[VIEW_SUPERHUMANS]-(50+20*law[LAW_SUPERHUMANS]))>50)
                  creaturearray[CREATURE_SUPERCRIMINAL]+=5;
               for(int n=0;n<LCSrandom(6)+1;n++)
               {
                  makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
                  encslot++;
               }
               break;
               
            }
            else //Terra Vitae defeated (or not founded)
            {
               creaturearray[CREATURE_AGENT] = 50;
               creaturearray[CREATURE_MERC] = 50;
               creaturearray[CREATURE_CCS_VIGILANTE] = 20 * endgamestate * (endgamestate != ENDGAME_CCS_DEFEATED);
               creaturearray[CREATURE_GANGUNIT] = 30 * (law[LAW_POLICEBEHAVIOR] < 0);
               creaturearray[CREATURE_COP] = 30;
               creaturearray[CREATURE_DEATHSQUAD] = 30 * ((law[LAW_POLICEBEHAVIOR] == -2) && (law[LAW_DEATHPENALTY] == -2));
               for(int n=0;n<LCSrandom(6)+1;n++)
               {
                  makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
                  encslot++;
               }
               break;
               
            }
         case SITE_RESIDENTIAL_TERRAVITAE:
            if (terra_vitae_health > 0) //Occupied by Terra Vitae
            {
               creaturearray[CREATURE_TERRAVITAE_STUDENT] = 10;
               creaturearray[CREATURE_TERRAVITAE_AGENT] = terra_vitae_juice / 50;
               creaturearray[CREATURE_TERRAVITAE_SPOUSE] = 10 + (2 * terra_vitae_health);
               creaturearray[CREATURE_SCIENTIST_LABTECH] = 5;
               creaturearray[CREATURE_SCIENTIST_EMINENT] = 1;
               creaturearray[CREATURE_AGENT] = 10;
               creaturearray[CREATURE_LAWYER] = 10;
               creaturearray[CREATURE_COLLEGESTUDENT] = 20;
               creaturearray[CREATURE_GRADUATESTUDENT] = 10;
               creaturearray[CREATURE_MATHEMATICIAN] = 2;
               creaturearray[CREATURE_TEACHER] = 5;
               creaturearray[CREATURE_HIPPIE] = 20;
               creaturearray[CREATURE_JOURNALIST] = 10;
               creaturearray[CREATURE_YOGAINSTRUCTOR] = 10;
               creaturearray[CREATURE_MARTIALARTIST] = 10;
                creaturearray[CREATURE_ATHLETE] = 10;
                creaturearray[CREATURE_CHEERLEADER] = 10;
               creaturearray[CREATURE_CCS_VIGILANTE] = 4 * endgamestate * (endgamestate != ENDGAME_CCS_DEFEATED);
               creaturearray[CREATURE_AMERINDIAN_CITIZEN] = 10;
               creaturearray[CREATURE_AMERINDIAN_SHAMAN] = 5;
               creaturearray[CREATURE_BRIDE] = 10;
               creaturearray[CREATURE_GROOM] = 10;
               creaturearray[CREATURE_MAFIA_HITMAN] = 5;
               creaturearray[CREATURE_MAFIA_LADY] = 5;
                creaturearray[CREATURE_MAFIA_YOYIMBO] = 5;
               creaturearray[CREATURE_AGENCYASSASSIN] = 3;
               creaturearray[CREATURE_SUPERHERO]+=(necstate+2*(abs(law[LAW_SUPERHUMANS])==2))*5;
               if(abs(attitude[VIEW_SUPERHUMANS]-(50+20*law[LAW_SUPERHUMANS]))>50)
                  creaturearray[CREATURE_SUPERCRIMINAL]+=5;
               for(int n=0;n<LCSrandom(6)+1;n++)
               {
                  makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
                  encslot++;
               }
               break;
               
            }
            else //Terra Vitae defeated (or not founded)
            {
               creaturearray[CREATURE_AGENT] = 50;
               creaturearray[CREATURE_MERC] = 50;
               creaturearray[CREATURE_CCS_VIGILANTE] = 20 * endgamestate * (endgamestate != ENDGAME_CCS_DEFEATED);
               creaturearray[CREATURE_GANGUNIT] = 30 * (law[LAW_POLICEBEHAVIOR] < 0);
               creaturearray[CREATURE_COP] = 30;
               creaturearray[CREATURE_DEATHSQUAD] = 30 * ((law[LAW_POLICEBEHAVIOR] == -2) && (law[LAW_DEATHPENALTY] == -2));
               for(int n=0;n<LCSrandom(6)+1;n++)
               {
                  makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
                  encslot++;
               }
               break;
               
            }
         case SITE_OUTDOOR_WILDERNESS:
            creaturearray[CREATURE_SCIENTIST_LABTECH] = terra_vitae_health * 2;
            creaturearray[CREATURE_SCIENTIST_EMINENT] = terra_vitae_juice / 100;
            creaturearray[CREATURE_TERRAVITAE_STUDENT] = terra_vitae_health / 2;
            creaturearray[CREATURE_TERRAVITAE_SPOUSE] = terra_vitae_health / 2;
            creaturearray[CREATURE_TERRAVITAE_AGENT] = terra_vitae_juice / 100;
            creaturearray[CREATURE_CORPORATE_MANAGER] = MAX(0, 2 * (1 - law[LAW_CORPORATE]));
            creaturearray[CREATURE_FIREFIGHTER] = 4;
            creaturearray[CREATURE_AGENT] = 2;
            creaturearray[CREATURE_MERC] = 2;
            creaturearray[CREATURE_CONSTRUCTIONWORKER] = MAX(0, 4 * (1 - law[LAW_CORPORATE]));;
            creaturearray[CREATURE_GENETIC] = (WILDERNESS_HEALTH_MAXIMUM - wilderness_health) / 4;
            creaturearray[CREATURE_COLLEGESTUDENT] = 10 + (creaturearray[CREATURE_SCIENTIST_LABTECH] + creaturearray[CREATURE_SCIENTIST_EMINENT]);
            creaturearray[CREATURE_GRADUATESTUDENT] = 4 + (creaturearray[CREATURE_SCIENTIST_LABTECH] + creaturearray[CREATURE_SCIENTIST_EMINENT]);
            creaturearray[CREATURE_TEACHER] = creaturearray[CREATURE_COLLEGESTUDENT] / 3;
            creaturearray[CREATURE_SUPERHERO]+=necstate+2*(abs(law[LAW_SUPERHUMANS])==2);
            creaturearray[CREATURE_SUPERMINION]+=get_supervillain_minion_probability_by_city(location[cursite]->city);
            if(abs(attitude[VIEW_SUPERHUMANS]-(50+20*law[LAW_SUPERHUMANS]))>50)
               creaturearray[CREATURE_SUPERCRIMINAL]+=1;
            creaturearray[CREATURE_SUPERCRIMINAL]+=necstate;
            if(endgamestate<ENDGAME_CCS_DEFEATED && endgamestate>ENDGAME_NONE)
               creaturearray[CREATURE_CCS_VIGILANTE]+=endgamestate;
            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         case SITE_LABORATORY_SUPERHERO:
            creaturearray[CREATURE_AGENT] = 5;
            creaturearray[CREATURE_SECRET_SERVICE] = 5;
            creaturearray[CREATURE_SUPERHERO] = 10;
            creaturearray[CREATURE_SUPERCRIMINAL] = 5;
            creaturearray[CREATURE_COP] = 15;
            creaturearray[CREATURE_SOLDIER] = 10;
            creaturearray[CREATURE_MILITARYOFFICER] = 3;
            creaturearray[CREATURE_POWERSOLDIER] = 2;
            creaturearray[CREATURE_JOURNALIST] = 5;
            creaturearray[CREATURE_CRITIC_ART] = 4;
            creaturearray[CREATURE_AUTHOR] = 4;
              creaturearray[CREATURE_ATHLETE]=5;
              creaturearray[CREATURE_ATHLETE]=3;
            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         case SITE_EVIL_SUPERVILLAIN:
            creaturearray[CREATURE_SUPERMINION] = 100;
            creaturearray[CREATURE_AGENT] = 25;
            creaturearray[CREATURE_AGENCYASSASSIN] = 20;
            creaturearray[CREATURE_MERC] = 40;
            creaturearray[CREATURE_POWERSOLDIER] = 20;
            creaturearray[CREATURE_SUPERCRIMINAL] = 20;
            if (presparty == CONSERVATIVE_PARTY)
               creaturearray[CREATURE_SECRET_SERVICE] = 20;
            adjust_creature_array_by_supervillain(creaturearray, uniqueCreatures.Get_Supervillain_Type(uniqueCreatures.Get_Supervillain_Index(cursite, true)));
            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
            break;
         case SITE_MEDIA_MOVIES:
            if(sec)creaturearray[CREATURE_SECURITYGUARD]=200;
            else creaturearray[CREATURE_SECURITYGUARD]=25;
            if(sec)creaturearray[CREATURE_GUARDDOG]=3;
            else creaturearray[CREATURE_GUARDDOG]=25;
            creaturearray[CREATURE_ACTOR]=20;
            creaturearray[CREATURE_AUTHOR]=10;
            creaturearray[CREATURE_HAIRSTYLIST]=10;
            creaturearray[CREATURE_MUSICIAN]=10;
            creaturearray[CREATURE_PHOTOGRAPHER]=10;
            creaturearray[CREATURE_CLERK]=10;
            creaturearray[CREATURE_AMATEURMAGICIAN]=5;
              creaturearray[CREATURE_ATHLETE]=5;
              creaturearray[CREATURE_CHEERLEADER]=10;
            creaturearray[CREATURE_DANCER]=5;
            creaturearray[CREATURE_ENGINEER]=5;
            creaturearray[CREATURE_MARTIALARTIST]=5;
            creaturearray[CREATURE_PAINTER]=5;
            creaturearray[CREATURE_WORKER_JANITOR]=5;
            creaturearray[CREATURE_TERRAVITAE_SPOUSE] += terra_vitae_health;
            
            for(int n=0;n<LCSrandom(6)+1;n++)
            {
               makecreature(encounter[encslot],getrandomcreaturetype(creaturearray));
               encslot++;
            }
      }
   }
}



/* generates a new siege encounter */
char addsiegeencounter(char type)
{
   int num;
   int freeslots=0;
   for(int e=0;e<ENCMAX;e++)
   {
      if(!encounter[e].exists)freeslots++;
   }

   switch(type)
   {
      case SIEGEFLAG_UNIT:
      case SIEGEFLAG_UNIT_DAMAGED:
      {
         if(freeslots<6)return 0;

         num=LCSrandom(3)+4;

         for(int e=0;e<ENCMAX;e++)
         {
            if(encounter[e].exists)continue;

            if(location[cursite]->siege.siege)
            {
               switch(location[cursite]->siege.siegetype)
               {
                  case SIEGE_POLICE:
                     if(location[cursite]->siege.escalationstate==0)
                        makecreature(encounter[e],CREATURE_SWAT);
                     else
                     {
                        if(location[cursite]->siege.escalationstate<3) makecreature(encounter[e],CREATURE_SOLDIER);
                        else makecreature(encounter[e], CREATURE_SEAL);
                     }
                     ensure_is_armed(encounter[e]);
                     break;
                  case SIEGE_CIA:
                     makecreature(encounter[e],CREATURE_AGENT);
                     ensure_is_armed(encounter[e]);
                     break;
                  case SIEGE_HICKS:
                     makecreature(encounter[e],CREATURE_HICK);
                     ensure_is_armed(encounter[e]);
                     break;
                  case SIEGE_CORPORATE:
                     makecreature(encounter[e],CREATURE_MERC);
                     ensure_is_armed(encounter[e]);
                     break;
                  case SIEGE_CCS:
                     if(!LCSrandom(12))
                        makecreature(encounter[e],CREATURE_CCS_ARCHCONSERVATIVE);
                     else if(!LCSrandom(11))
                        makecreature(encounter[e],CREATURE_CCS_MOLOTOV);
                     else if(!LCSrandom(10))
                        makecreature(encounter[e],CREATURE_CCS_SNIPER);
                     else makecreature(encounter[e],CREATURE_CCS_VIGILANTE);
                     ensure_is_armed(encounter[e]);
                     break;
                  case SIEGE_FIREMEN:
                     makecreature(encounter[e],CREATURE_FIREFIGHTER);
                     ensure_is_armed(encounter[e]);
                     break;
                     
                  case SIEGE_ICA:
                     makecreature(encounter[e], CREATURE_AGENCYASSASSIN);
                     ensure_is_armed(encounter[e]);
                     break;
                  case SIEGE_CHURCH:
                     if (!LCSrandom(10))
                        makecreature(encounter[e], CREATURE_BRIDE);
                     else if (!LCSrandom(9))
                        makecreature(encounter[e], CREATURE_GROOM);
                     else if (!LCSrandom(8))
                        makecreature(encounter[e], CREATURE_BESTMAN);
                     else if (!LCSrandom(7))
                        makecreature(encounter[e], CREATURE_MAIDOFHONOR);
                     else if (!LCSrandom(6))
                        makecreature(encounter[e], CREATURE_PRIEST);
                     else if (!LCSrandom(5))
                        makecreature(encounter[e], CREATURE_NUN);
                     else
                        makecreature(encounter[e], CREATURE_HICK);
                     ensure_is_armed(encounter[e]);
                     break;
                  case SIEGE_MAFIA:
                     if (LCSrandom(4))
                        makecreature(encounter[e], CREATURE_MAFIA_GOON);
                     else if (!LCSrandom(3))
                        makecreature(encounter[e], CREATURE_MAFIA_HITMAN);
                     else if (!LCSrandom(3))
                        makecreature(encounter[e], CREATURE_MAFIA_LADY);
                     else if (LCSrandom(2))
                        makecreature(encounter[e], CREATURE_MAFIA_YOYIMBO);
                     else
                        makecreature(encounter[e], CREATURE_MAFIA_DON);
                     ensure_is_armed(encounter[e]);
                     break;
                  case SIEGE_GANGS:
                     makecreature(encounter[e], CREATURE_GANGMEMBER);
                     break;
                  case SIEGE_SUPERCRIMINALS:
                     makecreature(encounter[e], CREATURE_SUPERCRIMINAL);
                     break;
                  case SIEGE_SUPERHEROES:
                     makecreature(encounter[e], CREATURE_SUPERHERO);
                     ensure_is_armed(encounter[e]);
                     break;
                  case SIEGE_SUPERVILLAIN:
                     makecreature(encounter[e], CREATURE_SUPERMINION);
                     ensure_is_armed(encounter[e]);
                     break;
                  case SIEGE_TERRAVITAE:
                     if (!LCSrandom(4))
                        makecreature(encounter[e], CREATURE_TERRAVITAE_SPOUSE);
                     else if (LCSrandom(1000) < terra_vitae_juice)
                        makecreature(encounter[e], CREATURE_TERRAVITAE_AGENT);
                     else
                        makecreature(encounter[e], CREATURE_TERRAVITAE_STUDENT);
                     ensure_is_armed(encounter[e]);
                     break;
                   case SIEGE_MURDERERS:
                      makecreature(encounter[e], CREATURE_MURDERER);
                      break;
                   case SIEGE_SPORTSTEAMS:
                       if (!LCSrandom(8))
                          makecreature(encounter[e], CREATURE_FOOTBALLCOACH);
                       else if (LCSrandom(2))
                          makecreature(encounter[e], CREATURE_ATHLETE);
                       else
                          makecreature(encounter[e], CREATURE_CHEERLEADER);
                      break;
                  case SIEGE_REVOLUTIONARYARMY:
                       for (int i = 0; i < CREATURENUM; i++)
                       {
                           if (revolutionary_armies[location[location[cursite]->city]->army_controller]->Creatures[i])
                               makecreature(encounter[e], i);
                       }
                       break;
                  default:
                     addstr("Siege type ");
                     addstr(location[cursite]->siege.siegetype);
                     addstr(" missing!\n");
                     getch();
                     exit(1);
               }
            }
            else
            {
               switch(sitetype)
               {
                  case SITE_GOVERNMENT_ARMYBASE:
                     if(e==0 && !LCSrandom(2))
                        makecreature(encounter[e],CREATURE_TANK);
                     else if(!LCSrandom(2)&&(law[LAW_NUCLEARPOWER]==-2||abs(law[LAW_SUPERHUMANS])==2))
                        makecreature(encounter[e],CREATURE_POWERSOLDIER);
                     else makecreature(encounter[e],CREATURE_SOLDIER);
                     break;
                  case SITE_GOVERNMENT_INTELLIGENCEHQ:
                     makecreature(encounter[e],CREATURE_AGENT);
                     break;
                  case SITE_CORPORATE_HEADQUARTERS:
                  case SITE_CORPORATE_HOUSE:
                     makecreature(encounter[e],CREATURE_MERC);
                     break;
                  case SITE_MEDIA_AMRADIO:
                  case SITE_MEDIA_CABLENEWS:
                     makecreature(encounter[e],CREATURE_HICK);
                     break;
                  case SITE_GOVERNMENT_POLICESTATION:
                     if(law[LAW_DEATHPENALTY]==-2&&
                        law[LAW_POLICEBEHAVIOR]==-2)makecreature(encounter[e],CREATURE_DEATHSQUAD);
                     else makecreature(encounter[e],CREATURE_SWAT);
                     break;
                  case SITE_BUSINESS_CRACKHOUSE:
                     makecreature(encounter[e],CREATURE_GANGMEMBER);
                     encounter[e].align=ALIGN_CONSERVATIVE;
                     break;
                     
                  //Amerindian Reservations call in the regular police when the LCS flees the rez, so no special siege encounter here.
                  case SITE_BUSINESS_CHURCH:
                     if (!LCSrandom(20))
                        makecreature(encounter[e], CREATURE_BRIDE);
                     else if (!LCSrandom(19))
                        makecreature(encounter[e], CREATURE_GROOM);
                     else if (!LCSrandom(18))
                        makecreature(encounter[e], CREATURE_BESTMAN);
                     else if (!LCSrandom(17))
                        makecreature(encounter[e], CREATURE_MAIDOFHONOR);
                     else if (!LCSrandom(8))
                        makecreature(encounter[e], CREATURE_PRIEST);
                     else if (!LCSrandom(7))
                        makecreature(encounter[e], CREATURE_NUN);
                     else
                        makecreature(encounter[e], CREATURE_HICK);
                     break;
                  case SITE_OUTDOOR_PLAZA:
                     if (abs(law[LAW_SUPERHUMANS]) == 2)
                        makecreature(encounter[e], CREATURE_SUPERHERO);
                     else if(law[LAW_DEATHPENALTY]==-2&&
                             law[LAW_POLICEBEHAVIOR]==-2)makecreature(encounter[e],CREATURE_DEATHSQUAD);
                     else makecreature(encounter[e],CREATURE_SWAT);
                     break;
                  case SITE_RESIDENTIAL_MAFIA:
                       makecreature(encounter[e], CREATURE_MAFIA_HITMAN);
                     break;
                  case SITE_BUSINESS_TERRAVITAE:
                  case SITE_RESIDENTIAL_TERRAVITAE:
                     if (!LCSrandom(4))
                        makecreature(encounter[e], CREATURE_TERRAVITAE_SPOUSE);
                     else if (LCSrandom(1000) < terra_vitae_juice)
                        makecreature(encounter[e], CREATURE_TERRAVITAE_AGENT);
                     else
                        makecreature(encounter[e], CREATURE_TERRAVITAE_STUDENT);
                     break;
                  case SITE_OUTDOOR_WILDERNESS:
                     makecreature(encounter[e],CREATURE_MERC);
                  case SITE_EVIL_SUPERVILLAIN:
                     makecreature(encounter[e],CREATURE_SUPERMINION);
                  default:
                     if(location[cursite]->renting==RENTING_CCS)
                     {
                        if(!LCSrandom(11))
                           makecreature(encounter[e],CREATURE_CCS_MOLOTOV);
                        else if(!LCSrandom(10))
                           makecreature(encounter[e],CREATURE_CCS_SNIPER);
                        else makecreature(encounter[e],CREATURE_CCS_VIGILANTE);
                     }
                     else if(law[LAW_DEATHPENALTY]==-2&&
                             law[LAW_POLICEBEHAVIOR]==-2)makecreature(encounter[e],CREATURE_DEATHSQUAD);
                     else makecreature(encounter[e],CREATURE_SWAT);
                     break;
               }
            }

            if(type==SIEGEFLAG_UNIT_DAMAGED)
               encounter[e].blood=LCSrandom(75)+1;

            encounter[e].exists=true;

            num--;
            if(num==0)break;
         }
         break;
      }
      case SIEGEFLAG_HEAVYUNIT:
      {
         if(freeslots<1)return 0;

         num=1;

         for(int e=0;e<ENCMAX;e++)
         {
            if(encounter[e].exists)continue;

            makecreature(encounter[e],CREATURE_TANK);

            num--;
            if(num==0)break;
         }
         break;
      }
   }

   return 1;
}



/* rolls up a random creature type according to the passed weighting array */
int getrandomcreaturetype(int cr[CREATURENUM])
{
   int sum=0;
   for(int c=0;c<CREATURENUM;c++)sum+=cr[c];

   if(sum>0)
   {
      int roll=LCSrandom(sum);
      int sel=0;
      while(roll>=0){roll-=cr[sel];sel++;}
      return sel-1;
   }
   else return -1;
}

