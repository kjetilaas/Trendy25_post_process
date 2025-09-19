#!/usr/bin/env python3
import numpy as np
import xarray as xr
import os
import sys

#Take experiment as argument
experiment = sys.argv[1]

print(f"Processing experiment in Process_burntArea: {experiment}")
#experiment = "S3"  # Change this as needed

days_per_month = np.array([31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31])
seconds_per_day = 24 * 60 * 60  # 86400 seconds
seconds_per_month = days_per_month * seconds_per_day  # seconds per month for a 365-day year

filename=f"/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/{experiment}/CLM-FATES_{experiment}_burntArea.nc"
out_name=f"/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/Formatted/{experiment}/CLM-FATES_{experiment}_burntArea.nc"
# Load the dataset with read and write permissions
ds = xr.open_dataset(filename, mode='r+')
print(f"Loaded dataset with dimensions: {dict(ds.dims)}")

# Get the FATES_BURNFRAC variable
burnt_fraction = ds['burntArea']
print(f"Variable shape: {burnt_fraction.shape}")
print(f"Variable units: {burnt_fraction.attrs.get('units', 'unknown')}")

# Get time dimension info
n_timesteps = burnt_fraction.sizes['time']
print(f"Number of time steps: {n_timesteps}")

print(f"Seconds per month: {seconds_per_month}")

# Create the time factors array to match the data
# Tile the 12-month pattern to match the time dimension
n_full_years = n_timesteps // 12
n_extra_months = n_timesteps % 12

time_factors = np.tile(seconds_per_month, n_full_years)
if n_extra_months > 0:
    time_factors = np.concatenate([time_factors, seconds_per_month[:n_extra_months]])

print(f"Time factors shape: {time_factors.shape}")

# Convert to xarray DataArray with proper dimensions
time_factors_da = xr.DataArray(
    time_factors,
    dims=['time'],
    coords={'time': burnt_fraction.coords['time']},
    name='seconds_per_month'
)

# Multiply burnt fraction by seconds per month
print("Performing multiplication...")
result = burnt_fraction * time_factors_da

# Update attributes
result.attrs = burnt_fraction.attrs.copy()
result.attrs['units'] = 'fraction'  # Now it's total fraction, not per second
result.attrs['long_name'] = 'burned area fraction per month'
result.attrs['processing'] = 'Multiplied by seconds per month to convert from s-1 to monthly totals'

# Create a new dataset with only the necessary variables to avoid time_bnds issues
output_ds = xr.Dataset()

# Copy coordinates (but handle time bounds carefully)
for coord_name, coord_var in ds.coords.items():
    if coord_name != 'time_bnds':  # Skip problematic time bounds
        output_ds.coords[coord_name] = coord_var

# Add the processed data
output_ds['burntArea'] = result

# Copy global attributes
output_ds.attrs = ds.attrs.copy()
output_ds.attrs['processing_info'] = 'burntArea converted from s-1 to monthly fraction'
output_ds.attrs['processed_by'] = 'Process_burntArea.py'

# Close the original dataset first
ds.close()

# Save the modified dataset to output file
output_ds.to_netcdf(out_name)
print(f"Saved modified dataset to {out_name}")

# Remove old file if needed
if os.path.exists(filename):
    os.remove(filename)
    print(f"Removed old file: {filename}")

print("Processing completed successfully!")
    
