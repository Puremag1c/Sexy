# Somebody's first app with Sexy.TDL, in ../app. The package as Hex would have it is in ../pkg.
#     sh .github/proof/app.sh [flag]
set -ex
git config --global --add safe.directory '*'
git config --global init.defaultBranch main
mix local.hex --force
mix local.rebar --force
mix deps.get
mix hex.build --unpack --output "$PWD/../pkg"
cp .github/proof/try.exs ../try.exs
cd ../pkg
git init -q
git add -A
git -c user.name=x -c user.email=x@example.com commit -qm x
pkg=$PWD
cd ..
mix new app --sup
cd app
mkdir config
echo 'import Config' > config/config.exs
if [ "$1" = flag ]; then echo 'config :sexy, build_tdlib: true' >> config/config.exs; fi
sed "s|# {:dep_from_hexpm, .*|{:sexy, git: \"file://$pkg\"}|" mix.exs > mix.new
mv mix.new mix.exs
mix deps.get
