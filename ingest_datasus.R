# ============================================
# FONTE 2: MINISTÉRIO DA SAÚDE (OPENDATASUS)
# ============================================

# 2.1 Dados de SRAG (Síndrome Respiratória Aguda Grave)
baixar_srag_ms <- function(ano = 2024) {
  
  # URL base do OpenDataSUS
  url <- sprintf(
    "https://s3.sa-east-1.amazonaws.com/ckan.saude.gov.br/SRAG/%d/INFLUD%d.csv",
    ano, 
    ano %% 100  # Últimos 2 dígitos do ano
  )
  
  cat(sprintf("Baixando dados SRAG %d...\n", ano))
  cat("ATENÇÃO: Arquivo muito grande (pode levar vários minutos)!\n\n")
  
  # Baixar para arquivo temporário
  temp <- tempfile(fileext = ".csv")
  
  tryCatch({
    download.file(url, temp, mode = "wb", quiet = FALSE)
    
    # Ler com fread (mais rápido)
    dados <- fread(temp, encoding = "Latin1")
    
    # Converter para tibble
    dados <- as_tibble(dados)
    
    cat("Download concluído!\n")
    
    # Remover arquivo temporário
    unlink(temp)
    
    return(dados)
    
  }, error = function(e) {
    cat("Erro ao baixar dados:", e$message, "\n")
    return(NULL)
  })
}

# Baixar dados (CUIDADO: arquivo muito grande!)
# dados_srag_2024 <- baixar_srag_ms(2024)
# dados_srag_2023 <- baixar_srag_ms(2023)

# 2.2 Dados agregados do Painel COVID-19 MS
baixar_painel_ms <- function() {
  
  cat("Tentando acessar API do Painel COVID-19 do MS...\n")
  
  # URL da API (pode estar desatualizada)
  url <- "https://xx9p7hp1p7.execute-api.us-east-1.amazonaws.com/prod/PortalGeral"
  
  tryCatch({
    response <- GET(url)
    
    if(status_code(response) == 200) {
      dados <- content(response, as = "parsed")
      cat("Dados obtidos com sucesso!\n")
      return(dados)
    } else {
      cat("API indisponível ou alterada.\n")
      return(NULL)
    }
    
  }, error = function(e) {
    cat("Erro ao acessar API:", e$message, "\n")
    return(NULL)
  })
}

# ============================================
# FONTE 3: FIOCRUZ - INFOGRIPE
# ============================================

baixar_infogripe <- function() {
  
  cat("Baixando dados do InfoGripe (Fiocruz)...\n")
  
  url <- "https://gitlab.procc.fiocruz.br/mave/repo/-/raw/master/Dados/InfoGripe/dados_semanais_faixa_etaria_sexo_virus_sem_atual.csv"
  
  tryCatch({
    dados <- read_csv(url, locale = locale(encoding = "Latin1"))
    
    cat("Download concluído!\n")
    return(dados)
    
  }, error = function(e) {
    cat("Erro ao baixar dados:", e$message, "\n")
    return(NULL)
  })
}

dados_infogripe <- baixar_infogripe()

# ============================================
# FONTE 4: CORONAVÍRUS BRASIL (REPOSITÓRIO WCOTA)
# ============================================

baixar_wcota <- function() {
  
  cat("Baixando dados do repositório Wesley Cota...\n")
  
  # Dados por município
  url_municipios <- "https://raw.githubusercontent.com/wcota/covid19br/master/cases-brazil-cities-time.csv"
  
  # Dados por estado
  url_estados <- "https://raw.githubusercontent.com/wcota/covid19br/master/cases-brazil-states.csv"
  
  municipios <- read_csv(url_municipios)
  estados <- read_csv(url_estados)
  
  cat("Download concluído!\n")
  
  return(list(
    municipios = municipios,
    estados = estados
  ))
}

dados_wcota <- baixar_wcota()

# ============================================
# INTEGRAÇÃO COM DADOS ESPACIAIS
# ============================================

# 3.1 Carregar geometrias do Brasil
cat("Carregando geometrias do Brasil...\n")

# Estados
estados_geo <- read_state(year = 2020)

# Municípios (pode demorar)
# municipios_geo <- read_municipality(year = 2020)

# Ou por estado específico
municipios_ce_geo <- read_municipality(code_muni = "CE", year = 2020)

# 3.2 Integrar dados COVID com geometrias

# Para estados
dados_estados_espacial <- estados_geo %>%
  left_join(
    dados_estados_atual,
    by = c("abbrev_state" = "estado")
  )

# Para municípios (exemplo: Ceará)
dados_municipios_ce_espacial <- municipios_ce_geo %>%
  left_join(
    dados_municipios_atual %>% filter(estado == "CE"),
    by = c("code_muni" = "cod_ibge")
  )

# 3.3 Mapas básicos

# Mapa de casos por estado
ggplot(dados_estados_espacial) +
  geom_sf(aes(fill = casos_por_100k), color = "white", size = 0.1) +
  scale_fill_gradient(
    low = "yellow", 
    high = "red",
    name = "Casos/100k hab",
    na.value = "grey90"
  ) +
  theme_minimal() +
  labs(
    title = "COVID-19 no Brasil - Casos por 100 mil habitantes",
    subtitle = paste("Dados atualizados em:", format(Sys.Date(), "%d/%m/%Y")),
    caption = "Fonte: Brasil.IO"
  )

# Mapa de casos no Ceará
ggplot(dados_municipios_ce_espacial) +
  geom_sf(aes(fill = casos_por_100k), color = "white", size = 0.1) +
  scale_fill_gradient(
    low = "lightyellow", 
    high = "darkred",
    name = "Casos/100k hab",
    na.value = "grey90"
  ) +
  theme_minimal() +
  labs(
    title = "COVID-19 no Ceará - Casos por 100 mil habitantes",
    subtitle = "Por município",
    caption = "Fonte: Brasil.IO"
  )

# ============================================
# ANÁLISES E VISUALIZAÇÕES
# ============================================

# 4.1 Top 10 estados com mais casos
top10_estados <- dados_estados_atual %>%
  arrange(desc(casos_confirmados)) %>%
  head(10)

ggplot(top10_estados, aes(x = reorder(estado, casos_confirmados), 
                           y = casos_confirmados)) +
  geom_col(fill = "steelblue") +
  coord_flip() +
  scale_y_continuous(labels = scales::comma) +
  theme_minimal() +
  labs(
    title = "Top 10 Estados - Casos Confirmados de COVID-19",
    x = NULL,
    y = "Casos confirmados"
  )

# 4.2 Evolução temporal nacional
serie_nacional <- dados_brasil_io %>%
  filter(place_type == "state") %>%
  group_by(date) %>%
  summarise(
    casos_novos = sum(new_confirmed, na.rm = TRUE),
    obitos_novos = sum(new_deaths, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  arrange(date)

# Gráfico de casos novos
ggplot(serie_nacional, aes(x = date, y = casos_novos)) +
  geom_line(color = "blue", alpha = 0.3) +
  geom_smooth(method = "loess", color = "red", se = FALSE) +
  scale_y_continuous(labels = scales::comma) +
  theme_minimal() +
  labs(
    title = "Evolução dos Casos Diários de COVID-19 no Brasil",
    x = "Data",
    y = "Casos novos",
    caption = "Fonte: Brasil.IO"
  )

# 4.3 Média móvel de 7 dias
serie_nacional <- serie_nacional %>%
  arrange(date) %>%
  mutate(
    mm7_casos = zoo::rollmean(casos_novos, k = 7, fill = NA, align = "right"),
    mm7_obitos = zoo::rollmean(obitos_novos, k = 7, fill = NA, align = "right")
  )

ggplot(serie_nacional, aes(x = date)) +
  geom_line(aes(y = casos_novos), color = "lightblue", alpha = 0.5) +
  geom_line(aes(y = mm7_casos), color = "darkblue", size = 1) +
  scale_y_continuous(labels = scales::comma) +
  theme_minimal() +
  labs(
    title = "COVID-19 Brasil - Casos Diários e Média Móvel (7 dias)",
    x = "Data",
    y = "Casos novos",
    caption = "Linha azul escura: média móvel de 7 dias"
  )

# ============================================
# FUNÇÃO COMPLETA: PIPELINE DE INGESTÃO
# ============================================

pipeline_covid_brasil <- function(salvar_arquivos = TRUE) {
  
  cat("\n╔════════════════════════════════════════╗\n")
  cat("║  PIPELINE INGESTÃO COVID-19 BRASIL    ║\n")
  cat("╚════════════════════════════════════════╝\n\n")
  
  resultados <- list()
  
  # 1. Brasil.IO
  cat("📊 [1/4] Baixando Brasil.IO...\n")
  resultados$brasil_io <- baixar_brasil_io_completo()
  cat("✓ Concluído\n\n")
  
  # 2. WCOTA
  cat("📊 [2/4] Baixando Wesley Cota...\n")
  resultados$wcota <- baixar_wcota()
  cat("✓ Concluído\n\n")
  
  # 3. InfoGripe
  cat("📊 [3/4] Baixando InfoGripe...\n")
  resultados$infogripe <- baixar_infogripe()
  cat("✓ Concluído\n\n")
  
  # 4. Dados espaciais
  cat("🗺️  [4/4] Carregando dados espaciais...\n")
  resultados$geometrias <- list(
    estados = read_state(year = 2020)
  )
  cat("✓ Concluído\n\n")
  
  # Processar dados
  cat("⚙️  Processando dados...\n")
  
  resultados$processado <- list(
    municipios = resultados$brasil_io %>%
      filter(place_type == "city", is_last == TRUE),
    
    estados = resultados$brasil_io %>%
      filter(place_type == "state", is_last == TRUE),
    
    serie_temporal = resultados$brasil_io %>%
      filter(place_type == "state") %>%
      arrange(state, date)
  )
  
  # Integrar com geometrias
  resultados$espacial <- resultados$geometrias$estados %>%
    left_join(
      resultados$processado$estados,
      by = c("abbrev_state" = "state")
    )
  
  cat("✓ Processamento concluído\n\n")
  
  # Salvar arquivos
  if(salvar_arquivos) {
    cat("💾 Salvando arquivos...\n")
    
    if(!dir.exists("output")) dir.create("output")
    
    # CSV
    write_csv(resultados$processado$municipios, 
              "output/covid_municipios.csv")
    write_csv(resultados$processado$estados, 
              "output/covid_estados.csv")
    write_csv(resultados$processado$serie_temporal, 
              "output/covid_serie_temporal.csv")
    
    # Shapefile
    st_write(resultados$espacial, 
             "output/covid_estados.shp", 
             delete_dsn = TRUE, quiet = TRUE)
    
    # GeoPackage
    st_write(resultados$espacial, 
             "output/covid_brasil.gpkg",
             delete_dsn = TRUE, quiet = TRUE)
    
    # RData
    save(resultados, file = "output/dados_covid_completo.RData")
    
    cat("✓ Arquivos salvos em 'output/'\n\n")
  }
  
  cat("✅ Pipeline concluído com sucesso!\n\n")
  
  # Resumo
  cat("📋 RESUMO:\n")
  cat(sprintf("   • Registros Brasil.IO: %s\n", 
              format(nrow(resultados$brasil_io), big.mark = ".")))
  cat(sprintf("   • Municípios: %s\n", 
              format(nrow(resultados$processado$municipios), big.mark = ".")))
  cat(sprintf("   • Estados: %s\n", 
              nrow(resultados$processado$estados)))
  cat(sprintf("   • Data mais recente: %s\n", 
              max(resultados$processado$estados$date)))
  
  return(resultados)
}

# Executar pipeline completo
dados_completos <- pipeline_covid_brasil(salvar_arquivos = TRUE)

# ============================================
# EXEMPLOS DE ANÁLISES ESPECÍFICAS
# ============================================

# 5.1 Comparar Ceará com outros estados do Nordeste
nordeste <- c("MA", "PI", "CE", "RN", "PB", "PE", "AL", "SE", "BA")

comparacao_nordeste <- dados_completos$processado$estados %>%
  filter(state %in% nordeste) %>%
  select(state, last_available_confirmed_per_100k_inhabitants, 
         last_available_death_rate) %>%
  arrange(desc(last_available_confirmed_per_100k_inhabitants))

print(comparacao_nordeste)

# 5.2 Taxa de crescimento semanal
crescimento <- dados_completos$processado$serie_temporal %>%
  filter(state == "CE") %>%
  arrange(date) %>%
  mutate(
    semana = floor_date(date, "week"),
    casos_semana = last_available_confirmed - lag(last_available_confirmed, 7)
  ) %>%
  filter(!is.na(casos_semana))

# 5.3 Estatísticas descritivas por região
library(geobr)

regioes <- read_region(year = 2020)

dados_por_regiao <- dados_completos$processado$estados %>%
  left_join(
    estados_geo %>% st_drop_geometry() %>% select(abbrev_state, code_region),
    by = c("state" = "abbrev_state")
  ) %>%
  left_join(
    regioes %>% st_drop_geometry() %>% select(code_region, name_region),
    by = "code_region"
  ) %>%
  group_by(name_region) %>%
  summarise(
    estados = n(),
    casos_total = sum(last_available_confirmed, na.rm = TRUE),
    obitos_total = sum(last_available_deaths, na.rm = TRUE),
    populacao_total = sum(estimated_population_2019, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  mutate(
    casos_por_100k = (casos_total / populacao_total) * 100000,
    taxa_letalidade = (obitos_total / casos_total) * 100
  )

print(dados_por_regiao)

cat("\n✅ Script finalizado! Todos os dados foram ingeridos com sucesso.\n")