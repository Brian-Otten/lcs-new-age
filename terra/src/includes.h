/*
    File created by Chris Johnson.
    These were previously all in game.cpp.

    This file includes all the the enums, defines, and included headers required globally by all components.

    All code released under GNU GPL.
*/
#ifndef INCLUDES_H_INCLUDED
#define INCLUDES_H_INCLUDED

/*
   DEBUG DEFINES
*/
// Don't save the game
//#define NOSAVE

// Enemies don't attack
//#define NOENEMYATTACK

// Laws start archconservative
//#define SHITLAWS

// Laws start elite liberal
//#define PERFECTLAWS

// Public opinion starts at 100% Liberal
//#define REVOLUTIONNOW

// Gives you bloody armor
//#define GIVEBLOODYARMOR

// Start with lots of money
//#define HIGHFUNDS

// Interrogation always enlightens
//#define AUTOENLIGHTEN

// Show polls when you can't see things
#define SHOWWAIT // enabled for Terra Vitae

// Show die rolls, 100% accurate poll numbers
//#define SHOWMECHANICS

// Interrogation debug, since SHOWMECHANICS is too verbose
//#define INTERROGATION_DEBUG

// Make the year 2100
//#define THEFUTURE

// Make the founder blind
//#define BLIND

// Make the founder unable to walk
//#define NOWALK

// Make the founder have no face
//#define NOFACE

// Make the founder have a severely injured spine
//#define SPINE

// Make the founder have severe internal damage
//#define INTERNAL

// Make age not matter for dating or prostitution
//#define ZEROMORAL

// Re-seed the Random Number Generator every time it's called
//#define MORERANDOM

// Allow experimental, incomplete Stalinist Comrade Squad mode to be chosen for new games
#define ALLOWSTALIN

//PACKAGE_VERSION must be defined here or the game won't compile on Windows! Don't remove it!!!
//The last beta version released was 4.07.4 beta, and 4.07.5 beta hasn't been released yet,
//so we should keep using 4.07.5 beta for SVN versions until 4.07.5 beta is officially released.
// -- yetisyny
#define PACKAGE_VERSION "3.0" // Terra Vitae version number

const int version=40705;
const int lowestloadversion=40705;
const int lowestloadscoreversion=31203;

#include "common.h" /* include this prior to checking if WIN32 is defined */

#include "lcsio.h"
#include "compat.h"
#include "cursesmovie.h"
#include "cursesgraphics.h"
#include "politics/law.h"
#include "politics/alignment.h"

#ifndef NDEBUG
#define NDEBUG
#endif

#define TAB 9
#define ENTER 10
#define ESC 27
#define SPACEBAR 32

class Log;

enum UnlockTypes
{
   UNLOCK_DOOR,
   UNLOCK_CAGE,
   UNLOCK_CAGE_HARD,
   UNLOCK_CELL,
   UNLOCK_SAFE,
   UNLOCK_ARMORY,
   UNLOCK_VAULT,
   UNLOCKNUM
};

enum BashTypes
{
   BASH_DOOR,
   BASHNUM
};

enum HackTypes
{
   HACK_SUPERCOMPUTER,
   HACK_VAULT,
   HACKNUM
};

enum SpecialAttacks
{
   ATTACK_CANNON,
   ATTACK_FLAME,
   ATTACK_SUCK,
   ATTACKNUM
};

enum endgame
{
   ENDGAME_NONE,
   ENDGAME_CCS_APPEARANCE,
   ENDGAME_CCS_ATTACKS,
   ENDGAME_CCS_SIEGES,
   ENDGAME_CCS_DEFEATED,
   ENDGAME_MARTIALLAW,
   ENDGAMENUM
};

enum ccsexposure
{
   CCSEXPOSURE_NONE,
   CCSEXPOSURE_LCSGOTDATA,
   CCSEXPOSURE_EXPOSED,
   CCSEXPOSURE_NOBACKERS,
   CCSEXPOSURENUM
};

enum necactivity
{
   NEC_DORMANT,
   NEC_AWAKE,
   NEC_ACTIVE,
   NEC_EMPOWERED,
   NECACTIVITYNUM
};

#define ARMORFLAG_DAMAGED BIT1
#define ARMORFLAG_BLOODY BIT2


/* *JDS* I'm making laws an array instead of a bunch
 * of bits which are either on or off. Each charge can be
 * duplicated, for multiple counts, and intense focus
 * for wanted persons.
 */
enum Lawflags
{
   LAWFLAG_SEXUALTREASON,// "Sexual treason" (Terra Vitae addition)
   LAWFLAG_TREASON,      // "Treason"
   LAWFLAG_SUPERHUMAN,   // "Superhuman treason" (Terra Vitae addition)
   LAWFLAG_TERRORISM,    // "Terrorism"
   LAWFLAG_MURDER,       // "Murder"
   LAWFLAG_KIDNAPPING,   // "Kidnapping"
   LAWFLAG_BANKROBBERY,  // "Bank robbery"
   LAWFLAG_ARSON,        // "Arson"
   LAWFLAG_MAGIC,        // "Witchcraft" (Terra Vitae addition)
   LAWFLAG_BURNFLAG,     // "Flag burning" / "Flag Murder"
   LAWFLAG_SPEECH,       // "Harmful speech"
   LAWFLAG_BROWNIES,     // "Drug dealing"
   LAWFLAG_ESCAPED,      // "Escaping prison"
   LAWFLAG_HELPESCAPE,   // "Releasing prisoners"
   LAWFLAG_JURY,         // "Jury tampering"
   LAWFLAG_RACKETEERING, // "Racketeering"
   LAWFLAG_EXTORTION,    // "Extortion"
   LAWFLAG_ARMEDASSAULT, // "Armed assault"
   LAWFLAG_ASSAULT,      // "Assault"
   LAWFLAG_CARTHEFT,     // "Grand theft auto"
   LAWFLAG_CCFRAUD,      // "Credit card fraud"
   LAWFLAG_THEFT,        // "Theft"
   LAWFLAG_PROSTITUTION, // "Prostitution"
   LAWFLAG_ADULTERY,     // "Adultery" (Terra Vitae addition)
   LAWFLAG_HOMOSEXUALITY,// "Homosexuality" (Terra Vitae addition)
   LAWFLAG_HIREILLEGAL,  // "Hiring illegal aliens" / "Hiring undocumented workers"
   //LAWFLAG_GUNUSE,     // "Firing illegal weapons"
   //LAWFLAG_GUNCARRY,   // "Carrying illegal weapons"
   LAWFLAG_COMMERCE,     // "Electronic sabotage"
   LAWFLAG_INFORMATION,  // "Hacking"
   LAWFLAG_BURIAL,       // "Unlawful burial"
   LAWFLAG_BREAKING,     // "Breaking and entering"
   LAWFLAG_VANDALISM,    // "Vandalism"
   LAWFLAG_RESIST,       // "Resisting arrest"
   LAWFLAG_DISTURBANCE,  // "Disturbing the peace"
   LAWFLAG_PUBLICNUDITY, // "Public nudity"
   LAWFLAG_ATHLETICS,    // "Athletic Indecency" (Terra Vitae addition)
   LAWFLAG_LOITERING,    // "Loitering"
   LAWFLAGNUM
};

/* *JDS* In addition to laws being an array,
 * each law will be associated with a "heat" value,
 * indicating how much that particular crime draws
 * police attention to the wanted person, and to the
 * LCS as a whole. This is a global array, available
 * at runtime and indexed to the lawflag enum, so that
 * code can dynamically look up these heat values as
 * needed at runtime.
 */


enum BusinessFronts
{
   BUSINESSFRONT_INSURANCE,
   BUSINESSFRONT_TEMPAGENCY,
   BUSINESSFRONT_RESTAURANT,
   BUSINESSFRONT_MISCELLANEOUS,
   BUSINESSFRONTNUM
};

enum AnimalGlosses
{
   ANIMALGLOSS_NONE,//IMPORTANT THAT THIS BE HERE AT ZERO
   ANIMALGLOSS_TANK,
   ANIMALGLOSS_ANIMAL,
   ANIMALGLOSSNUM
};

#define VIOLENCE_CIVILWAR_LIKELY 100
#define VIOLENCE_CIVILWAR_NORMAL 500
#define VIOLENCE_CIVILWAR_UNLIKELY 2500

//just a float that is initialized to 0
struct float_zero
{
   float_zero() : n(0.0f) { }
   operator float&() { return n; }
   float n;
};
//Interrogation information for the interrogation system, to be
//dynamically created on capture and deleted when interrogation ends,
//referenced using a pointer typecast into one of the arguments
//of the target's current action.
struct interrogation
{
   interrogation() : druguse(0) { techniques[0]=1,techniques[1]=1,techniques[2]=0,techniques[3]=0,techniques[4]=0,techniques[5]=0; }
   bool techniques[6]; //yesterday's interrogation plan
   int druguse; //total days of drug use
   //Maps individual characters to the rapport built with them
   map<long,struct float_zero> rapport;
};

enum Activity
{
   ACTIVITY_NONE,
   ACTIVITY_VISIT,
   ACTIVITY_HOSTAGETENDING,
   ACTIVITY_TROUBLE,
   ACTIVITY_GRAFFITI,
   ACTIVITY_COMMUNITYSERVICE,
   ACTIVITY_SELL_ART,
   ACTIVITY_SELL_MUSIC,
   ACTIVITY_SELL_TSHIRTS,
   ACTIVITY_SELL_LITERATURE,
   ACTIVITY_DONATIONS,
   ACTIVITY_SELL_DRUGS,
   ACTIVITY_PROSTITUTION,
   ACTIVITY_POLLS,
   ACTIVITY_CCFRAUD,
   ACTIVITY_DOS_RACKET,
   ACTIVITY_DOS_ATTACKS,
   ACTIVITY_HACKING,
   ACTIVITY_REPAIR_ARMOR,
   ACTIVITY_MAKE_ARMOR,
   ACTIVITY_STEALCARS,
   ACTIVITY_WHEELCHAIR,
   ACTIVITY_BURY,
   ACTIVITY_WRITE_BLOG,
   ACTIVITY_WRITE_LETTERS,
   ACTIVITY_WRITE_GUARDIAN,
   ACTIVITY_TEACH_POLITICS,
   ACTIVITY_TEACH_FIGHTING,
   ACTIVITY_TEACH_COVERT,
   ACTIVITY_STUDY_DEBATING,
   ACTIVITY_STUDY_MARTIAL_ARTS,
   ACTIVITY_STUDY_DRIVING,
   ACTIVITY_STUDY_PSYCHOLOGY,
   ACTIVITY_STUDY_FIRST_AID,
   ACTIVITY_STUDY_LAW,
   ACTIVITY_STUDY_DISGUISE,
   ACTIVITY_STUDY_SCIENCE,
   ACTIVITY_STUDY_BUSINESS,
   //ACTIVITY_STUDY_COOKING,
   ACTIVITY_STUDY_GYMNASTICS,
   ACTIVITY_STUDY_MUSIC,
   ACTIVITY_STUDY_ART,
   ACTIVITY_STUDY_TEACHING,
   ACTIVITY_STUDY_WRITING,
   ACTIVITY_STUDY_LOCKSMITHING,
   
   //Terra Vitae mod classes
   ACTIVITY_STUDY_COMPSCI,
   ACTIVITY_STUDY_WEAVING,
   ACTIVITY_STUDY_RELIGION,
   ACTIVITY_STUDY_FENCING,
   ACTIVITY_STUDY_MAGIC,
   
   //Terra Vitae activities
   ACTIVITY_ATHLETICS,
   ACTIVITY_SECRETMISSION,
   
   ACTIVITY_CLINIC,
   ACTIVITY_HEAL,
   ACTIVITY_SLEEPER_LIBERAL,
   ACTIVITY_SLEEPER_CONSERVATIVE,
   ACTIVITY_SLEEPER_SPY,
   ACTIVITY_SLEEPER_RECRUIT,
   ACTIVITY_SLEEPER_MARRY,
   ACTIVITY_SLEEPER_SCANDAL,
   ACTIVITY_SLEEPER_EMBEZZLE,
   ACTIVITY_SLEEPER_STEAL,
   ACTIVITY_SLEEPER_JOINLCS,
   ACTIVITY_RECRUITING,
   ACTIVITYNUM
};

struct activityst
{
   activityst() : type(0),arg(0),arg2(0) { }
   int type;
   long arg,arg2;
   // return a reference to arg, with arg typecast as a pointer to an object of type interrogation,
   // allowing us to easily access and modify the interrogation data without typecasting outside this function
   interrogation* &intr() { interrogation** i=reinterpret_cast<interrogation**>(&arg); return *i; }
};

enum IncomeType         // the below names are used in fundreport() in lcsmonthly.cpp
{                       // new types added without updating fundreport() will show as "Other Income"
   INCOME_BROWNIES,     // "Brownies"
   INCOME_CARS,         // "Car Sales"
   INCOME_CCFRAUD,      // "Credit Card Fraud"
   INCOME_DONATIONS,    // "Donations"
   INCOME_SKETCHES,     // "Drawing Sales"
   INCOME_EMBEZZLEMENT, // "Embezzlement"
   INCOME_EXTORTION,    // "Extortion"
   INCOME_HUSTLING,     // "Hustling"
   INCOME_PAWN,         // "Pawning Goods"
   INCOME_PROSTITUTION, // "Prostitution"
   INCOME_BUSKING,      // "Street Music"
   INCOME_NOVELS,       // "Novels"
   INCOME_THIEVERY,     // "Thievery"
   INCOME_TSHIRTS,      // "T-Shirt Sales"
   INCOMETYPENUM        // # of types of income
};

enum ExpenseType          // the below names are used in fundreport() in lcsmonthly.cpp
{                         // new types added without updating fundreport() will show as "Other Expenses"
   EXPENSE_TROUBLEMAKING, // "Activism"
   EXPENSE_CONFISCATED,   // "Confiscated"
   EXPENSE_DATING,        // "Dating"
   EXPENSE_SKETCHES,      // "Drawing Materials"
   EXPENSE_FOOD,          // "Groceries"
   EXPENSE_HOSTAGE,       // "Hostage Tending"
   EXPENSE_LEGAL,         // "Legal Fees"
   EXPENSE_MANUFACTURE,   // "Manufacturing"
   EXPENSE_CARS,          // "New Cars"
   EXPENSE_SHOPPING,      // "Purchasing Goods"
   EXPENSE_RECRUITMENT,   // "Recruitment"
   EXPENSE_RENT,          // "Rent"
   EXPENSE_COMPOUND,      // "Safehouse Investments"
   EXPENSE_TRAINING,      // "Training"
   EXPENSE_TRAVEL,        // "Travel"
   EXPENSE_TSHIRTS,       // "T-Shirt Materials"
   EXPENSETYPENUM         // # of types of expenses
};

class Ledger
{
private:
   int funds;
public:
   int income[INCOMETYPENUM],expense[EXPENSETYPENUM],total_income,total_expense,dailyIncome[INCOMETYPENUM],dailyExpense[EXPENSETYPENUM];
   Ledger() : funds(7),total_income(0),total_expense(0)
   {
      for(int i=0;i<INCOMETYPENUM;i++) income[i]=0,dailyIncome[i]=0;
      for(int e=0;e<EXPENSETYPENUM;e++) expense[e]=0,dailyExpense[e]=0;
   }
   int get_funds() { return funds; }
   void force_funds(int amount) { funds=amount; }
   void add_funds(int amount,int incometype)
   {
        funds+=amount,
        income[incometype]+=amount,
        dailyIncome[incometype]+=amount,
        total_income+=amount;
   }
   void subtract_funds(int amount,int expensetype)
   {
        funds-=amount,
        expense[expensetype]+=amount,
        dailyExpense[expensetype]+=amount,
        total_expense+=amount;
   }
   void resetMonthlyAmounts()
   {
      for(int i=0;i<INCOMETYPENUM;i++) income[i]=0;
      for(int e=0;e<EXPENSETYPENUM;e++) expense[e]=0;
   }
   void resetDailyAmounts()
   {
      for(int i=0;i<INCOMETYPENUM;i++) dailyIncome[i]=0;
      for(int e=0;e<EXPENSETYPENUM;e++) dailyExpense[e]=0;
   }
};

class Interval
{
public:
   int min,max;
   Interval() : min(0),max(0) { }
   Interval(int value) : min(value),max(value) { }
   Interval(int low, int high) : min(low),max(high) { }
   void set_interval(int low, int high) { min=low,max=high; }
   // Sets the interval according to a string that is either a number or two
   // number separated by a dash. Returns false and does not change the
   // interval if the given string is not a valid interval.
   bool set_interval(const string& interval); // implemented in misc.cpp
   int roll() const { return LCSrandom(max-min+1)+min; }
private:
   // Checks if a string is a number. Assumes non-numeric characters other
   // than dashes have already been checked for.
   bool valid(const string& v)
   { return len(v) &&                       // Blank string is invalid.
           (len(v)!=1||v[0]!='-') &&        // Just a dash is invalid.
            v.find('-', 1)==string::npos; } // A dash after the first char is invalid.
};

#include "items/itemtype.h"
#include "items/cliptype.h"
#include "items/weapontype.h"
#include "items/armortype.h"
#include "items/loottype.h"
#include "items/item.h"
#include "items/clip.h"
#include "items/weapon.h"
#include "items/armor.h"
#include "items/loot.h"
#include "items/money.h"
#include "creature/creature.h"
#include "creature/creaturetype.h"
#include "vehicle/vehicletype.h"
#include "vehicle/vehicle.h"
#include "locations/locations.h"
#include "configfile.h"
#include "sitemode/sitemap.h"

enum CarChaseObstacles
{
   CARCHASE_OBSTACLE_FRUITSTAND,
   CARCHASE_OBSTACLE_TRUCKPULLSOUT,
   CARCHASE_OBSTACLE_CROSSTRAFFIC,
   CARCHASE_OBSTACLE_CHILD,
   CARCHASE_OBSTACLE_TORNADO,
   CARCHASE_OBSTACLENUM
};

struct chaseseqst
{
   long location;
   vector<Vehicle *> friendcar,enemycar;
   char canpullover;
   void clean() { delete_and_clear(enemycar); friendcar.clear(); }
};

enum SquadStances
{
   SQUADSTANCE_ANONYMOUS,
   SQUADSTANCE_STANDARD,
   SQUADSTANCE_BATTLECOLORS,
   SQUADSTANCE_MAX
};

#define SQUAD_NAMELEN 40

struct squadst
{
   char name[SQUAD_NAMELEN] = {};
   Creature *squad[6];
   activityst activity;
   int id;
   vector<Item *> loot;

   char stance; // Squad's site action stance: high profile, low profile, etc.

   squadst()
   {
      for(int p=0;p<6;p++) squad[p]=NULL;
      strcpy(name,"");
      activity.type=ACTIVITY_NONE,id=-1,stance=SQUADSTANCE_STANDARD;
   }
   ~squadst() { delete_and_clear(loot); }
};


#define ENCMAX 18
// ENCMAX _HAS_ to be 26 or less, or else there aren't enough letters

#include "sitemode/shop.h"

enum GameModes
{
   GAMEMODE_TITLE,
   GAMEMODE_BASE,
   GAMEMODE_SITE,
   GAMEMODE_CHASECAR,
   GAMEMODE_CHASEFOOT
};

enum MusicModes
{
   MUSIC_TITLEMODE,
   MUSIC_NEWGAME,
   MUSIC_BASEMODE,
   MUSIC_SIEGE,
   MUSIC_ACTIVATE,
   MUSIC_SLEEPERS,
   MUSIC_STOPEVIL,
   MUSIC_REVIEWMODE,
   MUSIC_LIBERALAGENDA,
   MUSIC_DISBANDED,
   MUSIC_FINANCES,
   MUSIC_CARTHEFT,
   MUSIC_ELECTIONS,
   MUSIC_SHOPPING,
   MUSIC_SITEMODE,
   MUSIC_SUSPICIOUS,
   MUSIC_ALARMED,
   MUSIC_HEAVYCOMBAT,
   MUSIC_DEFENSE,
   MUSIC_CONQUER,
   MUSIC_CARCHASE,
   MUSIC_FOOTCHASE,
   MUSIC_INTERROGATION,
   MUSIC_TRIAL,
   MUSIC_RECRUITING,
   MUSIC_DATING,
   MUSIC_NEWSPAPER,
   MUSIC_LACOPS,
   MUSIC_NEWSCAST,
   MUSIC_GLAMSHOW,
   MUSIC_ANCHOR,
   MUSIC_ABORT,
   MUSIC_VICTORY,
   MUSIC_DEFEAT,
   MUSIC_REAGANIFIED,
   MUSIC_STALINIZED,
   MUSIC_OFF, // this one must come immediately after the ones corresponding to music files (this one is to have silence)
   MUSIC_PREVIOUS, // this one must come after MUSIC_OFF (this one is to play the previous song)
   MUSIC_CURRENT, // this one must come after MUSIC_OFF (this one continues playing the current song)
   MUSIC_RANDOM // this one must come after MUSIC_OFF (this one plays a random song)
};

class MusicClass
{
private:
   bool enabled;
#ifndef DONT_INCLUDE_SDL
   bool songsinitialized;
   bool oggsupport;
   int musicmode,previous;
   Mix_Music* songs[MUSIC_OFF];
   /* helper function for initsongs() ... implemented in misc.cpp */
   void loadsong(int i,const char* filename);
#endif // DONT_INCLUDE_SDL
public:
#ifndef DONT_INCLUDE_SDL
   MusicClass() : enabled(true),songsinitialized(false),oggsupport(true),musicmode(MUSIC_OFF),previous(MUSIC_OFF) { }
#else
   MusicClass() : enabled(true) { }
#endif // DONT_INCLUDE_SDL
   /* find out if music's enabled or disabled */
   bool isEnabled() { return enabled; }
   /* enable or disable music */
   void enableIf(bool e)
   {
      enabled=e;
#ifndef DONT_INCLUDE_SDL
      Mix_VolumeMusic(enabled*(MIX_MAX_VOLUME/2)); // half volume if music enabled, muted if music disabled
#endif // DONT_INCLUDE_SDL
   }
   /* initialize SDL, SDL_mixer, and songs ... implemented in misc.cpp */
   void init();
   /* shut down SDL, SDL_mixer, and songs ... implemented in misc.cpp */
   void quit();
   /* play music specified by a MusicMode ... implemented in misc.cpp */
   void play(int _musicmode);
};

enum WinConditions
{
	WINCONDITION_ELITE,
	WINCONDITION_EASY
};

enum FieldSkillRates
{
   FIELDSKILLRATE_FAST,
   FIELDSKILLRATE_CLASSIC,
   FIELDSKILLRATE_HARD
};

enum MovieNumbers
{
   MOVIENUMBER_FREQUENT,
   MOVIENUMBER_COMMON,
   MOVIENUMBER_UNCOMMON,
   MOVIENUMBER_RARE,
   MOVIENUMBER_EXOTIC,
   MOVIENUMBER_NEVER
};

enum Views
{
   VIEW_STALIN=-2, // this one is -2 and is actually calculated based on views >=0 and <VIEWNUM-3
   VIEW_MOOD, // this one is -1 and is likewise calculated based on views >=0 and <VIEWNUM-3
   VIEW_GAY, // view #0, the first one that is actually in the attitude[] array
   VIEW_DEATHPENALTY,
   VIEW_TAXES,
   VIEW_NUCLEARPOWER,
   VIEW_ANIMALRESEARCH,
   VIEW_FOOD, // Terra Vitae addition
   VIEW_POLICEBEHAVIOR,
   VIEW_TORTURE,
   VIEW_INTELLIGENCE,
   VIEW_FREESPEECH,
   VIEW_PATRIOTISM, // Terra Vitae addition
   VIEW_GENETICS,
   VIEW_JUSTICES,
   VIEW_GUNCONTROL,
   VIEW_SWEATSHOPS,
   VIEW_POLLUTION,
   VIEW_CORPORATECULTURE,
   VIEW_CEOSALARY,
   VIEW_WOMEN,
   VIEW_SEXUALFREEDOM, // Terra Vitae addition
   VIEW_ATHLETICS, // Terra Vitae addition
   VIEW_CIVILRIGHTS,
   VIEW_DRUGS,
   VIEW_IMMIGRATION,
   VIEW_MILITARY,
   VIEW_UNITEDNATIONS,
   VIEW_PRISONS,
   VIEW_ELECTIONS, // Terra Vitae addition
   VIEW_BIODIVERSITY, // Terra Vitae addition
   VIEW_RELIGION, // Terra Vitae addition
   VIEW_AMERINDIANS, // Terra Vitae addition
   VIEW_SUPERHUMANS, // Terra Vitae addition
   //*JDS* I'm using VIEWNUM-5 in a random generator that rolls a
   //random issue, not including the media/politicalviolence ones, and this will
   //break if these stop being the last 4 issues; do a search
   //for VIEWNUM-5 to change it if it needs to be changed.
   //Slater's Quest: VIEWNUM - 6, now, for Terra Vitae
   VIEW_AMRADIO,
   VIEW_CABLENEWS,
   //VIEW_POLITICALVIOLENCE,
   //THESE THREE MUST BE LAST FOR VIEWNUM-3 TO WORK IN PLACES
   //Slater's Quest: VIEWNUM - 4 now, for Terra Vitae
   VIEW_LIBERALCRIMESQUAD,
   VIEW_LIBERALCRIMESQUADPOS,
   VIEW_TERRAVITAE, // Must be penultimate for reasons as below, also a Terra Vitae addition.
   //THIS ONE MUST BE LAST. randomissue RELIES ON IT BEING LAST TO IGNORE IT IF
   //CCS IS DEAD.
   VIEW_CONSERVATIVECRIMESQUAD,
   VIEWNUM
};

enum Laws
{
   LAW_STALIN=-2, // not a real law: this is -2 and is actually calculated based on views >=0 and <VIEWNUM-4
   LAW_MOOD, // not a real law: this is -1 and is likewise calculated based on views >=0 and <VIEWNUM-4
   LAW_SEXUALFREEDOM, // law #0, the first one that is actually in the law[] array
   LAW_ANIMALRESEARCH,
   LAW_POLICEBEHAVIOR,
   LAW_PRIVACY,
   LAW_DEATHPENALTY,
   LAW_NUCLEARPOWER,
   LAW_POLLUTION,
   LAW_LABOR,
   LAW_GAY,
   LAW_CORPORATE,
   LAW_FREESPEECH,
   LAW_FLAGBURNING,
   LAW_GUNCONTROL,
   LAW_TAX,
   LAW_WOMEN,
   LAW_CIVILRIGHTS,
   LAW_DRUGS,
   LAW_IMMIGRATION,
   LAW_ELECTIONS,
   LAW_MILITARY,
   LAW_UNITEDNATIONS,
   LAW_PRISONS,
   LAW_TORTURE,
   LAW_BIODIVERSITY, // Terra Vitae addition
   LAW_RELIGION, // Terra Vitae addition
   LAW_AMERINDIANS, // Terra Vitae addition
   LAW_SUPERHUMANS, // Terra Vitae addition
   LAWNUM
};

struct datest
{
   long mac_id;
   vector<Creature *> date;
   short timeleft;
   int city;
   datest() : timeleft(0) { }
   ~datest() { delete_and_clear(date); }
};

enum RecruitTasks
{
   TASK_NONE,
   TASK_COMMUNITYSERVICE,
   TASK_ACTIVISM,
   TASK_CRIMES,
   TASK_BUYWEAPON,
   TASK_ARRESTED,
   TASKNUM
};

struct recruitst
{
   long recruiter_id;
   Creature* recruit;
   short timeleft;
   char level,eagerness1,task;
   recruitst();
   ~recruitst();
   char eagerness();
};

enum Crimes
{
   CRIME_STOLEGROUND,
   CRIME_UNLOCKEDDOOR,
   CRIME_BROKEDOWNDOOR,
   CRIME_ATTACKED_MISTAKE,
   CRIME_ATTACKED,
   CRIME_CARCHASE,
   CRIME_CARCRASH,
   CRIME_FOOTCHASE,
   CRIME_KILLEDSOMEBODY,
   CRIME_SHUTDOWNREACTOR,
   CRIME_POLICE_LOCKUP,
   CRIME_COURTHOUSE_LOCKUP,
   CRIME_PRISON_RELEASE,
   CRIME_JURYTAMPERING,
   CRIME_HACK_INTEL,
   CRIME_BREAK_SWEATSHOP,
   CRIME_BREAK_FACTORY,
   CRIME_HOUSE_PHOTOS,
   CRIME_CORP_FILES,
   CRIME_FREE_RABBITS,
   CRIME_FREE_BEASTS,
   CRIME_ARSON,
   CRIME_TAGGING,
   CRIME_ARMORY,
   CRIME_VANDALISM,
   CRIME_BANKVAULTROBBERY,
   CRIME_BANKTELLERROBBERY,
   CRIME_BANKSTICKUP,
   
   //Terra Vitae Crimes
   CRIME_CHURCH_FILES,
   CRIME_DISRUPT_WEDDING,
   CRIME_MAFIA_PHOTOS,
   CRIME_SAVE_TREES,
   
   CRIMENUM
};

enum NewsStories
{
   NEWSSTORY_MAJOREVENT,
   NEWSSTORY_SQUAD_SITE,
   NEWSSTORY_SQUAD_ESCAPED,
   NEWSSTORY_SQUAD_FLEDATTACK,
   NEWSSTORY_SQUAD_DEFENDED,
   NEWSSTORY_SQUAD_BROKESIEGE,
   NEWSSTORY_SQUAD_KILLED_SIEGEATTACK,
   NEWSSTORY_SQUAD_KILLED_SIEGEESCAPE,
   NEWSSTORY_SQUAD_KILLED_SITE,
   NEWSSTORY_CCS_SITE,
   NEWSSTORY_CCS_DEFENDED,
   NEWSSTORY_CCS_KILLED_SIEGEATTACK,
   NEWSSTORY_CCS_KILLED_SITE,
   NEWSSTORY_CARTHEFT,
   NEWSSTORY_MASSACRE,
   NEWSSTORY_KIDNAPREPORT,
   NEWSSTORY_NUDITYARREST,
   NEWSSTORY_WANTEDARREST,
   NEWSSTORY_DRUGARREST,
   NEWSSTORY_GRAFFITIARREST,
   NEWSSTORY_BURIALARREST,
   NEWSSTORY_ATHLETICARREST,
   NEWSSTORY_JOGGERSFINDDEATH,
   NEWSSTORY_RAID_CORPSESFOUND,
   NEWSSTORY_RAID_GUNSFOUND,
   NEWSSTORY_HOSTAGE_RESCUED,
   NEWSSTORY_HOSTAGE_ESCAPES,
   NEWSSTORY_CCS_NOBACKERS,
   NEWSSTORY_CCS_DEFEATED,
   NEWSSTORY_PRESIDENT_IMPEACHED,
   NEWSSTORY_PRESIDENT_BELIEVED_DEAD,
   NEWSSTORY_PRESIDENT_FOUND_DEAD,
   NEWSSTORY_PRESIDENT_FOUND,
   NEWSSTORY_PRESIDENT_KIDNAPPED,
   NEWSSTORY_PRESIDENT_MISSING,
   NEWSSTORY_PRESIDENT_ASSASSINATED,
   NEWSSTORY_TV_LEADER_KILLED, //Terra Vitae addition
    NEWSSTORY_CIVILWAR_STARTED,
    NEWSSTORY_CIVILWAR_BATTLE,
    NEWSSTORY_CIVILWAR_CITYCAPTURED,
    NEWSSTORY_CIVILWAR_ARMYVANQUISHED,
   
   NEWSSTORY_FACTIONDEFEAT_POLICE,
   NEWSSTORY_FACTIONDEFEAT_CORPORATIONS,
   NEWSSTORY_FACTIONDEFEAT_CIA,
   NEWSSTORY_FACTIONDEFEAT_CCS,
//   NEWSSTORY_FACTIONDEFEAT_FIREMEN,
   NEWSSTORY_FACTIONDEFEAT_SUPERHEROES,
   NEWSSTORY_FACTIONDEFEAT_SUPERCRIMINALS,
   NEWSSTORY_FACTIONDEFEAT_MAFIA,
   NEWSSTORY_FACTIONDEFEAT_GANGS,
//   NEWSSTORY_FACTIONDEFEAT_NEC,
   NEWSSTORY_FACTIONDEFEAT_AMRADIO,
   NEWSSTORY_FACTIONDEFEAT_CABLENEWS,
   NEWSSTORY_FACTIONDEFEAT_CHURCH,
    NEWSSTORY_FACTIONDEFEAT_MURDERERS,
    NEWSSTORY_FACTIONDEFEAT_SPORTSTEAMS,
   
   NEWSSTORYNUM
};

//Terra Vitae constants
enum TVDeathStoryType
{
   TVDEATH_ABANDON_LCS,
   TVDEATH_AIRFORCE,
   TVDEATH_BLED_OUT,
   TVDEATH_BURNED,
   TVDEATH_CARBOMB,
   TVDEATH_CAR_CRASH,
   TVDEATH_COMBAT_SHOT_HEAD,
   TVDEATH_COMBAT_SHOT_HEART,
   TVDEATH_SECRET_SHOT_HEAD,
   TVDEATH_SECRET_SHOT_HEART,
   TVDEATH_SECRET_BLEDOUT,
   TVDEATH_SECRET_BURNED,
   TVDEATH_CONVERTED,
   TVDEATH_DEAD_IN_PRISON,
   TVDEATH_EXECUTED_ELEGANT,
   TVDEATH_EXECUTED_JUSTICE,
   TVDEATH_EXECUTED_LCS,
   TVDEATH_INJURIES,
   TVDEATH_INTERROGATION,
   TVDEATH_KIDNAP_CAR_CRASH,
   TVDEATH_KILLED_DURING_ARREST,
   TVDEATH_OLD_AGE,
   TVDEATH_RECAPTURED,
   TVDEATH_SNIPER,
   TVDEATH_STARVATION,
   TVDEATH_SUICIDE,
   TVDEATH_TRAP,
   TVDEATHNUM,
   TVDEATH_SIEGE_SURRENDER //This must come last because it is then added to the siege type.
};

enum LiberalContactDeathType
{
   LIBERALDEATH_ABANDONDED_LCS, //This one must be at position 0
   LIBERALDEATH_EXECUTED_LCS,
   LIBERALDEATH_POLICEBRUTALITY,
   LIBERALDEATH_DEATHSQUAD,
   LIBERALDEATH_COMBAT_GENERAL,
   LIBERALDEATH_CARCRASH,
   LIBERALDEATH_CONVERTED,
};




struct newsstoryst
{
   // A story can be saved before the paper assigns its priority and pages.
   // Initialize fields that only some kinds of stories fill in.
   short type = 0, view = 0;
   char claimed = 1;
   int politics_level = 0, violence_level = 0;
   short godeeplong = 0;
   Creature *cr = nullptr;
   int deathtype = 0, leadersex = 0;
   char LeaderName[100] = {};
   char AttackerArmyName[100] = {};
   char DefenderArmyName[100] = {};
   vector<int> crime;
   long loc = -1, priority = 0, page = 0, guardianpage = 0;
   char positive = 0;
   short siegetype = 0;
};

#include "news/news.h"

#define SLOGAN_LEN 80

struct highscorest
{
   char valid,endtype,slogan[SLOGAN_LEN];
   int month,year,stat_recruits,stat_kidnappings,stat_dead,stat_kills,stat_funds,stat_spent,stat_buys,stat_burns;
};

#define SCORENUM 5

enum EndTypes
{
   END_WON,
   END_TRUEWON,
   END_HICKS,
   END_CIA,
   END_POLICE,
   END_CORP,
   END_REAGAN,
   END_DEAD,
   END_PRISON,
   END_EXECUTED,
   END_DATING,
   END_HIDING,
   END_DISBANDLOSS,
   END_DISPERSED,
   END_CCS,
   END_FIREMEN,
   END_STALIN,
   END_WILDERNESS,
   END_ICA,
   END_CHURCH,
   END_MAFIA,
   END_GANGS,
   END_SUPERHEROES,
   END_SUPERCRIMINALS,
   END_SUPERVILLAIN,
   END_TERRAVITAE,
   END_MURDERERS,
   END_REVOLUTION,
   END_SECRET,
   END_EXTINCTION,
   ENDNUM
};

enum ReportTypes
{
   REPORT_NEWS,
   REPORT_OPINION,
   REPORT_ATTACK,
   REPORTNUM
};

enum Execs
{
   EXEC_PRESIDENT,
   EXEC_VP,
   EXEC_STATE,
   EXEC_ATTORNEY,
   EXECNUM
};

enum PoliticalParties
{
   LIBERAL_PARTY,
   CONSERVATIVE_PARTY,
   STALINIST_PARTY,
   PARTYNUM
};

// full house (100%) - for looping thru full house
#define HOUSENUM 435
// just over half of house (50%+1) - to pass bills
#define HOUSEMAJORITY 218
// 3/5 of house - has no significance other than in seeing if you won game
#define HOUSECOMFYMAJORITY 261
// 2/3 of house - to override veto or pass constitutional amendment
#define HOUSESUPERMAJORITY 290
// full senate (100%) - for looping thru full senate
#define SENATENUM 100
// just over half of senate(50%+1) - to bass bills
#define SENATEMAJORITY 51
// 3/5 of senate - to break filibuster in real world, but in game, has no significance other than seeing if you won
#define SENATECOMFYMAJORITY 60
// 2/3 of senate - to override veto or pass constitutional amendment
#define SENATESUPERMAJORITY 67
// full court (100%) - for looping thru full court
#define COURTNUM 9
// just over half of court (50%+1) - to make majority rulings
#define COURTMAJORITY 5
// 2/3 of court - has no significance other than seeing if you won game
#define COURTSUPERMAJORITY 6
// all states (100%) - for looping thru all states
#define STATENUM 50
// 3/4 of states (75%) - needed to pass constitutional amendments
#define STATESUPERMAJORITY 37
// number of hits wilderness health can take
#define WILDERNESS_HEALTH_MAXIMUM 48
// number of hits NEC can take before needing to regenerate
#define NEC_STRENGTH_MAXIMUM 12

#define POLITICIAN_NAMELEN 80

enum TalkModes
{
   TALKMODE_START,
   TALKMODE_RENTING,
   TALKMODE_ISSUES,
   TALKMODENUM
};

enum ReviewModes
{
   REVIEWMODE_LIBERALS,
   REVIEWMODE_HOSTAGES,
   REVIEWMODE_CLINIC,
   REVIEWMODE_JUSTICE,
   REVIEWMODE_SLEEPERS,
   REVIEWMODE_DEAD,
   REVIEWMODE_AWAY,
   REVIEWMODENUM
};

enum SortingChoices
{
   SORTING_NONE,
   SORTING_NAME,
   SORTING_LOCATION_AND_NAME,
   SORTING_SQUAD_OR_NAME,
   SORTINGNUM
};

enum ActiveSortingChoices
{
   SORTINGCHOICE_LIBERALS, //They're prefixed SORTINGCHOICE because they're used as
   SORTINGCHOICE_HOSTAGES, //array indices for the array activesortingchoice.
   SORTINGCHOICE_CLINIC,   //activesortingchoice holds the chosen way to sort the lists.
   SORTINGCHOICE_JUSTICE,
   SORTINGCHOICE_SLEEPERS,
   SORTINGCHOICE_DEAD,
   SORTINGCHOICE_AWAY,
   SORTINGCHOICE_ACTIVATE,
   SORTINGCHOICE_ACTIVATESLEEPERS,
   SORTINGCHOICE_ASSEMBLESQUAD,
   SORTINGCHOICE_BASEASSIGN,
   SORTINGCHOICENUM
};

/*
   Declarations for every function grouped by folder and file.
   Created by jonathansfox.
*/

/* This is declared again lower down, just needed here for this header. */
std::string tostring(long i);

/* end the game and clean up */
void end_game(int err=EXIT_SUCCESS);


/*******************************************************************************
*
*                             Logging Stuff
*                             Folder: "log"
*
*******************************************************************************/

//TODO: Make NEWLINEMODE_LOGFILES_DEFAULT, NEWLINEMODE_GAMELOG, and OVERWRITE_GAMELOG set by the cfg.
//Whether or not it should autonewline logfiles by defualt.
#define NEWLINEMODE_LOGFILES_DEFAULT 1
//Whether or not it should autonewline the gamelog.
#define NEWLINEMODE_GAMELOG 2
//Whether or not it should overwrite the gamelog every time the game starts.
#define OVERWRITE_GAMELOG false

//The filepath of the gamelog.
//TODO: Make this be set via the cfg.
#define GAMELOG_FILEPATH "gamelog.txt"

#include "log/log.h"


/*******************************************************************************
*
*                                Common Stuff
*                                Folder: "common"
*
*******************************************************************************/

/*
 commondisplay.cpp
*/
// Sets the text color to the thematic color for the given alignment
// extended_range forces colors to be set on a 5 point scale instead
// of just basic liberal-moderate-conservative
void set_alignment_color(signed char alignment,bool extended_range=false);
/* Sets the text color per activity type */
void set_activity_color(long activity_type);
/* location and squad header */
void locheader();
/* party info at top of screen */
void printparty();
/* location info at top of screen */
void printlocation(long loc);
/* character info at top of screen */
void printcreatureinfo(Creature *cr,unsigned char knowledge=255);
/* full character sheet (with surrounding interface) */
void fullstatus(int p);
/* full screen character sheet, just skills */
void printliberalskills(Creature &cr);
/* full screen character sheet */
void printliberalstats(Creature &cr);
/* Full screen character sheet, crime sheet */
void printliberalcrimes(Creature &cr);
/* draws a horizontal line across the screen */
void makedelimiter(int y=8,int x=0);
/* prints a character's health description (One Leg, Liberal, NearDETH...) */
void printhealthstat(Creature &g,int y,int x,char smll);
/* prints amount of money the player has, with optional formatting */
void printfunds(int y=0,int offset=1,const char* prefix="Money: ");
/* prints a short blurb showing how to page forward */
void addnextpagestr();
/* prints a short blurb showing how to page back */
void addprevpagestr();
/* prints a long blurb showing how to page forward and back */
void addpagestr();
/* Variants of addch and mvaddch that work on chars and use translateGraphicsChar(), fixing display of extended characters */
inline int addchar(char ch) { return addch(translateGraphicsChar(ch)); }
inline int mvaddchar(int y,int x,char ch) { return mvaddch(y,x,translateGraphicsChar(ch)); }
inline int addchar(char ch,Log &log) { log.record(ch); return addchar(ch); }
inline int mvaddchar(int y,int x,char ch,Log &log) { log.record(ch); return mvaddchar(y,x,ch); }
/* Redefining addstr() and mvaddstr() so they use addchar() and mvaddchar(), fixing display of extended characters */
#undef addstr
inline int addstr(const char* text) { int ret=ERR; for(int i=0;i<len(text);i++) ret=addchar(text[i]); return ret; }
#undef mvaddstr
inline int mvaddstr(int y,int x,const char* text) { int ret=move(y,x); if(ret!=ERR) ret=addstr(text); return ret; }
/* Various wrappers to addstr() and mvaddstr() which handle permutations of:
   - Including or not including the gamelog for external message logging
   - std::string or c-style char arrays */
inline int addstr(const char *text,Log &log) { log.record(text); return addstr(text); }
inline int mvaddstr(int y,int x,const char *text,Log &log) { log.record(text); return mvaddstr(y,x,text); }
inline int addstr(const std::string& text) { int ret=ERR; for(int i=0;i<len(text);i++) ret=addchar(text[i]); return ret; }
inline int addstr(const std::string& text, Log &log) { log.record(text); return addstr(text); }
inline int mvaddstr(int y,int x,const std::string& text) { int ret=move(y,x); if(ret!=ERR) ret=addstr(text); return ret; }
inline int mvaddstr(int y,int x,const std::string& text,Log &log) { log.record(text); return mvaddstr(y,x,text); }
/* These wrappers convert numbers to text */
inline int addstr(long num) { return addstr(tostring(num)); }
inline int addstr(long num,Log &log) { return addstr(tostring(num),log); }
inline int mvaddstr(int y,int x,long num) { return mvaddstr(y,x,tostring(num)); }
inline int mvaddstr(int y,int x,long num,Log &log) { return mvaddstr(y,x,tostring(num),log); }
/* addstr with formatted output */
int addstr_f(const char * format,...);
/* mvaddstr with formatted output */
int mvaddstr_f(int y,int x,const char * format,...);
/* addstr with formatted output and logging */
int addstr_fl(Log &log,const char * format,...);
/* mvaddstr with formatted output and logging */
int mvaddstr_fl(int y,int x,Log &log,const char * format,...);
/* Terra Vitae: gets the alignment color of a revolutionary army */
int get_army_alignment_color(int armyindex);

/*
 commonactions.cpp
*/
/* common - test for possible game over */
char endcheck(char cause=-1);
/* common - tests if the person is a wanted criminal */
bool iscriminal(Creature &cr);
/* common - sends somebody to the hospital */
void hospitalize(int loc,Creature &patient);
/* common - determines how long a creature's injuries will take to heal */
int clinictime(Creature &g);
/* common - applies a crime to everyone in the active party */
void criminalizeparty(short crime);
/* common - applies a crime to everyone in a location, or the entire LCS */
void criminalizepool(short crime,long exclude=-1,short loc=-1);
/* common - applies a crime to a person */
void criminalize(Creature &cr,short crime);
/* common - gives juice to everyone in the active party */
void juiceparty(long juice,long cap);
/* common - gives juice to a given creature */
void addjuice(Creature &cr,long juice,long cap);
/* common - removes the liberal from all squads */
void removesquadinfo(Creature &cr);
/* common - purges empty squads from existance */
void cleangonesquads();
/* common - moves all squad members and their cars to a new location */
void locatesquad(squadst *st,long loc);
/* common - assigns a new base to all members of a squad */
void basesquad(squadst *st,long loc);
/* common - shifts public opinion on an issue */
void change_public_opinion(int v,int power,char affect=1,char cap=100);
/* returns the amount of heat associated with a given crime */
int lawflagheat(int lawflag);
/* Determines the number of subordinates a creature may command */
int maxsubordinates(const Creature& cr);
/* Determines the number of subordinates a creature may recruit,
   based on their max and the number they already command */
int subordinatesleft(const Creature& cr);
// Determines the number of love slaves a creature has
int loveslaves(const Creature& cr);
/* Determines the number of loveslaves a creature may recruit,
   based on their max and the number they already command */
int loveslavesleft(const Creature& cr);
// Determines the number of recruitment meetings a creature has scheduled
int scheduledmeetings(const Creature& cr);
// Determines the number of dates a creature has scheduled
int scheduleddates(const Creature& cr);
/* common - random issue by public interest */
int randomissue(bool core_only=0);
// Picks a random option, based on the weights provided
int choose_one(const int * weight_list,int number_of_options,int default_value);
// Prompt to convert a new recruit into a sleeper
void sleeperize_prompt(Creature &converted,Creature &recruiter,int y);
/* common - Sort a list of creatures.*/
void sortliberals(std::vector<Creature *>& liberals,short sortingchoice,bool dosortnone=false);
/* common - Functions used when sorting vectors of creatures. */
bool sort_none(const Creature* first,const Creature* second);
inline bool sort_name(const Creature* first,const Creature* second) { return strcmp(first->name,second->name)<0; }
bool sort_locationandname(const Creature* first,const Creature* second);
bool sort_squadorname(const Creature* first,const Creature* second);
/* common - Prompt to decide how to sort liberals.*/
void sorting_prompt(short listforsorting);
/* common - Returns appropriate sortingchoice enum value for a reviewmode enum value.
            (Is currently unnecessary unless the enums are changed.)*/
short reviewmodeenum_to_sortingchoiceenum(short reviewmode);
/* common - Display a list of options and return choice. */
int choiceprompt(const string &firstline,const string &secondline,
                 const vector<string> &option,const string &optiontypename,
                 bool allowexitwochoice,const string &exitstring="");
/* common - Displays a list of things to buy and returns an int corresponding
            to the index of the chosen thing in the nameprice vector. */
int buyprompt(const string &firstline,const string &secondline,
              const vector< pair<string,int> > &nameprice,int namepaddedlength,
              const string &producttype,const string &exitstring);
/* common - tells how many total members a squad has (including dead members) */
int squadsize(const squadst *st);
/* common - tells how many members a squad has who are alive */
int squadalive(const squadst *st);
/* common - Finds the gender of the Terra Vitae leader and returns a pronoun */
const char *tv_leader_hisher();
/* common - criminalizes (or not) depending on sexual freedom laws and skills */
void check_for_sexual_crimes(Creature &master, Creature &slave, char circumstance);
/* common - adds influence to all lobbies of the appropriate creature type directed by their influence */
void adjust_lobby_influence(int creaturetype, int magnitude);
/* common - finds out how often super-powered minions should spawn in a particular city */
int get_supervillain_minion_probability_by_city(int city);
/* common - determines whether an offendable faction has been defeated / empowered by movies */
int faction_movie_victory(int factionstoryid);
/* common - Gets the law corresponding to a view for movie-to-army uses */
int get_law_from_view (int view);
/* common - Finds out if murderers are offended by an action */
void check_murderer_offense(int lawflag);
/* common - recalls the combat strength of a revolutionary army including its local and global impacts */
int find_army_strength(int armyindex);
/* common - determines if the game/civil war has ended due to the defeat of armies */
void army_end_check(bool initial);
/* common - determines the alignment of a politian installed by a victorious revolutionary army */
int army_get_politician_alignment(int armynum, bool ispresident);
/* common - determines if a faction can besiege the player depending on the controlling army */
int army_can_siege(int factiontype, int factionmod, int siteid);
/* common - finds the index of the revolutionary army that controls a location */
int get_army_for_location(int siteid);
/* common - calculates the minimum of two integer values */
int min_int(int num1, int num2);
/* common - calculates the maximum of two integer values */
int max_int(int num1, int num2);

/*
 consolesupport.cpp
*/
void set_color(short f,short b,bool bright,bool blink=false);
void translategetch(int &c);
void translategetch_cap(int &c);
/* Refreshes the screen, empties the keyboard buffer, waits for a new key to be pressed, and returns the key pressed */
int getkey();
/* Variant of getkey() that doesn't make all letters lowercase */
int getkey_cap();
/* Empties the keyboard buffer, and returns most recent key pressed, if any */
int checkkey();
/* Variant of checkkey() that doesn't make all letters lowercase */
int checkkey_cap();
#ifdef CH_USE_UNICODE
  bool setup_unicode();
#endif
void set_title (char *c);
void init_console();
#ifdef WIN32
void begin_cleartype_fix();
void end_cleartype_fix();
#endif

/*
 getnames.cpp
*/
std::string getactivity(activityst &act);
std::string gettitle(Creature &cr);
std::string getview(short view,bool shortname);
std::string getlaw(int l);
std::string cityname(); /* random city name */
/* Allow player to enter a name with an optional default name */
void enter_name(int y,int x,char *name,int len,const char *defname=NULL);
const char *getcityname(int cityid, int cityissite);
std::string getlawflag(int type);
std::string getmonth(int month,bool shortname=false);
std::string getalign(signed char alignment,bool capitalize=false);
std::string AmerindianName(bool shortname=false);
std::string getlocationtypename(int locationtype);
std::string getgenre(int genrenumber);
std::string getclassname(int activitytype);

/*
 translateid.cpp
*/
/* transforms a squad id number into the index of that squad in the global vector */
int getsquad(int id);
/* transforms a car id number into the index of that car in the global vector */
int id_getcar(int id);
/* transforms a creature id number into the index of that person in the pool */
int getpoolcreature(int id);
/* transforms a vehicle type id into the index of that vehicle type in the global vector */
int getvehicletype(int id);
/* transforms a vehicle type idname into the index of that vehicle type in the global vector */
int getvehicletype(const string &idname);
/* transforms a clip type id into the index of that clip type in the global vector */
int getcliptype(int id);
/* transforms a clip type name into the index of that clip type in the global vector */
int getcliptype(const string &idname);
/* transforms a weapon type id into the index of that weapon type in the global vector */
int getweapontype(int id);
/* transforms a weapon type name into the index of that weapon type in the global vector */
int getweapontype(const string &idname);
/* transforms a armor type id into the index of that armor type in the global vector */
int getarmortype(int id);
/* transforms a armor type name into the index of that armor type in the global vector */
int getarmortype(const string &idname);
/* transforms a loot type id into the index of that loot type in the global vector */
int getloottype(int id);
/* transforms a loot type name into the index of that loot type in the global vector */
int getloottype(const string &idname);
/* transforms a CreatureTypes value into a pointer to that creature type */
const CreatureType* getcreaturetype(short crtype);
/* transforms a creature type name into a pointer to that creature type */
const CreatureType* getcreaturetype(const std::string& crtype);

/*
 equipment.cpp
*/
/* prompt user to enter an amount of items to equip, move, or sell */
long prompt_amount(long min, long max);
/* review squad equipment */
void equip(vector<Item *> &loot,int loc);
/* lets you pick stuff to stash/retrieve from one location to another */
void moveloot(vector<Item *> &dest,vector<Item *> &source);
/* equipment - assign new bases to the equipment */
void equipmentbaseassign();
/* combines multiple items of the same type into stacks */
void consolidateloot(vector<Item *> &loot);
/* compares two items, used in sorting gear */
char itemcompare(Item *a,Item *b);
/* check if the squad has a certain weapon */
char squadhasitem(squadst &sq,int type,int subtype);

/*
 stringconversion.cpp
*/
std::string tostring(long i);
// Numeric defaults must keep their owning string alive until input returns.
/* Tries to determine boolean value of a string. Returns 1 for true, 0 for false
   and -1 if unable to determine. */
int stringtobool(std::string boolstr);
/* These strcpy, strncpy, and strcat wrappers handle std:strings */
inline char* strcpy(char* dest, const std::string& src) { return strcpy(dest,src.c_str()); }
inline char* strncpy(char* dest, const std::string& src, size_t maxlen) { return strncpy(dest,src.c_str(),maxlen); }
inline char* strcat(char* dest, const std::string& src) { return strcat(dest,src.c_str()); }
/* These strcpy and strcat wrappers handle numbers */
inline char* strcpy(char* dest, long src) { return strcpy(dest,tostring(src)); }
inline char* strcat(char* dest, long src) { return strcat(dest,tostring(src)); }
/* This wrapper allows atoi to handle std::strings */
inline int atoi(const std::string& str) { return atoi(str.c_str()); }
/* This wrapper allows atof to handle std::strings */
inline double atof(const std::string& str) { return atof(str.c_str()); }
short creaturetype_string_to_enum(const std::string& ctname);
int attribute_string_to_enum(const std::string& attribute);
int skill_string_to_enum(std::string skillname);
int gender_string_to_enum(const std::string& gender);
int severtype_string_to_enum(const std::string& severtype);

/*
 creature.cpp
*/
// Add an age estimate to a person's name
void add_age(Creature& person);
/* rolls up a creature's stats and equipment */
void makecreature(Creature &cr,short type);
/* fills a string with a proper name */
void generate_name(char *str, char gender = GENDER_NEUTRAL);
/* get a first and last name for the same person */
void generate_name(char *first, char *last, char gender = GENDER_NEUTRAL);
/* get a first, middle, and last name for the same person */
void generate_long_name(char *first, char *middle, char *last, char gender = GENDER_NEUTRAL);
/* gets a random first name */
void firstname(char *str, char gender = GENDER_NEUTRAL);
/* gets a random last name */
void lastname(char *str, bool archconservative=false);
/* ensures that the creature's work location is appropriate to its type */
bool verifyworklocation(Creature &cr, char test_location=-1, char test_type=-1);
/* turns a creature into a conservative */
void conservatise(Creature &cr);
/* turns a creature into a liberal */
void liberalize(Creature &cr,bool rename=true);
/* gives a cover name to CCS members */
void nameCCSMember(Creature &cr);
/* TERRA VITAE: adjusts the creature array based on supervillain type */
void adjust_creature_array_by_supervillain(int *Array, int type);
/* TERRA VITAE: alters the strength of a revolutionary army as a result of a creature dying or being liberalized */
void creature_adjust_army_strength(int creaturetype, int direction);

/*
 creaturetypes.cpp
 */
/* TERRA VITAE: makes a super-powered individual from classes */
void make_super(Creature *MySuper, int quality, int natural, int monstrous, int powered, int magical, int armored, int forcedattribute);
/* TERRA VITAE: makes a minion of a supervillain */
void make_super_minion(Creature *MyMinion, int supervillainindex);


/*
 misc.cpp
*/
/* pick a descriptor acronym */
void sexdesc(char *str);
/* what kind of person? */
void sexwho(char *str);
/* seeking acronym */
void sexseek(char *str);
/* what type of sex? */
void sextype(char *str);
/* generate a vanity plate for the squad. */
//void vanity(char *str);
/* return a letter, number, or one of either. */
void chooseLetterOrNumber(char *str,int type);
/* generate a non-vanity plate for the squad. */
void plate(char *str);
/* name of a state (random state, by default) */
const char* statename(int state=-1);
/* endgame - converts an integer into a roman numeral for amendments */
void romannumeral(int amendnum);
/* code for bool Interval::set_interval(const string& interval); is also in misc.cpp */
/* Crashes the program in the event of a fatal exception in lobby code */
void exit_fatal_exception(const char *function, const char *circumstance, const char *perpetrator, int specific);


/*
 help.cpp
*/
/* Generates help page on activities. Just supply Activity type as an int */
void HelpActivities(int activity);


/*******************************************************************************
*
*                             Title Screen and New Game
*                             Folder: "title"
*
*******************************************************************************/

/*
 titlescreen.cpp
*/
void mode_title();

/*
 initfile.cpp
*/
/* Handles a init.txt line */
void setconfigoption(std::string name, std::string value);
/* Loads and parses init.txt */
void loadinitfile();

/*
 highscore.cpp
*/
/* displays the high score board */
void viewhighscores(int musicoverride=MUSIC_OFF);
/* loads the high scores file */
void loadhighscores();
/* saves a new high score */
void savehighscore(char endtype);

/*
 newgame.cpp
*/
/* new game options screen */
void setup_newgame();
/* creates your founder */
void makecharacter();
/* loads lobbies from file in art/ directory and inputs them into the game */
void initialize_lobbies(const char *filename);
/* loads armies from file in art/ directory and inputs them into the game */
void initialize_revolutionary_armies(const char *filename);

/*
 additionalchars.cpp
 */
int MTAddCharacterThread(Creature *Contact, const char *Name, int Thread);
int CoHMakeCharacterStats(Creature *Subject, const char *Origin, const char *Archetype, const char *PrimaryPowerset, const char *SecondaryPowerset, const char *Alignment);
int CreateSignificantOther(Creature *Contact, int maritalstatus, int attractiveness);
int MTMakeCharacterStats(Creature *Subject, const char *Groups, int spouseattractiveness, int skill, int grace, const char *Weapons, int attractiveness, const char *BodyType, const char *CharacterType);
Creature *MakeRecruiterCharacter(int isfounder, int sex, int home, Creature* Contact, int type, const char *Weapons, int XP, int Cha, int Con, int Int, int Diplomacy, int Seduction, int Psychology, int followers);
int MTSetupRequisiteSkill(Creature *Subject, int skillnum, int forcedvalue);
int MTSetupRequisiteAttribute(Creature *Subject, int attributenum, int forcedvalue);
void SeekRecruitSpouse(Creature &Recruit, int issleeper, int y); 
void CheatCodeActivation(Creature *Subject);

/*
 saveload.cpp
*/
/* handles saving */
void savegame(const char *str);
/* loads the game from saveTV1.6.dat */
char load();
/* deletes saveTV1.6.dat (used on endgame and for invalid save version) */
void reset();


/*******************************************************************************
*
*                        The Main Game Screen: Base Mode
*                        Folder: "basemode"
*
*******************************************************************************/

/*
 basemode.cpp
*/
void mode_base();

/*
 baseactions.cpp
*/
/* base - burn the flag */
void burnflag();
/* base - new slogan */
void getslogan();
/* base - reorder party */
void orderparty();
/* base - go forth to stop evil */
void stopevil();
/* base - invest in this location */
void investlocation();
/* base - assign a vehicle to this squad */
void setvehicles();

/*
 liberalagenda.cpp
*/
/* base - liberal agenda */
bool liberalagenda(signed char won);
/* base - liberal agenda - disband */
bool confirmdisband();

/*
 activate_sleepers.cpp
*/
/* base - activate the uninvolved */
void activate_sleepers();
void activate_sleeper(Creature *cr);

/*
 activate.cpp
*/
/* base - activate the uninvolved */
void activate();
void activate(Creature *cr);
void activatebulk();
/* base - activate - hostages */
void select_tendhostage(Creature *cr);
long select_hostagefundinglevel(Creature *cr,Creature *hs);
/* activation-based recruitment */
int recruitFindDifficulty(int creatureType);
char* recruitName(int creatureType);
void recruitSelect(Creature &cr);
/* base - activate - make clothing */
void select_makeclothing(Creature *cr);
int armor_makedifficulty(Armor& type,Creature *cr); //Replace with Armor class method? -XML
int armor_makedifficulty(ArmorType& type,Creature *cr); //Replace with Armor class method? -XML
/* base - activate - trouble */
long select_troublefundinglevel(Creature *cr);
/* base - activate - select a topic to write about */
char select_view(Creature *cr,int &v);

/*
 reviewmode.cpp
*/
/* base - review and reorganize liberals */
void review();
void review_mode(short mode);
/* base - review - assemble a squad */
void assemblesquad(squadst *cursquad);
/* base - review - assign new bases to the squadless */
void squadlessbaseassign();
/* base - review - promote liberals */
void promoteliberals();
void sortbyhire(vector<Creature *> &temppool,vector<int> &level);
/* Terra Vitae: displays lobbies */
void view_lobbies();
/* Terra Vitae: displays movie characters */
void view_movie_characters();
/* Terra Vitae: displays revolutionary armies */
void view_armies();

/*******************************************************************************
*
*                             Fighting Evil: Site Mode
*                             Folder: "sitemode"
*
*******************************************************************************/

/*
 sitemode.cpp
*/
void mode_site(short loc);
void mode_site();
/* site - determines spin on site news story, "too hot" timer */
void resolvesite();
/* behavior when the player bumps into a door in sitemode */
void open_door(bool restricted);
/* re-create site from seed before squad arrives */
void initsite(Location &loc);
/* recursive dungeon-generating algorithm */
void generateroom(int rx,int ry,int dx,int dy,int z=0);
/* marks the area around the specified tile as explored */
void knowmap(int locx,int locy,int locz);

/*
 newencounter.cpp
*/
/* generates a new random encounter */
void prepareencounter(short type,char sec);
/* generates a new siege encounter */
char addsiegeencounter(char type);
/* rolls up a random creature type according to the passed weighting array */
int getrandomcreaturetype(int cr[CREATURENUM]);

/*
 sitedisplay.cpp
*/
/* prints the 'map graphics' on the bottom right */
void printsitemap(int x,int y,int z);
void printblock(int x,int y,int z,int px,int py);
/* prints the names of creatures you see */
void printencounter();
/* prints the names of creatures you see in car chases */
void printchaseencounter();
/* blanks a part of the screen */
void clearcommandarea();
void clearmessagearea(bool redrawmaparea=true);
void clearmaparea(bool lower=true,bool upper=true);

/*
 miscactions.cpp
*/
/* unlock attempt */
char unlock(short type,char &actual);
/* bash attempt */
char bash(short type,char &actual);
/* computer hack attempt */
char hack(short type,char &actual);
/* run a radio broadcast */
char radio_broadcast();
/* run a tv broadcast */
char news_broadcast();
/* rescues people held at the activeparty's current location */
void partyrescue(short special);
/* everybody reload! */
void reloadparty(bool wasteful=false);

/*
 mapspecials.cpp
*/
void special_bouncer_assess_squad();
void special_bouncer_greet_squad();
void special_lab_cosmetics_cagedanimals();
void special_readsign(int sign);
void special_nuclear_onoff();
void special_lab_genetic_cagedanimals();
void special_policestation_lockup();
void special_courthouse_lockup();
void special_courthouse_jury();
void special_prison_control(short prison_control_type);
void special_intel_supercomputer();
void special_sweatshop_equipment();
void special_polluter_equipment();
void special_house_photos();
void special_corporate_files();
void special_radio_broadcaststudio();
void special_news_broadcaststudio();
void special_graffiti();
void special_armory();
void special_display_case();
void special_security_checkpoint();
void special_security_metaldetectors();
void special_security_secondvisit();
void special_bank_teller();
void special_bank_money();
void special_bank_vault();
void special_ccs_boss();
void special_oval_office();
void special_terra_vitae_office(); //Terra Vitae mod
void special_terra_vitae_bed(); //Terra Vitae mod
void special_wilderness_tree(); //Terra Vitae mod
void special_church_altar(); //Terra Vitae mod
void special_church_safe(); //Terra Vitae mod
void special_mafia_files(); //Terra Vitae mod
void special_mafia_don(); //Terra Vitae mod
void special_evil_supervillain(); //Terra Vitae mod
void special_evil_trap(); //Terra Vitae mod

void special_movies_script(); //Ed Boy's movie mod
void special_movies_funds(); //Ed Boy's movie mod
void special_movies_lead(); //Ed Boy's movie mod
void special_movies_director(); //Ed Boy's movie mod

/*
 talk.cpp
*/
/* bluff, date, issues */
char talk(Creature &a,int t);

/*
 stealth.cpp
*/
/* checks if your liberal activity is noticed */
void noticecheck(int exclude,int difficulty=DIFFICULTY_EASY);
/* checks if your liberal behavior/attack alienates anyone */
char alienationcheck(char mistake);
/* checks if conservatives see through your disguise */
void disguisecheck(int encounter_timer);
/* checks if a creature's weapon is suspicious or illegal */
char weaponcheck(const Creature &cr,bool metaldetect=false);
/* checks if a creature's uniform is appropriate to the location */
char hasdisguise(const Creature &cr);
/* returns true if the entire site is not open to public */
char disguisesite(long type);

/*
 advance.cpp
*/
/* handles end of round stuff for everyone */
void creatureadvance();
/* handles end of round stuff for one creature */
void advancecreature(Creature &cr);

/*******************************************************************************
*
*                        Combat and Chase Sequences
*                        Folder: "combat"
*
*******************************************************************************/

/*
 fight.cpp
*/
/* attack handling for each side as a whole */
void youattack(char player_aim_choice);
void enemyattack();
/* attack handling for an individual creature and its target */
void attack(Creature &a,Creature &t,char mistake,char &actual,int aimchoice,bool force_melee=false);
void specialattack(Creature &a,Creature &t,char &actual);
/* modifies a combat roll based on the creature's critical injuries */
void healthmodroll(int &aroll,Creature &a);
/* adjusts attack damage based on armor, other factors */
void damagemod(Creature &t,char &damtype,int &damamount,char hitlocation,char armorpenetration,int &mod);
/* destroys armor, masks, drops weapons based on severe damage */
void severloot(Creature &cr,vector<Item *> &loot);
/* damages the selected armor if it covers the body part specified */
void armordamage(Armor &armor,int bp,int damamount);
/* blood explosions */
void bloodblast(Armor* armor);
/* kills the specified creature from the encounter, dropping loot */
void delenc(short e,char loot);
/* generates the loot dropped by a creature when it dies */
void makeloot(Creature &cr,vector<Item *> &loot);
/* abandoned liberal is captured by conservatives */
void capturecreature(Creature &t);
/* checks if the creature can fight and prints flavor text if they can't */
char incapacitated(Creature &a,char noncombat,char &printed);
/* describes a character's death */
void adddeathmessage(Creature &cr);
/* pushes people into the current squad (used in a siege) */
void autopromote(int loc);

/*
 chase.cpp
*/
bool chasesequence();
bool footchase();
void evasivedrive();
void evasiverun();
int driveskill(Creature &cr,Vehicle &v);
bool drivingupdate(short &obstacle);
void makechasers(long sitetype,long sitecrime);
bool obstacledrive(short obstacle,char choice);
bool dodgedrive();
void crashfriendlycar(int v);
void crashenemycar(int v);
void chase_giveup();
/* the next two functions force a chase sequence with a specific liberal */
bool footchase(Creature &cr);
bool chasesequence(Creature &cr,Vehicle &v);

/*
 haulkidnap.cpp
*/
/* prompt after you've said you want to kidnap someone */
void kidnapattempt();
/* prompt after you've said you want to release someone */
void releasehostage();
/* roll on the kidnap attempt and show the results */
bool kidnap(Creature &a,Creature &t,bool &amateur);
/* hostage freed due to host unable to haul */
void freehostage(Creature &cr,char situation);
/* haul dead/paralyzed */
void squadgrab_immobile(char dead);
/* names the new hostage and stashes them in your base */
void kidnaptransfer(Creature &cr);

/*******************************************************************************
*
*              End of Day Events
*              Folder: "daily"
*
*******************************************************************************/

/*
 daily.cpp
*/
void advanceday(char &clearformess,char canseethings);
/* squad members with no chain of command lose contact */
void dispersalcheck(char &clearformess);
/* promote a subordinate to maintain chain of command when boss is lost */
bool promotesubordinates(Creature &cr,char &clearformess);
/* daily - manages too hot timer and when a site map should be re-seeded and renamed */
void advancelocations();
/* daily - returns true if the site type supports high security */
char securityable(int type);
/* daily - seeds and names a site (will re-seed and rename if used after start) */
void initlocation(Location &loc);
/* daily - returns the number of days in the current month */
int monthday();
/* Terra Vitae mod - daily - completes secret mission of a particular type */
void complete_secret_mission(int missionskillplusone);
/* Terra Vitae mod - daily - creates a love-interest for a successful agent on a Terra Vitae secret mission */
void create_bond_girl(Creature *MyAgent, int missionskill);
/* Terra Vitae mod - daily - handles child conception*/
int check_child_conception(Creature *Bearer);
/* Terra Vitae mod - daily - determines if an individual is fertile enough to conceive*/
int check_fertility(Creature *Me);
/* Terra Vitae mod - daily - conceives a child*/
int conceive_child(Creature *Bearer, Creature *Sire);
/* Terra Vitae mod - daily - handles child gestation, bearing, and maturation */
void age_children();

/*
 activities.cpp
*/
/* adjust blog power */
void adjustblogpower(int &power);
/* hostage tending */
void tendhostage(Creature *cr,char &clearformess);
/* armor repair */
void repairarmor(Creature &cr,char &clearformess);
/* armor manufacture */
void makearmor(Creature &cr,char &clearformess);
/* search for polls */
void survey(Creature *cr);
/* misc activation related things */
void funds_and_trouble(char &clearformess);
/* steal a car */
bool stealcar(Creature &cr,char &clearformess);
bool carselect(Creature &cr,short &cartype);
/* get a wheelchair */
void getwheelchair(Creature &cr,char &clearformess);

/*
 shopsnstuff.cpp
*/
/* active squad visits the hospital */
void hospital(int loc);
/* active squad visits the pawn shop */
void pawnshop(int loc);
/* active squad visits the car dealership */
void dealership(int loc);
/* active squad visits the arms dealer */
void armsdealer(int loc);
/* active squad visits the department store */
void deptstore(int loc);
/* active squad visits the oubliette */
void halloweenstore(int loc);
/* choose buyer */
void choose_buyer(short &buyer);

/*
 date.cpp
*/
/* daily - date - dater p gets back from vacation */
char completevacation(datest &d,int p,char &clearformess);
/* daily - date - dater p goes on some dates */
char completedate(datest &d,int p,char &clearformess);
/* Determines what genre a dating-inspired movie will be */
int get_dating_movie_genre(int pornprob, int romprob, bool cannoir, bool canspy, Creature *Initiator, Creature *Target);

/*
 recruit.cpp
*/
/* automatic finding recruits from the activity screen */
char recruitment_activity(Creature &cr,char &clearformess);
/* daily - recruit - recruit meeting*/
char completerecruitmeeting(recruitst &d,int p,char &clearformess);

/*
 siege.cpp
*/
/* siege - updates upcoming sieges */
void siegecheck(char canseethings);
/* siege - updates sieges in progress */
void siegeturn(char clearformess);
/* siege - handles giving up */
void giveup();
/* siege - checks how many days of food left at the site */
int fooddaysleft(int loc);
/* siege - checks how many people are eating at the site */
int numbereating(int loc);
/* siege - prepares for massed combat outside the safehouse */
void sally_forth();
/* siege - prepares for entering site mode to fight the siege */
void escape_engage();
/* siege - what happens when you escaped the siege */
void escapesiege(char won);
/* siege - flavor text when you fought off the raid */
void conquertext();
/* siege - flavor text when you crush a CCS safe house */
void conquertextccs();
/* siege - flavor text for when you vanquish a supervillain */
void conquertextsupervillain(int index);
/* siege - "you are wanted for _______ and other crimes..." */
void statebrokenlaws(int loc);
void statebrokenlaws(Creature &cr);
/* siege - checks to see if Terra Vitae is besieged by conservatives independent of the LCS */
void tvsiegecheck(char canseethings);
/* siege - checks to see if you have religious infidels at the base that need to be burned at the stake */
bool location_check_for_witchcraft(int loc);
/* siege - checks to see if you super-powered criminals at the base */
bool location_check_for_supercriminals(int loc);
/* siege - checks to see if Terra Vitae defends against an attack on the wilderness */
bool resolve_wilderness_attack(int attacktype, int escalation);
/* siege - besieges Terra Vitae, and checks to see if it defends successfully */
bool resolve_siege_terra_vitae(int battlefield, int attacker, int escalation);
/* siege - makes sure that a besieging attacker is armed and conservative */
void ensure_is_armed(Creature &Enemy);

/*******************************************************************************
*
*                             End of Day News Stories
*                             Folder: "news"
*
*******************************************************************************/
/* news - determines the priority of a news story */
void setpriority(newsstoryst &ns);
/* news - show major news story */
void displaystory(newsstoryst &ns,bool liberalguardian,int header);
/* news - graphics */
void loadgraphics();
void displaycenterednewsfont(const std::string& str,int y);
void displaycenteredsmallnews(const std::string& str,int y);
void displaynewspicture(int p,int y);
/* news - constructs non-LCS related event stories */
void constructeventstory(char *story,short view,char positive);
/* news - draws the specified block of text to the screen */
void displaynewsstory(char *story,short *storyx_s,short *storyx_e,int y);
/* news - shows animated news stories */
void run_television_news_stories();
/* news - make some filler junk */
void generatefiller(char *story,int amount);
/* news - major newspaper reporting on lcs and other topics */
void majornewspaper(char &clearformess,char canseethings);

/*******************************************************************************
*
*                             End of Month Events
*                             Folder: "monthly"
*
*******************************************************************************/

/*
 monthly.cpp
*/
/* does end of month actions */
void passmonth(char &clearformess,char canseethings);
/* rename prison according to the new laws (add more buildings to this) */
void updateworld_laws(short *law,short *oldlaw);
/* alters lobby influence for each creature type based on what creature types are available to spawn */
void monthly_adjust_lobby_influence_by_laws();
/* Battles between revolutionary armies */
void army_combat(int attacker, int defender);


/*
 lcsmonthly.cpp
*/
/* monthly - reports the guardian's power to the player */
void guardianupdate(char size,int power);
/* monthly - lets the player choose a special edition for the guardian */
int choosespecialedition(char &clearformess);
/* monthly - guardian - prints liberal guardian special editions */
void printnews(short l,short newspaper);
/* monthly - LCS finances report */
void fundreport(char &clearformess);

/*
 sleeper_update.cpp
*/
/* monthly - sleeper behavior */
void sleepereffect(Creature &cr,char &clearformess,char canseethings,int (&libpower)[VIEWNUM]);
/* assistant functions for specific sleeper tasks */
void sleeper_recruit(Creature &cr,char &clearformess,char canseethings,int (&libpower)[VIEWNUM]);
void sleeper_influence(Creature &cr,char &clearformess,char canseethings,int (&libpower)[VIEWNUM]);
void sleeper_spy(Creature &cr,char &clearformess,char canseethings,int (&libpower)[VIEWNUM]);
void sleeper_scandal(Creature &cr,char &clearformess,char canseethings,int (&libpower)[VIEWNUM]);
void sleeper_embezzle(Creature &cr,char &clearformess,char canseethings,int (&libpower)[VIEWNUM]);
void sleeper_steal(Creature &cr,char &clearformess,char canseethings,int (&libpower)[VIEWNUM]);
void sleeper_marry(Creature &cr,char &clearformess,char canseethings,int (&libpower)[VIEWNUM]);

/*
 justice.cpp
*/
/* monthly - hold trial on a liberal */
void trial(Creature &g);
/* monthly - sentence a liberal */
void penalize(Creature &g,char lenient);
/* monthly - move a liberal to jail */
void imprison(Creature &g);
/* monthly - advances a liberal's prison time or executes them */
char prison(Creature &g);
/* monthly - subjects a liberal to liberal therapy */
void reeducation(Creature &g);
/* monthly - subjects a liberal to hard labor */
void laborcamp(Creature &g);
/* monthly - subjects a liberal to normal prison */
void prisonscene(Creature &g);

/*
 politics.cpp
*/
/* politics - calculate presidential approval */
int presidentapproval();
/* politics -- gets the leaning of an issue voter for an election */
int getswingvoter(bool stalin);
/* politics -- gets the leaning of a partyline voter for an election */
int getsimplevoter(int leaning, int isconservativeparty);
/* politics -- promotes the Vice President to President, and replaces VP */
void promoteVP();
/* politics -- appoints a figure to an executive office, based on the President's alignment */
void fillCabinetPost(int position);
/* politics - causes the people to vote (presidential, congressional, propositions) */
void elections(char clearformess,char canseethings);
void elections_senate(int senmod,char canseethings);
void elections_house(char canseethings);
/* politics - causes the supreme court to hand down decisions */
void supremecourt(char clearformess,char canseethings);
/* politics - causes congress to act on legislation */
void congress(char clearformess,char canseethings);
// letter of amnesty to the LCS from the President (you win)
void amnesty();
/* politics - handles the corrupting influence of the New Earth Conspiracy */
void secret_nec_behavior(char canseethings);
/* politics - checks if the game is won */
char wincheck();
/* politics - checks the prevailing attitude on a specific law, or overall */
int publicmood(int l);
/* returns true if Stalinists agree with Elite Liberals on a view/law, false if they strongly disagree with libs  *
 * the input bool islaw, if true, returns Stalinist opinion on laws, if false, returns Stalinist opinion on views */
bool stalinview(short view,bool islaw);

/*
 endgame.cpp
*/
/* endgame - attempts to pass a constitutional amendment to help win the game */
void tossjustices(char canseethings);
/* endgame - attempts to pass a constitutional amendment to help win the game */
void amendment_termlimits(char canseethings);
/* endgame - attempts to pass a constitutional amendment to lose the game */
void reaganify(char canseethings);
/* endgame - attempts to pass a constitutional amendment to lose the game */
void stalinize(char canseethings);
/* endgame - checks if a constitutional amendment is ratified */
char ratify(int level,int view,int lawview,char congress,char canseethings);
/* endgame - header for announcing constitutional amendments */
void amendmentheading();
/* endgame - complete successful supervillain evil plans */
void CompleteEvilPlan(Creature *Supervillain, int villaintype, int villainalign, char canseethings);
/* endgame - alters army strength based on harming factions */
void faction_army_weakening(int factiontype, int scale);

/*
 tvrecord.cpp
 */
/* tvrecord - monthly prints the game status to a text file to be used by this or other software */
void TVRecordMonth();
/* tvrecord - prints a creature to the terra_vitae_record file */
const char *TVRecordPrintCreature(Creature &target, int meetingtype, int poolposition);


/* The below is needed until movies.h is ready */
// #endif // INCLUDES_H_INCLUDED




/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/

/***********************************************************************************************************
 The following functions are intended to be placed in monthly/movies.cpp when problems with compilation are solved.
 ***********************************************************************************************************/

#ifndef MOVIES_H_INCLUDED
#define MOVIES_H_INCLUDED

enum MovieGenre
{
   GENRE_ACTION,
   GENRE_ADVENTURE,
   GENRE_COMEDY,
   GENRE_DISASTER,
   GENRE_DRAMA,
   GENRE_FANTASY,
   GENRE_HORROR,
   GENRE_MARTIALARTS,
   GENRE_MONSTER,
   GENRE_MYSTERY,
   GENRE_NOIR,
   GENRE_PORNOGRAPHY,
   GENRE_ROMANCE,
   GENRE_SCIFI,
   GENRE_SPACEOPERA,
   GENRE_SPY,
   GENRE_SUPERHERO,
   GENRE_WAR,
   GENRE_WESTERN,
   GENRENUM
};

enum MovieInspirationType
{
   INSPIRATION_TSHIRTSALES,   //inspirer is character's id number
   INSPIRATION_ARTSALES,   //inspirer is character's id number
   INSPIRATION_MUSICSALES,   //inspirer is character's id number
   INSPIRATION_BOOKSALES,   //inspirer is character's id number
   INSPIRATION_HACKING,
   INSPIRATION_GRAFFITI,
   INSPIRATION_TROUBLE,
   INSPIRATION_TROUBLEFIGHT,   //inspirer is character's id number
   INSPIRATION_ATHLETICS,
   INSPIRATION_SECRETMISSION,
   INSPIRATION_DATING,
   INSPIRATION_SIEGE,
   INSPIRATION_NATUREDESTRUCTION,
   INSPIRATION_TRIAL,
   INSPIRATION_EXECUTION,
   INSPIRATION_PRISON,
   INSPIRATION_NEWS,
   INSPIRATION_MONTHLY, //inspirer is the view of the inspiring monthly organization
   INSPIRATION_SLEEPERADVOCACY,   //inspirer is character's id number
   INSPIRATION_EVILPLAN,
   INSPIRATION_MAJORNEWS, //inspirer is the inspiring view
   INSPIRATION_BEGINNING,
   INSPIRATION_SEQUEL,
   INSPIRATION_COPYCAT,
   INSPIRATION_REGULARLOVE, //inspirer is the stipend-receiver
   INSPIRATION_CONCEPTION, //inspirer is the child number
   INSPIRATION_SUPERVILLAINDEFEAT,
   INSPIRATIONNUM
};

enum MovieReleaseStage
{
   MOVIERELEASE_INSPIRED,
   MOVIERELEASE_WRITING,
   MOVIERELEASE_SHOOTING,
   MOVIERELEASE_EDITING,
   MOVIERELEASE_THEATERS,
   MOVIERELEASE_VIDEO,
   MOVIERELEASE_FORGOTTEN,
   MOVIERELEASENUM
};

enum MovieCharacterAlignmentType
{
   CHARACTERALIGN_HERO,
   CHARACTERALIGN_ANTIHERO,
   CHARACTERALIGN_ANTIVILLAIN,
   CHARACTERALIGN_VILLAIN,
   CHARACTERALIGN_NEUTRAL,
   CHARACTERALIGN_UNKNOWN,
   CHARACTERALIGNNUM
};

enum MovieCharacterRoleType
{
   CHARACTERROLE_PROTAGONIST_HENCHMAN,
   CHARACTERROLE_MAJORANTAGONIST,
   CHARACTERROLE_SIDEKICK,
   CHARACTERROLE_LOVEINTEREST,
    CHARACTERROLENUM
};

#define MOVIE_DESCRIPTIONLENGTH 200

class Movie
{
public:
   //Basic movie parameters
   int identifier;
   int releasestage;
   int genre;
   int protagonistview;
   int antagonistview;
   
   //Movie alignment influences
   int initialpublicopinion;
   int inspirationalignment;
   int liberalscriptediting;
   
   //Movie details
   int directorid;
   int leadid;
   int budget;
   
   //Movie impact levels
   int impactalignment;
   int impactquality;
   
   char Origin_Description[MOVIE_DESCRIPTIONLENGTH];
};

class Moviecharacter
{
public:
   
   char Name[CREATURE_NAMELEN];
   int alignment;
   int issue;
   int gender;
   int alive;
   int preferredrole;
   int genre;
   int lover;
};



void Advance_Movie(Movie *Film, char canseethings); //Handles movies as they move through production, are released, and affect public opinion
void assign_movie_director_and_star(Movie *Film, char canseethings); //Assigns a director and star to a movie if the LCS has any such sleepers
int Assign_Lover_To_Movie_Character(int characterindex); //Creates a lover for the selected movie character (but does not announce it!)
int check_date_movie_alignment(Creature &Seducer, Creature &Target); //Liberal or elite liberal depending on whether you've been nailed for sexual crimes or not
int check_date_for_movie_probability(Creature &Seducer, Creature &Target, int reciprocal); //Finds the base-level probability for inspiring a movie based on the daters (depends on quality and attractiveness mainly)
int CheckMovieInspiration(int percentilechance, int genre, int protagonistview, int settingview, int alignment, int inspirationtype, int inspirer, char canseethings); //Checks to determine if a movie is inspired
void CheckLiberalForCourtroomMovies(Creature &Defendant, int alignment); //Loops through crimes suspected and makes movies with alignment as the default alignment
void describe_movie_character_role(Moviecharacter *LocalCharacter, int maxgood, int maxevil, int ishenchmannotprotagonist); //Describes a character and prints to screen and gamelog.txt (does not include getch(), so will be invisible if canseethings is false). Also sets alignment if need be
int Find_Movie_Character(int genre, int view, int role, int maxhero, int maxvillain); //Loops through available characters to find one of appropriate genre, view, role, and alignment, and creates one if none are found, and returns the character in question
int get_movie_view_for_creature(Creature &Subject); //Gets a view associated with a creature, mainly dependent on type
void Kill_Movie_Character(int characterindex, int lovertakeupmysword, int moviealignment); //Kills a movie character, as well as prints how he or she died to the console, and replaces his or her lover (if any) to the main character list.
const char *lover_type_name(int loverindex); //Returns a pointer to an appropriate description of a lover (i.e. husband, wife, boyfriend, girlfriend) depending on the character's genre, view, alignment, etc.
int movie_genre_by_location_type(int locationtype); //Selects a genre for a movie based on the type of location where the news story occurred
int movie_view_by_siege_type(int siegetype, int escalation); //Selects a view for a siege based on the besieging faction and whether it is escalated
void Narrate_Movie_Events(int genre, int protagonistview, int antagonistview, int alignment, int impact, char canseethings); //Narrates what happens to movie characters
int random_movie_view_by_genre(int genre); //Selects a random view for a movie based on a genre
int find_movie_character_source_role(int focalcharacter); //Finds the initial role (protagonist, sidekick, antagonist) of a possible lover movie character
void movie_impact_armies(Movie *Film); //Applies the results of a movie to all revolutionary armies in play


#endif // MOVIES_H_INCLUDED





/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/

/***********************************************************************************************************
 The following functions are intended to be placed in politics/lobbies.h and lobbies.cpp when problems with compilation are solved.
 ***********************************************************************************************************/

#ifndef LOBBIES_H_INCLUDED
#define LOBBIES_H_INCLUDED

enum LobbyAlignmentSpectrum
{
   SPECTRUM_MODERATE,
   SPECTRUM_STALINIST,
   SPECTRUMNUM
};

class Lobby
{
public:
   char LobbyName[CREATURE_NAMELEN];
   int LobbyCreatures[CREATURENUM];
   int LobbyLocations[SITENUM];
   int LobbyLaws[LAWNUM];
   
   int spectrum;
   int alignment_max_liberal;
   int alignment_max_conservative;
   int alignment_current;
   int influence;
};



/* Should be in politics.cpp, but needs to be here because lobbies.h doesn't exist yet */
/* updates lobby influence via creature types */
void daily_lobby_locations();
/* updates lobby alignments and initializes lobby legislation */
void monthly_update_lobby(Lobby *CurrentLobby, char canseethings);


#endif // LOBBIES_H_INCLUDED



/*---------------------------------------------------------------------------------------------------------
CIVIL WAR MODE DEFINES
---------------------------------------------------------------------------------------------------------*/

enum RegionIndex
{
   STATE_ALABAMA,
   STATE_ALASKA,
   STATE_ARKANSAS,
   STATE_ARIZONA,
   STATE_CALIFORNIA,
   STATE_COLORADO,
   STATE_CONNECTICUT,
   STATE_DELAWARE,
   STATE_FLORIDA,
   STATE_GEORGIA,
   STATE_HAWAII,
   STATE_IDAHO,
   STATE_ILLINOIS,
   STATE_INDIANA,
   STATE_IOWA,
   STATE_KANSAS,
   STATE_KENTUCKY,
   STATE_LOUISIANA,
   STATE_MAINE,
   STATE_MARYLAND,
   STATE_MASSACHUSETTS,
   STATE_MICHIGAN,
   STATE_MINNESOTA,
   STATE_MISSISSIPPI,
   STATE_MISSOURI,
   STATE_MONTANA,
   STATE_NEBRASKA,
   STATE_NEVADA,
   STATE_NEW_HAMPSHIRE,
   STATE_NEW_JERSEY,
   STATE_NEW_MEXICO,
   STATE_NEW_YORK,
   STATE_NORTH_CAROLINA,
   STATE_NORTH_DAKOTA,
   STATE_OHIO,
   STATE_OKLAHOMA,
   STATE_OREGON,
   STATE_PENNSYLVANIA,
   STATE_RHODE_ISLAND,
   STATE_SOUTH_CAROLINA,
   STATE_SOUTH_DAKOTA,
   STATE_TENNESSEE,
   STATE_TEXAS,
   STATE_UTAH,
   STATE_VERMONT,
   STATE_VIRGINIA,
   STATE_WASHINGTON,
   STATE_WEST_VIRGINIA,
   STATE_WISCONSIN,
   STATE_WYOMING,
   //Civil War mode uses several additional territories as states
   TERRITORY_AMERICAN_SAMOA,
   TERRITORY_GUAM,
   TERRITORY_NORTHERN_MARIANAS,
   TERRITORY_PUERTO_RICO,
   TERRITORY_US_VIRGIN_ISLANDS,
   //Plus the District of Columbia
   DISTRICT_OF_COLUMBIA,
   //There are several other islands owned by the U.S. as territories, but as they are uninhabited, they will not be used
   STATETERRITORYDISTRICTNUM
};


class ArmyLobbyUse
{
public:
    int lobbyid;
    int direction;
};



class RevolutionaryArmy
{
public:
    char Name[CREATURE_NAMELEN];
    int Laws[LAWNUM];
    int Creatures[CREATURENUM];
    int MovieViews[VIEWNUM];
    int MissionSkills[SKILLNUM];
    vector<ArmyLobbyUse> Lobbies;
    
    int lcs_alignment;
    int ccs_alignment;
    int church_alignment;
    int cia_alignment;
    int corp_alignment;
    int firemen_alignment;
    int gang_alignment;
    int amradio_alignment;
    int cablenews_alignment;
    int ica_alignment;
    int mafia_alignment;
    int police_alignment;
    int deathsquad_alignment;
    int superhero_alignment;
    int supercrook_alignment;
    int supervillain_alignment;
    int sportsteam_alignment;
    int tv_alignment;
    int murderer_alignment;
    
    int strength;
    int mapcoverage;
};







/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/
/*---------------------------------------------------------------------------------------------------------*/








/* The below necessary until movies.h, lobbies.h, and factions.h are ready */
#endif // INCLUDES_H_INCLUDED
