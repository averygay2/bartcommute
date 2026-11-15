# bartcommute
Avery Gay

<!--
About this file
&#10;This file renders to README.md, your repo's front page on GitHub. Render it
with the Preview button (or `quarto render project.qmd`), then commit and
push project.qmd, README.md, and man/figures/ (your plots). Change `title`
to your package's name, and leave the rest of the YAML as it is.
&#10;Fill in the five sections below as Part 5 of the assignment describes.
Give each plot's chunk a `fig-cap`: it becomes the plot's alt text.
&#10;The setup chunk loads your package with load_all(), so the README uses
your latest code. Load your other packages there too.
&#10;The README must render without the API: offline, and without a key. Your
analysis uses the data set you stored in Part 3. For anything that calls
the API, and for test() and check(), run it at the console, show the code
with `eval: false`, and paste the output below it in a plain code block:
&#10;
    ::: {.cell}
    &#10;    ```{.r .cell-code}
    your_function("input")
    ```
    :::
&#10;
    ```
    [the output you got at the console]
    ```
&#10;Never put an API key in this file. Comments like this one don't show up
on GitHub.
-->

## Overview

`bartcommute` uses the BART API to look up stations and plan trips. I
built it to find out which stations I could live near and still get to a
9am class at Berkeley, and how much five round trips would cost each
week.

## Installation

``` r
remotes::install_github("berkeley-stat133/Project5-AveryGay")
```

The repository is currently private, so installation requires GitHub
access to it. The functions use BART’s public API key by default.

## Usage

`bart_stations()` returns one row per BART station. `bart_trip()` plans
a trip that arrives by a specified time and returns the departure,
arrival, fare, and number of transfers. Here’s an example from Millbrae
to Downtown Berkeley.

``` r
library(bartcommute)
head(bart_stations(), 3)
bart_trip("MLBR")
```

    > head(bart_stations(), 3)
      abbr                         name          city       county      lat       lon
    1 12TH 12th St./Oakland City Center       Oakland      alameda 37.80377 -122.2715
    2 16TH             16th St./Mission San Francisco sanfrancisco 37.76506 -122.4197
    3 19TH             19th St./Oakland       Oakland      alameda 37.80835 -122.2686
    > bart_trip("MLBR")
      orig dest              depart              arrive minutes fare transfers
    1 MLBR DBRK 2026-11-18 07:31:00 2026-11-18 08:31:00      60 6.95         0

``` r
head(bartcommute::commutes, 3)
```

      abbr                         name          city       county      lat
    1 12TH 12th St./Oakland City Center       Oakland      alameda 37.80377
    2 16TH             16th St./Mission San Francisco sanfrancisco 37.76506
    3 19TH             19th St./Oakland       Oakland      alameda 37.80835
            lon dest              depart              arrive minutes fare transfers
    1 -122.2715 DBRK 2026-11-18 08:32:00 2026-11-18 08:43:00      11 2.55         0
    2 -122.4197 DBRK 2026-11-18 08:13:00 2026-11-18 08:43:00      30 5.45         1
    3 -122.2686 DBRK 2026-11-18 08:34:00 2026-11-18 08:43:00       9 2.55         0

## Analysis

### Which BART stations could I live near and still make a 9am class at Berkeley, and how much would the commute cost each week?

I used trips scheduled to arrive at Downtown Berkeley by 8:45am on
November 18, 2026, to allow 15 minutes to get to class.

``` r
commutes <- bartcommute::commutes

commute_map <- sf::st_as_sf(
  commutes,
  coords = c("lon", "lat"),
  crs = 4326
)

ggplot2::ggplot(commute_map) +
  ggplot2::geom_sf(ggplot2::aes(color = minutes), size = 2.5) +
  ggplot2:: scale_color_viridis_c(name = "Minutes") +
  ggplot2::labs(title = "BART commute times to Downtown Berkeley") +
  ggplot2::theme_minimal()
```

![Scheduled BART travel time to Downtown Berkeley on November 18,
2026.](man/figures/README-unnamed-chunk-5-1.png)

``` r
commutes |>
  dplyr::filter(minutes <=30) |>
  dplyr::arrange(minutes) |>
  dplyr::select(Station = name, City = city, Minutes = minutes) |>
  knitr::kable()
```

| Station                           | City          | Minutes |
|:----------------------------------|:--------------|--------:|
| Ashby                             | Berkeley      |       2 |
| North Berkeley                    | Berkeley      |       2 |
| MacArthur                         | Oakland       |       5 |
| El Cerrito Plaza                  | El Cerrito    |       5 |
| 19th St./Oakland                  | Oakland       |       9 |
| El Cerrito del Norte              | El Cerrito    |       9 |
| 12th St./Oakland City Center      | Oakland       |      11 |
| Rockridge                         | Oakland       |      12 |
| Richmond                          | Richmond      |      13 |
| Lake Merritt                      | Oakland       |      14 |
| West Oakland                      | Oakland       |      16 |
| Orinda                            | Orinda        |      18 |
| Fruitvale                         | Oakland       |      19 |
| Coliseum                          | Oakland       |      22 |
| Embarcadero                       | San Francisco |      23 |
| Lafayette                         | Lafayette     |      23 |
| Montgomery St.                    | San Francisco |      24 |
| Powell St.                        | San Francisco |      26 |
| San Leandro                       | San Leandro   |      26 |
| Civic Center/UN Plaza             | San Francisco |      28 |
| Walnut Creek                      | Walnut Creek  |      28 |
| 16th St./Mission                  | San Francisco |      30 |
| Bay Fair                          | San Leandro   |      30 |
| Pleasant Hill/Contra Costa Centre | Walnut Creek  |      30 |

``` r
weekly_commutes <- commutes |>
  dplyr::mutate(weekly_cost = fare * 10)

ggplot2::ggplot(
  weekly_commutes,
  ggplot2::aes(x = minutes, y = weekly_cost, color = factor(transfers))
) +
  ggplot2::geom_point(size = 2.5, alpha = 0.8) +
  ggplot2::labs(
    x = "One-way commute time (minutes)",
    y = "Estimated weekly fare (USD)",
    color = "Transfers"
  ) + 
  ggplot2::theme_minimal()
```

![Estimated weekly BART fare by one-way commute time and number of
transfers.](man/figures/README-unnamed-chunk-7-1.png)

Longer BART commutes generally cost more, but the two airport stations
stand out. The trip from SFO takes 55 minutes and costs an estimated
\$126 per week, while the trip from Oakland International Airport takes
38 minutes and costs \$113.50 per week. Both trips cost more than others
with similar travel times because BART charges an airport fare premium
at both stations. Weekly costs assume five round trips at the same fare
each way.

I’d live near North Berkeley, Ashby, or MacArthur. North Berkeley and
Ashby have the shortest rides in my dataset at two minutes each.
MacArthur gives me an option in Oakland with a five-minute ride at the
same weekly cost. All three are direct trips and cost an estimated
\$25.50 per week for five round trips. One limitation is that the
scheduled trip times only cover station-to-station travel, so my actual
commute would also include getting to the station and walking to class.

## Testing

I tested that `bart_stations()` returns the expected columns with
numeric coordinates and that `bart_trip()` returns one row with the
expected columns. I also checked that the trip arrives by the requested
time and that the reported duration matches the difference between
departure and arrival. For edge cases, I tested a direct trip from
Millbrae and a trip with a transfer from Dublin/Pleasanton. For invalid
inputs, I tested multiple origins and an unknown station. I also wrote a
test for `bart_trip("DBRK")`, which originally returned an HTTP 400
error because Downtown Berkeley was both the origin and the destination.
I updated the function to give a clear error before sending that
request.

``` r
devtools::test()
devtools::check()
```

    > devtools::test()
    Results ══════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Duration: 2.3 s

    [ FAIL 0 | WARN 0 | SKIP 0 | PASS 12 ]

    🌈 Your tests are over the rainbow 🌈
    > devtools::check()
    ── R CMD check results ──────────────────────── bartcommute 0.1.0 ────
    Duration: 9.3s

    0 errors ✔ | 0 warnings ✔ | 0 notes ✔
