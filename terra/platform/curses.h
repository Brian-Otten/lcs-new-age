#pragma once
// The existing New Age console renders the original 80 x 25 character grid.
// Hand CP437 bytes to the host intact, including the original block graphics.
#undef CH_USE_ASCII_HACK
#define CH_USE_CP437
#include <stdint.h>
#include <limits.h>
#include "web_audio.h"

typedef unsigned int chtype;
typedef unsigned int attr_t;
struct WINDOW {};
extern WINDOW *stdscr;

enum { ERR = -1, OK = 0, FALSE = 0, TRUE = 1 };
enum {
   COLOR_BLACK, COLOR_RED, COLOR_GREEN, COLOR_YELLOW,
   COLOR_BLUE, COLOR_MAGENTA, COLOR_CYAN, COLOR_WHITE
};
enum { KEY_DOWN=258, KEY_UP=259, KEY_LEFT=260, KEY_RIGHT=261 };
enum { A_BOLD=64, A_BLINK=128, A_REVERSE=256 };
enum { WA_DIM=512 };
inline chtype COLOR_PAIR(int i) { return i & 63; }

int move(int row, int column);
int addch(int c);
inline int mvaddch(int y,int x,int c) { return move(y,x)==OK ? addch(c) : ERR; }
int refresh();
int erase();
inline int clear() { return erase(); }
int attrset(chtype a);
int attr_get(attr_t* attrs, short* pair, void*);
int pair_content(short pair, short* foreground, short* background);
int getch();
int mvgetnstr(int y, int x, char *s, int n);
int nodelay(WINDOW*, bool active);
int echo();
int noecho();
int curs_set(int visible);
int raw_output(bool raw);
int init_pair(short id, short fg, short bg);
int endwin();
WINDOW* initscr();
int tv_row();
int tv_column();
#define getyx(window,y,x) do { (y)=tv_row(); (x)=tv_column(); } while(0)
inline int start_color() { return OK; }
inline int keypad(WINDOW*, bool) { return OK; }
inline void PDC_set_title(const char*) {}
