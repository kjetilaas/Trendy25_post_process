Trendy 2025 Post processing scripts (NIRD)
Workflow:
- run PostProcess_TRENDY25.sh to produce individual files pr variable for each simulation
- run Merge_simulation_parts.sh to merge pt1, 2 and 3 
- run MergeAndRename.sh to combine composite variables, change units and change variable names.
    - in this script we also call Modify_pft_lev_variables.py to produce pft-level files with pft-names in global attributes
- run Loop_over_and_fix_lat_lon.py
