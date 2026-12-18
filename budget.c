#include <stdio.h>

int main(int argc, char *argv[]) {
    double budget;
    double amount;
    double necessities = 0;
    double left;
    double wants;
    double savings;
    double emergency;
    int i;

    /* we need at least the budget */
    if (argc < 2) {
        fprintf(stderr, "Usage: budget budget [necessity amounts...]\n");
        return 1;
    }

    /* read the budget and check it */
    if (sscanf(argv[1], "%lf", &budget) != 1 || budget < 0) {
        fprintf(stderr, "Error: the budget must be a number, 0 or more.\n");
        return 1;
    }

    /* read every necessity and add it to the total */
    for (i = 2; i < argc; i++) {
        if (sscanf(argv[i], "%lf", &amount) != 1 || amount < 0) {
            fprintf(stderr, "Error: '%s' is not a valid amount.\n", argv[i]);
            return 1;
        }
        necessities = necessities + amount;
    }

    /* money left after the necessities */
    left = budget - necessities;

    if (left < 0) {
        printf("Your necessities are too high. You are short by %.2f\n", -left);
        return 2;
    }

    /* split what is left: 50% wants, 30% savings, 20% emergency */
    wants = left * 0.5;
    savings = left * 0.3;
    emergency = left * 0.2;

    printf("Budget: %.2f\n", budget);
    printf("Necessities: %.2f\n", necessities);
    printf("Money left: %.2f\n", left);
    printf("Wants: %.2f\n", wants);
    printf("Savings: %.2f\n", savings);
    printf("Emergency: %.2f\n", emergency);

    return 0;
}