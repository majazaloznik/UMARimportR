library(testthat)
library(dittodb)

make_test_connection <- function() {
  DBI::dbConnect(RPostgres::Postgres(),
                 dbname = "platform",
                 host = "localhost",
                 port = 5433,
                 user = "postgres",
                 password = Sys.getenv("PG_local_15_PG_PSW"))
}

make_test_connection_new <- function() {
  DBI::dbConnect(RPostgres::Postgres(),
                 dbname = "production_backup",
                 host = "192.168.38.21",
                 port = 5432,
                 user = "postgres",
                 password = Sys.getenv("PG_PG_PSW"),
                 client_encoding = "utf8")
}
