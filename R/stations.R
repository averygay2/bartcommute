#' Get a list of BART stations
#' 
#' @param key A BART API key. Defaults to BART's public key.
#' @returns A data frame with one row per station and columns `abbr`, `name`, `city`, `county`, `lat`, and `lon`. Coordinates are numeric and measued in decimal degrees.
#' @examples
#' \dontrun{
#' bart_stations()
#' }
#' @export

bart_stations <- function(key="MW9S-E7SL-26DU-VV8V"){
  station_data <- httr2::request("https://api.bart.gov/api/stn.aspx") |>
    httr2::req_url_query(cmd = "stns", key = key, json = "y") |>
    httr2::req_perform() |>
    httr2::resp_body_json(simplifyVector=TRUE)

  station <- station_data$root$stations$station
  
  
  data.frame(
  abbr = station$abbr,
  name = station$name,
  city = station$city,
  county = station$county,
  lat = as.numeric(station$gtfs_latitude),
  lon = as.numeric(station$gtfs_longitude)
)
}