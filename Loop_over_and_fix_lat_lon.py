import sys, glob

import xarray as xr
import numpy as np
import os

#Take experiment as argument
experiment = sys.argv[1]

print(f"Processing experiment in Loop_over_and_fix_lat_lon: {experiment}")

experiments=[experiment]  # 'S0', 'S1', 'S2', 'S3' #This is legacy, only one experiment at a time now which is read from command line argument

#Make Final folders if they don't exist
for experiment in experiments:
    final_folder = f"/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/Formatted/{experiment}/Final/"
    os.makedirs(final_folder, exist_ok=True)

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

#Move updated files to replace old ones
for experiment in experiments:
    for pp_file in glob.glob(f"/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/Formatted/{experiment}/Final/CLM-FATES_{experiment}_*.nc"):
        pp_file_out = pp_file.replace(f"Formatted/{experiment}/Final/", f"Formatted/{experiment}/")
        os.replace(pp_file, pp_file_out)
        print(f"Moved {pp_file} to {pp_file_out}")
    #Remove Final folder
    final_folder = f"/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/Formatted/{experiment}/Final/"
    os.rmdir(final_folder)
    print(f"Removed temporary folder {final_folder}")