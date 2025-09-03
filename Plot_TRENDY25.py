import xarray as xr
import numpy as np
import matplotlib.pyplot as plt

experiments=['S0', 'S1', 'S2', 'S3'] #, 'S3' , 'S1', 'S2', 'S3'
sim_part='Full1701-2024' #'Full1701-2024'

if sim_part == 'pt1' or sim_part == 'all' or sim_part == 'Full1701-2024':
    startyear=1701
elif sim_part == 'pt2':
    startyear=1851
elif sim_part == 'pt3':
    startyear=1901


plot_nbp = True  # Set to True if you want to plot NBP
plot_pools = True  # Set to True if you want to plot pools
plot_nbp_regions = True  # Set to True if you want to plot NBP, pools and focings together
plot_fco2 = False  # If true, plot NBP from FCO2 (for comparison). If false, plots NBP as 10yr running mean

g_to_kg = 1e-3  # Conversion factor from g to kg
kg_to_g = 1e3  # Conversion factor from kg to g
kgC_to_PgC = 1e-12  # Conversion factor from kgC to PgC
gC_to_PgC = 1e-15  # Conversion factor from gC to PgC
sec_per_month=np.array([31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31])*24*60*60

stock_vars = ["TOTSOMC", "FATES_VEGC", "TOT_WOODPRODC", "TOTCOLC", "TOTECOSYSC","TOTLITC", "PROD100C", "PROD10C",
               "FATES_LITTER_AG_CWD_EL","FATES_LITTER_AG_FINE_EL","FATES_LITTER_BG_CWD_EL","FATES_LITTER_BG_FINE_EL"]
flux_vars = ['FATES_NEP','FATES_NPP','HR', 'FATES_SEEDS_IN_EXTERN_EL', 'FATES_GRAZING', 'FATES_FIRE_CLOSS', 'TOT_WOODPRODC_LOSS','FCO2']

if plot_nbp:
    figNBP, axes = plt.subplots(2, 1, figsize=(20, 20), sharex='col')
    for experiment in experiments:
        results_path=f'/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/{experiment}/' 

        results = {}
        varlist = flux_vars

        # Collect arrays for each variable in a list
        for var in varlist:
            filename = f'{results_path}/{var}_{experiment}_{sim_part}_fldsum.nc'
            #print(f"Processing file: {filename}")
            try:
                with xr.open_dataset(filename, engine='netcdf4') as data:
                    # Store as a list of arrays (in case of multiple files in future)
                    if var not in results:
                        results[var] = []
                    results[var].append(data[var].values)
            except Exception as e:
                print(f"Error processing {filename}: {e}")

        # Concatenate arrays for each variable into a 1D array
        for var in varlist:
            results[var] = np.concatenate(results[var]).ravel()
            #Calculate annual sum from monthly data for fluxes (if needed)
            if var in flux_vars:
                results[var] = results[var].reshape(-1,12)
                #results[var] = results[var].sum(axis=0)
                results[var] = results[var] * sec_per_month
                results[var] = results[var].sum(axis=1)
            
                

        results["NBP"] = results["FATES_NEP"] * kg_to_g + results["FATES_SEEDS_IN_EXTERN_EL"] * kg_to_g - results["FATES_GRAZING"] * kg_to_g - results["FATES_FIRE_CLOSS"] * kg_to_g - results["TOT_WOODPRODC_LOSS"]


        axes[0].plot(np.arange(startyear, startyear + len(results["NBP"]) ), results["NBP"] * gC_to_PgC, linewidth=2, label=experiment)
        if plot_fco2:
            axes[1].plot(np.arange(startyear, startyear + len(results["FCO2"]) ), -results["FCO2"] * kgC_to_PgC, linewidth=2, label=f'NBP from FCO2 {experiment}')
        else:
            axes[1].plot(np.arange(startyear+5, startyear + len(results["NBP"]) - 4), np.convolve(results["NBP"] * gC_to_PgC, np.ones(10)/10, mode='valid'), linewidth=2, label=experiment)  

        print(f'Total NBP over timeseries for {experiment}: {results["NBP"].sum() * gC_to_PgC} PgC')
        if experiment == 'S0':
            print(f'NBP offset: {results["NBP"].mean() * gC_to_PgC} PgC')
            print(f'NBP drift: {np.polyfit(np.arange(len(results["NBP"])), results["NBP"] * gC_to_PgC, 1)[0]*100} PgC/yr')
        #print(f'Total FCO2 over timeseries for {experiment}: {-results["FCO2"].sum()*kgC_to_PgC} PgC')
        #print(f'Total FATES_NEP over timeseries for {experiment}: {results["FATES_NEP"].sum()*kgC_to_PgC} PgC')
        #print(f'Total FATES_SEEDS_IN_EXTERN_EL over timeseries for {experiment}: {results["FATES_SEEDS_IN_EXTERN_EL"].sum()*kgC_to_PgC} PgC')
        #print(f'Total FATES_GRAZING over timeseries for {experiment}: {results["FATES_GRAZING"].sum()*kgC_to_PgC} PgC')
        #print(f'Total FATES_FIRE_CLOSS over timeseries for {experiment}: {results["FATES_FIRE_CLOSS"].sum()*kgC_to_PgC} PgC')
        #print(f'Total TOT_WOODPRODC_LOSS over timeseries for {experiment}: {results["TOT_WOODPRODC_LOSS"].sum()*gC_to_PgC} PgC')
        #print(f'Total NPP over timeseries for {experiment}: {results["FATES_NPP"].sum()*kgC_to_PgC} PgC')
        #print(f'Total HR over timeseries for {experiment}: {results["HR"].sum()*gC_to_PgC} PgC')
        #print(f'Total NEP from NPP-HR for {experiment}: {(results["FATES_NPP"].sum()*kgC_to_PgC - results["HR"].sum()*gC_to_PgC)} PgC')
        #print(f'NBP from NPP+SEEDRAIN-HR-GRAZING-FIRE-WOODPRODCLOSS for {experiment}: {(results["FATES_NPP"].sum()*kgC_to_PgC + results["FATES_SEEDS_IN_EXTERN_EL"].sum()*kgC_to_PgC - results["HR"].sum()*gC_to_PgC - results["FATES_GRAZING"].sum()*kgC_to_PgC - results["FATES_FIRE_CLOSS"].sum()*kgC_to_PgC - results["TOT_WOODPRODC_LOSS"].sum()*gC_to_PgC)} PgC')
        #print()
    for axnr in [0, 1]:
        for label in axes[axnr].get_xticklabels():
            label.set_fontsize(20)
        for label in axes[axnr].get_yticklabels():
            label.set_fontsize(20)
    axes[0].set_title('Net Biome Production (NBP)',fontsize=20)    
    axes[0].set_ylabel('NBP (PgC/yr)',fontsize=20)
    axes[0].set_xlabel('Year', fontsize=20)
    axes[0].set_xlim(startyear, startyear + len(results["NBP"]) - 1)
    axes[0].grid(True)
    axes[0].legend(loc='upper left', fontsize=20)
    if plot_fco2:
        axes[1].set_title('Net Biome Production, from FCO2',fontsize=20)
    else:
        legend = axes[1].legend(loc='upper left', fontsize=20)
        axes[1].plot(np.arange(startyear, startyear + len(results["NBP"])), np.zeros(len(results["NBP"]))+0.1, 'k--', linewidth=1)
        axes[1].plot(np.arange(startyear, startyear + len(results["NBP"])), np.zeros(len(results["NBP"]))-0.1, 'k--', linewidth=1)
        axes[1].set_title('Net Biome Production, from 10yr Running Mean',fontsize=20)

    axes[1].set_ylabel('NBP (PgC/yr)',fontsize=20)
    axes[1].set_xlabel('Year', fontsize=20)
    axes[1].set_xlim(startyear, startyear + len(results["FCO2"]) - 1)
    axes[1].grid(True)

    figNBP.savefig(f'NBP_{sim_part}.png')
    print(f'Figure saved as NBP_{sim_part}.png')

if plot_pools:
    figPools, axes = plt.subplots(1, 1, figsize=(20, 20), sharex='col')
    for experiment in experiments:
        results_path=f'/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/{experiment}/' 

        results = {}
        varlist = stock_vars

        # Collect arrays for each variable in a list
        for var in varlist:
            filename = f'{results_path}/{var}_{experiment}_{sim_part}_fldsum.nc'
            #print(f"Processing file: {filename}")
            try:
                with xr.open_dataset(filename, engine='netcdf4') as data:
                    # Store as a list of arrays (in case of multiple files in future)
                    if var not in results:
                        results[var] = []
                    results[var].append(data[var].values)
            except Exception as e:
                print(f"Error processing {filename}: {e}")

        # Concatenate arrays for each variable into a 1D array
        for var in varlist:
            results[var] = np.concatenate(results[var]).ravel()
        
        #What is the relationship between totlitc and FATES_LITTER pools? Which should be used?
        #TOT_WOODPRODC seems to be ~= PROD100C + PROD10C (but not exactly?) Which should be used?
        #I have strange drops in total carbon. This seems to come from harvest. Not sure why.
        #Why is S3 so high compared to S2? Shouldn't harvest decrease the total carbon?
        #Is the correct Total carbon=TOTSOMC+FATES_VEGC+FATES_LITTER*+PRODC*?
        #Is S3 reading in the correct LU forcing?


        results["TOTAL_CARBON"] = results["TOTSOMC"] * g_to_kg + results["FATES_VEGC"] + results["PROD100C"] * g_to_kg + results["PROD10C"] * g_to_kg + results["FATES_LITTER_AG_CWD_EL"] + results["FATES_LITTER_AG_FINE_EL"] + results["FATES_LITTER_BG_CWD_EL"] + results["FATES_LITTER_BG_FINE_EL"]
        results["TOTAL_CARBON2"] = results["TOTSOMC"] * g_to_kg + results["FATES_VEGC"] + results["PROD100C"] * g_to_kg + results["PROD10C"] * g_to_kg + results["TOTLITC"] * g_to_kg + results["FATES_LITTER_AG_CWD_EL"] + results["FATES_LITTER_BG_CWD_EL"] 
        
        results["TOTAL_CARBON"] = results["TOTAL_CARBON"] * kgC_to_PgC  # kgC to PgC
        results["TOTAL_CARBON2"] = results["TOTAL_CARBON2"] * kgC_to_PgC  # kgC to PgC

        axes.plot(np.arange(startyear, startyear + len(results["TOTAL_CARBON"])/12,1/12), results["TOTAL_CARBON"], linewidth=2, label=experiment)
        
        print(f'Total Carbon change over timeseries,  {experiment}: {results["TOTAL_CARBON"][-1] - results["TOTAL_CARBON"][0]} PgC')
        #print(f'Total Carbon change over timeseries,  {experiment}: {results["TOTAL_CARBON2"][-1] - results["TOTAL_CARBON2"][0]} PgC')

        #print(f'Change in TOTSOMC: {(results["TOTSOMC"][-1] - results["TOTSOMC"][0])*gC_to_PgC} PgC')
        #print(f'Change in FATES_VEGC: {(results["FATES_VEGC"][-1] - results["FATES_VEGC"][0])*kgC_to_PgC} PgC')
        #print(f'Change in TOT_WOODPRODC: {(results["TOT_WOODPRODC"][-1] - results["TOT_WOODPRODC"][0])*gC_to_PgC} PgC')
        #print(f'Change in PROD10+100C: {(results["PROD10C"][-1] + results["PROD100C"][-1] - results["PROD10C"][0] - results["PROD100C"][0])*gC_to_PgC} PgC')
        #print(f'Change in PROD10C: {(results["PROD10C"][-1] - results["PROD10C"][0])*gC_to_PgC} PgC')
        #print(f'Change in PROD100C: {(results["PROD100C"][-1] - results["PROD100C"][0])*gC_to_PgC} PgC')
        #print(f'Change in TOTLITC: {(results["TOTLITC"][-1] - results["TOTLITC"][0])*gC_to_PgC} PgC')
        #print(f'Change in FATES_LITTER_AG_CWD_EL: {(results["FATES_LITTER_AG_CWD_EL"][-1] - results["FATES_LITTER_AG_CWD_EL"][0])*kgC_to_PgC} PgC')
        #print(f'Change in FATES_LITTER_AG_FINE_EL: {(results["FATES_LITTER_AG_FINE_EL"][-1] - results["FATES_LITTER_AG_FINE_EL"][0])*kgC_to_PgC} PgC')
        #print(f'Change in FATES_LITTER_BG_CWD_EL: {(results["FATES_LITTER_BG_CWD_EL"][-1] - results["FATES_LITTER_BG_CWD_EL"][0])*kgC_to_PgC} PgC')
        #print(f'Change in FATES_LITTER_BG_FINE_EL: {(results["FATES_LITTER_BG_FINE_EL"][-1] - results["FATES_LITTER_BG_FINE_EL"][0])*kgC_to_PgC} PgC')
        #print()

    for label in axes.get_xticklabels():
        label.set_fontsize(20)
    for label in axes.get_yticklabels():
        label.set_fontsize(20)
    axes.set_xlabel('Year', fontsize=20)
    axes.set_title('Total Carbon', fontsize=20)
    axes.set_ylabel('Total Carbon (PgC)', fontsize=20)
    axes.grid(True)
    axes.legend(loc='upper left', fontsize=20)
    figPools.savefig(f'Total_CARBON_{sim_part}.png')
    print(f'Figure saved as Total_CARBON_{sim_part}.png')

def read_fldsum_nc(file_path,var):
    try:
        with xr.open_dataset(file_path, engine='netcdf4') as data:
            return data[var].values
    except Exception as e:
        print(f"Error reading {file_path}: {e}")
        return None

def calc_annual_flux(monthly_data):
    monthly_data = monthly_data.reshape(-1, 12)
    monthly_data = monthly_data * sec_per_month
    monthly_data = monthly_data.sum(axis=1)
    return monthly_data

def calc_nbp(results):
    nbp = results["FATES_NEP"] * kg_to_g + results["FATES_SEEDS_IN_EXTERN_EL"] * kg_to_g - results["FATES_GRAZING"] * kg_to_g - results["FATES_FIRE_CLOSS"] * kg_to_g - results["TOT_WOODPRODC_LOSS"]
    return nbp

if plot_nbp_regions:
    figNBP_regions, axes = plt.subplots(4, 1, figsize=(10, 20), sharex='col')
    for experiment in experiments:
        results_path=f'/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/{experiment}/'

        results_global = {}
        results_north = {}
        results_tropics = {}
        results_south = {}
        varlist = flux_vars

        # Collect arrays for each variable in a list
        for var in varlist:
            filename = f'{results_path}/{var}_{experiment}_{sim_part}_fldsum.nc'
            data = read_fldsum_nc(filename, var)
            if data is not None:
                if var not in results_global:
                    results_global[var] = []
                results_global[var].append(data)
            filename_north = f'{results_path}/{var}_{experiment}_{sim_part}_fldsum_north.nc'
            data_north = read_fldsum_nc(filename_north, var)
            if data_north is not None:
                if var not in results_north:
                    results_north[var] = []
                results_north[var].append(data_north)
            filename_tropics = f'{results_path}/{var}_{experiment}_{sim_part}_fldsum_tropics.nc'
            data_tropics = read_fldsum_nc(filename_tropics, var)
            if data_tropics is not None:
                if var not in results_tropics:
                    results_tropics[var] = []
                results_tropics[var].append(data_tropics)
            filename_south = f'{results_path}/{var}_{experiment}_{sim_part}_fldsum_south.nc'
            data_south = read_fldsum_nc(filename_south, var)
            if data_south is not None:
                if var not in results_south:
                    results_south[var] = []
                results_south[var].append(data_south)


        # Concatenate arrays for each variable into a 1D array
        for var in varlist:
            results_global[var] = np.concatenate(results_global[var]).ravel()
            results_north[var] = np.concatenate(results_north[var]).ravel()
            results_tropics[var] = np.concatenate(results_tropics[var]).ravel()
            results_south[var] = np.concatenate(results_south[var]).ravel()
            #Calculate annual sum from monthly data for fluxes (if needed)
            if var in flux_vars:
                results_global[var] = calc_annual_flux(results_global[var])
                results_north[var] = calc_annual_flux(results_north[var])
                results_tropics[var] = calc_annual_flux(results_tropics[var])
                results_south[var] = calc_annual_flux(results_south[var])


        results_global["NBP"] = calc_nbp(results_global)
        results_north["NBP"] = calc_nbp(results_north)
        results_tropics["NBP"] = calc_nbp(results_tropics)
        results_south["NBP"] = calc_nbp(results_south)

        #axes[0].plot(np.arange(startyear+5, startyear + len(results_global["NBP"]) - 4), np.convolve(results_global["NBP"] * gC_to_PgC, np.ones(10)/10, mode='valid'), linewidth=2, label=experiment)
        #axes[1].plot(np.arange(startyear+5, startyear + len(results_north["NBP"]) - 4), np.convolve(results_north["NBP"] * gC_to_PgC, np.ones(10)/10, mode='valid'), linewidth=2, label=experiment)
        #axes[2].plot(np.arange(startyear+5, startyear + len(results_tropics["NBP"]) - 4), np.convolve(results_tropics["NBP"] * gC_to_PgC, np.ones(10)/10, mode='valid'), linewidth=2, label=experiment)
        #axes[3].plot(np.arange(startyear+5, startyear + len(results_south["NBP"]) - 4), np.convolve(results_south["NBP"] * gC_to_PgC, np.ones(10)/10, mode='valid'), linewidth=2, label=experiment)
        if experiment == 'S3':
            axes[0].plot(np.arange(startyear+259, startyear + len(results_global["NBP"]) ), results_global["NBP"][259:] * gC_to_PgC, linewidth=2, label=experiment)   
            axes[1].plot(np.arange(startyear+259, startyear + len(results_north["NBP"]) ), results_north["NBP"][259:] * gC_to_PgC, linewidth=2, label=experiment)
            axes[2].plot(np.arange(startyear+259, startyear + len(results_tropics["NBP"]) ), results_tropics["NBP"][259:] * gC_to_PgC, linewidth=2, label=experiment)
            axes[3].plot(np.arange(startyear+259, startyear + len(results_south["NBP"]) ), results_south["NBP"][259:] * gC_to_PgC, linewidth=2, label=experiment)

        #Print to ascii file, CLM-FATES_zonalNBP_<experiment>.txt
        with open(f'CLM-FATES_zonalNBP_{experiment}.txt', 'w') as f:
            #including ','
            f.write('Year, Global, North, Tropics, South\n')
            for i in range(len(results_global["NBP"])): #with 5 decimals
                f.write(f'{startyear + i}, {results_global["NBP"][i] * gC_to_PgC:.5f}, {results_north["NBP"][i] * gC_to_PgC:.5f}, {results_tropics["NBP"][i] * gC_to_PgC:.5f}, {results_south["NBP"][i] * gC_to_PgC:.5f}\n')

    for axnr in [0, 1, 2, 3]:
        for label in axes[axnr].get_xticklabels():
            label.set_fontsize(15)
        for label in axes[axnr].get_yticklabels():
            label.set_fontsize(15)
    #Super title for subplot
    figNBP_regions.suptitle('Net Biome Production (NBP)', fontsize=24)
    axes[0].set_title('Global',fontsize=20)
    axes[0].set_ylabel('NBP (PgC/yr)',fontsize=20)
    #axes[0].set_xlabel('Year', fontsize=20)
    axes[0].set_xlim(startyear+259, startyear + len(results_global["NBP"]) - 1)
    axes[0].set_ylim(-2,6)
    axes[0].grid(True)
    axes[0].legend(loc='upper left', fontsize=20)
    axes[1].set_title('North',fontsize=20)    
    axes[1].set_ylabel('NBP (PgC/yr)',fontsize=20)
    #axes[1].set_xlabel('Year', fontsize=20)
    axes[1].set_xlim(startyear+259, startyear + len(results_north["NBP"]) - 1)
    axes[1].set_ylim(-0.5,4)
    axes[1].grid(True)
    axes[2].set_title('Tropics',fontsize=20)
    axes[2].set_ylabel('NBP (PgC/yr)',fontsize=20)
    #axes[2].set_xlabel('Year', fontsize=20)
    axes[2].set_xlim(startyear+259, startyear + len(results_tropics["NBP"]) - 1)
    axes[2].set_ylim(-3,2.5)
    axes[2].grid(True)
    axes[3].set_title('South',fontsize=20)
    axes[3].set_ylabel('NBP (PgC/yr)',fontsize=20)
    axes[3].set_xlabel('Year', fontsize=20)
    axes[3].set_xlim(startyear+259, startyear + len(results_south["NBP"]) - 1)
    axes[3].set_ylim(-0.5,2.5)
    axes[3].grid(True)

    figNBP_regions.savefig(f'NBP_zonal_{sim_part}.png')
    print(f'Figure saved as NBP_zonal_{sim_part}.png')

