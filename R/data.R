#' Morning BART commutes to Downtown Berkeley
#' 
#' One scheduled trip per origin station, arriving by 8:45am pacific time on November 18, 2026. Downtown Berkeley is excluded as an origin because it is the destination.
#' 
#' @format A data frame with 49 rows and 12 columns:
#' \describe{
#' \item{abbr}{Origin station abbreviation.}
#' \item{name}{Origin station name.}
#' \item{city}{City of the origin station.}
#' \item{county}{County of the origin station.}
#' \item{lat}{Origin station latitude in decimal degrees.}
#' \item{lon}{Origin station longitude in decimal degrees.}
#' \item{dest}{Destination station abbreviation.}
#' \item{depart}{Scheduled departure date and time in Pacific time.}
#' \item{arrive}{Scheduled arrival date and time in Pacific time.}
#' \item{minutes}{Scheduled trip duration in minutes.}
#' \item{fare}{One-way adult Clipper fare in US dollars.}
#' \item{transfers}{Number of train changes.}
#' }
#' @source BART API station and schedule data, retrieved on November 14, 2026.
"commutes"