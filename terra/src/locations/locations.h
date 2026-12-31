#ifndef LOCATIONS_H_INCLUDED
#define LOCATIONS_H_INCLUDED

#include "common.h"

enum SiteTypes
{
   /*
    *-------------REMOVED FOR CIVIL WAR MODE-------------*
   SITE_CITY_SEATTLE, // first are the cities
   SITE_CITY_LOS_ANGELES,
   SITE_CITY_NEW_YORK,
   SITE_CITY_CHICAGO,
   SITE_CITY_DETROIT,
   SITE_CITY_ATLANTA,
   SITE_CITY_MIAMI,
   SITE_CITY_WASHINGTON_DC,
   SITE_CITY_PARAGON, //  Terra Vitae city of heroes
   SITE_CITY_NOCITY, */
   
   SITE_CITY_MOBILE, //Alabama
   SITE_CITY_ANCHORAGE, //Alaska
   SITE_CITY_LITTLE_ROCK, //Arkansas
   SITE_CITY_PHOENIX, //Arizona
   SITE_CITY_LOS_ANGELES, //California
   SITE_CITY_DENVER, //Colorado
   SITE_CITY_NEW_HAVEN, //Connecticut
   SITE_CITY_WILMINGTON, //Delaware
   SITE_CITY_MIAMI, //Florida
   SITE_CITY_ATLANTA, //Georgia
   SITE_CITY_HONOLULU, //Hawaii
   SITE_CITY_BOISE, //Idaho
   SITE_CITY_CHICAGO, //Illinois
   SITE_CITY_INDIANAPOLIS, //Indiana
   SITE_CITY_DES_MOINES, //Iowa
   SITE_CITY_WICHITA, //Kansas
   SITE_CITY_LOUISVILLE, //Kentucky
   SITE_CITY_NEW_ORLEANS, //Louisiana
   SITE_CITY_AUGUSTA, //Maine
   SITE_CITY_BALTIMORE, //Maryland
   SITE_CITY_BOSTON, //Massachusetts
   SITE_CITY_SAINT_LOUIS, //Missouri
   SITE_CITY_DETROIT, //Michigan
   SITE_CITY_MINNEAPOLIS, //Minnesota
   SITE_CITY_JACKSON, //Mississippi
   SITE_CITY_HELENA, //Montana
   SITE_CITY_LINCOLN, //Nebraska
   SITE_CITY_LAS_VEGAS, //Nevada
   SITE_CITY_CONCORD, //New Hampshire
   SITE_CITY_ALBUQUERQUE, //New Mexico
   SITE_CITY_NEW_YORK, //New York
   SITE_CITY_CHARLOTTE, //North Carolina
   SITE_CITY_BISMARCK, //North Dakota
   SITE_CITY_CINCINNATI, //Ohio
   SITE_CITY_OKLAHOMA, //Oklahoma
   SITE_CITY_PORTLAND, //Oregon
   SITE_CITY_PHILADELPHIA, //Pennsylvania
   SITE_CITY_PROVIDENCE, //Rhode Island
   SITE_CITY_CHARLESTON, //South Carolina
   SITE_CITY_SIOUX_FALLS, //South Dakota
   SITE_CITY_MEMPHIS, //Tennessee
   SITE_CITY_HOUSTON, //Texas
   SITE_CITY_SALT_LAKE, //Utah
   SITE_CITY_BURLINGTON, //Vermont
   SITE_CITY_SEATTLE, //Washington
   SITE_CITY_MORGANTOWN, //West Virginia
   SITE_CITY_MILWAUKEE, //Wisconsin
   SITE_CITY_CASPER, //Wyoming
   SITE_CITY_PAGO_PAGO, //American Samoa
   SITE_CITY_DEDEDO, //Guam
   SITE_CITY_SAIPAN, //Northern Marianas
   SITE_CITY_SAN_JUAN, //Puerto Rico
   SITE_CITY_CHARLOTTE_AMALIE, //U.S. Virgin Islands
   SITE_CITY_WASHINGTON_DC, //District of Columbia
   
   SITE_CITY_NOCITY,

   SITE_DOWNTOWN, // then are the districts
   SITE_COMMERCIAL,
   SITE_UDISTRICT,
   SITE_OUTOFTOWN,
   SITE_INDUSTRIAL,
   SITE_TRAVEL,

   SITE_HOSPITAL_CLINIC, // then come sites which cannot be mapped
   SITE_HOSPITAL_UNIVERSITY,
   SITE_BUSINESS_PAWNSHOP,
   SITE_BUSINESS_DEPTSTORE,
   SITE_BUSINESS_HALLOWEEN,
   SITE_BUSINESS_ARMSDEALER,
   SITE_BUSINESS_CARDEALERSHIP,

   SITE_RESIDENTIAL_SHELTER, // this has to be in this spot - sites before this cannot be mapped and sites after this can be mapped

   SITE_RESIDENTIAL_TENEMENT, // sites starting at this point CAN be mapped
   SITE_RESIDENTIAL_APARTMENT, // University Apartments
   SITE_RESIDENTIAL_APARTMENT_UPSCALE, // Downtown Condominiums
   SITE_RESIDENTIAL_BOMBSHELTER,
   SITE_LABORATORY_COSMETICS,
   SITE_LABORATORY_GENETIC,
   SITE_GOVERNMENT_POLICESTATION,
   SITE_GOVERNMENT_COURTHOUSE,
   SITE_GOVERNMENT_PRISON,
   SITE_GOVERNMENT_INTELLIGENCEHQ,
   SITE_GOVERNMENT_FIRESTATION,
   SITE_INDUSTRY_SWEATSHOP,
   SITE_INDUSTRY_POLLUTER,
   SITE_INDUSTRY_NUCLEAR,
   SITE_INDUSTRY_WAREHOUSE,
   SITE_CORPORATE_HEADQUARTERS,
   SITE_CORPORATE_HOUSE,
   SITE_MEDIA_AMRADIO,
   SITE_MEDIA_CABLENEWS,
   SITE_BUSINESS_CRACKHOUSE,
   SITE_BUSINESS_JUICEBAR,
   SITE_BUSINESS_CIGARBAR,
   SITE_BUSINESS_LATTESTAND,
   SITE_BUSINESS_VEGANCOOP,
   SITE_BUSINESS_INTERNETCAFE,
   SITE_BUSINESS_BARANDGRILL,
   SITE_OUTDOOR_PUBLICPARK,
   SITE_OUTDOOR_BUNKER,
   SITE_GOVERNMENT_ARMYBASE,
   SITE_BUSINESS_BANK,
   SITE_GOVERNMENT_LIBERAL_PARTY_HQ,
   SITE_GOVERNMENT_WHITE_HOUSE,
   
   //Terra Vitae Mod locations
   SITE_LABORATORY_SUPERHERO,
   SITE_RESIDENTIAL_RESERVATION,
   SITE_RESIDENTIAL_MAFIA,
   SITE_RESIDENTIAL_TERRAVITAE,
   SITE_BUSINESS_CHURCH,
   SITE_BUSINESS_TERRAVITAE,
   SITE_OUTDOOR_PLAZA,
   SITE_OUTDOOR_WILDERNESS,
   SITE_EVIL_SUPERVILLAIN,
   SITE_MEDIA_MOVIES,

   SITENUM // this comes last
};

#define SITEBLOCK_EXIT BIT1
#define SITEBLOCK_BLOCK BIT2
#define SITEBLOCK_DOOR BIT3
#define SITEBLOCK_KNOWN BIT4
#define SITEBLOCK_LOOT BIT5
#define SITEBLOCK_LOCKED BIT6
#define SITEBLOCK_KLOCK BIT7
#define SITEBLOCK_CLOCK BIT8
#define SITEBLOCK_RESTRICTED BIT9
#define SITEBLOCK_BLOODY BIT10
#define SITEBLOCK_BLOODY2 BIT11
#define SITEBLOCK_GRASSY BIT12
#define SITEBLOCK_OUTDOOR BIT13
#define SITEBLOCK_DEBRIS BIT14
#define SITEBLOCK_GRAFFITI BIT15
#define SITEBLOCK_GRAFFITI_CCS BIT16
#define SITEBLOCK_GRAFFITI_OTHER BIT17
#define SITEBLOCK_FIRE_START BIT18
#define SITEBLOCK_FIRE_PEAK BIT19
#define SITEBLOCK_FIRE_END BIT20
#define SITEBLOCK_CHAINLINK BIT21
#define SITEBLOCK_ALARMED BIT22
#define SITEBLOCK_METAL BIT23

enum SpecialBlocks
{
   SPECIAL_NONE=-1,
   SPECIAL_LAB_COSMETICS_CAGEDANIMALS,
   SPECIAL_LAB_GENETIC_CAGEDANIMALS,
   SPECIAL_POLICESTATION_LOCKUP,
   SPECIAL_COURTHOUSE_LOCKUP,
   SPECIAL_COURTHOUSE_JURYROOM,
   SPECIAL_PRISON_CONTROL,
   SPECIAL_PRISON_CONTROL_LOW,
   SPECIAL_PRISON_CONTROL_MEDIUM,
   SPECIAL_PRISON_CONTROL_HIGH,
   SPECIAL_INTEL_SUPERCOMPUTER,
   SPECIAL_SWEATSHOP_EQUIPMENT,
   SPECIAL_POLLUTER_EQUIPMENT,
   SPECIAL_NUCLEAR_ONOFF,
   SPECIAL_HOUSE_PHOTOS,
   SPECIAL_HOUSE_CEO,
   SPECIAL_CORPORATE_FILES,
   SPECIAL_RADIO_BROADCASTSTUDIO,
   SPECIAL_NEWS_BROADCASTSTUDIO,
   SPECIAL_APARTMENT_LANDLORD,
   SPECIAL_SIGN_ONE,
   SPECIAL_RESTAURANT_TABLE,
   SPECIAL_CAFE_COMPUTER,
   SPECIAL_PARK_BENCH,
   SPECIAL_STAIRS_UP,
   SPECIAL_STAIRS_DOWN,
   SPECIAL_CLUB_BOUNCER,
   SPECIAL_CLUB_BOUNCER_SECONDVISIT,
   SPECIAL_ARMORY,
   SPECIAL_DISPLAY_CASE,
   SPECIAL_SIGN_TWO,
   SPECIAL_SIGN_THREE,
   SPECIAL_SECURITY_CHECKPOINT,
   SPECIAL_SECURITY_METALDETECTORS,
   SPECIAL_SECURITY_SECONDVISIT,
   SPECIAL_BANK_VAULT,
   SPECIAL_BANK_TELLER,
   SPECIAL_BANK_MONEY,
   SPECIAL_CCS_BOSS,
   SPECIAL_OVAL_OFFICE_NW,
   SPECIAL_OVAL_OFFICE_NE,
   SPECIAL_OVAL_OFFICE_SW,
   SPECIAL_OVAL_OFFICE_SE,
   
   //Terra Vitae Locations
   SPECIAL_TV_FOUNDER_OFFICE,
   SPECIAL_TV_FOUNDER_BEDROOM,
   SPECIAL_WILDERNESS_TREE,
   SPECIAL_CHURCH_ALTAR,
   SPECIAL_MAFIA_FILES,
   SPECIAL_MAFIA_DON,
   SPECIAL_EVIL_SUPERVILLAIN,
   SPECIAL_EVIL_TRAP,
   SPECIAL_CHURCH_SAFE,
   
   //From Ed Boy's LCS Goes To the Movies mod
   SPECIAL_MOVIES_SCRIPT,
   SPECIAL_MOVIES_LEAD,
   SPECIAL_MOVIES_DIRECTOR,
   SPECIAL_MOVIES_FUNDS,
   
   SPECIALNUM
};

#define SIEGEFLAG_UNIT BIT1
#define SIEGEFLAG_TRAP BIT2
#define SIEGEFLAG_HEAVYUNIT BIT3
#define SIEGEFLAG_UNIT_DAMAGED BIT4

enum SiegeTypes
{
   SIEGE_POLICE,
   SIEGE_CIA,
   SIEGE_HICKS,
   SIEGE_CORPORATE,
   SIEGE_CCS,
   SIEGE_FIREMEN,
   
   SIEGE_ICA,
   SIEGE_CHURCH,
   SIEGE_MAFIA,
   SIEGE_GANGS,
   SIEGE_SUPERHEROES,
   SIEGE_SUPERCRIMINALS,
   SIEGE_SUPERVILLAIN,
   SIEGE_TERRAVITAE,
   SIEGE_MURDERERS,
   SIEGE_SPORTSTEAMS,
   SIEGE_REVOLUTIONARYARMY,
   
   SIEGE_ORG,
   SIEGENUM
};

struct siegest
{
   char siege;
   // The 40705 format writes this record verbatim. Keep the alignment
   // gaps and dormant fields deterministic, even on a reused allocation.
   char reserved[3] = {};
   //Puzz:  Temporary siege thing for organizations
   int orgID = 0;
   short siegetype;
   char underattack;
   char reserved2 = 0;
   int attacktime = 0;
   short kills = 0;
   short tanks = 0;
   short escalationstate;
   char lights_off = 0;
   char cameras_off = 0;
   short timeuntillocated;
   short timeuntilcorps;
   short timeuntilcia;
   short timeuntilccs;
   short timeuntilfiremen;
   short timeuntilsuperheroes;
   short timeuntilsupercriminals;
   short timeuntilsupervillains;
   short supervillaintypeattacking = 0;
   short timeuntilmafia;
   short timeuntilgangs;
   short timeuntilterravitae;
   short timeuntilassassins;
    short timeuntilmurderers;
    short timeuntilsportsteams;
   short timeuntilrevolutionaries;

   siegest() : siege(0),siegetype(-1),underattack(0),escalationstate(0),timeuntillocated(-1),timeuntilcorps(-1),timeuntilcia(-1),timeuntilccs(-1),timeuntilfiremen(-1),
               timeuntilsuperheroes(-1),timeuntilsupercriminals(-1),timeuntilsupervillains(-1),timeuntilmafia(-1),timeuntilgangs(-1),timeuntilterravitae(-1),timeuntilassassins(-1),timeuntilmurderers(-1),timeuntilsportsteams(-1),timeuntilrevolutionaries(-1) { }
};

struct siteblockst
{
   short special;
   int flag;
   char siegeflag;
};

struct sitechangest
{
   char x,y,z;
   char reserved = 0;
   int flag;
   sitechangest() { }
   sitechangest(char x_, char y_, char z_, int flag_) :  x(x_), y(y_), z(z_), flag(flag_) { }
};

#define MAPX 70
#define MAPY 23
#define MAPZ 10

#define COMPOUND_BASIC BIT1
#define COMPOUND_CAMERAS BIT2
#define COMPOUND_TANKTRAPS BIT3
#define COMPOUND_TRAPS BIT4
#define COMPOUND_GENERATOR BIT5
#define COMPOUND_PRINTINGPRESS BIT6
#define COMPOUND_AAGUN BIT7

enum RentingTypes
{
   RENTING_TERRAVITAE=-3,
   RENTING_CCS=-2,
   RENTING_NOCONTROL=-1,
   RENTING_PERMANENT=0
   // positive values of renting are considered monthly rent prices
};

#define CITY_NAMELEN 80
#define LOCATION_NAMELEN 40
#define LOCATION_SHORTNAMELEN 20

class Location
{
public:
   char name[LOCATION_NAMELEN] = {};
   // Generated residential labels can exceed the old 20-byte field.
   // Keep the full label in memory. The save format still uses 20 bytes.
   char shortname[LOCATION_NAMELEN] = {};
   char type;
   int city;
   int area = 0;
   int parent;
   int id;

   vector<Item *> loot;
   vector<sitechangest> changes;
   int renting;
   char newrental;
   char needcar;
   int closed;
   bool hidden;
   bool mapped;
   bool upgradable;
   int highsecurity;
   siegest siege;
   int heat;
   int heat_protection;
   int compound_walls;
   int compound_stores;
   char front_business;
    int army_controller;
   char front_name[LOCATION_NAMELEN] = {};
   char front_shortname[LOCATION_SHORTNAMELEN] = {};
   bool haveflag;

   unsigned long mapseed[RNG_SIZE];

   Location(char type_, int parent_=-1);
   Location() { }
   Location* addchild(char type_);
   ~Location() { delete_and_clear(loot); }
   void init();
   void update_heat_protection();
   bool duplicatelocation();
   bool can_be_upgraded() { return upgradable; }
   bool can_be_fortified();
   bool fortified();
   bool can_be_trapped();
   bool trapped() { return compound_walls&COMPOUND_TRAPS; }
   bool can_install_tanktraps();
   bool tank_traps();
   bool can_have_businessfront();
   bool has_business_front();
   bool bomb_resistant();
   bool part_of_justice_system();
   bool is_lcs_safehouse() { return renting>=0; }
   bool is_ccs_safehouse() { return renting==RENTING_CCS; }
   bool is_city() { return type==city; }
   string getname(signed char shortname_=false, bool include_city=false);
   void rename(const char* name_, const char* shortname_);
   string city_description();
   void getloot(vector<Item *>& loot);
   bool lcs_renting();
};

/*******************************************************************************
*
*                        Location Data
*                        Folder: "locations"
*
*******************************************************************************/

/*
 world.cpp
*/
Location* find_site_by_id(int id);
Location* find_site_in_city(int site_type, int city);
int find_site_index_in_city(int site_type, int city);
int find_global_site(int site_type);
/* find local versions of these locations */
int find_site_index_in_same_city(int site_type, int site_index);
inline int find_site_index_in_same_city(int site_type, const Creature& cr) { return find_site_index_in_same_city(site_type,cr.location); }
inline int find_police_station(int site_index) { return find_site_index_in_same_city(SITE_GOVERNMENT_POLICESTATION,site_index); }
inline int find_police_station(const Creature& cr) { return find_police_station(cr.location); }
inline int find_clinic(int site_index) { return find_site_index_in_same_city(SITE_HOSPITAL_CLINIC,site_index); }
inline int find_clinic(const Creature& cr) { return find_clinic(cr.location); }
inline int find_homeless_shelter(int site_index) { return find_site_index_in_same_city(SITE_RESIDENTIAL_SHELTER,site_index); }
inline int find_homeless_shelter(const Creature& cr) { return find_homeless_shelter(cr.location); }
inline int find_courthouse(int site_index) { return find_site_index_in_same_city(SITE_GOVERNMENT_COURTHOUSE,site_index); }
inline int find_courthouse(const Creature& cr) { return find_courthouse(cr.location); }
inline int find_hospital(int site_index) { return find_site_index_in_same_city(SITE_HOSPITAL_UNIVERSITY,site_index); }
inline int find_hospital(const Creature& cr) { return find_hospital(cr.location); }
/* sets up the list of locations */
void make_world(bool hasmaps);

#endif //LOCATIONS_H_INCLUDED
