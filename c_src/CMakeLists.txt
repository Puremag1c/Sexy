# tdlib_json_cli with TDLib inside, one file, for a system that has no package of TDLib:
# `config :sexy, build_tdlib: true` does this, with Telegram's source in the folder TD.
#
#     cmake -S c_src -B build -D TD="$PWD/td" -D CMAKE_BUILD_TYPE=Release
#     cmake --build build
cmake_minimum_required(VERSION 3.10)
project(tdlib_json_cli C CXX)

add_subdirectory("${TD}" td EXCLUDE_FROM_ALL)
add_executable(tdlib_json_cli tdlib_json_cli.c)
target_link_libraries(tdlib_json_cli PRIVATE Td::TdJsonStatic)
