#!/usr/bin/env bash
set -euo pipefail

DATA_DIR="$HOME/data/advanced_course/data"
TBSS_DIR="$HOME/data/advanced_course/tbss"
SUBJECTS=(sub-377225 sub-421568 sub-547024 sub-790628)

mkdir -p "$TBSS_DIR"

for sub in "${SUBJECTS[@]}"; do
    out="$DATA_DIR/$sub/dwi/preproc"

    dtifit --data="$out/dti_data" \
           --mask="$out/hifi_nodif_brain_mask" \
           --bvecs="$out/dti_data.bvec" \
           --bvals="$out/dti_data.bval" \
           --out="$out/dti"

    cp "$out/dti_FA.nii.gz" "$TBSS_DIR/${sub}_FA.nii.gz"
done
