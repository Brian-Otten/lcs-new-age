#include <externs.h>

/* Age macros for characters */
#define AGE_DOGYEARS    2+LCSrandom(5)   /* for the animals */
#define AGE_CHILD       7+LCSrandom(4)   /* child laborer */
#define AGE_TEENAGER    14+LCSrandom(4)  /* HS dropout, teenager, some fast food workers */
#define AGE_YOUNGADULT  18+LCSrandom(18) /* young lads and ladies */
#define AGE_MATURE      20+LCSrandom(40) /* most folks */
#define AGE_GRADUATE    26+LCSrandom(34) /* most folks, with 6-8 years college */
#define AGE_MIDDLEAGED  35+LCSrandom(25) /* for the more experienced types */
#define AGE_SENIOR      65+LCSrandom(30) /* ah, social security */

/* Gender macros */
#define GIVE_GENDER_MALE                                       \
   if(law[LAW_WOMEN]==-2 ||                              \
   (law[LAW_WOMEN]==-1 && LCSrandom(25)) ||           \
   (law[LAW_WOMEN]==0 && LCSrandom(10)) ||            \
   (law[LAW_WOMEN]==1 && LCSrandom(4))) {             \
   cr.gender_conservative=cr.gender_liberal=GENDER_MALE; \
         }

#define GIVE_GENDER_FEMALE                                     \
   if(law[LAW_WOMEN]==-2 ||                              \
   (law[LAW_WOMEN]==-1 && LCSrandom(25)) ||           \
   (law[LAW_WOMEN]==0 && LCSrandom(10)) ||            \
   (law[LAW_WOMEN]==1 && LCSrandom(4))) {             \
   cr.gender_conservative=cr.gender_liberal=GENDER_FEMALE; \
   }

/* rolls up a creature's stats and equipment */
void makecreature(Creature &cr,short type)
{
   cr.drop_weapons_and_clips(NULL); // Get rid of any old equipment from old encounters.
   cr.strip(NULL);                  //
    
   cr.creatureinit();
   cr.exists=1;
   cr.squadid=-1;
   cr.type=type;
   cr.infiltration=0;
   cr.location=cursite;
   cr.worklocation=cursite;
   verifyworklocation(cr);

   const CreatureType* crtype=getcreaturetype(type);
   crtype->make_creature(cr);
   int attnum=crtype->attribute_points_.roll();
   int attcap[ATTNUM];
   for(int i=0;i<ATTNUM;i++)
   {
      cr.set_attribute(i,crtype->attributes_[i].min);
      attcap[i]=crtype->attributes_[i].max;
   }
    
   switch(type)
   {
      case CREATURE_BOUNCER:
         if(mode==GAMEMODE_SITE && location[cursite]->highsecurity)
         {
            strcpy(cr.name,"Enforcer");
            cr.set_skill(SKILL_CLUB,LCSrandom(3)+3);
         }
         if(law[LAW_GUNCONTROL]==-2)
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SMG_MP5")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_SMG")],4);
            cr.reload(false);
         }
         else if(law[LAW_GUNCONTROL]==-1)
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_REVOLVER_44")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_44")],4);
            cr.reload(false);
         }
         else if(law[LAW_GUNCONTROL]==0)
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_REVOLVER_38")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_38")],4);
            cr.reload(false);
         }
         else
            cr.give_weapon(*weapontype[getweapontype("WEAPON_NIGHTSTICK")],NULL);
         if(disguisesite(sitetype))
         {
            cr.align=ALIGN_CONSERVATIVE;
            cr.infiltration=0.1f*LCSrandom(4);
         }
         else cr.align=ALIGN_MODERATE;
         break;
      case CREATURE_SECURITYGUARD:
         if(law[LAW_GUNCONTROL]==-2)
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SMG_MP5")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_SMG")],4);
            cr.reload(false);
         }
         else if(law[LAW_GUNCONTROL]!=2)
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_REVOLVER_38")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_38")],4);
            cr.reload(false);
         }
         else
            cr.give_weapon(*weapontype[getweapontype("WEAPON_NIGHTSTICK")],NULL);
         cr.reload(false);
         break;
      case CREATURE_SCIENTIST_LABTECH:
         crtype->give_weapon_civilian(cr);
         if(!cr.is_armed()&&!LCSrandom(2))
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SYRINGE")],NULL);
         break;
      case CREATURE_JUDGE_CONSERVATIVE:
         if(law[LAW_GUNCONTROL]==-2&&!LCSrandom(3))
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_REVOLVER_44")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_44")],4);
            cr.reload(false);
         }
         else if(!LCSrandom(2))
            cr.give_weapon(*weapontype[getweapontype("WEAPON_GAVEL")],NULL);
         cr.reload(false);
         break;
      case CREATURE_SCIENTIST_EMINENT:
         crtype->give_weapon_civilian(cr);
         if(!cr.is_armed()&&!LCSrandom(2))
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SYRINGE")],NULL);
         break;
      case CREATURE_CORPORATE_CEO:
         generate_name(cr.propername,GENDER_WHITEMALEPATRIARCH);
         strcpy(cr.name,"CEO ");
         strcat(cr.name,cr.propername);
         cr.dontname=true;
         break;
      case CREATURE_WORKER_FACTORY_NONUNION:
         crtype->give_weapon_civilian(cr);
         if(!cr.is_armed())
            cr.give_weapon(*weapontype[getweapontype("WEAPON_CHAIN")],NULL);
         if(cr.align==ALIGN_LIBERAL) cr.align=LCSrandom(2)-1;
         break;
      case CREATURE_WORKER_SWEATSHOP:
         cr.flag|=CREATUREFLAG_ILLEGALALIEN;
         break;
      case CREATURE_LAWYER:
         if(law[LAW_GUNCONTROL]==-2 && !LCSrandom(3))
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_REVOLVER_38")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_38")],1);
            cr.reload(false);
         }
         break;
      case CREATURE_DOCTOR:
         if(law[LAW_GUNCONTROL]==-2 && !LCSrandom(3))
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_REVOLVER_38")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_38")],1);
            cr.reload(false);
         }
         break;
      case CREATURE_PSYCHOLOGIST:
         if(law[LAW_GUNCONTROL]==-2 && !LCSrandom(3))
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_REVOLVER_38")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_38")],1);
            cr.reload(false);
         }
         if(cr.gender_liberal==GENDER_MALE||LCSrandom(2))
            cr.give_armor(*armortype[getarmortype("ARMOR_CHEAPSUIT")],NULL);
         else
            cr.give_armor(*armortype[getarmortype("ARMOR_CHEAPDRESS")],NULL);
         break;
      case CREATURE_NURSE:
         if(law[LAW_GUNCONTROL]==-2 && !LCSrandom(3))
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_REVOLVER_38")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_38")],1);
            cr.reload(false);
         }
         break;
      case CREATURE_WORKER_FACTORY_UNION:
         crtype->give_weapon_civilian(cr);
         if(!cr.is_armed())
            cr.give_weapon(*weapontype[getweapontype("WEAPON_CHAIN")],NULL);
         break;
      case CREATURE_TANK:
         cr.animalgloss=ANIMALGLOSS_TANK;
         cr.specialattack=ATTACK_CANNON;
         break;
      case CREATURE_MERC:
         cr.give_weapon(*weapontype[getweapontype(law[LAW_GUNCONTROL]<1?"WEAPON_AUTORIFLE_M16":"WEAPON_SEMIRIFLE_AR15")],NULL);
         cr.take_clips(*cliptype[getcliptype("CLIP_ASSAULT")],7);
         cr.reload(false);
         break;
      case CREATURE_HICK:
         switch(LCSrandom(7))
      {
         case 0:strcpy(cr.name,"Country Boy");break;
         case 1:strcpy(cr.name,"Good ol' Boy");break;
         case 2:strcpy(cr.name,"Hick");break;
         case 3:strcpy(cr.name,"Hillbilly");break;
         case 4:strcpy(cr.name,"Redneck");break;
         case 5:strcpy(cr.name,"Rube");break;
         case 6:strcpy(cr.name,"Yokel");break;
      }
         if((law[LAW_GUNCONTROL]==-2&&!LCSrandom(2))||!LCSrandom(10))
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SHOTGUN_PUMP")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_BUCKSHOT")],4);
         }
         else
            cr.give_weapon(*weapontype[getweapontype(LCSrandom(2)?"WEAPON_TORCH":"WEAPON_PITCHFORK")],NULL);
         cr.reload(false);
         break;
      case CREATURE_COP:
         if(law[LAW_POLICEBEHAVIOR]==2 && cr.align==ALIGN_LIBERAL && !LCSrandom(3)) // Peace Officer
         {
            cr.align=ALIGN_MODERATE;
            strcpy(cr.name,"Police Negotiator");
            cr.set_skill(SKILL_PERSUASION,LCSrandom(4)+1);
            cr.set_skill(SKILL_PISTOL,LCSrandom(3)+1);
            cr.set_attribute(ATTRIBUTE_HEART,4);
         }
         else
         {
            if(law[LAW_GUNCONTROL]==-2 && !LCSrandom(3))
            {
               cr.give_weapon(*weapontype[getweapontype("WEAPON_SMG_MP5")],NULL);
               cr.take_clips(*cliptype[getcliptype("CLIP_SMG")],4);
            }
            else if(!LCSrandom(3))
            {
               cr.give_weapon(*weapontype[getweapontype("WEAPON_SEMIPISTOL_9MM")],NULL);
               cr.take_clips(*cliptype[getcliptype("CLIP_9")],4);
            }
            else if(!LCSrandom(2))
            {
               cr.give_weapon(*weapontype[getweapontype("WEAPON_SHOTGUN_PUMP")],NULL);
               cr.take_clips(*cliptype[getcliptype("CLIP_BUCKSHOT")],4);
            }
            else
               cr.give_weapon(*weapontype[getweapontype("WEAPON_NIGHTSTICK")],NULL);
            cr.reload(false);
            cr.align=ALIGN_CONSERVATIVE;
            cr.set_skill(SKILL_PISTOL,LCSrandom(4)+1);
            cr.set_skill(SKILL_SHOTGUN,LCSrandom(3)+1);
            cr.set_skill(SKILL_CLUB,LCSrandom(2)+1);
            cr.set_skill(SKILL_HANDTOHAND,LCSrandom(2)+1);
            cr.set_attribute(ATTRIBUTE_WISDOM,4);
         }
         break;
      case CREATURE_FIREFIGHTER:
         if(law[LAW_FREESPEECH]==-2)
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_FLAMETHROWER")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_GASOLINE")],4);
            cr.reload(false);
            cr.set_skill(SKILL_HEAVYWEAPONS,LCSrandom(3)+2);
            strcpy(cr.name,"Fireman");
            cr.align=ALIGN_CONSERVATIVE;
         }
         else
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_AXE")],NULL);
            cr.set_skill(SKILL_AXE,LCSrandom(3)+2);
            strcpy(cr.name,"Firefighter");
         }
         if(sitealarm) // Respond to emergencies in bunker gear
            cr.give_armor(*armortype[getarmortype("ARMOR_BUNKERGEAR")],NULL);
         break;
      case CREATURE_CCS_MOLOTOV:
         if(mode==GAMEMODE_SITE/* && sitealarm>0*/)
            nameCCSMember(cr);
         break;
      case CREATURE_CCS_SNIPER:
         if(mode==GAMEMODE_SITE/* && sitealarm>0*/)
            nameCCSMember(cr);
         break;
      case CREATURE_CCS_VIGILANTE:
         cr.give_armor(*armortype[getarmortype("ARMOR_CLOTHES")],NULL);
         switch(LCSrandom(5)+endgamestate)
         {
         case 0:
         case 1:
         case 2:
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SEMIPISTOL_9MM")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_9")],7);
            break;
         }
         case 3:
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_REVOLVER_44")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_44")],7);
            break;
         }
         case 4:
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SHOTGUN_PUMP")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_BUCKSHOT")],7);
            break;
         }
         case 5:
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SEMIRIFLE_AR15")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_ASSAULT")],7);
            cr.give_armor(*armortype[getarmortype("ARMOR_CIVILLIANARMOR")],NULL);
            break;
         }
         case 6:
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SEMIRIFLE_AR15")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_ASSAULT")],7);
            cr.give_armor(*armortype[getarmortype("ARMOR_ARMYARMOR")],NULL);
            break;
         }
         default:
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_AUTORIFLE_M16")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_ASSAULT")],7);
            cr.give_armor(*armortype[getarmortype("ARMOR_ARMYARMOR")],NULL);
            break;
         }
         }
         cr.reload(false);
         if(mode==GAMEMODE_SITE/* && sitealarm>0*/)
            nameCCSMember(cr);
         break;
      case CREATURE_CCS_ARCHCONSERVATIVE:
         if (location[cursite]->siege.siege)
            strcpy(cr.name, "CCS Team Leader");
         else if (location[cursite]->type == SITE_OUTDOOR_BUNKER)
            strcpy(cr.name, "CCS Founder");
         else
            strcpy(cr.name, "CCS Lieutenant");
         break;
      case CREATURE_PRISONGUARD:
         if(law[LAW_GUNCONTROL]==-2&&!LCSrandom(3))
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SMG_MP5")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_SMG")],4);
         }
         else if(!LCSrandom(3))
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SHOTGUN_PUMP")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_BUCKSHOT")],4);
         }
         else
            cr.give_weapon(*weapontype[getweapontype("WEAPON_NIGHTSTICK")],NULL);
         cr.reload(false);
         break;
      case CREATURE_EDUCATOR:
         if(law[LAW_GUNCONTROL]==-2 && !LCSrandom(3))
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SMG_MP5")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_SMG")],4);
         }
         else if(!LCSrandom(3))
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SEMIPISTOL_9MM")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_9")],4);
         }
         else
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SYRINGE")],NULL);
         cr.reload(false);
         break;
      case CREATURE_GENETIC:
         if(location[cursite]->type==SITE_CORPORATE_HOUSE)
         {
            strcpy(cr.name,"Pet ");
            attcap[ATTRIBUTE_CHARISMA]=10;
         }
         else
            strcpy(cr.name,"");

         switch(LCSrandom(11))
         {
         case 0:strcat(cr.name,"Genetic Monster");break;
         case 1:strcat(cr.name,"Flaming Rabbit");
            cr.specialattack=ATTACK_FLAME;break;
         case 2:strcat(cr.name,"Genetic Nightmare");break;
         case 3:strcat(cr.name,"Mad Cow");break;
         case 4:strcat(cr.name,"Giant Mosquito");
            cr.specialattack=ATTACK_SUCK;break;
         case 5:strcat(cr.name,"Six-legged Pig");break;
         case 6:strcat(cr.name,"Purple Gorilla");break;
         case 7:strcat(cr.name,"Warped Bear");break;
         case 8:strcat(cr.name,"Writhing Mass");break;
         case 9:strcat(cr.name,"Something Bad");break;
         case 10:strcat(cr.name,"Pink Elephant");break;
         }
         cr.animalgloss=ANIMALGLOSS_ANIMAL;
         if(law[LAW_ANIMALRESEARCH]!=2)cr.money=0;
         break;
      case CREATURE_GUARDDOG:
         cr.animalgloss=ANIMALGLOSS_ANIMAL;
         if(law[LAW_ANIMALRESEARCH]!=2)cr.money=0;
         break;
      case CREATURE_PRISONER:
         // Prisoners should not be "prisoners" after recruiting them,
         // they should be some brand of criminal
         if(!LCSrandom(10))
         {
            // Thief
            makecreature(cr,CREATURE_THIEF);
         }
         else switch(LCSrandom(5))
         {
         case 0:
            // Gang member
            makecreature(cr,CREATURE_GANGMEMBER);
            break;
         case 1:
            // Prostitute
            makecreature(cr,CREATURE_PROSTITUTE);
            break;
         case 2:
            // Crack head
            makecreature(cr,CREATURE_CRACKHEAD);
            break;
         case 3:
            // Teenager
            makecreature(cr,CREATURE_TEENAGER);
            break;
         case 4:
            // HS Dropout
            makecreature(cr,CREATURE_HSDROPOUT);
            break;
         }

         cr.drop_weapons_and_clips(NULL);
         crtype->give_weapon(cr);
         cr.strip(NULL);
         crtype->give_armor(cr);
         cr.money=crtype->money_.roll();
         cr.juice=crtype->juice_.roll();
         cr.gender_liberal=cr.gender_conservative=crtype->roll_gender();
         strcpy(cr.name,crtype->get_encounter_name());
         if(cr.align==ALIGN_CONSERVATIVE)
            cr.align=LCSrandom(2);
         break;
      case CREATURE_BUM:
         crtype->give_weapon_civilian(cr);
         if(!cr.is_armed()&&!LCSrandom(5))
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SHANK")],NULL);
         if(cr.align==ALIGN_CONSERVATIVE)cr.align=LCSrandom(2);
         break;
      case CREATURE_MUTANT:
         crtype->give_weapon_civilian(cr);
         if(!cr.is_armed()&&!LCSrandom(5))
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SHANK")],NULL);
         if(!LCSrandom(4))
            cr.set_skill(SKILL_POWERS,LCSrandom(4));
         break;
      case CREATURE_GANGMEMBER:
         if(!LCSrandom(20)||(law[LAW_GUNCONTROL]==-2&&!LCSrandom(5)))
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_AUTORIFLE_AK47")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_ASSAULT")],3);
         }
         else if(!LCSrandom(16)||(law[LAW_GUNCONTROL]==-2&&!LCSrandom(5)))
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SMG_MP5")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_SMG")],4);
         }
         else if(!LCSrandom(15))
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SEMIPISTOL_45")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_45")],4);
         }
         else if(!LCSrandom(10))
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SHOTGUN_PUMP")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_BUCKSHOT")],4);
         }
         else if(!LCSrandom(4))
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SEMIPISTOL_9MM")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_9")],4);
         }
         else if(!LCSrandom(2))
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_REVOLVER_38")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_38")],4);
         }
         else
            cr.give_weapon(*weapontype[getweapontype("WEAPON_COMBATKNIFE")],NULL);
         cr.reload(false);
         // We'll make the crack house a bit dicey
         if(location[cursite]->type==SITE_BUSINESS_CRACKHOUSE)cr.align=ALIGN_CONSERVATIVE;
         else if(location[cursite]->siege.siege)cr.align=ALIGN_CONSERVATIVE;
         if(!LCSrandom(2))switch(LCSrandom(3))
         {
         case 0://cr.crimes_committed[LAWFLAG_BROWNIES]++;
            cr.crimes_suspected[LAWFLAG_BROWNIES]++;break;
         case 1://cr.crimes_committed[LAWFLAG_ASSAULT]++;
            cr.crimes_suspected[LAWFLAG_ASSAULT]++;break;
         case 2://cr.crimes_committed[LAWFLAG_MURDER]++;
            cr.crimes_suspected[LAWFLAG_MURDER]++;break;
         }
         break;
      case CREATURE_CRACKHEAD:
         crtype->give_weapon_civilian(cr);
         if(!LCSrandom(5))
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SHANK")],NULL);
         if(cr.align==ALIGN_CONSERVATIVE)cr.align=LCSrandom(2);
         attcap[ATTRIBUTE_HEALTH]=1+LCSrandom(5);
         break;
      case CREATURE_FASTFOODWORKER:
         cr.age=(LCSrandom(2)?AGE_TEENAGER:AGE_YOUNGADULT);
         break;
      case CREATURE_FOOTBALLCOACH:
         if(LCSrandom(2))
         {
            cr.set_attribute(ATTRIBUTE_HEALTH,5);
            cr.set_attribute(ATTRIBUTE_AGILITY,5);
            cr.set_attribute(ATTRIBUTE_STRENGTH,5);
         }
         break;
      case CREATURE_PROSTITUTE:
         if(LCSrandom(7))cr.gender_conservative=cr.gender_liberal=GENDER_FEMALE;
         else if(!LCSrandom(3))cr.gender_liberal=GENDER_FEMALE;
         if(cr.align==ALIGN_CONSERVATIVE)cr.align=LCSrandom(2);
         if(!LCSrandom(3))cr.crimes_suspected[LAWFLAG_PROSTITUTION]++;
         break;
      case CREATURE_HIPPIE:
         if(!LCSrandom(10))
            cr.crimes_suspected[LAWFLAG_BROWNIES]++;
         if(attitude[VIEW_TERRAVITAE]>90) //Hippies can have magic if Terra Vitae is *really* popular
            cr.set_skill(SKILL_MAGIC,!LCSrandom(3));
         break;
      case CREATURE_SOCIALITE:
         cr.give_armor(*armortype[getarmortype(cr.gender_liberal==GENDER_FEMALE?"ARMOR_EXPENSIVEDRESS":"ARMOR_EXPENSIVESUIT")],NULL);
         break;
      case CREATURE_THIEF:
         switch(LCSrandom(5))
         {
            case 0:strcpy(cr.name,getcreaturetype(CREATURE_SOCIALITE)->get_encounter_name());break;
            case 1:strcpy(cr.name,getcreaturetype(CREATURE_CLERK)->get_encounter_name());break;
            case 2:strcpy(cr.name,getcreaturetype(CREATURE_OFFICEWORKER)->get_encounter_name());break;
            case 3:strcpy(cr.name,getcreaturetype(CREATURE_CRITIC_ART)->get_encounter_name());break;
            case 4:strcpy(cr.name,getcreaturetype(CREATURE_CRITIC_MUSIC)->get_encounter_name());break;
         }

         if(!LCSrandom(10))cr.crimes_suspected[(LCSrandom(2)?LAWFLAG_BREAKING:LAWFLAG_THEFT)]++;
         break;
      case CREATURE_MILITARYOFFICER:
         if(LCSrandom(4))
         {
            cr.give_weapon(*weapontype[getweapontype("WEAPON_SEMIPISTOL_9MM")],NULL);
            cr.take_clips(*cliptype[getcliptype("CLIP_9")],4);
            cr.reload(false);
         }
         break;
       case CREATURE_PRIEST:
       case CREATURE_NUN:
           //Conservative priests and nuns can use magic if religious freedom laws are arch-conservative
           if ((cr.align == ALIGN_CONSERVATIVE) && (law[LAW_RELIGION] == -2))
               cr.set_skill(SKILL_MAGIC, LCSrandom(4));
           //Moderate priests and nuns can use magic if superhuman laws are either arch-conservative or elite liberal
           else if ((cr.align == ALIGN_MODERATE) && (abs(law[LAW_SUPERHUMANS]) == 2))
               cr.set_skill(SKILL_MAGIC, LCSrandom(4));
           //Liberal priests and nuns can use magic if religious freedom laws are elite liberal
           else if ((cr.align == ALIGN_LIBERAL) && (law[LAW_RELIGION] == 2))
               cr.set_skill(SKILL_MAGIC, LCSrandom(4));
           break;
       case CREATURE_AMATEURMAGICIAN:
           //Amateur magicians can learn magic if religious freedom laws are elite liberal, irrespective of the alignment of the magician
           if(law[LAW_RELIGION] == 2)
               cr.set_skill(SKILL_MAGIC, LCSrandom(4));
           break;


        //Terra Vitae creature types
       case CREATURE_AMERINDIAN_CITIZEN:
           //skills depend on Amerindian laws.
           strcpy(cr.name,AmerindianName()+" Citizen");
           if (law[LAW_AMERINDIANS] < 0)
           {
               cr.set_skill(SKILL_STREETSENSE, 1 + LCSrandom(3));
               cr.set_skill(SKILL_SEDUCTION, !LCSrandom(4));
               cr.set_skill(SKILL_KNIFE, LCSrandom(3));
               cr.money = LCSrandom(10);
               cr.juice = -5;
               cr.give_armor(*armortype[getarmortype("ARMOR_CLOTHES")],NULL);
               if (cr.get_skill(SKILL_SEDUCTION) && (LCSrandom(3) == 0))
                   cr.crimes_suspected[LAWFLAG_PROSTITUTION]++;
           }
           else if (law[LAW_AMERINDIANS] < 2)
           {
               cr.give_armor(*armortype[getarmortype("ARMOR_WORKCLOTHES")],NULL);
               if (LCSrandom(3) == 0)
                   cr.set_attribute(ATTRIBUTE_STRENGTH, 5 + LCSrandom(6));
               else if (LCSrandom(2) == 0)
                   cr.set_skill(SKILL_TAILORING, 1 + LCSrandom(5));
               cr.money = 10 + LCSrandom(10);
           }
           else
           {
               cr.give_armor(*armortype[getarmortype("ARMOR_CHEAPSUIT")],NULL);
               cr.money = 40 + LCSrandom(40);
               cr.set_skill(SKILL_BUSINESS, 1 + LCSrandom(5));
               cr.set_skill(SKILL_SCIENCE, LCSrandom(4));
           }
           break;
       case CREATURE_AMERINDIAN_POLICE:
           strcpy(cr.name,AmerindianName()+" Police");
           if(law[LAW_GUNCONTROL]==-2 && !LCSrandom(3))
           {
               cr.give_weapon(*weapontype[getweapontype("WEAPON_SMG_MP5")],NULL);
              cr.take_clips(*cliptype[getcliptype("CLIP_SMG")],4);
              cr.reload(false);
           }
           else if(!LCSrandom(3))
           {
               cr.give_weapon(*weapontype[getweapontype("WEAPON_SEMIPISTOL_9MM")],NULL);
              cr.take_clips(*cliptype[getcliptype("CLIP_9")],4);
              cr.reload(false);
           }
           else if(!LCSrandom(2))
           {
               cr.give_weapon(*weapontype[getweapontype("WEAPON_SHOTGUN_PUMP")],NULL);
              cr.take_clips(*cliptype[getcliptype("CLIP_BUCKSHOT")],4);
              cr.reload(false);
           }
           else
           {
               cr.give_weapon(*weapontype[getweapontype("WEAPON_NIGHTSTICK")],NULL);
           }
           break;
       case CREATURE_AMERINDIAN_SHAMAN:
           strcpy(cr.name,AmerindianName()+" Shaman");
           if ((law[LAW_RELIGION] > 0) && (law[LAW_AMERINDIANS] > 0))
               cr.set_skill(SKILL_MAGIC, 1 + LCSrandom(4));
           if (law[LAW_BIODIVERSITY] > 0)
               cr.set_skill(SKILL_SCIENCE, 1 + LCSrandom(1 + law[LAW_BIODIVERSITY]));
           break;
       case CREATURE_MAFIA_DON:
       case CREATURE_MAFIA_GOON:
       case CREATURE_MAFIA_LADY:
       case CREATURE_MAFIA_HITMAN:
           if (LCSrandom(2) == 0)
               cr.align = -1;
           if (cr.is_armed() == false)
           {
               cr.give_weapon(*weapontype[getweapontype("WEAPON_BASEBALLBAT")],NULL);
               cr.reload(false);
           }
           for (int imamurderer = 0; imamurderer < (cr.juice / 100); imamurderer++)
           {
               //Let's make liberal Mob recruits a little more spicy (and dangerous to recruit)!
               while (LCSrandom(4) == 0)
                   cr.crimes_suspected[LAWFLAG_MURDER]++;
               while (LCSrandom(4) == 0)
               {
                   if (cr.type == CREATURE_MAFIA_DON)
                       cr.crimes_suspected[LAWFLAG_RACKETEERING]++;
                   else if (cr.type == CREATURE_MAFIA_LADY)
                       cr.crimes_suspected[LAWFLAG_ADULTERY]++;
                   else
                       cr.crimes_suspected[LAWFLAG_ASSAULT]++;
               }
           }
           //Disguise Mafia Hitmen
           if (cr.type == CREATURE_MAFIA_HITMAN)
           {
               if (location[cursite]->siege.siege);
               else if (location[cursite]->type == SITE_RESIDENTIAL_MAFIA);
               else
               {
                   switch(LCSrandom(5))
                   {
                       case 0:strcpy(cr.name,getcreaturetype(CREATURE_SOCIALITE)->get_encounter_name().c_str());break;
                       case 1:strcpy(cr.name,getcreaturetype(CREATURE_CLERK)->get_encounter_name().c_str());break;
                       case 2:strcpy(cr.name,getcreaturetype(CREATURE_OFFICEWORKER)->get_encounter_name().c_str());break;
                       case 3:strcpy(cr.name,getcreaturetype(CREATURE_WORKER_JANITOR)->get_encounter_name().c_str());break;
                       case 4:strcpy(cr.name,getcreaturetype(CREATURE_WORKER_SERVANT)->get_encounter_name().c_str());break;
                   }
               }
           }
           //Mafia Goon in sieges
           else if ((cr.type == CREATURE_MAFIA_GOON) && (location[cursite]->siege.siege))
              strcpy(cr.name, "Mafia Goon");
           if(location[cursite]->siege.siege)cr.align=ALIGN_CONSERVATIVE;
           break;
       case CREATURE_POWERSOLDIER:
           cr.give_armor(*armortype[getarmortype("ARMOR_BATTLESUIT")],NULL);
           cr.set_skill(SKILL_BATTLESUIT, 2 + LCSrandom(4));
           break;
       case CREATURE_AGENCYASSASSIN:
           if (location[cursite]->type == SITE_GOVERNMENT_INTELLIGENCEHQ) break;
           switch(LCSrandom(5))
       {
           case 0:strcpy(cr.name,getcreaturetype(CREATURE_SOCIALITE)->get_encounter_name().c_str());break;
           case 1:strcpy(cr.name,getcreaturetype(CREATURE_CLERK)->get_encounter_name().c_str());break;
           case 2:strcpy(cr.name,getcreaturetype(CREATURE_OFFICEWORKER)->get_encounter_name().c_str());break;
           case 3:strcpy(cr.name,getcreaturetype(CREATURE_WORKER_JANITOR)->get_encounter_name().c_str());break;
           case 4:strcpy(cr.name,getcreaturetype(CREATURE_WORKER_SERVANT)->get_encounter_name().c_str());break;
       }
           if(location[cursite]->siege.siege)cr.align=ALIGN_CONSERVATIVE;
         break;
       case CREATURE_TERRAVITAE_AGENT:
           int superchance;
           superchance = law[LAW_BIODIVERSITY] == 2;
           superchance += law[LAW_RELIGION] == 2;
           superchance += law[LAW_AMERINDIANS] == 2;
           superchance += law[LAW_SUPERHUMANS] == 2;
           if (superchance > LCSrandom(20))
           {
               makecreature(cr, CREATURE_SUPERHERO);
               cr.align = 1; //forced to liberal
           }
           for (int imatraitor = 0; imatraitor < (cr.juice / 100); imatraitor++)
           {
               while (LCSrandom(10) < (2 + law[LAW_BIODIVERSITY]))
                   cr.crimes_suspected[LAWFLAG_TREASON]++;
           }
         if(location[cursite]->type==SITE_BUSINESS_TERRAVITAE)cr.align=ALIGN_CONSERVATIVE;
         else if(location[cursite]->type==SITE_RESIDENTIAL_TERRAVITAE)cr.align=ALIGN_CONSERVATIVE;
         else if(location[cursite]->siege.siege)cr.align=ALIGN_CONSERVATIVE;
           else if (cr.align == 1)
               cr.align = 0; //Make moderate so harder to recruit.
         break;
       case CREATURE_TERRAVITAE_LEADER:
           cr.juice = 100 + terra_vitae_juice;
           if (cr.is_armed() == false)
               cr.set_skill(SKILL_MAGIC, 4 + LCSrandom(5));
           for (int imatraitor = 0; imatraitor < (cr.juice / 100); imatraitor++)
           {
               while (LCSrandom(8) < (2 + law[LAW_BIODIVERSITY]))
                   cr.crimes_suspected[LAWFLAG_TREASON]++;
              cr.crimes_suspected[LAWFLAG_SEXUALTREASON]++;
           }
         if(location[cursite]->type==SITE_BUSINESS_TERRAVITAE)cr.align=ALIGN_CONSERVATIVE;
         else if(location[cursite]->type==SITE_RESIDENTIAL_TERRAVITAE)cr.align=ALIGN_CONSERVATIVE;
         else if(location[cursite]->siege.siege)cr.align=ALIGN_CONSERVATIVE;
           break;
       case CREATURE_TERRAVITAE_STUDENT:
           cr.juice = LCSrandom(terra_vitae_juice / 4);
           for (int imatraitor = 0; imatraitor < (cr.juice / 100); imatraitor++)
           {
               while (LCSrandom(12) < (2 + law[LAW_BIODIVERSITY]))
                   cr.crimes_suspected[LAWFLAG_TREASON]++;
           }
         if(location[cursite]->type==SITE_BUSINESS_TERRAVITAE)cr.align=ALIGN_CONSERVATIVE;
         else if(location[cursite]->type==SITE_RESIDENTIAL_TERRAVITAE)cr.align=ALIGN_CONSERVATIVE;
         else if(location[cursite]->siege.siege)cr.align=ALIGN_CONSERVATIVE;
           break;
      case CREATURE_TERRAVITAE_SPOUSE:
         cr.juice = LCSrandom(terra_vitae_juice / 4);
         for (int imatraitor = 0; imatraitor < (cr.juice / 100); imatraitor++)
         {
            while (LCSrandom(4) == 0)
               cr.crimes_suspected[LAWFLAG_SEXUALTREASON]++;
         }
         if(location[cursite]->type==SITE_BUSINESS_TERRAVITAE)cr.align=ALIGN_CONSERVATIVE;
         else if(location[cursite]->type==SITE_RESIDENTIAL_TERRAVITAE)cr.align=ALIGN_CONSERVATIVE;
         else if(location[cursite]->siege.siege)cr.align=ALIGN_CONSERVATIVE;
         break;
      case CREATURE_SUPERHERO:
         if (location[cursite]->type == SITE_LABORATORY_SUPERHERO)
            ;
         if (postalarmtimer >= 80) //superhero reinforcements against LCS
            cr.align = -1;
         else if (location[cursite]->siege.siege)
            cr.align = -1; //Superhero raid!
         else if (LCSrandom(5) < necstate)
            cr.align = 1; //heroic superheroes fighting the NEC
         else if (abs(law[LAW_SUPERHUMANS]) < 2)
            cr.align = 0; //moderate superheroes fighting the NEC
         else if (law[LAW_SUPERHUMANS] == -2)
            cr.align = -1; //state-sponsored supers
         else
            cr.align = 1; //licenced Liberal crime fighters!
         make_super(&cr, 1, 5, 1, 3, 2, 1, -1);
         break;
       case CREATURE_SUPERCRIMINAL:
           if (LCSrandom(5) < necstate)
               cr.align = -1; //evil supercriminals of the NEC
           else if (location[cursite]->siege.siege)
               cr.align = -1; //Supercriminal raid!
           else if (attitude[VIEW_SUPERHUMANS] <= (20 * law[LAW_SUPERHUMANS]))
               cr.align = -1; //Evil vigilante supercriminals
           else if (attitude[VIEW_SUPERHUMANS] >= (100 + (20 * law[LAW_SUPERHUMANS])))
               cr.align = 1; //Heroic vigilante supercriminals
           else
               cr.align = -1; //More NEC
           make_super(&cr, 1, 3, 3, 2, 2, 1, -1);
           for (int imatraitor = 0; imatraitor < (cr.juice / 100); imatraitor++)
           {
               while (LCSrandom(4) == 0)
                   cr.crimes_suspected[LAWFLAG_TREASON]++;
           }
           break;
       case CREATURE_SUPERMINION:
         if (cr.worklocation == 0) //No supervillain in city
         {
            cr.worklocation = MAX(0, find_site_index_in_same_city(SITE_RESIDENTIAL_MAFIA, location[cursite]->city));
            make_super_minion(&cr, -1);
         }
         else
            make_super_minion(&cr, uniqueCreatures.Get_Supervillain_Index(cursite, true));
         break;
       case CREATURE_SUPERVILLAIN: //Supervillains determine their super type and global theme from UniqueCreatures::Create_Supervillain(), which calls make_super() after makecreature()
         break;
      case CREATURE_DEATHSQUAD:
         if ((postalarmtimer>80) || location[cursite]->siege.siege)
            cr.give_armor(*armortype[getarmortype("ARMOR_DEATHSQUADBODYARMOR")],NULL);
         else
            cr.give_armor(*armortype[getarmortype("ARMOR_DEATHSQUADUNIFORM")],NULL);
         break;
      case CREATURE_GRADUATESTUDENT:
         switch (LCSrandom(9))
      {
         case 0: cr.set_skill(SKILL_ART, 3 + LCSrandom(4)); break;
         case 1: cr.set_skill(SKILL_MUSIC, 3 + LCSrandom(4)); break;
         case 2: cr.set_skill(SKILL_LAW, 3 + LCSrandom(4)); break;
         case 3: cr.set_skill(SKILL_RELIGION, 3 + LCSrandom(4)); break;
         case 4: cr.set_skill(SKILL_SCIENCE, 3 + LCSrandom(4)); break;
         case 5: cr.set_skill(SKILL_TEACHING, 3 + LCSrandom(4)); break;
         case 6: cr.set_skill(SKILL_FIRSTAID, 3 + LCSrandom(4)); break;
         case 7: cr.set_skill(SKILL_COMPUTERS, 3 + LCSrandom(4)); break;
         case 8: cr.set_skill(SKILL_PSYCHOLOGY, 3 + LCSrandom(4)); break;
      }
         break;
      case CREATURE_MURDERER:
         cr.crimes_suspected[LAWFLAG_MURDER]++;
         break;
      case CREATURE_JUDGE_LIBERAL:
      case CREATURE_POLITICIAN:
      case CREATURE_CORPORATE_MANAGER:
      case CREATURE_WORKER_SERVANT:
      case CREATURE_WORKER_JANITOR:
      case CREATURE_WORKER_SECRETARY:
      case CREATURE_LANDLORD:
      case CREATURE_BANK_TELLER:
      case CREATURE_BANK_MANAGER:
      case CREATURE_TEENAGER:
      case CREATURE_SOLDIER:
      case CREATURE_VETERAN:
      case CREATURE_HARDENED_VETERAN:
      case CREATURE_SWAT:
      case CREATURE_GANGUNIT:
      case CREATURE_AGENT:
      case CREATURE_SECRET_SERVICE:
      case CREATURE_RADIOPERSONALITY:
      case CREATURE_NEWSANCHOR:
      case CREATURE_JUROR:
      case CREATURE_WORKER_FACTORY_CHILD:
      case CREATURE_SEWERWORKER:
      case CREATURE_COLLEGESTUDENT:
      case CREATURE_MUSICIAN:
      case CREATURE_MATHEMATICIAN:
      case CREATURE_TEACHER:
      case CREATURE_HSDROPOUT:
      case CREATURE_ENGINEER:
      case CREATURE_TELEMARKETER:
      case CREATURE_CARSALESMAN:
      case CREATURE_OFFICEWORKER:
      case CREATURE_MAILMAN:
      case CREATURE_GARBAGEMAN:
      case CREATURE_PLUMBER:
      case CREATURE_CHEF:
      case CREATURE_CONSTRUCTIONWORKER:
      case CREATURE_AUTHOR:
      case CREATURE_JOURNALIST:
      case CREATURE_CRITIC_ART:
      case CREATURE_CRITIC_MUSIC:
      case CREATURE_BIKER:
      case CREATURE_TRUCKER:
      case CREATURE_TAXIDRIVER:
      case CREATURE_PROGRAMMER:
      case CREATURE_RETIREE:
      case CREATURE_PAINTER:
      case CREATURE_SCULPTOR:
      case CREATURE_DANCER:
      case CREATURE_PHOTOGRAPHER:
      case CREATURE_CAMERAMAN:
      case CREATURE_HAIRSTYLIST:
      case CREATURE_FASHIONDESIGNER:
      case CREATURE_CLERK:
      case CREATURE_ACTOR:
      case CREATURE_YOGAINSTRUCTOR:
      case CREATURE_MARTIALARTIST:
      case CREATURE_ATHLETE:
      case CREATURE_LOCKSMITH:
      case CREATURE_MILITARYPOLICE:
      case CREATURE_SEAL:
      case CREATURE_BESTMAN:
      case CREATURE_BRIDE:
      case CREATURE_GROOM:
      case CREATURE_MAIDOFHONOR:
       case CREATURE_DIRECTOR:
       case CREATURE_CHEERLEADER:
      case CREATURE_SCION_TV:
      case CREATURE_SCION_LCS:
         break;
   }
    
   vector<int> possible;
   for(int a=0;a<ATTNUM;a++)
   {
      attnum-=min(4,cr.get_attribute(a,false));
      possible.push_back(a);
   }
    
   while(attnum>0&&len(possible))
   {
      int i=LCSrandom(len(possible));
      int a=possible[i];
      if(a==ATTRIBUTE_WISDOM&&cr.align==ALIGN_LIBERAL&&LCSrandom(4)) a=ATTRIBUTE_HEART;
      if(a==ATTRIBUTE_HEART&&cr.align==ALIGN_CONSERVATIVE&&LCSrandom(4)) a=ATTRIBUTE_WISDOM;
      if(cr.get_attribute(a,false)<attcap[a])
      {
         cr.adjust_attribute(a,+1);
         attnum--;
      }
      else possible.erase(possible.begin()+i);
   }
    
   if(cr.align==ALIGN_LIBERAL) cr.infiltration=0.15f+(LCSrandom(10)-5)*0.01f;
   else if(cr.align==ALIGN_MODERATE) cr.infiltration=0.25f+(LCSrandom(10)-5)*0.01f;
   else cr.infiltration+=0.35f*(1-cr.infiltration)+(LCSrandom(10)-5)*0.01f;
   if(cr.infiltration<0) cr.infiltration=0;
   if(cr.infiltration>1) cr.infiltration=1;
   int randomskills=LCSrandom(4)+4;
   if(cr.age>20) randomskills+=static_cast<int>(randomskills*((cr.age-20.0)/20.0));
   else randomskills-=(20-cr.age)/2;
   possible.clear();
   for(int s=0;s<SKILLNUM;s++)possible.push_back(s);
   //RANDOM STARTING SKILLS
   while(randomskills>0&&len(possible))
   {
      int i=LCSrandom(len(possible));
      int randomskill=possible[i];

      //Terra Vitae: the following skills are NEVER allowed for anybody (except classes that use them)!
      if(randomskill==SKILL_MAGIC) continue;
      else if(randomskill==SKILL_POWERS) continue;
      else if(randomskill==SKILL_BATTLESUIT) continue;

      // 95% chance of not allowing some skills for anybody...
      if(LCSrandom(20))
      {
         if(randomskill==SKILL_HEAVYWEAPONS) continue;
         if(randomskill==SKILL_SMG) continue;
         if(randomskill==SKILL_SWORD) continue;
         if(randomskill==SKILL_AXE) continue;
         if(randomskill==SKILL_CLUB) continue;
         if(randomskill==SKILL_PSYCHOLOGY) continue;
      }
      // 90% chance of not allowing some skills, other than
      //   for conservatives
      if(LCSrandom(10)&&cr.align!=ALIGN_CONSERVATIVE)
      {
         if(randomskill==SKILL_SHOTGUN) continue;
         if(randomskill==SKILL_PISTOL) continue;
         if(randomskill==SKILL_RIFLE) continue;
      }
      if(cr.skill_cap(randomskill,true)>cr.get_skill(randomskill))
      {
         cr.set_skill(randomskill,cr.get_skill(randomskill)+1);
         randomskills--;
         while(randomskills&&LCSrandom(2))
         {
            if(cr.skill_cap(randomskill,true)>cr.get_skill(randomskill) &&
               cr.get_skill(randomskill) < 4)
            {
               cr.set_skill(randomskill,cr.get_skill(randomskill)+1);
               randomskills--;
            }
            else
            {
               possible.erase(possible.begin()+i);
               break;
            }
         }
      }
      else possible.erase(possible.begin()+i);
   }
    
   //ALIENATION (or supervillain lairs)
   if((sitealienate>=1&&cr.align==ALIGN_MODERATE)||(sitealienate==2&&cr.align==ALIGN_LIBERAL)||(location[cursite]->type==SITE_EVIL_SUPERVILLAIN))conservatise(cr);
}


/* TERRA VITAE: makes a super-powered individual from classes */
void make_super(Creature *MySuper, int quality, int natural, int monstrous, int powered, int magical, int armored, int forcedattribute)
{
   int i, currentattribute;
   int randomchance = LCSrandom(natural + monstrous + powered + magical + armored);
   
   
   if (randomchance < natural)
   {
      //Natural "supers" aren't technically supers in that they don't have any real super powers. However, they are exceptionally able with both native attributes and all-but-superhuman levels of skill and expertise, allowing them to compete with real supers in the same frame.
      
      if (quality == 0)
         MySuper->juice = 50 + LCSrandom(101);
      else if (quality == 1)
         MySuper->juice = 200 + LCSrandom(150);
      else //2
         MySuper->juice = 1000; //Supervillains get obscene juice
      
      if (quality > 0) //Not a minion
         MySuper->give_armor(*armortype[getarmortype("ARMOR_COSTUME")],NULL);
      //Clothes/Armor for minions is already accounted for
      
      for (i = 0; i < ATTNUM; i++)
         MySuper->set_attribute(i, MIN(10, MySuper->get_attribute(i, false)));      
      
      switch (LCSrandom(15))
      {
         case 0:
         case 1:
            //Unarmed, but good martial artist
            MySuper->set_attribute(ATTRIBUTE_STRENGTH, 7 + (3 * quality));
            MySuper->set_attribute(ATTRIBUTE_AGILITY, 7 + (3 * quality));
            MySuper->set_skill(SKILL_HANDTOHAND, 4 + (3 * quality) + LCSrandom(5 + (3 * quality)));
            break;
         case 2:
         case 3:
            MySuper->give_weapon(*weapontype[getweapontype("WEAPON_SWORD")],NULL);
            MySuper->set_attribute(ATTRIBUTE_STRENGTH, 7 + (3 * quality));
            MySuper->set_attribute(ATTRIBUTE_AGILITY, 7 + (3 * quality));
            MySuper->set_skill(SKILL_SWORD, 2 + (2 * quality) + LCSrandom(4 + (2 * quality)));
            break;
         case 4:
            MySuper->give_weapon(*weapontype[getweapontype("WEAPON_HAMMER")],NULL);
            MySuper->set_attribute(ATTRIBUTE_STRENGTH, 7 + (3 * quality));
            MySuper->set_skill(SKILL_CLUB, 2 + (2 * quality) + LCSrandom(4 + (2 * quality)));
            break;
         case 5:
            MySuper->give_weapon(*weapontype[getweapontype("WEAPON_MAUL")],NULL);
            MySuper->set_attribute(ATTRIBUTE_STRENGTH, 7 + (3 * quality));
            MySuper->set_skill(SKILL_CLUB, 2 + (2 * quality) + LCSrandom(4 + (2 * quality)));
            break;
         case 6:
         case 7:
            MySuper->give_weapon(*weapontype[getweapontype("WEAPON_REVOLVER_44")],NULL);
            MySuper->take_clips(*cliptype[getcliptype("CLIP_44")],4);
            MySuper->reload(false);
            MySuper->set_attribute(ATTRIBUTE_AGILITY, 7 + (3 * quality));
            MySuper->set_skill(SKILL_PISTOL, 2 + (2 * quality) + LCSrandom(4 + (2 * quality)));
            break;
         case 8:
         case 9:
            MySuper->give_weapon(*weapontype[getweapontype("WEAPON_SEMIPISTOL_9MM")],NULL);
            MySuper->take_clips(*cliptype[getcliptype("CLIP_9")],4);
            MySuper->reload(false);
            MySuper->set_attribute(ATTRIBUTE_AGILITY, 7 + (3 * quality));
            MySuper->set_skill(SKILL_PISTOL, 2 + (2 * quality) + LCSrandom(4 + (2 * quality)));
            break;
         case 10:
            MySuper->give_weapon(*weapontype[getweapontype("WEAPON_AUTORIFLE_M16")],NULL);
            MySuper->take_clips(*cliptype[getcliptype("CLIP_ASSAULT")],4);
            MySuper->reload(false);
            MySuper->set_attribute(ATTRIBUTE_AGILITY, 7 + (3 * quality));
            MySuper->set_skill(SKILL_RIFLE, 2 + (2 * quality) + LCSrandom(4 + (2 * quality)));
            break;
         case 11:
            MySuper->give_weapon(*weapontype[getweapontype("WEAPON_AUTORIFLE_AK47")],NULL);
            MySuper->take_clips(*cliptype[getcliptype("CLIP_ASSAULT")],4);
            MySuper->reload(false);
            MySuper->set_attribute(ATTRIBUTE_AGILITY, 7 + (3 * quality));
            MySuper->set_skill(SKILL_RIFLE, 2 + (2 * quality) + LCSrandom(4 + (2 * quality)));
            break;
         case 12:
            MySuper->give_weapon(*weapontype[getweapontype("WEAPON_CARBINE_M4")],NULL);
            MySuper->take_clips(*cliptype[getcliptype("CLIP_ASSAULT")],4);
            MySuper->reload(false);
            MySuper->set_attribute(ATTRIBUTE_AGILITY, 7 + (3 * quality));
            MySuper->set_skill(SKILL_RIFLE, 2 + (2 * quality) + LCSrandom(4 + (2 * quality)));
            break;
         case 13:
         case 14:
            MySuper->give_weapon(*weapontype[getweapontype("WEAPON_SMG_MP5")],NULL);
            MySuper->take_clips(*cliptype[getcliptype("CLIP_SMG")],4);
            MySuper->reload(false);
            MySuper->set_attribute(ATTRIBUTE_AGILITY, 7 + (3 * quality));
            MySuper->set_skill(SKILL_SMG, 2 + (2 * quality) + LCSrandom(4 + (2 * quality)));
            break;
      }
   }
   else if (randomchance < (natural + monstrous))
   {
      //Monstrous supers have one or a few attributes well outside of normal human limits, but otherwise resemble normal people in terms of their abilities. They are, however, given weapons appropriate to their superiority type.
      
      if (quality == 0)
         MySuper->juice = 10 + LCSrandom(101);
      else if (quality == 1)
         MySuper->juice = 50 + LCSrandom(200);
      else //2
         MySuper->juice = 1000; //Supervillains get obscene juice
      
      for (i = 0; LCSrandom(i * 4) == 0; i++)
      {
         if ((forcedattribute < 0) || (i > 0))
            currentattribute = LCSrandom(ATTNUM);
         else
            currentattribute = forcedattribute;
         
         MySuper->set_attribute(currentattribute, 9 + (3 * quality) + LCSrandom(4 * (1 + quality)));
         
         switch (currentattribute)
         {
            case ATTRIBUTE_STRENGTH:
               MySuper->give_weapon(*weapontype[getweapontype("WEAPON_BASEBALLBAT")],NULL);
               MySuper->set_skill(SKILL_CLUB, 1 + quality + LCSrandom(4));
               break;
            case ATTRIBUTE_INTELLIGENCE:
               MySuper->set_skill(SKILL_MAGIC, 1 + quality);
               break;
            case ATTRIBUTE_WISDOM:
               MySuper->give_weapon(*weapontype[getweapontype("WEAPON_DESERT_EAGLE")],NULL);
               MySuper->take_clips(*cliptype[getcliptype("CLIP_50AE")],4);
               MySuper->reload(false);
               MySuper->set_attribute(ATTRIBUTE_AGILITY, 4 + (2 * quality) + LCSrandom(4));
               MySuper->set_skill(SKILL_PISTOL, 2 + (2 * quality) + LCSrandom(4));
               break;
            case ATTRIBUTE_AGILITY:
               MySuper->give_weapon(*weapontype[getweapontype("WEAPON_DAGGER")],NULL);
               MySuper->set_skill(SKILL_KNIFE, 4 + (2 * quality) + LCSrandom(4));
               break;
            case ATTRIBUTE_HEALTH:
               MySuper->give_weapon(*weapontype[getweapontype("WEAPON_SEMIPISTOL_9MM")],NULL);
               MySuper->take_clips(*cliptype[getcliptype("CLIP_9")],4);
               MySuper->reload(false);
               MySuper->set_attribute(ATTRIBUTE_AGILITY, 2 + (2 * quality) + LCSrandom(4));
               MySuper->set_skill(SKILL_PISTOL, 2 + (2 * quality) + LCSrandom(4));
               MySuper->set_skill(SKILL_SEDUCTION, 2 + quality + LCSrandom(4));
               break;
            case ATTRIBUTE_CHARISMA:
               MySuper->give_weapon(*weapontype[getweapontype("WEAPON_SEMIPISTOL_9MM")],NULL);
               MySuper->take_clips(*cliptype[getcliptype("CLIP_9")],4);
               MySuper->reload(false);
               MySuper->set_attribute(ATTRIBUTE_AGILITY, 2 + (2 * quality) + LCSrandom(4));
               MySuper->set_skill(SKILL_PISTOL, 2 + (2 * quality) + LCSrandom(4));
               MySuper->set_skill(SKILL_SEDUCTION, 2 + quality + LCSrandom(4));
               break;
            case ATTRIBUTE_HEART:
               MySuper->give_weapon(*weapontype[getweapontype("WEAPON_GUITAR")],NULL);
               MySuper->set_attribute(ATTRIBUTE_STRENGTH, 2 + (2 * quality) + LCSrandom(4));
               MySuper->set_skill(SKILL_CLUB, 2 + (2 * quality) + LCSrandom(4));
               MySuper->set_skill(SKILL_MUSIC, 2 + (2 * quality) + LCSrandom(4));
               break;
         }
         
         MySuper->give_armor(*armortype[getarmortype("ARMOR_CLOTHES")],NULL);
      }
   }
   else if (randomchance < (natural + monstrous + powered))
   {
      //Powered supers are your standard super with inherent super-powers, perhaps because of their genes, perhaps because something happened to them that gave them powers. Either way, their powers are not tied to a device they carry, but part of their being.
      
      if (quality == 0)
         MySuper->juice = 10 + LCSrandom(101);
      else if (quality == 1)
         MySuper->juice = 50 + LCSrandom(200);
      else //2
         MySuper->juice = 1000; //Supervillains get obscene juice
      
      MySuper->set_attribute(ATTRIBUTE_AGILITY, 3 + (3 * quality) + LCSrandom(5));
      MySuper->set_skill(SKILL_POWERS, 2 + quality + LCSrandom(4));
      
      MySuper->give_armor(*armortype[getarmortype("ARMOR_COSTUME")],NULL);
   }
   else if (randomchance < (natural + monstrous + powered + magical))
   {
      //Magical supers are supes with magical spells or powers in some fashion, but are otherwise similar to powered supers.
      
      if (quality == 0)
         MySuper->juice = 10 + LCSrandom(101);
      else if (quality == 1)
         MySuper->juice = 50 + LCSrandom(200);
      else //2
         MySuper->juice = 1000; //Supervillains get obscene juice
      
      MySuper->set_attribute(ATTRIBUTE_INTELLIGENCE, 3 + (3 * quality) + LCSrandom(5));
      MySuper->set_skill(SKILL_MAGIC, 2 + quality + LCSrandom(4));
      
      MySuper->give_armor(*armortype[getarmortype("ARMOR_COSTUME")],NULL);
   }
   else //Battle-suited
   {
      if (quality == 0)
         MySuper->juice = 10 + LCSrandom(101);
      else if (quality == 1)
         MySuper->juice = 50 + LCSrandom(200);
      else //2
         MySuper->juice = 1000; //Supervillains get obscene juice
      
      MySuper->set_attribute(ATTRIBUTE_INTELLIGENCE, 3 + (3 * quality) + LCSrandom(5));
      MySuper->set_skill(SKILL_BATTLESUIT, 1 + quality + LCSrandom(4));
      MySuper->give_armor(*armortype[getarmortype("ARMOR_BATTLESUIT")],NULL);
   }
}


/* TERRA VITAE: makes a minion of a supervillain */
void make_super_minion(Creature *MyMinion, int supervillainindex)
{
   int supervillaintype = 0;
   
   if (supervillainindex < 0) //No supervillain available
      supervillaintype = SUPERVILLAIN_TYPE_CRIMELORD;
   else if (supervillainindex >= 3)
      supervillaintype = SUPERVILLAIN_TYPE_SCIENCE;
   else
      supervillaintype = uniqueCreatures.Get_Supervillain_Type(supervillainindex);
   
   switch (supervillaintype)
   {
      case SUPERVILLAIN_TYPE_CRIMELORD:
         switch (LCSrandom(4))
      {
         case 0:
            MyMinion->give_armor(*armortype[getarmortype("ARMOR_CLOTHES")],NULL); break;
         case 1:
            MyMinion->give_armor(*armortype[getarmortype("ARMOR_TRENCHCOAT")],NULL); break;
         case 2:
            MyMinion->give_armor(*armortype[getarmortype("ARMOR_WIFEBEATER")],NULL); break;
         case 3:
            MyMinion->give_armor(*armortype[getarmortype("ARMOR_CHEAPSUIT")],NULL); break;
      }
         make_super(MyMinion, 0, 5, 1, 0, 0, 0, ATTRIBUTE_STRENGTH);
         break;
      case SUPERVILLAIN_TYPE_MILITARY:
         if (LCSrandom(2) == 0)
            MyMinion->give_armor(*armortype[getarmortype("ARMOR_ARMYARMOR")],NULL);
         else
            MyMinion->give_armor(*armortype[getarmortype("ARMOR_MILITARY")],NULL);
         make_super(MyMinion, 0, 5, 1, 0, 0, 1, ATTRIBUTE_STRENGTH);
         break;
      case SUPERVILLAIN_TYPE_SORCERY:
         MyMinion->give_armor(*armortype[getarmortype("ARMOR_BLACKROBE")],NULL);
         make_super(MyMinion, 0, 0, 1, 0, 4, 0, ATTRIBUTE_INTELLIGENCE);
         break;
      case SUPERVILLAIN_TYPE_SCIENCE:
         switch (LCSrandom(3))
      {
         case 0: MyMinion->give_armor(*armortype[getarmortype("ARMOR_LABCOAT")],NULL); break;
         case 1: MyMinion->give_armor(*armortype[getarmortype("ARMOR_BUNKERGEAR")],NULL); break;
         case 2: MyMinion->give_armor(*armortype[getarmortype("ARMOR_OVERALLS")],NULL); break;
      }
         if (LCSrandom(4) == 0)
            make_super(MyMinion, 0, 4, 1, 1, 0, 1, ATTRIBUTE_AGILITY);
         else
            make_super(MyMinion, 0, 4, 1, 1, 0, 1, ATTRIBUTE_STRENGTH);
         break;
      case SUPERVILLAIN_TYPE_CORPORATE:
         switch (LCSrandom(3))
      {
         case 0: MyMinion->give_armor(*armortype[getarmortype("ARMOR_HARDHAT")],NULL); break;
         case 1: MyMinion->give_armor(*armortype[getarmortype("ARMOR_WORKCLOTHES")],NULL); break;
         case 2: MyMinion->give_armor(*armortype[getarmortype("ARMOR_OVERALLS")],NULL); break;
      }
         make_super(MyMinion, 0, 12, 1, 1, 0, 2, ATTRIBUTE_STRENGTH);
         break;
      case SUPERVILLAIN_TYPE_MUTANT:
         MyMinion->give_armor(*armortype[getarmortype("ARMOR_WIFEBEATER")],NULL);
         make_super(MyMinion, 0, 3, 3, 2, 0, 0, -1);
         break;
      case SUPERVILLAIN_TYPE_ALIEN:
         MyMinion->give_armor(*armortype[getarmortype("ARMOR_COSTUME")],NULL);
         make_super(MyMinion, 0, 0, 1, 2, 0, 2, -1);
         break;
      default:
         make_super_minion(MyMinion, -1);
         break;
   }
}


/* ensures that the creature's work location is appropriate to its type */
bool verifyworklocation(Creature &cr, char test_location, char test_type)
{
   int okaysite[SITENUM];
   memset(okaysite,0,SITENUM*sizeof(int));
   // If the caller sets test_type, they're just
   // asking if the chosen creature type is appropriate
   // to the location they provided, not actually setting
   // the creature work location -- this is useful
   // for things like stealth
   short type=(test_type!=-1?test_type:cr.type);
   switch(type)
   {
      case CREATURE_BOUNCER:
         okaysite[SITE_BUSINESS_CIGARBAR]=1;
         break;
      case CREATURE_POLITICIAN:
         okaysite[SITE_GOVERNMENT_WHITE_HOUSE]=1;
         break;
      case CREATURE_CORPORATE_CEO:
         okaysite[SITE_CORPORATE_HEADQUARTERS]=1;
         break;
      case CREATURE_SECURITYGUARD:
         okaysite[SITE_RESIDENTIAL_APARTMENT_UPSCALE]=1;
         okaysite[SITE_LABORATORY_COSMETICS]=1;
         okaysite[SITE_LABORATORY_GENETIC]=1;
         okaysite[SITE_GOVERNMENT_COURTHOUSE]=1;
         okaysite[SITE_GOVERNMENT_INTELLIGENCEHQ]=1;
         okaysite[SITE_INDUSTRY_SWEATSHOP]=1;
         okaysite[SITE_INDUSTRY_POLLUTER]=1;
         okaysite[SITE_INDUSTRY_NUCLEAR]=1;
         okaysite[SITE_CORPORATE_HEADQUARTERS]=1;
         okaysite[SITE_CORPORATE_HOUSE]=1;
         okaysite[SITE_MEDIA_AMRADIO]=1;
         okaysite[SITE_MEDIA_CABLENEWS]=1;
         okaysite[SITE_BUSINESS_CIGARBAR]=1;
         okaysite[SITE_BUSINESS_BANK]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         //okaysite[SITE_GOVERNMENT_FIRESTATION]=1;
         break;
      case CREATURE_BANK_MANAGER:
      case CREATURE_BANK_TELLER:
         okaysite[SITE_BUSINESS_BANK]=1;
         break;
      case CREATURE_SCIENTIST_LABTECH:
         okaysite[SITE_LABORATORY_COSMETICS]=1;
         okaysite[SITE_LABORATORY_GENETIC]=1;
         okaysite[SITE_INDUSTRY_NUCLEAR]=1;
         break;
      case CREATURE_SCIENTIST_EMINENT:
         okaysite[SITE_BUSINESS_TERRAVITAE]=1;
         okaysite[SITE_LABORATORY_COSMETICS]=1;
         okaysite[SITE_LABORATORY_GENETIC]=1;
         okaysite[SITE_INDUSTRY_NUCLEAR]=1;
         break;
      case CREATURE_CORPORATE_MANAGER:
         okaysite[SITE_LABORATORY_COSMETICS]=1;
         okaysite[SITE_LABORATORY_GENETIC]=1;
         okaysite[SITE_INDUSTRY_SWEATSHOP]=1;
         okaysite[SITE_INDUSTRY_POLLUTER]=1;
         okaysite[SITE_INDUSTRY_NUCLEAR]=1;
         okaysite[SITE_CORPORATE_HEADQUARTERS]=1;
         okaysite[SITE_MEDIA_AMRADIO]=1;
         okaysite[SITE_MEDIA_CABLENEWS]=1;
         break;
      case CREATURE_WORKER_SERVANT:
         okaysite[SITE_CORPORATE_HOUSE]=1;
         break;
      case CREATURE_WORKER_JANITOR:
         okaysite[SITE_RESIDENTIAL_TENEMENT]=1;
         okaysite[SITE_RESIDENTIAL_APARTMENT]=1;
         okaysite[SITE_RESIDENTIAL_APARTMENT_UPSCALE]=1;
         okaysite[SITE_LABORATORY_COSMETICS]=1;
         okaysite[SITE_LABORATORY_GENETIC]=1;
         okaysite[SITE_HOSPITAL_CLINIC]=1;
         okaysite[SITE_HOSPITAL_UNIVERSITY]=1;
         okaysite[SITE_GOVERNMENT_POLICESTATION]=1;
         okaysite[SITE_GOVERNMENT_COURTHOUSE]=1;
         okaysite[SITE_GOVERNMENT_PRISON]=1;
         okaysite[SITE_GOVERNMENT_INTELLIGENCEHQ]=1;
         okaysite[SITE_INDUSTRY_POLLUTER]=1;
         okaysite[SITE_INDUSTRY_NUCLEAR]=1;
         okaysite[SITE_CORPORATE_HEADQUARTERS]=1;
         okaysite[SITE_MEDIA_AMRADIO]=1;
         okaysite[SITE_MEDIA_CABLENEWS]=1;
         okaysite[SITE_BUSINESS_PAWNSHOP]=1;
         okaysite[SITE_BUSINESS_CRACKHOUSE]=1;
         okaysite[SITE_BUSINESS_JUICEBAR]=1;
         okaysite[SITE_BUSINESS_CIGARBAR]=1;
         okaysite[SITE_BUSINESS_LATTESTAND]=1;
         okaysite[SITE_BUSINESS_VEGANCOOP]=1;
         okaysite[SITE_BUSINESS_INTERNETCAFE]=1;
         okaysite[SITE_BUSINESS_DEPTSTORE]=1;
         okaysite[SITE_BUSINESS_HALLOWEEN]=1;
         okaysite[SITE_GOVERNMENT_FIRESTATION]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         break;
      case CREATURE_WORKER_SWEATSHOP:
         okaysite[SITE_INDUSTRY_SWEATSHOP]=1;
         break;
      case CREATURE_WORKER_FACTORY_NONUNION:
         okaysite[SITE_INDUSTRY_POLLUTER]=1;
         break;
      case CREATURE_WORKER_FACTORY_CHILD:
         okaysite[SITE_INDUSTRY_POLLUTER]=1;
         break;
      case CREATURE_WORKER_SECRETARY:
         okaysite[SITE_LABORATORY_COSMETICS]=1;
         okaysite[SITE_LABORATORY_GENETIC]=1;
         okaysite[SITE_HOSPITAL_CLINIC]=1;
         okaysite[SITE_HOSPITAL_UNIVERSITY]=1;
         okaysite[SITE_GOVERNMENT_POLICESTATION]=1;
         okaysite[SITE_GOVERNMENT_COURTHOUSE]=1;
         okaysite[SITE_GOVERNMENT_INTELLIGENCEHQ]=1;
         okaysite[SITE_INDUSTRY_POLLUTER]=1;
         okaysite[SITE_INDUSTRY_NUCLEAR]=1;
         okaysite[SITE_CORPORATE_HEADQUARTERS]=1;
         okaysite[SITE_CORPORATE_HOUSE]=1;
         okaysite[SITE_MEDIA_AMRADIO]=1;
         okaysite[SITE_MEDIA_CABLENEWS]=1;
         okaysite[SITE_GOVERNMENT_FIRESTATION]=1;
         okaysite[SITE_GOVERNMENT_WHITE_HOUSE]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         break;
      case CREATURE_WORKER_FACTORY_UNION:
         okaysite[SITE_INDUSTRY_POLLUTER]=1;
         break;
      case CREATURE_LANDLORD:
         okaysite[SITE_RESIDENTIAL_TENEMENT]=1;
         okaysite[SITE_RESIDENTIAL_APARTMENT]=1;
         okaysite[SITE_RESIDENTIAL_APARTMENT_UPSCALE]=1;
         break;
      case CREATURE_TEENAGER:
         okaysite[SITE_RESIDENTIAL_TENEMENT]=1;
         okaysite[SITE_RESIDENTIAL_APARTMENT]=1;
         okaysite[SITE_RESIDENTIAL_APARTMENT_UPSCALE]=1;
         okaysite[SITE_RESIDENTIAL_SHELTER]=1;
         okaysite[SITE_CORPORATE_HOUSE]=1;
         break;
      case CREATURE_COP:
         okaysite[SITE_GOVERNMENT_POLICESTATION]=1;
         break;
      case CREATURE_DEATHSQUAD:
         okaysite[SITE_GOVERNMENT_POLICESTATION]=1;
         break;
      case CREATURE_FIREFIGHTER:
         okaysite[SITE_GOVERNMENT_FIRESTATION]=1;
         break;
      case CREATURE_GANGUNIT:
         okaysite[SITE_GOVERNMENT_POLICESTATION]=1;
         break;
      case CREATURE_SWAT:
         okaysite[SITE_GOVERNMENT_POLICESTATION]=1;
         break;
      case CREATURE_JUDGE_LIBERAL:
         okaysite[SITE_GOVERNMENT_COURTHOUSE]=1;
         break;
      case CREATURE_JUDGE_CONSERVATIVE:
         okaysite[SITE_GOVERNMENT_COURTHOUSE]=1;
         break;
      case CREATURE_SECRET_SERVICE:
         okaysite[SITE_GOVERNMENT_WHITE_HOUSE]=1;
         break;
      case CREATURE_AGENT:
         okaysite[SITE_GOVERNMENT_INTELLIGENCEHQ]=1;
         break;
      case CREATURE_RADIOPERSONALITY:
         okaysite[SITE_MEDIA_AMRADIO]=1;
         break;
      case CREATURE_NEWSANCHOR:
         okaysite[SITE_MEDIA_CABLENEWS]=1;
         break;
      case CREATURE_GENETIC:
         okaysite[SITE_LABORATORY_GENETIC]=1;
         break;
      case CREATURE_GUARDDOG:
         okaysite[SITE_GOVERNMENT_PRISON]=1;
         okaysite[SITE_GOVERNMENT_INTELLIGENCEHQ]=1;
         okaysite[SITE_CORPORATE_HOUSE]=1;
         okaysite[SITE_GOVERNMENT_ARMYBASE]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         break;
      case CREATURE_PRISONER:
         okaysite[SITE_RESIDENTIAL_TENEMENT]=1;
         okaysite[SITE_RESIDENTIAL_SHELTER]=1;
         break;
      case CREATURE_JUROR:
         okaysite[SITE_RESIDENTIAL_APARTMENT]=1;
         okaysite[SITE_RESIDENTIAL_TENEMENT]=1;
         okaysite[SITE_RESIDENTIAL_SHELTER]=1;
         break;
      case CREATURE_LAWYER:
         okaysite[SITE_GOVERNMENT_COURTHOUSE]=1;
         okaysite[SITE_GOVERNMENT_WHITE_HOUSE]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         break;
      case CREATURE_DOCTOR:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         break;
      case CREATURE_PSYCHOLOGIST:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         break;
      case CREATURE_NURSE:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
      case CREATURE_CCS_ARCHCONSERVATIVE:
      case CREATURE_CCS_MOLOTOV:
      case CREATURE_CCS_SNIPER:
      case CREATURE_CCS_VIGILANTE:
         if(ccs_kills==2)okaysite[SITE_OUTDOOR_BUNKER]=1;
         if(ccs_kills==1)okaysite[SITE_RESIDENTIAL_BOMBSHELTER]=1;
         if(ccs_kills==0)okaysite[SITE_BUSINESS_BARANDGRILL]=1;
         break;
      case CREATURE_SEWERWORKER:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
      case CREATURE_COLLEGESTUDENT:
      case CREATURE_GRADUATESTUDENT:
         okaysite[SITE_UDISTRICT]=1;
         break;
      case CREATURE_MUSICIAN:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         break;
      case CREATURE_MATHEMATICIAN:
         okaysite[SITE_UDISTRICT]=1;
         break;
      case CREATURE_TEACHER:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
      case CREATURE_HSDROPOUT:
         okaysite[SITE_INDUSTRIAL]=1;
         break;
      case CREATURE_BUM:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         okaysite[SITE_RESIDENTIAL_SHELTER]=1;
         break;
      case CREATURE_GANGMEMBER:
         okaysite[SITE_BUSINESS_CRACKHOUSE]=1;
         break;
      case CREATURE_CRACKHEAD:
         okaysite[SITE_BUSINESS_CRACKHOUSE]=1;
         break;
      case CREATURE_PRIEST:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         okaysite[SITE_BUSINESS_CHURCH]=1;
         break;
      case CREATURE_ENGINEER:
         okaysite[SITE_MEDIA_AMRADIO]=1;
         okaysite[SITE_MEDIA_CABLENEWS]=1;
         okaysite[SITE_INDUSTRY_NUCLEAR]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         break;
      case CREATURE_FASTFOODWORKER:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
	  case CREATURE_BAKER:
		 okaysite[SITE_DOWNTOWN]=1;
		 okaysite[SITE_UDISTRICT]=1;
		 okaysite[SITE_INDUSTRIAL]=1;
	     break;
	  case CREATURE_BARISTA:
		 okaysite[SITE_BUSINESS_LATTESTAND]=1;
		 okaysite[SITE_BUSINESS_INTERNETCAFE]=1;
	     break;
	  case CREATURE_BARTENDER:
		 okaysite[SITE_BUSINESS_CIGARBAR]=1;
		 okaysite[SITE_DOWNTOWN]=1;
		 okaysite[SITE_UDISTRICT]=1;
		 okaysite[SITE_INDUSTRIAL]=1;
		 break;
	  case CREATURE_TELEMARKETER:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
	  case CREATURE_CARSALESMAN:
         okaysite[SITE_BUSINESS_CARDEALERSHIP]=1;
         break;
	  case CREATURE_OFFICEWORKER:
         okaysite[SITE_LABORATORY_COSMETICS]=1;
         okaysite[SITE_LABORATORY_GENETIC]=1;
         okaysite[SITE_HOSPITAL_CLINIC]=1;
         okaysite[SITE_HOSPITAL_UNIVERSITY]=1;
         okaysite[SITE_GOVERNMENT_COURTHOUSE]=1;
         okaysite[SITE_CORPORATE_HEADQUARTERS]=1;
         okaysite[SITE_MEDIA_AMRADIO]=1;
         okaysite[SITE_MEDIA_CABLENEWS]=1;
         okaysite[SITE_BUSINESS_DEPTSTORE]=1;
         okaysite[SITE_GOVERNMENT_WHITE_HOUSE]=1;
         break;
      case CREATURE_FOOTBALLCOACH:
         okaysite[SITE_UDISTRICT]=1;
         break;
      case CREATURE_PROSTITUTE:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
      case CREATURE_MAILMAN:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
      case CREATURE_GARBAGEMAN:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
      case CREATURE_PLUMBER:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
      case CREATURE_CHEF:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         okaysite[SITE_BUSINESS_CIGARBAR]=1;
         break;
      case CREATURE_CONSTRUCTIONWORKER:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
      case CREATURE_AMATEURMAGICIAN:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         break;
      case CREATURE_TANK:
         okaysite[SITE_GOVERNMENT_ARMYBASE]=1;
         break;
      case CREATURE_MERC:
         okaysite[SITE_CORPORATE_HEADQUARTERS]=1;
         okaysite[SITE_CORPORATE_HOUSE]=1;
         okaysite[SITE_INDUSTRY_NUCLEAR]=1;
         okaysite[SITE_LABORATORY_GENETIC]=1;
         okaysite[SITE_BUSINESS_BANK]=1;
         break;
      case CREATURE_HICK:
         okaysite[SITE_MEDIA_AMRADIO]=1;
         okaysite[SITE_MEDIA_CABLENEWS]=1;
         okaysite[SITE_OUTOFTOWN]=1;
         break;
      case CREATURE_VETERAN:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
      case CREATURE_HARDENED_VETERAN:
      case CREATURE_SOLDIER:
      case CREATURE_MILITARYPOLICE:
      case CREATURE_MILITARYOFFICER:
      case CREATURE_SEAL:
      case CREATURE_POWERSOLDIER: //Terra Vitae here
         okaysite[SITE_GOVERNMENT_ARMYBASE]=1;
         break;
      case CREATURE_EDUCATOR:
      case CREATURE_PRISONGUARD:
         okaysite[SITE_GOVERNMENT_PRISON]=1;
         break;
      case CREATURE_HIPPIE:
         okaysite[SITE_BUSINESS_VEGANCOOP]=1;
         break;
      case CREATURE_CRITIC_ART:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         okaysite[SITE_MEDIA_CABLENEWS]=1;
         break;
      case CREATURE_CRITIC_MUSIC:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         okaysite[SITE_MEDIA_AMRADIO]=1;
         break;
      case CREATURE_SOCIALITE:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
      case CREATURE_PROGRAMMER:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         okaysite[SITE_GOVERNMENT_INTELLIGENCEHQ]=1;
         okaysite[SITE_CORPORATE_HEADQUARTERS]=1;
         break;
      case CREATURE_RETIREE:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
      case CREATURE_PAINTER:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
      case CREATURE_SCULPTOR:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
      case CREATURE_AUTHOR:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         break;
      case CREATURE_JOURNALIST:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
      case CREATURE_DANCER:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         break;
      case CREATURE_PHOTOGRAPHER:
         okaysite[SITE_MEDIA_CABLENEWS]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         break;
      case CREATURE_CAMERAMAN:
         okaysite[SITE_MEDIA_CABLENEWS]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         break;
      case CREATURE_HAIRSTYLIST:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         break;
      case CREATURE_FASHIONDESIGNER:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         break;
      case CREATURE_CLERK:
         okaysite[SITE_BUSINESS_JUICEBAR]=1;
         okaysite[SITE_BUSINESS_LATTESTAND]=1;
         okaysite[SITE_BUSINESS_INTERNETCAFE]=1;
         okaysite[SITE_BUSINESS_DEPTSTORE]=1;
         okaysite[SITE_BUSINESS_HALLOWEEN]=1;
         break;
      case CREATURE_THIEF:
      case CREATURE_SUPERCRIMINAL: //Terra Vitae here
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         okaysite[SITE_GOVERNMENT_PRISON]=1;
         okaysite[SITE_BUSINESS_CRACKHOUSE]=1;
         okaysite[SITE_RESIDENTIAL_APARTMENT_UPSCALE]=1;
         okaysite[SITE_RESIDENTIAL_TENEMENT]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         break;
      case CREATURE_ACTOR:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         break;
      case CREATURE_YOGAINSTRUCTOR:
         okaysite[SITE_BUSINESS_VEGANCOOP]=1;
         okaysite[SITE_BUSINESS_JUICEBAR]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         break;
      case CREATURE_MARTIALARTIST:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
       case CREATURE_ATHLETE:
           okaysite[SITE_BUSINESS_JUICEBAR]=1;
       case CREATURE_CHEERLEADER:
           okaysite[SITE_UDISTRICT]=1;
           okaysite[SITE_RESIDENTIAL_APARTMENT]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         break;
      case CREATURE_BIKER:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
      case CREATURE_TRUCKER:
         okaysite[SITE_OUTOFTOWN]=1;
         break;
      case CREATURE_TAXIDRIVER:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
      case CREATURE_NUN:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         okaysite[SITE_BUSINESS_CHURCH]=1;
         break;
      case CREATURE_LOCKSMITH:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;

      //Terra Vitae creatures
      case CREATURE_AMERINDIAN_CITIZEN:
         okaysite[SITE_RESIDENTIAL_RESERVATION]=1;
         if (law[LAW_AMERINDIANS]==0)
            okaysite[SITE_INDUSTRIAL]=1;
         else if (law[LAW_AMERINDIANS]==1)
            okaysite[SITE_DOWNTOWN]=1;
         else if (law[LAW_AMERINDIANS]==2)
         {
            okaysite[SITE_DOWNTOWN]=1;
            okaysite[SITE_UDISTRICT]=1;
         }
         break;
      case CREATURE_AMERINDIAN_POLICE:
      case CREATURE_AMERINDIAN_SHAMAN:
         okaysite[SITE_RESIDENTIAL_RESERVATION]=1;
         break;
      case CREATURE_BESTMAN:
      case CREATURE_BRIDE:
      case CREATURE_GROOM:
      case CREATURE_MAIDOFHONOR:
         okaysite[SITE_BUSINESS_CHURCH]=1;
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
      case CREATURE_MAFIA_DON:
         okaysite[SITE_RESIDENTIAL_MAFIA]=1;
         break;
      case CREATURE_MAFIA_LADY:
       case CREATURE_MAFIA_HITMAN:
       case CREATURE_MAFIA_YOYIMBO:
         okaysite[SITE_RESIDENTIAL_MAFIA]=1;
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         break;
      case CREATURE_MAFIA_GOON:
         okaysite[SITE_RESIDENTIAL_MAFIA]=1;
         okaysite[SITE_INDUSTRIAL]=1;
         break;
      case CREATURE_MURDERER:
         okaysite[SITE_RESIDENTIAL_SHELTER]=1;
         okaysite[SITE_RESIDENTIAL_TENEMENT]=1;
         okaysite[SITE_RESIDENTIAL_APARTMENT]=1;
         okaysite[SITE_RESIDENTIAL_APARTMENT_UPSCALE]=1;
         break;
      case CREATURE_AGENCYASSASSIN:
         okaysite[SITE_DOWNTOWN]=1;
         okaysite[SITE_CORPORATE_HEADQUARTERS]=1;
         okaysite[SITE_GOVERNMENT_ARMYBASE]=1;
         okaysite[SITE_GOVERNMENT_COURTHOUSE]=1;
         okaysite[SITE_GOVERNMENT_WHITE_HOUSE]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         break;
      case CREATURE_TERRAVITAE_AGENT:
         okaysite[SITE_BUSINESS_TERRAVITAE]=1;
         okaysite[SITE_RESIDENTIAL_TERRAVITAE]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         if (law[LAW_UNITEDNATIONS] > 0)
            okaysite[SITE_GOVERNMENT_ARMYBASE]=1;
         break;
      case CREATURE_TERRAVITAE_LEADER:
         okaysite[SITE_RESIDENTIAL_TERRAVITAE]=1;
         break;
      case CREATURE_TERRAVITAE_SPOUSE:
      case CREATURE_TERRAVITAE_STUDENT:
         okaysite[SITE_BUSINESS_TERRAVITAE]=1;
         okaysite[SITE_UDISTRICT]=1;
         okaysite[SITE_BUSINESS_JUICEBAR]=1;
         break;
      case CREATURE_SUPERHERO:
         okaysite[SITE_BUSINESS_TERRAVITAE]=1;
         okaysite[SITE_GOVERNMENT_ARMYBASE]=1;
         okaysite[SITE_GOVERNMENT_COURTHOUSE]=1;
         okaysite[SITE_GOVERNMENT_POLICESTATION]=1;
         okaysite[SITE_LABORATORY_SUPERHERO]=1;
         okaysite[SITE_MEDIA_MOVIES]=1;
         break;
      case CREATURE_SUPERMINION:
         okaysite[SITE_EVIL_SUPERVILLAIN]=1;
         break;
      case CREATURE_SUPERVILLAIN:
         okaysite[SITE_EVIL_SUPERVILLAIN]=1;
         break;
      case CREATURE_DIRECTOR:
         okaysite[SITE_MEDIA_MOVIES]=1;
      default:
         okaysite[SITE_RESIDENTIAL_SHELTER]=1;
         break;
   }
   // Quick exit if only checking if a certain type works
   const auto allowed = [&](int type) {
      return type>=0 && type<SITENUM && okaysite[type];
   };
   if(test_type!=-1) return allowed(test_location);
   char swap=0;
   if(cr.worklocation<0 || cr.worklocation>=len(location)) swap=1;
   else if(!allowed(location[cr.worklocation]->type)) swap=1;
   if(swap)
   {
      //int city = location[cr.location]->city;
      //PICK A TYPE OF WORK LOCATION
      //cr.worklocation=choose_one(okaysite,SITENUM,0);
      //FIND ONE OF THESE
      vector<int> goodlist;
      //find_site_index_in_city(cr.worklocation, location[cr.location]->city);
      for(int l=0;l<len(location);l++)
         //if(location[l]->type==cr.worklocation && (!multipleCityMode || location[l]->city == cr.location))
         if(allowed(location[l]->type) && (!multipleCityMode ||
            (cr.location>=0 && cr.location<len(location) && location[l]->city==location[cr.location]->city)))
            goodlist.push_back(l);
// Sadler - This line sometimes causes a memory fault
//               Only thing I can think of is if loop above didn't
//               find any locations of type == to cr.worklocation
//               My hunch is that some locations, such as the 1st four
//               are special and cannot be used here..
//
//   TODO There was a bug in the makecharacter() code where the
//   SITE_OUTOFTOWN was not set properly. This was fixed but the bug here
//   is still occurring, normally at the Latte Bar Downtown ;
      if(!len(goodlist)) cr.worklocation=0;
      else cr.worklocation=pickrandom(goodlist);
   }
   return false;
}
