#!/bin/sh
# Stands in for tdlib_json_cli: answers with its arguments, then with whatever
# it is sent. exec keeps the pid, like the real program's.
printf '{"@type":"testString","value":"%s"}\n' "$*"
exec cat
