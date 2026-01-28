# ============================================
# INGESTÃO COMPLETA DE DADOS COVID-19 BRASIL
# ============================================

# 1. INSTALAÇÃO DE PACOTES
# =========================
install.packages(c("tidyverse", "httr", "jsonlite", "lubridate", 
                   "geobr", "sf", "readxl", "data.table"))

library(tidyverse)
library(httr)
library(jsonlite)
library(lubridate)
library(geobr)
library(sf)
library(data.table)

# ============================================
# FONTE 1: BRASIL.IO (MAIS COMPLETA)
# ============================================

# 1.1 Baixar dados completos do Brasil.IO
baixar_brasil_io_completo <- function() {
  
  cat("Baixando dados completos do Brasil.IO...\n")
  cat("Aguarde, arquivo grande (~500MB compactado)...\n\n")
  
  url <- "https://data.brasil.io/dataset/covid19/caso_full.csv.gz"
  
  # Ler direto da URL (descompacta automaticamente)
  dados <- fread(url, encoding = "UTF-8")
  
  # Converter para tibble e ajustar tipos
  dados <- as_tibble(dados) %>%
    mutate(
      date = as.Date(date),
      last_available_date = as.Date(last_available_date)
    )
  
  cat("Download concluído!\n")
  cat(sprintf("Total de registros: %s\n", format(nrow(dados), big.mark = ".")))
  
  return(dados)
}

# Executar download
dados_brasil_io <- baixar_brasil_io_completo()

# Visualizar estrutura
glimpse(dados_brasil_io)

# 1.2 Filtrar apenas dados relevantes
# Dados mais recentes por município
dados_municipios_atual <- dados_brasil_io %>%
  filter(
    place_type == "city",
    is_last == TRUE
  ) %>%
  select(
    estado = state,
    municipio = city,
    cod_ibge = city_ibge_code,
    data = date,
    populacao = estimated_population_2019,
    casos_confirmados = last_available_confirmed,
    obitos = last_available_deaths,
    casos_por_100k = last_available_confirmed_per_100k_inhabitants,
    taxa_mortalidade = last_available_death_rate
  )

# Dados mais recentes por estado
dados_estados_atual <- dados_brasil_io %>%
  filter(
    place_type == "state",
    is_last == TRUE
  ) %>%
  select(
    estado = state,
    data = date,
    populacao = estimated_population_2019,
    casos_confirmados = last_available_confirmed,
    obitos = last_available_deaths,
    casos_por_100k = last_available_confirmed_per_100k_inhabitants,
    taxa_mortalidade = last_available_death_rate
  )

# Dados nacionais
dados_brasil_atual <- dados_brasil_io %>%
  filter(
    place_type == "state",
    is_last == TRUE
  ) %>%
  summarise(
    data = max(date),
    populacao = sum(estimated_population_2019, na.rm = TRUE),
    casos_confirmados = sum(last_available_confirmed, na.rm = TRUE),
    obitos = sum(last_available_deaths, na.rm = TRUE)
  ) %>%
  mutate(
    casos_por_100k = (casos_confirmados / populacao) * 100000,
    taxa_mortalidade = (obitos / casos_confirmados) * 100
  )

print(dados_brasil_atual)

# 1.3 Série temporal por estado
serie_temporal_estados <- dados_brasil_io %>%
  filter(place_type == "state") %>%
  select(
    estado = state,
    data = date,
    casos_novos = new_confirmed,
    obitos_novos = new_deaths,
    casos_acumulados = last_available_confirmed,
    obitos_acumulados = last_available_deaths
  ) %>%
  arrange(estado, data)