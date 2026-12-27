#!/bin/bash
# Compila y ejecuta el proyecto. Uso: bash run.sh
set -e
cd "$(dirname "$0")"

# En macOS: volver a ejecutar este script dentro de Linux con Docker
if [ "$(uname)" = "Darwin" ]; then
    exec docker run --rm -it --platform linux/arm64 -v "$PWD":/p -w /p ubuntu:24.04 bash run.sh
fi

if ! command -v as >/dev/null || ! command -v ld >/dev/null; then
    apt-get update -qq && apt-get install -y -qq binutils
fi

for f in src/*.s; do
    as -g -o "${f%.s}.o" "$f"
done
ld -o editor src/*.o
echo "Compilado. Ruta de prueba: $PWD/imagenes/ejemplo_64x64.bmp"
./editor
