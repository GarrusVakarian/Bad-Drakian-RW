#!/bin/bash

set -e

#Run this in the repo root after compiling
#First arg is path to where you want to deploy
#creates a work tree free of everything except what's necessary to run the game

#second arg is working directory if necessary
if [[ $# -eq 2 ]] ; then
  cd "$2"
fi

destination="$1"
platform="$(uname -o)"

required_files=(roguetown.dmb roguetown.rsc icons/title_static.png tgui/public/tgui.html)
if [ "$platform" = "Msys" ]; then
  required_files+=(
    rust_g.dll
    tgui/public/tgui.bundle.css
    tgui/public/tgui.bundle.js
    tgui/public/tgui-panel.bundle.css
    tgui/public/tgui-panel.bundle.js
  )
fi

for file in "${required_files[@]}"; do
  if [[ ! -f "$file" || ! -s "$file" ]]; then
    printf 'Required packaging file is missing or empty: %s\n' "$file" >&2
    exit 1
  fi
done

mkdir -p \
    "$destination/_maps" \
    "$destination/icons/effects" \
    "$destination/icons/mob/clothing" \
    "$destination/icons/mob/inhands" \
    "$destination/icons/obj" \
    "$destination/strings" \
    "$destination/modular/code/modules/slave_collar/strings" \
    "$destination/modular/code/game/objects/items/lewd/chastity/strings" \
    "$destination/tgui/public"

if [ -d .git/logs ]; then
  mkdir -p "$destination/.git"
  cp -r .git/logs "$destination/.git/"
fi

cp roguetown.dmb roguetown.rsc "$destination/"
cp -r _maps/* "$destination/_maps/"
cp -r icons/effects/* "$destination/icons/effects/"
cp -r icons/mob/clothing/* "$destination/icons/mob/clothing/"
cp -r icons/mob/inhands/* "$destination/icons/mob/inhands/"
cp -r icons/obj/* "$destination/icons/obj/"
cp icons/title_static.png "$destination/icons/title_static.png"
cp -r strings/* "$destination/strings/"
cp -r modular/code/modules/slave_collar/strings/* "$destination/modular/code/modules/slave_collar/strings/"
cp -r modular/code/game/objects/items/lewd/chastity/strings/* "$destination/modular/code/game/objects/items/lewd/chastity/strings/"
cp -r tgui/public/* "$destination/tgui/public/"

#remove .dm files from _maps

#this regrettably doesn't work with windows find
#find "$destination/_maps" -name "*.dm" -type f -delete

#dlls on windows
if [ "$platform" = "Msys" ]; then
	cp ./*.dll "$destination/"
fi

#sos on linux
#this will not work on the live server, and will mess with tgs
#useroth really needs to publish that rust-g release already
if [ "$platform" = "GNU/Linux" ]; then
	cp ./*.so "$destination/"
fi
