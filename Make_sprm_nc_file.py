import xarray as xr
import numpy as np

sec_per_month=np.array([31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31])*24*60*60

#Make nc file with only a 1D array xarray
ds = xr.Dataset(
    {
        "sec_per_month": (["time"], sec_per_month)
    },
    coords={
        "time": xr.date_range("2000-01-01", periods=12, freq="M")
    }
)
ds.to_netcdf("sec_per_month.nc")