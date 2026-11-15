#' Plan a BART trip that arrives by a specified time
#' 
#' @param orig The origin station abbreviation, such as `"MLBR"`.
#' @param dest The destination station abbreviation.
#' @param arrive_by The latest arrival time, such as `"8:45am"`.
#' @param date The trip date in `"mm/dd/yyy"` format.
#' @param key A BART API key. Defaults to BART's public key.
#' @returns A one-row data frame with origin and destination abbreviations, departure and arrival date-times in Pacific time, trip duration in minutes, adult Clipper fare in dollars, and the number of transfers.
#' @examples
#' \dontrun{
#' bart_trip("MLBR")
#' }
#' @export
bart_trip <- function(orig, dest = "DBRK", arrive_by = "8:45am", date = "11/18/2026", key = "MW9S-E7SL-26DU-VV8V") {
  if (!is.character(orig) || length(orig) != 1L || is.na(orig)) {
    stop("orig must be a single string", call. = FALSE)
  }
  if (orig == dest) {
    stop("orig and dest must be different stations", call. = FALSE)
  }
  bart_data <- httr2::request("https://api.bart.gov/api/sched.aspx") |>
    httr2::req_url_query(
      cmd = "arrive",
      orig = orig,
      dest = dest,
      date = date,
      time = arrive_by,
      b = 0,
      a = 0,
      key = key,
      json = "y"
    ) |>
    httr2::req_perform() |>
    httr2::resp_body_json()

trip <- bart_data$root$schedule$request$trip
  
depart <- paste(trip[["@origTimeDate"]], trip[["@origTimeMin"]])
arrive <- paste(trip[["@destTimeDate"]], trip[["@destTimeMin"]])

data.frame(
  orig = trip[["@origin"]],
  dest = trip[["@destination"]],
  depart = lubridate::mdy_hm(depart, tz = "America/Los_Angeles"),
  arrive = lubridate::mdy_hm(arrive, tz = "America/Los_Angeles"),
  minutes = as.numeric(trip[["@tripTime"]]),
  fare = as.numeric(trip[["@fare"]]),
  transfers = length(trip$leg) - 1L
)
  
}