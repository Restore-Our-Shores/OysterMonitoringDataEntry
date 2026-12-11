test_that("invalid and fractional counts are rejected without truncation", {
  p <- fixture_payload()
  obs <- as.list(p$visual_observations)
  obs$live_oysters_count <- 9.5
  expect_match(paste(validate_observation(obs)$errors, collapse = " "), "whole numbers")
  obs$live_oysters_count <- Inf
  expect_gt(length(validate_observation(obs)$errors), 0)
  event <- as.list(p$event); event$salinity_ppt <- 100
  expect_match(paste(validate_event(event), collapse = " "), "Salinity")
  event$monitoring_time <- "25:10"
  expect_match(paste(validate_event(event), collapse = " "), "Time")
  sample <- as.list(empty_oyster_samples()[1, ]); sample$module_number <- "M1"; sample$transect_point <- "W"
  sample$site_name <- "Test reef"
  sample$transect_point_number <- 4
  expect_match(paste(validate_oyster_sample(sample, rep(25, 50)), collapse = " "), "Total oysters")
  sample$total_oysters <- 50
  expect_length(validate_oyster_sample(sample, rep(25, 50)), 0)
  sample$total_oysters <- 3
  expect_length(validate_oyster_sample(sample, c(20, 21, 22)), 0)
  sample$module_type <- "invalid"
  expect_match(validate_oyster_sample(sample, c(20, 21, 22)), "module type")
  sample$module_type <- ""
  expect_gt(length(validate_oyster_sample(sample, numeric())), 0)
  expect_gt(length(validate_oyster_sample(sample, rep(25, 51))), 0)
  expect_gt(length(validate_oyster_sample(sample, rep(25, 4))), 0)
  expect_gt(length(validate_oyster_sample(sample, c(Inf, rep(25, 49)))), 0)
})

test_that("entry requires a whole transect point number and a separate reef position", {
  obs <- list(site_name = "Test reef", module_number = "M1", transect_point = "T", transect_point_number = 0)
  expect_length(validate_location(obs), 0)
  for (number in c(NA_real_, 2.5, -1, Inf)) {
    obs$transect_point_number <- number
    expect_match(validate_location(obs), "nonnegative whole number")
  }
  obs$transect_point_number <- 12
  obs$transect_point <- ""
  expect_match(validate_location(obs), "reef position")
})

test_that("visual records accept blank module type and validate selected types", {
  obs <- as.list(fixture_payload()$visual_observations)
  for (type in c("bags", "gabion", "corral", "other")) {
    obs$module_type <- type
    expect_length(validate_observation(obs)$errors, 0)
  }
  obs$module_type <- "invalid"
  expect_match(validate_observation(obs)$errors, "module type")
  obs$module_type <- ""
  expect_length(validate_observation(obs)$errors, 0)
  obs$reef_type <- "Corral"
  expect_length(validate_observation(obs)$errors, 0)
})

test_that("submission validation enforces event relationships and UUIDs", {
  tables <- fixture_tables()
  expect_silent(validate_submission(tables))
  tables$Visual_Observations$event_id <- new_uuid()
  expect_error(validate_submission(tables), "do not match")
  tables <- fixture_tables(); tables$Events$event_id <- "../../outside"
  expect_error(validate_submission(tables), "Invalid monitoring event ID")
})
