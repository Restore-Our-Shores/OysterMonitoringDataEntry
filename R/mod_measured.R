mod_measured_ui <- function(id) {
  ns <- NS(id)
  tagList(
    layout_columns(col_widths = c(3, 2, 2, 2, 3),
      site_name_input(ns),
      textInput(ns("module_number"), span("Module number", class = "required-label")),
      transect_number_input(ns),
      reef_position_input(ns),
      module_type_input(ns, "Optional. Select the module type for this sample when known.")),
    h5("Shell measurements"),
    p("Enter 1 to 50 shell heights in millimeters. Type a height and press Enter to add it, or select Add measurement. The cursor returns to the height field for the next entry.", class = "help-note"),
    uiOutput(ns("sample_in_progress"), role = "status"),
    uiOutput(ns("measurement_progress")),
    div(class = "shell-entry-row",
      numericInput(ns("shell_height_mm"), "Next shell height (mm)", value = NA, min = 0.1, step = 0.1),
      checkboxInput(ns("shell_height_uncertain"), "Unclear handwriting"),
      actionButton(ns("add_measurement"), "Add measurement", class = "btn-primary",
        `data-shell-height-input` = ns("shell_height_mm")),
      actionButton(ns("undo_measurement"), "Undo last", class = "btn-outline-secondary"),
      actionButton(ns("clear_measurements"), "Clear measurements", class = "btn-outline-danger")),
    p("* marks a height entered from unclear handwriting.", class = "help-note"),
    uiOutput(ns("measurement_message")),
    div(class = "table-wrap shell-measurements-table", tableOutput(ns("measurements_table"))),
    hr(), h5("Sample totals and condition"),
    layout_columns(col_widths = 3,
      numericInput(ns("total_oysters"), span("Total oysters (including measured shells)", class = "required-label"), value = NA, min = 1, step = 1),
      numericInput(ns("mortality_boxes"), "Mortality (oyster boxes)", value = NA, min = 0, step = 1),
      div(
        conditionalPanel("!input.oysters_through_unit_na", ns = ns,
          numericInput(ns("oysters_through_unit"), "Oysters through unit", value = NA, min = 0, step = 1)),
        checkboxInput(ns("oysters_through_unit_na"), "Mark oysters through unit as N/A")
      ),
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
    notes_input(ns("notes"), "Sample notes", rows = 2), uiOutput(ns("messages")),
    div(class = "d-flex justify-content-between align-items-center sticky-actions",
      span(textOutput(ns("staged_count"), inline = TRUE), class = "help-note"),
      actionButton(ns("add_sample"), "Add shell sample", class = "btn-primary btn-lg")))
}

mod_measured_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    samples <- reactiveVal(empty_oyster_samples()); measurements <- reactiveVal(empty_oyster_measurements()); species <- reactiveVal(empty_species_observations())
    empty_pending <- empty_oyster_measurements()[c("shell_height_mm", "shell_height_uncertain")]
    pending <- reactiveVal(empty_pending)
    sample_numbers <- c("transect_point_number", "total_oysters", "mortality_boxes", "oysters_through_unit",
      "bridging_within_unit", "volume_gallons", "anoxic_shell_percent")
    count_inputs <- paste0("count_", names(COUNT_SPECIES))
    presence_inputs <- paste0("present_", names(PRESENCE_ONLY_SPECIES))
    load_inputs <- paste0("fouling_load_", names(FOULING_SPECIES))
    in_progress <- reactive({
      fields <- c("site_name", "module_number", "transect_point", "module_type", "notes", "shell_height_mm", sample_numbers, load_inputs)
      nrow(pending()) > 0L ||
        any(vapply(fields, function(id) !is_blank(input[[id]]), logical(1))) ||
        any(vapply(c("shell_height_uncertain", "oysters_through_unit_na", presence_inputs), function(id) isTRUE(input[[id]]), logical(1))) ||
        any(vapply(count_inputs, function(id) !is_blank(input[[id]]) && input[[id]] != 0, logical(1)))
    })
    output$sample_in_progress <- renderUI({
      if (in_progress()) {
        div(class = "alert alert-warning py-2",
          strong("Sample in progress. "), "Select Add shell sample to include it in your event.")
      }
    })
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
      session$sendCustomMessage("focus-shell-height", session$ns("shell_height_mm"))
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
      sample_id = new_uuid(), site_name = trimws(input$site_name %||% ""),
      module_number = trimws(input$module_number %||% ""), transect_point = input$transect_point %||% "",
      transect_point_number = input$transect_point_number %||% NA_real_,
      module_type = input$module_type %||% "",
      total_oysters = input$total_oysters %||% NA_real_, mortality_boxes = input$mortality_boxes %||% NA_real_,
      oysters_through_unit = if (isTRUE(input$oysters_through_unit_na)) NA_real_ else input$oysters_through_unit %||% NA_real_,
      oysters_through_unit_na = isTRUE(input$oysters_through_unit_na),
      bridging_within_unit = input$bridging_within_unit %||% NA_real_,
      volume_gallons = input$volume_gallons %||% NA_real_, anoxic_shell_percent = input$anoxic_shell_percent %||% NA_real_,
      fouling_load = NA_character_, notes = trimws(input$notes %||% "")))
    reset_form <- function() {
      updateTextInput(session, "site_name", value = "")
      updateTextInput(session, "module_number", value = ""); updateSelectInput(session, "transect_point", selected = "")
      updateSelectInput(session, "module_type", selected = "")
      pending(empty_pending)
      reset_height_input()
      updateCheckboxInput(session, "oysters_through_unit_na", value = FALSE)
      for (id in sample_numbers) updateNumericInput(session, id, value = NA)
      for (id in count_inputs) updateNumericInput(session, id, value = 0)
      for (id in presence_inputs) updateCheckboxInput(session, id, value = FALSE)
      for (id in load_inputs) updateSelectInput(session, id, selected = "")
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
      in_progress = in_progress,
      sizes = reactive(pending()$shell_height_mm),
      shell_height_uncertain = reactive(pending()$shell_height_uncertain), clear_all = clear_all,
      restore = function(state) {
        samples(state$samples); measurements(state$measurements); species(state$species)
        pending(data.frame(shell_height_mm = state$sizes, shell_height_uncertain = state$shell_height_uncertain))
      })
  })
}
