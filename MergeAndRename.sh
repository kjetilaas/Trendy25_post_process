#!/bin/bash

module load CDO/2.2.2-gompi-2023b

# Define experiments and variable lists. Currently needs to run with one experiment at a time
experiments=('S0') #'S0' 'S1' 'S2' 'S3'

input_vars_list_cfluxes=("FATES_GPP" "FATES_AUTORESP" "HR" "FATES_NPP" "FATES_FIRE_CLOSS" "NBP" "FATES_GPP_PF" "FATES_NPP_PF" "FLUC")
output_vars_list_cfluxes=("gpp" "ra" "rh" "npp" "fFire" "nbp" "gpppft" "npppft" "fLuc")

input_vars_list_cpools=("CSOIL" "FATES_VEGC" "CCWD" "TOT_WOODPRODC" "FATES_LEAFC" "CWOOD" "FATES_VEGC_PF")
output_vars_list_cpools=("cSoil" "cVeg" "cCwd" "cProduct" "cLeaf" "cWood" "cVegpft")

input_vars_list_physvars=("TLAI" "TSA" "PR" "FSDS" "QRUNOFF" "EVAPOTRANS" "LANDCOVERFRAC" "MRSO" "FATES_BURNFRAC")
output_vars_list_physvars=("lai" "tas" "pr" "rsds" "mrro" "evapotrans" "landCoverFrac" "mrso" "burntArea")
output_vars_list_physvars_units=(" " "K" "kg m-2 s-1" "W m-2" "kg m-2 s-1" "kg m-2 s-1" " " "kg m-2" "fraction")

#This must start with "FATES_FRACTION"
input_vars_list_all=("FATES_FRACTION" "TLAI" "TSA" "RAIN" "SNOW" "FSDS" "QSOIL" "QVEGE" "QVEGT" "QRUNOFF" "TOTSOILLIQ" "TOTSOILICE" "landfrac" "area" "FATES_NOCOMP_PATCHAREA_PF" "FATES_BURNFRAC" #physical variables
"TOTSOMC" "TOTLITC" "FATES_VEGC" "TOT_WOODPRODC" "FATES_LITTER_AG_CWD_EL" "FATES_LITTER_BG_CWD_EL" "FATES_STRUCTC" "FATES_SAPWOODC" "FATES_LEAFC" "FATES_VEGC_PF" #Carbon pools
"FATES_GPP"  "FATES_NEP" "FATES_AUTORESP" "HR" "FATES_NPP" "FATES_GRAZING" "FATES_FIRE_CLOSS" "FATES_SEEDS_IN_EXTERN_EL" "TOT_WOODPRODC_LOSS"  "FATES_GPP_PF" "FATES_NPP_PF" #Carbon fluxes
)

output_path_base="/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/Formatted"

var_list_g_to_kg=("TOTSOMC" "TOTLITC" "TOT_WOODPRODC" "TOT_WOODPRODC_LOSS" "HR")
g_to_kg=0.001

for experiment in "${experiments[@]}"; do
    output_path="$output_path_base/$experiment"
    if [ ! -d "$output_path" ]; then
        mkdir -p "$output_path"
        echo "Created output directory: $output_path"
    fi
    inputpath="/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/$experiment"
    for var in "${input_vars_list_all[@]}"; do
        echo "Processing variable: $var for experiment: $experiment"
        #if [ ! -f $inputpath/${var}_${experiment}_pt1-3.nc ]; then #Do not exist
        cdo -O mergetime $inputpath/${var}_${experiment}_pt1.nc $inputpath/${var}_${experiment}_pt2.nc $inputpath/${var}_${experiment}_pt3.nc $inputpath/${var}_${experiment}_pt1-3.nc
        #fi
        if [[ $var == FATES_* && $var != FATES_FRACTION && $var != *_PF ]]; then
            echo "Multiplying $var with FATES_FRACTION"
            cdo mul $inputpath/${var}_${experiment}_pt1-3.nc $inputpath/FATES_FRACTION_${experiment}_pt1-3.nc $inputpath/temp_${var}_${experiment}_pt1-3.nc
            mv $inputpath/temp_${var}_${experiment}_pt1-3.nc $inputpath/${var}_${experiment}_pt1-3.nc
        fi
        if [[ " ${var_list_g_to_kg[@]} " =~ " ${var} " ]]; then
            echo "Converting $var from gC/m2 to kg/m2"
            cdo mulc,$g_to_kg $inputpath/${var}_${experiment}_pt1-3.nc $inputpath/temp_${var}_${experiment}_pt1-3.nc
            mv $inputpath/temp_${var}_${experiment}_pt1-3.nc $inputpath/${var}_${experiment}_pt1-3.nc
        fi
    done
    #Calculate NBP as FATES_NEP+FATES_SEEDS_IN_EXTERN_EL-FATES_GRAZING-FATES_FIRE_CLOSS-TOT_WOODPRODC_LOSS
    cdo sub $inputpath/FATES_SEEDS_IN_EXTERN_EL_${experiment}_pt1-3.nc $inputpath/FATES_GRAZING_${experiment}_pt1-3.nc $inputpath/temp1_NBP_${experiment}_pt1-3.nc
    cdo sub $inputpath/temp1_NBP_${experiment}_pt1-3.nc $inputpath/TOT_WOODPRODC_LOSS_${experiment}_pt1-3.nc $inputpath/temp2_NBP_${experiment}_pt1-3.nc
    cdo sub $inputpath/temp2_NBP_${experiment}_pt1-3.nc $inputpath/FATES_FIRE_CLOSS_${experiment}_pt1-3.nc $inputpath/temp3_NBP_${experiment}_pt1-3.nc
    cdo add $inputpath/FATES_NEP_${experiment}_pt1-3.nc $inputpath/temp3_NBP_${experiment}_pt1-3.nc $inputpath/NBP_${experiment}_pt1-3.nc
    rm $inputpath/temp1_NBP_${experiment}_pt1-3.nc $inputpath/temp2_NBP_${experiment}_pt1-3.nc $inputpath/temp3_NBP_${experiment}_pt1-3.nc

    #Calculate PR as RAIN + SNOW
    cdo add $inputpath/RAIN_${experiment}_pt1-3.nc $inputpath/SNOW_${experiment}_pt1-3.nc $inputpath/PR_${experiment}_pt1-3.nc

    #Calculate MRSO as 'TOTSOILICE'+'TOTSOILLIQ'
    cdo add $inputpath/TOTSOILICE_${experiment}_pt1-3.nc $inputpath/TOTSOILLIQ_${experiment}_pt1-3.nc $inputpath/MRSO_${experiment}_pt1-3.nc

    #Calculate evapotrans as 'QSOIL'+'QVEGE'+'QVEGT'
    cdo add $inputpath/QSOIL_${experiment}_pt1-3.nc $inputpath/QVEGE_${experiment}_pt1-3.nc $inputpath/temp_evapotrans_${experiment}_pt1-3.nc
    cdo add $inputpath/temp_evapotrans_${experiment}_pt1-3.nc $inputpath/QVEGT_${experiment}_pt1-3.nc $inputpath/EVAPOTRANS_${experiment}_pt1-3.nc
    rm $inputpath/temp_evapotrans_${experiment}_pt1-3.nc

    #Calculate cSoil from TOTSOMC and TOTLITC
    cdo add $inputpath/TOTSOMC_${experiment}_pt1-3.nc $inputpath/TOTLITC_${experiment}_pt1-3.nc $inputpath/CSOIL_${experiment}_pt1-3.nc

    #Calculate CCWD as "FATES_LITTER_AG_CWD_EL" + "FATES_LITTER_BG_CWD_EL"
    cdo add $inputpath/FATES_LITTER_AG_CWD_EL_${experiment}_pt1-3.nc $inputpath/FATES_LITTER_BG_CWD_EL_${experiment}_pt1-3.nc $inputpath/CCWD_${experiment}_pt1-3.nc

    #Calculate cwood from "FATES_STRUCTC" + "FATES_SAPWOODC"
    cdo add $inputpath/FATES_STRUCTC_${experiment}_pt1-3.nc $inputpath/FATES_SAPWOODC_${experiment}_pt1-3.nc $inputpath/CWOOD_${experiment}_pt1-3.nc

    #Calculate fluc from FATES_GRAZING and TOT_WOODPRODC_LOSS
    cdo add $inputpath/FATES_GRAZING_${experiment}_pt1-3.nc $inputpath/TOT_WOODPRODC_LOSS_${experiment}_pt1-3.nc $inputpath/FLUC_${experiment}_pt1-3.nc

    #Generate landCoverFrac from FATES_NOCOMP_PATCHAREA_PF. But need to add an extra PFT for bare ground that is the difference between landfrac and sum of FATES_NOCOMP_PATCHAREA_PF     
    cdo merge $inputpath/FATES_NOCOMP_PATCHAREA_PF_${experiment}_pt1-3.nc  $inputpath/FATES_FRACTION_${experiment}_pt1-3.nc $inputpath/landfrac_${experiment}_pt1-3.nc $inputpath/area_${experiment}_pt1-3.nc $inputpath/LANDCOVERFRAC_${experiment}_pt1-3.nc
done

module purge
module load NCO/5.1.9-iomkl-2022a

for experiment in "${experiments[@]}"; do 
    output_path="$output_path_base/$experiment"
    echo Renaming special cases: 
    ncrename -v "FATES_NEP","NBP" $inputpath/NBP_${experiment}_pt1-3.nc    
    ncrename -v "RAIN","PR" $inputpath/PR_${experiment}_pt1-3.nc
    ncrename -v "TOTSOMC","CSOIL" $inputpath/CSOIL_${experiment}_pt1-3.nc
    ncrename -v "FATES_LITTER_AG_CWD_EL","CCWD" $inputpath/CCWD_${experiment}_pt1-3.nc
    ncrename -v "FATES_STRUCTC","CWOOD" $inputpath/CWOOD_${experiment}_pt1-3.nc
    ncrename -v "QSOIL","EVAPOTRANS" $inputpath/EVAPOTRANS_${experiment}_pt1-3.nc
    ncrename -v "TOTSOILICE","MRSO" $inputpath/MRSO_${experiment}_pt1-3.nc
    ncrename -v "FATES_GRAZING","FLUC" $inputpath/FLUC_${experiment}_pt1-3.nc

    ncrename -v "FATES_NOCOMP_PATCHAREA_PF","landCoverFrac" $inputpath/LANDCOVERFRAC_${experiment}_pt1-3.nc
    ncatted -O -a _FillValue,"landCoverFrac",m,f,-99999 $inputpath/LANDCOVERFRAC_${experiment}_pt1-3.nc 
    ncatted -O -a missing_value,"landCoverFrac",m,f,-99999 $inputpath/LANDCOVERFRAC_${experiment}_pt1-3.nc
    ncatted -O -a _FillValue,"FATES_FRACTION",m,f,-99999 $inputpath/LANDCOVERFRAC_${experiment}_pt1-3.nc 
    ncatted -O -a missing_value,"FATES_FRACTION",m,f,-99999 $inputpath/LANDCOVERFRAC_${experiment}_pt1-3.nc
    ncatted -O -a _FillValue,"landfrac",m,f,-99999 $inputpath/LANDCOVERFRAC_${experiment}_pt1-3.nc 
    ncatted -O -a missing_value,"landfrac",m,f,-99999 $inputpath/LANDCOVERFRAC_${experiment}_pt1-3.nc    
    ncatted -O -a _FillValue,"area",m,f,-99999 $inputpath/LANDCOVERFRAC_${experiment}_pt1-3.nc 
    ncatted -O -a missing_value,"area",m,f,-99999 $inputpath/LANDCOVERFRAC_${experiment}_pt1-3.nc

    #rename variable fates_levpft to PFT
    #ncrename -v "fates_levpft","PFT" $inputpath/LANDCOVERFRAC_${experiment}_pt1-3.nc

    echo Formatting physical variables from $experiment   
    inputpath="/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/$experiment"
    for ((i=0; i<${#input_vars_list_physvars[@]}; i++)) do        
        variable=${input_vars_list_physvars[$i]}
        variable_new=${output_vars_list_physvars[$i]}
        unit_new=${output_vars_list_physvars_units[$i]}
        echo "Renaming and modifying variable: $variable to $variable_new, with unit $unit_new"
        ncrename -v $variable,$variable_new $inputpath/${variable}_${experiment}_pt1-3.nc
        ncatted -O -a units,"${variable_new}",m,c,"$unit_new" $inputpath/${variable}_${experiment}_pt1-3.nc
        ncatted -O -a _FillValue,"${variable_new}",m,f,-99999 $inputpath/${variable}_${experiment}_pt1-3.nc 
        ncatted -O -a missing_value,"${variable_new}",m,f,-99999 $inputpath/${variable}_${experiment}_pt1-3.nc
        ncatted -O -a long_name,"${variable_new}",d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc
        ncatted -O -a landunit_mask,"${variable_new}",d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc
        #remove global attributes
        ncatted -O -a comment*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc  
        ncatted -O -a ltype*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc  
        ncatted -O -a ctyp*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a case*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                                              
        ncatted -O -a Init*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a PFT*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a Hill*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a Surf*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a rev*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a ver*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a host*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a user*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a time*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a NCO*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a CDO*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a Conv*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                               
        ncatted -O -a source*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc   
        ncatted -O -a title*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                             
        ncatted -O -a history*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc       
        if [ "$variable" == "FATES_BURNFRAC" ]; then
            # For burnt area, rename but do not move file yet, as it needs to be modified with python script later
            echo "Note: For burnt area, renaming but not moving file yet, as it needs to be modified with python script later"
            mv $inputpath/${variable}_${experiment}_pt1-3.nc $inputpath/CLM-FATES_${experiment}_${variable_new}.nc
        else
            mv $inputpath/${variable}_${experiment}_pt1-3.nc $output_path/CLM-FATES_${experiment}_${variable_new}.nc
        fi
    done
    echo Formatting carbon pools from $experiment
    for ((i=0; i<${#input_vars_list_cpools[@]}; i++)) do
        variable=${input_vars_list_cpools[$i]}
        variable_new=${output_vars_list_cpools[$i]}
        echo "Renaming and modifying variable: $variable to $variable_new, with unit kg m-2"        
        ncrename -v $variable,$variable_new $inputpath/${variable}_${experiment}_pt1-3.nc        
        ncatted -O -a units,"${variable_new}",m,c,"kg m-2" $inputpath/${variable}_${experiment}_pt1-3.nc
        ncatted -O -a _FillValue,"${variable_new}",m,f,-99999 $inputpath/${variable}_${experiment}_pt1-3.nc 
        ncatted -O -a missing_value,"${variable_new}",m,f,-99999 $inputpath/${variable}_${experiment}_pt1-3.nc   
        ncatted -O -a long_name,"${variable_new}",d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc
        ncatted -O -a landunit_mask,"${variable_new}",d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc        
        #remove global attributes
        ncatted -O -a comment*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc  
        ncatted -O -a ltype*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc  
        ncatted -O -a ctyp*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a case*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                                              
        ncatted -O -a Init*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a PFT*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a Hill*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a Surf*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a rev*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a ver*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a host*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a user*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a time*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a NCO*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a CDO*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a Conv*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                               
        ncatted -O -a source*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc   
        ncatted -O -a title*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                             
        ncatted -O -a history*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc             
        mv $inputpath/${variable}_${experiment}_pt1-3.nc $output_path/CLM-FATES_${experiment}_${variable_new}.nc
    done
    echo Formatting carbon fluxes from $experiment
    for ((i=0; i<${#input_vars_list_cfluxes[@]}; i++)) do        
        variable=${input_vars_list_cfluxes[$i]}
        variable_new=${output_vars_list_cfluxes[$i]}
        echo "Renaming and modifying variable: $variable to $variable_new, with unit kg m-2 s-1"        
        ncrename -v $variable,$variable_new $inputpath/${variable}_${experiment}_pt1-3.nc        
        ncatted -O -a units,"${variable_new}",m,c,"kg m-2 s-1" $inputpath/${variable}_${experiment}_pt1-3.nc
        ncatted -O -a _FillValue,"${variable_new}",m,f,-99999 $inputpath/${variable}_${experiment}_pt1-3.nc 
        ncatted -O -a missing_value,"${variable_new}",m,f,-99999 $inputpath/${variable}_${experiment}_pt1-3.nc
        ncatted -O -a long_name,"${variable_new}",d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc
        ncatted -O -a landunit_mask,"${variable_new}",d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc            
        #remove global attributes
        ncatted -O -a comment*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc  
        ncatted -O -a ltype*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc  
        ncatted -O -a ctyp*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a case*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                                              
        ncatted -O -a Init*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a PFT*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a Hill*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a Surf*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a rev*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a ver*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a host*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a user*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a time*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a NCO*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a CDO*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                       
        ncatted -O -a Conv*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                               
        ncatted -O -a source*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc   
        ncatted -O -a title*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc                             
        ncatted -O -a history*,global,d,c," " $inputpath/${variable}_${experiment}_pt1-3.nc  
        mv $inputpath/${variable}_${experiment}_pt1-3.nc $output_path/CLM-FATES_${experiment}_${variable_new}.nc
    done
done

#Run python script
. /nird/home/kjetisaa/xesmf_clm_fates_diagnostic/scripts/setup.sh
python Modify_pft_lev_variables.py ${experiments[0]}  #Only one experiment at a time now, which is read from command line argument

module purge
module load NCO/5.1.9-iomkl-2022a

pftlevvars=('cVegpft' 'gpppft' 'npppft')
for experiment in "${experiments[@]}"; do 
    output_path="$output_path_base/$experiment"
    ncatted -O -a _FillValue,"landCoverFrac",m,f,-99999 $output_path/CLM-FATES_${experiment}_landCoverFrac_wBareGround.nc
    ncatted -O -a missing_value,"landCoverFrac",m,f,-99999 $output_path/CLM-FATES_${experiment}_landCoverFrac_wBareGround.nc
    ncatted -O -a history*,global,d,c," " $output_path/CLM-FATES_${experiment}_landCoverFrac_wBareGround.nc
    mv $output_path/CLM-FATES_${experiment}_landCoverFrac_wBareGround.nc $output_path/CLM-FATES_${experiment}_landCoverFrac.nc
    for var in "${pftlevvars[@]}"; do
        ncatted -O -a _FillValue,"$var",m,f,-99999 $output_path/CLM-FATES_${experiment}_${var}_wBareGround.nc
        ncatted -O -a missing_value,"$var",m,f,-99999 $output_path/CLM-FATES_${experiment}_${var}_wBareGround.nc
        ncatted -O -a history*,global,d,c," " $output_path/CLM-FATES_${experiment}_${var}_wBareGround.nc
        mv $output_path/CLM-FATES_${experiment}_${var}_wBareGround.nc $output_path/CLM-FATES_${experiment}_${var}.nc        
    done
done

. /nird/home/kjetisaa/xesmf_clm_fates_diagnostic/scripts/setup.sh
python Process_burntArea.py ${experiments[0]}  #Only one experiment at a time now, which is read from command line argument
python Loop_over_and_fix_lat_lon.py ${experiments[0]}  #Only one experiment at a time now, which is read from command line argument

echo "###"
echo "MergeAndRename.sh done!"
echo "Including running Process_burntArea.py and Loop_over_and_fix_lat_lon.py"
echo "Output files are in $output_path_base/<experiment>/CLM-FATES_<experiment>_<variable>.nc"
echo "###"

if [ 2 -eq 2 ]; then
    #Sanity check:
    module purge
    module load CDO/2.2.2-gompi-2023b
    for experiment in "${experiments[@]}"; do
        kg_to_Gt=1e-12
        #last 12 months
        cdo selvar,area -mulc,1e6 $output_path/CLM-FATES_${experiment}_landCoverFrac.nc temp_${experiment}_area.nc
        cdo selvar,landfrac $output_path/CLM-FATES_${experiment}_landCoverFrac.nc temp_${experiment}_landfrac.nc
        cdo -seltimestep,3877/3888 $output_path/CLM-FATES_${experiment}_nbp.nc temp_${experiment}_NBP_lastyr.nc 
        cdo mul temp_${experiment}_NBP_lastyr.nc temp_${experiment}_area.nc temp_${experiment}_NBP_prGridcell.nc
        cdo mul temp_${experiment}_NBP_prGridcell.nc temp_${experiment}_landfrac.nc temp_${experiment}_NBP_prGridcell_Land.nc
        cdo fldsum temp_${experiment}_NBP_prGridcell_Land.nc temp_${experiment}_NBP_prGridcell_fldsum.nc
        cdo mul temp_${experiment}_NBP_prGridcell_fldsum.nc sec_per_month.nc temp_${experiment}_NBP_prGridcell_fldsumTimesSprM.nc
        cdo mulc,$kg_to_Gt temp_${experiment}_NBP_prGridcell_fldsumTimesSprM.nc temp_${experiment}_NBP_prGridcell_fldsum_PgCmon.nc    
        cdo timsum temp_${experiment}_NBP_prGridcell_fldsum_PgCmon.nc temp_${experiment}_NBP_prGridcell_fldsum_PgCyr.nc
        echo "Sanity check - NBP in first year for experiment $experiment in PgC/yr:"
        ncdump temp_${experiment}_NBP_prGridcell_fldsum_PgCyr.nc |tail -n 3
        tail -n 1 CLM-FATES_zonalNBP_${experiment}.txt
        rm temp_${experiment}_*nc
    done
fi