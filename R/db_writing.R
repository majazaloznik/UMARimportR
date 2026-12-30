#' Insert a new table into the database
#'
#' @description
#' Inserts a new row into the table table. If a table with the same code already exists,
#' the function will not insert a duplicate and will return 0.
#'
#' @param con Database connection object
#' @param df A data frame with one row containing the following columns:
#'   * code (character): unique identifier code for the table
#'   * name (character): name/description of the table
#'   * source_id (integer): foreign key reference to the source table
#'   * url (character, optional): URL where the table data can be found
#'   * notes (character/json, optional): Additional notes in JSON format
#'   * keep_vintage (logical): Whether to keep historical versions of the table
#' @param schema Character string specifying the database schema. Defaults to "platform"
#'
#' @return A data frame with one column 'count' indicating number of rows inserted
#'         (1 for success, 0 if table with same code already exists)
#'
#' @examples
#' \dontrun{
#' df <- data.frame(
#'   code = "GDP_Q",
#'   name = "Quarterly GDP",
#'   source_id = 1,
#'   url = "http://example.com",
#'   notes = jsonlite::toJSON(list(frequency = "quarterly")),
#'   keep_vintage = TRUE
#' )
#' insert_new_table_table(con, df)
#' }
#'
#' @export
insert_new_table_table <- function(con, df, schema = "platform") {
  sql_function_call(con, "insert_new_table", as.list(df), schema)
}

#' Insert a new dimension for a table
#'
#' @description
#' Inserts a new dimension into the table_dimensions table. If the dimension
#' already exists for this table, the function will not insert a duplicate
#' and will return 0.
#'
#' @param con Database connection object
#' @param df A data frame with one row containing the following columns:
#'   * table_id (integer): ID of the table this dimension belongs to
#'   * dimension (character): name of the dimension
#'   * is_time (logical): whether this is a time dimension
#' @param schema Character string specifying the database schema. Defaults to "platform"
#'
#' @return A data frame with one column 'count' indicating number of rows inserted
#'         (1 for success, 0 if dimension already exists for this table)
#'
#' @examples
#' \dontrun{
#' df <- data.frame(
#'   table_id = 1,
#'   dimension = "time",
#'   is_time = TRUE
#' )
#' insert_new_table_dimensions(con, df)
#' }
#'
#' @export
insert_new_table_dimensions <- function(con, df, schema = "platform") {
  sql_function_call(con, "insert_new_table_dimensions", as.list(df), schema)
}

#' Insert a new dimension level
#'
#' @description
#' Inserts a new level into the dimension_levels table. If the level value
#' already exists for this dimension, the function will not insert a duplicate
#' and will return 0.
#'
#' @param con Database connection object
#' @param df A data frame with one row containing the following columns:
#'   * tab_dim_id (integer): ID of the table dimension this level belongs to
#'   * level_value (character): code or value for this level
#'   * level_text (character): descriptive text for this level (can be NULL)
#' @param schema Character string specifying the database schema. Defaults to "platform"
#'
#' @return A data frame with one column 'count' indicating number of rows inserted
#'         (1 for success, 0 if level value already exists for this dimension)
#'
#' @examples
#' \dontrun{
#' df <- data.frame(
#'   tab_dim_id = 1,
#'   level_value = "SI",
#'   level_text = "Slovenia"
#' )
#' insert_new_dimension_levels(con, df)
#' }
#'
#' @export
insert_new_dimension_levels <- function(con, df, schema = "platform") {
  sql_function_call(con, "insert_new_dimension_levels", as.list(df), schema)
}


#' Insert a new unit
#'
#' @description
#' Inserts a new unit into the unit table. If a unit with the same name
#' already exists, the function will not insert a duplicate and will return 0.
#'
#' @param con Database connection object
#' @param df A data frame with one row containing the following columns:
#'   * name (character): Name of the unit
#' @param schema Character string specifying the database schema. Defaults to "platform"
#'
#' @return A data frame with one column 'count' indicating number of rows inserted
#'         (1 for success, 0 if unit with same name already exists)
#'
#' @examples
#' \dontrun{
#' df <- data.frame(
#'   name = "meters"
#' )
#' insert_new_unit(con, df)
#' }
#'
#' @export
insert_new_unit <- function(con, df, schema = "platform") {
  sql_function_call(con, "insert_new_unit", as.list(df), schema)
}

#' Insert a new series
#'
#' @description
#' Inserts a new series into the series table. If a series with the same code
#' already exists for the same table, the function will not insert a duplicate
#' and will return 0.
#'
#' @param con Database connection object
#' @param df A data frame with one row containing the following columns:
#'   * table_id (integer): ID of the table this series belongs to
#'   * name_long (character): Long name/description of the series
#'   * unit_id (integer): ID of the unit for this series
#'   * code (character): Unique code within the table
#'   * interval_id (character): Frequency identifier (e.g., "M" for monthly, "A" for annual)
#' @param schema Character string specifying the database schema. Defaults to "platform"
#'
#' @return A data frame with one column 'count' indicating number of rows inserted
#'         (1 for success, 0 if series with same code already exists for this table)
#'
#' @examples
#' \dontrun{
#' df <- data.frame(
#'   table_id = 1,
#'   name_long = "Monthly GDP",
#'   unit_id = 1,
#'   code = "GDP_M",
#'   interval_id = "M"
#' )
#' insert_new_series(con, df)
#' }
#'
#' @export
insert_new_series <- function(con, df, schema = "platform") {
  sql_function_call(con, "insert_new_series", as.list(df), schema)
}

#' Insert a new series level
#'
#' @description
#' Inserts a new series level into the series_levels table. If the combination
#' of series_id and tab_dim_id already exists, the function will not insert
#' a duplicate and will return 0. The level_value must exist in the corresponding
#' dimension_levels table.
#'
#' @param con Database connection object
#' @param df A data frame with one row containing the following columns:
#'   * series_id (integer): ID of the series
#'   * tab_dim_id (integer): ID of the table dimension
#'   * level_value (character): Value that must exist in dimension_levels
#' @param schema Character string specifying the database schema. Defaults to "platform"
#'
#' @return A data frame with one column 'count' indicating number of rows inserted
#'         (1 for success, 0 if combination already exists)
#'
#' @examples
#' \dontrun{
#' df <- data.frame(
#'   series_id = 1,
#'   tab_dim_id = 1,
#'   level_value = "SI"
#' )
#' insert_new_series_levels(con, df)
#' }
#'
#' @export
insert_new_series_levels <- function(con, df, schema = "platform") {
  sql_function_call(con, "insert_new_series_levels", as.list(df), schema)
}




#' Insert a new source
#'
#' @description
#' Inserts a new data source into the source table. Sources must have unique
#' IDs and names. The name cannot contain dashes.
#'
#' @param con Database connection object
#' @param df A data frame with one row containing the following columns:
#'   * id (integer): Source identifier (primary key)
#'   * name (character): Short name of the source, must be unique and cannot contain dashes
#'   * name_long (character, optional): Full name of the source
#'   * url (character, optional): URL of the source
#' @param schema Character string specifying the database schema. Defaults to "platform"
#'
#' @return A data frame with one column 'count' indicating number of rows inserted
#'         (1 for success, 0 if source with same id or name already exists)
#'
#' @examples
#' \dontrun{
#' df <- data.frame(
#'   id = 1,
#'   name = "SURS",
#'   name_long = "Statistical Office",
#'   url = "http://www.stat.si"
#' )
#' insert_new_source(con, df)
#' }
#'
#' @export
insert_new_source <- function(con, df, schema = "platform") {
  sql_function_call(con, "insert_new_source", as.list(df), schema)
}

#' Insert a new category
#'
#' @description
#' Inserts a new category into the category table. Categories are unique per source,
#' identified by both id and name.
#'
#' @param con Database connection object
#' @param df A data frame with one row containing the following columns:
#'   * id (integer): Category identifier (unique within source_id)
#'   * name (character): Category name (unique within source_id)
#'   * source_id (integer): ID of the source this category belongs to
#' @param schema Character string specifying the database schema. Defaults to "platform"
#'
#' @return A data frame with one column 'count' indicating number of rows inserted
#'         (1 for success, 0 if category already exists for this source)
#'
#' @examples
#' \dontrun{
#' df <- data.frame(
#'   id = 1,
#'   name = "Economic Statistics",
#'   source_id = 1
#' )
#' insert_new_category(con, df)
#' }
#'
#' @export
insert_new_category <- function(con, df, schema = "platform") {
  sql_function_call(con, "insert_new_category", as.list(df), schema)
}


#' Insert a new category relationship
#'
#' @description
#' Creates a parent-child relationship between two categories within the same source.
#' The relationship is defined by specifying which category is the child (id) and
#' which is the parent (parent_id).
#'
#' @param con Database connection object
#' @param df A data frame with one row containing the following columns:
#'   * id (integer): ID of the child category
#'   * parent_id (integer): ID of the parent category
#'   * source_id (integer): ID of the source these categories belong to
#' @param schema Character string specifying the database schema. Defaults to "platform"
#'
#' @return A data frame with one column 'count' indicating number of rows inserted
#'         (1 for success, 0 if relationship already exists)
#'
#' @examples
#' \dontrun{
#' df <- data.frame(
#'   id = 2,         # child category
#'   parent_id = 1,  # parent category
#'   source_id = 1
#' )
#' insert_new_category_relationship(con, df)
#' }
#'
#' @export
insert_new_category_relationship <- function(con, df, schema = "platform") {
  sql_function_call(con, "insert_new_category_relationship", as.list(df), schema)
}

#' Insert a new category-table link
#'
#' @description
#' Links a table to a category within the same source. A table can be linked
#' to multiple categories.
#'
#' @param con Database connection object
#' @param df A data frame with one row containing the following columns:
#'   * category_id (integer): ID of the category
#'   * table_id (integer): ID of the table
#'   * source_id (integer): ID of the source these both belong to
#' @param schema Character string specifying the database schema. Defaults to "platform"
#'
#' @return A data frame with one column 'count' indicating number of rows inserted
#'         (1 for success, 0 if link already exists)
#'
#' @examples
#' \dontrun{
#' df <- data.frame(
#'   category_id = 1,
#'   table_id = 1,
#'   source_id = 1
#' )
#' insert_new_category_table(con, df)
#' }
#'
#' @export
insert_new_category_table <- function(con, df, schema = "platform") {
  sql_function_call(con, "insert_new_category_table", as.list(df), schema)
}



#' Insert new data for a table i.e. a vintage
#'
#' When new data for a table (in SURS speak 'matrix") is added, these are new
#' vintages. This function adds a set of new vintages and their corresponding
#' data points and flags to the database, by calling the respective SQL functions
#' for each of these tables.
#'
#' @inheritParams common_parameters
#'
#' @return list of tables with counts for each inserted row.
#' @export
#'
#' @examples
#' \dontrun{
#' purrr::walk(master_list_surs$code, ~insert_new_data(.x, con))
#' }
insert_new_data <- function(code_no, con, schema = "platform") {
  res <- list()
  res[[1]] <- sql_function_call(con,
                                "insert_new_vintage",
                                unname(as.list(prepare_vintage_table(code_no ,con))),
                                schema = schema)
  print(paste(sum(res[[1]]), "new rows inserted into the vintage table"))
  tryCatch(
    {insert_data_points(code_no, con, schema = schema)},
    error = function(cond){
      message(paste("The data was not inserted for SURS table", code_no))
      message("Here's the original error message:")
      message(conditionMessage(cond))
      # Choose a return value in case of error
      NA
    }
  )

}

#' Insert a new vintage
#'
#' @description
#' Creates a new vintage (version) of a series with a specific publication timestamp.
#' Each series can have multiple vintages with different timestamps.
#'
#' @param con Database connection object
#' @param df A data frame with one row containing the following columns:
#'   * series_id (integer): ID of the series this vintage belongs to
#'   * published (POSIXct): Timestamp when this vintage was published
#' @param schema Character string specifying the database schema. Defaults to "platform"
#'
#' @return A data frame with one column 'count' indicating number of rows inserted
#'         (1 for success, 0 if vintage with same timestamp already exists for this series)
#'
#' @examples
#' \dontrun{
#' df <- data.frame(
#'   series_id = 1,
#'   published = as.POSIXct("2024-01-01 10:00:00")
#' )
#' insert_new_vintage(con, df)
#' }
#'
#' @export
insert_new_vintage <- function(con, df, schema = "platform") {
  sql_function_call(con, "insert_new_vintage", as.list(df), schema)
}


#' Insert data points into database
#'
#' Generic function to insert prepared data points into the database.
#' Works with data prepared by SURS-specific or other preparation functions.
#'
#' @param prep_data A prepared data object from e.g. prepare_surs_data_for_insert
#' @param con Database connection
#' @param schema Schema name
#'
#' @return A data frame with insertion counts
#' @export
insert_prepared_data_points <- function(prep_data, con, schema = "platform") {
  # Apply your current encoding fix
  prep_data$data <- ensure_colnames_utf8(prep_data$data)
  # Try to see what PostgreSQL sees
  tryCatch({
    # Create a small sample to test the encoding
    sample_data <- head(prep_data$data, 5)
    DBI::dbWriteTable(con, "tmp_encoding_test", sample_data, temporary = TRUE)
    message("\n=== PostgreSQL Column Names ===")
    cols <- DBI::dbGetQuery(con, "SELECT column_name FROM information_schema.columns WHERE table_name = 'tmp_encoding_test'")
    message(paste(cols$column_name, collapse = ", "))
    DBI::dbExecute(con, "DROP TABLE IF EXISTS tmp_encoding_test")
  }, error = function(e) {
    message("Error testing with PostgreSQL: ", e$message)
  })

  # 1. Create temp table
  DBI::dbWriteTable(con, "tmp_prepared_data", prep_data$data, temporary = TRUE, overwrite = TRUE)
  on.exit(DBI::dbExecute(con, "DROP TABLE IF EXISTS tmp_prepared_data"))

  # Debug - check data got loaded
  message("Data loaded into tmp_prepared_data. Sample rows:")
  print(head(DBI::dbGetQuery(con, "SELECT * FROM tmp_prepared_data LIMIT 5")))

  # 2. Add series_id column
  DBI::dbExecute(con, "ALTER TABLE tmp_prepared_data ADD COLUMN series_id integer")
  DBI::dbExecute(con, "ALTER TABLE tmp_prepared_data ADD COLUMN vintage_id integer")

  # 3. Match dimension values with series
  dimension_names <- prep_data$dimension_names
  dimension_ids <- prep_data$dimension_ids

  message("Matching dimensions:")
  for(i in seq_along(dimension_names)) {
    message("  - ", dimension_names[i], " (ID: ", dimension_ids[i], ")")
  }

  # 3b. Update series IDs
  # Create EXISTS subqueries for each dimension
  # Create EXISTS clauses without using lapply
  # Create EXISTS clauses without using lapply
  exists_clauses <- vector("list", length(dimension_names))

  for (i in seq_along(dimension_names)) {
    dim_name <- dimension_names[i]
    dim_id <- dimension_ids[i]

    # Get column names from data frame
    col_names <- names(prep_data$data)

    # This is how pxR transforms names
    px_transformed_name <- make.names(dim_name)

        # Check for match
    match_found <- FALSE
    matched_col <- NULL

    for (col in col_names) {
      if (col == px_transformed_name) {
        matched_col <- col
        match_found <- TRUE
        break
      }
    }

    if (!match_found) {
      stop("Column not found for dimension: ", dim_name,
           "\nExpected column name: ", px_transformed_name,
           "\nAvailable columns: ", paste(col_names, collapse=", "))
    }

    message("  - Matched dimension: ", dim_name, " -> column: ", matched_col)

    # Create the EXISTS clause
    exists_clauses[[i]] <- sprintf(
      "EXISTS (
      SELECT 1 FROM %s.series_levels sl%d
      WHERE sl%d.series_id = s.id
      AND sl%d.tab_dim_id = %d
      AND tmp_prepared_data.\"%s\" = sl%d.level_value
    )",
      schema, i, i, i, dim_id, matched_col, i
    )
  }
  # Join all EXISTS clauses
  exists_conditions <- paste(exists_clauses, collapse = " AND ")

  # Build the final query
  update_query <- sprintf(
    "UPDATE tmp_prepared_data
   SET series_id = s.id
   FROM %s.series s
   WHERE s.table_id = %d
   AND %s",
    schema, prep_data$table_id, exists_conditions
  )

  # 3c. Update vintage IDs
  vintage_query <- sprintf(
    "UPDATE tmp_prepared_data
     SET vintage_id = v.id
     FROM (
       SELECT DISTINCT ON (series_id) id, series_id
       FROM %s.vintage
       ORDER BY series_id, published DESC
     ) v
     WHERE tmp_prepared_data.series_id = v.series_id",
    schema
  )

  # 4. Execute the updates
  rows_updated <- DBI::dbExecute(con, update_query)
  message("Updated series_id for ", rows_updated, " rows")

  rows_updated <- DBI::dbExecute(con, vintage_query)
  message("Updated vintage_id for ", rows_updated, " rows")

  # Debug - check matched data
  message("After matching. Sample rows:")
  print(head(DBI::dbGetQuery(con, "SELECT * FROM tmp_prepared_data LIMIT 5")))

  # Check if any rows have series_id and vintage_id
  matched_count <- DBI::dbGetQuery(con, "SELECT COUNT(*) FROM tmp_prepared_data WHERE series_id IS NOT NULL AND vintage_id IS NOT NULL")
  message("Rows with both series_id and vintage_id: ", matched_count[[1]])

  # 5. Insert data into permanent tables
  # 5a. Insert periods
  if ("interval_id" %in% colnames(prep_data$data)) {
    # Multi-interval case (Eurostat)
    periods_query <- sprintf(
      "INSERT INTO %s.period (id, interval_id)
      SELECT DISTINCT time, interval_id FROM tmp_prepared_data
      ON CONFLICT DO NOTHING",
      schema
    )
  } else {
    # Single interval case (SURS, etc.)
    periods_query <- sprintf(
      "INSERT INTO %s.period (id, interval_id)
     SELECT DISTINCT time, '%s' FROM tmp_prepared_data
     ON CONFLICT DO NOTHING",
      schema, prep_data$interval_id
    )
  }



  # 5b. Insert data points
  datapoints_query <- sprintf(
    "INSERT INTO %s.data_points (vintage_id, period_id, value)
     SELECT vintage_id, time, value FROM tmp_prepared_data
     WHERE vintage_id IS NOT NULL
     ON CONFLICT DO NOTHING",
    schema
  )

  # 5c. Insert flags
  flags_query <- sprintf(
    "INSERT INTO %s.flag_datapoint (vintage_id, period_id, flag_id)
     SELECT vintage_id, time, flag FROM tmp_prepared_data
     WHERE vintage_id IS NOT NULL AND flag <> ''
     ON CONFLICT DO NOTHING",
    schema
  )

  # 6. Execute inserts and track results
  periods_inserted <- DBI::dbExecute(con, periods_query)
  datapoints_inserted <- DBI::dbExecute(con, datapoints_query)
  flags_inserted <- DBI::dbExecute(con, flags_query)

  # 7. Create result
  result <- data.frame(
    periods_inserted = periods_inserted,
    datapoints_inserted = datapoints_inserted,
    flags_inserted = flags_inserted
  )

  # 8. Display results
  message("Inserted ", periods_inserted, " new periods")
  message("Inserted ", datapoints_inserted, " new data points")
  message("Inserted ", flags_inserted, " new flags")

  invisible(result)
}

#' Append data points to a series' latest vintage
#'
#' Inserts data points into the most recent vintage of each series instead of
#' creating a new vintage. Intended for sources that only ever add new periods
#' and never revise old ones (e.g. daily goriva.si prices), where keeping a
#' full vintage per run would duplicate the whole history every day.
#'
#' For each row, the SQL function \code{append_data_point}:
#' \itemize{
#'   \item inserts the period into \code{period} if it does not exist yet,
#'   using the series' own \code{interval_id};
#'   \item creates a vintage with \code{published} if the series has none yet;
#'   \item inserts the value into the latest vintage, skipping it if that
#'   vintage already has a value for the period (existing values are never
#'   overwritten).
#' }
#'
#' Appended vintages keep \code{NULL} hashes, so \code{\link{vintage_cleanup}}
#' must not be run on series maintained with this function.
#'
#' @param con connection to the database
#' @param df data frame with columns \code{series_id} (integer),
#'   \code{period_id} (character, e.g. \code{"2026-12-15"}), \code{value}
#'   (numeric) and \code{published} (POSIXct; only used when a series has no
#'   vintage yet)
#' @param schema schema name, defaults to "platform"
#'
#' @return data frame with one row, count = number of data points inserted
#' @export
append_data_points <- function(con, df, schema = "platform") {
  required <- c("series_id", "period_id", "value", "published")
  missing <- setdiff(required, names(df))
  if (length(missing) > 0) {
    stop("append_data_points: missing columns: ",
         paste(missing, collapse = ", "), call. = FALSE)
  }
  s <- DBI::dbQuoteIdentifier(con, schema)
  DBI::dbWriteTable(con, "tmp_append", df[required], temporary = TRUE, overwrite = TRUE)
  DBI::dbExecute(con, "ANALYZE tmp_append")
  on.exit(DBI::dbExecute(con, "DROP TABLE IF EXISTS tmp_append"), add = TRUE)

  DBI::dbExecute(con, sprintf(
    "INSERT INTO %1$s.period (id, interval_id)
     SELECT DISTINCT t.period_id, s.interval_id
       FROM tmp_append t JOIN %1$s.series s ON s.id = t.series_id
     ON CONFLICT DO NOTHING", s))

  DBI::dbExecute(con, sprintf(
    "INSERT INTO %1$s.vintage (series_id, published)
     SELECT DISTINCT ON (t.series_id) t.series_id, t.published
       FROM tmp_append t
      WHERE NOT EXISTS (SELECT 1 FROM %1$s.vintage v WHERE v.series_id = t.series_id)
      ORDER BY t.series_id", s))

  n <- DBI::dbExecute(con, sprintf(
    "WITH lv AS (
       SELECT DISTINCT ON (v.series_id) v.series_id, v.id
         FROM %1$s.vintage v
        WHERE v.series_id IN (SELECT DISTINCT series_id FROM tmp_append)
        ORDER BY v.series_id, v.published DESC)
     INSERT INTO %1$s.data_points (vintage_id, period_id, value)
     SELECT lv.id, t.period_id, t.value
       FROM tmp_append t
       JOIN lv ON lv.series_id = t.series_id
     ON CONFLICT DO NOTHING", s))

  data.frame(count = n)
}


#' Refresh the latest-data-points materialized views
#'
#' Refreshes `mat_latest_data_points` (all non-daily series) and/or
#' `mat_latest_data_points_daily` (series with `interval_id = 'D'`). Call it
#' at the end of a runner, only if the run inserted new data, and refresh only
#' the view(s) that match the intervals the runner imports.
#'
#' The daily view is refreshed with `CONCURRENTLY`, so readers (e.g. Power
#' Query users) are not blocked while it rebuilds. This relies on the unique
#' index on `(series_code, period_id)`. The main view is refreshed normally,
#' which blocks reads until the refresh finishes.
#'
#' Refreshing the main view does **not** refresh the materialized views built
#' on top of it (`mat_annual_yoy`, `mat_quarterly_yoy`, `mat_kumulative`).
#'
#' The connecting role must own the views (PostgreSQL requires ownership to
#' refresh a materialized view).
#'
#' @param con A DBI connection to the platform database.
#' @param main Logical. Refresh `mat_latest_data_points`? Default `TRUE`.
#' @param daily Logical. Refresh `mat_latest_data_points_daily`? Default
#'   `FALSE`.
#' @param schema Schema holding the views. Default `"views"`.
#'
#' @return `NULL`, invisibly. Called for its side effect. Errors from the
#'   database are not caught.
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # monthly/quarterly/annual sources (SURS, BS, Eurostat, ...)
#' refresh_latest_views(con)
#'
#' # daily-only sources (ICE, GORIVA)
#' refresh_latest_views(con, main = FALSE, daily = TRUE)
#'
#' # mixed sources (Bloomberg yields: daily + monthly averages)
#' refresh_latest_views(con, main = TRUE, daily = TRUE)
#' }
refresh_latest_views <- function(con, main = TRUE, daily = FALSE, schema = "views") {
  stopifnot(is.logical(main), length(main) == 1L, !is.na(main),
            is.logical(daily), length(daily) == 1L, !is.na(daily),
            main || daily)
  if (main)
    DBI::dbExecute(con, sprintf("REFRESH MATERIALIZED VIEW %s.mat_latest_data_points",
                                DBI::dbQuoteIdentifier(con, schema)))
  if (daily)
    DBI::dbExecute(con, sprintf("REFRESH MATERIALIZED VIEW CONCURRENTLY %s.mat_latest_data_points_daily",
                                DBI::dbQuoteIdentifier(con, schema)))
  invisible(NULL)
}
