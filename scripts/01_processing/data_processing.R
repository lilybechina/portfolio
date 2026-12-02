# World Sea Ice Extent - Data Wrangling (data processing)
################################################################################
# Lily Bechina
# lfb107@miami.edu
# 10/6/26
#
# Putting the sea ice data from the northern hemisphere and the southern 
# hemisphere together, cleaning & tidying the data
################################################################################  

# SET UP #######################################################################

## Load packages ---------------------------------------------------------------
library(tidyverse)
library(janitor)

## Load data -------------------------------------------------------------------

# Skip metadata, use relative paths
sea_ice_sept_northern_raw <- read_csv(file = "data/raw/sea_ice_sept_northern_raw.csv",
                          skip = 4)

sea_ice_feb_southern_raw <- read_csv(file = "data/raw/sea_ice_feb_southern_raw.csv",
                          skip = 4)

# PROCESSING ###################################################################

# Add columns to delineate northern vs. southern hemisphere
sea_ice_sept_northern <- sea_ice_sept_northern_raw |> 
  mutate(hemisphere = "northern") |>
  rename(year = Date) |>
  rename(extent = Value) |> 
  clean_names() 

sea_ice_feb_southern <- sea_ice_feb_southern_raw |>
  mutate(hemisphere = "southern") |> 
  filter(Date != 2026) |>    # remove 2026 row because northern does not have it
  rename(year = Date) |>
  rename(extent = Value) |> 
  clean_names() 

# Put northern and southern hemisphere data into one table called sea_ice_by_hem
sea_ice_by_hem <- bind_rows(sea_ice_sept_northern, sea_ice_feb_southern) |> 
                  relocate(year, hemisphere) 

# Make a new table with a column showing total global sea ice in each year
sea_ice_total_world <- sea_ice_by_hem |> 
  group_by(year) |> 
  summarise(extent = sum(extent))

# ANALYSIS #####################################################################

# Find which year has the max and min extent in each hemisphere
north_max <- sea_ice_sept_northern$year[sea_ice_sept_northern$extent == max(sea_ice_sept_northern$extent)]
north_min <- sea_ice_sept_northern$year[sea_ice_sept_northern$extent == min(sea_ice_sept_northern$extent)]

south_max <- sea_ice_feb_southern$year[sea_ice_feb_southern$extent == max(sea_ice_feb_southern$extent)]
south_min <- sea_ice_feb_southern$year[sea_ice_feb_southern$extent == min(sea_ice_feb_southern$extent)]

# EXPORT #######################################################################

## Using relative paths
write_rds(x = sea_ice_by_hem, file = "data/processed/sea_ice_by_hem.rds")
write_rds(x = sea_ice_total_world, file = "data/processed/sea_ice_total_world.rds")