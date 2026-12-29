#!/bin/bash
set -e
cd "$(dirname "$0")"        # raíz del proyecto

rm -f src/*.o editor
for f in src/*.s; do
    as -I src "$f" -o "${f%.s}.o"
done
gcc -c src/inicio.c -o src/inicio.o
gcc -static src/*.o -o editor
./editor