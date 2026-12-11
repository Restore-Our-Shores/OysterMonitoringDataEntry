test_that("all workflow controls and packaged assets render", {
  withr::local_options(sass.cache = FALSE)
  rendered <- htmltools::renderTags(app_ui(NULL))
  html <- paste(rendered$html, rendered$head)
  expect_match(html, 'id="event-monitoring_group"', fixed = TRUE)
  expect_match(html, 'id="measured-shell_height_mm"', fixed = TRUE)
  expect_match(html, 'id="measured-module_type"', fixed = TRUE)
  expect_match(html, 'id="measured-oysters_through_unit_na"', fixed = TRUE)
  expect_match(html, 'id="measured-shell_height_uncertain"', fixed = TRUE)
  expect_false(grepl('id="measured-fouling_load"', html, fixed = TRUE))
  expect_match(html, 'id="measured-fouling_load_ivory_barnacles"', fixed = TRUE)
  expect_match(html, 'id="measured-fouling_load_algae"', fixed = TRUE)
  expect_match(html, 'id="measured-present_hermit_crabs"', fixed = TRUE)
  for (module in c("visual", "measured", "structural")) {
    expect_match(html, paste0('id="', module, '-site_name"'), fixed = TRUE)
    expect_match(html, paste0('id="', module, '-transect_point_number" type="number"'), fixed = TRUE)
  }
  expect_match(html, 'id="visual-add_observation"', fixed = TRUE)
  expect_match(html, 'id="visual-module_type"', fixed = TRUE)
  expect_false(grepl('id="visual-reef_type"', html, fixed = TRUE))
  for (type in names(MODULE_TYPES)) {
    expect_match(html, sprintf('<option value="%s">%s</option>', MODULE_TYPES[[type]], type), fixed = TRUE)
  }
  for (id in c("event-event_notes", "measured-notes", "visual-notes", "structural-notes")) {
    expect_match(html, sprintf('aria-describedby="%s-help"', id), fixed = TRUE)
  }
  expect_equal(length(gregexpr("Separate individual notes with semicolons (;).", html, fixed = TRUE)[[1]]), 4L)
  expect_match(html, 'id="structural-structure_type"', fixed = TRUE)
  expect_match(html, 'id="review-submit"', fixed = TRUE)
  expect_match(html, 'www/form-state.js', fixed = TRUE)
  expect_false(any(vapply(c("download_draft", "recover_draft", "upload_draft", "draft_status", "www/drafts.js"),
    function(text) grepl(text, html, fixed = TRUE), logical(1))))
  expect_match(html, 'www/app.css', fixed = TRUE)
  expect_match(html, 'www/workbook-downloads.js', fixed = TRUE)
  expect_true(file.exists(system.file("app/www/restore-our-shores-logo.jpg", package = "rosoyster")))
})
