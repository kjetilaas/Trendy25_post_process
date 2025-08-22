#!/bin/bash

module load CDO/2.2.2-gompi-2023b

experiments=('S0' 'S1' 'S2' 'S3')
# Define variables for post-processing
variables_all=("FATES_GPP" "FATES_NEP" "CROPPROD1C_LOSS" "TOT_WOODPRODC_LOSS" "FATES_GRAZING" "FATES_FIRE_CLOSS" 
                "FATES_SEEDS_IN_EXTERN_EL" "DWT_WOODPRODC_GAIN" "FATES_HARVEST_WOODPROD_C_FLUX" "FATES_BURNFRAC"
                "FCO2" "FATES_NPP" "FATES_LITTER_IN" "FATES_LITTER_OUT" "FATES_AUTORESP" "HR" "FATES_FROOTMAINTAR"
                "TOTSOMC" "FATES_VEGC" "TOT_WOODPRODC" "TOTCOLC" "TOTECOSYSC" "TOTLITC" "PROD100C" "PROD10C"
                "FATES_LEAFC" "FATES_STRUCTC" "FATES_STOREC" "FATES_SAPWOODC" "FATES_FROOTC"
                "FATES_LITTER_AG_CWD_EL" "FATES_LITTER_AG_FINE_EL" "FATES_LITTER_BG_CWD_EL" "FATES_LITTER_BG_FINE_EL" 
                "FATES_CBALANCE_ERROR" "TLAI" "FATES_FRACTION" "area" "landfrac"
                "landarea_m2" "landareafates_m2") #Derived variables

for experiment in ${experiments[@]}; do
    cd  "/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/$experiment/"
    for var in ${variables_all[@]}; do
        echo "Processing ${var} for ${experiment}"        
        if [ -f ${var}_${experiment}_pt1_yearavg.nc ] && [ -f ${var}_${experiment}_pt2_yearavg.nc ]; then
            cdo -O mergetime ${var}_${experiment}_pt1_yearavg.nc ${var}_${experiment}_pt2_yearavg.nc ${var}_${experiment}_all_yearavg.nc
            echo "Wrote: ${var}_${experiment}_all_yearavg.nc"
        fi
        if [ -f ${var}_${experiment}_pt1_yearavg_fldsum.nc ] && [ -f ${var}_${experiment}_pt2_yearavg_fldsum.nc ]; then                
            cdo -O mergetime ${var}_${experiment}_pt1_yearavg_fldsum.nc ${var}_${experiment}_pt2_yearavg_fldsum.nc ${var}_${experiment}_all_yearavg_fldsum.nc
            echo "Wrote: ${var}_${experiment}_all_yearavg_fldsum.nc"
        fi
    done
done