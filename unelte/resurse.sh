#!/bin/sh
# Construiește resursele jocului în Joc/Resurse: modelele 3D și sunetele.
# Are nevoie de Python 3.13 cu bpy și numpy (pip install bpy==5.3.1 numpy imageio-ffmpeg) sau de BLENDER_PY=<python cu ele>.
set -e; cd "$(dirname "$0")/.."; P="${BLENDER_PY:-python3}"
"$P" unelte/modele/genereaza.py Joc/Resurse/Modele
"$P" unelte/sunete.py Joc/Resurse/Sunete
