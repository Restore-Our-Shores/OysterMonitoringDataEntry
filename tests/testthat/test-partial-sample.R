test_that("a sample with three shells stages and passes linked submission validation", {
  shiny::testServer(mod_measured_server, args = list(id = "measured"), {
    session$setInputs(module_number = "M1", transect_point = "W", transect_point_number = 7, total_oysters = 3,
      mortality_boxes = NA_real_, oysters_through_unit = NA_real_, bridging_within_unit = NA_real_,
      volume_gallons = NA_real_, anoxic_shell_percent = NA_real_, fouling_load = "", notes = "First note; second note")
    session$setInputs(shell_height_mm = 99, shell_height_uncertain = TRUE, add_measurement = 1)
    session$setInputs(clear_measurements = 1)
    session$setInputs(shell_height_mm = 21, shell_height_uncertain = FALSE, add_measurement = 2)
    session$setInputs(shell_height_mm = 90, shell_height_uncertain = TRUE, add_measurement = 3)
    session$setInputs(undo_measurement = 1)
    session$setInputs(shell_height_mm = 22, shell_height_uncertain = TRUE, add_measurement = 4)
    expect_match(output$measurements_table, "22.0*", fixed = TRUE)
    session$setInputs(shell_height_mm = 23, shell_height_uncertain = FALSE, add_measurement = 5)
    session$setInputs(add_sample = 1)
    expect_equal(nrow(samples()), 1)
    expect_identical(measurements()$oyster_number, 1:3)
    expect_equal(measurements()$shell_height_mm, 21:23)
    expect_identical(measurements()$shell_height_uncertain, c(FALSE, TRUE, FALSE))
    expect_equal(samples()$transect_point_number, 7)
    expect_identical(samples()$transect_point, "W")
    expect_identical(samples()$notes, "First note; second note")
    tables <- fixture_tables()
    attach <- function(x) {
      x$event_id <- tables$Events$event_id
      x$submitted_at <- tables$Events$submitted_at
      x
    }
    tables$Oyster_Samples <- attach(samples())
    tables$Oyster_Measurements <- attach(measurements())
    tables$Species_Observations <- attach(species())
    expect_silent(validate_submission(tables))
    payload <- stats::setNames(tables, names(fixture_payload()))
    path <- tempfile(fileext = ".xlsx")
    write_event_workbook(prepare_exports(payload), path)
    exported <- readxl::read_xlsx(path, sheet = "Oyster_Measurements")
    expect_equal(exported$shell_height_mm, 21:23)
    expect_identical(exported$shell_height_uncertain, c(FALSE, TRUE, FALSE))
    tables$Oyster_Measurements$oyster_number[3] <- 2L
    expect_error(validate_submission(tables), "consecutive whole numbers")
  })
})
