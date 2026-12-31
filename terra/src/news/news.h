#include "includes.h"

void displaymajoreventstory(newsstoryst& ns,char* story,short* storyx_s,short* storyx_e);
void squadstory_text_location(newsstoryst& ns,bool liberalguardian,bool ccs,char* story);
void squadstory_text_opening(newsstoryst& ns,bool liberalguardian,bool ccs,char* story);
void preparepage(newsstoryst& ns, bool liberalguardian);
void displayads(newsstoryst& ns, bool liberalguardian, short* storyx_s, short* storyx_e,int& it2);
void displaystoryheader(newsstoryst& ns, bool liberalguardian, int& y, int header);
void generate_random_event_news_stories();
void advance_ccs_defeat_storyline();
void clean_up_empty_news_stories();
void run_television_news_stories();
void assign_page_numbers_to_newspaper_stories();
void display_newspaper();
void handle_public_opinion_impact(const newsstoryst &ns, char canseethings);
int liberal_guardian_writing_power();
newsstoryst* ccs_exposure_story();
newsstoryst* ccs_fbi_raid_story();
newsstoryst* ccs_strikes_story();
newsstoryst* new_major_event();

/********************************************************
* Mod Functions                                         *
*                                                       *
* These functions were written for the Terra Vitae mod. *
********************************************************/

//news.cpp in /news
//Used to make a story about the CCS striking where the plot needs it to strike.
newsstoryst* ccs_strikes_plot_story(int sitetype, int city, int successful, int spin);
//Used to make a story about the death of the Terra Vitae leader
newsstoryst* tv_leader_dies_story(Creature *Leader, int circumstance);
/* Defeats the police (exonnerating all LCS members) either by presidental pardon (1), movie characters (3), or both (2), and triggers a news story */
void civil_war_police_defeated(int defeattype);
/* news - prints a news article on the defeat of a faction; 1 for reduction, 2 for demise */
void faction_defeat_news_story(int factionid, int degree);

//type will be faction defeat type
//claimed used for police 
