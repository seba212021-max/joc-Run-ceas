#!/bin/sh
# Construiește modelele 3D în Joc/Resurse/Modele. Are nevoie de Python 3.13 cu bpy (pip install bpy==5.3.1) sau de BLENDER_PY=<python cu bpy>.
set -e; cd "$(dirname "$0")/.."; exec "${BLENDER_PY:-python3}" unelte/modele/genereaza.py Joc/Resurse/Modele "$@"
