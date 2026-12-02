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

    u32 counts[256] = {0};

    char *set = "vbgyo";

    u32 barrier = 0;

    while ((ch = fgetc(f)) >= 'a') {
        if (counts[ch] > 0 || ch == 'r') {
            pos += 6;
        }
        counts[ch] += 1;
    }

    for (int idx = 0; idx < 5; idx += 1) {
        if (counts[set[idx]] > 0) {
            pos += 5 - barrier;
            barrier = 0;
        } else {
            barrier += 1;
        }
    }

    printf("%d\n", pos);
}
