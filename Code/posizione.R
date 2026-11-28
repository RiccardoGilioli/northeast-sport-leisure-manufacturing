library(readxl)
library(here)
library(dplyr)
getwd()
library(tidygeocoder)


data <- read.csv(here("data/imprese selezionate da 1603 mstl.csv"))

indirizzi <- read_excel(here("data/indirizzi .xlsx"))

#filtra solo aziende considerate

indirizzi <- 
  indirizzi %>% 
  filter(`Ragione sociale` %in% data$Ragione.sociale) %>% 
  select(`Ragione sociale`, `Indirizzo sede legale`, `Indirizzo sede legale - Comune`,
         `Indirizzo sede legale - Regione`, Provincia)

library(dplyr)
library(stringr)

indirizzi <- indirizzi %>%
  mutate(
    via = str_trim(str_remove(`Indirizzo sede legale`, ",\\s*[^,]+$")),
    numero_civico = str_trim(str_extract(`Indirizzo sede legale`, "[^,]+$")),
    comune = `Indirizzo sede legale - Comune`
  )

indirizzi <- indirizzi %>%
  mutate(indirizzo_completo = paste(via, numero_civico, comune, "Italia", sep = ", "))


# write.csv(indirizzi,"data/valid_indirizzi.csv", row.names = FALSE, fileEncoding = "UTF-8")


library(dplyr)
library(stringr)
library(tidygeocoder)
library(readr)

pulisci_indirizzo <- function(x) {
  x %>%
    str_to_upper() %>%
    str_replace_all("\\bVLE\\b", "VIALE") %>%
    str_replace_all("\\bVLO\\b", "VICOLO") %>%
    str_replace_all("\\bCSO\\b", "CORSO") %>%
    str_replace_all("\\bPZA\\b", "PIAZZA") %>%
    str_replace_all("\\bPZT\\b", "PIAZZETTA") %>%
    str_replace_all("\\bRIV\\b", "RIVIERA") %>%
    str_replace_all("\\bRVA\\b", "RIVA") %>%
    str_replace_all("\\bLGO\\b", "LARGO") %>%
    str_replace_all("\\bLGD\\b", "LUNGADIGE") %>%
    str_replace_all("\\bSTR\\b", "STRADA") %>%
    str_replace_all("\\bSTS\\b", "STRADA STATALE") %>%
    str_replace_all("\\bSES\\b", "") %>%
    str_replace_all("\\bZIN\\b", "") %>%
    str_replace_all("\\bSNC\\b|\\bSN\\b|\\bS\\.N\\.C\\.\\b", "") %>%
    str_replace_all("\\bZ\\.I\\.\\b|\\bZ\\.I\\b", "") %>%
    str_replace_all("\\s*-\\s*", " ") %>%
    str_replace_all("\\s+", " ") %>%
    str_trim()
}

indirizzi <- indirizzi %>%
  mutate(
    indirizzo_completo = paste(via, numero_civico, comune, "Italia", sep = ", "),
    indirizzo_pulito = pulisci_indirizzo(indirizzo_completo)
  )

indirizzi_unici <- indirizzi %>%
  distinct(indirizzo_pulito, .keep_all = TRUE)

geo1 <- indirizzi_unici %>%
  geocode(
    address = indirizzo_pulito,
    method = "osm",
    lat = latitudine,
    long = longitudine
  )

trovati1 <- geo1 %>%
  filter(!is.na(latitudine) & !is.na(longitudine))

non_trovati1 <- geo1 %>%
  filter(is.na(latitudine) | is.na(longitudine)) %>%
  mutate(
    indirizzo_retry = indirizzo_pulito %>%
      str_replace_all(",\\s*[0-9]+[A-Z/\\- ]*", ",") %>%
      str_replace_all(",\\s*,", ", ") %>%
      str_replace_all("\\s+", " ") %>%
      str_trim()
  )

geo2 <- non_trovati1 %>%
  geocode(
    address = indirizzo_retry,
    method = "osm",
    lat = latitudine2,
    long = longitudine2
  )

recuperati <- geo2 %>%
  filter(!is.na(latitudine2) & !is.na(longitudine2)) %>%
  mutate(
    latitudine = latitudine2,
    longitudine = longitudine2
  ) %>%
  select(-latitudine2, -longitudine2)

geo_finale_unici <- bind_rows(trovati1, recuperati) %>%
  distinct(indirizzo_pulito, .keep_all = TRUE) %>%
  mutate(livello_geocodifica = "indirizzo")

indirizzi_finale <- indirizzi %>%
  left_join(
    geo_finale_unici %>%
      select(indirizzo_pulito, latitudine, longitudine, livello_geocodifica),
    by = "indirizzo_pulito"
  )

non_trovati_finali <- indirizzi_finale %>%
  filter(is.na(latitudine) | is.na(longitudine)) %>%
  distinct(comune, .keep_all = TRUE) %>%
  mutate(comune_query = paste(comune, "Italia", sep = ", "))

geo_comuni <- non_trovati_finali %>%
  geocode(
    address = comune_query,
    method = "osm",
    lat = lat_comune,
    long = lon_comune
  ) %>%
  select(comune, lat_comune, lon_comune)

indirizzi_finale <- indirizzi_finale %>%
  left_join(geo_comuni, by = "comune") %>%
  mutate(
    latitudine = if_else(is.na(latitudine), lat_comune, latitudine),
    longitudine = if_else(is.na(longitudine), lon_comune, longitudine),
    livello_geocodifica = case_when(
      !is.na(livello_geocodifica) ~ livello_geocodifica,
      is.na(livello_geocodifica) & !is.na(lat_comune) & !is.na(lon_comune) ~ "comune",
      TRUE ~ "non trovato"
    )
  ) %>%
  select(-lat_comune, -lon_comune)

write_csv(indirizzi_finale, "indirizzi_geocodificati_finale.csv")

table(indirizzi_finale$livello_geocodifica)

indirizzi_finale %>%
  filter(livello_geocodifica == "non trovato") %>%
  select(indirizzo_completo, comune) #0
