import sys

import xarray as xr
import numpy as np
import os

#Take experiment as argument
experiment = sys.argv[1]

print(f"Processing experiment in Modify_pft_lev_variables: {experiment}")

experiments = [experiment]  # 'S0', 'S1', 'S2', 'S3' #This is legacy, only one experiment at a time now which is read from command line argument


fates_pftname=["bare_ground","broadleaf_evergreen_tropical_tree","needleleaf_evergreen_extratrop_tree",
               "needleleaf_colddecid_extratrop_tree","broadleaf_evergreen_extratrop_tree",
               "broadleaf_hydrodecid_troical_tree","broadleaf_colddecid_extratrop_tree",
               "broadleaf_evergreen_extratrop_shrub","broadleaf_hydrodecid_extratrop_shrub",
               "broadleaf_colddecid_extratrop_shrub","broadleaf_evergreen_arctc_shrub",
               "broadleaf_colddecid_arctic_shrub","arctic_c3_grass","cool_c3_grass","c4_grass"]

def construct_landcoverfrac_var(ds):
    ## need a special variable called 'landcoverfrac'. should sum to landfrac.
    ## each PFT 1-n = FATES_FRACTION * FATES_NOCOMP_PATCHAREA_PF(:) * landfrac
    ## make PFT 0 that is ( (1 - sum(FATES_NOCOMP_PATCHAREA_PF))*FATES_FRACTION + (1-FATES_FRACTION) )*landfrac
    dataarrays_out = {}
    #nonpft_landcoverfrac = ((1. - self['FATES_NOCOMP_PATCHAREA_PF'].sum(dim='fates_levpft') * self['FATES_FRACTION']) + (1.- self['FATES_FRACTION']))* self['landfrac'] 
    nonpft_landcoverfrac = ((1. - ds['landCoverFrac'].sum(dim='fates_levpft')) * ds['FATES_FRACTION'] + (1.- ds['FATES_FRACTION']))* ds['landfrac'] 
    nonpft_landcoverfrac = nonpft_landcoverfrac.expand_dims(dim={'fates_levpft':np.arange(1)})
    pfts_landcoverfrac = ds['FATES_FRACTION'] * ds['landCoverFrac'] * ds['landfrac'] 
    landcoverfrac = xr.concat((nonpft_landcoverfrac,pfts_landcoverfrac), dim='fates_levpft')
    print(landcoverfrac.coords)
    print(landcoverfrac.shape)
    landcoverfrac = landcoverfrac.rename({'fates_levpft': 'PFT'})

    dataarrays_out  = landcoverfrac
    ds.update({'landcoverfrac':dataarrays_out, 'PFT': landcoverfrac.coords['PFT']})
    #return dataarrays_out

for experiment in experiments:
    filename_in=f'/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/Formatted/{experiment}/CLM-FATES_{experiment}_landCoverFrac.nc'
    filename_out=f'/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/Formatted/{experiment}/CLM-FATES_{experiment}_landCoverFrac_wBareGround.nc' #f'test.nc'
    ds=xr.open_dataset(filename_in)

    #nonpft_landcoverfrac = ((1. - self['FATES_NOCOMP_PATCHAREA_PF'] .sum(dim='fates_levpft') * self['FATES_FRACTION'] ) + (1.- self['FATES_FRACTION'] ))* self['landfrac'] 
    #nonpft_landcoverfrac = nonpft_landcoverfrac.expand_dims(dim={'fates_levpft':np.arange(1)})
    
    # Read landCoverFrac variables
    landCoverFrac = ds['landCoverFrac']  # dims: (time, fates_levpft, lat, lon)
    fates_fraction = ds['FATES_FRACTION']  # dims: (time, fates_levpft, lat, lon)
    landfrac = ds['landfrac']  # dims: (time, lat, lon)
    print(landCoverFrac.shape)
    print(ds.coords)
    construct_landcoverfrac_var(ds)
    print(landCoverFrac.shape)
    print(ds.coords)
    #landCoverFrac_new = construct_landcoverfrac_var(ds)
    ds = ds.drop_vars(["landCoverFrac", "fates_levpft","FATES_FRACTION"])
    ds = ds.rename({"landcoverfrac": "landCoverFrac"})
    #nonpft_landcoverfrac = ((1. - landCoverFrac.sum(dim='fates_levpft') * fates_fraction) + (1.- fates_fraction))* landfrac


    # Add attribute to landCoverFrac (replace with your desired attribute value)
    ds['landCoverFrac'].attrs['description'] = 'landCoverFrac with bare_ground as PFT 0'  # <-- Edit as needed
    ds = ds.transpose("time", "PFT", "bnds", "lat", "lon")
    for i, pft in enumerate(fates_pftname):
        ds.attrs[f'PFT{i}'] = pft
        ds.to_netcdf(filename_out)
    ds.to_netcdf(filename_out)

    pftlevvars=['cVegpft', 'gpppft', 'npppft']
    for var in pftlevvars:
        filename_in=f'/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/Formatted/{experiment}/CLM-FATES_{experiment}_{var}.nc'
        filename_out =f'/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/Formatted/{experiment}/CLM-FATES_{experiment}_{var}_wBareGround.nc' #f'test_{var}.nc'
        #filename_out=f'/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/Formatted/{experiment}/CLM-FATES_{experiment}_{var}_with_bareground.nc'
        ds=xr.open_dataset(filename_in)
        var_data_top = ds[var].sum(dim='fates_levpft') * 0
        var_data_top = var_data_top.expand_dims(dim={'fates_levpft':np.arange(1)})
        var_data_expand = xr.concat((var_data_top,ds[var]), dim='fates_levpft')
        var_data_expand = var_data_expand.rename({'fates_levpft': 'PFT'})
        ds_out = ds.copy()
        ds_out = ds_out.drop_vars([var, "fates_levpft"])
        ds_out.update({var:var_data_expand, 'PFT': var_data_expand.coords['PFT']})
        ds_out = ds_out.transpose("time", "PFT", "bnds", "lat", "lon")
        #Add pft-names as global attributes
        for i, pft in enumerate(fates_pftname):
            ds_out.attrs[f'PFT{i}'] = pft
        ds_out.to_netcdf(filename_out)

