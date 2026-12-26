#!/bin/sh
# Takes the pictures in pictures/ from index.html, four at a time.
cd "$(dirname "$0")" && mkdir -p pictures
printf '%s\n' ${*:-console-corner console-front console-sitting console-side console-above console-back open-corner open-side apart-corner apart-side apart-back se-corner se-front se-side} | xargs -P 3 -I{} sh -c '
  t=$(mktemp -d); timeout 55 google-chrome --headless=new --user-data-dir=$t --use-angle=swiftshader --enable-unsafe-swiftshader --hide-scrollbars \
  --window-size=1600,1000 --virtual-time-budget=9000 --enable-logging=stderr --screenshot="$PWD/pictures/{}.png" "file://$PWD/index.html#{}-still" 2>&1 | grep -iE "console|error:.*js" | head -5; rm -rf $t'
