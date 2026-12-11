mod_measured_ui <- function(id) {
  ns <- NS(id)
  tagList(
    layout_columns(col_widths = c(4, 4, 4),
      textInput(ns("module_number"), span("Module number", class = "required-label")),
      transect_number_input(ns),
      reef_position_input(ns)),
    h5("Shell measurements"),
    p("Enter 1 to 50 shell heights in millimeters. Select Add measurement or press Enter for each value; you can save a sample before reaching 50.", class = "help-note"),
    uiOutput(ns("measurement_progress")),
    div(class = "shell-entry-row",
      numericInput(ns("shell_height_mm"), "Next shell height (mm)", value = NA, min = 0.1, step = 0.1),
      checkboxInput(ns("shell_height_uncertain"), "Unclear handwriting"),
      actionButton(ns("add_measurement"), "Add measurement", class = "btn-primary"),
      actionButton(ns("undo_measurement"), "Undo last", class = "btn-outline-secondary"),
      actionButton(ns("clear_measurements"), "Clear measurements", class = "btn-outline-danger")),
    p("* marks a height entered from unclear handwriting.", class = "help-note"),
    tags$script(HTML(sprintf("document.addEventListener('keydown', function(e) { if (e.target.id === '%s' && e.key === 'Enter') { e.preventDefault(); document.getElementById('%s').click(); } });", ns("shell_height_mm"), ns("add_measurement")))),
    uiOutput(ns("measurement_message")),
    div(class = "table-wrap shell-measurements-table", tableOutput(ns("measurements_table"))),
    hr(), h5("Sample totals and condition"),
    layout_columns(col_widths = 3,
      numericInput(ns("total_oysters"), span("Total oysters (including measured shells)", class = "required-label"), value = NA, min = 1, step = 1),
      numericInput(ns("mortality_boxes"), "Mortality (oyster boxes)", value = NA, min = 0, step = 1),
      numericInput(ns("oysters_through_unit"), "Oysters through unit", value = NA, min = 0, step = 1),
      numericInput(ns("bridging_within_unit"), "Bridging within unit", value = NA, min = 0, step = 1),
      numericInput(ns("volume_gallons"), "Volume estimate (gallons)", value = NA, min = 0, step = 0.1),
      numericInput(ns("anoxic_shell_percent"), "Anoxic shell (%)", value = NA, min = 0, max = 100, step = 1)),
    hr(), h5("Associated species \u2014 counts"),
    p("Enter a count for these four observations only.", class = "help-note"),
    div(class = "count-grid", lapply(names(COUNT_SPECIES), function(code) numericInput(ns(paste0("count_", code)), COUNT_SPECIES[[code]], value = 0, min = 0, step = 1))),
    h5("Associated species \u2014 presence/absence", class = "mt-3"),
    p("Check each species or observation that is present; unchecked means No.", class = "help-note"),
    div(class = "species-grid", lapply(names(PRESENCE_ONLY_SPECIES), function(code) {
      checkboxInput(ns(paste0("present_", code)), PRESENCE_ONLY_SPECIES[[code]], value = FALSE)
    })),
    h5("Associated species \u2014 fouling load", class = "mt-3"),
    p("Choose Low, Medium, or High for each species observed.", class = "help-note"),
    div(class = "fouling-load-grid", lapply(names(FOULING_SPECIES), function(code) {
      selectInput(ns(paste0("fouling_load_", code)), FOULING_SPECIES[[code]],
        choices = c("Not observed" = "", FOULING_LOADS), selectize = FALSE)
    })),
    textAreaInput(ns("notes"), notes_label("Sample notes"), width = "100%", rows = 2), uiOutput(ns("messages")),
    div(class = "d-flex justify-content-between align-items-center sticky-actions",
      span(textOutput(ns("staged_count"), inline = TRUE), class = "help-note"),
      actionButton(ns("add_sample"), "Add shell sample", class = "btn-primary btn-lg")))
}

mod_measured_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    samples <- reactiveVal(empty_oyster_samples()); measurements <- reactiveVal(empty_oyster_measurements()); species <- reactiveVal(empty_species_observations())
    empty_pending <- empty_oyster_measurements()[c("shell_height_mm", "shell_height_uncertain")]
    pending <- reactiveVal(empty_pending)
    output$measurement_progress <- renderUI({
      complete <- nrow(pending())
      div(class = paste("alert py-2", if (complete > 0) "alert-success" else "alert-info"), strong("Measured: "), complete, " (up to 50)")
    })
    output$measurements_table <- renderTable({
      rows <- pending()
      heights <- sprintf("%.1f", rows$shell_height_mm)
      heights[rows$shell_height_uncertain] <- paste0(heights[rows$shell_height_uncertain], "*")
      values <- c(heights, rep(NA_character_, 50 - nrow(rows)))
      result <- as.data.frame(matrix(values, nrow = 5, ncol = 10, byrow = TRUE), check.names = FALSE)
      names(result) <- as.character(seq_len(10))
      result
    }, rownames = FALSE, na = "\u2014", striped = TRUE, bordered = TRUE, spacing = "s", digits = 1)
    output$staged_count <- renderText(sprintf("%d sample(s) staged", nrow(samples())))
    reset_height_input <- function() {
      updateNumericInput(session, "shell_height_mm", value = NA)
      updateCheckboxInput(session, "shell_height_uncertain", value = FALSE)
    }
    observeEvent(input$add_measurement, {
      value <- input$shell_height_mm
      if (nrow(pending()) >= 50L) { output$measurement_message <- renderUI(div(class = "alert alert-warning py-2", "All 50 measurements have already been entered.")); return() }
      if (!valid_number(value, minimum = .Machine$double.eps, required = TRUE)) { output$measurement_message <- renderUI(div(class = "alert alert-danger py-2", "Enter a finite shell height greater than 0 mm.")); return() }
      pending(rbind(pending(), data.frame(shell_height_mm = value,
        shell_height_uncertain = isTRUE(input$shell_height_uncertain))))
      reset_height_input()
      output$measurement_message <- renderUI(NULL)
    })
    observeEvent(input$undo_measurement, {
      pending(head(pending(), -1))
      output$measurement_message <- renderUI(NULL)
    })
    observeEvent(input$clear_measurements, {
      pending(empty_pending)
      reset_height_input()
      output$measurement_message <- renderUI(NULL)
    })
    current_sample <- reactive(list(
      sample_id = new_uuid(), module_number = trimws(input$module_number %||% ""), transect_point = input$transect_point %||% "",
      transect_point_number = input$transect_point_number %||% NA_real_,
      total_oysters = input$total_oysters %||% NA_real_, mortality_boxes = input$mortality_boxes %||% NA_real_,
      oysters_through_unit = input$oysters_through_unit %||% NA_real_, bridging_within_unit = input$bridging_within_unit %||% NA_real_,
      volume_gallons = input$volume_gallons %||% NA_real_, anoxic_shell_percent = input$anoxic_shell_percent %||% NA_real_,
      fouling_load = NA_character_, notes = trimws(input$notes %||% "")))
    reset_form <- function() {
      updateTextInput(session, "module_number", value = ""); updateSelectInput(session, "transect_point", selected = "")
      updateNumericInput(session, "transect_point_number", value = NA)
      pending(empty_pending)
      reset_height_input()
      for (id in c("total_oysters", "mortality_boxes", "oysters_through_unit", "bridging_within_unit", "volume_gallons", "anoxic_shell_percent")) updateNumericInput(session, id, value = NA)
      for (code in names(COUNT_SPECIES)) updateNumericInput(session, paste0("count_", code), value = 0)
      for (code in names(PRESENCE_ONLY_SPECIES)) updateCheckboxInput(session, paste0("present_", code), value = FALSE)
      for (code in names(FOULING_SPECIES)) updateSelectInput(session, paste0("fouling_load_", code), selected = "")
      updateTextAreaInput(session, "notes", value = "")
    }
    observeEvent(input$add_sample, {
      sample <- current_sample()
      rows <- pending()
      errors <- validate_oyster_sample(sample, rows$shell_height_mm)
      output$messages <- renderUI(NULL)
      counts <- lapply(names(COUNT_SPECIES), function(code) input[[paste0("count_", code)]] %||% 0)
      if (!all(vapply(counts, valid_number, logical(1), integer = TRUE, required = TRUE))) errors <- c(errors, "Species counts must be nonnegative whole numbers.")
      loads <- vapply(names(FOULING_SPECIES), function(code) input[[paste0("fouling_load_", code)]] %||% "", character(1))
      if (!all(loads %in% c("", FOULING_LOADS))) errors <- c(errors, "Choose Low, Medium, or High for each fouling species observed.")
      if (length(errors)) { output$messages <- renderUI(div(class = "alert alert-danger", tags$ul(lapply(errors, tags$li)))); return() }
      sample_id <- sample$sample_id; samples(rbind(samples(), as.data.frame(sample, stringsAsFactors = FALSE)))
      measurements(rbind(measurements(), data.frame(sample_id = sample_id,
        oyster_number = seq_len(nrow(rows)), rows, stringsAsFactors = FALSE)))
      count_rows <- data.frame(sample_id, species_code = names(COUNT_SPECIES), species_label = unname(COUNT_SPECIES),
        observation_type = "count", present = NA, count = vapply(counts, as.integer, integer(1)),
        fouling_load = NA_character_, stringsAsFactors = FALSE)
      codes <- names(PRESENCE_SPECIES)
      species_loads <- unname(loads[codes])
      species_loads[species_loads %in% ""] <- NA_character_
      present <- stats::setNames(!is.na(species_loads), codes)
      present[names(PRESENCE_ONLY_SPECIES)] <- vapply(names(PRESENCE_ONLY_SPECIES), function(code) {
        isTRUE(input[[paste0("present_", code)]])
      }, logical(1))
      presence_rows <- data.frame(sample_id, species_code = codes, species_label = unname(PRESENCE_SPECIES),
        observation_type = "presence", present = unname(present), count = NA_integer_,
        fouling_load = species_loads, stringsAsFactors = FALSE)
      species(rbind(species(), count_rows, presence_rows)); showNotification("Shell sample added to the review queue.", type = "message"); reset_form()
    })
    clear_all <- function() { samples(empty_oyster_samples()); measurements(empty_oyster_measurements()); species(empty_species_observations()) }
    list(samples = reactive(samples()), measurements = reactive(measurements()), species = reactive(species()),
      sizes = reactive(pending()$shell_height_mm),
      shell_height_uncertain = reactive(pending()$shell_height_uncertain), clear_all = clear_all,
      restore = function(state) {
        samples(state$samples); measurements(state$measurements); species(state$species)
        pending(data.frame(shell_height_mm = state$sizes, shell_height_uncertain = state$shell_height_uncertain))
      })
  })
}
