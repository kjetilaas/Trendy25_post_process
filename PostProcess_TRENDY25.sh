#!/bin/bash

module load CDO/2.2.2-gompi-2023b

experiments=('S0' 'S1' 'S2' 'S3') #'S0' 'S1' 
sim_pt='pt1'
if [ "$sim_pt" == "pt1" ]; then
    datastamp="202508018"
elif [ "$sim_pt" == "pt2" ]; then
    datastamp="202508020"
elif [ "$sim_pt" == "pt2" ]; then
    datastamp="202508021"    
fi


# Conversion factors
km2_to_m2=1e6
g_to_Gt=1e-15
kg_to_Gt=1e-12
CO2_to_C=12.011/44.01  # Conversion factor from CO2 to C
seconds_per_year=31536000

lonlatwindow="0,360,-60,90"

#Missing variables: NBP, PRODUCT_CLOSS, FIRE_CLOSS_LANDUSECHANGE    

# Define variables for post-processing
variables_all=("FATES_GPP" "FATES_NEP" "CROPPROD1C_LOSS" "TOT_WOODPRODC_LOSS" "FATES_GRAZING" "FATES_FIRE_CLOSS" 
                "FATES_SEEDS_IN_EXTERN_EL" "DWT_WOODPRODC_GAIN" "FATES_HARVEST_WOODPROD_C_FLUX" "FATES_BURNFRAC"
                "FCO2" "FATES_NPP" "FATES_LITTER_IN" "FATES_LITTER_OUT" "FATES_AUTORESP" "HR" "FATES_FROOTMAINTAR"
                "TOTSOMC" "FATES_VEGC" "TOT_WOODPRODC" "TOTCOLC" "TOTECOSYSC" "TOTLITC" "PROD100C" "PROD10C"
                "FATES_LEAFC" "FATES_STRUCTC" "FATES_STOREC" "FATES_SAPWOODC" "FATES_FROOTC"
                "FATES_LITTER_AG_CWD_EL" "FATES_LITTER_AG_FINE_EL" "FATES_LITTER_BG_CWD_EL" "FATES_LITTER_BG_FINE_EL" 
                "FATES_CBALANCE_ERROR" "TLAI" "FATES_FRACTION" "area" "landfrac"
                "landarea_m2" "landareafates_m2") #Derived variables



vars_cdo="FATES_GPP,FATES_NEP,CROPPROD1C_LOSS,TOT_WOODPRODC_LOSS,FATES_GRAZING,FATES_FIRE_CLOSS,FATES_BURNFRAC,FATES_FROOTMAINTAR,\
FATES_SEEDS_IN_EXTERN_EL,DWT_WOODPRODC_GAIN,FATES_HARVEST_WOODPROD_C_FLUX,FCO2,FATES_NPP,FATES_LITTER_IN,FATES_LITTER_OUT,FATES_AUTORESP,HR,\
TOTSOMC,FATES_VEGC,TOT_WOODPRODC,TOTCOLC,TOTECOSYSC,TOTLITC,PROD100C,PROD10C,FATES_LEAFC,FATES_STRUCTC,FATES_STOREC,FATES_SAPWOODC,FATES_FROOTC,\
FATES_LITTER_AG_CWD_EL,FATES_LITTER_AG_FINE_EL,FATES_LITTER_BG_CWD_EL,FATES_LITTER_BG_FINE_EL,\
FATES_CBALANCE_ERROR,TLAI,FATES_FRACTION,area,landfrac"

variables_Cpools=("TOTSOMC" "FATES_VEGC" "TOT_WOODPRODC" "TOTCOLC" "TOTECOSYSC" "TOTLITC" "PROD100C" "PROD10C"
                "FATES_LEAFC" "FATES_STRUCTC" "FATES_STOREC" "FATES_SAPWOODC" "FATES_FROOTC"
                "FATES_LITTER_AG_CWD_EL" "FATES_LITTER_AG_FINE_EL" "FATES_LITTER_BG_CWD_EL" "FATES_LITTER_BG_FINE_EL")

variables_Cfluxes=("FATES_GPP" "FATES_SEEDS_IN_EXTERN_EL" "DWT_WOODPRODC_GAIN" "FATES_HARVEST_WOODPROD_C_FLUX" "FATES_GRAZING" "FATES_BURNFRAC" "FATES_FROOTMAINTAR"
                "FATES_FIRE_CLOSS" "TOT_WOODPRODC_LOSS" "FATES_NEP" "FATES_NPP" "FATES_LITTER_IN" "FATES_LITTER_OUT" "FATES_AUTORESP" "HR")


for experiment in "${experiments[@]}"; do
    echo "Processing ${experiment}"
    case="iHIST1700.f19_g17.fatesnocomp.ctsm5.3.045_noresm_v10.${experiment}_TRENDY2025_${sim_pt}.${datastamp}"

    results_path="/nird/datalake/NS9560K/kjetisaa/TRENDY25/${case}/lnd/hist/"
    temp_path="/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/Temp_files/"
    output_path="/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/$experiment/"

    if [ ! -d "$output_path" ]; then
    mkdir -p "$output_path"
    echo "Created output directory: $output_path"
    fi

    #Skip this part while testing
    if [ 2 -eq 2 ]; then

        cd $results_path
        pwd
        for file in iHIST1700.f19_g17.fatesnocomp.ctsm5.3.045_noresm_v10.${experiment}_TRENDY2025_${sim_pt}.${datastamp}.clm2.h0.*.nc; do

        echo "Processing ${file}"
        cdo selvar,${vars_cdo} ${file} ${temp_path}/Temp_${file%.nc}_selected.nc
        done

        cd $temp_path
        #cdo mergetime -sellonlatbox,$lonlatwindow Temp_*_selected.nc Merged_Temp.nc
        cdo mergetime Temp_*_selected.nc Merged_Temp_wAnt.nc
        cdo sellonlatbox,$lonlatwindow Merged_Temp_wAnt.nc Merged_Temp_1.nc
        cdo aexpr,"landarea_m2=area*landfrac*$km2_to_m2;landareafates_m2=area*landfrac*FATES_FRACTION*$km2_to_m2" Merged_Temp_1.nc Merged_Temp.nc
        cdo yearavg Merged_Temp.nc Merged_Temp_yearavg.nc

        for var in ${variables_all[@]}; do
            cdo selvar,${var} Merged_Temp.nc ${output_path}/${var}_${experiment}_${sim_pt}.nc
            cdo selvar,${var} Merged_Temp_yearavg.nc ${output_path}/${var}_${experiment}_${sim_pt}_yearavg.nc
        done


        for var in ${variables_Cpools[@]}; do    
            if [[ ${var} == FATES_* ]]; then
                cdo mul ${output_path}/${var}_${experiment}_${sim_pt}.nc ${output_path}/landareafates_m2_${experiment}_${sim_pt}.nc temp_${var}.nc
            else
                cdo mul ${output_path}/${var}_${experiment}_${sim_pt}.nc ${output_path}/landarea_m2_${experiment}_${sim_pt}.nc temp_${var}.nc
            fi
            cdo yearavg -fldsum temp_${var}.nc ${output_path}/${var}_${experiment}_${sim_pt}_yearavg_fldsum.nc
        done

        for var in ${variables_Cfluxes[@]}; do    
            if [[ ${var} == FATES_* ]]; then
                cdo mul ${output_path}/${var}_${experiment}_${sim_pt}.nc ${output_path}/landareafates_m2_${experiment}_${sim_pt}.nc temp_${var}.nc
            else
                cdo mul ${output_path}/${var}_${experiment}_${sim_pt}.nc ${output_path}/landarea_m2_${experiment}_${sim_pt}.nc temp_${var}.nc
            fi
            cdo yearavg -fldsum -mulc,$seconds_per_year temp_${var}.nc ${output_path}/${var}_${experiment}_${sim_pt}_yearavg_fldsum.nc
        done

        echo "Post-processing completed. Output files are in ${output_path}"
        echo "Removing temporary files..."
        rm ${temp_path}/Temp_*_selected.nc
        rm ${temp_path}/Merged_Temp*.nc
        rm ${temp_path}/temp_*.nc

        # Calculate fld sum and mean etc
        cd $output_path

    fi
done
