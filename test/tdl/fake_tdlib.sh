#!/bin/sh
# Stands in for tdlib_json_cli: answers with its arguments, then with whatever
# it is sent, and leaves like the real one: on "close" TDLib closes, and says so
# once more when it is asked for its state; on "exit" the program ends.
# Nothing but the shell's own commands: a test empties PATH.
printf '{"@type":"testString","value":"%s"}\n' "$*"
while IFS= read -r line; do
  case "$line" in
    exit) exit 0 ;;
    *'"@type":"close"'*) printf '{"@type":"updateAuthorizationState","authorization_state":{"@type":"authorizationStateClosed"}}\n' ;;
    *'"@type":"getAuthorizationState"'*) printf '{"@type":"authorizationStateClosed"}\n' ;;
    *) printf '%s\n' "$line" ;;
  esac
done
