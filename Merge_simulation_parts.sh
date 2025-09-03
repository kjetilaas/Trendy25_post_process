#!/bin/bash

module load CDO/2.2.2-gompi-2023b

merge_1and2=1
merge_12and3=1

echo "Merging pt1 and 2 from experiment ${experiments[@]}, mergeland1and2=${merge_1and2}"

experiments=('S0' 'S1' 'S2' 'S3') #'S0' 'S1' 'S2' 'S3'
zonalbands=("north" "tropics" "south")

# Define variables for post-processing
variables_all=("FATES_GPP" "FATES_NEP" "CROPPROD1C_LOSS" "TOT_WOODPRODC_LOSS" "FATES_GRAZING" "FATES_FIRE_CLOSS" 
                "FATES_SEEDS_IN_EXTERN_EL" "DWT_WOODPRODC_GAIN" "FATES_HARVEST_WOODPROD_C_FLUX" "FATES_BURNFRAC"
                "FCO2" "FATES_NPP" "FATES_LITTER_IN" "FATES_LITTER_OUT" "FATES_AUTORESP" "HR" "FATES_FROOTMAINTAR"
                "TOTSOMC" "FATES_VEGC" "TOT_WOODPRODC" "TOTCOLC" "TOTECOSYSC" "TOTLITC" "PROD100C" "PROD10C"
                "FATES_LEAFC" "FATES_STRUCTC" "FATES_STOREC" "FATES_SAPWOODC" "FATES_FROOTC"
                "FATES_LITTER_AG_CWD_EL" "FATES_LITTER_AG_FINE_EL" "FATES_LITTER_BG_CWD_EL" "FATES_LITTER_BG_FINE_EL" 
                "FATES_CBALANCE_ERROR" "TLAI" "FATES_FRACTION" "area" "landfrac"
                "landarea_m2" "landareafates_m2") #Derived variables

#Merge pt1 and 2
if [[ $merge_1and2 -eq 1 ]]; then
    echo "Merging pt1 and 2 from experiment ${experiments[@]}"
    for experiment in ${experiments[@]}; do
        cd  "/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/$experiment/"
        for var in ${variables_all[@]}; do
            echo "Processing ${var} for ${experiment}"        
            if [ -f ${var}_${experiment}_pt1_fldsum.nc ] && [ -f ${var}_${experiment}_pt2_fldsum.nc ]; then                
                cdo -O mergetime ${var}_${experiment}_pt1_fldsum.nc ${var}_${experiment}_pt2_fldsum.nc ${var}_${experiment}_pt1and2_fldsum.nc
                echo "Wrote: ${var}_${experiment}_pt1and2_fldsum.nc"
            fi
            for zonalband in ${zonalbands[@]}; do
                if [ -f ${var}_${experiment}_pt1_fldsum_${zonalband}.nc ] && [ -f ${var}_${experiment}_pt2_fldsum_${zonalband}.nc ]; then
                    cdo -O mergetime ${var}_${experiment}_pt1_fldsum_${zonalband}.nc ${var}_${experiment}_pt2_fldsum_${zonalband}.nc ${var}_${experiment}_pt1and2_fldsum_${zonalband}.nc
                    echo "Wrote: ${var}_${experiment}_pt1and2_fldsum_${zonalband}.nc"
                else
                    echo "Missing files for ${var}_${experiment}_pt1and2_fldsum_${zonalband}.nc"
                fi
            done
        done
    done
fi

echo "Merging pt1 and 2 from experiment ${experiments[@]}, mergeland1and2=${merge_12and3}"

#Merge pt 1+2 ("all") with pt3
if [[ $merge_12and3 -eq 1 ]]; then
    echo "Merging pt1+2 and 3 from experiment ${experiments[@]}"
    for experiment in ${experiments[@]}; do
        cd  "/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/$experiment/"
        for var in ${variables_all[@]}; do
            echo "Processing ${var} for ${experiment}"        
            if [ -f ${var}_${experiment}_pt1and2_fldsum.nc ] && [ -f ${var}_${experiment}_pt3_fldsum.nc ]; then                
                cdo -O mergetime ${var}_${experiment}_pt1and2_fldsum.nc ${var}_${experiment}_pt3_fldsum.nc ${var}_${experiment}_Full1701-2024_fldsum.nc
                echo "Wrote: ${var}_${experiment}_Full1701-2024_fldsum.nc"
            fi
            for zonalband in ${zonalbands[@]}; do
                if [ -f ${var}_${experiment}_pt1and2_fldsum_${zonalband}.nc ] && [ -f ${var}_${experiment}_pt3_fldsum_${zonalband}.nc ]; then
                    cdo -O mergetime ${var}_${experiment}_pt1and2_fldsum_${zonalband}.nc ${var}_${experiment}_pt3_fldsum_${zonalband}.nc ${var}_${experiment}_Full1701-2024_fldsum_${zonalband}.nc
                    echo "Wrote: ${var}_${experiment}_Full1701-2024_fldsum_${zonalband}.nc"
                fi
            done
        done
    done
fi