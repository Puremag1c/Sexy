#!/bin/sh
# Stands in for TDLib: a login with the code 22222, then three messages. It writes down what it
# is asked in the file $ASKED.
state() { echo '{"@type":"updateAuthorizationState","authorization_state":{"@type":"authorizationState'"$1"'"}}'; }
message() { echo '{"@type":"updateNewMessage","message":{"@type":"message","id":'"$1"',"chat_id":-100,"is_outgoing":'"$2"',"content":'"$3"'}}'; }
text() { echo '{"@type":"messageText","text":{"@type":"formattedText","text":"'"$1"'"}}'; }
photo() { echo '{"@type":"messagePhoto","caption":{"@type":"formattedText","text":"'"$1"'"}}'; }

wait_for=WaitTdlibParameters
state "$wait_for"

while IFS= read -r line; do
  echo "$line" >> "$ASKED"
  case "$line" in
    *'"@type":"setTdlibParameters"'*) wait_for=WaitPhoneNumber; state "$wait_for" ;;
    *'"@type":"setAuthenticationPhoneNumber"'*) wait_for=WaitCode; state "$wait_for" ;;
    *'"code":"22222"'*) wait_for=Ready; state "$wait_for" ;;
    *'"@type":"checkAuthenticationCode"'*) echo '{"@type":"error","code":400,"message":"PHONE_CODE_INVALID","@extra":"login"}' ;;
    *'"@type":"getAuthorizationState"'*'"@extra":"state"'* | *'"@extra":"state"'*'"@type":"getAuthorizationState"'*)
      echo '{"@type":"authorizationState'"$wait_for"'","@extra":"state"}' ;;
    *'"@type":"getMe"'*) echo '{"@type":"user","id":777,"@extra":"me"}' ;;
    *'"@type":"createPrivateChat"'*)
      echo '{"@type":"chat","id":777,"@extra":"saved"}'
      message 1 false "$(text 'Who needs an ELIXIR developer?')"
      message 2 false "$(text 'Lunch?')"
      message 3 false "$(photo 'Our elixir meetup')"
      message 4 true "$(text 'My own elixir')" ;;
    *'"@type":"close"'*) state Closing ;;
    *'"@type":"getAuthorizationState"'*) state Closed; exit 0 ;;
  esac
done
