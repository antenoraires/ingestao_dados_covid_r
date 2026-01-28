# Instalar pacotes necessários (execute uma vez)
# install.packages("RPostgres")
# install.packages("DBI")

# Carregar bibliotecas
library(DBI)
library(RPostgres)

# Parâmetros de conexão
db_host <- "localhost"
db_port <- 5432
db_name <- "mydb"
db_user <- "postgres"
db_password <- "postgres"

# Criar conexão
con <- dbConnect(
  RPostgres::Postgres(),
  host = db_host,
  port = db_port,
  dbname = db_name,
  user = db_user,
  password = db_password
)

# Verificar se conectou
print("Conexão estabelecida com sucesso!")
print(con)

# Listar tabelas existentes
tabelas <- dbListTables(con)
print("Tabelas no banco:")
print(tabelas)