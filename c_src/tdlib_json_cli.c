/*
 * tdlib_json_cli: the program between Sexy and TDLib.
 *
 * TDLib is a library, and Erlang talks to programs. This one hands each line that it reads to
 * TDLib, and prints each thing that TDLib says on a line of its own. The argument is the level
 * of TDLib's log, 0 is off. It ends with the line "exit", or when nobody writes to it any more.
 *
 *     cc tdlib_json_cli.c -ltdjson -o tdlib_json_cli
 *
 * All it takes from TDLib is Telegram's interface for other languages, td_json_client.h:
 * https://core.telegram.org/tdlib/docs/td__json__client_8h.html
 */
#define _POSIX_C_SOURCE 200809L

#include <pthread.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#include <td/telegram/td_json_client.h>

static void *client;
static atomic_int leaving;

/* A thread of its own: TDLib speaks at any time, not only when it is asked. */
static void *print_answers(void *unused) {
  for (;;) {
    /* Looked up first, so what TDLib has said until the end is still printed. */
    int last_words = leaving;
    const char *answer = td_json_client_receive(client, last_words ? 0.0 : 1.0);

    if (answer != NULL) {
      fputs(answer, stdout);
      putchar('\n');
      fflush(stdout);
    } else if (last_words) {
      return unused;
    }
  }
}

int main(int argc, char **argv) {
  /* Room for a long answer. It leaves in one piece then, so what proxychains prints into the
     same pipe hardly ever gets into the middle of it. */
  static char answer_buffer[1 << 20];
  char log_level[80];
  char *line = NULL;
  size_t size = 0;
  ssize_t length;
  pthread_t printer;

  setvbuf(stdout, answer_buffer, _IOFBF, sizeof answer_buffer);

  /* Before TDLib starts, because its log goes into that pipe too. */
  snprintf(log_level, sizeof log_level,
           "{\"@type\":\"setLogVerbosityLevel\",\"new_verbosity_level\":%d}",
           argc > 1 ? atoi(argv[1]) : 0);
  td_json_client_execute(NULL, log_level);

  client = td_json_client_create();

  if (pthread_create(&printer, NULL, print_answers, NULL) != 0) {
    fputs("tdlib_json_cli: no thread for the answers\n", stderr);
    return 1;
  }

  while ((length = getline(&line, &size, stdin)) > 0) {
    if (line[length - 1] == '\n') line[length - 1] = '\0';
    if (strcmp(line, "exit") == 0) break;
    if (line[0] != '\0') td_json_client_send(client, line);
  }

  leaving = 1;
  pthread_join(printer, NULL);

  /* Not "return 0", which cleans up what the threads of TDLib may be using at this moment. To
     close TDLib before that is up to who says "exit": here it could take for ever. */
  _exit(0);
}
