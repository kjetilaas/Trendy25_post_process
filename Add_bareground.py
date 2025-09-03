import xarray as xr
import numpy as np

filename = "/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/Formatted/S0/CLM-FATES_S0_cVegpft.nc"
ds = xr.open_dataset(filename)

# Get cVegpft and its shape
cVegpft = ds['cVegpft']
shape = list(cVegpft.shape)
shape[1] += 1  # Add one to fates_levpft dimension

# Create a new array with zeros for the extra PFT
new_data = np.zeros(shape, dtype=cVegpft.dtype)
new_data[:, :-1, :, :] = cVegpft.values  # Copy old data

# Update fates_levpft coordinate to match new length
if 'fates_levpft' in ds:
    old_pft = ds['fates_levpft'].values
    # Add a new value at the end (e.g., last+1)
    new_pft = np.append(old_pft, old_pft[-1] + 1)
else:
    # If not present, just use a range
    new_pft = np.arange(cVegpft.shape[1] + 1)

new_cVegpft = xr.DataArray(
    new_data,
    dims=cVegpft.dims,
    coords={**{k: v for k, v in cVegpft.coords.items() if k != 'fates_levpft'}, 'fates_levpft': new_pft},
    attrs=cVegpft.attrs
)

ds['cVegpft'] = new_cVegpft

# Save to a new file to avoid permission issues
ds.to_netcdf('/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/Formatted/S0/CLM-FATES_S0_cVegpft_with_extra_pft.nc')