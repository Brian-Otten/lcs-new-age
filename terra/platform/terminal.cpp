// Browser implementation of the screen and input calls used by Terra Vitae.
// The game advances on its own stack in a dedicated worker. No game rules
// or clock ticks run on the Flutter rendering thread.
#include "curses.h"
#include <emscripten.h>
#include <algorithm>
#include <cstring>

extern short interface_pgup, interface_pgdn;

namespace {
constexpr int columns = 80, rows = 25;
struct Cell { uint8_t glyph, foreground, background; };
static_assert(sizeof(Cell) == 3, "The Flutter bridge expects packed cells");
struct Pair { short foreground, background; };
Pair pairs[64] = {{COLOR_WHITE, COLOR_BLACK}};
Cell grid[rows][columns];
WINDOW terminal;
int row = 0, column = 0;
chtype attributes = 0;
bool dirty = true, polling = false, cursor = false, lineEcho = false;
double deadline = 0;

EM_JS(void, submit_frame, (const Cell *data, int bytes, int position), {
    Module.tv.frame(HEAPU8.slice(data, data + bytes), position);
});
EM_ASYNC_JS(int, wait_key, (), {
    return await Module.tv.read();
});
EM_JS(int, poll_key, (), {
    return Module.tv.poll();
});
EM_ASYNC_JS(void, await_timer, (double milliseconds), {
    await Module.tv.sleep(milliseconds);
});
EM_ASYNC_JS(void, finish_io, (), {
    await Module.tv.commit();
});

Cell makeCell(int c) {
    auto pair = pairs[attributes & 63];
    if (attributes & A_REVERSE) std::swap(pair.foreground, pair.background);
    return {uint8_t(c), uint8_t(pair.foreground + (attributes & A_BOLD ? 8 : 0)),
            uint8_t(pair.background + (attributes & A_BLINK ? 8 : 0))};
}
}

WINDOW *stdscr = &terminal;

WINDOW *initscr() {
    erase();
    return stdscr;
}
int endwin() {
    refresh();
    finish_io();
    return OK;
}
int init_pair(short id, short fg, short bg) {
    if (id < 0 || id >= 64 || fg < 0 || fg > 7 || bg < 0 || bg > 7) return ERR;
    pairs[id] = {fg, bg};
    return OK;
}
int attrset(chtype value) { attributes = value; return OK; }
int attr_get(attr_t* value, short* id, void*) {
    *value = attributes;
    *id = short(attributes & 63);
    return OK;
}
int pair_content(short id, short* fg, short* bg) {
    if (id < 0 || id >= 64) return ERR;
    *fg = pairs[id].foreground;
    *bg = pairs[id].background;
    return OK;
}
int tv_row() { return row; }
int tv_column() { return column; }
int move(int y, int x) {
    if (x < 0 || x >= columns || y < 0 || y >= rows) return ERR;
    column = x;
    row = y;
    return OK;
}
int erase() {
    const Cell blank = {' ', COLOR_WHITE, COLOR_BLACK};
    for (auto& line : grid) std::fill_n(line, columns, blank);
    row = column = 0;
    dirty = true;
    return OK;
}
int addch(int c) {
    if (column < 0 || column >= columns || row < 0 || row >= rows) return ERR;
    grid[row][column] = makeCell(c);
    dirty = true;
    if (++column == columns) {
        if (row == rows - 1) {
            column = columns - 1;
            return ERR;
        }
        column = 0;
        ++row;
    }
    return OK;
}
int refresh() {
    if (dirty || cursor) {
        submit_frame(&grid[0][0], sizeof(grid), cursor ? row * columns + column : -1);
        dirty = false;
    }
    return OK;
}
int nodelay(WINDOW*, bool active) { polling = active; return OK; }
static int readKey() {
    if (polling) return poll_key();
    refresh();
    return wait_key();
}
int getch() {
    // Flutter sends the original page-key codes even when init.txt selects
    // brackets or AZERTY. Keep those shortcuts and physical paging available.
    const int key = readKey();
    if (key == -61) return interface_pgup;
    if (key == -55) return interface_pgdn;
    return key;
}
int echo() { lineEcho = true; return OK; }
int noecho() { lineEcho = false; return OK; }
int curs_set(int visible) {
    const int previous = cursor;
    cursor = visible != 0;
    dirty = true;
    return previous;
}
int raw_output(bool) { return OK; }

int mvgetnstr(int y, int x, char *out, int limit) {
    if (!out || limit < 0 || move(y,x) == ERR) return ERR;
    int n = 0;
    out[0] = 0;
    for (;;) {
        // Read raw keys here so Page Up/Down cannot type punctuation.
        const int c = readKey();
        if (c == 10 || c == 13) break;
        if (c == 8 || c == 127 || c == 263) {
            if (n > 0) {
                out[--n] = 0;
                if (lineEcho) {
                    const int index = x + n;
                    const int y1 = y + index / columns, x1 = index % columns;
                    mvaddch(y1, x1, ' ');
                    move(y1, x1);
                }
            }
        } else if (c >= 32 && c <= 255 && n < limit) {
            out[n++] = char(c);
            out[n] = 0;
            if (lineEcho) addch(c);
        }
    }
    return OK;
}

void alarmset(int ms) {
    deadline = emscripten_get_now() + std::max(0, ms);
}
void alarmwait() {
    const double remaining = deadline - emscripten_get_now();
    deadline = 0;
    await_timer(std::max(0.0, remaining));
}
