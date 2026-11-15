devtools::load_all()

stations <- bart_stations()
origins <- stations$abbr[stations$abbr != "DBRK"]

trips <- lapply(origins, bart_trip) |>
  dplyr::bind_rows()

commutes <- merge(stations, trips, by.x = "abbr", by.y = "orig")

usethis::use_data(commutes, overwrite = TRUE)
