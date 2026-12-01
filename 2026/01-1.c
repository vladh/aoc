#include <stdio.h>
#include "common.h"

int
main() {
    FILE *f = fopen("data/01", "r");
    int label;
    int n_seen = 0;
    int freq[1000] = {0};
    u64 product = 1;

    while (fscanf(f, "%d\n", &label) == 1) {
        freq[label] += 1;
        printf("%d\n", label);
    }

    for (int candidate = 10; candidate > 0; candidate -= 1) {
        for (int i = 0; i < 1000; i += 1) {
            if (freq[i] == candidate) {
                n_seen += 1;
                product *= i;
                if (n_seen == 3) {
                    printf("%d\n", product);
                    goto end;
                }
            }
        }
    }
end:

    return 0;
}
