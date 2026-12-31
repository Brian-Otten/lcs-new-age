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



void advanceday(char &clearformess,char canseethings)
{
   int p;
   showcarprefs=0;
   int w=0;
   //int l2;
    
   //*JDS* Save the game to saveTV2.0.dat each day.
   if(!disbanding&&autosave) savegame("saveTV3.0.dat");
    
   ledger.resetDailyAmounts();
    
   //CLEAR CAR STATES
   vector<long> caridused;
   for(p=0;p<len(pool);p++) pool[p]->carid=-1;
    
   // Move squadless Liberals to their bases if not under siege
   if(!disbanding) for(p=0;p<len(pool);p++)
   {
      if(!pool[p]->alive||!pool[p]->is_active_liberal()||pool[p]->squadid!=-1)
         continue;

      // Prevent moving people to a sieged location,
      // but don't evacuate people already under siege. - wisq
      if(pool[p]->location != pool[p]->base &&
         location[pool[p]->base]->siege.siege)
      {
         pool[p]->base=find_homeless_shelter(*pool[p]);
      }
      
      pool[p]->location=pool[p]->base;
   }
    
   //ADVANCE SQUADS
   squadst *oactivesquad=activesquad;
   if(!disbanding) for(int sq=0;sq<len(squad);sq++)
   {
      //MAKE SURE MEMBERS DON'T ACT IF SQUAD DOES
      if(squad[sq]->activity.type!=ACTIVITY_NONE)
      {
         for(int p=0;p<6;p++)
         {
            if(squad[sq]->squad[p])
            {
               if(squad[sq]->squad[p]->activity.type!=ACTIVITY_NONE&&
                  squad[sq]->squad[p]->activity.type!=ACTIVITY_VISIT)
               {
                  if(clearformess) erase();
                  else makedelimiter();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(8,1);
                  addstr(squad[sq]->squad[p]->name, gamelog);
                  addstr(" acted with ", gamelog);
                  addstr(squad[sq]->name, gamelog);
                  addstr(" instead of ", gamelog);
                  addstr(getactivity(squad[sq]->squad[p]->activity), gamelog);
                  addstr(".", gamelog);
                  gamelog.newline();

                  getkey();
               }
               squad[sq]->squad[p]->activity.type=ACTIVITY_VISIT;
               squad[sq]->squad[p]->activity.arg=squad[sq]->activity.arg;
            }
         }
      }

      if(squad[sq]->activity.type==ACTIVITY_VISIT)
      {
         //TURN AWAY SQUADS FROM RECENTLY CLOSED OR SIEGED SITES
         if(location[squad[sq]->activity.arg]->closed||
            location[squad[sq]->activity.arg]->siege.siege)
         {
            if(clearformess) erase();
            else makedelimiter();
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            move(8,1);
            addstr(squad[sq]->name, gamelog);
            addstr(" decided ", gamelog);
            addstr(location[squad[sq]->activity.arg]->getname(), gamelog);
            addstr(" was too hot to risk.", gamelog);
            gamelog.nextMessage();

            getkey();

            //ON TO THE NEXT SQUAD
            squad[sq]->activity.type=ACTIVITY_NONE;
            continue;
         }

         //CAR UP AS NECESSARY
         vector<long> wantcar;

         for(p=0;p<6;p++) if(squad[sq]->squad[p])
         {
            long wid=squad[sq]->squad[p]->pref_carid;
            if(wid==-1) continue;
            for(w=0;w<len(wantcar);w++)
               if(wantcar[w]==wid) break;
            if(w==len(wantcar)) wantcar.push_back(wid);
         }

         //CULL UNAVAILABLE CARS
         if(len(wantcar))
            for(int c=len(wantcar)-1;c>=0;c--)
               for(int c2=0;c2<len(caridused);c2++)
                  if(wantcar[c]==caridused[c2])
                  {
                     long v=id_getcar(caridused[c2]);
                     if(v!=-1)
                     {
                        if(clearformess) erase();
                        else makedelimiter();
                        set_color(COLOR_WHITE,COLOR_BLACK,1);
                        move(8,1);
                        addstr(squad[sq]->name, gamelog);
                        addstr(" couldn't use the ", gamelog);
                        addstr(vehicle[v]->fullname(), gamelog);
                        addstr(".", gamelog);
                        gamelog.nextMessage();

                        getkey();
                     }
                     wantcar.erase(wantcar.begin()+c);
                     break;
                  }

         //ASSIGN AVAILABLE CARS
         if(len(wantcar))
         {
            vector<int> driver,passenger;
            for(w=0;w<len(wantcar);w++)
            {
               driver.clear();
               passenger.clear();
               caridused.push_back(wantcar[w]);

               //FILL CAR WITH DESIGNATED DRIVERS AND PASSENGERS
               for(p=0;p<6;p++)
                  if(squad[sq]->squad[p])
                     if(squad[sq]->squad[p]->pref_carid==wantcar[w])
                     {
                        squad[sq]->squad[p]->carid=wantcar[w];
                        squad[sq]->squad[p]->is_driver=squad[sq]->squad[p]->pref_is_driver&&
                                                       squad[sq]->squad[p]->canwalk();
                        if(squad[sq]->squad[p]->is_driver) driver.push_back(p);
                        else passenger.push_back(p);
                     }

               //NO DRIVER?
               if(!len(driver))
               {
                  //MAKE BEST DRIVING PASSENGER INTO A DRIVER
                  if(len(passenger))
                  {
                     int max=0;
                     for(p=0;p<len(passenger);p++)
                     {
                        long v=id_getcar(squad[sq]->squad[passenger[p]]->carid);
                        if(v>=0)
                           if(driveskill(*squad[sq]->squad[passenger[p]],*vehicle[v])>max&&
                                          squad[sq]->squad[passenger[p]]->canwalk())
                              max=driveskill(*squad[sq]->squad[passenger[p]],*vehicle[v]);
                     }
                     vector<int> goodp;
                     for(p=0;p<len(passenger);p++)
                     {
                        long v=id_getcar(squad[sq]->squad[passenger[p]]->carid);
                        if(v>=0)
                           if(driveskill(*squad[sq]->squad[passenger[p]],*vehicle[v])==max&&
                                          squad[sq]->squad[passenger[p]]->canwalk())
                              goodp.push_back(passenger[p]);
                     }

                     if(len(goodp))
                     {
                        int p=pickrandom(goodp);
                        squad[sq]->squad[p]->is_driver=1;
                     }
                  }
               }
               //TOO MANY DRIVERS?
               else if(len(driver)>1)
               {
                  //TOSS ALL BUT THE BEST
                  int max=0;
                  for(p=0;p<len(driver);p++)
                  {
                     long v=id_getcar(squad[sq]->squad[driver[p]]->carid);
                     if(v>=0)
                        if(driveskill(*squad[sq]->squad[driver[p]],*vehicle[v])>max)
                           max=driveskill(*squad[sq]->squad[driver[p]],*vehicle[v]);
                  }
                  vector<int> goodp;
                  for(p=0;p<len(driver);p++)
                  {
                     long v=id_getcar(squad[sq]->squad[driver[p]]->carid);
                     if(v>=0)
                        if(driveskill(*squad[sq]->squad[driver[p]],*vehicle[v])==max)
                           goodp.push_back(p);
                  }

                  if(len(goodp))
                  {
                     int p=pickrandom(goodp);
                     for(int p2=0;p2<len(driver);p2++)
                     {
                        if(p2==p) continue;
                        squad[sq]->squad[driver[p2]]->is_driver=0;
                     }
                  }
               }
            }

            //PUT PEOPLE WITHOUT CARS INTO RANDOM CARS
               //THESE PEOPLE WILL NOT DRIVE
            for(int p=0;p<6;p++)
               if(squad[sq]->squad[p])
                  if(squad[sq]->squad[p]->carid==-1)
                  {
                     squad[sq]->squad[p]->carid=pickrandom(wantcar);
                     squad[sq]->squad[p]->is_driver=0;
                  }
         }

         //IF NEED CAR AND DON'T HAVE ONE...
            //NOTE: SQUADS DON'T TAKE FREE CARS
         if(location[squad[sq]->activity.arg]->needcar&&squad[sq]->squad[0])
            if(squad[sq]->squad[0]->carid==-1)
            {
               if(clearformess) erase();
               else makedelimiter();
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               addstr(squad[sq]->name, gamelog);
               addstr(" didn't have a car to get to ", gamelog);
               addstr(location[squad[sq]->activity.arg]->getname(), gamelog);
               addstr(".", gamelog);
               gamelog.nextMessage();

               getkey();

               //ON TO THE NEXT SQUAD
               squad[sq]->activity.type=ACTIVITY_NONE;
               continue;
            }

         // Give drivers experience if they actually travel
         if(squad[sq]->activity.arg!=squad[sq]->squad[0]->base)
            for(int i=0;i<6;i++)
               if(squad[sq]->squad[i]&&squad[sq]->squad[i]->carid!=-1&&squad[sq]->squad[i]->is_driver)
               {
                  switch (fieldskillrate)
                  {
                     case FIELDSKILLRATE_FAST:
                        squad[sq]->squad[i]->train(SKILL_DRIVING,10);break;
                     case FIELDSKILLRATE_CLASSIC:
                        squad[sq]->squad[i]->train(SKILL_DRIVING,5);break;
                     case FIELDSKILLRATE_HARD:
                        squad[sq]->squad[i]->train(SKILL_DRIVING, MAX(0, 5 - squad[sq]->squad[i]->get_skill(SKILL_DRIVING)));break;
                  }
               }

         //GO PLACES
         // Identify the "travel location" -- top level in multi-city play,
         // a particular district in one-city play
         int travelLocation=-1;
         for(int i=0;i<len(location);i++)
            if(location[i]->type==SITE_TRAVEL)
            {
               travelLocation=i;
               break;
            }

         // Verify travellers can afford the cost, and charge them
         bool canDepart=true;
         if(location[squad[sq]->activity.arg]->parent==travelLocation)
         {
            if(clearformess) erase();
            else makedelimiter();
            move(8,1);
            int price;
            for(price=0;price<6;price++) if(!squad[sq]->squad[price]) break;
            price*=100;
            if(ledger.get_funds()<price)
            {
               addstr_fl(gamelog,"%s couldn't afford tickets to go to %s.",squad[sq]->name,location[squad[sq]->activity.arg]->getname().c_str());
               canDepart=false;
            }
            else
            {
               ledger.subtract_funds(price,EXPENSE_TRAVEL);
               addstr_fl(gamelog,"%s spent $%d on tickets to go to %s.",squad[sq]->name,price,location[squad[sq]->activity.arg]->getname().c_str());
            }

            getkey();
         }

         if(canDepart) switch(location[squad[sq]->activity.arg]->type)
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
               if(clearformess) erase();
               else makedelimiter();
               move(8,1);
               addstr(squad[sq]->name, gamelog);
               addstr(" arrives in ", gamelog);
               addstr(location[squad[sq]->activity.arg]->getname(), gamelog);
               addstr(".", gamelog);
               gamelog.nextMessage();
               
               getkey();
               
            {
               int l = find_homeless_shelter(squad[sq]->activity.arg);
               // Base at new city's homeless shelter
               basesquad(squad[sq],l);
               locatesquad(squad[sq],l);
            }
               clearformess=1;
               break;
            case SITE_BUSINESS_DEPTSTORE:
            case SITE_BUSINESS_HALLOWEEN:
            case SITE_BUSINESS_PAWNSHOP:
            case SITE_BUSINESS_CARDEALERSHIP:
            case SITE_BUSINESS_ARMSDEALER:
               if(clearformess) erase();
               else makedelimiter();
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               addstr(squad[sq]->name, gamelog);
               addstr(" has arrived at ", gamelog);
               addstr(location[squad[sq]->activity.arg]->getname(), gamelog);
               addstr(".", gamelog);
               gamelog.nextMessage();
               
               getkey();
               
               activesquad=squad[sq];
               showcarprefs=-1;
               switch(location[squad[sq]->activity.arg]->type)
            {
               case SITE_BUSINESS_DEPTSTORE:
                  deptstore(squad[sq]->activity.arg);
                  break;
               case SITE_BUSINESS_HALLOWEEN:
                  halloweenstore(squad[sq]->activity.arg);
                  break;
               case SITE_BUSINESS_PAWNSHOP:
                  pawnshop(squad[sq]->activity.arg);
                  break;
               case SITE_BUSINESS_CARDEALERSHIP:
                  dealership(squad[sq]->activity.arg);
                  break;
               case SITE_BUSINESS_ARMSDEALER:
                  armsdealer(squad[sq]->activity.arg);
                  break;
            }
               showcarprefs=0;
               if(activesquad->squad[0]!=NULL)
                  locatesquad(activesquad,activesquad->squad[0]->base);
               clearformess=1;
               break;
            case SITE_HOSPITAL_UNIVERSITY:
            case SITE_HOSPITAL_CLINIC:
               if(clearformess) erase();
               else makedelimiter();
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               addstr(squad[sq]->name, gamelog);
               addstr(" has arrived at ", gamelog);
               addstr(location[squad[sq]->activity.arg]->getname(), gamelog);
               addstr(".", gamelog);
               gamelog.nextMessage();
               
               getkey();
               
               activesquad=squad[sq];
               hospital(squad[sq]->activity.arg);
               if(activesquad->squad[0]!=NULL)
                  locatesquad(activesquad,activesquad->squad[0]->base);
               clearformess=1;
               break;
            default:
               if(clearformess) erase();
               else makedelimiter();
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               if(squad[sq]->squad[0]->base==squad[sq]->activity.arg)
               {
                  addstr(squad[sq]->name, gamelog);
                  addstr(" looks around ", gamelog);
                  addstr(location[squad[sq]->activity.arg]->getname(), gamelog);
                  addstr(".", gamelog);
                  gamelog.nextMessage();
               }
               else
               {
                  addstr(squad[sq]->name, gamelog);
                  addstr(" has arrived at ", gamelog);
                  addstr(location[squad[sq]->activity.arg]->getname(), gamelog);
                  addstr(".", gamelog);
                  gamelog.nextMessage();
               }
               
               getkey();
               
               if(clearformess) erase();
               else makedelimiter();
               
               int c='t';
               
               if(location[squad[sq]->activity.arg]->lcs_renting()&&
                  location[squad[sq]->activity.arg]->type==SITE_INDUSTRY_WAREHOUSE)
                  c='s';
               else if(location[squad[sq]->activity.arg]->lcs_renting()&&
                       squad[sq]->squad[0]->base!=squad[sq]->activity.arg)
               {
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(8,1);
                  addstr("Why is the squad here?   (S)afe House, to cause (T)rouble, or (B)oth?");
                  
                  do c=getkey(); while(c!='s'&&c!='b'&&c!='t');
               }
               
               if(c=='s'||c=='b') basesquad(squad[sq],squad[sq]->activity.arg);
               if(c=='t'||c=='b')
               {
                  activesquad=squad[sq];
                  newsstoryst *ns=new newsstoryst;
                  ns->type=NEWSSTORY_SQUAD_SITE;
                  ns->positive=1;
                  ns->loc=squad[sq]->activity.arg;
                   ns->godeeplong = 0;
                  newsstory.push_back(ns);
                  mode_site(squad[sq]->activity.arg);
               }
               if(squad[sq]->squad[0])
                  locatesquad(squad[sq],squad[sq]->squad[0]->base);
               
               clearformess=1;
               break;
         }
         squad[sq]->activity.type=ACTIVITY_NONE;
      }
   }
   activesquad=oactivesquad;

   //HOSTAGES
   if(!disbanding) for(p=len(pool)-1;p>=0;p--)
   {
      if(!pool[p]->alive) continue;
      if(pool[p]->align!=1)
         tendhostage(pool[p],clearformess);
   }

   //ACTIVITIES FOR INDIVIDUALS
   if(!disbanding) for(p=0;p<len(pool);p++)
   {
      pool[p]->income=0;

      if(!pool[p]->alive) continue;
      if(pool[p]->clinic) continue;
      if(pool[p]->dating) continue;
      if(pool[p]->hiding) continue;

      if(pool[p]->location==-1)
      {
         //Had a crash bug on the siege check. Location was -1, probably set by 'partyrescue' and not reset during to messy violent chase.
         //This may prevent crashes.
         pool[p]->location = pool[p]->base;
      }
      //CLEAR ACTIONS FOR PEOPLE UNDER SIEGE
      if(location[pool[p]->location]->siege.siege)
      {
         switch(pool[p]->activity.type)
         {
         case ACTIVITY_HOSTAGETENDING:
         case ACTIVITY_TEACH_POLITICS:
         case ACTIVITY_TEACH_FIGHTING:
         case ACTIVITY_TEACH_COVERT:
         case ACTIVITY_HEAL:
         case ACTIVITY_REPAIR_ARMOR:
            break;
         default:
            pool[p]->activity.type=ACTIVITY_NONE;
            break;
         }
      }
      switch(pool[p]->activity.type)
      {
      case ACTIVITY_REPAIR_ARMOR:
         repairarmor(*pool[p],clearformess);
         break;
      case ACTIVITY_MAKE_ARMOR:
         makearmor(*pool[p],clearformess);
         // Uncomment this to have people stop making armor after the first day
         //pool[p]->activity.type=ACTIVITY_NONE;
         break;
      case ACTIVITY_WHEELCHAIR:
         getwheelchair(*pool[p],clearformess);
         if(pool[p]->flag & CREATUREFLAG_WHEELCHAIR)pool[p]->activity.type=ACTIVITY_NONE;
         break;
      case ACTIVITY_RECRUITING:
         recruitment_activity(*pool[p],clearformess);
         break;
      case ACTIVITY_STEALCARS:
         if(stealcar(*pool[p],clearformess))
            pool[p]->activity.type=ACTIVITY_NONE;
         else if(pool[p]->location!=-1&&location[pool[p]->location]->type==SITE_GOVERNMENT_POLICESTATION)
            criminalize(*pool[p],LAWFLAG_CARTHEFT);
         break;
      case ACTIVITY_POLLS:
         if(clearformess) erase();
         else makedelimiter();

         set_color(COLOR_WHITE,COLOR_BLACK,1);
         move(8,1);
         addstr(pool[p]->name, gamelog);
         addstr(" surfs the Net for recent opinion polls.", gamelog);
         gamelog.nextMessage();

         getkey();

         pool[p]->train(SKILL_COMPUTERS,MAX(3-pool[p]->get_skill(SKILL_COMPUTERS),1));

         survey(pool[p]);
         //pool[p]->activity.type=ACTIVITY_NONE;  No reason for this not to repeat.  -AM-

         clearformess=1;
         break;
      case ACTIVITY_VISIT:
         pool[p]->activity.type=ACTIVITY_NONE;
         break;
      case ACTIVITY_NONE:
         if(pool[p]->align==1&&!pool[p]->is_imprisoned()&&(pool[p]->get_armor().is_bloody()||pool[p]->get_armor().is_damaged()))
            repairarmor(*pool[p],clearformess);
         break;
      }
   }

   funds_and_trouble(clearformess);

   // Healing - determine medical support at each location
   int *healing=new int[len(location)];
   int *healing2=new int[len(location)];
   for(p=0;p<len(location);p++)
   {
      // Clinic is equal to a skill 6 liberal
      if(location[p]->type==SITE_HOSPITAL_CLINIC) healing[p]=6;
      // Hospital is equal to a skill 12 liberal
      else if(location[p]->type==SITE_HOSPITAL_UNIVERSITY) healing[p]=12;
      else healing[p]=0;
      healing2[p]=0;
   }
   if(!disbanding) for(p=0;p<len(pool);p++)
   {
      if(!pool[p]->alive) continue;
      if(pool[p]->hiding) continue;
      if(pool[p]->flag&CREATUREFLAG_SLEEPER) continue;
      // People will help heal even if they aren't specifically assigned to do so
      // Having a specific healing activity helps bookkeeping for the player, though
      // Only the highest medical skill is considered
      if(pool[p]->activity.type==ACTIVITY_HEAL||pool[p]->activity.type==ACTIVITY_NONE)
         if(pool[p]->location>-1&&
            healing[pool[p]->location]<pool[p]->get_skill(SKILL_FIRSTAID))
         {
            healing[pool[p]->location]=pool[p]->get_skill(SKILL_FIRSTAID);
            pool[p]->activity.type=ACTIVITY_HEAL;
         }
   }

   // Don't let starving locations heal
   for(p=0;p<len(location);p++)
      if(location[p]->type!=SITE_HOSPITAL_CLINIC && location[p]->type!=SITE_HOSPITAL_UNIVERSITY)
         if(!fooddaysleft(p))
            if(location[p]->siege.siege)
               healing[p]=0;

   //HEAL NON-CLINIC PEOPLE AND TRAIN
   if(!disbanding) for(p=0;p<len(pool);p++)
   {
      if(!(pool[p]->alive)) continue;

      if(clinictime(*pool[p]))
      {
         // For people in LCS home treatment
         if(pool[p]->clinic==false)
         {
            int damage=0; // Amount health degrades
            //int release=1;
            int transfer=0;

            // Give experience to caretakers
            if(pool[p]->location>-1) healing2[pool[p]->location]+=100-pool[p]->blood;

            // Cap blood at 100-injurylevel*20
            if(pool[p]->blood<100-(clinictime(*pool[p])-1)*20)
            {
               // Add health
               if(pool[p]->location>-1)pool[p]->blood+=1+healing[pool[p]->location]/3;
               if(pool[p]->blood>100-(clinictime(*pool[p])-1)*20)
                  pool[p]->blood=100-(clinictime(*pool[p])-1)*20;
               if(pool[p]->blood>100)
                  pool[p]->blood=100;
            }

            if(pool[p]->alive&&pool[p]->blood<0)
            {
               if(clearformess) erase();
               else makedelimiter();
               move(8,1);
               pool[p]->die();
               addstr(pool[p]->name, gamelog);
               addstr(" has died of injuries.", gamelog);
               gamelog.nextMessage();
               if (pool[p]->type == CREATURE_TERRAVITAE_LEADER)
                  newsstory.push_back(tv_leader_dies_story(pool[p], TVDEATH_INJURIES));
            }

            for(int w=0;w<BODYPARTNUM;w++)
            {
               // Limbs blown off
               if(pool[p]->wound[w]&WOUND_NASTYOFF)
               {
                  // Chance to stabilize/amputate wound
                  // Difficulty 12 (Will die if not treated)
                  if(pool[p]->location>-1&&healing[pool[p]->location]+LCSrandom(10)>12)
                     pool[p]->wound[w]=WOUND_CLEANOFF;
                  // Else take bleed damage (4)
                  else
                  {
                     damage+=4;
                     //release=0;
                     if(pool[p]->location>-1&&healing[pool[p]->location]+9<=12)
                        transfer=1;
                  }
               }
               // Bleeding wounds
               else if(pool[p]->wound[w]&WOUND_BLEEDING)
               {
                  // Chance to stabilize wound
                  // Difficulty 8 (1 in 10 of happening naturally)
                  if(pool[p]->location>-1&&healing[pool[p]->location]+LCSrandom(10)>8)
                     // Toggle bleeding off
                     pool[p]->wound[w]&=~WOUND_BLEEDING;
                  // Else take bleed damage (1)
                  else
                  {
                     damage+=1;
                     //release=0;
                  }
               }
               // Non-bleeding wounds
               else
               {  // Erase wound if almost fully healed, but preserve loss of limbs.
                  if(pool[p]->blood>=95)
                     pool[p]->wound[w]&=WOUND_CLEANOFF;
               }
            }
            // Critical hit wounds
            for(int i=SPECIALWOUND_RIGHTLUNG;i<SPECIALWOUNDNUM;++i)
            {
               int healdiff=14,permdamage=0,bleed=0,healed=0;
               // Specific treatment information on wounds
               switch(i)
               {
               case SPECIALWOUND_HEART:
                  healdiff=16;
                  bleed=8;
               case SPECIALWOUND_RIGHTLUNG:
               case SPECIALWOUND_LEFTLUNG:
                  permdamage=1;
               case SPECIALWOUND_LIVER:
               case SPECIALWOUND_STOMACH:
               case SPECIALWOUND_RIGHTKIDNEY:
               case SPECIALWOUND_LEFTKIDNEY:
               case SPECIALWOUND_SPLEEN:
                  healed=1;
                  bleed++;
                  break;
               case SPECIALWOUND_RIBS:
                  healed=RIBNUM;
                  break;
               case SPECIALWOUND_NECK:
               case SPECIALWOUND_UPPERSPINE:
               case SPECIALWOUND_LOWERSPINE:
                  healed=2;
                  break;
               }
               // If wounded
               if(pool[p]->special[i]!=healed&&(i==SPECIALWOUND_RIBS || pool[p]->special[i]!=1))
               {
                  // Chance to stabilize wound
                  if(pool[p]->location>-1&&healing[pool[p]->location]+LCSrandom(10)>healdiff)
                  {
                     // Remove wound
                     pool[p]->special[i]=healed;

                     if(permdamage)
                     {
                        // May take permanent health damage depending on
                        // quality of care
                        if(LCSrandom(20)>healing[pool[p]->location])
                        {
                           pool[p]->adjust_attribute(ATTRIBUTE_HEALTH,-1);
                           if(pool[p]->get_attribute(ATTRIBUTE_HEALTH,false)<=0)
                           {
                              pool[p]->set_attribute(ATTRIBUTE_HEALTH,1);
                           }
                        }
                     }
                  }
                  // Else take bleed damage
                  else
                  {
                     damage+=bleed;
                     //release=0;
                     if(healing[pool[p]->location]+9<=healdiff)
                        transfer=1;
                  }
               }
            }

            // Apply damage
            pool[p]->blood-=damage;

            if(transfer&&pool[p]->location>-1&&
               pool[p]->alive==1&&
               pool[p]->align==1&&
               location[pool[p]->location]->renting!=RENTING_NOCONTROL&&
               location[pool[p]->location]->type!=SITE_HOSPITAL_UNIVERSITY)
            {
               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               addstr(pool[p]->name, gamelog);
               addstr("'s injuries require professional treatment.", gamelog);
               gamelog.nextMessage();
               pool[p]->activity.type=ACTIVITY_CLINIC;

               getkey();
            }
         }
      }
   }

   //Give experience to medics
   for(int p=0;p<len(pool);p++)
   {
      //If present, qualified to heal, and doing so
      if(pool[p]->location>=0 && pool[p]->activity.type == ACTIVITY_HEAL)
      {
         //Clear activity if their location doesn't have healing work to do
         if(healing2[pool[p]->location]==0)
            pool[p]->activity.type=ACTIVITY_NONE;
         //Give experience based on work done and current skill
         else
            pool[p]->train(SKILL_FIRSTAID,MAX(0,healing2[pool[p]->location]/5-pool[p]->get_skill(SKILL_FIRSTAID)*2));
      }
   }
   delete[] healing;
   delete[] healing2;

   //DISPERSAL CHECK
   dispersalcheck(clearformess);
   
   //nuke any dead agents left over from secret missions
   for (int p = pool.size() - 1; p >= 0; p--)
   {
      if ((!pool[p]->alive) && (pool[p]->secretmission < 0))
         delete_and_remove(pool, p);
   }

   //DO RENT
   if(day==3&&!disbanding)
      for(int l=0;l<len(location);l++)
         if(location[l]->renting>0&&
            !location[l]->newrental)
         {  // if rent >= 1000000 this means you get should kicked out automatically
            if(ledger.get_funds()>=location[l]->renting&&location[l]->renting<1000000)
            {
               ledger.subtract_funds(location[l]->renting,EXPENSE_RENT);
            }
            //EVICTED!!!!!!!!!
            else
            {
               if(clearformess) erase();
               else makedelimiter();

               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               addstr("EVICTION NOTICE: ", gamelog);
               addstr(location[l]->name, gamelog);
               addstr(".  Possessions go to the shelter.", gamelog);
               gamelog.nextMessage();

               getkey();

               location[l]->renting=RENTING_NOCONTROL;

               int hs=find_homeless_shelter(l);
               //MOVE ALL ITEMS AND SQUAD MEMBERS
               for(int p=0;p<len(pool);p++)
               {
                  if(pool[p]->location==l) pool[p]->location=hs;
                  if(pool[p]->base==l) pool[p]->base=hs;
               }
               location[hs]->getloot(location[l]->loot);

               location[l]->compound_walls=0;
               location[l]->compound_stores=0;
               location[l]->front_business=-1;
            }
         }

   //MEET WITH POTENTIAL RECRUITS
   for(int i=len(pool)-1;i>=0;i--)
      pool[i]->meetings=0;
   if(!disbanding) for(int r=len(recruit)-1;r>=0;r--)
   {
      int p=getpoolcreature(recruit[r]->recruiter_id);
      // Stand up recruits if 1) recruiter does not exist, 2) recruiter was not able to return to a safehouse today
      // or 3) recruiter is dead.
      if(p!=-1&&((pool[p]->location!=-1&&location[pool[p]->location]->renting!=RENTING_NOCONTROL&&pool[p]->alive&&
         location[pool[p]->location]->city==location[recruit[r]->recruit->location]->city)||recruit[r]->timeleft>0))
      {
         //MEET WITH RECRUIT

         //TERMINATE NULL RECRUIT MEETINGS
         if(location[pool[p]->location]->siege.siege)
         {
            delete_and_remove(recruit,r);
            continue;
         }
         //DO MEETING
         else if(completerecruitmeeting(*recruit[r],p,clearformess))
         {
            delete_and_remove(recruit,r);
            continue;
         }
      }
      else
      {
         delete_and_remove(recruit,r);
         continue;
      }
   }
    

   //DO DATES
   if(!disbanding) for(int d=len(date)-1;d>=0;d--)
   {
      int p=getpoolcreature(date[d]->mac_id);
      // Stand up dates if 1) dater does not exist, or 2) dater was not able to return to a safehouse today (and is not in the hospital)
      
      if(p!=-1&&((pool[p]->location!=-1&&
	     (location[pool[p]->location]->renting!=RENTING_NOCONTROL||
         location[pool[p]->location]->type==SITE_HOSPITAL_CLINIC||
         location[pool[p]->location]->type==SITE_HOSPITAL_UNIVERSITY)&&
         location[pool[p]->base]->city==date[d]->city)||
	     date[d]->timeleft))
      {
         //VACATION
         if(date[d]->timeleft>0)
         {
            pool[p]->dating=--date[d]->timeleft;

            if(date[d]->timeleft==0)
            {
               int hs=find_homeless_shelter(date[d]->city);

               if(location[pool[p]->base]->siege.siege)
                  pool[p]->base=hs;

               pool[p]->location=pool[p]->base;

               if(completevacation(*date[d],p,clearformess))
               {
                  delete_and_remove(date,d);
                  continue;
               }
            }
         }
         //DO A DATE
         else
         {
            //TERMINATE NULL DATES
            if(location[pool[p]->location]->siege.siege)
            {
               delete_and_remove(date,d);
               continue;
            }
            //DO DATE
            else if(completedate(*date[d],p,clearformess))
            {
               delete_and_remove(date,d);
               continue;
            }
            else
            {
               pool[p]->dating=date[d]->timeleft;
               if(pool[p]->dating>0)
               {
                  //NOW KICK THE DATER OUT OF THE SQUAD AND LOCATION
                  removesquadinfo(*pool[p]);
                  pool[p]->location=-1;
               }
            }
         }
      }
      else
      {
         delete_and_remove(date,d);
         continue;
      }
   }
    
    
   //AGE THINGS
   day++;

   int pday=day,pmonth=month; // Find out if it's next month already.
   if(pday>monthday()) // Day counter has increased but end-of-month has not yet been
      pday=1,pmonth=(pmonth%12)+1; // checked so it has to be accounted for here.

   for(p=0;p<len(pool);p++)
   {
      pool[p]->stunned=0; // For lack of a better place, make stunning expire here

      // Increment number of days since joined/kidnapped
      pool[p]->joindays++;

      // Increment number of days been dead if dead
      if(!pool[p]->alive)
      {
         pool[p]->deathdays++;
         continue;
      }

      // animals, tanks don't have age effects at the moment
//TODO: Start aging effects for animals at age 12, take into account if they are genetic monsters or not.
      if(!pool[p]->animalgloss)
      {
         if(pool[p]->age>60)
         {
            int decrement=0;
            while(pool[p]->age-decrement>60)
            {
               if(LCSrandom(365*5)==0) //SlatersQuest: Reduce to 5 instead of 10
                  //Otherwise the life expectancy of a yoga instructor is 160!
               {
                  pool[p]->adjust_attribute(ATTRIBUTE_HEALTH,-1);
                  if(pool[p]->get_attribute(ATTRIBUTE_HEALTH,false)<=0 &&
                     pool[p]->get_attribute(ATTRIBUTE_HEALTH,true)<=1)
                  {
                     pool[p]->die();
                     if(clearformess) erase();
                     else makedelimiter();
                     set_color(COLOR_WHITE,COLOR_BLACK,1);
                     move(8,1);
                     addstr(pool[p]->name, gamelog);
                     addstr(" has passed away at the age of ", gamelog);
                     addstr(pool[p]->age, gamelog);
                     addstr(". The Liberal will be missed.", gamelog);
                     gamelog.nextMessage();
                     if (pool[p]->type == CREATURE_TERRAVITAE_LEADER)
                        newsstory.push_back(tv_leader_dies_story(pool[p], TVDEATH_OLD_AGE));

                     getkey();

                     break;
                  }
               }
               decrement+=10;
            }
            if(!pool[p]->alive)continue;
         }
         if(pmonth==pool[p]->birthday_month&&
            pday==pool[p]->birthday_day)
         {
            pool[p]->age++;
            switch(pool[p]->age)
            {
            case 13:
               pool[p]->type=CREATURE_TEENAGER; // aww, all grown up
               pool[p]->type_idname="CREATURE_TEENAGER";
               break;
            case 18:
               pool[p]->type=CREATURE_POLITICALACTIVIST; // ok seriously this time
               pool[p]->type_idname="CREATURE_POLITICALACTIVIST";
               break;
            }
         }
      }

      // Heal over time
      if(pool[p]->blood<100) pool[p]->blood++;
      
      //Complete secret missions
      if ((pool[p]->hiding == 1) && (pool[p]->secretmission > 0))
         complete_secret_mission(pool[p]->secretmission);
      
      endcheck(END_SECRET); //Need to do an end check for secret missions here

      // Updating for in hiding
      if(pool[p]->hiding>0)
      {
         if((--pool[p]->hiding)==0)
         {
            if(location[pool[p]->base]->siege.siege)
               pool[p]->hiding=1;
            else
            {
               pool[p]->location=pool[p]->base;

               if(clearformess) erase();
               else makedelimiter();

               set_color(COLOR_WHITE,COLOR_BLACK,1);
               move(8,1);
               addstr(pool[p]->name, gamelog);
               addstr(" regains contact with the LCS.", gamelog);
               gamelog.nextMessage();

               getkey();
            }
         }
      }

      // Check if news reports kidnapping
      if((pool[p]->flag&CREATUREFLAG_MISSING)&&
        !(pool[p]->flag&CREATUREFLAG_KIDNAPPED))
      {
         if(LCSrandom(14)+5<pool[p]->joindays)
         {
            pool[p]->flag|=CREATUREFLAG_KIDNAPPED;

            newsstoryst *ns=new newsstoryst;
            ns->type=NEWSSTORY_KIDNAPREPORT;
            ns->loc=pool[p]->location;
            ns->cr=pool[p];
            newsstory.push_back(ns);
         }
      }

      // Gain skill levels for anything where you have enough experience
      pool[p]->skill_up();
   }
    
     
    
   //DO REPORTING BY MAJOR NEWSPAPERS
   majornewspaper(clearformess,canseethings);
    
     
    
   //CLEAN UP GONE SQUADS
   cleangonesquads();
    
     
    
   //SIEGE?
   siegeturn(clearformess);
   siegecheck(canseethings);
   tvsiegecheck(canseethings);
    
     
    
   //CLEAN GONE SQUADS AGAIN
   cleangonesquads();

   showcarprefs=1;
   
    
     
    
   //Handle children, conception, etc. Pool first:
   for (int p = 0; p < pool.size(); p++)
   {
      check_child_conception(pool[p]);
   }
   //Then dates
   for (int d = 0; d < date.size(); d++)
   {
      for (int d2 = 0; d2 < date[d]->date.size(); d2++)
      {
         check_child_conception(date[d]->date[d2]);
      }
   }
   
   //Handle child aging
   age_children();
    
   
   //Lobbies
   for (int l = 0; l < location.size(); l++)
      daily_lobby_location(l, canseethings);
    
     
    
 //DID YOU WIN?
 if(wincheck())
 {
    liberalagenda(1);
    savehighscore(END_WON);
    reset();
    viewhighscores();
    end_game();
 }
    
     
   global_difficulty_counter++; //Global difficulty increases once/day.
}

enum DispersalTypes
{
   DISPERSAL_SAFE=-1,
   DISPERSAL_BOSSSAFE,
   DISPERSAL_NOCONTACT,
   DISPERSAL_BOSSINPRISON,
   DISPERSAL_HIDING,
   DISPERSAL_BOSSINHIDING,
   DISPERSAL_ABANDONLCS
};

/* squad members with no chain of command lose contact */
void dispersalcheck(char &clearformess)
{
   int p = 0;
   //NUKE DISPERSED SQUAD MEMBERS WHOSE MASTERS ARE NOT AVAILABLE
   if(len(pool))
   {
      // *JDS* I'm documenting this algorithm carefully because it
      // took me awhile to figure out what exactly was going on here.
      //
      // dispersal_status tracks whether each person has a secure chain of command.
      //
      // if dispersal_status == NOCONTACT, no confirmation of contact has been made
      // if dispersal_status == BOSSSAFE, confirmation that THEY are safe is given,
      //    but it is still needed to check whether their subordinates
      //    can reach them.
      // if dispersal_status == SAFE, confirmation has been made that this squad
      //    member is safe, and their immediate subordinates have also
      //    checked.
      //
      // The way the algorithm works, everyone starts at dispersal_status = NOCONTACT.
      // Then we start at the top of the chain of command and walk
      // down it slowly, marking people BOSSSAFE and then SAFE as we sweep
      // down the chain. If someone is dead or in an unreachable state,
      // they block progression down the chain to their subordinates,
      // preventing everyone who requires contact with that person
      // from being marked safe. After everyone reachable has been
      // reached and marked safe, all remaining squad members are nuked.
      vector<int> dispersal_status;
      dispersal_status.resize(len(pool));

      bool promotion;
      do
      {
         promotion=0;
         for(p=0;p<len(pool);p++)
         {
            // Default: members are marked dispersal_status = NOCONTACT
            //(no contact verified)
            dispersal_status[p]=DISPERSAL_NOCONTACT;
            // If member has no boss (founder level), mark
            // them dispersal_status = BOSSSAFE, using them as a starting point
            // at the top of the chain.
            if(pool[p]->hireid==-1)
            {
               if(!disbanding)
               {
                  dispersal_status[p]=DISPERSAL_BOSSSAFE;
                  if(pool[p]->hiding==-1)
                     pool[p]->hiding=LCSrandom(10)+5;
               }
               else dispersal_status[p]=DISPERSAL_BOSSINHIDING;
            }
            // If they're dead, mark them dispersal_status = SAFE, so they
            // don't ever have their subordinates checked
            // and aren't lost themselves (they're a corpse,
            // corpses don't lose contact)
            if(!pool[p]->alive&&!disbanding)
            {
               dispersal_status[p]=DISPERSAL_SAFE;
               //Attempt to promote their subordinates
               if(promotesubordinates(*pool[p],clearformess)) promotion=1;

               if(pool[p]->location==-1||location[pool[p]->location]->renting==RENTING_NOCONTROL)
                  delete_and_remove(pool,p--);
            }
         }
      } while(promotion);

      char changed;

      do // while(changed)
      {
         changed=0;

         char inprison;

         // Go through the entire pool to locate people at dispersal_status = BOSSSAFE,
         // so we can verify that their subordinates can reach them.
         for(p=len(pool)-1;p>=0;p--)
         {
            if(!pool[p]->alive) continue;
            if(pool[p]->location!=-1&&
               location[pool[p]->location]->type==SITE_GOVERNMENT_PRISON&&
             !(pool[p]->flag & CREATUREFLAG_SLEEPER))
            {
               inprison=1;
            }
            else inprison=0;

            // If your boss is in hiding
            if(dispersal_status[p]==DISPERSAL_BOSSINHIDING)
            {
               dispersal_status[p]=DISPERSAL_HIDING;
               for(int p2=len(pool)-1;p2>=0;p2--)
               {
                  if(pool[p2]->hireid==pool[p]->id && pool[p2]->alive)
                  {
                     dispersal_status[p2]=DISPERSAL_BOSSINHIDING; // Mark them as unreachable
                     changed=1; // Need another iteration
                  }
               }
            }

            // If in prison or unreachable due to a member of the command structure
            // above being in prison
            else if((dispersal_status[p]==DISPERSAL_BOSSSAFE&&inprison)||dispersal_status[p]==DISPERSAL_BOSSINPRISON)
            {
               int dispersalval=DISPERSAL_SAFE;
               if(pool[p]->flag&CREATUREFLAG_LOVESLAVE)
               {
                  if((dispersal_status[p]==DISPERSAL_BOSSINPRISON&&!inprison) ||
                     (dispersal_status[p]==DISPERSAL_BOSSSAFE    && inprison))
                  {
                     pool[p]->juice--; // Love slaves bleed juice when not in prison with their lover
                     if(pool[p]->juice<-50) dispersalval=DISPERSAL_ABANDONLCS;
                  }
               }
               dispersal_status[p]=dispersalval; // Guaranteed contactable in prison

               // Find all subordinates
               for(int p2=len(pool)-1;p2>=0;p2--)
               {
                  if(pool[p2]->hireid==pool[p]->id && pool[p2]->alive)
                  {
                     if(inprison) dispersal_status[p2]=DISPERSAL_BOSSINPRISON;
                     else dispersal_status[p2]=DISPERSAL_BOSSSAFE;
                     changed=1; // Need another iteration
                  }
               }
            }
            // Otherwise, if they're reachable
            else if(dispersal_status[p]==DISPERSAL_BOSSSAFE&&!inprison)
            {
               // Start looking through the pool again.
               for(int p2=len(pool)-1;p2>=0;p2--)
               {
                  // Locate each of this person's subordinates.
                  if(pool[p2]->hireid==pool[p]->id)
                  {
                     // Protect them from being dispersed -- their boss is
                     // safe. Their own subordinates will then be considered
                     // in the next loop iteration.
                     dispersal_status[p2]=DISPERSAL_BOSSSAFE;
                     // If they're hiding indefinitely and their boss isn't
                     // hiding at all, then have them discreetly return in a
                     // couple of weeks
                     if(pool[p2]->hiding==-1&&!pool[p]->hiding)
                        pool[p2]->hiding=LCSrandom(10)+3;
                     changed=1; // Take note that another iteration is needed.
                  }
               }
               // Now that we've dealt with this person's subordinates, mark
               // them so that we don't look at them again in this loop.
               dispersal_status[p]=DISPERSAL_SAFE;
            }
         }
      } while(changed); // If another iteration is needed, continue the loop.

      // After checking through the entire command structure, proceed
      // to nuke all squad members who are unable to make contact with
      // the LCS.
      for(p=len(pool)-1;p>=0;p--)
      {
         if(dispersal_status[p]==DISPERSAL_NOCONTACT||dispersal_status[p]==DISPERSAL_HIDING||dispersal_status[p]==DISPERSAL_ABANDONLCS)
         {
            if(clearformess) erase();
            else makedelimiter();

            if(!disbanding)
            {
               if(!pool[p]->hiding&&dispersal_status[p]==DISPERSAL_HIDING)
               {
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(8,1);
                  addstr(pool[p]->name, gamelog);
                  addstr(" has lost touch with the Liberal Crime Squad.", gamelog);
                  gamelog.nextMessage();

                  getkey();

                  set_color(COLOR_GREEN,COLOR_BLACK,1);
                  move(9,1);
                  addstr("The Liberal has gone into hiding...", gamelog);
                  gamelog.nextMessage();

                  getkey();
               }
               else if(dispersal_status[p]==DISPERSAL_ABANDONLCS)
               {
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(8,1);
                  addstr(pool[p]->name, gamelog);
                  addstr(" has abandoned the LCS.", gamelog);
                  gamelog.nextMessage();

                  getkey();
               }
               else if(dispersal_status[p]==DISPERSAL_NOCONTACT)
               {
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(8,1);
                  addstr(pool[p]->name, gamelog);
                  addstr(pool[p]->deathtype, gamelog);
                  gamelog.nextMessage();
                  getkey();
               }
            }

            removesquadinfo(*pool[p]);
            if(dispersal_status[p]==DISPERSAL_NOCONTACT||dispersal_status[p]==DISPERSAL_ABANDONLCS)
               delete_and_remove(pool,p);
            else
            {
               pool[p]->location=-1;
               if(!(pool[p]->flag & CREATUREFLAG_SLEEPER)) //Sleepers end up in shelter otherwise.
                  pool[p]->base=find_homeless_shelter(*pool[p]);
               pool[p]->activity.type=ACTIVITY_NONE;
               pool[p]->hiding=-1; // Hide indefinitely
            }
         }
      }
   }

   //MUST DO AN END OF GAME CHECK HERE BECAUSE OF DISPERSAL
   endcheck(END_DISPERSED);

   cleangonesquads();
}



/* promote a subordinate to maintain chain of command when boss is lost */
bool promotesubordinates(Creature &cr, char &clearformess)
{
   int p;

   int newboss=-1;
   int bigboss=-2;
   if(cr.hireid==-1)bigboss=-1;//Special: Founder
   int maxjuice=0; //Need more than 0 juice to get promoted
   int subordinates=0;

   //Need REVOLUTIONARY (100+) juice to take over founder role
   if(cr.hireid==-1)maxjuice=99;

   //Identify big boss and top subordinate
   for(p=0;p<len(pool);p++)
   {
      if(pool[p]->id==cr.id)continue;
      if(pool[p]->id==cr.hireid)bigboss=p;
      if(pool[p]->hireid==cr.id && pool[p]->alive && pool[p]->align==1)
      {
         subordinates++;
         //Brainwashed people inelligible for promotion to founder
         if(bigboss==-1 && pool[p]->flag & CREATUREFLAG_BRAINWASHED)continue;
         //Loveslaves inelligible for promotion to anything unless juice is high
         //in which case they get over it and continue to serve as a normal member
         if(pool[p]->flag & CREATUREFLAG_LOVESLAVE)
         {
            if(pool[p]->juice<100)continue;
            else pool[p]->flag &= ~CREATUREFLAG_LOVESLAVE;
         }

         // Highest juice liberal not a sleeper or subject to a life sentence gets promoted
         if(pool[p]->juice>maxjuice&&
            !(pool[p]->flag & CREATUREFLAG_SLEEPER)&&
            (pool[p]->location==-1||
            (location[pool[p]->location]->type!=SITE_GOVERNMENT_PRISON||pool[p]->sentence>=0)))
         {
            maxjuice=pool[p]->juice;
            newboss=p;
         }
      }
   }

   //No subordinates or none with sufficient juice to carry on
   if(subordinates==0 || newboss==-1)
   {
      if(cr.hireid!=-1)return 0;

      if(subordinates>0) // Disintegration of the LCS
      {
         if(clearformess) erase();
         else makedelimiter();

         set_color(COLOR_WHITE,COLOR_BLACK,1);
         move(8,1);
         addstr(cr.name, gamelog);
         addstr(" has died.", gamelog);
         gamelog.newline();

         getkey();

         move(10,1);
         addstr("There are none left with the courage and conviction to lead....", gamelog);
         gamelog.nextMessage();

         getkey();
      }
      return 0;
   }

   //Chain of command totally destroyed if dead person's boss also dead
   if(bigboss==-2 || (cr.hireid!=-1 && bigboss!=-1 && !pool[bigboss]->alive))return 0;

   //Promote the new boss
   pool[newboss]->hireid=cr.hireid;

   //Order secondary subordinates to follow the new boss
   if(subordinates>1)
   {
      for(p=0;p<len(pool);p++)
      {
         if(pool[p]->hireid==cr.id && // recruited by old boss that died
            p!=newboss &&             // not the new boss
            !(pool[p]->flag & CREATUREFLAG_LOVESLAVE)) // is not a love slave
         {
            pool[p]->hireid=pool[newboss]->id; // promote
         }
      }
   }

   if(clearformess) erase();
   else makedelimiter();

   if(bigboss!=-1) // Normal promotion
   {
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(8,1);
      addstr(pool[bigboss]->name, gamelog);
      addstr(" has promoted ", gamelog);
      addstr(pool[newboss]->name, gamelog);
      move(9,1);
      addstr("due to the death of ", gamelog);
      addstr(cr.name, gamelog);
      addstr(".", gamelog);
      if(subordinates>1)
      {
         gamelog.newline();
         move(11,1);
         addstr(pool[newboss]->name, gamelog);
         addstr(" will take over for ", gamelog);
         addstr(cr.name, gamelog);
         addstr(" in the command chain.", gamelog);
      }
      gamelog.nextMessage();

      getkey();
   }
   else // Founder level promotion
   {
      set_color(COLOR_WHITE,COLOR_BLACK,1);
      move(8,1);
      addstr(cr.name, gamelog);
      addstr(" has died.", gamelog);
      gamelog.newline();

      getkey();

      move(10,1);
      addstr(pool[newboss]->name, gamelog);
      addstr(" is the new leader of the Liberal Crime Squad!", gamelog);
      gamelog.nextMessage();

      getkey();

      cr.hireid=-2; // Make dead founder not founder.
   }
   return 1;
}




/* daily - manages too hot timer and when a site map should be re-seeded and renamed */
void advancelocations()
{
   //ADVANCE LOCATIONS
   for(int l=0;l<len(location);l++)
   {
      if(location[l]->closed>0)
      {
         location[l]->closed--;
         if(location[l]->closed==0)
         {  //Clean up graffiti, patch up walls, restore fire damage
            location[l]->changes.clear();

            //If high security is supported, chance to throw guards everywhere
            if(securityable(location[l]->type)&&LCSrandom(2))
               location[l]->highsecurity=60;
            //Else remodel the location, invalidate maps
            else initlocation(*location[l]);
         }
      }
      else if(location[l]->highsecurity>0)
      {  // Bank will remain on high security much longer
         if(location[l]->type!=SITE_BUSINESS_BANK)
            location[l]->highsecurity--;
         else if(!LCSrandom(5))
            location[l]->highsecurity--;
      }
   }
}



/* daily - returns true if the site type supports high security */
char securityable(int type)
{
   switch(type)
   {
      case SITE_BUSINESS_CIGARBAR:
      case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
      case SITE_LABORATORY_COSMETICS:
      case SITE_LABORATORY_GENETIC:
      case SITE_GOVERNMENT_FIRESTATION:
      case SITE_INDUSTRY_SWEATSHOP:
      case SITE_INDUSTRY_POLLUTER:
      case SITE_CORPORATE_HEADQUARTERS:
      case SITE_MEDIA_AMRADIO:
      case SITE_MEDIA_CABLENEWS:
         return 1;
//These places have better quality locks.
      case SITE_BUSINESS_BANK:
      case SITE_INDUSTRY_NUCLEAR:
      case SITE_GOVERNMENT_POLICESTATION:
      case SITE_GOVERNMENT_COURTHOUSE:
      case SITE_GOVERNMENT_PRISON:
      case SITE_GOVERNMENT_INTELLIGENCEHQ:
      case SITE_GOVERNMENT_ARMYBASE:
      case SITE_CORPORATE_HOUSE:
      case SITE_GOVERNMENT_WHITE_HOUSE:
      case SITE_EVIL_SUPERVILLAIN:
      case SITE_MEDIA_MOVIES:
		  return 2;
   }

   return 0;
}


/* daily - returns the number of days in the current month */
int monthday()
{
   switch(month)
   {
      case 2: return 28+(year%4==0&&(year%100!=0||year%400==0)); // February
      case 4: // April
      case 6: // June
      case 9: // September
      case 11: return 30; // November
      default: return 31; // January, March, May, July, August, October, & December
   }
}


/* Terra Vitae mod */
/* daily - completes secret mission of a particular type */
void complete_secret_mission(int missionskillplusone)
{
   enum MissionLoot {
      LOOT_TERRAVITAESECRETS, //Must be first
       LOOT_AMRADIOFILES,
       LOOT_CABLENEWSFILES,
      LOOT_CEOLOVELETTERS,
      LOOT_CEOPHOTOS,
      LOOT_CEOTAXPAPERS,
      LOOT_CHURCHFILES,
      LOOT_CORPFILES,
      LOOT_INTHQDISK,
      LOOT_MAFIAFILES,
      LOOT_MAFIAPHOTOS,
      LOOT_RESEARCHFILES,
      LOOT_SECRETDOCUMENTS,
      LOOT_NEC_REPORTS, //Must be last
      LOOTNUM
   };
   
   int missionskill = missionskillplusone - 1;
   int isendgame = (missionskill == SKILLNUM);
   int *AgentList = (int*) calloc(len(pool), sizeof(int));
   int *BonusList = (int*) calloc(len(pool), sizeof(int));
   int *SkillRolls = (int*) calloc(len(pool), sizeof(int));
   int *CombatRolls = (int*) calloc(len(pool), sizeof(int));
   int *DodgeRolls = (int*) calloc(len(pool), sizeof(int));
   int *DeadAgents = 0;
   int listlength = 0;
   int ymark = 12;
   int i, j, teamleader, maxteamskill, masterdifficulty, bestmissionskillresult, bestattackskillresult, bestdodgeskillresult, mysurvival, casualties, survivors, successful, moviealignment, bondgirlchance, lootcounter;
   
   //Set up movies
   int genrelist[GENRENUM], settinglist[VIEWNUM];
   for (i = 0; i < GENRENUM; i++)
      genrelist[i] = 0;
   for (i = 0; i < VIEWNUM; i++)
      settinglist[i] = 0;
   
   //Set up loot
   int lootlist[LOOTNUM];
   for (i = 0; i < LOOTNUM; i++)
      lootlist[i] = 0;
   
   //Get the agents
   for (i = 0; i < len(pool); i++)
   {
      if (pool[i]->hiding == 1)
      {
         if (pool[i]->secretmission == missionskillplusone)
         {
            AgentList[listlength] = i;
            listlength++;
            pool[i]->hiding = 0;
            pool[i]->secretmission = 0;
         }
      }
   }
   
   //Find the team leader
   for (i = 0, teamleader = 0, maxteamskill = 0; i < listlength; i++)
   {
      //Bonus for agent creature type
      BonusList[i] = pool[AgentList[i]]->juice / 100;
      
      switch (pool[AgentList[i]]->type)
      {            //Actual agents always get a bonus
         case CREATURE_TERRAVITAE_LEADER:
            if (isendgame) //Special end-of-game mission!
               BonusList[i]++;
         case CREATURE_AGENT:
         case CREATURE_TERRAVITAE_AGENT:
         case CREATURE_AGENCYASSASSIN:
         case CREATURE_SECRET_SERVICE:
            BonusList[i]++;
              //Secret agents get special bonus for secret agent stuff
              if ((missionskill == SKILL_COMPUTERS) || (missionskill == SKILL_STEALTH))
                  BonusList[i]++;
            break;
            //Academics get boni to scientific expeditions
         case CREATURE_SCIENTIST_LABTECH:
         case CREATURE_SCIENTIST_EMINENT:
         case CREATURE_GRADUATESTUDENT:
         case CREATURE_TERRAVITAE_STUDENT:
            if ((missionskill == SKILL_SCIENCE) || (missionskill == SKILL_PSYCHOLOGY) || (missionskill == SKILL_FIRSTAID))
               BonusList[i] += 2;
              break;
              //Students are also good at athletics
          case CREATURE_COLLEGESTUDENT:
          case CREATURE_CHEERLEADER:
              if (missionskill == SKILL_TAILORING)
                 BonusList[i] += 2;
            break;
            //Teachers get boni to, well, teaching
         case CREATURE_TEACHER:
            if (missionskill == SKILL_TEACHING)
               BonusList[i] += 2;
            break;
            //Marriage specialists are good at finding quality mates
         case CREATURE_TERRAVITAE_SPOUSE:
         case CREATURE_BRIDE:
         case CREATURE_GROOM:
         case CREATURE_BESTMAN:
         case CREATURE_MAIDOFHONOR:
            if (missionskill == SKILL_SEDUCTION)
               BonusList[i] += 2;
            break;
            //Military men and women are good at fighting wars
         case CREATURE_SOLDIER:
         case CREATURE_MILITARYOFFICER:
         case CREATURE_MILITARYPOLICE:
         case CREATURE_POWERSOLDIER:
         case CREATURE_VETERAN:
         case CREATURE_SEAL:
            if ((missionskill == SKILL_PERSUASION) || (missionskill == SKILL_DRIVING) || (missionskill == SKILL_BUSINESS) || (missionskill == SKILL_SECURITY) || (missionskill == SKILL_STEALTH))
               BonusList[i] += 2;
            break;
            //Amerindians are good at finding Amerindian relics
         case CREATURE_AMERINDIAN_CITIZEN:
         case CREATURE_AMERINDIAN_SHAMAN:
         case CREATURE_AMERINDIAN_POLICE:
            if (missionskill == SKILL_RELIGION)
               BonusList[i] += 2;
            break;
            //Athletes are good at performance
         case CREATURE_ATHLETE:
         case CREATURE_MARTIALARTIST:
         case CREATURE_YOGAINSTRUCTOR:
          case CREATURE_FOOTBALLCOACH:
            if (missionskill == SKILL_TAILORING)
               BonusList[i] += 2;
            break;
         default:
            break;

      }
      
      if ((pool[AgentList[i]]->get_skill(missionskill) + BonusList[i]) > maxteamskill)
      {
         maxteamskill = pool[AgentList[i]]->get_skill(missionskill) + BonusList[i];
         teamleader = i;
      }
   }
   
   
   //We now have the identity of the team leader, and all of the core skills needed.
   erase();
   move(5, 1);
   set_color(COLOR_WHITE,COLOR_BLACK,1);
   addstr(pool[AgentList[teamleader]]->name, gamelog);
   addstr("'s team, consisting of ", gamelog);
   for (i = 0; i < listlength; i++)
   {
      if (i == teamleader)
      {
         if (pool[AgentList[teamleader]]->gender_liberal == GENDER_MALE)
            addstr("himself", gamelog);
         else if (pool[AgentList[teamleader]]->gender_liberal == GENDER_FEMALE)
            addstr("herself", gamelog);
         else
            addstr("xerself", gamelog);
      }
      else
         addstr(pool[AgentList[i]]->name, gamelog);
      
      if (i == (listlength - 1))
         addstr(", have finished their secret mission.", gamelog);
      else if (i == (listlength - 2))
         addstr(", and ", gamelog);
      else
         addstr(", ", gamelog);
   }
   
   gamelog.nextMessage();
   getch();
    
    
   
   //Endgame skill is science
   if (isendgame)
      missionskill = SKILL_SCIENCE;
    
    //Difficulty increases with the number of different missions that have been completed
    for (i = 0, masterdifficulty = 0; i < SKILLNUM; i++)
    {
        if (nec_defeats[i])
            masterdifficulty++;
    }
    if (masterdifficulty == 0)
        masterdifficulty = DIFFICULTY_SUPERHEROIC + isendgame - 5;
    else if (masterdifficulty == 1)
        masterdifficulty = DIFFICULTY_SUPERHEROIC + isendgame - 4;
    else if (masterdifficulty < 4)
        masterdifficulty = DIFFICULTY_SUPERHEROIC + isendgame - 3;
    else if (masterdifficulty < 8)
        masterdifficulty = DIFFICULTY_SUPERHEROIC + isendgame - 2;
    else if (masterdifficulty < 16)
        masterdifficulty = DIFFICULTY_SUPERHEROIC + isendgame - 1;
    else
        masterdifficulty = DIFFICULTY_SUPERHEROIC + isendgame;
    //Missions you've already done are easier.
    if (nec_defeats[missionskill] && !isendgame)
        masterdifficulty -= 2;

    
    // Each agent makes two rolls: a skill roll, and a combat roll. The skill roll takes into account the aforementioned bonuses due to juice and character class.
    for (i = 0, bestmissionskillresult = 0, bestattackskillresult = 0; i < listlength; i++)
    {
        const attackst* attack_used = pool[AgentList[i]]->get_weapon().get_attack(false, false, false);
        int weaponskill = attack_used->skill;
        
        SkillRolls[i] = pool[AgentList[i]]->skill_roll(missionskill) + BonusList[i];
        CombatRolls[i] = pool[AgentList[i]]->skill_roll(weaponskill);
        DodgeRolls[i] = pool[AgentList[i]]->skill_roll(SKILL_DODGE);
        
        if (SkillRolls[i] > bestmissionskillresult)
            bestmissionskillresult = SkillRolls[i];
        if (CombatRolls[i] > bestattackskillresult)
            bestattackskillresult = CombatRolls[i];
        if (DodgeRolls[i] > bestdodgeskillresult)
            bestdodgeskillresult = DodgeRolls[i];
    }
    
    //Note that success can still be reversed if no agents survive.
    if ((bestmissionskillresult >= masterdifficulty) && (bestattackskillresult >= (masterdifficulty - 4)) && (bestdodgeskillresult >= (masterdifficulty - 8)))
        successful = 1;
    else
        successful = 0;
   
   //Now, we see if any agents died, and train those that survived.
   for (i = 0, casualties = 0, survivors = 0; i < listlength; i++)
   {
       //If mission is successful, you can survive either by killing the threat before it kills you, or by dodging it.
       if (successful)
       {
           if (CombatRolls[i] >= (masterdifficulty - 4))
               mysurvival = 1;
           else if (DodgeRolls[i] >= (masterdifficulty - 4))
               mysurvival = 1;
           else
               mysurvival = 0;
       }
       //If mission is not successful, then you have to both kill a threat AND make the dodge roll, OR make the dodge roll at full difficulty
       else
       {
           if (CombatRolls[i] >= (masterdifficulty - 4))
           {
               if (DodgeRolls[i] >= (masterdifficulty - 4))
                   mysurvival = 1;
               else
                   mysurvival = 0;
           }
           else if (DodgeRolls[i] >= masterdifficulty)
               mysurvival = 1;
           else
               mysurvival = 0;
       }
             
      //Live or dead?
      if (mysurvival)
      {
         //Survived! Train up!
         const attackst* attack_used = pool[AgentList[i]]->get_weapon().get_attack(false, false, false);
         int weaponskill = attack_used->skill;
         
         survivors++;
         
         pool[AgentList[i]]->train(missionskill, 30 * (1 + successful));
         pool[AgentList[i]]->train(weaponskill, 10 * (2 + successful));
         pool[AgentList[i]]->train(SKILL_DODGE, 12 * (2 + successful));
         addjuice(*pool[AgentList[i]], 50, 1000);
      }
      else
      {
         //Time to play Chopin (or Taps)
         int headprob = 2, heartprob = 3, exanguine = 2, burning = 1;
         int randomint;
         
         if (DeadAgents == 0)
            DeadAgents = (int*) calloc(listlength, sizeof(int));
         
         DeadAgents[casualties] = pool[AgentList[i]]->id;
         casualties++;
         
         //Scenarios
         switch (missionskill)
         {
             case SKILL_SCIENCE: //Poachers in the jungle
            case SKILL_RELIGION: //Adventure-archeology on Amerindian relics
             case SKILL_TEACHING: //Creationists in the classroom
             case SKILL_TAILORING: //Sports teams indoors
               heartprob += 6;
               break;
             case SKILL_SEDUCTION: //Finding liberal-alignment mutants
            case SKILL_PERSUASION: //War with a drug lord
             case SKILL_BUSINESS: //Corporations bribing governments
               heartprob += 2;
               headprob += 2;
               exanguine += 2;
               break;
            case SKILL_COMPUTERS: //Hacking the NSA's computers
            case SKILL_PSYCHOLOGY: //Corporate consumer-influence propaganda
            case SKILL_SECURITY: //Fighting an agro-company's security
            case SKILL_FIRSTAID: //Manufactured invasive species
             case SKILL_STREETSENSE: //Gang-banger eugenics
             case SKILL_STEALTH: //Assassinating foreign government
               headprob += 6;
               break;
            case SKILL_DRIVING: //War against a mega-corp
               heartprob += 2;
               exanguine += 2;
               burning += 4;
               break;
            default: break;
         }
         
         if (teamleader == i)
            exanguine /= 2;
         
         headprob += pool[AgentList[i]]->get_attribute(ATTRIBUTE_INTELLIGENCE, false) / 2;
         heartprob += pool[AgentList[i]]->get_attribute(ATTRIBUTE_HEALTH, false) / 2;
         exanguine *= 2;
         burning *= 2;
         
         randomint = LCSrandom(headprob + heartprob + exanguine + burning);
         set_color(COLOR_MAGENTA,COLOR_BLACK,1);
         move(ymark, 1);
         ymark++;
         
         if (randomint < headprob)
         {
            addstr(pool[AgentList[i]]->name, gamelog);
            addstr(" was caught by surprise and shot in the forehead.", gamelog);
            pool[AgentList[i]]->alive = 0;
            pool[AgentList[i]]->blood = 0;
            pool[AgentList[i]]->die();
            if (pool[AgentList[i]]->type == CREATURE_TERRAVITAE_LEADER)
               newsstory.push_back(tv_leader_dies_story(pool[AgentList[i]], TVDEATH_SECRET_SHOT_HEAD));
         }
         else if (randomint < (headprob + heartprob))
         {
            addstr(pool[AgentList[i]]->name, gamelog);
            addstr(" was shot in the heart in the heat of the main confrontation.", gamelog);
            pool[AgentList[i]]->alive = 0;
            pool[AgentList[i]]->blood = 0;
            pool[AgentList[i]]->die();
            if (pool[AgentList[i]]->type == CREATURE_TERRAVITAE_LEADER)
               newsstory.push_back(tv_leader_dies_story(pool[AgentList[i]], TVDEATH_SECRET_SHOT_HEART));
         }
         else if (randomint < (headprob + heartprob + exanguine))
         {
            addstr(pool[AgentList[i]]->name, gamelog);
            addstr(" suffered multiple shooting and other injuries, and eventually died of them.", gamelog);
            pool[AgentList[i]]->alive = 0;
            pool[AgentList[i]]->blood = 0;
            pool[AgentList[i]]->die();
            if (pool[AgentList[i]]->type == CREATURE_TERRAVITAE_LEADER)
               newsstory.push_back(tv_leader_dies_story(pool[AgentList[i]], TVDEATH_SECRET_BLEDOUT));
         }
         else
         {
            addstr(pool[AgentList[i]]->name, gamelog);
            addstr(" was cooked alive in an explosion", gamelog);
            pool[AgentList[i]]->alive = 0;
            pool[AgentList[i]]->blood = 0;
            pool[AgentList[i]]->die();
            if (pool[AgentList[i]]->type == CREATURE_TERRAVITAE_LEADER)
               newsstory.push_back(tv_leader_dies_story(pool[AgentList[i]], TVDEATH_SECRET_BURNED));
         }
         
         gamelog.nextMessage();
         getch();
      }
   }
   
   //If no survivors, then retroactively mission is a failure
   if (!survivors)
      successful = 0;
   
   
   ymark++;
   if (ymark > 18)
      ymark = 10;
   
   move(ymark, 1);
   ymark += 2;
   if (successful)
   {
      if (casualties)
      {
         set_color(COLOR_CYAN, COLOR_BLACK, 1);
         addstr("Despite the casualties, ", gamelog);
         addstr(pool[AgentList[teamleader]]->name, gamelog);
         addstr("'s team was able to complete the mission! ", gamelog);
      }
      else
      {
         set_color(COLOR_GREEN, COLOR_BLACK, 1);
         addstr(pool[AgentList[teamleader]]->name, gamelog);
         addstr("'s team has achieved an amazing success! ", gamelog);
      }
      
      
       //Most important step: harm the NEC!
       nec_defeats[missionskillplusone - 1]++;
       
       //Loot and NEC defeats begin here
       lootlist[LOOT_TERRAVITAESECRETS] = 2;
       for (i = 0, j = 0; i < SKILLNUM; i++)
       {
           if (nec_defeats[i])
               j++;
       }
       if (LCSrandom(16) < (j - 4))
           lootlist[LOOT_NEC_REPORTS]++;
       
      switch (missionskillplusone - 1)
      {
         case SKILL_SCIENCE:
            addstr("An endangered species has been saved, and the evil poachers will never threaten another again!", gamelog);
            change_public_opinion(VIEW_BIODIVERSITY,25);
            settinglist[VIEW_BIODIVERSITY] = 1;
            settinglist[VIEW_FOOD] = 1;
            settinglist[VIEW_CONSERVATIVECRIMESQUAD] = 1;
            genrelist[GENRE_ADVENTURE] = 1;
            genrelist[GENRE_FANTASY] = 1;
              genrelist[GENRE_SCIFI] = 1;
              genrelist[GENRE_SPACEOPERA] = 1;
            lootlist[LOOT_RESEARCHFILES] = 1;
              getch();
              addstr(" This is bound to get Mafia exotic animal smugglers a little riled up.");
              offended_mafia++;
              faction_army_weakening(SIEGE_MAFIA, 1);
              getch();
            break;
         case SKILL_TEACHING:
            addstr("A generation of American young people now understand that science and religion need not conflict!", gamelog);
            change_public_opinion(VIEW_RELIGION,25);
            settinglist[VIEW_RELIGION] = 1;
            settinglist[VIEW_FREESPEECH] = 1;
            genrelist[GENRE_SUPERHERO] = 1;
            genrelist[GENRE_SCIFI] = 1;
            lootlist[LOOT_CHURCHFILES] = 1;
              getch();
              addstr(" This is bound to get Conservative Church pastors a little riled up.");
              offended_church++;
              faction_army_weakening(SIEGE_CHURCH, 1);
              getch();
            break;
         case SKILL_COMPUTERS:
            addstr("Many professional and amateur natural scientists owe you their lives!", gamelog);
            change_public_opinion(VIEW_INTELLIGENCE,25);
            settinglist[VIEW_INTELLIGENCE] = 1;
            settinglist[VIEW_BIODIVERSITY] = 1;
            settinglist[VIEW_LIBERALCRIMESQUADPOS] = 1;
            genrelist[GENRE_SPY] = 1;
            lootlist[LOOT_SECRETDOCUMENTS] = 1;
            lootlist[LOOT_INTHQDISK] = 1;
              getch();
              addstr(" This is bound to get the Government a little riled up.");
              offended_cia++;
              faction_army_weakening(SIEGE_CIA, 1);
              getch();
            break;
         case SKILL_PSYCHOLOGY:
            addstr("An entire city's population can now see through corporate lies and plan for the future!", gamelog);
            change_public_opinion(VIEW_CORPORATECULTURE,25);
              settinglist[VIEW_CORPORATECULTURE] = 1;
              settinglist[VIEW_CEOSALARY] = 1;
              settinglist[VIEW_POLLUTION] = 1;
              genrelist[GENRE_NOIR] = 1;
              genrelist[GENRE_SCIFI] = 1;
              genrelist[GENRE_SPY] = 1;
              lootlist[LOOT_CORPFILES] = 1;
              getch();
              addstr(" This is bound to get Corporate propagandists a little riled up.");
              offended_amradio++;
              offended_cablenews++;
              faction_army_weakening(SIEGE_HICKS, 1);
              getch();
            break;
         case SKILL_SEDUCTION:
            addstr("Instinctively nature-loving people can now live in less fear of reprisal when they procreate more of their kind!", gamelog);
            change_public_opinion(VIEW_SEXUALFREEDOM,25);
              settinglist[VIEW_SEXUALFREEDOM] = 1;
              settinglist[VIEW_LIBERALCRIMESQUADPOS] = 1;
              genrelist[GENRE_DISASTER] = 1;
              genrelist[GENRE_SPY] = 1;
              genrelist[GENRE_SCIFI] = 1;
              genrelist[GENRE_PORNOGRAPHY] = 1;
              genrelist[GENRE_ROMANCE] = 1;
            lootlist[LOOT_INTHQDISK] = 1;
            lootlist[LOOT_RESEARCHFILES] = 1;
            lootlist[LOOT_SECRETDOCUMENTS] = 1;
              getch();
              addstr(" This is bound to get the eugenicist Government a little riled up.");
              offended_cia++;
              faction_army_weakening(SIEGE_CIA, 1);
              getch();
            break;
         case SKILL_PERSUASION:
            addstr("A small country, but a country, now has the freedom to pursue its own eco-friendly policies!", gamelog);
            change_public_opinion(VIEW_DRUGS,25);
            settinglist[VIEW_DRUGS] = 1;
            settinglist[VIEW_BIODIVERSITY] = 1;
            genrelist[GENRE_PORNOGRAPHY] = 1;
            genrelist[GENRE_SPY] = 1;
            genrelist[GENRE_WAR] = 1;
            lootlist[LOOT_CEOLOVELETTERS] = 1;
            lootlist[LOOT_CEOPHOTOS] = 1;
            lootlist[LOOT_MAFIAFILES] = 1;
            lootlist[LOOT_MAFIAPHOTOS] = 1;
              getch();
              addstr(" This is bound to get the Mafia and other drug lords a little riled up.");
              offended_mafia++;
              faction_army_weakening(SIEGE_MAFIA, 1);
              getch();
            break;
         case SKILL_SECURITY:
            addstr("Evil genetics companies will now think twice before deliberately trying to destroy the world!", gamelog);
            change_public_opinion(VIEW_GENETICS,25);
            settinglist[VIEW_GENETICS] = 1;
            settinglist[VIEW_CORPORATECULTURE] = 1;
            settinglist[VIEW_BIODIVERSITY] = 1;
            genrelist[GENRE_SCIFI] = 1;
            genrelist[GENRE_SPY] = 1;
            genrelist[GENRE_SUPERHERO] = 1;
            genrelist[GENRE_WAR] = 1;
            lootlist[LOOT_CEOLOVELETTERS] = 1;
            lootlist[LOOT_CEOPHOTOS] = 1;
            lootlist[LOOT_CEOTAXPAPERS] = 1;
            lootlist[LOOT_CORPFILES] = 1;
            lootlist[LOOT_RESEARCHFILES] = 1;
              getch();
              addstr(" This is bound to get genetics Corporations a little riled up.");
              offended_corps++;
              faction_army_weakening(SIEGE_CORPORATE, 1);
              getch();
            break;
         case SKILL_RELIGION:
            addstr("These pieces of our Native American heritage will never again fall into the wrong hands!", gamelog);
            change_public_opinion(VIEW_AMERINDIANS,25);
            settinglist[VIEW_AMERINDIANS] = 1;
            settinglist[VIEW_RELIGION] = 1;
            genrelist[GENRE_ADVENTURE] = 1;
            genrelist[GENRE_DISASTER] = 1;
            genrelist[GENRE_FANTASY] = 1;
            genrelist[GENRE_SPACEOPERA] = 1;
            genrelist[GENRE_SUPERHERO] = 1;
            genrelist[GENRE_WESTERN]++;
            lootlist[LOOT_CHURCHFILES] = 1;
              getch();
              addstr(" This is bound to get fundamentalist Churches a little riled up.");
              offended_church++;
              faction_army_weakening(SIEGE_CHURCH, 1);
              getch();
            break;
         case SKILL_STREETSENSE:
            addstr("Gangland eugenics no longer poses a threat to the people of that city!", gamelog);
            change_public_opinion(VIEW_LIBERALCRIMESQUADPOS,25);
            settinglist[VIEW_LIBERALCRIMESQUADPOS] = 1;
            settinglist[VIEW_GENETICS] = 1;
            settinglist[VIEW_SUPERHUMANS] = 1;
            genrelist[GENRE_NOIR] = 1;
            genrelist[GENRE_SCIFI] = 1;
            genrelist[GENRE_SUPERHERO] = 1;
            lootlist[LOOT_MAFIAFILES] = 1;
            lootlist[LOOT_RESEARCHFILES] = 1;
              getch();
              addstr(" This is bound to get various Gangs a little riled up.");
              offended_gangs++;
              faction_army_weakening(SIEGE_GANGS, 1);
              getch();
            break;
         case SKILL_FIRSTAID:
            addstr("Those megafauna are safe, and now, so is their habitat!", gamelog);
            change_public_opinion(VIEW_ANIMALRESEARCH,25);
            settinglist[VIEW_ANIMALRESEARCH] = 1;
            settinglist[VIEW_BIODIVERSITY] = 1;
            genrelist[GENRE_DISASTER] = 1;
            genrelist[GENRE_SCIFI] = 1;
            genrelist[GENRE_SPY] = 1;
            lootlist[LOOT_MAFIAFILES] = 1;
            lootlist[LOOT_MAFIAPHOTOS] = 1;
            lootlist[LOOT_RESEARCHFILES] = 1;
              getch();
              addstr(" This is bound to get the Mafia a little riled up.");
              offended_mafia++;
              faction_army_weakening(SIEGE_MAFIA, 1);
              getch();
            break;
         case SKILL_BUSINESS:
            addstr("That country's national parks are safe, and its government more democratic!", gamelog);
            change_public_opinion(VIEW_ELECTIONS,25);
            settinglist[VIEW_BIODIVERSITY] = 1;
            settinglist[VIEW_ELECTIONS] = 1;
            settinglist[VIEW_CORPORATECULTURE] = 1;
            settinglist[VIEW_CEOSALARY] = 1;
            genrelist[GENRE_ADVENTURE] = 1;
            genrelist[GENRE_SPY] = 1;
            lootlist[LOOT_CORPFILES] = 1;
            lootlist[LOOT_MAFIAFILES] = 1;
              getch();
              addstr(" This is bound to get the Corporations a little riled up.");
              offended_corps++;
              faction_army_weakening(SIEGE_CORPORATE, 1);
              getch();
            break;
         case SKILL_DRIVING:
            addstr("We have struck a blow against the armies of evil!", gamelog);
            change_public_opinion(VIEW_MILITARY,25);
            settinglist[VIEW_BIODIVERSITY] = 1;
            settinglist[VIEW_CORPORATECULTURE] = 1;
            settinglist[VIEW_MILITARY] = 1;
              genrelist[GENRE_SPY] = 1;
              genrelist[GENRE_WAR] = 1;
              genrelist[GENRE_SPACEOPERA] = 1;
              lootlist[LOOT_SECRETDOCUMENTS] = 1;
              lootlist[LOOT_CORPFILES] = 1;
              getch();
              addstr(" This is bound to get Government interventionists a little riled up.");
              offended_corps++;
              faction_army_weakening(SIEGE_CORPORATE, 1);
              getch();
            break;
          case SKILL_STEALTH:
              addstr("An international war criminal whose crimes against nature match those against humanity will threaten the Earth no more!");
              change_public_opinion(VIEW_UNITEDNATIONS,25);
              settinglist[VIEW_BIODIVERSITY] = 1;
              settinglist[VIEW_UNITEDNATIONS] = 1;
              settinglist[VIEW_INTELLIGENCE] = 1;
              settinglist[VIEW_TORTURE] = 1;
              genrelist[GENRE_ACTION] = 1;
              genrelist[GENRE_SPY] = 1;
              genrelist[GENRE_WAR] = 1;
              lootlist[LOOT_INTHQDISK] = 1;
              getch();
              addstr(" This is bound to get the war criminal's Government allies a little riled up.");
              offended_cia++;
              faction_army_weakening(SIEGE_CIA, 1);
              getch();
              break;
          case SKILL_TAILORING:
              addstr("Yes, human athletes are part of nature, despite what the Conservative media may want!");
              change_public_opinion(VIEW_ATHLETICS,25);
              settinglist[VIEW_ATHLETICS] = 1;
              settinglist[VIEW_SEXUALFREEDOM] = 1;
              settinglist[VIEW_WOMEN] = 1;
              genrelist[GENRE_ACTION] = 1;
              genrelist[GENRE_ADVENTURE] = 1;
              genrelist[GENRE_PORNOGRAPHY] = 1;
              lootlist[LOOT_AMRADIOFILES] = 1;
              lootlist[LOOT_CABLENEWSFILES] = 1;
              lootlist[LOOT_RESEARCHFILES] = 1;
              getch();
              addstr(" This is bound to get Conservative Athletes a little riled up.");
              offended_sportsteams++;
              faction_army_weakening(SIEGE_SPORTSTEAMS, 1);
              getch();
              break;
         case SKILLNUM:
            addstr("The New Earth Conspiracy lies defeated! A new age now begins in which human beings live as part of nature, and life on Earth is free to reach for the stars!", gamelog);
            
            move(ymark, 1);
            ymark++;
            
            addstr("A new general election will be held in honor of your success.", gamelog);
            for (i = 0; i < VIEWNUM; i++)
            {
               switch (i)
               {
                  case VIEW_GUNCONTROL:
                  case VIEW_MILITARY:
                     attitude[i] = 0;
                     break;
                  case VIEW_AMRADIO:
                  case VIEW_CABLENEWS:
                     attitude[i] = 25;
                     break;
                  default:
                     attitude[i] = 100;
                     break;
               }
            }
            for (i = 0; i < LAWNUM; i++)
            {
               switch(i)
               {
                  case LAW_GUNCONTROL:
                  case LAW_MILITARY:
                  case LAW_NUCLEARPOWER:
                     law[i] = -2;
                     break;
                  default:
                     law[i] = 2;
                     break;
               }
            }
            
            auto_election = 15; //Force all elections
            house_stalin = 0;
            house_liberal = 0;
            senate_stalin = 0;
            senate_liberal = 0;
            primary_liberal = 0;
            primary_conservative = 0;
            pres_stalin = 0;
            pres_liberal = 0;
            getch();
            elections(true, true);
            music.play(MUSIC_VICTORY);
            
            liberalagenda(2);
            savehighscore(END_TRUEWON);
            reset();
            viewhighscores();
            end_game();
            
         default:
            break;
      }
      
      move(ymark, 1);
      ymark++;
      getch();
      
      for (i = 0, lootcounter = 0; i < LOOTNUM; i++)
         lootcounter += lootlist[i];
      lootcounter = LCSrandom(lootcounter);
      for (i = 0; i < LOOTNUM; i++)
      {
         if (lootcounter < lootlist[i])
         {
            lootlist[i] = -1;
             break;
         }
         else
            lootcounter -= lootlist[i];
      }
      
      Item *newloot = 0;
      for (i = 0; i < LOOTNUM; i++)
      {
         if (lootlist[i] < 0)
         {
            switch (i)
            {
                case LOOT_AMRADIOFILES:
                    newloot = new Loot(*loottype[getloottype("LOOT_AMRADIOFILES")]);
                    addstr("The expedition brought back damning files that will surely embarrass AM radio studios!");
                    break;
                case LOOT_CABLENEWSFILES:
                    newloot = new Loot(*loottype[getloottype("LOOT_CABLENEWSFILES")]);
                    addstr("The expedition brought back damning files that will surely embarrass cable news studios!");
                    break;
               case LOOT_CEOLOVELETTERS:
                  newloot = new Loot(*loottype[getloottype("LOOT_CEOLOVELETTERS")]);
                  addstr("The expedition brings back love letters from the evil corporate CEO! ", gamelog);
                  break;
               case LOOT_CEOPHOTOS:
                  newloot = new Loot(*loottype[getloottype("LOOT_CEOPHOTOS")]);
                  addstr("The expedition brings back compromising photographics of the evil corporate CEO! ", gamelog);
                  break;
               case LOOT_CEOTAXPAPERS:
                  newloot = new Loot(*loottype[getloottype("LOOT_CEOTAXPAPERS")]);
                  addstr("The expedition brings back incriminating reports of the evil corporate CEO's taxes in his native country! ", gamelog);
                  break;
               case LOOT_CHURCHFILES:
                  newloot = new Loot(*loottype[getloottype("LOOT_CHURCHFILES")]);
                  addstr("The expedition brings back comepelling evidence of hypocricy by mainstream churches! ", gamelog);
                  break;
               case LOOT_CORPFILES:
                  newloot = new Loot(*loottype[getloottype("LOOT_CORPFILES")]);
                  addstr("The expedition brings back incriminating files from a corporate office within the United States! ", gamelog);
                  break;
               case LOOT_INTHQDISK:
                  newloot = new Loot(*loottype[getloottype("LOOT_INTHQDISK")]);
                  addstr("The expedition recovers a disk full of files describing detailed wrong doing by agents within the U.S. government! ", gamelog);
                  break;
               case LOOT_MAFIAFILES:
                  newloot = new Loot(*loottype[getloottype("LOOT_MAFIAFILES")]);
                  addstr("The expedition recovers a page of orders left behind by the organized crime syndicate behind the conspiracy that your agents defeated! ", gamelog);
                  break;
               case LOOT_MAFIAPHOTOS:
                  newloot = new Loot(*loottype[getloottype("LOOT_MAFIAPHOTOS")]);
                  addstr("The expedition recovers photographs of a defeated crime boss' illicit activities! ", gamelog);
                  break;
               case LOOT_NEC_REPORTS:
                  newloot = new Loot(*loottype[getloottype("LOOT_NEC_REPORTS")]);
                  addstr("In addition, our heroes have brought back evidence of a globe-spanning conspiracy that will shatter the world's perceptions of... everything! ", gamelog);
                  break;
               case LOOT_RESEARCHFILES:
                  newloot = new Loot(*loottype[getloottype("LOOT_RESEARCHFILES")]);
                  addstr("In addition, your agents bring back scientific reports providing damning evidence of the villains of your adventure's wrongdoing! ", gamelog);
                  break;
               case LOOT_SECRETDOCUMENTS:
                  newloot = new Loot(*loottype[getloottype("LOOT_SECRETDOCUMENTS")]);
                  addstr("The expedition recovers a dossier of secret files from the deep state within the U.S. government! ", gamelog);
                  break;
               case LOOT_TERRAVITAESECRETS:
                  newloot = new Loot(*loottype[getloottype("LOOT_TERRAVITAESECRETS")]);
                  addstr(pool[AgentList[teamleader]]->name, gamelog);
                  addstr(" has also brought back a record of Terra Vitae activities, ready for the Liberal Guardian!", gamelog);
                  break;
               default:
                  erase();
                  addstr("complete_secret_mission: loot index ");
                  addstr(i);
                  addstr(" not recognized.");
                  getch();
                  break;
            }
            
            location[pool[AgentList[teamleader]]->base]->loot.push_back(newloot);
            getch();
         }
      }
      
      
      
      //Weaken the NEC's corrupting influence!
      change_public_opinion(VIEW_TERRAVITAE, 25);
      
      //Bond girls for everybody!
      for (i = 0; i < listlength; i++)
      {
          if (pool[AgentList[i]]->hireid < 0)
              bondgirlchance = 100;
          else if (pool[AgentList[i]]->type == CREATURE_TERRAVITAE_LEADER)
              bondgirlchance = 100;
          else
              bondgirlchance = 50;
          
          if (SkillRolls[i] > bestmissionskillresult)
              bondgirlchance += 100;
          if (CombatRolls[i] > bestattackskillresult)
              bondgirlchance += 50;
          if (DodgeRolls[i] > bestdodgeskillresult)
              bondgirlchance += 25;
          
          bondgirlchance /= (1 + sqrt(nec_defeats[missionskillplusone - 1]));
                   
         if (LCSrandom(100) < bondgirlchance)
            create_bond_girl(pool[AgentList[i]], missionskillplusone - 1);
      }
    }
   else
   {
      set_color(COLOR_RED, COLOR_BLACK, 1);
      addstr(pool[AgentList[teamleader]]->name, gamelog);
      addstr("'s team's mission was a failure.", gamelog);
      
      switch (missionskillplusone - 1)
      {
         case SKILL_SCIENCE:
            settinglist[VIEW_BIODIVERSITY] = 1;
            settinglist[VIEW_FOOD] = 1;
            settinglist[VIEW_CONSERVATIVECRIMESQUAD] = 1;
              genrelist[GENRE_ADVENTURE] = 1;
              genrelist[GENRE_FANTASY] = 1;
                genrelist[GENRE_SCIFI] = 1;
                genrelist[GENRE_SPACEOPERA] = 1;
            break;
         case SKILL_TEACHING:
            settinglist[VIEW_RELIGION] = 1;
            settinglist[VIEW_FREESPEECH] = 1;
            genrelist[GENRE_SUPERHERO] = 1;
            genrelist[GENRE_SCIFI] = 1;
            break;
         case SKILL_COMPUTERS:
            settinglist[VIEW_INTELLIGENCE] = 1;
            settinglist[VIEW_BIODIVERSITY] = 1;
            settinglist[VIEW_LIBERALCRIMESQUADPOS] = 1;
            genrelist[GENRE_SPY] = 1;
            break;
         case SKILL_PSYCHOLOGY:
              settinglist[VIEW_CORPORATECULTURE] = 1;
              settinglist[VIEW_CEOSALARY] = 1;
              settinglist[VIEW_POLLUTION] = 1;
              genrelist[GENRE_NOIR] = 1;
              genrelist[GENRE_SCIFI] = 1;
              genrelist[GENRE_SPY] = 1;
            break;
         case SKILL_SEDUCTION:
            settinglist[VIEW_SEXUALFREEDOM] = 1;
            settinglist[VIEW_LIBERALCRIMESQUADPOS] = 1;
            genrelist[GENRE_DISASTER] = 1;
            genrelist[GENRE_SPY] = 1;
            genrelist[GENRE_SCIFI] = 1;
            genrelist[GENRE_PORNOGRAPHY] = 1;
            genrelist[GENRE_ROMANCE] = 1;
            break;
         case SKILL_PERSUASION:
            settinglist[VIEW_DRUGS] = 1;
            settinglist[VIEW_BIODIVERSITY] = 1;
            settinglist[VIEW_INTELLIGENCE] = 1;
            genrelist[GENRE_PORNOGRAPHY] = 1;
            genrelist[GENRE_SPY] = 1;
            genrelist[GENRE_WAR] = 1;
            break;
         case SKILL_SECURITY:
              settinglist[VIEW_GENETICS] = 1;
              settinglist[VIEW_CORPORATECULTURE] = 1;
              settinglist[VIEW_BIODIVERSITY] = 1;
              genrelist[GENRE_SCIFI] = 1;
              genrelist[GENRE_SPY] = 1;
              genrelist[GENRE_SUPERHERO] = 1;
              genrelist[GENRE_WAR] = 1;
            break;
         case SKILL_RELIGION:
            settinglist[VIEW_AMERINDIANS] = 1;
            settinglist[VIEW_RELIGION] = 1;
            genrelist[GENRE_ADVENTURE] = 1;
            genrelist[GENRE_DISASTER] = 1;
            genrelist[GENRE_SUPERHERO] = 1;
            genrelist[GENRE_FANTASY] = 1;
            genrelist[GENRE_SPACEOPERA] = 1;
            genrelist[GENRE_WESTERN]++;
            break;
         case SKILL_STREETSENSE:
            settinglist[VIEW_LIBERALCRIMESQUADPOS] = 1;
            settinglist[VIEW_GENETICS] = 1;
            settinglist[VIEW_SUPERHUMANS] = 1;
            genrelist[GENRE_SCIFI] = 1;
            genrelist[GENRE_SUPERHERO] = 1;
            break;
         case SKILL_FIRSTAID:
            settinglist[VIEW_ANIMALRESEARCH] = 1;
            settinglist[VIEW_BIODIVERSITY] = 1;
            genrelist[GENRE_DISASTER] = 1;
            genrelist[GENRE_SCIFI] = 1;
            genrelist[GENRE_SPY] = 1;
            break;
         case SKILL_BUSINESS:
            settinglist[VIEW_BIODIVERSITY] = 1;
            settinglist[VIEW_ELECTIONS] = 1;
            settinglist[VIEW_CORPORATECULTURE] = 1;
            settinglist[VIEW_CEOSALARY] = 1;
            genrelist[GENRE_ADVENTURE] = 1;
            genrelist[GENRE_SPY] = 1;
            break;
         case SKILL_DRIVING:
            settinglist[VIEW_CORPORATECULTURE] = 1;
            settinglist[VIEW_MILITARY] = 1;
            genrelist[GENRE_SPY] = 1;
            genrelist[GENRE_WAR] = 1;
            genrelist[GENRE_SPACEOPERA] = 1;
            break;
          case SKILL_STEALTH:
              settinglist[VIEW_BIODIVERSITY] = 1;
              settinglist[VIEW_UNITEDNATIONS] = 1;
              settinglist[VIEW_INTELLIGENCE] = 1;
              settinglist[VIEW_TORTURE] = 1;
              genrelist[GENRE_ACTION] = 1;
              genrelist[GENRE_ADVENTURE] = 1;
              genrelist[GENRE_SPY] = 1;
              break;
          case SKILL_TAILORING:
              settinglist[VIEW_ATHLETICS] = 1;
              settinglist[VIEW_BIODIVERSITY] = 1;
              settinglist[VIEW_SEXUALFREEDOM] = 1;
              settinglist[VIEW_WOMEN] = 1;
              genrelist[GENRE_ACTION] = 1;
              genrelist[GENRE_PORNOGRAPHY] = 1;
              genrelist[GENRE_SPACEOPERA] = 1;
              break;
         case SKILLNUM:
            genrelist[GENRE_ADVENTURE] = 1;
            genrelist[GENRE_DISASTER] = 1;
            genrelist[GENRE_SPY] = 2;
            genrelist[GENRE_SCIFI] = 2;
            genrelist[GENRE_SUPERHERO] = 2;
            genrelist[GENRE_PORNOGRAPHY] = 2;
            genrelist[GENRE_SPACEOPERA] = 2;
            genrelist[GENRE_WAR] = 1;
            genrelist[GENRE_WESTERN] = 1;
            settinglist[VIEW_BIODIVERSITY] = 1;
            settinglist[VIEW_AMERINDIANS] = 1;
            settinglist[VIEW_SEXUALFREEDOM] = 1;
            settinglist[VIEW_SUPERHUMANS] = 1;
            settinglist[VIEW_RELIGION] = 1;
            break;
      }
   }
   
   gamelog.nextMessage();
   getch();
   
   
   //Mark the dead agents to nuke
   for (i = 0; i < casualties; i++)
   {
      for (j = 0; j < pool.size(); j++)
      {
         if (DeadAgents[i] == pool[j]->id)
            pool[j]->secretmission = -1;
      }
   }
    
    //Move returning agents to homeless shelter if current safehouse is besieged.
    for (i = 0; i < listlength; i++)
    {
       if (location[pool[AgentList[i]]->base]->siege.siege)
          pool[AgentList[i]]->base = find_homeless_shelter(*pool[AgentList[i]]);
       
       pool[AgentList[i]]->location = pool[AgentList[i]]->base;
        pool[AgentList[i]]->activity.type = ACTIVITY_NONE;
    }
    
    
   
   
   //Inspire movies
   if (successful)
   {
      if (casualties)
         moviealignment = ALIGN_LIBERAL;
      else
         moviealignment = ALIGN_ELITELIBERAL;
   }
   else
      moviealignment = ALIGN_ARCHCONSERVATIVE;
   
   for (i = 0; i < VIEWNUM; i++)
   {
      for (j = 0; j < GENRENUM; j++)
      {
         if (settinglist[i] && genrelist[j])
            CheckMovieInspiration(10, j, VIEW_TERRAVITAE, i, moviealignment, INSPIRATION_SECRETMISSION, -1, 1);
      }
   }
   
   
   
   
   //Final step: free all of this memory we've allocated
   free(AgentList);
   free(BonusList);
   free(SkillRolls);
   free(CombatRolls);
   free(DodgeRolls);
   if (DeadAgents != 0)
      free(DeadAgents);
}



/* Terra Vitae mod - daily - creates a love-interest for a successful agent on a Terra Vitae secret mission */
void create_bond_girl(Creature *MyAgent, int missionskill)
{
   //The "Bond Girl" can be male or female and can be the same or opposite sex of the agent. It's called a Bond Girl as an homage to you-know-who.
   
   Creature *BondGirl = new Creature;
   int typelist[20];
   int listlength = 0, i = 0, likesmen = 0, likeswomen = 0, likesme = 0, issmart = 0, ishealthy = 0, ispersonable = 0;
   
   for (i = 0; i < 20; i++)
      typelist[i] = -1;
    
    //Scoring: each Bond Girl counts toward defeating the NEC!
    nec_defeats[missionskill]++;
   
   switch (missionskill)
   {
      case SKILL_SCIENCE: //Poaching the rainforest
         typelist[0] = CREATURE_SCIENTIST_EMINENT;
         typelist[1] = CREATURE_SCIENTIST_LABTECH;
         typelist[2] = CREATURE_AMERINDIAN_SHAMAN;
         typelist[3] = CREATURE_COLLEGESTUDENT;
         typelist[4] = CREATURE_GRADUATESTUDENT;
           typelist[5] = CREATURE_TERRAVITAE_STUDENT;
           typelist[6] = CREATURE_AGENT;
         typelist[7] = CREATURE_MERC;
         typelist[8] = CREATURE_MAFIA_HITMAN;
         typelist[9] = CREATURE_SUPERHERO;
           typelist[10] = CREATURE_MAFIA_YOYIMBO;
         listlength = 11;
         issmart = 1;
         ishealthy = 1;
         break;
      case SKILL_TEACHING: //Religion in the classroom
         typelist[0] = CREATURE_TEACHER;
         typelist[1] = CREATURE_COLLEGESTUDENT;
         typelist[2] = CREATURE_GRADUATESTUDENT;
         typelist[3] = CREATURE_SCIENTIST_LABTECH;
         typelist[4] = CREATURE_SCIENTIST_EMINENT;
         typelist[5] = CREATURE_PRIEST;
         typelist[6] = CREATURE_NUN;
         listlength = 7;
         issmart = 1;
         ispersonable = 1;
         break;
      case SKILL_COMPUTERS: //NSA database
         typelist[0] = CREATURE_COLLEGESTUDENT;
         typelist[1] = CREATURE_GRADUATESTUDENT;
         typelist[2] = CREATURE_SCIENTIST_LABTECH;
         typelist[3] = CREATURE_SCIENTIST_EMINENT;
         typelist[4] = CREATURE_TEACHER;
         typelist[5] = CREATURE_AGENT;
         typelist[6] = CREATURE_SECRET_SERVICE;
         typelist[7] = CREATURE_PROGRAMMER;
         issmart = 1;
         ishealthy = 1;
         if ((endgamestate > 0) && (endgamestate < ENDGAME_CCS_DEFEATED))
         {
            typelist[8] = CREATURE_CCS_VIGILANTE;
            typelist[9] = CREATURE_CCS_SNIPER;
            listlength = 10;
         }
         else
            listlength = 8;
         break;
      case SKILL_PSYCHOLOGY: //Corporations and tragedy of the commons
         typelist[0] = CREATURE_CRITIC_ART;
         typelist[1] = CREATURE_CRITIC_MUSIC;
         typelist[2] = CREATURE_WORKER_SECRETARY;
         typelist[3] = CREATURE_CLERK;
         typelist[4] = CREATURE_CORPORATE_MANAGER;
         typelist[5] = CREATURE_TELEMARKETER;
           typelist[6] = CREATURE_CARSALESMAN;
         typelist[7] = CREATURE_RADIOPERSONALITY;
         typelist[8] = CREATURE_NEWSANCHOR;
         typelist[9] = CREATURE_PSYCHOLOGIST;
         listlength = 10;
         ispersonable = 1;
         break;
      case SKILL_SEDUCTION: //Nature-loving genetics
         typelist[0] = CREATURE_TERRAVITAE_AGENT;
         typelist[1] = CREATURE_TERRAVITAE_STUDENT;
         typelist[2] = CREATURE_TERRAVITAE_SPOUSE;
         typelist[3] = CREATURE_GROOM;
         typelist[4] = CREATURE_BRIDE;
         typelist[5] = CREATURE_ATHLETE;
         typelist[6] = CREATURE_YOGAINSTRUCTOR;
         typelist[7] = CREATURE_HIPPIE;
         typelist[8] = CREATURE_SUPERHERO;
         typelist[9] = CREATURE_SUPERCRIMINAL;
         listlength = 10;
         issmart = 1;
         ishealthy = 1;
         break;
      case SKILL_PERSUASION: //CIA-sponsored drug lord
         typelist[0] = CREATURE_SOLDIER;
         typelist[1] = CREATURE_MILITARYOFFICER;
         typelist[2] = CREATURE_COP;
         typelist[3] = CREATURE_GANGUNIT;
         typelist[4] = CREATURE_MAFIA_LADY;
         typelist[5] = CREATURE_MAFIA_HITMAN;
         typelist[6] = CREATURE_MERC;
           typelist[7] = CREATURE_SWAT;
           typelist[8] = CREATURE_MILITARYPOLICE;
         listlength = 9;
         ishealthy = 1;
         break;
      case SKILL_SECURITY: //Agro-invasive species
         typelist[0] = CREATURE_SCIENTIST_LABTECH;
         typelist[1] = CREATURE_SCIENTIST_EMINENT;
         typelist[2] = CREATURE_MAFIA_LADY;
         typelist[3] = CREATURE_MAFIA_HITMAN;
         typelist[4] = CREATURE_MERC;
         typelist[5] = CREATURE_GANGMEMBER;
         typelist[6] = CREATURE_SUPERHERO;
           typelist[7] = CREATURE_TERRAVITAE_AGENT;
           typelist[8] = CREATURE_SECURITYGUARD;
         listlength = 9;
         issmart = 1;
         break;
      case SKILL_RELIGION: //Amerindian relics
         typelist[0] = CREATURE_AMERINDIAN_CITIZEN;
         typelist[1] = CREATURE_AMERINDIAN_SHAMAN;
         typelist[2] = CREATURE_SCIENTIST_EMINENT;
         typelist[3] = CREATURE_SCIENTIST_LABTECH;
         typelist[4] = CREATURE_AGENT;
         typelist[5] = CREATURE_THIEF;
         typelist[6] = CREATURE_MILITARYOFFICER;
         typelist[7] = CREATURE_SOLDIER;
         typelist[8] = CREATURE_MILITARYPOLICE;
         listlength = 9;
         issmart = 1;
         break;
      case SKILL_STREETSENSE: //Super-gangster breeding program
         typelist[0] = CREATURE_MAFIA_HITMAN;
         typelist[1] = CREATURE_MAFIA_LADY;
         typelist[2] = CREATURE_GANGMEMBER;
         typelist[3] = CREATURE_COP;
         typelist[4] = CREATURE_GANGUNIT;
         typelist[5] = CREATURE_SCIENTIST_LABTECH;
         typelist[6] = CREATURE_THIEF;
           typelist[7] = CREATURE_SWAT;
           typelist[8] = CREATURE_DOCTOR;
           typelist[9] = CREATURE_NURSE;
           typelist[10] = CREATURE_MAFIA_YOYIMBO;
         listlength = 11;
         ishealthy = 1;
         break;
      case SKILL_FIRSTAID: //Genetically-engineered crop diseases
         typelist[0] = CREATURE_SCIENTIST_LABTECH;
         typelist[1] = CREATURE_SCIENTIST_EMINENT;
         typelist[2] = CREATURE_DOCTOR;
         typelist[3] = CREATURE_NURSE;
         //The following are a reference to the plot of On Her Majesty's Secret Service (1969), where this is the villain's plot - hopefully, your wife will stay with you and not get shot in the peach!
         typelist[4] = CREATURE_AGENT; //James Bond
         typelist[5] = CREATURE_MAFIA_LADY; //Teresa di Vincenzo
         listlength = 6;
         ispersonable = 1;
         break;
      case SKILL_BUSINESS: //Bribing dissolving national parks
         typelist[0] = CREATURE_CORPORATE_MANAGER;
         typelist[1] = CREATURE_WORKER_SECRETARY;
         typelist[2] = CREATURE_COP;
         typelist[3] = CREATURE_MERC;
         typelist[4] = CREATURE_SOLDIER;
         typelist[5] = CREATURE_MILITARYOFFICER;
           typelist[6] = CREATURE_AGENT;
           typelist[7] = CREATURE_SWAT;
           typelist[8] = CREATURE_MAFIA_HITMAN;
           typelist[9] = CREATURE_MAFIA_LADY;
           typelist[10] = CREATURE_MAFIA_YOYIMBO;
         listlength = 11;
         ispersonable = 1;
         break;
      case SKILL_DRIVING: //War over coral reefs
         typelist[0] = CREATURE_AGENT;
         typelist[1] = CREATURE_SOLDIER;
         typelist[2] = CREATURE_MILITARYOFFICER;
         typelist[3] = CREATURE_POWERSOLDIER;
         typelist[4] = CREATURE_SUPERHERO;
           typelist[5] = CREATURE_SEAL;
           typelist[6] = CREATURE_MERC;
           typelist[7] = CREATURE_MAFIA_YOYIMBO;
         listlength = 8;
         ishealthy = 1;
         break;
       case SKILL_STEALTH: //Assassinating a war criminal
           typelist[0] = CREATURE_AGENT;
           typelist[1] = CREATURE_AGENCYASSASSIN;
           typelist[2] = CREATURE_THIEF;
           typelist[3] = CREATURE_TERRAVITAE_AGENT;
           typelist[4] = CREATURE_SUPERHERO;
           typelist[5] = CREATURE_SUPERCRIMINAL;
           typelist[6] = CREATURE_MILITARYOFFICER;
           typelist[7] = CREATURE_SEAL;
           typelist[8] = CREATURE_MAFIA_YOYIMBO;
           listlength = 9;
           issmart = 1;
           break;
       case SKILL_TAILORING: //Media scheming over university athletics
           typelist[0] = CREATURE_ATHLETE;
           typelist[1] = CREATURE_YOGAINSTRUCTOR;
           typelist[2] = CREATURE_COLLEGESTUDENT;
           typelist[3] = CREATURE_GRADUATESTUDENT;
           typelist[4] = CREATURE_TERRAVITAE_STUDENT;
           typelist[5] = CREATURE_TERRAVITAE_SPOUSE;
           typelist[6] = CREATURE_FOOTBALLCOACH;
           typelist[7] = CREATURE_CAMERAMAN;
           typelist[8] = CREATURE_NEWSANCHOR;
           typelist[9] = CREATURE_JOURNALIST;
           typelist[10] = CREATURE_CHEERLEADER;
           listlength = 11;
           ishealthy = 1;
           break;
   }
   
   makecreature(*BondGirl, typelist[LCSrandom(listlength)]);
   
   //Do I like men, women, or both?
   //Step one: check my existing lovers
   for (i = 0; i < pool.size(); i++)
   {
      if ((MyAgent->flag & CREATUREFLAG_LOVESLAVE) && (pool[i]->id == MyAgent->hireid))
         likesme = 1;
      else if ((pool[i]->flag & CREATUREFLAG_LOVESLAVE) && (pool[i]->hireid == MyAgent->id))
         likesme = 1;
      else
         likesme = 0;
      
      if (likesme)
      {
         if (pool[i]->gender_liberal == GENDER_MALE)
            likesmen = 1;
         else if (pool[i]->gender_liberal == GENDER_FEMALE)
            likeswomen = 1;
      }
   }
   //I am single - 80% heterosexual, 10% homosexual, 10% bisexual
   if ((!likesmen) && (!likeswomen))
   {
      if (!LCSrandom(5))
      {
         if (!LCSrandom(2))
         {
            likeswomen = 1;
            likesmen = 1;
         }
         else
         {
            if (MyAgent->gender_liberal == GENDER_MALE)
               likesmen = 1;
            else if (MyAgent->gender_liberal == GENDER_FEMALE)
               likeswomen = 1;
            else
            {
               likeswomen = 1;
               likesmen = 1;
            }
         }
      }
      else
      {
         if (MyAgent->gender_liberal == GENDER_FEMALE)
            likesmen = 1;
         else if (MyAgent->gender_liberal == GENDER_MALE)
            likeswomen = 1;
         else
         {
            likeswomen = 1;
            likesmen = 1;
         }
      }
   }
   
   //Some creature types are incompatible with some genders - fix this now
   if ((!likesmen) && (BondGirl->type == CREATURE_GROOM))
      makecreature(*BondGirl, CREATURE_BRIDE);
   else if ((!likeswomen) && (BondGirl->type == CREATURE_BRIDE))
      makecreature(*BondGirl, CREATURE_GROOM);
   else if ((!likeswomen) && (BondGirl->type == CREATURE_MAFIA_LADY))
      makecreature(*BondGirl, CREATURE_MAFIA_HITMAN);
   else if ((!likeswomen) && (BondGirl->type == CREATURE_NUN))
      makecreature(*BondGirl, CREATURE_PRIEST);
   
   //Set the companion's gender
   if ((!likesmen) && (BondGirl->gender_conservative == GENDER_MALE))
      BondGirl->gender_conservative = BondGirl->gender_liberal = GENDER_FEMALE;
   else if ((!likeswomen) && (BondGirl->gender_conservative == GENDER_FEMALE))
      BondGirl->gender_conservative = BondGirl->gender_liberal = GENDER_MALE;
   
   //Age
   if (MyAgent->age < 30)
   {
      if (BondGirl->age > 30)
         BondGirl->age = 20 + LCSrandom(10);
   }
   else
      BondGirl->age = LCSrandom(15) + MyAgent->age - 10;
   
   //Stats
   if (issmart && (BondGirl->get_attribute(ATTRIBUTE_INTELLIGENCE, false) < 8))
      BondGirl->set_attribute(ATTRIBUTE_INTELLIGENCE, MAX(6 + LCSrandom(4), BondGirl->get_attribute(ATTRIBUTE_INTELLIGENCE, false)));
   if (ishealthy && (BondGirl->get_attribute(ATTRIBUTE_HEALTH, false) < 8))
      BondGirl->set_attribute(ATTRIBUTE_HEALTH, MAX(6 + LCSrandom(4), BondGirl->get_attribute(ATTRIBUTE_HEALTH, false)));
   if (ispersonable && (BondGirl->get_attribute(ATTRIBUTE_CHARISMA, false) < 8))
      BondGirl->set_attribute(ATTRIBUTE_CHARISMA, MAX(6 + LCSrandom(4), BondGirl->get_attribute(ATTRIBUTE_CHARISMA, false)));
   
   //Always attractive
   MTSetupRequisiteSkill(BondGirl, SKILL_SEDUCTION, 2 + LCSrandom(5));
   
   
   liberalize(*BondGirl, false);
   BondGirl->juice = 50;
   BondGirl->namecreature();
   
   erase();
   set_color(COLOR_WHITE,COLOR_BLACK,1);
   move(0,0);
   addstr(MyAgent->name, gamelog);
   addstr(" has returned with a lover, ", gamelog);
   addstr(BondGirl->name, gamelog);
   addstr("!", gamelog);
   gamelog.newline();
   
   move(2,0);
   set_color(COLOR_WHITE,COLOR_BLACK,0);
   addstr("What name will you use for this ");
   addstr(BondGirl->get_type_name());
   addstr(" in its presence?");
   move(3,0);
   addstr("If you do not enter anything, their real name will be used.");
   
   enter_name(4,0,BondGirl->name,CREATURE_NAMELEN,BondGirl->propername);
   
   pool.push_back(BondGirl);
   
   sleeperize_prompt(*BondGirl,*MyAgent,8);
   
   check_for_sexual_crimes(*MyAgent, *BondGirl, 'L'); //See if you're a criminal for having a relationship !
   
   BondGirl->hireid = MyAgent->id;
    BondGirl->flag|=CREATUREFLAG_LOVESLAVE;
    
   CheckMovieInspiration(check_date_for_movie_probability(*MyAgent, *BondGirl, 1), get_dating_movie_genre(4, 1, false, true, MyAgent, BondGirl), get_movie_view_for_creature(*MyAgent), get_movie_view_for_creature(*BondGirl), check_date_movie_alignment(*MyAgent, *BondGirl), INSPIRATION_DATING, -1, 1);
}


/* Terra Vitae mod - daily - handles child conception*/
//Returns the id of the child (-1 if no child is conceived).
int check_child_conception(Creature *Bearer)
{
   int p = 0, p2 = 0, d = 0, d2 = 0;
   
   if(check_fertility(Bearer) == 0)
      return -1;
   
   //Find out if I'm in the active pool or not
   for (p = 0; p < pool.size(); p++)
   {
      if (pool[p]->id == Bearer->id) //Yes!
      {
         /*
          Priority:
          1. anybody I am dating
          2. my contact, if I am a loveslave
          3. my loveslaves, in order of acquisition
          */
         
         //Priority 1: people I am dating
         for (d = 0; d < date.size(); d++)
         {
            if (p == getpoolcreature(date[d]->mac_id))
            {
               for (d2 = 0; d2 < date[d]->date.size(); d2++)
               {
                  if (check_fertility(date[d]->date[d2]))
                     return conceive_child(Bearer, date[d]->date[d2]);
               }
               
               break;
            }
         }
         
         //Priority 2: my contact if I am a loveslave
         if (Bearer->flag & CREATUREFLAG_LOVESLAVE)
         {
            for (p2 = 0; p2 < pool.size(); p2++)
            {
               if (pool[p2]->id == Bearer->hireid)
               {
                  if (check_fertility(pool[p2]))
                     return conceive_child(Bearer, pool[p2]);
               }
            }
         }
         
         //Priority 3: my own loveslaves
         for (p2 = 0; p2 < pool.size(); p2++)
         {
            if (pool[p2]->hireid == Bearer->id)
            {
               if (pool[p2]->flag & CREATUREFLAG_LOVESLAVE)
               {
                  if (check_fertility(pool[p2]))
                     return conceive_child(Bearer, pool[p2]);
               }
            }
         }
         
         //If we get here, we haven't conceived
         return -1;
      }
   }
   
   //If we have gotten here, then I am not in the pool, and am dating
   for (d = 0; d < date.size(); d++)
   {
      for (d2 = 0; d2 < date[d]->date.size(); d2++)
      {
         if (date[d]->date[d2]->id == Bearer->id)
         {
            p = getpoolcreature(date[d]->mac_id);
            if (check_fertility(pool[p]))
               return conceive_child(Bearer, pool[p]);
         }
      }
   }
   
   //If we get here, we haven't conceived
   return -1;
}


/* Terra Vitae mod - daily - determines if an individual is fertile enough to conceive*/
//Returns 0 if fertility check fails, 1 if succeeds
int check_fertility(Creature *Me)
{
    int fertilitythreshold = 0;
    
   //Question 1: am I alive?
   if (Me->alive == false)
      return 0;
    
    //Preparation for question 2: determine the fertility threshold based on LAW_SEXUALFREEDOM. The more conservative, the less contraception, and the higher rates of pregnancy
    switch (law[LAW_SEXUALFREEDOM])
    {
        case ALIGN_ARCHCONSERVATIVE: fertilitythreshold = 200; break;
        case ALIGN_CONSERVATIVE: fertilitythreshold = 250; break;
        case ALIGN_MODERATE: fertilitythreshold = 300; break;
        case ALIGN_LIBERAL: fertilitythreshold = 400; break;
        case ALIGN_ELITELIBERAL: fertilitythreshold = 600; break;
        default:
            addstr("check_fertility: sexual freedom law ");
            addstr(law[LAW_SEXUALFREEDOM]);
            addstr(" bad!");
            getch();
            return 0;
    }
   
   //Question 2: am I physically fertile tonight?
   if (LCSrandom(fertilitythreshold) >= Me->get_attribute(ATTRIBUTE_HEALTH, true)) //Lower fertility because two people
      return 0;
   
   //Question 3: am I in jail or something similar (sleepers and daters exempted)?
   if (Me->location < 0) //In hiding
      return 0;
   if ((!(Me->flag & CREATUREFLAG_SLEEPER)) && (Me->align == ALIGN_LIBERAL))
   {
      if (location[Me->location]->type == SITE_GOVERNMENT_POLICESTATION)
         return 0;
      if (location[Me->location]->type == SITE_GOVERNMENT_COURTHOUSE)
         return 0;
      if (location[Me->location]->type == SITE_GOVERNMENT_PRISON)
         return 0;
      if (location[Me->location]->type == SITE_HOSPITAL_CLINIC)
         return 0;
      if (location[Me->location]->type == SITE_HOSPITAL_UNIVERSITY)
         return 0;
   }
   
   //Still not disqualified? Then I'm fertile!
   return 1;
}


/* Terra Vitae mod - daily - conceives a child*/
//Returns the id number of the child
int conceive_child(Creature *Bearer, Creature *Sire)
{
   int c = 0, i = 0, currentattribute = 0;
   
   //Step 1 - one final fertility check. Fail if the bearer is already pregnant!
   for (c = 0; c < children.size(); c++)
   {
      if (children[c]->bearer == Bearer->id)
      {
         if (children[c]->gestation > 0)
            return -1;
      }
   }
   
   //Conception time!
   Child *Fetus = new Child;
   
   Fetus->sire = Sire->id;
   Fetus->bearer = Bearer->id;
   Fetus->gestation = 250 + LCSrandom(50); //Between eight and ten months
   Fetus->birthday_day = -1;
   Fetus->birthday_month = -1;
   Fetus->age = -1;
   
   for (i = 0; i < ATTNUM; i++)
   {
      currentattribute = Bearer->get_attribute(i, false);
      currentattribute += Sire->get_attribute(i, false);
      currentattribute -= 2; //For random factor
      //Produce a semi-Gaussian distribution of probability,
      currentattribute += LCSrandom(2);
      currentattribute += LCSrandom(2);
      currentattribute += LCSrandom(2);
      currentattribute += LCSrandom(2);
      currentattribute += LCSrandom(2);
      //Force into a range of 1-10
      if (currentattribute > 20)
         currentattribute = 20;
      if (currentattribute < 2)
         currentattribute = 2;
      
      Fetus->naturalattributes[i] = currentattribute / 2;
   }
   
   children.push_back(Fetus);
   return children.size() - 1;
}


/* Terra Vitae mod - daily - handles child gestation, bearing, and maturation */
void age_children()
{
   int c = 0, p = 0, p2 = 0, issire = 0, childlost = 0, i = 0;
   char FatherName[CREATURE_NAMELEN], MotherName[CREATURE_NAMELEN];
   
   
   for (c = children.size() - 1; c >= 0; c--)
   {
      //Housekeeping: clear the names of the parents for each next child
      for (i = 0; i < CREATURE_NAMELEN; i++)
      {
         FatherName[i] = 0;
         MotherName[i] = 0;
      }
      
      
      if (children[c]->gestation > 0) //Child is unborn
      {
         children[c]->gestation--;
         
        
         if (children[c]->gestation == 210)  //Announce pregnancy 180 days before birth
         {
            for (p = 0; p < pool.size(); p++)
            {
               if (children[c]->bearer == pool[p]->id)
               {
                  erase();
                  set_color(COLOR_WHITE,COLOR_BLACK,1);
                  move(10,1);
                  addstr(pool[p]->name, gamelog);
                  addstr(" is pregnant!", gamelog);
                  gamelog.newline();
                  getch();
                  
                  
                  for (int s = 0; s < pool.size(); s++)
                  {
                     if (children[c]->sire == pool[s]->id)
                     {
                        int localgenre = -1;
                         
                         addstr(pool[s]->name, gamelog);
                         addstr(" is the sire.", gamelog);
                         gamelog.newline();
                         getch();
                         
                         localgenre = get_dating_movie_genre(1, 4, true, false, pool[p], pool[s]);
                                                
                        CheckMovieInspiration(check_date_for_movie_probability(*pool[p], *pool[s], 1), localgenre, get_movie_view_for_creature(*pool[p]), get_movie_view_for_creature(*pool[s]), ALIGN_ELITELIBERAL, INSPIRATION_CONCEPTION, c, true);
                         break;
                     }
                  }
                  
                  break;
               }
            }
         }
         else if (children[c]->gestation == 0) //Birth!
         {
            //Step 1: are parents in LCS? Look for bearer (mother) first...
            childlost = 1;
            for (p = 0; p < pool.size(); p++)
            {
               if (children[c]->bearer == pool[p]->id) //Mother found
               {
                  childlost = 0;
                  
                  //Is the mother alive?
                  if (pool[p]->alive == false) //Mother is dead, so is fetus
                  {
                     childlost = 1;
                     break;
                  }
                  
                  //Is the mother available to raise the child?
                  if (pool[p]->flag & CREATUREFLAG_SLEEPER);
                  else if (pool[p]->dating || pool[p]->hiding);
                   else if (pool[p]->location < 0) //Otherwise missing
                       childlost = -1; //Child won't be born yet
                  else if (location[pool[p]->location]->type == SITE_GOVERNMENT_PRISON)
                     childlost = 2; //Mother is in prison (temporary lockups awaiting trial don't count)
                  
                  break;
               }
            }
            
            //If the child is born but the mother cannot raise it because s/he's in jail, then check for the father
            if (childlost == 2)
            {
               for (p = 0; p < pool.size(); p++)
               {
                  if (children[c]->sire == pool[p]->id) //Father found
                  {
                     childlost = 0;
                     
                     //Is the father alive?
                     if (pool[p]->alive == false) //Father is dead
                     {
                        childlost = 1;
                        break;
                     }
                     
                     //Is the father available to raise the child?
                     if (pool[p]->flag & CREATUREFLAG_SLEEPER);
                     else if (pool[p]->dating || pool[p]->hiding || (pool[p]->location < 0));
                     else if (location[pool[p]->location]->type == SITE_GOVERNMENT_PRISON)
                        childlost = 1; //Father is also in prison (temporary lockups awaiting trial don't count)
                  }
               }
            }
            
             //Children not yet to be born get a pass for now
             if (childlost < 0)
             {
                 children[c]->gestation += 1 + LCSrandom(10);
                 continue;
             }
             
            //Remove the dead or lost kid, and reset
            if (childlost)
            {
               delete_and_remove(children, c);
               childlost = 0;
               continue;
            }
            
            
            //No? Then child is born!
            strcpy(MotherName, "");
            strcpy(FatherName, "");
            for (p = 0; p < pool.size(); p++)
            {
               if (pool[p]->id == children[c]->sire)
                  strcpy(FatherName, pool[p]->name);
               else if (pool[p]->id == children[c]->bearer)
                  strcpy(MotherName, pool[p]->name);
            }
            erase();
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            move(10,1);
            addstr(MotherName, gamelog);
            addstr(" bore a child", gamelog);
            if (strcmp(FatherName, "") != 0)
            {
               addstr(" to ", gamelog);
               addstr(FatherName, gamelog);
            }
            addstr(" today!", gamelog);
            gamelog.newline();
            getch();
            
            //More housekeeping: set child's birth date, etc.
            children[c]->birthday_day = day;
            children[c]->birthday_month = month;
            children[c]->age = 0;
         }
      }
      else //Child has already been born
      {
         //Check to see if the child is lost
         childlost = 1;
         for (p = 0; p < pool.size(); p++)
         {
            if ((pool[p]->id == children[c]->sire) || (pool[p]->id == children[c]->bearer))
            {
               //At least one parent must be available to raise the child
               if (pool[p]->alive == false)
                  continue;
               else if (pool[p]->flag & CREATUREFLAG_SLEEPER) //Parent on vacation or similar
               {
                  childlost = 0;
                  break;
               }
                else if (pool[p]->location < 0) //Parent on vacation or similar
                {
                    childlost = 0;
                    break;
                }
               else if (location[pool[p]->location]->type == SITE_GOVERNMENT_PRISON)
                  continue;
               
               childlost = 0;
               break;
            }
         }
         
         //Remove the dead or lost kid, and reset
         if (childlost)
         {
            delete_and_remove(children, c);
            childlost = 0;
            continue;
         }
         
         //If we get here, child is still alive and has parents
         if ((children[c]->birthday_month == month) && (children[c]->birthday_day == day))
         {
            //Happy birthday!
            children[c]->age++;
            
            erase();
            set_color(COLOR_WHITE,COLOR_BLACK,1);
            move(10,1);
            
            //Get names
            strcpy(MotherName, "");
            strcpy(FatherName, "");
            for (p = 0; p < pool.size(); p++)
            {
               if (pool[p]->id == children[c]->sire)
                  strcpy(FatherName, pool[p]->name);
               else if (pool[p]->id == children[c]->bearer)
                  strcpy(MotherName, pool[p]->name);
            }
            
            addstr("A child of ", gamelog);
            if (MotherName[0] == 0)
               addstr(FatherName, gamelog);
            else if (FatherName[0] == 0)
               addstr(MotherName, gamelog);
            else
            {
               addstr(MotherName, gamelog);
               addstr(" and ", gamelog);
               addstr(FatherName, gamelog);
            }
            addstr(" turned ", gamelog);
            addstr(children[c]->age, gamelog);
            addstr(" today!", gamelog);
            gamelog.newline();
            getch();
            
            
            if (children[c]->age >= 13)
            {
               //The really big moment!
               for (p = 0; p < pool.size(); p++)
               {
                  if ((pool[p]->id == children[c]->bearer) || (pool[p]->id == children[c]->sire))
                  {
                     Creature *Adolescent = new Creature;
                     makecreature(*Adolescent, CREATURE_TEENAGER);
                     if (pool[p]->flag & CREATUREFLAG_SLEEPER)
                        Adolescent->flag |= CREATUREFLAG_SLEEPER;
                     Adolescent->flag |= CREATUREFLAG_BRAINWASHED;
                     Adolescent->hireid = pool[p]->id;
                     Adolescent->birthday_day = children[c]->birthday_day;
                     Adolescent->birthday_month = children[c]->birthday_month;
                     Adolescent->age = 13;
                     for (i = 0; i < ATTNUM; i++)
                        Adolescent->set_attribute(i, children[c]->naturalattributes[i]);
                     Adolescent->namecreature();
                     Adolescent->align = ALIGN_LIBERAL;
                     pool.push_back(Adolescent);
                     
                     //No longer a child anymore!
                     delete_and_remove(children, c);
                     
                     move(13,1);
                     addstr(Adolescent->name, gamelog);
                     addstr(" has joined the Liberal Crime Squad!", gamelog);
                     gamelog.newline();
                     getch();
                     break;
                  }
               }
            }
         }
      }
   }
}
