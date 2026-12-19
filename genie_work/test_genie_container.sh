#!/usr/bin/env bash
set -euo pipefail

# Usage: ./test_genie.sh [image.sif] [output-directory]
IMAGE="$(realpath "${1:-genie.sif}")"
OUTDIR="$(realpath -m "${2:-./genie-test-output}")"
command -v apptainer >/dev/null
[[ -f "$IMAGE" ]] || { echo "Image not found: $IMAGE" >&2; exit 1; }
mkdir -p "$OUTDIR"

# Bind a writable host directory so results persist outside the read-only SIF.
apptainer exec --bind "$OUTDIR:/work" --pwd /work "$IMAGE" /bin/bash -c '
    set -euo pipefail
    gmkspl -p 11 -t 1000180400 -n 50 -e 6.2 \
        -o e_Ar40_G18_02a_00_000.xml --tune G18_02a_00_000 \
        --event-generator-list EM 2>&1 | tee gmkspl_e_Ar40.log
    gevgen -r 0 -n 5000 -p 11 -t 1000180400 -e 5.98636 \
        --event-generator-list EM --tune G18_02a_00_000 \
        --cross-sections e_Ar40_G18_02a_00_000.xml --seed 1000000 \
        -o rgm_eAr_5p98636GeV_test 2>&1 | tee gevgen_test.log
    gntpc -i rgm_eAr_5p98636GeV_test -f gst \
        -o rgm_eAr_5p98636GeV_test.gst.root 2>&1 | tee gntpc_test.log
'
echo "GENIE 5,000-event test completed. Results: $OUTDIR"
