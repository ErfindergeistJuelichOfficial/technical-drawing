#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
mkdir -p out

shroud=dust_shroud.scad
brush=dust_brush.scad
shroud_v2=dust-shroud-v2.scad

export_stl() {
    local part="$1"
    local output="$2"
    local source="$3"
    shift 3
    echo ">> out/$output"
    openscad -o "out/$output" -D "part=\"$part\"" "$@" "$source"
}

export_stl mount absaugung_teilA_mount.stl "$shroud"
export_stl shroud absaugung_teilB_glocke.stl "$shroud"
export_stl shroud absaugung_teilB_glocke_v2.stl "$shroud_v2"
export_stl print absaugung_teilC_buerste_15mm.stl "$brush" -D brush_len=15
export_stl print absaugung_teilC_buerste_25mm.stl "$brush" -D brush_len=25
export_stl test absaugung_teilC_buerste_test.stl "$brush" -D brush_len=15
