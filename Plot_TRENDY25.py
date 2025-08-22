import xarray as xr
import numpy as np
import matplotlib.pyplot as plt

experiments=['S0', 'S1', 'S2', 'S3'] #, 'S3'
sim_part='all'

if sim_part == 'pt1' or sim_part == 'all':
    startyear=1701
elif sim_part == 'pt2':
    startyear=1851
elif sim_part == 'pt3':
    startyear=1901


plot_nbp = True  # Set to True if you want to plot NBP
plot_pools = True  # Set to True if you want to plot pools
plot_combined = False  # Set to True if you want to plot NBP, pools and focings together

g_to_kg = 1e-3  # Conversion factor from g to kg
kgC_to_PgC = 1e-12  # Conversion factor from kgC to PgC
gC_to_PgC = 1e-15  # Conversion factor from gC to PgC

stock_vars = ["TOTSOMC", "FATES_VEGC", "TOT_WOODPRODC", "TOTCOLC", "TOTECOSYSC","TOTLITC", "PROD100C", "PROD10C",
               "FATES_LITTER_AG_CWD_EL","FATES_LITTER_AG_FINE_EL","FATES_LITTER_BG_CWD_EL","FATES_LITTER_BG_FINE_EL"]
flux_vars = ['FATES_NEP', 'FATES_SEEDS_IN_EXTERN_EL', 'FATES_GRAZING', 'FATES_FIRE_CLOSS', 'TOT_WOODPRODC_LOSS']

if plot_nbp:
    figNBP, axes = plt.subplots(1, 1, figsize=(20, 20), sharex='col')
    for experiment in experiments:
        results_path=f'/nird/datalake/NS9560K/kjetisaa/TRENDY25/Post_processed/{experiment}/' 

        results = {}
        varlist = flux_vars

        # Collect arrays for each variable in a list
        for var in varlist:
            filename = f'{results_path}/{var}_{experiment}_{sim_part}_yearavg_fldsum.nc'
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
        results["NBP"] = results["FATES_NEP"] + results["FATES_SEEDS_IN_EXTERN_EL"] - results["FATES_GRAZING"] - results["FATES_FIRE_CLOSS"] - results["TOT_WOODPRODC_LOSS"] * g_to_kg

        results["NBP"] = results["NBP"] * kgC_to_PgC  # kgC/yr to PgC/yr

        #plot NBP
        #axes.plot(np.arange(startyear+10, startyear + len(results["NBP"]) - 9), np.convolve(results["NBP"], np.ones(20)/20, mode='valid'), linewidth=2, label=experiment)
        axes.plot(np.arange(startyear+2, startyear + len(results["NBP"]) - 2), np.convolve(results["NBP"], np.ones(5)/5, mode='valid'), linewidth=2, label=experiment)

        #axes.plot(np.arange(startyear, startyear + len(results["NBP"]) ), results["NBP"], linewidth=2, label=experiment)
        print(f'Total NBP over timeseries for {experiment}: {results["NBP"].sum()} PgC')
        print(f'Total FATES_NEP over timeseries for {experiment}: {results["FATES_NEP"].sum()*kgC_to_PgC} PgC')
        print(f'Total FATES_SEEDS_IN_EXTERN_EL over timeseries for {experiment}: {results["FATES_SEEDS_IN_EXTERN_EL"].sum()*kgC_to_PgC} PgC')
        print(f'Total FATES_GRAZING over timeseries for {experiment}: {results["FATES_GRAZING"].sum()*kgC_to_PgC} PgC')
        print(f'Total FATES_FIRE_CLOSS over timeseries for {experiment}: {results["FATES_FIRE_CLOSS"].sum()*kgC_to_PgC} PgC')
        print(f'Total TOT_WOODPRODC_LOSS over timeseries for {experiment}: {results["TOT_WOODPRODC_LOSS"].sum()*gC_to_PgC} PgC')
        print()
    for label in axes.get_xticklabels():
        label.set_fontsize(20)
    for label in axes.get_yticklabels():
        label.set_fontsize(20)
    axes.set_title('Net Biome Production (NBP)',fontsize=20)
    axes.set_ylabel('NBP (PgC/yr)',fontsize=20)
    axes.set_xlabel('Year', fontsize=20)
    axes.set_xlim(startyear, startyear + len(results["NBP"]) - 1)
    axes.grid(True)
    axes.legend(loc='upper left', fontsize=20)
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
            filename = f'{results_path}/{var}_{experiment}_{sim_part}_yearavg_fldsum.nc'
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
        results["TOTAL_CARBON2"] = results["TOTSOMC"] * g_to_kg + results["FATES_VEGC"] + results["TOT_WOODPRODC"] * g_to_kg + results["FATES_LITTER_AG_CWD_EL"] + results["FATES_LITTER_AG_FINE_EL"] + results["FATES_LITTER_BG_CWD_EL"] + results["FATES_LITTER_BG_FINE_EL"]
        #results["TOTAL_CARBON2"] = results["TOTSOMC"] * g_to_kg + results["FATES_VEGC"] + results["PROD100C"] * g_to_kg + results["PROD10C"] * g_to_kg + results["TOTLITC"] * g_to_kg + results["FATES_LITTER_AG_CWD_EL"] + results["FATES_LITTER_BG_CWD_EL"]
        #results["TOTAL_CARBON2"] = results["TOTSOMC"] * g_to_kg + results["FATES_VEGC"] + results["TOT_WOODPRODC"] * g_to_kg + results["TOTLITC"] * g_to_kg + results["FATES_LITTER_AG_CWD_EL"] + results["FATES_LITTER_BG_CWD_EL"]
        results["TOTAL_CARBON3"] = results["TOTECOSYSC"] * g_to_kg
        
        results["TOTAL_CARBON"] = results["TOTAL_CARBON"] * kgC_to_PgC  # kgC to PgC
        results["TOTAL_CARBON2"] = results["TOTAL_CARBON2"] * kgC_to_PgC  # kgC to PgC
        results["TOTAL_CARBON3"] = results["TOTAL_CARBON3"] * kgC_to_PgC  # kgC to PgC

        axes.plot(np.arange(startyear, startyear + len(results["TOTAL_CARBON"])), results["TOTAL_CARBON"], linewidth=2, label=experiment)
        #axes.plot(np.arange(startyear, startyear + len(results["TOTAL_CARBON2"])), results["TOTAL_CARBON2"], linewidth=2, label=experiment)
        #axes.plot(np.arange(startyear, startyear + len(results["TOTAL_CARBON3"])), results["TOTAL_CARBON3"], linewidth=2, label=experiment)
        print(f'Statistics for {experiment}:')
        print(f'Total Carbon change over timeseries: {results["TOTAL_CARBON"][-1] - results["TOTAL_CARBON"][0]} PgC')
        print(f'Total Carbon change over timeseries: {results["TOTAL_CARBON2"][-1] - results["TOTAL_CARBON2"][0]} PgC')
        print(f'Total Carbon change over timeseries: {results["TOTAL_CARBON3"][-1] - results["TOTAL_CARBON3"][0]} PgC')
        print(f'Change in TOTSOMC: {(results["TOTSOMC"][-1] - results["TOTSOMC"][0])*gC_to_PgC} PgC')
        print(f'Change in FATES_VEGC: {(results["FATES_VEGC"][-1] - results["FATES_VEGC"][0])*kgC_to_PgC} PgC')
        print(f'Change in TOT_WOODPRODC: {(results["TOT_WOODPRODC"][-1] - results["TOT_WOODPRODC"][0])*gC_to_PgC} PgC')
        print(f'Change in PROD10C: {(results["PROD10C"][-1] - results["PROD10C"][0])*gC_to_PgC} PgC')
        print(f'Change in PROD100C: {(results["PROD100C"][-1] - results["PROD100C"][0])*gC_to_PgC} PgC')
        print(f'Change in TOTLITC: {(results["TOTLITC"][-1] - results["TOTLITC"][0])*gC_to_PgC} PgC')
        print(f'Change in FATES_LITTER_AG_CWD_EL: {(results["FATES_LITTER_AG_CWD_EL"][-1] - results["FATES_LITTER_AG_CWD_EL"][0])*kgC_to_PgC} PgC')
        print(f'Change in FATES_LITTER_AG_FINE_EL: {(results["FATES_LITTER_AG_FINE_EL"][-1] - results["FATES_LITTER_AG_FINE_EL"][0])*kgC_to_PgC} PgC')
        print(f'Change in FATES_LITTER_BG_CWD_EL: {(results["FATES_LITTER_BG_CWD_EL"][-1] - results["FATES_LITTER_BG_CWD_EL"][0])*kgC_to_PgC} PgC')
        print(f'Change in FATES_LITTER_BG_FINE_EL: {(results["FATES_LITTER_BG_FINE_EL"][-1] - results["FATES_LITTER_BG_FINE_EL"][0])*kgC_to_PgC} PgC')
        print()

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

if plot_combined:

    #Read CO2 from forcing file
    co2_forcing_file = "/nird/datalake/NS9188K/FATES_TRENDY/inputs/CO2field/global_co2_ann_1700_2024.txt"
    co2_forcing_data = np.loadtxt(co2_forcing_file, skiprows=1)
    figCombined, axes = plt.subplots(3, 1, figsize=(20, 20), sharex='col')
    axes[0].plot(co2_forcing_data[:,0], co2_forcing_data[:,1], linewidth=2, label='CO2 Concentration')
    axes[0].set_ylabel('CO2 Concentration (ppm)', fontsize=20)
    axes[0].legend(loc='upper left', fontsize=20)
    axes[0].grid(True)

    figCombined.savefig(f'Combined_{sim_part}.png')
    print(f'Figure saved as Combined_{sim_part}.png')