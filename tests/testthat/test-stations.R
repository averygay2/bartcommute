test_that("bart_stations returns the expected columns and numeric coordinates", {
  stations <- bart_stations()

  expect_named(stations, c("abbr", "name", "city", "county", "lat", "lon"))
  expect_true(is.numeric(stations$lat))
  expect_true(is.numeric(stations$lon))
})
