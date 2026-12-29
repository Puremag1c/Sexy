#!/bin/sh
# Stands in for tdlib_json_cli: answers with its arguments, then with whatever
# it is sent, and leaves like the real one, in the same words and the same order:
# asked to close and for its state, it says that it is closing and then that it has
# closed; on "exit" the program ends.
# Nothing but the shell's own commands: a test empties PATH.
state() { printf '{"@type":"updateAuthorizationState","authorization_state":{"@type":"authorizationState%s"}}\n' "$1"; }

# An answer has the @extra of its request.
answer() {
  case "$line" in
    *'"@extra":"'*) extra=${line#*'"@extra":"'} ; printf '{"@type":"%s","@extra":"%s"}\n' "$1" "${extra%%'"'*}" ;;
    *) printf '{"@type":"%s"}\n' "$1" ;;
  esac
}

printf '{"@type":"testString","value":"%s"}\n' "$*"
while IFS= read -r line; do
  case "$line" in
    exit) exit 0 ;;
    *'"@type":"close"'*) answer ok ; state Closing ;;
    *'"@type":"getAuthorizationState"'*) answer authorizationStateClosing ; state Closed ;;
    *) printf '%s\n' "$line" ;;
  esac
done
