/*

Copyright (c) 2002,2003,2004 by Tarn Adams                                          //
                                                                                    //
This file is part of Liberal Crime Squad.                                           //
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
#include "armylobbies.h"
#include <unordered_map>

// Save bytes are Terra Vitae's version 40705 format. Reject truncated fields
// before constructing a partially loaded world or replacing a good browser slot.
#ifdef __EMSCRIPTEN__
#include <emscripten.h>
static_assert(sizeof(siegest) == 56 && sizeof(sitechangest) == 8,
              "Preserve the 40705 record widths used by the Dart reader");
EM_JS(void, save_failure, (const char* reason), {
   throw new Error(UTF8ToString(reason));
});
EM_ASYNC_JS(void, checkpoint_campaign, (), {
   await Module.tv.commit();
});
#else
#include <stdexcept>
static void save_failure(const char* reason) { throw std::runtime_error(reason); }
static void checkpoint_campaign() {}
#endif

namespace {
class SaveReader
{
   FILE* file;
   size_t remaining;

public:
   explicit SaveReader(FILE* input) : file(input), remaining(0)
   {
      if (fseek(file, 0, SEEK_END) != 0) save_failure("Cannot inspect the save file.");
      const long length = ftell(file);
      if (length < 0 || fseek(file, 0, SEEK_SET) != 0) save_failure("Cannot read the save file.");
      remaining = size_t(length);
   }

   void read(void* output, size_t width, size_t count)
   {
      if (!width || !count) return;
      if (count > remaining / width || fread(output, width, count, file) != count)
         save_failure("Incomplete campaign data. Restore a verified backup.");
      remaining -= count * width;
   }

   // Every serialized list member occupies at least one 32-bit field.
   size_t count(int n) const
   {
      if (n < 0 || size_t(n) > remaining / sizeof(int))
         save_failure("Invalid campaign list length. Restore a verified backup.");
      return size_t(n);
   }

   std::vector<char> xml()
   {
      int length = 0;
      read(&length, sizeof(length), 1);
      if (length < 0 || size_t(length) > remaining)
         save_failure("Incomplete campaign XML. Restore a verified backup.");
      std::vector<char> bytes(size_t(length) + 1, '\0');
      read(bytes.data(), 1, size_t(length));
      return bytes;
   }
};
}

// Residence names are generated from the same surname. A legacy label
// such as "Saxe-Coburg-Gotha Apts" overwrote the following type byte.
// Reconstruct only exact prefixes of the two known generated forms.
static void restoreLocationLabel(Location& site, int index)
{
   if (!memchr(site.name, 0, sizeof(site.name)))
      save_failure("Invalid location name in campaign.");
   const size_t width = LOCATION_SHORTNAMELEN;
   const string full(site.name);
   const auto recover = [&](const string& suffix, const string& abbreviation, int type) {
      if (full.size() <= suffix.size() ||
          full.compare(full.size() - suffix.size(), suffix.size(), suffix) != 0)
         return false;
      const string label = full.substr(0, full.size() - suffix.size()) + abbreviation;
      if (label.size() < width || label.size() >= sizeof(site.shortname)) return false;
      const bool overflow = !memchr(site.shortname, 0, width);
      const size_t prefix = overflow ? width : width - 1;
      if (memcmp(site.shortname, label.data(), prefix) != 0) return false;
      if (site.type != type && (!overflow || site.type != label.c_str()[width])) return false;
      // The longest legacy label also put its terminator in the
      // low byte of city. Children inherit their district's city.
      if (overflow && label.size() >= width + sizeof(int) &&
          site.parent >= 0 && site.parent < index && (site.city & 255) == 0)
         site.city = location[site.parent]->city;
      site.type = char(type);
      memcpy(site.shortname, label.c_str(), label.size() + 1);
      return true;
   };
   if (recover(" Condominiums", " Condos", SITE_RESIDENTIAL_APARTMENT_UPSCALE) ||
       recover(" Apartments", " Apts", SITE_RESIDENTIAL_APARTMENT)) return;
   if (site.type < 0 || site.type >= SITENUM || !memchr(site.shortname, 0, width))
      save_failure("Invalid location type or short name in campaign.");
}

// TODO: It would be really cool to be able to "export" characters.

/* handles saving */
void savegame(const char *str)
{
#ifdef NOSAVE
   return;
#endif

   bool dummy_b;
   int dummy;
   FILE *h;
   int l;

   h=LCSOpenFile(str, "wb", LCSIO_PRE_HOME);

   if(h!=NULL)
   {
      int lversion=version;
      fwrite(&lversion,sizeof(int),1,h);

      fwrite(seed,sizeof(unsigned long),RNG_SIZE,h);

      fwrite(&mode,sizeof(short),1,h);
      fwrite(&wincondition,sizeof(short),1,h);
      fwrite(&fieldskillrate,sizeof(short),1,h);
      fwrite(&moviefrequency,sizeof(short),1,h);
      fwrite(&moviedetails,sizeof(short),1,h);

      fwrite(&day,sizeof(int),1,h);
      fwrite(&month,sizeof(int),1,h);
      fwrite(&year,sizeof(int),1,h);
      fwrite(&execterm,sizeof(short),1,h);
      fwrite(&presparty,sizeof(short),1,h);
      fwrite(&amendnum,sizeof(int),1,h);

      fwrite(&multipleCityMode,sizeof(bool),1,h);
       fwrite(&termlimits,sizeof(bool),1,h);
       fwrite(&reaganified,sizeof(bool),1,h);
       fwrite(&stalinized,sizeof(bool),1,h);
      fwrite(&deagle,sizeof(bool),1,h);
      fwrite(&m249,sizeof(bool),1,h);
      fwrite(&notermlimit,sizeof(bool),1,h);
      fwrite(&nocourtpurge,sizeof(bool),1,h);
      fwrite(&stalinmode,sizeof(bool),1,h);

      fwrite(&stat_recruits,sizeof(int),1,h);
      fwrite(&stat_dead,sizeof(int),1,h);
      fwrite(&stat_kills,sizeof(int),1,h);
      fwrite(&stat_kidnappings,sizeof(int),1,h);
      fwrite(&stat_buys,sizeof(int),1,h);
      fwrite(&stat_burns,sizeof(int),1,h);

      fwrite(&endgamestate,sizeof(char),1,h);
      fwrite(&ccsexposure,sizeof(char),1,h);
      fwrite(&ccs_kills,sizeof(char),1,h);

      fwrite(&necstate,sizeof(char),1,h);
      fwrite(&nec_defeats,sizeof(char),SKILLNUM,h);
      fwrite(&terra_vitae_health,sizeof(int),1,h);
      fwrite(&terra_vitae_juice,sizeof(int),1,h);
      fwrite(&wilderness_health,sizeof(int),1,h);
      fwrite(&vivian_pines_spawned,sizeof(int),1,h);
      fwrite(&supervillainsexposed,3 * sizeof(int),1,h);

      fwrite(&Vehicle::curcarid,sizeof(long),1,h);
      fwrite(&curcreatureid,sizeof(long),1,h);
      fwrite(&cursquadid,sizeof(long),1,h);
      fwrite(&police_heat,sizeof(int),1,h);
      fwrite(&offended_corps,sizeof(int),1,h);
      fwrite(&offended_cia,sizeof(int),1,h);
      fwrite(&offended_amradio,sizeof(int),1,h);
      fwrite(&offended_cablenews,sizeof(int),1,h);
      fwrite(&offended_firemen,sizeof(int),1,h);
      fwrite(&offended_church,sizeof(int),1,h);
      fwrite(&offended_superheroes,sizeof(int),1,h);
      fwrite(&offended_supercriminals,sizeof(int),1,h);
      fwrite(&offended_mafia,sizeof(int),1,h);
      fwrite(&offended_gangs,sizeof(int),1,h);
      fwrite(&offended_terravitae,sizeof(int),1,h);
      fwrite(&offended_murderers,sizeof(int),1,h);
      fwrite(&contracted_gangs,sizeof(int),1,h);
      fwrite(&contracted_mafia,sizeof(int),1,h);
      fwrite(&contracted_ica,sizeof(int),1,h);
      fwrite(&engendered_terravitae,sizeof(int),1,h);
      fwrite(&corps_versus_tv,sizeof(int),1,h);
      fwrite(attorneyseed,sizeof(unsigned long),RNG_SIZE,h);
      //fwrite(&selectedsiege,sizeof(long),1,h);
      fwrite(lcityname,sizeof(char),CITY_NAMELEN,h);
      fwrite(&lcscherrybusted,sizeof(char),1,h);
      fwrite(&ccscherrybusted,sizeof(char),1,h);

      fwrite(slogan,sizeof(char),SLOGAN_LEN,h);
      fwrite(&ledger,sizeof(class Ledger),1,h);
      fwrite(&party_status,sizeof(short),1,h);

      fwrite(attitude,sizeof(short),VIEWNUM,h);
      fwrite(law,sizeof(short),LAWNUM,h);
      fwrite(house,sizeof(short),HOUSENUM,h);
      fwrite(senate,sizeof(short),SENATENUM,h);
      fwrite(court,sizeof(short),COURTNUM,h);
      fwrite(courtname,sizeof(char)*POLITICIAN_NAMELEN,9,h);
      fwrite(exec,sizeof(char),EXECNUM,h);
      fwrite(execname,sizeof(char)*POLITICIAN_NAMELEN,EXECNUM,h);
      fwrite(oldPresidentName,sizeof(char),POLITICIAN_NAMELEN,h);

      //LOCATIONS
      dummy=len(location);
      fwrite(&dummy,sizeof(int),1,h);
      for(l=0;l<len(location);l++)
      {
         consolidateloot(location[l]->loot); // consolidate loot before saving
         dummy=len(location[l]->loot);
         fwrite(&dummy,sizeof(int),1,h);
         for(int l2=0;l2<len(location[l]->loot);l2++)
         {
            std::string itemStr = location[l]->loot[l2]->showXml();
            int itemSize = len(itemStr);

            fwrite(&itemSize,sizeof(int),1,h);
            fwrite(itemStr.c_str(),itemSize,1,h);
         }
         dummy=len(location[l]->changes);
         fwrite(&dummy,sizeof(int),1,h);
         for(int l2=0;l2<len(location[l]->changes);l2++)
            fwrite(&location[l]->changes[l2],sizeof(sitechangest),1,h);

         fwrite(location[l]->name,sizeof(char),LOCATION_NAMELEN,h);
         char savedLabel[LOCATION_SHORTNAMELEN];
         memcpy(savedLabel,location[l]->shortname,sizeof(savedLabel));
         savedLabel[sizeof(savedLabel)-1]=0;
         fwrite(savedLabel,sizeof(char),sizeof(savedLabel),h);
         fwrite(&location[l]->type,sizeof(char),1,h);
         fwrite(&location[l]->city,sizeof(int),1,h);
         fwrite(&location[l]->area,sizeof(int),1,h);
         fwrite(&location[l]->parent,sizeof(int),1,h);
         fwrite(&location[l]->id,sizeof(int),1,h);

         fwrite(&location[l]->renting,sizeof(int),1,h);
         fwrite(&location[l]->newrental,sizeof(char),1,h);
         fwrite(&location[l]->needcar,sizeof(char),1,h);
         fwrite(&location[l]->closed,sizeof(int),1,h);
         fwrite(&location[l]->hidden,sizeof(bool),1,h);
         fwrite(&location[l]->mapped,sizeof(bool),1,h);
         fwrite(&location[l]->upgradable,sizeof(bool),1,h);
         fwrite(&location[l]->highsecurity,sizeof(int),1,h);
         fwrite(&location[l]->siege,sizeof(siegest),1,h);
         fwrite(&location[l]->heat,sizeof(int),1,h);
         fwrite(&location[l]->heat_protection,sizeof(int),1,h);
         fwrite(&location[l]->compound_walls,sizeof(int),1,h);
         fwrite(&location[l]->compound_stores,sizeof(int),1,h);
          fwrite(&location[l]->front_business,sizeof(char),1,h);
          fwrite(&location[l]->army_controller,sizeof(int),1,h);
         fwrite(location[l]->front_name,sizeof(char),LOCATION_NAMELEN,h);
         fwrite(location[l]->front_shortname,sizeof(char),LOCATION_SHORTNAMELEN,h);
         fwrite(&location[l]->haveflag,sizeof(bool),1,h);

         fwrite(location[l]->mapseed,sizeof(unsigned long),RNG_SIZE,h);
      }

      //VEHICLES
      dummy=len(vehicle);
      fwrite(&dummy,sizeof(int),1,h);
      for(l=0;l<len(vehicle);l++)
      {
         std::string vehicleStr = vehicle[l]->showXml();
         int vehicleSize = len(vehicleStr);

         fwrite(&vehicleSize,sizeof(int),1,h);
         fwrite(vehicleStr.c_str(),vehicleSize,1,h);
      }

      //POOL
      dummy=len(pool);
      fwrite(&dummy,sizeof(int),1,h);
      for(int pl=0;pl<len(pool);pl++)
      {
         std::string creatureStr = pool[pl]->showXml();
         int creatureSize = len(creatureStr);

         fwrite(&creatureSize,sizeof(int),1,h);
         fwrite(creatureStr.c_str(),creatureSize,1,h);
         //fwrite(pool[pl],sizeof(Creature),1,h);
         //write extra interrogation data if applicable
         if(pool[pl]->align==-1 && pool[pl]->alive)
         {
            interrogation* &intr = pool[pl]->activity.intr();
            fwrite(intr->techniques,sizeof(bool[6]),1,h);
            fwrite(&intr->druguse,sizeof(int),1,h);

            //deep write rapport map
            int size = len(intr->rapport);
            fwrite(&size,sizeof(int),1,h);
            for(map<long,float_zero>::iterator i=intr->rapport.begin();i!=intr->rapport.end();i++)
            {
               fwrite(&i->first,sizeof(long),1,h);
               fwrite(&i->second,sizeof(float_zero),1,h);
            }
         }
      }

      //Unique Creatures
      {
         std::string uniquecreaturesStr = uniqueCreatures.showXml();
         int uniquecreaturesSize = len(uniquecreaturesStr);

         fwrite(&uniquecreaturesSize,sizeof(int),1,h);
         fwrite(uniquecreaturesStr.c_str(),uniquecreaturesSize,1,h);
         //fwrite(&uniqueCreatures,sizeof(UniqueCreatures),1,h);
      }

      //SQUADS
      dummy=len(squad);
      fwrite(&dummy,sizeof(int),1,h);
      for(int sq=0;sq<len(squad);sq++)
      {
         fwrite(squad[sq]->name,sizeof(char),SQUAD_NAMELEN,h);
         fwrite(&squad[sq]->activity,sizeof(activityst),1,h);
         fwrite(&squad[sq]->id,sizeof(int),1,h);

         for(int pos=0;pos<6;pos++)
         {
            dummy_b=squad[sq]->squad[pos];
            fwrite(&dummy_b,sizeof(bool),1,h);
            if(dummy_b)
               fwrite(&squad[sq]->squad[pos]->id,sizeof(int),1,h);
         }

         consolidateloot(squad[sq]->loot); // consolidate loot before saving
         dummy=len(squad[sq]->loot);
         fwrite(&dummy,sizeof(int),1,h);
         for(int l2=0;l2<len(squad[sq]->loot);l2++)
         {
            std::string itemStr = squad[sq]->loot[l2]->showXml();
            int itemSize = len(itemStr);

            fwrite(&itemSize,sizeof(int),1,h);
            fwrite(itemStr.c_str(),itemSize,1,h);
         }
      }

      dummy_b=activesquad;
      fwrite(&dummy_b,sizeof(bool),1,h);
      if(dummy_b)
         fwrite(&activesquad->id,sizeof(int),1,h);

      //DATES
      dummy=len(date);
      fwrite(&dummy,sizeof(int),1,h);
      for(int dt=0;dt<len(date);dt++)
      {
         fwrite(&date[dt]->mac_id,sizeof(long),1,h);
         fwrite(&date[dt]->timeleft,sizeof(short),1,h);
         fwrite(&date[dt]->city,sizeof(int),1,h);

         dummy=len(date[dt]->date);
         fwrite(&dummy,sizeof(int),1,h);
         for(int dt2=0;dt2<len(date[dt]->date);dt2++)
         {
            std::string creatureStr = date[dt]->date[dt2]->showXml();
            int creatureSize = len(creatureStr);

            fwrite(&creatureSize,sizeof(int),1,h);
            fwrite(creatureStr.c_str(),creatureSize,1,h);
            //fwrite(date[dt]->date[dt2],sizeof(Creature),1,h);
         }
      }

      //RECRUITS
      dummy=len(recruit);
      fwrite(&dummy,sizeof(int),1,h);
      for(int rt=0;rt<len(recruit);rt++)
      {
         fwrite(&recruit[rt]->recruiter_id,sizeof(long),1,h);
         fwrite(&recruit[rt]->timeleft,sizeof(short),1,h);
         fwrite(&recruit[rt]->level,sizeof(char),1,h);
         fwrite(&recruit[rt]->eagerness1,sizeof(char),1,h);
         fwrite(&recruit[rt]->task,sizeof(char),1,h);

         std::string creatureStr = recruit[rt]->recruit->showXml();
         int creatureSize = len(creatureStr);

         fwrite(&creatureSize,sizeof(int),1,h);
         fwrite(creatureStr.c_str(),creatureSize,1,h);
         //fwrite(recruit[rt]->recruit,sizeof(Creature),1,h);
      }

      //NEWS STORIES
      dummy=len(newsstory);
      fwrite(&dummy,sizeof(int),1,h);
      for(int ns=0;ns<len(newsstory);ns++)
      {
         fwrite(&newsstory[ns]->type,sizeof(short),1,h);
         fwrite(&newsstory[ns]->view,sizeof(short),1,h);
          
          fwrite(&newsstory[ns]->politics_level,sizeof(int),1,h);
          fwrite(&newsstory[ns]->violence_level,sizeof(int),1,h);
          fwrite(&newsstory[ns]->godeeplong,sizeof(short),1,h);
          
         fwrite(&newsstory[ns]->loc,sizeof(long),1,h);
         fwrite(&newsstory[ns]->priority,sizeof(long),1,h);
         fwrite(&newsstory[ns]->page,sizeof(long),1,h);
         fwrite(&newsstory[ns]->guardianpage,sizeof(long),1,h);
         fwrite(&newsstory[ns]->positive,sizeof(char),1,h);
         fwrite(&newsstory[ns]->siegetype,sizeof(short),1,h);
         
         fwrite(&newsstory[ns]->deathtype, sizeof(int), 1, h);
         fwrite(&newsstory[ns]->leadersex, sizeof(int), 1, h);
          fwrite(&newsstory[ns]->LeaderName, sizeof(char), 100, h);
          fwrite(&newsstory[ns]->AttackerArmyName, sizeof(char), 100, h);
          fwrite(&newsstory[ns]->DefenderArmyName, sizeof(char), 100, h);

         dummy_b=newsstory[ns]->cr;
         fwrite(&dummy_b,sizeof(bool),1,h);
         if(dummy_b)
            fwrite(&newsstory[ns]->cr->id,sizeof(long),1,h);

         dummy=len(newsstory[ns]->crime);
         fwrite(&dummy,sizeof(int),1,h);
         for(int dt2=0;dt2<len(newsstory[ns]->crime);dt2++)
            fwrite(&newsstory[ns]->crime[dt2],sizeof(int),1,h);
      }

      // Liberal Media
      fwrite(public_interest,sizeof(public_interest),1,h);
      fwrite(background_liberal_influence,sizeof(background_liberal_influence),1,h);

      // Site mode options
      fwrite(&encounterwarnings,sizeof(bool),1,h);
      bool musicenabled=music.isEnabled();
      fwrite(&musicenabled,sizeof(bool),1,h);
      
      //Children
      int childnumber = children.size();
      fwrite(&childnumber, sizeof(int), 1, h);
      for (int c = 0; c < childnumber; c++)
      {
         fwrite(&children[c]->sire, sizeof(int), 1, h);
         fwrite(&children[c]->bearer, sizeof(int), 1, h);
         fwrite(&children[c]->gestation, sizeof(int), 1, h);
         fwrite(&children[c]->birthday_day, sizeof(int), 1, h);
         fwrite(&children[c]->birthday_month, sizeof(int), 1, h);
         fwrite(&children[c]->age, sizeof(int), 1, h);
         for (int i = 0; i < ATTNUM; i++)
            fwrite(&children[c]->naturalattributes[i], sizeof(int), 1, h);
      }
      
      //Movies
      int movienumber = films.size();
      fwrite(&movienumber, sizeof(int), 1, h);
      for (int f = 0; f < movienumber; f++)
      {
         fwrite(&films[f]->identifier, sizeof(int), 1, h);
         fwrite(&films[f]->releasestage, sizeof(int), 1, h);
         fwrite(&films[f]->genre, sizeof(int), 1, h);
         fwrite(&films[f]->protagonistview, sizeof(int), 1, h);
         fwrite(&films[f]->antagonistview, sizeof(int), 1, h);
         fwrite(&films[f]->initialpublicopinion, sizeof(int), 1, h);
         fwrite(&films[f]->inspirationalignment, sizeof(int), 1, h);
         fwrite(&films[f]->liberalscriptediting, sizeof(int), 1, h);
         fwrite(&films[f]->directorid, sizeof(int), 1, h);
         fwrite(&films[f]->leadid, sizeof(int), 1, h);
         fwrite(&films[f]->budget, sizeof(int), 1, h);
         fwrite(&films[f]->impactalignment, sizeof(int), 1, h);
         fwrite(&films[f]->impactquality, sizeof(int), 1, h);
         fwrite(films[f]->Origin_Description, sizeof(char), MOVIE_DESCRIPTIONLENGTH, h);
      }
      
      // Movie characters
      int moviecharacternumber = movieactors.size();
      fwrite(&moviecharacternumber, sizeof(int), 1, h); //Number of characters in the game
      for (int c = 0; c < moviecharacternumber; c++)
      {
         // A movie name occupies 40 bytes. Pad its unused tail with zeros
         // instead of persisting unrelated bytes from earlier allocations.
         char name[CREATURE_NAMELEN];
         strncpy(name, movieactors[c]->Name, sizeof(name));
         fwrite(name, sizeof(char), sizeof(name), h);
         fwrite(&movieactors[c]->alignment, sizeof(int), 1, h);
         fwrite(&movieactors[c]->issue, sizeof(int), 1, h);
         fwrite(&movieactors[c]->gender, sizeof(int), 1, h);
         fwrite(&movieactors[c]->alive, sizeof(int), 1, h);
         fwrite(&movieactors[c]->preferredrole, sizeof(int), 1, h);
         fwrite(&movieactors[c]->genre, sizeof(int), 1, h);
         fwrite(&movieactors[c]->lover, sizeof(int), 1, h);
      }
      
      //Lobbies
      int lobbynumber = lobbies.size();
      fwrite(&lobbynumber, sizeof(int), 1, h);
      for (int l = 0; l < lobbynumber; l++)
      {
         fwrite(&lobbies[l]->LobbyName, sizeof(char), CREATURE_NAMELEN, h);
         fwrite(&lobbies[l]->LobbyCreatures, sizeof(int), CREATURENUM, h);
         fwrite(&lobbies[l]->LobbyLocations, sizeof(int), SITENUM, h);
         fwrite(&lobbies[l]->LobbyLaws, sizeof(int), LAWNUM, h);
         fwrite(&lobbies[l]->spectrum, sizeof(int), 1, h);
         fwrite(&lobbies[l]->alignment_max_liberal, sizeof(int), 1, h);
         fwrite(&lobbies[l]->alignment_max_conservative, sizeof(int), 1, h);
         fwrite(&lobbies[l]->alignment_current, sizeof(int), 1, h);
         fwrite(&lobbies[l]->influence, sizeof(int), 1, h);
      }
      
       
       fwrite(&global_difficulty_counter, sizeof(int), 1, h);
       fwrite(&civilwarcherry, sizeof(int), 1, h);
       fwrite(&global_violence_counter, sizeof(int), 1, h);
       fwrite(&global_violence_threshold, sizeof(int), 1, h);
      
      
       
       int armynumber = revolutionary_armies.size();
       int armylobbies = 0;
       fwrite(&armynumber, sizeof(int), 1, h);
       for (int a = 0; a < armynumber; a++)
       {
           fwrite(&revolutionary_armies[a]->Name, sizeof(char), CREATURE_NAMELEN, h);
           fwrite(&revolutionary_armies[a]->Laws, sizeof(int), LAWNUM, h);
           fwrite(&revolutionary_armies[a]->Creatures, sizeof(int), CREATURENUM, h);
           fwrite(&revolutionary_armies[a]->MovieViews, sizeof(int), VIEWNUM, h);
           fwrite(&revolutionary_armies[a]->MissionSkills, sizeof(int), SKILLNUM, h);
           
           armylobbies = revolutionary_armies[a]->Lobbies.size();
           fwrite(&armylobbies, sizeof(int), 1, h);
           for (int l = 0; l < armylobbies; l++)
           {
               const auto& use = revolutionary_armies[a]->Lobbies[l];
               fwrite(&use.lobbyid, sizeof(int), 1, h);
               fwrite(&use.direction, sizeof(int), 1, h);
           }
           
           fwrite(&revolutionary_armies[a]->lcs_alignment, sizeof(int), 1, h);
           fwrite(&revolutionary_armies[a]->ccs_alignment, sizeof(int), 1, h);
           fwrite(&revolutionary_armies[a]->church_alignment, sizeof(int), 1, h);
           fwrite(&revolutionary_armies[a]->cia_alignment, sizeof(int), 1, h);
           fwrite(&revolutionary_armies[a]->corp_alignment, sizeof(int), 1, h);
           fwrite(&revolutionary_armies[a]->firemen_alignment, sizeof(int), 1, h);
           fwrite(&revolutionary_armies[a]->gang_alignment, sizeof(int), 1, h);
           fwrite(&revolutionary_armies[a]->amradio_alignment, sizeof(int), 1, h);
           fwrite(&revolutionary_armies[a]->cablenews_alignment, sizeof(int), 1, h);
           fwrite(&revolutionary_armies[a]->ica_alignment, sizeof(int), 1, h);
           fwrite(&revolutionary_armies[a]->mafia_alignment, sizeof(int), 1, h);
           fwrite(&revolutionary_armies[a]->police_alignment, sizeof(int), 1, h);
           fwrite(&revolutionary_armies[a]->deathsquad_alignment, sizeof(int), 1, h);
           fwrite(&revolutionary_armies[a]->superhero_alignment, sizeof(int), 1, h);
           fwrite(&revolutionary_armies[a]->supercrook_alignment, sizeof(int), 1, h);
           fwrite(&revolutionary_armies[a]->supervillain_alignment, sizeof(int), 1, h);
           fwrite(&revolutionary_armies[a]->sportsteam_alignment, sizeof(int), 1, h);
           fwrite(&revolutionary_armies[a]->tv_alignment, sizeof(int), 1, h);
           fwrite(&revolutionary_armies[a]->murderer_alignment, sizeof(int), 1, h);
           fwrite(&revolutionary_armies[a]->strength, sizeof(int), 1, h);
           fwrite(&revolutionary_armies[a]->mapcoverage, sizeof(int), 1, h);
       }

      
      if (fflush(h) != 0 || ferror(h))
      {
         LCSCloseFile(h);
         save_failure("The game could not finish writing the campaign.");
      }
      LCSCloseFile(h);
      checkpoint_campaign();
   }
   else save_failure("The campaign file could not be opened for writing.");
}


/* Used by load() to create items of the correct class. */
Item* create_item(const std::string& inputXml)
{
   Item* it = NULL;
   CMarkup xml;
   xml.SetDoc(inputXml);
   xml.FindElem();
   string itemclass = xml.GetTagName();
   if (itemclass == "clip")
      it = new Clip(inputXml);
   else if (itemclass == "weapon")
      it = new Weapon(inputXml);
   else if (itemclass == "armor")
      it = new Armor(inputXml);
   else if (itemclass == "loot")
      it = new Loot(inputXml);
   else if (itemclass == "money")
      it = new Money(inputXml);

   return it;
}

/* loads the game from saveTV3.0.dat */
char load()
{
   //LOAD FILE
   int loadversion;
   int l;
   bool dummy_b;
   int dummy;
   long dummy_l;
   FILE *h;
    

   h=LCSOpenFile("saveTV3.0.dat", "rb", LCSIO_PRE_HOME);
   if(h!=NULL)
   {
      SaveReader input(h);
      input.read(&loadversion,sizeof(int),1);

      // Keep unsupported saves intact.
      if(loadversion < lowestloadversion || loadversion > version)
      {
         LCSCloseFile(h);

         save_failure("This campaign needs a different version of Terra Vitae.");
         return 0;
      }

      input.read(seed,sizeof(unsigned long),RNG_SIZE);

      input.read(&mode,sizeof(short),1);
      input.read(&wincondition,sizeof(short),1);
      input.read(&fieldskillrate,sizeof(short),1);
      input.read(&moviefrequency,sizeof(short),1);
      input.read(&moviedetails,sizeof(short),1);

      input.read(&day,sizeof(int),1);
      input.read(&month,sizeof(int),1);
      input.read(&year,sizeof(int),1);
      input.read(&execterm,sizeof(short),1);
      input.read(&presparty,sizeof(short),1);
      input.read(&amendnum,sizeof(int),1);

      input.read(&multipleCityMode,sizeof(bool),1);
       input.read(&termlimits,sizeof(bool),1);
       input.read(&reaganified,sizeof(bool),1);
       input.read(&stalinized,sizeof(bool),1);
      input.read(&deagle,sizeof(bool),1);
      input.read(&m249,sizeof(bool),1);
      input.read(&notermlimit,sizeof(bool),1);
      input.read(&nocourtpurge,sizeof(bool),1);
      input.read(&stalinmode,sizeof(bool),1);

      input.read(&stat_recruits,sizeof(int),1);
      input.read(&stat_dead,sizeof(int),1);
      input.read(&stat_kills,sizeof(int),1);
      input.read(&stat_kidnappings,sizeof(int),1);
      input.read(&stat_buys,sizeof(int),1);
      input.read(&stat_burns,sizeof(int),1);

      input.read(&endgamestate,sizeof(char),1);
      input.read(&ccsexposure,sizeof(char),1);
      input.read(&ccs_kills,sizeof(char),1);
      input.read(&necstate,sizeof(char),1);
      input.read(&nec_defeats,sizeof(char),SKILLNUM);
      input.read(&terra_vitae_health,sizeof(int),1);
      input.read(&terra_vitae_juice,sizeof(int),1);
      input.read(&wilderness_health,sizeof(int),1);
      input.read(&vivian_pines_spawned, sizeof(int),1);
      input.read(&supervillainsexposed, 3 * sizeof(int),1);

      input.read(&Vehicle::curcarid,sizeof(long),1);
      input.read(&curcreatureid,sizeof(long),1);
      input.read(&cursquadid,sizeof(long),1);
      input.read(&police_heat,sizeof(int),1);
      input.read(&offended_corps,sizeof(int),1);
      input.read(&offended_cia,sizeof(int),1);
      input.read(&offended_amradio,sizeof(int),1);
      input.read(&offended_cablenews,sizeof(int),1);
      input.read(&offended_firemen,sizeof(int),1);
      input.read(&offended_church,sizeof(int),1);
      input.read(&offended_superheroes,sizeof(int),1);
      input.read(&offended_supercriminals,sizeof(int),1);
      input.read(&offended_mafia,sizeof(int),1);
      input.read(&offended_gangs,sizeof(int),1);
      input.read(&offended_terravitae,sizeof(int),1);
      input.read(&offended_murderers,sizeof(int),1);
      input.read(&contracted_gangs,sizeof(int),1);
      input.read(&contracted_mafia,sizeof(int),1);
      input.read(&contracted_ica,sizeof(int),1);
      input.read(&engendered_terravitae,sizeof(int),1);
      input.read(&corps_versus_tv,sizeof(int),1);
      input.read(attorneyseed,sizeof(unsigned long),RNG_SIZE);
      //fread(&selectedsiege,sizeof(long),1,h);
      input.read(lcityname,sizeof(char),CITY_NAMELEN);
      input.read(&lcscherrybusted,sizeof(char),1);
      input.read(&ccscherrybusted,sizeof(char),1);

      input.read(slogan,sizeof(char),SLOGAN_LEN);
      input.read(&ledger,sizeof(class Ledger),1);
      input.read(&party_status,sizeof(short),1);

      input.read(attitude,sizeof(short),VIEWNUM);
      input.read(law,sizeof(short),LAWNUM);
      input.read(house,sizeof(short),HOUSENUM);
      input.read(senate,sizeof(short),SENATENUM);
      input.read(court,sizeof(short),COURTNUM);
      input.read(courtname,sizeof(char)*POLITICIAN_NAMELEN,COURTNUM);
      input.read(exec,sizeof(char),EXECNUM);
      input.read(execname,sizeof(char)*POLITICIAN_NAMELEN,EXECNUM);
      input.read(oldPresidentName,sizeof(char),POLITICIAN_NAMELEN);

      //LOCATIONS
      input.read(&dummy,sizeof(int),1);
      location.resize(input.count(dummy));
      for(l=0;l<len(location);l++)
      {
         location[l]=new Location;

         input.read(&dummy,sizeof(int),1);
         location[l]->loot.resize(input.count(dummy));
         for(int l2=0;l2<len(location[l]->loot);l2++)
         {
            auto vec = input.xml();

            Item* it = create_item(&vec[0]);
            if (!it) save_failure("Unknown item in saved location inventory.");
            location[l]->loot[l2] = it;
         }
         //Remove items of unknown type.
         for(int l2=len(location[l]->loot)-1; l2>=0; l2--)
         {
            bool del = false;
            if(location[l]->loot[l2]->is_loot())
               del = (getloottype(location[l]->loot[l2]->get_itemtypename()) == -1);
            else if(location[l]->loot[l2]->is_clip())
               del = (getcliptype(location[l]->loot[l2]->get_itemtypename()) == -1);
            else if(location[l]->loot[l2]->is_weapon())
               del = (getweapontype(location[l]->loot[l2]->get_itemtypename()) == -1);
            else if(location[l]->loot[l2]->is_armor())
               del = (getarmortype(location[l]->loot[l2]->get_itemtypename()) == -1);

            if(del)
            {
               addstr("Item type ");
               addstr(location[l]->loot[l2]->get_itemtypename());
               addstr(" does not exist. Deleting item.");
               delete_and_remove(location[l]->loot,l2);
            }
         }
         consolidateloot(location[l]->loot); // consolidate loot after loading

         input.read(&dummy,sizeof(int),1);
         location[l]->changes.resize(input.count(dummy));
         for(int l2=0;l2<len(location[l]->changes);l2++)
            input.read(&location[l]->changes[l2],sizeof(sitechangest),1);

         input.read(location[l]->name,sizeof(char),LOCATION_NAMELEN);
         input.read(location[l]->shortname,sizeof(char),LOCATION_SHORTNAMELEN);
         input.read(&location[l]->type,sizeof(char),1);
         input.read(&location[l]->city,sizeof(int),1);
         input.read(&location[l]->area,sizeof(int),1);
         input.read(&location[l]->parent,sizeof(int),1);
         input.read(&location[l]->id,sizeof(int),1);
         restoreLocationLabel(*location[l], l);

         input.read(&location[l]->renting,sizeof(int),1);
         input.read(&location[l]->newrental,sizeof(char),1);
         input.read(&location[l]->needcar,sizeof(char),1);
         input.read(&location[l]->closed,sizeof(int),1);
         input.read(&location[l]->hidden,sizeof(bool),1);
         input.read(&location[l]->mapped,sizeof(bool),1);
         input.read(&location[l]->upgradable,sizeof(bool),1);
         input.read(&location[l]->highsecurity,sizeof(int),1);
         input.read(&location[l]->siege,sizeof(siegest),1);
         input.read(&location[l]->heat,sizeof(int),1);
         input.read(&location[l]->heat_protection,sizeof(int),1);
         input.read(&location[l]->compound_walls,sizeof(int),1);
         input.read(&location[l]->compound_stores,sizeof(int),1);
          input.read(&location[l]->front_business,sizeof(char),1);
          input.read(&location[l]->army_controller,sizeof(int),1);
         input.read(location[l]->front_name,sizeof(char),LOCATION_NAMELEN);
         input.read(location[l]->front_shortname,sizeof(char),LOCATION_SHORTNAMELEN);
         input.read(&location[l]->haveflag,sizeof(bool),1);

         input.read(location[l]->mapseed,sizeof(unsigned long),RNG_SIZE);
      }

      //VEHICLES
      input.read(&dummy,sizeof(int),1);
      vehicle.resize(input.count(dummy));
      for(l=0;l<len(vehicle);l++)
      {
         auto vec = input.xml();
         vehicle[l] = new Vehicle (&vec[0]);
      }

      //POOL
      input.read(&dummy,sizeof(int),1);
      pool.resize(input.count(dummy));
      for(int pl=0;pl<len(pool);pl++)
      {
         auto vec = input.xml();
         pool[pl] = new Creature(&vec[0]);
         //pool[pl]=new Creature;
         //fread(pool[pl],sizeof(Creature),1,h);
         //read extra interrogation data if applicable
         if(pool[pl]->align==-1 && pool[pl]->alive)
         {
            interrogation* &intr = pool[pl]->activity.intr();
            intr = new interrogation;
            input.read(intr->techniques,sizeof(bool[6]),1);
            input.read(&intr->druguse,sizeof(int),1);

            intr->rapport.clear();
            int size;
            input.read(&size,sizeof(int),1);
            input.count(size);
            for(int i=0;i<size;i++)
            {
               long id;
               float_zero value;
               input.read(&id,sizeof(long),1);
               input.read(&value,sizeof(float_zero),1);
               intr->rapport[id]=value;
            }
         }
         /*
         //read equipment
         vector<Item*> dump; //Used to catch invalid pointers from creature so they aren't deleted.
         pool[pl]->drop_weapon(&dump);
         pool[pl]->strip(&dump);
         pool[pl]->clips = deque<Clip*>();
         pool[pl]->extra_throwing_weapons = deque<Weapon*>();
         int itemLen;
         fread(&itemLen, sizeof(int), 1, h);
         if(itemLen != 0)
         {
            vector<char> vec = vector<char>(itemLen + 1);
            fread(&vec[0], itemLen, 1, h);
            vec[itemLen] = '\0';

            Weapon w(&vec[0]);
            if(getweapontype(w.get_itemtypename())!=-1) //Check it is a valid weapon type.
               pool[pl]->give_weapon(w,&dump);
         }
         //pool[pl]->clips.clear();
         fread(&dummy,sizeof(int),1,h);
         for(int nc=0; nc<dummy; nc++)
         {
            fread(&itemLen, sizeof(itemLen), 1, h);
            vector<char> vec = vector<char>(itemLen + 1);
            fread(&vec[0], itemLen, 1, h);
            vec[itemLen] = '\0';

            Clip c(&vec[0]);
            if(getcliptype(c.get_itemtypename())!=-1) //Check it is a valid clip type.
               pool[pl]->take_clips(c,len(c));
         }
         //pool[pl]->extra_throwing_weapons.clear();
         fread(&dummy,sizeof(int),1,h);
         for(int ne=0; ne<dummy; ne++)
         {
            fread(&itemLen, sizeof(itemLen), 1, h);
            vector<char> vec = vector<char>(itemLen + 1);
            fread(&vec[0], itemLen, 1, h);
            vec[itemLen] = '\0';

            Weapon w(&vec[0]);
            if(getweapontype(w.get_itemtypename())!=-1) //Check it is a valid weapon type.
               pool[pl]->give_weapon(w,NULL);
         }
         fread(&itemLen, sizeof(itemLen), 1, h);
         if(itemLen != 0)
         {
            vector<char> vec = vector<char>(itemLen + 1);
            fread(&vec[0], itemLen, 1, h);
            vec[itemLen] = '\0';

            Armor a(&vec[0]);
            if(getarmortype(a.get_itemtypename())!=-1) //Check it is a valid armor type.
               pool[pl]->give_armor(a,&dump);
         }*/
      }

      //Unique Creatures
      {
         auto vec = input.xml();
         uniqueCreatures = UniqueCreatures(&vec[0]);
         //fread(&uniqueCreatures,sizeof(UniqueCreatures),1,h);
      }

      // Index the restored roster only after all members have loaded.
      // Legacy saves may contain duplicate IDs. Preserve the old first
      // match for news stories and the last match for squad membership.
      struct Matches { Creature* first = nullptr; Creature* last = nullptr; };
      std::unordered_map<long, Matches> members;
      members.reserve(pool.size());
      for (Creature* person : pool)
      {
         Matches& entry = members[person->id];
         if (!entry.first) entry.first = person;
         entry.last = person;
      }

      //SQUADS
      input.read(&dummy,sizeof(int),1);
      squad.resize(input.count(dummy));
      for(int sq=0;sq<len(squad);sq++)
      {
         squad[sq]=new squadst;

         input.read(squad[sq]->name,sizeof(char),SQUAD_NAMELEN);
         input.read(&squad[sq]->activity,sizeof(activityst),1);
         input.read(&squad[sq]->id,sizeof(int),1);

         for(int pos=0;pos<6;pos++)
         {
            //REBUILD SQUAD FROM POOL
            squad[sq]->squad[pos]=NULL;
            input.read(&dummy_b,sizeof(bool),1);
            if(dummy_b)
            {
               int dummy_i;
               input.read(&dummy_i,sizeof(int),1);
               const auto member = members.find(dummy_i);
               if (member != members.end())
                  squad[sq]->squad[pos] = member->second.last;
            }
         }

         input.read(&dummy,sizeof(int),1);
         squad[sq]->loot.resize(input.count(dummy));
         for(int l2=0;l2<len(squad[sq]->loot);l2++)
         {
            auto vec = input.xml();

            Item* it = create_item(&vec[0]);
            if (!it) save_failure("Unknown item in saved squad inventory.");
            squad[sq]->loot[l2] = it;
         }
         //Remove items of unknown type.
         for(int l2=len(squad[sq]->loot)-1; l2>=0; l2--)
         {
            bool del = false;
            if(squad[sq]->loot[l2]->is_loot())
               del = (getloottype(squad[sq]->loot[l2]->get_itemtypename()) == -1);
            else if(squad[sq]->loot[l2]->is_clip())
               del = (getcliptype(squad[sq]->loot[l2]->get_itemtypename()) == -1);
            else if(squad[sq]->loot[l2]->is_weapon())
               del = (getweapontype(squad[sq]->loot[l2]->get_itemtypename()) == -1);
            else if(squad[sq]->loot[l2]->is_armor())
               del = (getarmortype(squad[sq]->loot[l2]->get_itemtypename()) == -1);

            if(del)
            {
               addstr("Item type ");
               addstr(squad[sq]->loot[l2]->get_itemtypename());
               addstr(" does not exist. Deleting item.");
               delete_and_remove(squad[sq]->loot,l2);
            }
         }
         consolidateloot(squad[sq]->loot); // consolidate loot after loading
      }

      activesquad=NULL;
      input.read(&dummy_b,sizeof(bool),1);
      if(dummy_b)
      {
         int dummy_i;
         input.read(&dummy_i,sizeof(int),1);
         for(int sq=0;sq<len(squad);sq++)
            if(squad[sq]->id==dummy_i)
            {
               activesquad=squad[sq];
               break;
            }
      }

      //DATES
      input.read(&dummy,sizeof(int),1);
      date.resize(input.count(dummy));
      for(int dt=0;dt<len(date);dt++)
      {
         date[dt]=new datest;

         input.read(&date[dt]->mac_id,sizeof(long),1);
         input.read(&date[dt]->timeleft,sizeof(short),1);
         input.read(&date[dt]->city,sizeof(int),1);

         input.read(&dummy,sizeof(int),1);
         date[dt]->date.resize(input.count(dummy));
         for(int dt2=0;dt2<len(date[dt]->date);dt2++)
         {
            auto vec = input.xml();
            date[dt]->date[dt2] = new Creature(&vec[0]);

            //date[dt]->date[dt2]=new Creature;
            //fread(date[dt]->date[dt2],sizeof(Creature),1,h);
         }
      }

      //RECRUITS
      input.read(&dummy,sizeof(int),1);
      recruit.resize(input.count(dummy));
      for(int rt=0;rt<len(recruit);rt++)
      {
         recruit[rt]=new recruitst;
         input.read(&recruit[rt]->recruiter_id,sizeof(long),1);
         input.read(&recruit[rt]->timeleft,sizeof(short),1);
         input.read(&recruit[rt]->level,sizeof(char),1);
         input.read(&recruit[rt]->eagerness1,sizeof(char),1);
         input.read(&recruit[rt]->task,sizeof(char),1);

         auto vec = input.xml();
         recruit[rt]->recruit = new Creature(&vec[0]);
         //recruit[rt]->recruit = new Creature;
         //fread(recruit[rt]->recruit,sizeof(Creature),1,h);
      }

      //NEWS STORIES
      input.read(&dummy,sizeof(int),1);
      newsstory.resize(input.count(dummy));
      for(int ns=0;ns<len(newsstory);ns++)
      {
         newsstory[ns]=new newsstoryst;

         input.read(&newsstory[ns]->type,sizeof(short),1);
         input.read(&newsstory[ns]->view,sizeof(short),1);
          
          input.read(&newsstory[ns]->politics_level,sizeof(int),1);
          input.read(&newsstory[ns]->violence_level,sizeof(int),1);
          input.read(&newsstory[ns]->godeeplong,sizeof(short),1);
          
         input.read(&newsstory[ns]->loc,sizeof(long),1);
         input.read(&newsstory[ns]->priority,sizeof(long),1);
         input.read(&newsstory[ns]->page,sizeof(long),1);
         input.read(&newsstory[ns]->guardianpage,sizeof(long),1);
         input.read(&newsstory[ns]->positive,sizeof(char),1);
         input.read(&newsstory[ns]->siegetype,sizeof(short),1);
         
         input.read(&newsstory[ns]->deathtype, sizeof(int), 1);
         input.read(&newsstory[ns]->leadersex, sizeof(int), 1);
          input.read(&newsstory[ns]->LeaderName, sizeof(char), 100);
          input.read(&newsstory[ns]->AttackerArmyName, sizeof(char), 100);
          input.read(&newsstory[ns]->DefenderArmyName, sizeof(char), 100);

         // Old pending battle reports contained arbitrary data in fields
         // unused by army_combat. Keep the outcome, territory and both names.
         // setpriority and the newspaper assign their own pages on publication.
         newsstoryst& story = *newsstory[ns];
         if (story.type == NEWSSTORY_CIVILWAR_BATTLE)
         {
            story.view = story.godeeplong = story.siegetype = 0;
            story.priority = story.page = story.guardianpage = 0;
            story.deathtype = story.leadersex = 0;
            memset(story.LeaderName, 0, sizeof(story.LeaderName));
            for (auto name : {&story.AttackerArmyName, &story.DefenderArmyName})
            {
               auto end = std::find(*name, *name + sizeof(*name), '\0');
               std::fill(end, *name + sizeof(*name), '\0');
            }
         }

         newsstory[ns]->cr=NULL;
         input.read(&dummy_b,sizeof(bool),1);
         if(dummy_b)
         {
            input.read(&dummy_l,sizeof(long),1);
            const auto member = members.find(dummy_l);
            if (member != members.end())
               newsstory[ns]->cr = member->second.first;
         }

         input.read(&dummy,sizeof(int),1);
         newsstory[ns]->crime.resize(input.count(dummy));
         for(int dt2=0;dt2<len(newsstory[ns]->crime);dt2++)
            input.read(&newsstory[ns]->crime[dt2],sizeof(int),1);
      }

      // Liberal Media
      input.read(public_interest,sizeof(public_interest),1);
      input.read(background_liberal_influence,sizeof(background_liberal_influence),1);

      // Site mode options
      input.read(&encounterwarnings,sizeof(bool),1);
      bool musicenabled;
      input.read(&musicenabled,sizeof(bool),1);
      music.enableIf(musicenabled);
      
      //Children
      input.read(&dummy, sizeof(int), 1);
      children.resize(input.count(dummy));
      for (int c = 0; c < len(children); c++)
      {
         children[c] = new Child;
         
         input.read(&children[c]->sire, sizeof(int), 1);
         input.read(&children[c]->bearer, sizeof(int), 1);
         input.read(&children[c]->gestation, sizeof(int), 1);
         input.read(&children[c]->birthday_day, sizeof(int), 1);
         input.read(&children[c]->birthday_month, sizeof(int), 1);
         input.read(&children[c]->age, sizeof(int), 1);
         for (int i = 0; i < ATTNUM; i++)
            input.read(&children[c]->naturalattributes[i], sizeof(int), 1);
      }
      
      //Movies
      input.read(&dummy, sizeof(int), 1);
      films.resize(input.count(dummy));
      for (int f = 0; f < len(films); f++)
      {
         films[f] = new Movie;
         
         input.read(&films[f]->identifier, sizeof(int), 1);
         input.read(&films[f]->releasestage, sizeof(int), 1);
         input.read(&films[f]->genre, sizeof(int), 1);
         input.read(&films[f]->protagonistview, sizeof(int), 1);
         input.read(&films[f]->antagonistview, sizeof(int), 1);
         input.read(&films[f]->initialpublicopinion, sizeof(int), 1);
         input.read(&films[f]->inspirationalignment, sizeof(int), 1);
         input.read(&films[f]->liberalscriptediting, sizeof(int), 1);
         input.read(&films[f]->directorid, sizeof(int), 1);
         input.read(&films[f]->leadid, sizeof(int), 1);
         input.read(&films[f]->budget, sizeof(int), 1);
         input.read(&films[f]->impactalignment, sizeof(int), 1);
         input.read(&films[f]->impactquality, sizeof(int), 1);
         input.read(films[f]->Origin_Description, sizeof(char), MOVIE_DESCRIPTIONLENGTH);
      }
      
      //Movie characters
      input.read(&dummy, sizeof(int), 1);
      movieactors.resize(input.count(dummy));
      for (int c = 0; c < len(movieactors); c++)
      {
         movieactors[c] = new Moviecharacter;
         
         input.read(&movieactors[c]->Name, sizeof(char), CREATURE_NAMELEN);
         input.read(&movieactors[c]->alignment, sizeof(int), 1);
         input.read(&movieactors[c]->issue, sizeof(int), 1);
         input.read(&movieactors[c]->gender, sizeof(int), 1);
         input.read(&movieactors[c]->alive, sizeof(int), 1);
         input.read(&movieactors[c]->preferredrole, sizeof(int), 1);
         input.read(&movieactors[c]->genre, sizeof(int), 1);
         input.read(&movieactors[c]->lover, sizeof(int), 1);
      }
      
      //Lobbies
      input.read(&dummy, sizeof(int), 1);
      lobbies.resize(input.count(dummy));
      for (int l = 0; l < len(lobbies); l++)
      {
         lobbies[l] = new Lobby;
         
         input.read(&lobbies[l]->LobbyName, sizeof(char), CREATURE_NAMELEN);
         input.read(&lobbies[l]->LobbyCreatures, sizeof(int), CREATURENUM);
         input.read(&lobbies[l]->LobbyLocations, sizeof(int), SITENUM);
         input.read(&lobbies[l]->LobbyLaws, sizeof(int), LAWNUM);
         input.read(&lobbies[l]->spectrum, sizeof(int), 1);
         input.read(&lobbies[l]->alignment_max_liberal, sizeof(int), 1);
         input.read(&lobbies[l]->alignment_max_conservative, sizeof(int), 1);
         input.read(&lobbies[l]->alignment_current, sizeof(int), 1);
         input.read(&lobbies[l]->influence, sizeof(int), 1);
      }
      
       
       input.read(&global_difficulty_counter, sizeof(int), 1);
       input.read(&civilwarcherry, sizeof(int), 1);
       input.read(&global_violence_counter, sizeof(int), 1);
       input.read(&global_violence_threshold, sizeof(int), 1);
       
       input.read(&dummy, sizeof(int), 1);
       revolutionary_armies.resize(input.count(dummy));
       for (int a = 0; a < len(revolutionary_armies); a++)
       {
           revolutionary_armies[a] = new RevolutionaryArmy{};
           
           input.read(&revolutionary_armies[a]->Name, sizeof(char), CREATURE_NAMELEN);
           input.read(&revolutionary_armies[a]->Laws, sizeof(int), LAWNUM);
           input.read(&revolutionary_armies[a]->Creatures, sizeof(int), CREATURENUM);
           input.read(&revolutionary_armies[a]->MovieViews, sizeof(int), VIEWNUM);
           input.read(&revolutionary_armies[a]->MissionSkills, sizeof(int), SKILLNUM);
           
           input.read(&dummy, sizeof(int), 1);
           bool valid = true;
           auto& army = *revolutionary_armies[a];
           army.Lobbies.resize(input.count(dummy));
           for (auto& use : army.Lobbies)
           {
               input.read(&use.lobbyid, sizeof(int), 1);
               input.read(&use.direction, sizeof(int), 1);
               valid = valid && validArmyLobby(use);
           }
           if (!valid && !recoverArmyLobbies(army))
           {
               LCSCloseFile(h);
               save_failure("Cannot recover army lobbies. Restore the matching army data.");
           }

           input.read(&revolutionary_armies[a]->lcs_alignment, sizeof(int), 1);
           input.read(&revolutionary_armies[a]->ccs_alignment, sizeof(int), 1);
           input.read(&revolutionary_armies[a]->church_alignment, sizeof(int), 1);
           input.read(&revolutionary_armies[a]->cia_alignment, sizeof(int), 1);
           input.read(&revolutionary_armies[a]->corp_alignment, sizeof(int), 1);
           input.read(&revolutionary_armies[a]->firemen_alignment, sizeof(int), 1);
           input.read(&revolutionary_armies[a]->gang_alignment, sizeof(int), 1);
           input.read(&revolutionary_armies[a]->amradio_alignment, sizeof(int), 1);
           input.read(&revolutionary_armies[a]->cablenews_alignment, sizeof(int), 1);
           input.read(&revolutionary_armies[a]->ica_alignment, sizeof(int), 1);
           input.read(&revolutionary_armies[a]->mafia_alignment, sizeof(int), 1);
           input.read(&revolutionary_armies[a]->police_alignment, sizeof(int), 1);
           input.read(&revolutionary_armies[a]->deathsquad_alignment, sizeof(int), 1);
           input.read(&revolutionary_armies[a]->superhero_alignment, sizeof(int), 1);
           input.read(&revolutionary_armies[a]->supercrook_alignment, sizeof(int), 1);
           input.read(&revolutionary_armies[a]->supervillain_alignment, sizeof(int), 1);
           input.read(&revolutionary_armies[a]->sportsteam_alignment, sizeof(int), 1);
           input.read(&revolutionary_armies[a]->tv_alignment, sizeof(int), 1);
           input.read(&revolutionary_armies[a]->murderer_alignment, sizeof(int), 1);
           input.read(&revolutionary_armies[a]->strength, sizeof(int), 1);
           input.read(&revolutionary_armies[a]->mapcoverage, sizeof(int), 1);
       }
       
       
      LCSCloseFile(h);

      // Check that vehicles are of existing types.
      for(int v=0;v<len(vehicle);v++)
      {
         if(getvehicletype(vehicle[v]->vtypeidname())==-1)
         { //Remove vehicle of non-existing type.
            addstr("Vehicle type "+vehicle[v]->vtypeidname()+" does not exist. Deleting vehicle.");
            delete_and_remove(vehicle,v--);
         }
      }

      return 1;
   }

   return 0;
}


/* deletes saveTV3.0.dat on an intentional campaign reset */
void reset()
{
    LCSDeleteFile("saveTV3.0.dat",LCSIO_PRE_HOME);
    checkpoint_campaign();
}

