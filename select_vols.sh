#!/usr/bin/env bash
set -euo pipefail

DATA_DIR="$HOME/data/advanced_course/data"
SUBJECTS=(sub-377225 sub-421568 sub-547024 sub-790628)
BVALUE=1000

for sub in "${SUBJECTS[@]}"; do
    out="$DATA_DIR/$sub/dwi/preproc"

    select_dwi_vols "$out/eddy_unwarped_images.nii.gz" \
                    "$DATA_DIR/$sub/dwi/${sub}_dwi.bval" \
                    "$out/dti_data" \
                    0 -b "$BVALUE" \
                    -obv "$out/eddy_unwarped_images.eddy_rotated_bvecs"
done
