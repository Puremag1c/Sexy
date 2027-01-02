# What comes after the first `mix compile`, in ../app
set -ex
cd ../app
ls -l _build/dev/lib/sexy/priv
test ! -e deps/sexy/priv
mix run ../try.exs
echo "== a second mix compile"
mix compile
echo "== another environment"
date
MIX_ENV=test mix compile
date
echo "== by force"
mix deps.compile sexy --force
date
echo "== a release"
MIX_ENV=prod mix release
ls -l _build/prod/rel/app/lib/sexy-*/priv
rm -rf account
_build/prod/rel/app/bin/app eval "$(cat ../try.exs)"
