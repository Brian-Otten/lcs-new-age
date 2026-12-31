#ifndef EXTERNS_H_INCLUDED
#define EXTERNS_H_INCLUDED

#include <includes.h>

extern char homedir[MAX_PATH_SIZE];
extern char artdir[MAX_PATH_SIZE];

extern CursesMoviest movie;
extern unsigned char bigletters[27][5][7][4];
extern unsigned char newstops[6][80][5][4];
extern unsigned char newspic[20][78][18][4];

extern MusicClass music;

extern vector<configSiteMap *> sitemaps; // stores site map info read in from config file

extern bool multipleCityMode;
extern int oldMapMode;
extern unsigned long seed[RNG_SIZE];
extern short law[LAWNUM];

extern short house[HOUSENUM];
extern short senate[SENATENUM];
extern short court[COURTNUM];
extern char courtname[COURTNUM][POLITICIAN_NAMELEN];

extern signed char exec[EXECNUM];
extern short execterm;
extern char execname[EXECNUM][POLITICIAN_NAMELEN];
extern short presparty;
extern char oldPresidentName[POLITICIAN_NAMELEN];

extern int stat_recruits;
extern int stat_kidnappings;
extern int stat_dead;
extern int stat_kills;
extern int stat_funds;
extern int stat_spent;
extern int stat_buys;
extern int stat_burns;

extern int ustat_recruits;
extern int ustat_kidnappings;
extern int ustat_dead;
extern int ustat_kills;
extern int ustat_funds;
extern int ustat_spent;
extern int ustat_buys;
extern int ustat_burns;

extern int locx;
extern int locy;
extern int locz;

extern short sitetype;
extern short sitealienate;
extern short sitealarm;
extern short sitealarmtimer;
extern short postalarmtimer;
extern short siteonfire;
extern int sitecrime;
extern short cursite;
extern bool mapshowing;

extern bool encounterwarnings;

extern char foughtthisround;

extern short interface_pgup;
extern short interface_pgdn;

extern bool autosave;

#ifdef WIN32
extern bool fixcleartype;
#endif

extern int day;

extern short attitude[VIEWNUM];

extern short public_interest[VIEWNUM];
extern int background_liberal_influence[VIEWNUM];

extern char endgamestate;
extern char ccsexposure;

extern char necstate; // Terra Vitae addition
extern int nec_defeats[SKILLNUM]; // Terra Vitae addition
extern int terra_vitae_health; // Terra Vitae addition
extern int terra_vitae_juice; // Terra Vitae addition
extern int wilderness_health; // Terra Vitae addition
extern int vivian_pines_spawned; //Terra Vitae addition
extern int supervillainsexposed[3]; //Terra Vitae addition

extern char ccs_kills;
extern int ccs_siege_kills;
extern int ccs_boss_kills;
extern int supervillain_kills; //Terra Vitae addition

extern class Ledger ledger;

extern char loaded;

extern short mode;
extern short wincondition;
extern short fieldskillrate;
extern short moviefrequency; //Terra Vitae addition
extern short moviedetails; //Terra Vitae addition

extern bool notermlimit;
extern bool nocourtpurge;
extern bool stalinmode;

extern int offended_corps; // Terra Vitae changed it from short to int
extern int offended_cia; // Terra Vitae changed it from short to int
extern int offended_amradio; // Terra Vitae changed it from short to int
extern int offended_cablenews; // Terra Vitae changed it from short to int
extern int offended_firemen; // Terra Vitae changed it from short to int

extern int offended_church; // Terra Vitae addition
extern int offended_superheroes; // Terra Vitae addition
extern int offended_supercriminals; // Terra Vitae addition
extern int offended_mafia; // Terra Vitae addition
extern int offended_gangs; // Terra Vitae addition
extern int offended_terravitae; // Terra Vitae addition
extern int contracted_gangs; // Terra Vitae addition
extern int contracted_mafia; // Terra Vitae addition
extern int contracted_ica; // Terra Vitae addition
extern int offended_murderers; //Terra Vitae addition
extern int offended_sportsteams; //Terra Vitae addition
extern int engendered_terravitae; // Terra Vitae addition
extern int corps_versus_tv; // Terra Vitae addition

extern int amradioattacktarget; //Terra Vitae addition
extern int cablenewsattacktarget; //Terra Vitae addition
extern int churchattacktarget; //Terra Vitae addition

extern int police_heat;
extern unsigned long attorneyseed[RNG_SIZE];
extern int selectedsiege;
extern char lcityname[CITY_NAMELEN];
extern char lcscherrybusted;
extern char ccscherrybusted;

extern int month;
extern int year;
extern int amendnum;

extern bool termlimits;
extern bool reaganified; //Terra Vitae addition
extern bool stalinized; //Terra Vitae addition
extern bool deagle;
extern bool m249;

extern UniqueCreatures uniqueCreatures;

extern short party_status;

extern vector<datest *> date;
extern vector<recruitst *> recruit;

extern vector<Location *> location;

extern vector<newsstoryst *> newsstory;
extern newsstoryst *sitestory;

extern vector<Item *> groundloot;
extern long curcreatureid;
extern chaseseqst chaseseq;

extern char slogan[SLOGAN_LEN];

extern vector<Creature *> pool;
extern vector<Child *> children; //Terra Vitae addition

extern vector<squadst *> squad;
extern squadst *activesquad;
extern long cursquadid;

extern vector<Movie *> films;
extern vector<Moviecharacter *> movieactors;
extern vector<Lobby *> lobbies;
extern vector<RevolutionaryArmy *> armylist; //Terra Vitae addition

extern char disbanding;
extern int disbandtime;
extern char cantseereason;

extern short activesortingchoice[SORTINGCHOICENUM];

extern vector<ClipType *> cliptype;
extern vector<WeaponType *> weapontype;
extern vector<ArmorType *> armortype;
extern vector<LootType *> loottype;
extern vector<CreatureType *> creaturetype;

extern vector<VehicleType *> vehicletype;
extern vector<Vehicle *> vehicle;
extern char showcarprefs;

extern siteblockst levelmap[MAPX][MAPY][MAPZ];
extern Creature encounter[ENCMAX];
extern highscorest score[SCORENUM];
extern int yourscore;

//The game log. All events and stuff are output here.
//NO debugging out. Make a debugging log for that.
extern Log gamelog;
extern Log xmllog;

extern int auto_congress; // Terra Vitae addition
extern int auto_court; // Terra Vitae addition
extern int auto_election; // Terra Vitae addition
extern int house_liberal; // Terra Vitae addition
extern int house_stalin; // Terra Vitae addition
extern int senate_liberal; // Terra Vitae addition
extern int senate_stalin; // Terra Vitae addition
extern int primary_liberal; //Terra Vitae addition
extern int primary_conservative; //Terra Vitae addition
extern int pres_liberal; // Terra Vitae addition
extern int pres_stalin; // Terra Vitae addition
extern int court_liberal; // Terra Vitae addition
extern int court_stalin; // Terra Vitae addition
extern int global_disable_criminalization; // Terra Vitae addition
extern int preventnewmovies; //Terra Vitae addition
extern bool cheat_show_pools; //Terra Vitae addition

extern FILE *terra_vitae_record; //Terra Vitae addition

extern int global_difficulty_counter; //Terra Vitae addition

extern int region_occupation[STATETERRITORYDISTRICTNUM]; //Terra Vitae addition
extern vector <RevolutionaryArmy *> revolutionary_armies; //Terra Vitae addition

extern int law_heat[LAWNUM]; //Terra Vitae addition
extern int civilwarcherry; //Terra Vitae addition
extern int global_violence_counter; //Terra Vitae addition
extern int global_violence_threshold; //Terra Vitae addition

#endif // EXTERNS_H_INCLUDED








