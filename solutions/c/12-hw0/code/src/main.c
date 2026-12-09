#define _POSIX_C_SOURCE 200809L
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int digit(unsigned char c) {
    return isdigit(c) ? c - '0' : tolower(c) - 'a' + 10;
}

static int decode(char *text) {
    char *output = text;
    for (char *input = text; *input; input++) {
        if (*input == '%') {
            if (!input[1] || !input[2] || !isxdigit((unsigned char)input[1]) || !isxdigit((unsigned char)input[2])) return 0;
            *output++ = (char)(digit(input[1]) * 16 + digit(input[2]));
            input += 2;
        } else *output++ = *input == '+' ? ' ' : *input;
    }
    *output = '\0';
    return 1;
}

int main(int argc, char **argv) {
    if (argc != 3 || strcmp(argv[1], "magnet_parse") || strncmp(argv[2], "magnet:?", 8)) return 1;
    char *query = strdup(argv[2] + 8);
    if (!query) return 1;
    char *fragment = strchr(query, '#');
    if (fragment) *fragment = '\0';
    char *hash = NULL, *tracker = "", *state = NULL;
    for (char *field = strtok_r(query, "&", &state); field; field = strtok_r(NULL, "&", &state)) {
        char *value = strchr(field, '=');
        if (!value) continue;
        *value++ = '\0';
        if (!decode(field) || !decode(value)) { free(query); return 1; }
        if (!strcmp(field, "xt") && !strncmp(value, "urn:btih:", 9)) hash = value + 9;
        if (!strcmp(field, "tr")) tracker = value;
    }
    if (!hash || !*hash) { free(query); return 1; }
    printf("Tracker URL: %s\nInfo Hash: %s\n", tracker, hash);
    free(query);
    return 0;
}
