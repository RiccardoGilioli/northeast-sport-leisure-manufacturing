library(readxl)
library(here)
library(dplyr)


data <- read_xls(here("data/1603 mstl.xls"))


data <- data %>%
  mutate(across(
    `Valore Aggiunto\nmigl EUR\nUltimo anno disp.`:`Dipendenti (Ultimo anno)\nUltimo anno disp.`,
    as.numeric
  ))%>%
  relocate(`Indirizzo sede legale - Regione`, .after = Provincia) %>% 
  select(!...1)

write.csv(data, "data/puliti 1603 mstl.csv")


data <- read.csv("data/puliti 1603 mstl.csv")


# filtare quelle attive

data <- data %>%
  filter(Stato.giuridico=="Attiva") %>% 
  filter(Descrizione.di.consolidamento=="Non Cons.")


#filtare  quelle con bilanci =0  sia nel 2022, 2023, 2024

# data <- data %>%
#   filter(!(
#     (is.na(Ricavi.delle.vendite.migl.EUR.2024) | Ricavi.delle.vendite.migl.EUR.2024 == 0) &
#       (is.na(Ricavi.delle.vendite.migl.EUR.2023) | Ricavi.delle.vendite.migl.EUR.2023 == 0) &
#       (is.na(Ricavi.delle.vendite.migl.EUR.2022) | Ricavi.delle.vendite.migl.EUR.2022 == 0)
#   )
#   )


data_chiuso <- data %>%
  filter(
    !is.na(Ricavi.delle.vendite.migl.EUR.2024) & Ricavi.delle.vendite.migl.EUR.2024 != 0,
    !is.na(Ricavi.delle.vendite.migl.EUR.2023) & Ricavi.delle.vendite.migl.EUR.2023 != 0,
    !is.na(Ricavi.delle.vendite.migl.EUR.2022) & Ricavi.delle.vendite.migl.EUR.2022 != 0
  )


#isolare calzature

calzature <- data_chiuso %>% 
  filter(ATECO.2007.codice== "152010")


#ragione sociale, provincia e cf imprese settore calzaturiero

rs_calzature <- calzature %>% 
  select(Ragione.sociale,
         Provincia, Codice.fiscale)
rs_calzature$Ragione.sociale

#selezione manuale  imprese settore calzaturiero che realizzano calzature sportive

sport_calz <- c("ALPINESTARS S.P.A.",
                "GRISPORT S.P.A.",
                "DIADORA S.P.A.",
                "CALZATURIFICIO S.C.A.R.P.A. S.P.A.",
                "DIAMANT S.R.L.",
                "LOTTO SPORT ITALIA S.P.A.",
                "DALBELLO S.R.L.",
                "GARSPORT S.R.L.",
                "NORTHWAVE S.R.L.",
                "SIDI SPORT S.R.L.",
                "CRISPI SPORT S.R.L.",
                "AKU ITALIA S.R.L.",
                "GARMONT INTERNATIONAL S.R.L.",
                "M.G.M. S.P.A.",
                "GAERNE S.P.A.",
                "CALZATURIFICIO ZAMBERLAN S.R.L.",
                "M & G SRL",
                "CUNIAL - COMPONENTS S.R.L.",
                "MEET ITALIA SRL",
                "EDEA S.R.L.",
                "OLANG S.R.L.",
                "FORMABOOTS S.P.A.",
                "CALZATURIFICIO ANTIS S.R.L.",
                "GARDEN SPORT S.R.L.",
                "DIOTTO S.R.L.",
                "BELT SYSTEM SRL",
                "GIANNI FALCO S.R.L.",
                "ARMOND S.R.L.",
                "M & M CALZATURIFICIO S.R.L.",
                "LOMER S.R.L.",
                "CALZATURIFICIO GRO NELL S.R.L.",
                "SABENA CALZATURIFICIO S.R.L.",
                "FITWELL 4.0 S.R.L.",
                "CALZATURIFICIO TREEMME S.R.L.",
                "FRANCO TUCCI S.R.L.",
                "SERGIO GRASSO INDUSTRIES S.R.L.",
                "MALAICA SRL",
                "CONSULT LINE S.R.L.",
                "KOSTYLE S.R.L.",
                "PAOUL SRL",
                "UDOG SRL",
                "MHS S.R.L.",
                "IMPUT SHOES SOCIETA' A RESPONSABILITA' LIMITATA SEMPLIFICATA",
                "STYL GRAND S.R.L.",
                "SPORT BRANDS ITALY S.R.L.",
                "VEXELL S.R.L."
                )


#  riserve
# esclusi
# CALZATURIFICIO SKANDIA S.P.A. produce sia scarpe da trekking che altri tipi di scarpe
# FRASSON S.P.A. produce suole per scarpe ANCHE da trekking
# FP SPORT SRL produce anche scarpe da lavoro
# POLO-LAB S.R.L. sia trekking sia passeggio sia lavoro
# TEAM FORM SRL produce componenti termoformati urilizzati anche per l'abbigliamento sportivo


# inclusi
#  CRISPI SPORT S.R.L. inclusa anche se produce scarpone per tagliaboschi
# CUNIAL - COMPONENTS S.R.L. produce componeneti anche per anti infortunisca
# CALZATURIFICIO ANTIS S.R.L. produce scarpe da moto, ma acnhe segmento sneakers
# DIOTTO S.R.L. scarpe da caccia
# GIANNI FALCO S.R.L. stivali moto
# M & M CALZATURIFICIO S.R.L. risuolatura scarpe per lo sport
# MALAICA SRL protezioni per cavalli
# MHS S.R.L. prodotti per hockey


# isolare ATECO 141929 Confezioni di abbigliamento sportivo o di altri indumenti particolari
# selezione manuale 
conf_sport <- data_chiuso %>% 
  filter(ATECO.2007.codice== "141929")


# imprese ATECO 141929 che non producono confezioni di indumenti sportivi

NO_sport_cong <- c(
  "MEETING GROUP S.P.A.",
  "CONFEZIONI MAJOR S.R.L.",
  "OPACO SRL",
  "PALMISLE SRL",
  "PSP COMPANY SRL",
  "LIDO S.R.L.",
  "MARIC S.R.L.",
  "CONFEZIONI LUNARDI SRL",
  "L & S S.R.L.",
  "AGO.FIL S.R.L.",
  "MAVRI CONF. SRL",
  "MAGLIFICIO ERRE-BI SRL",
  "UNIFORMI ITALIANE S.R.L.",
  "CONFEZIONI 2M S.R.L.",
  "SEAY S.R.L. SOCIETA' BENEFIT",
  "D. & B. CONFEZIONI SOCIETA' A RESPONSABILITA' LIMITATA SEMPLIFICA",
  "DVR SRL",
  "LA FILANDERIA SOCIETA' A RESPONSABILITA' LIMITATA SEMPLIFICATA",
  "K MODE S.R.L.",
  "RE3 SRL SOCIETA' BENEFIT",
  "AUTHIER SRL"
)

# Riserve
#
# ESCLUSI:
# MEETING GROUP S.P.A. perchè fa produzione conto terzi generale
# OPACO SRL serigrafie
# PALMISLE SRL produce accessori
# PSP COMPANY SRL materassi
# LIDO S.R.L. abbigliamento generico
# CONFEZIONI LUNARDI SRL abiti femminili
# L & S S.R.L. etichette
# AGO.FIL S.R.L. abbigliamento epr bambini
# MAGLIFICIO ERRE-BI SRL
# MAVRI CONF. SRL
# SEAY S.R.L. SOCIETA' BENEFIT abbigliamento generico
# D. & B. CONFEZIONI SOCIETA' A RESPONSABILITA' LIMITATA SEMPLIFICA confezioni generiche
# DVR SRL no info trovate
# K MODE S.R.L. piumini d'oca da città
# RE3 SRL SOCIETA' BENEFIT gestione rifiuto tessile
# AUTHIER SRL giacche da donna



# INCLUSI:
# PASASPORT S.R.L. quota marginale della produzione
# 4-14 FACTORY S.R.L. abbigliamento tattico




#  CHIUSO
#no calzature: 203 aziende
data_chiuso_no_cal <- data_chiuso %>% 
  filter(!ATECO.2007.codice == "152010")
  
#no calzature NON sportive: 249 aziende  
data_chiuso_w_cal <- data_chiuso %>%
  filter(!(ATECO.2007.codice == "152010" & 
             !( Ragione.sociale %in% sport_calz))) 

# no abbigliamento NON sportivo
data_chiuso_w_cal_sport <- data_chiuso_w_cal %>%
  filter(!( Ragione.sociale %in% NO_sport_cong))




tab_ateco_somma_c <-  data_chiuso_w_cal_sport %>% 
  group_by(ATECO.2007.codice) %>% 
  summarise(bilancio_somma = 1000*sum(Ricavi.delle.vendite.migl.EUR.2024 +
              Ricavi.delle.vendite.migl.EUR.2023 +
              Ricavi.delle.vendite.migl.EUR.2022, na.rm = T),
            n_imprese = n())


#  top 5

top5_imprese_per_ateco <- data_chiuso_w_cal_sport %>%
  filter(!is.na(Ricavi.delle.vendite.migl.EUR.2024)) %>%
  group_by(ATECO.2007.codice) %>%
  arrange(desc(Ricavi.delle.vendite.migl.EUR.2024), .by_group = TRUE) %>%
  mutate(rank_2024 = row_number()) %>%
  filter(rank_2024 <= 5) %>%
  ungroup() %>% 
  select(Ragione.sociale, Codice.fiscale, ATECO.2007.codice, Ricavi.delle.vendite.migl.EUR.2024, rank_2024) %>% 
  print(n =30)


top5_imprese_per_ateco



library(dplyr)

top5_imprese_per_ateco <- top5_imprese_per_ateco %>%
  mutate(
    descrizione_ateco_2007 = case_when(
      ATECO.2007.codice == 141929 ~ "Confezioni di abbigliamento sportivo o di altri indumenti particolari",
      ATECO.2007.codice == 152010 ~ "Fabbricazione di calzature",
      ATECO.2007.codice == 301200 ~ "Costruzione di imbarcazioni da diporto e sportive",
      ATECO.2007.codice == 309210 ~ "Fabbricazione e montaggio di biciclette",
      ATECO.2007.codice == 309220 ~ "Fabbricazione di parti ed accessori per biciclette",
      ATECO.2007.codice == 323000 ~ "Fabbricazione di articoli sportivi",
      TRUE ~ NA_character_
    )
  )


library(dplyr)

top5_imprese_per_ateco <- top5_imprese_per_ateco %>%
  mutate(
    Ricavi.delle.vendite.EUR.2024 = format(
      Ricavi.delle.vendite.migl.EUR.2024 * 1000,
      scientific = FALSE,
      trim = TRUE,
      big.mark = " "
    )
  )
    
    
    
    
    
# APERTO

  
data <- data %>%
  filter(Stato.giuridico=="Attiva") %>% 
  filter(Descrizione.di.consolidamento=="Non Cons.")


data_aperto_w_cal_sport <- data %>%
  filter(!(ATECO.2007.codice == "152010" & 
             !( Ragione.sociale %in% sport_calz)))


tab_ateco_somma_a <-  data_aperto_w_cal_sport %>% 
  group_by(ATECO.2007.codice) %>% 
  summarise(bilancio_somma = 1000*sum(Ricavi.delle.vendite.migl.EUR.2024 +
                                        Ricavi.delle.vendite.migl.EUR.2023 +
                                        Ricavi.delle.vendite.migl.EUR.2022, na.rm = T),
            n_imprese = n())



tab_ateco_somma_a <- data_aperto_w_cal_sport %>% 
  group_by(ATECO.2007.codice) %>% 
  summarise(
    bilancio_somma = 1000 * sum(
      Ricavi.delle.vendite.migl.EUR.2024 +
        Ricavi.delle.vendite.migl.EUR.2023 +
        Ricavi.delle.vendite.migl.EUR.2022,
      na.rm = TRUE
    ),
    n_imprese = n(),
    .groups = "drop"
  ) %>% 
  bind_rows(
    summarise(
      .,
      ATECO.2007.codice = "TOTALE",
      bilancio_somma = sum(bilancio_somma, na.rm = TRUE),
      n_imprese = sum(n_imprese, na.rm = TRUE)
    )
  )



sum(tab_ateco_somma_a$n_imprese)
sum(tab_ateco_somma_c$n_imprese)













# # suggerito da chat gpt
# imprese_calzature_sportive <- c(
#   "DIADORA S.P.A.",
#   "LOTTO SPORT ITALIA S.P.A.",
#   "SIDI SPORT S.R.L.",
#   "CRISPI SPORT S.R.L.",
#   "CALZATURIFICIO S.C.A.R.P.A. S.P.A.",
#   "CALZATURIFICIO ZAMBERLAN S.R.L.",
#   "GARSPORT S.R.L.",
#   "GAERNE S.P.A.",
#   "ALPINESTARS S.P.A.",
#   "VEXELL S.R.L.")
# 
# #claude
# 
# imprese_sportive <- c(
#   "SIMOD AMERICA SRL",
#   "LOTTO SPORT ITALIA S.P.A.",
#   "DIADORA S.P.A.",
#   "CALZATURIFICIO S.C.A.R.P.A. S.P.A.",
#   "GARMONT INTERNATIONAL S.R.L.",
#   "AKU ITALIA S.R.L.",
#   "CALZATURIFICIO ZAMBERLAN S.R.L.",
#   "LOMER S.R.L.",
#   "GRISPORT S.P.A.",
#   "CRISPI SPORT S.R.L.",
#   "DALBELLO S.R.L.",
#   "NORTHWAVE S.R.L.",
#   "ROCES S.R.L. IN LIQUIDAZIONE",
#   "EDEA S.R.L.",
#   "SIDI SPORT S.R.L.",
#   "ALPINESTARS S.P.A.",
#   "GAERNE S.P.A."
# )
