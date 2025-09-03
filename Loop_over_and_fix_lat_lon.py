import sys, glob

import xarray as xr
import numpy as np


experiments=['S3'] #'S0', 'S1', 'S2', 

for experiment in experiments:
    for pp_file in glob.glob(f"/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/Formatted/{experiment}/CLM-FATES_{experiment}_*.nc"):

        pp_file_out = pp_file.replace(f"Formatted/{experiment}/", f"Formatted/{experiment}/Final/")
        print(pp_file)
        ds = xr.open_dataset(pp_file)
        change_something = False
        if "lat" in ds.keys():
            ds = ds.rename({"lat":"latitude"})
            change_something = True
        if "lon" in ds.keys():
            ds = ds.rename({"lon": "longitude"})
            change_something = True
        if ds["longitude"].max().values > 180.:
            ds["longitude"] = ds["longitude"].copy(data=np.mod(ds["longitude"].values + 180, 360) - 180)
            change_something = True
        if change_something:
            print(f"Things needed chaning in {pp_file}. Writing out updated version.")
            # Use this for testing
            #ds.to_netcdf("test.nc")
            # Use this for real run
            ds.to_netcdf(pp_file_out)