#!/bin/tcsh

python3 download_gibuu_files.py
apptainer build --fakeroot gibuu2025.sif gibuu2025.def
