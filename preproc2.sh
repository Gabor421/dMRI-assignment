#!/usr/bin/env bash
set -euo pipefail

DATA_DIR="$HOME/data/advanced_course/data"
SUBJECTS=(sub-421568 sub-547024 sub-790628)   #sub-377225 already done by hand

for sub in "${SUBJECTS[@]}"; do
    dwi_dir="$DATA_DIR/$sub/dwi"
    out="$dwi_dir/preproc"
    mkdir -p "$out"

    pe=$(grep -m1 '"PhaseEncodingDirection"' "$dwi_dir/${sub}_dwi.json" | cut -d'"' -f4)
    trt=$(grep -m1 '"TotalReadoutTime"' "$dwi_dir/${sub}_dwi.json" | tr -dc '0-9.')
    [ "$pe" = "j-" ] || { echo "$sub: unexpected phase encoding '$pe'"; exit 1; }

    printf '0 -1 0 %s\n0 1 0 %s\n' "$trt" "$trt" > "$out/acqparams.txt"
    seq "$(fslnvols "$dwi_dir/${sub}_dwi.nii.gz")" | sed 's/.*/1/' | paste -sd' ' > "$out/index.txt"

    topup --imain="$dwi_dir/${sub}_b0_merged.nii.gz" \
          --datain="$out/acqparams.txt" \
          --config=b02b0.cnf \
          --out="$out/topup_b0" \
          --iout="$out/topup_b0_iout" \
          --fout="$out/topup_b0_fout"

    fslmaths "$out/topup_b0_iout" -Tmean "$out/topup_b0_iout_mean"
    bet "$out/topup_b0_iout_mean" "$out/hifi_nodif_brain" -m -f 0.2

    eddy --imain="$dwi_dir/${sub}_dwi.nii.gz" \
         --mask="$out/hifi_nodif_brain_mask" \
         --index="$out/index.txt" \
         --acqp="$out/acqparams.txt" \
         --bvecs="$dwi_dir/${sub}_dwi.bvec" \
         --bvals="$dwi_dir/${sub}_dwi.bval" \
         --fwhm=0 \
         --topup="$out/topup_b0" \
         --flm=quadratic \
         --out="$out/eddy_unwarped_images" \
         --data_is_shelled
done
