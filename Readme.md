# Ingestão de Dados COVID-19 no Brasil com R

Projeto de ingestão, processamento e análise espacial de dados da COVID-19 no Brasil utilizando R.

## Índice

- [Sobre o Projeto](#sobre-o-projeto)
- [Fontes de Dados](#fontes-de-dados)
- [Pré-requisitos](#pré-requisitos)
- [Instalação](#instalação)
- [Estrutura do Projeto](#estrutura-do-projeto)
- [Uso Básico](#uso-básico)
- [Exemplos de Análises](#exemplos-de-análises)
- [Dados Gerados](#dados-gerados)
- [Contribuindo](#contribuindo)
- [Licença](#licença)
- [Referências](#referências)

## Sobre o Projeto

Este projeto foi desenvolvido como parte de um trabalho de mestrado e tem como objetivo demonstrar técnicas de ingestão de dados espaciais e análise epidemiológica utilizando a linguagem R. O foco principal é a coleta, processamento e visualização de dados relacionados à pandemia de COVID-19 no Brasil.

### Principais Funcionalidades

- Ingestão automatizada de dados de múltiplas fontes
- Integração com dados espaciais do IBGE via pacote geobr
- Processamento e limpeza de dados
- Geração de mapas temáticos
- Análises de séries temporais
- Cálculo de indicadores epidemiológicos
- Exportação em múltiplos formatos: CSV, Shapefile, GeoPackage

## Fontes de Dados

O projeto utiliza dados de fontes oficiais e amplamente reconhecidas:

### Brasil.IO (Principal)

- Descrição: Plataforma colaborativa que consolida dados públicos brasileiros
- URL: https://brasil.io/dataset/covid19/
- Cobertura: Nacional, estadual e municipal
- Atualização: Diária
- Formato: CSV compactado (GZIP)

### Ministério da Saúde (OpenDataSUS)

- Descrição: Dados oficiais do governo brasileiro
- URL: https://opendatasus.saude.gov.br/
- Cobertura: SRAG (Síndrome Respiratória Aguda Grave)
- Atualização: Semanal
- Formato: CSV

### Fiocruz - InfoGripe

- Descrição: Sistema de vigilância epidemiológica
- URL: http://info.gripe.fiocruz.br/
- Cobertura: Síndromes respiratórias
- Atualização: Semanal
- Formato: CSV

### Wesley Cota (GitHub)

- Descrição: Repositório mantido por pesquisador independente
- URL: https://github.com/wcota/covid19br
- Cobertura: Nacional, estadual e municipal
- Atualização: Diária
- Formato: CSV

### IBGE - Malhas Territoriais (via geobr)

- Descrição: Geometrias oficiais do Brasil
- Pacote: geobr
- Cobertura: Municípios, estados, regiões
- Formato: Shapefile/GeoPackage

## Pré-requisitos

### Software Necessário

- R versão 4.0 ou superior
- RStudio (recomendado)
- Conexão com internet para download dos dados

### Conhecimentos Recomendados

- R básico e intermediário
- Tidyverse (dplyr, ggplot2)
- Noções de análise espacial
- Conceitos básicos de epidemiologia

## Instalação

### Passo 1: Instalar R e RStudio

Baixe e instale o R a partir do site oficial:

- R: https://cran.r-project.org/
- RStudio: https://www.rstudio.com/products/rstudio/download/

### Passo 2: Clonar o Repositório

```bash
git clone https://github.com/seu-usuario/covid19-brasil-r.git
cd covid19-brasil-r
```

### Passo 3: Instalar Pacotes Necessários

Abra o RStudio e execute o seguinte código:

```r
# Instalar pacotes necessários
install.packages(c(
  "tidyverse",      # Manipulação e visualização de dados
  "httr",           # Requisições HTTP
  "jsonlite",       # Trabalhar com JSON
  "lubridate",      # Manipulação de datas
  "geobr",          # Dados espaciais do Brasil
  "sf",             # Dados espaciais vetoriais
  "readxl",         # Ler arquivos Excel
  "data.table",     # Manipulação eficiente de grandes dados
  "scales",         # Formatação de escalas em gráficos
  "zoo"             # Médias móveis e séries temporais
))
```

### Passo 4: Verificar Instalação

```r
# Carregar principais bibliotecas
library(tidyverse)
library(sf)
library(geobr)

# Verificar versões
sessionInfo()
```

## Estrutura do Projeto

```
covid19-brasil-r/
│
├── README.md                    # Este arquivo
├── LICENSE                      # Licença do projeto
│
├── scripts/
│   ├── 01_ingestao_dados.R     # Script principal de ingestão
│   ├── 02_processamento.R      # Limpeza e processamento
│   ├── 03_analise_espacial.R   # Análises espaciais
│   ├── 04_visualizacoes.R      # Geração de gráficos e mapas
│   └── funcoes_auxiliares.R    # Funções reutilizáveis
│
├── data/
│   ├── raw/                    # Dados brutos (não versionados)
│   └── processed/              # Dados processados (não versionados)
│
├── output/
│   ├── figures/                # Gráficos e mapas gerados
│   ├── tables/                 # Tabelas exportadas
│   └── spatial/                # Arquivos espaciais (SHP, GPKG)
│
├── docs/
│   ├── metodologia.md          # Descrição detalhada da metodologia
│   └── referencias.bib         # Referências bibliográficas
│
└── .gitignore                  # Arquivos ignorados pelo Git
```

## Uso Básico

### Exemplo 1: Ingestão Rápida de Dados

```r
# Carregar script principal
source("scripts/01_ingestao_dados.R")

# Baixar dados do Brasil.IO
dados <- baixar_brasil_io_completo()

# Ver primeiros registros
head(dados)

# Filtrar dados do Ceará
dados_ce <- dados %>%
  filter(state == "CE", place_type == "city", is_last == TRUE)
```

### Exemplo 2: Criar Mapa Temático

```r
# Carregar bibliotecas
library(tidyverse)
library(sf)
library(geobr)

# Carregar geometrias
estados <- read_state(year = 2020)

# Baixar dados mais recentes
dados_estados <- baixar_brasil_io_completo() %>%
  filter(place_type == "state", is_last == TRUE)

# Juntar dados
mapa_dados <- estados %>%
  left_join(dados_estados, by = c("abbrev_state" = "state"))

# Criar mapa
ggplot(mapa_dados) +
  geom_sf(aes(fill = last_available_confirmed_per_100k_inhabitants)) +
  scale_fill_gradient(low = "yellow", high = "red") +
  theme_minimal() +
  labs(title = "COVID-19: Casos por 100 mil habitantes")
```

### Exemplo 3: Pipeline Completo

```r
# Executar pipeline completo de ingestão
source("scripts/01_ingestao_dados.R")

# Executar pipeline (baixa todos os dados e gera outputs)
resultados <- pipeline_covid_brasil(salvar_arquivos = TRUE)

# Acessar dados processados
municipios <- resultados$processado$municipios
estados <- resultados$processado$estados
serie_temporal <- resultados$processado$serie_temporal
```

## Exemplos de Análises

### Análise 1: Top 10 Estados com Mais Casos

```r
top10_estados <- dados_estados %>%
  arrange(desc(last_available_confirmed)) %>%
  head(10) %>%
  select(state, last_available_confirmed, last_available_deaths)

print(top10_estados)
```

### Análise 2: Série Temporal com Média Móvel

```r
library(zoo)

# Calcular média móvel de 7 dias
serie_nacional <- dados %>%
  filter(place_type == "state") %>%
  group_by(date) %>%
  summarise(casos_novos = sum(new_confirmed, na.rm = TRUE)) %>%
  arrange(date) %>%
  mutate(mm7 = rollmean(casos_novos, k = 7, fill = NA, align = "right"))

# Plotar
ggplot(serie_nacional, aes(x = date)) +
  geom_line(aes(y = casos_novos), alpha = 0.3, color = "gray") +
  geom_line(aes(y = mm7), color = "blue", size = 1) +
  theme_minimal() +
  labs(
    title = "Casos Diários de COVID-19 no Brasil",
    subtitle = "Linha azul: média móvel de 7 dias",
    x = "Data",
    y = "Casos novos"
  )
```

### Análise 3: Comparação Regional

```r
# Agrupar por região
dados_regiao <- dados_estados %>%
  mutate(
    regiao = case_when(
      state %in% c("AC", "AM", "AP", "PA", "RO", "RR", "TO") ~ "Norte",
      state %in% c("AL", "BA", "CE", "MA", "PB", "PE", "PI", "RN", "SE") ~ "Nordeste",
      state %in% c("GO", "MT", "MS", "DF") ~ "Centro-Oeste",
      state %in% c("ES", "MG", "RJ", "SP") ~ "Sudeste",
      state %in% c("PR", "RS", "SC") ~ "Sul"
    )
  ) %>%
  group_by(regiao) %>%
  summarise(
    casos = sum(last_available_confirmed, na.rm = TRUE),
    obitos = sum(last_available_deaths, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  mutate(letalidade = (obitos / casos) * 100)

print(dados_regiao)
```

## Dados Gerados

Após executar o pipeline completo, os seguintes arquivos serão gerados na pasta `output/`:

### Arquivos CSV

- `covid_municipios.csv`: Dados mais recentes por município
- `covid_estados.csv`: Dados mais recentes por estado
- `covid_serie_temporal.csv`: Série histórica completa

### Arquivos Espaciais

- `covid_estados.shp`: Shapefile com dados por estado
- `covid_brasil.gpkg`: GeoPackage com todas as camadas
- `covid_municipios.gpkg`: Dados municipais em formato espacial

### Arquivos R

- `dados_covid_completo.RData`: Workspace completo do R para recarregar

### Como Carregar os Dados Processados

```r
# Opção 1: Carregar workspace completo
load("output/dados_covid_completo.RData")

# Opção 2: Ler CSV específico
municipios <- read_csv("output/covid_municipios.csv")

# Opção 3: Ler arquivo espacial
library(sf)
dados_espaciais <- st_read("output/covid_brasil.gpkg")
```

## Principais Indicadores Calculados

O projeto calcula automaticamente os seguintes indicadores epidemiológicos:

- Casos confirmados acumulados
- Óbitos acumulados
- Casos novos diários
- Óbitos novos diários
- Taxa de incidência (casos por 100 mil habitantes)
- Taxa de mortalidade (óbitos por 100 mil habitantes)
- Taxa de letalidade (percentual de óbitos sobre casos)
- Média móvel de 7 dias
- Média móvel de 14 dias

## Contribuindo

Contribuições são bem-vindas! Para contribuir:

1. Faça um fork do projeto
2. Crie uma branch para sua feature (`git checkout -b feature/NovaFuncionalidade`)
3. Commit suas mudanças (`git commit -m 'Adiciona nova funcionalidade'`)
4. Push para a branch (`git push origin feature/NovaFuncionalidade`)
5. Abra um Pull Request

### Diretrizes de Contribuição

- Mantenha o código limpo e bem comentado
- Adicione testes quando possível
- Atualize a documentação conforme necessário
- Siga as boas práticas do tidyverse

## Licença

Este projeto está sob a licença MIT. Veja o arquivo `LICENSE` para mais detalhes.

## Citação

Se você utilizar este projeto em sua pesquisa, por favor cite:

```
[Seu Nome]. (2026). Ingestão de Dados COVID-19 no Brasil com R.
GitHub: https://github.com/seu-usuario/covid19-brasil-r
```

## Referências

### Fontes de Dados

- Brasil.IO. (2025). Dataset COVID-19. Disponível em: https://brasil.io/dataset/covid19/
- Ministério da Saúde. (2025). OpenDataSUS. Disponível em: https://opendatasus.saude.gov.br/
- Fiocruz. (2025). InfoGripe. Disponível em: http://info.gripe.fiocruz.br/
- Cota, W. (2025). COVID-19 Brasil. GitHub. Disponível em: https://github.com/wcota/covid19br

### Pacotes R Utilizados

- Wickham, H. et al. (2019). tidyverse: Easily Install and Load the Tidyverse. R package.
- Pebesma, E. (2018). Simple Features for R: Standardized Support for Spatial Vector Data. The R Journal.
- Pereira, R. H. M., & Gonçalves, C. N. (2021). geobr: Loads Shapefiles of Official Spatial Data Sets of Brazil. GitHub.

### Artigos Relacionados

- Candido, D. S. et al. (2020). Evolution and epidemic spread of SARS-CoV-2 in Brazil. Science.
- Castro, M. C. et al. (2021). Spatiotemporal pattern of COVID-19 spread in Brazil. Science.

## Avisos Importantes

### Sobre os Dados

- Os dados podem apresentar atrasos de notificação
- Nem todos os municípios atualizam dados diariamente
- Recomenda-se verificar a data de última atualização
- Subnotificação é um problema conhecido

### Limitações do Projeto

- Dependência de APIs externas que podem mudar
- Alguns arquivos são muito grandes (vários GB)
- Tempo de processamento pode ser longo
- Requer conexão estável com internet

## Suporte

Para questões e suporte:

- Abra uma issue no GitHub
- Entre em contato via email: seu-email@exemplo.com
- Consulte a documentação completa em `/docs`

## Agradecimentos

- Brasil.IO pela disponibilização dos dados
- Comunidade R Brasil
- Desenvolvedores dos pacotes utilizados
- Pesquisadores que mantêm os repositórios de dados

## Atualizações

### Versão 1.0.0 (Janeiro 2026)

- Versão inicial do projeto
- Suporte a múltiplas fontes de dados
- Integração com dados espaciais
- Pipeline automatizado completo
- Documentação básica

## Links Úteis

- CRAN R Project: https://cran.r-project.org/
- RStudio: https://www.rstudio.com/
- Tidyverse: https://www.tidyverse.org/
- Documentação sf: https://r-spatial.github.io/sf/
- Documentação geobr: https://ipeagit.github.io/geobr/

---

Desenvolvido como parte de trabalho de mestrado

Última atualização: JUnho 2025