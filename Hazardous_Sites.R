##########################################
## created: 8/28/2026  
## last modified: 12/14/2026
## author: tyler mcdaniel
## purpose: create Hazardous Sites data
##########################################

library(ncdf4)
library(sf)
library(tidycensus)
library(magrittr)
library(readr)
library(dplyr)
library(purrr)
library(readxl)
library(dataRetrieval)
library(jsonlite)
library(arcgislayers)
library(haven)
library(tidygeocoder)
library(janitor)
library(stringr)

# set working directory
setwd("/Users/tylermcdaniel/Library/CloudStorage/GoogleDrive-tylermc@stanford.edu/My Drive/ARPA-H/data/hazardous_sites")

# set radii (all in meters, may want to modify depending on usage)

brownfield_radius = 400

superfund_radius = 400

tri_radius = 400

################################################################################
## brownfields

# brownfields
brownfields1 <- read_csv("raw_data/CIMC Basic Search Result.csv")

brownfields2 <- read_csv("raw_data/CIMC_Brownfields_Download.csv")

# Using sub() to remove everything before the ID
brownfields1 %<>%
  mutate(Brownfield_ID = sub(".*P31_ID:", "", `Brownfields Link CSV`),
         Registry_ID = sub(".*p_registry_id=", "", `FRS Link CSV`))

# now set IDs for geos
brownfields2 %<>%
  mutate(Brownfield_ID = as.character(`Property ID`))

# Remove duplicates in site file based on Brownfield ID
brownfields1 %<>%
  distinct(Brownfield_ID, .keep_all = TRUE)

# Remove duplicates in geo file based on Brownfield ID
brownfields2 %<>%
  distinct(Brownfield_ID, .keep_all = TRUE)

# Join site and geo files
brownfields <- left_join(brownfields1, brownfields2, by = c("Brownfield_ID"))
#write_csv(brownfields, "Test_data_files/EPA/brownfields.csv")


# create clean version
brownfields_clean <- brownfields %>%
  clean_names()

# fix character issue
brownfields_clean[] <- lapply(brownfields_clean, function(x) {
  if (is.character(x)) iconv(x, from = "UTF-8", to = "UTF-8", sub = "") else x
})


# for brownfield sites missing lat/long, impute values
brownfields_clean %<>%
  mutate(address_full = paste(location_address, city_name, state_code, postal_code)) 

# add addresses without lat/long
brownfields_lat_long_imp <- brownfields_clean %>%
  filter(is.na(latitude) | is.na(longitude)) %>%
  select(epa_id, brownfields_link_csv, address_full) %>%
  geocode(address = address_full, method = "osm", lat = latitude_imp, long = longitude_imp)

# currently 15 missing

# merge back with brownfields
brownfields_clean %<>%
  left_join(brownfields_lat_long_imp) %>%
  mutate(latitude = recode_values(latitude, 
                               NA ~ latitude_imp, 
                               default = latitude),
         longitude = recode_values(longitude,
                                NA ~ longitude_imp,
                                default = longitude))


# drop 15 obs with no lat/long
brownfields_clean %<>%
  filter(!is.na(latitude) & !is.na(longitude))


# select vars of interest
brownfields_clean %<>%
  select(brownfield_id, size_in_acres, contaminants_rec, contaminants_found_below_actionable_level,
         contaminants_found_below_actionable_level, contaminants_cleanedup, longitude, latitude)

# save
write_csv(brownfields_clean, "clean_data/brownfields_clean.csv")
# brownfields_clean <- read_csv("clean_data/brownfields_clean.csv")

# make spatial 
brownfields_clean %<>%
  st_as_sf(coords = c("longitude", "latitude"),
           crs = "WGS84")

# add radius 
brownfields_clean %<>%
  st_buffer(dist = brownfield_radius)

# save as .geojson file
st_write(brownfields_clean, "clean_data/brownfields_clean.geojson")

################################################################################
## superfund sites

# gather superfund data
superfund <- read_csv("raw_data/cqry9102026224549.csv", skip = 9)

# create clean version
superfund_clean <- superfund %>%
  clean_names()

# remove missing site ids
superfund_clean %<>%
  filter(!is.na(epa_id))

# gather lat/long from sems data
sems_files <- list.files("raw_data",
                    pattern    = paste0("^", "sems", ".*\\.csv$"),
                    full.names = TRUE)

# check that file names are correct
sems_files

# add lat/long for sites in the SEMS data
sems <- pmap_dfr(list(as.list(sems_files)),
                 read_csv)

# select vars of interest
sems %<>%
  clean_names() %>%
  select(sems_epa_id, latitude_longitude)

# separate lat/long columns
sems %<>%
  separate_wider_delim(cols = latitude_longitude, 
  delim = "/", 
  names = c("latitude", "longitude"))

# join superfund data with sems lat/long values
superfund_clean %<>%
  left_join(sems, 
            by = c("epa_id" = "sems_epa_id"))


# flag lat/long values less than 4 decimals (not very precise)
superfund_clean %<>%
  mutate(imprecise_flag = case_when(nchar(latitude) < 7 ~ 1, 
                                    .default = 0))


# for superfund sites missing lat/long, impute values
superfund_clean %<>%
  mutate(address_full = paste(street_address, city, state, zip_code)) 

# define chunks for imputation
superfund_clean %<>%
  mutate(chunk = ceiling(row_number() / 1000))

# function to get imputed address data for each chunk
get_chunk_imputations <- function(ch){

  # limit to chunk
  superfund_data <- superfund_clean %>%
    filter(chunk == ch)
  
  # gather lat long 
lat_long <- superfund_data %>%
        select(epa_id, address_full) %>%
        geocode(address = address_full,
                method = "census", 
                lat = latitude_imp, long = longitude_imp)

# if no non-NA values, try again
while(sum(is.na(lat_long$latitude_imp)) == 0){
  lat_long <- superfund_data %>%
    select(epa_id, address_full) %>%
    geocode(address = address_full,
            method = "census", 
            lat = latitude_imp, long = longitude_imp)
} 

# finally return output
  return(lat_long)
  }

# gather imputed lat/long
superfund_lat_long_imp <- pmap_dfr(list(as.list(1:56)),
                                   get_chunk_imputations)

# check that lat/long are gathered for all chunks
table(is.na(superfund_lat_long_imp$latitude_imp), superfund_clean$chunk)

# add to superfund_clean
superfund_clean %<>%
  left_join(superfund_lat_long_imp)

# merge back with superfund
superfund_clean %<>%
  left_join(superfund_lat_long_imp) %>%
  mutate(latitude = case_when(is.na(latitude) | imprecise_flag == 1 ~ latitude_imp, 
                              .default = as.numeric(latitude)),
         longitude = case_when(is.na(longitude) | imprecise_flag == 1 ~ longitude_imp,
                               .default = as.numeric(longitude)))

# check how many are still missing
table(is.na(superfund_clean$latitude))

# nearly all active sites and npl sites are gathered
table(is.na(superfund_clean$latitude), superfund_clean$site_status)

table(is.na(superfund_clean$latitude), superfund_clean$npl_status)

# filter out missing coordinates
superfund_clean %<>%
  filter(!is.na(latitude) & !is.na(longitude))

# select variables of interest
superfund_clean %<>%
  select(epa_id, npl_status, non_npl_status, 
        non_npl_status_category, non_npl_status_subcategory, non_npl_status_date,
        hrs_score, site_status, site_type, site_type_subcategory,
         longitude, latitude)

# save
write_csv(superfund_clean, "clean_data/superfund_clean.csv")
# superfund_clean <- read_csv("clean_data/superfund_clean.csv")

# make spatial
superfund_clean %<>%
  st_as_sf(coords = c("longitude", "latitude"),
           crs = "WGS84")

# add radius 
superfund_clean %<>%
  st_buffer(dist = superfund_radius)

# save as .geojson file
st_write(superfund_clean, "clean_data/superfund_clean.geojson")

################################################################################
## tris

# function to clean tri data
clean_tri <- function(year){
  
  tri_data <- read_csv(paste0("raw_data/", year, "_us.csv"))
  
  # clean up names
  tri_clean <- tri_data %>%
    rename_with(~ str_sub(., 3)) %>%
    clean_names()
  
  # select vars of interest
  tri_clean %<>%
    select(year, trifd, frs_id, primary_naics, 
           industry_sector_code, industry_sector,
           chemical, tri_chemical_compound_id,
           metal_category, carcinogen, pbt, 
           pfas, form_type, unit_of_measure,
           on_site_release_total, 
           longitude, latitude)
  
  # make spatial
  tri_clean %<>%
    st_as_sf(coords = c("longitude", "latitude"),
             crs = "WGS84")
  
  # add buffer
  tri_clean %<>%
    st_buffer(dist = tri_radius) %>%
    as.data.frame()
  
  return(tri_clean)
  
}

# since working with small areas (400m radii), turning s2 off will save memory
sf_use_s2(TRUE)  


# TRI sites
tri_clean <- pmap_dfr(list(as.list(seq(2000, 2024, 1))), 
                      clean_tri)

# create fields only dataset
tri_clean_fields <- tri_clean %>%
  select(-geometry)

# save
write_csv(tri_clean_fields, "clean_data/tri_clean_fields.csv")
# tri_clean <- read_csv("clean_data/tri_clean.csv")

# make spatial
tri_clean_geom <- tri_clean %>%
  select(year, trifd, geometry) %>%
  distinct() %>%
  st_as_sf()

# limit to unique points
tri_clean_geom <- tri_clean %>%
  select(year, trifd, geometry) %>%
  st_as_sf() #%>% 
#  distinct()

# save as .geojson file
st_write(tri_clean_geom, "clean_data/tri_clean_geom.geojson")

# can join tri_clean_fields and tri_clean_geom with a simple join based on year and trifd
## e.g. 
tri_clean <- tri_clean_fields %>%
  left_join(tri_clean_geom)

################################################################################
## nei (note: incomplete for now)


### 2023


## point level 

# download files (had to download by region because total was too large)

nei2023_12 <- read_xlsx("Test_data_files/EPA/NEI/58102b9a-b39b-4295-983a-9037122abbfb.xlsx")

nei2023_34 <- read_xlsx("Test_data_files/EPA/NEI/0179b776-1472-489b-8630-bdb64207330d.xlsx")

nei2023_56 <- read_xlsx("Test_data_files/EPA/NEI/a74904d6-0ed7-483a-a536-5425b891710b.xlsx")

nei2023_78 <- read_xlsx("Test_data_files/EPA/NEI/3674c006-6d39-4ed5-beef-83bd44d8b6a3.xlsx")

nei2023_910 <- read_xlsx("Test_data_files/EPA/NEI/f490b052-13c4-4f0c-ba75-1e850f3aa9af.xlsx")


# bind rows
nei2023_total <- bind_rows(nei2023_12,
                       nei2023_34,
                       nei2023_56,
                       nei2023_78,
                       nei2023_910)



### 2020

nei2020_county <- read_xlsx("Test_data_files/EPA/NEI/e019c47c-f60f-4c30-beb7-d7f6c276180b.xlsx")

