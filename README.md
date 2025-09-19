Trendy 2025 Post processing scripts (NIRD)
Workflow:
- run PostProcess_TRENDY25.sh to produce individual files pr variable for each simulation
- run MergeAndRename.sh to combine simulations (pt1-3), combine composite variables, change units and change variable names.
    - in this script we also call Modify_pft_lev_variables.py to produce pft-level files with pft-names in global attributes
- run Process_burntArea.py
- run Loop_over_and_fix_lat_lon.py
