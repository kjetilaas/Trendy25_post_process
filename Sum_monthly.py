import xarray as xr
import numpy as np
import matplotlib.pyplot as plt

experiments=['S0' , 'S1', 'S2' , 'S3'] #, 'S3' , 'S1', 'S2', 'S3'
sim_part='pt2' #'Full1701-2024'

if sim_part == 'pt1' or sim_part == 'all' or sim_part == 'Full1701-2024':
    startyear=1701
elif sim_part == 'pt2':
    startyear=1851
elif sim_part == 'pt3':
    startyear=1901

g_to_kg = 1e-3  # Conversion factor from g to kg
kgC_to_PgC = 1e-12  # Conversion factor from kgC to PgC
gC_to_PgC = 1e-15  # Conversion factor from gC to PgC

sec_prm_onth=np.array([31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31])*24*60*60

filename='/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/S0/temp_npp_timesarea_fldsum.nc'

#Read nc-file:
with xr.open_dataset(filename, engine='netcdf4') as data:
    npp=data['FATES_NPP'].values

print(f'NPP shape before mean: {npp.shape}')
#Reshape to 2D (month and year)
npp_reshaped=npp.reshape(-1, 12)
npp_monavg=npp_reshaped.sum(axis=0)
print(f'NPP shape after mean: {npp_reshaped.shape}')
print(f'Shape sec_prm_onth: {sec_prm_onth.shape}')
npp_year=npp_monavg*sec_prm_onth*kgC_to_PgC
print(f'Total NPP from FATES for S0: {npp_year.sum()} PgC')
