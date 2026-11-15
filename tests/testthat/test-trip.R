test_that("bart_trip returns one row with the expected columns", {
  trip <- bart_trip("MLBR")

  expect_equal(nrow(trip), 1L)
  expect_named(trip, c(
    "orig", "dest", "depart", "arrive", "minutes", "fare", "transfers"
  ))
})


test_that("bart_trip arrives by the requested time and reports the correct duration", {
  trip <- bart_trip("MLBR")
  deadline <- lubridate::mdy_hm(
    "11/18/2026 08:45 AM",
    tz = "America/Los_Angeles"
  )

  expect_true(trip$arrive <= deadline)
  expect_equal(
    trip$minutes, 
    as.numeric(difftime(trip$arrive, trip$depart, units = "mins"))
  )
})

test_that("bart_trip counts transfers for direct and connecting trips", {
  millbrae <- bart_trip("MLBR")
  dublin <- bart_trip("DUBL")

  expect_equal(millbrae$transfers, 0L)
  expect_gt(dublin$transfers, 0L)
})

test_that("bart_trip rejects multiple origin stations", {
  expect_error(
    bart_trip(c("MLBR", "DUBL")),
    "orig must be a single string"
  )
})

test_that("bart_trip rejects and unknown station", {
  expect_error(bart_trip("XXXX"), "400")
})

test_that("bart_trip rejects trips to the same station", {
  expect_error(
    bart_trip("DBRK"),
    "orig and dest must be different stations"
  )
})