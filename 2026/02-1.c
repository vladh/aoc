#include <stdio.h>
#include "common.h"

int main() {
    FILE *f = fopen("data/02", "r");
    u32 pos = 0;
    int ch;

    u32 dist[256];
    dist['r'] = 0;
    dist['o'] = 1;
    dist['y'] = 2;
    dist['g'] = 3;
    dist['b'] = 4;
    dist['v'] = 5;

    while ((ch = fgetc(f)) >= 'a') {
        u32 diff = ((6 - (pos % 6)) + dist[ch]) % 6;
        if (diff == 0) { diff = 6; }
        pos += diff;
    }

    printf("%d\n", pos);
}
