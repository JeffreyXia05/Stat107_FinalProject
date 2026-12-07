### load_dataset()
### Input:  none (reads the raw CSV in Data/Original/).
### Output: data frame with one row per planet and the 8 columns we use.
load_dataset<- function()
{
exoplanets <- read.csv("../Data/Original/PSCompPars_2026.11.03_10.19.30.csv", skip = 88) ### must skip 88 lines to get to data


### Strip data leaving the Columns that will help with data. Compared to Earth, (etc, radii = 1.5 is Earth radius x 1.5)
usablePlanets <- exoplanets[, 
                            c(
                              "pl_name", # "Planet Name"
                              "hostname", # "Host Name"
                              "pl_insol", # "Insolation/Energy Recieved" 
                              "pl_orbsmax", # "Orbital Distance", 
                              "pl_rade" , #  "Radius in Earth radii"	
                              "pl_bmasse", # "Mass of the planet"
                              "pl_eqt", # "Equilibrium Temperature "
                              "st_teff" # "Host Star Temp"
                            )
]
return(usablePlanets)
}
