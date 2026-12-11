test_that("a sample with three shells stages and passes linked submission validation", {
  shiny::testServer(mod_measured_server, args = list(id = "measured"), {
    expect_false(in_progress())
    session$setInputs(module_type = "bags")
    expect_true(in_progress())
    session$setInputs(fouling_load_algae = "High")
    expect_true(in_progress())
    session$setInputs(site_name = "Test shell site", module_number = "M1", transect_point = "W", transect_point_number = 7, total_oysters = 3,
      mortality_boxes = NA_real_, oysters_through_unit = 10, oysters_through_unit_na = TRUE, bridging_within_unit = NA_real_,
      volume_gallons = NA_real_, anoxic_shell_percent = NA_real_, notes = "First note; second note",
      present_hermit_crabs = TRUE, fouling_load_ivory_barnacles = "Low",
      fouling_load_slipper_shells = "Medium", fouling_load_algae = "High")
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
    expect_identical(samples()$module_type, "bags")
    expect_identical(samples()$oysters_through_unit, NA_real_)
    expect_true(samples()$oysters_through_unit_na)
    expect_identical(samples()$fouling_load, NA_character_)
    expect_identical(samples()$notes, "First note; second note")
    session$setInputs(add_sample = 2)
    expect_equal(nrow(samples()), 1)
    expect_equal(nrow(measurements()), 3)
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
    exported_species <- readxl::read_xlsx(path, sheet = "Species_Observations")
    selected_codes <- c("ivory_barnacles", "slipper_shells", "algae", "bryozoans", "hermit_crabs", "flatworms")
    selected <- exported_species[match(selected_codes, exported_species$species_code), ]
    expect_identical(selected$fouling_load, c("Low", "Medium", "High", NA, NA, NA))
    expect_identical(selected$present, c(TRUE, TRUE, TRUE, FALSE, TRUE, NA))
    legacy <- payload
    legacy$oyster_samples$module_type <- NULL
    legacy$oyster_samples$oysters_through_unit_na <- NULL
    legacy$species_observations$fouling_load <- NULL
    legacy$oyster_samples$fouling_load <- "Medium"
    state <- list(version = 1L, inputs = list(), visual = empty_observations(),
      measured = list(samples = samples()[setdiff(names(samples()), c("module_type", "oysters_through_unit_na"))], measurements = measurements(),
        species = species()[setdiff(names(species()), "fouling_load")], sizes = numeric()),
      structural = empty_structural_observations(), submission = legacy)
    restored <- decode_draft(encode_draft(state))
    expect_true(all(is.na(restored$measured$species$fouling_load)))
    expect_identical(restored$measured$samples$module_type, "")
    expect_false(restored$measured$samples$oysters_through_unit_na)
    expect_identical(prepare_exports(restored$submission)$Oyster_Samples$module_type, "")
    expect_identical(prepare_exports(restored$submission)$Oyster_Samples$fouling_load, "Medium")
    bad_species <- tables
    bad_species$Species_Observations$fouling_load[1] <- "High"
    expect_error(validate_submission(bad_species), "apply to fouling species marked present")
    tables$Oyster_Measurements$oyster_number[3] <- 2L
    expect_error(validate_submission(tables), "consecutive whole numbers")

    session$setInputs(module_type = "gabion", oysters_through_unit = 0, oysters_through_unit_na = FALSE,
      shell_height_mm = 28, shell_height_uncertain = FALSE, add_measurement = 6)
    session$setInputs(add_sample = 3)
    payload$oyster_samples <- attach(samples())
    payload$oyster_measurements <- attach(measurements())
    payload$species_observations <- attach(species())
    write_event_workbook(prepare_exports(payload), path)
    exported_samples <- readxl::read_xlsx(path, sheet = "Oyster_Samples")
    expect_identical(exported_samples$site_name, rep("Test shell site", 2))
    expect_identical(exported_samples$module_type, c("bags", "gabion"))
    expect_equal(exported_samples$oysters_through_unit, c(NA_real_, 0))
    expect_identical(exported_samples$oysters_through_unit_na, c(TRUE, FALSE))
  })
})
