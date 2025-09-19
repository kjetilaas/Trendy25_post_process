#!/bin/bash

module load CDO/2.2.2-gompi-2023b

experiments=('S0' 'S1' 'S2' 'S3') #'S0' 'S1' 'S2' 'S3'
sim_pts=('pt1' 'pt2' 'pt3')

# Conversion factors
km2_to_m2=1e6
g_to_Gt=1e-15
kg_to_Gt=1e-12
CO2_to_C=0.272915 #12.011/44.01  # Conversion factor from CO2 to C
seconds_per_year=31536000                 

lonlatwindow="0,360,-60,90"

lonlatwindow_north="0,360,30.000001,90"
lonlatwindow_tropics="0,360,-30,30"
lonlatwindow_south="0,360,-90,-30.000001"

#Missing variables: NBP, PRODUCT_CLOSS, FIRE_CLOSS_LANDUSECHANGE    

# Define variables for post-processing
#input_vars_list_physvars = ['TSA','RAIN','SNOW','area','FSDS','FCEV','FCTR','FGEV','QRUNOFF','QSOIL','QVEGE','QVEGT','TLAI']
#input_vars_list_soilwater = ['SOILICE','SOILLIQ','TSOI']
variables_new=("TOTSOILLIQ" "TOTSOILICE" "FATES_NOCOMP_PATCHAREA_PF" "FATES_GPP_PF" "FATES_NPP_PF" "FATES_VEGC_PF" "area" "landfrac" "landarea_m2" "landareafates_m2")

variables_all=("TSA" "RAIN" "SNOW" "FSDS" "QRUNOFF" "QSOIL" "QVEGE" "QVEGT" "SOILICE" "SOILLIQ" "TSOI" "TOTSOILLIQ" "TOTSOILICE"
                "FATES_NOCOMP_PATCHAREA_PF" "FATES_GPP_PF" "FATES_NPP_PF" "FATES_VEGC_PF"
                "FATES_GPP" "FATES_NEP" "CROPPROD1C_LOSS" "TOT_WOODPRODC_LOSS" "FATES_GRAZING" "FATES_FIRE_CLOSS"
                "FATES_SEEDS_IN_EXTERN_EL" "DWT_WOODPRODC_GAIN" "FATES_HARVEST_WOODPROD_C_FLUX" "FATES_BURNFRAC"
                "FCO2" "FATES_NPP" "FATES_LITTER_IN" "FATES_LITTER_OUT" "FATES_AUTORESP" "HR" "FATES_FROOTMAINTAR"
                "TOTSOMC" "FATES_VEGC" "TOT_WOODPRODC" "TOTCOLC" "TOTECOSYSC" "TOTLITC" "PROD100C" "PROD10C"
                "FATES_LEAFC" "FATES_STRUCTC" "FATES_STOREC" "FATES_SAPWOODC" "FATES_FROOTC"
                "FATES_LITTER_AG_CWD_EL" "FATES_LITTER_AG_FINE_EL" "FATES_LITTER_BG_CWD_EL" "FATES_LITTER_BG_FINE_EL" 

                "FATES_CBALANCE_ERROR" "TLAI" "FATES_FRACTION" "area" "landfrac"
                "landarea_m2" "landareafates_m2") #Derived variables


vars_cdo_new="FATES_NOCOMP_PATCHAREA_PF,FATES_GPP_PF,FATES_NPP_PF,FATES_VEGC_PF,TOTSOILLIQ,TOTSOILICE,FATES_FRACTION,area,landfrac"

vars_cdo="TSA,RAIN,SNOW,FSDS,QRUNOFF,QSOIL,QVEGE,QVEGT,SOILICE,SOILLIQ,TSOI,TOTSOILLIQ,TOTSOILICE,FATES_NOCOMP_PATCHAREA_PF,FATES_GPP_PF,FATES_NPP_PF,FATES_VEGC_PF,\
FATES_GPP,FATES_NEP,CROPPROD1C_LOSS,TOT_WOODPRODC_LOSS,FATES_GRAZING,FATES_FIRE_CLOSS,FATES_BURNFRAC,FATES_FROOTMAINTAR,\
FATES_SEEDS_IN_EXTERN_EL,DWT_WOODPRODC_GAIN,FATES_HARVEST_WOODPROD_C_FLUX,FCO2,FATES_NPP,FATES_LITTER_IN,FATES_LITTER_OUT,FATES_AUTORESP,HR,\
TOTSOMC,FATES_VEGC,TOT_WOODPRODC,TOTCOLC,TOTECOSYSC,TOTLITC,PROD100C,PROD10C,FATES_LEAFC,FATES_STRUCTC,FATES_STOREC,FATES_SAPWOODC,FATES_FROOTC,\
FATES_LITTER_AG_CWD_EL,FATES_LITTER_AG_FINE_EL,FATES_LITTER_BG_CWD_EL,FATES_LITTER_BG_FINE_EL,\
FATES_CBALANCE_ERROR,TLAI,FATES_FRACTION,area,landfrac"

#For only doing the new, overwrite variables_all and vars_cdo
#variables_all=$variables_new
#vars_cdo=$vars_cdo_new

variables_Cpools=("TOTSOMC" "FATES_VEGC" "TOT_WOODPRODC" "TOTCOLC" "TOTECOSYSC" "TOTLITC" "PROD100C" "PROD10C"
                "FATES_LEAFC" "FATES_STRUCTC" "FATES_STOREC" "FATES_SAPWOODC" "FATES_FROOTC"
                "FATES_LITTER_AG_CWD_EL" "FATES_LITTER_AG_FINE_EL" "FATES_LITTER_BG_CWD_EL" "FATES_LITTER_BG_FINE_EL")

variables_Cfluxes=("FATES_GPP" "FATES_SEEDS_IN_EXTERN_EL" "DWT_WOODPRODC_GAIN" "FATES_HARVEST_WOODPROD_C_FLUX" "FATES_GRAZING" "FATES_BURNFRAC" "FATES_FROOTMAINTAR"
                "FATES_FIRE_CLOSS" "TOT_WOODPRODC_LOSS" "FATES_NEP" "FATES_NPP" "FATES_LITTER_IN" "FATES_LITTER_OUT" "FATES_AUTORESP" "HR")




for experiment in "${experiments[@]}"; do    
    for sim_pt in "${sim_pts[@]}"; do
        if [ "$sim_pt" == "pt1" ]; then
            datastamp="202508018"
        elif [ "$sim_pt" == "pt2" ]; then
            datastamp="202508020"
            #adjust for "corrected" S3 later
        elif [ "$sim_pt" == "pt3" ]; then
            datastamp="202508021"    
            #adjust for "corrected" S3 later
        fi
        echo "Processing ${experiment}, simpart ${sim_pt}"
        if [ "$sim_pt" == "pt2" ] && [ "$experiment" == "S3" ]; then
            case="iHIST1700.f19_g17.fatesnocomp.ctsm5.3.045_noresm_v10.${experiment}_TRENDY2025_pt2_corrected.202508021"
        elif [ "$sim_pt" == "pt3" ] && [ "$experiment" == "S3" ]; then
            case="iHIST1700.f19_g17.fatesnocomp.ctsm5.3.045_noresm_v10.${experiment}_TRENDY2025_pt3_corrected.202508024"
        else
            case="iHIST1700.f19_g17.fatesnocomp.ctsm5.3.045_noresm_v10.${experiment}_TRENDY2025_${sim_pt}.${datastamp}"
        fi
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
            for file in $case.clm2.h0.*.nc; do

            echo "Processing ${file}"
            cdo selvar,${vars_cdo} ${file} ${temp_path}/Temp_${file%.nc}_selected.nc
            done

            cd $temp_path
            #cdo mergetime -sellonlatbox,$lonlatwindow Temp_*_selected.nc Merged_Temp.nc
            cdo -O mergetime Temp_*_selected.nc Merged_Temp_wAnt.nc
            cdo sellonlatbox,$lonlatwindow Merged_Temp_wAnt.nc Merged_Temp_1.nc
            cdo aexpr,"landarea_m2=area*landfrac*$km2_to_m2;landareafates_m2=area*landfrac*FATES_FRACTION*$km2_to_m2" Merged_Temp_1.nc Merged_Temp.nc

            for var in ${variables_all[@]}; do
                cdo selvar,${var} Merged_Temp.nc ${output_path}/${var}_${experiment}_${sim_pt}.nc            
            done


            for var in ${variables_Cpools[@]}; do    
                if [[ ${var} == FATES_* ]]; then
                    cdo mul ${output_path}/${var}_${experiment}_${sim_pt}.nc ${output_path}/landareafates_m2_${experiment}_${sim_pt}.nc temp_${var}.nc
                else
                    cdo mul ${output_path}/${var}_${experiment}_${sim_pt}.nc ${output_path}/landarea_m2_${experiment}_${sim_pt}.nc temp_${var}.nc
                fi
                cdo fldsum temp_${var}.nc ${output_path}/${var}_${experiment}_${sim_pt}_fldsum.nc
            done

            for var in ${variables_Cfluxes[@]}; do    
                if [[ ${var} == FATES_* ]]; then
                    cdo mul ${output_path}/${var}_${experiment}_${sim_pt}.nc ${output_path}/landareafates_m2_${experiment}_${sim_pt}.nc temp_${var}.nc
                else
                    cdo mul ${output_path}/${var}_${experiment}_${sim_pt}.nc ${output_path}/landarea_m2_${experiment}_${sim_pt}.nc temp_${var}.nc
                fi
                cdo fldsum temp_${var}.nc ${output_path}/${var}_${experiment}_${sim_pt}_fldsum.nc
            done

            echo "Post-processing completed. Output files are in ${output_path}"
            echo "Removing temporary files..."
            rm ${temp_path}/Temp_*_selected.nc
            rm ${temp_path}/Merged_Temp*.nc
            rm ${temp_path}/temp_*.nc


        fi
        if [ 2 -eq 1 ]; then
            var="FCO2"
            cdo mul ${output_path}/${var}_${experiment}_${sim_pt}.nc ${output_path}/landarea_m2_${experiment}_${sim_pt}.nc temp_${var}.nc
            cdo fldsum -mulc,$CO2_to_C temp_${var}.nc ${output_path}/${var}_${experiment}_${sim_pt}_fldsum.nc
        fi

        if [ 2 -eq 1 ]; then
            cd ${temp_path}
            for var in ${variables_all[@]}; do
                if [[ ${var} == FATES_* ]]; then
                    cdo mul ${output_path}/${var}_${experiment}_${sim_pt}.nc ${output_path}/landareafates_m2_${experiment}_${sim_pt}.nc temp_${var}.nc
                else
                    cdo mul ${output_path}/${var}_${experiment}_${sim_pt}.nc ${output_path}/landarea_m2_${experiment}_${sim_pt}.nc temp_${var}.nc            
                fi            
                cdo fldsum temp_${var}.nc ${output_path}/${var}_${experiment}_${sim_pt}_fldsum.nc
                cdo fldsum -sellonlatbox,$lonlatwindow_north temp_${var}.nc ${output_path}/${var}_${experiment}_${sim_pt}_fldsum_north.nc
                cdo fldsum -sellonlatbox,$lonlatwindow_tropics temp_${var}.nc ${output_path}/${var}_${experiment}_${sim_pt}_fldsum_tropics.nc
                cdo fldsum -sellonlatbox,$lonlatwindow_south temp_${var}.nc ${output_path}/${var}_${experiment}_${sim_pt}_fldsum_south.nc
            done
            rm ${temp_path}/temp_*.nc
        fi
    done
done