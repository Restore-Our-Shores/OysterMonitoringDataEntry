OTHER_OBSERVER <- "__other__"

observer_choices <- function() {
  path <- system.file("observers.csv", package = "rosoyster", mustWork = TRUE)
  roster <- utils::read.csv(path, colClasses = "character", fileEncoding = "UTF-8-BOM")
  stopifnot("Observer roster needs first_name and last_name columns." =
    all(c("first_name", "last_name") %in% names(roster)))
  first <- trimws(roster$first_name)
  last <- trimws(roster$last_name)
  complete <- !is.na(first) & nzchar(first) & !is.na(last) & nzchar(last)
  rows <- order(tolower(first), tolower(last))
  rows <- rows[complete[rows]]
  unique(paste(first[rows], last[rows], recycle0 = TRUE))
}

mod_event_ui <- function(id) {
  ns <- NS(id)
  staff <- observer_choices()
  tagList(
    layout_columns(
      col_widths = c(3, 3, 3, 3),
      dateInput(ns("monitoring_date"), span("Date", class = "required-label"), value = Sys.Date()),
      textInput(ns("monitoring_time"), "Time", placeholder = "HH:MM"),
      textInput(ns("project"), span("Project", class = "required-label"), value = "BZ Oyster Monitoring"),
      textInput(ns("monitoring_group"), span("Monitoring group", class = "required-label"), placeholder = "e.g., SB/TT")
    ),
    layout_columns(
      col_widths = c(6, 3, 3),
      div(
        selectizeInput(ns("observers"), span("Observers", class = "required-label"),
          choices = c(stats::setNames(staff, staff), Other = OTHER_OBSERVER), multiple = TRUE,
          options = list(create = TRUE, createOnBlur = TRUE, delimiter = ";", placeholder = "Search or type a name")),
        p("Select staff or choose Other.", class = "help-note"),
        conditionalPanel(
          sprintf("(input.observers || []).includes('%s')", OTHER_OBSERVER), ns = ns,
          textInput(ns("other_observers"), "Additional observers",
            placeholder = "First name Last name"),
          p("Use full names, first name followed by last name. Separate names with semicolons (;).", class = "help-note")
        )
      ),
      numericInput(ns("water_temperature_c"), "Water temperature (\u00b0C)", value = NA, min = -5, max = 50, step = .1),
      numericInput(ns("salinity_ppt"), "Salinity (ppt)", value = NA, min = 0, max = 60, step = .1)
    ),
    notes_input(ns("event_notes"), "Event notes", rows = 2,
                  placeholder = "Weather, access conditions, or visit-level context")
  )
}

mod_event_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    reactive({
      observers <- trimws(unlist(strsplit(input$observers %||% character(), ";", fixed = TRUE), use.names = FALSE))
      if (OTHER_OBSERVER %in% observers) {
        additional <- strsplit(input$other_observers %||% "", "[;,]")[[1L]]
        observers <- c(observers[observers != OTHER_OBSERVER], trimws(additional))
      }
      observers <- unique(observers[!is.na(observers) & nzchar(observers)])
      list(
        monitoring_date = as.character(input$monitoring_date),
        monitoring_time = trimws(input$monitoring_time %||% ""),
        project = trimws(input$project %||% ""),
        monitoring_group = trimws(input$monitoring_group %||% ""),
        observers = paste(observers, collapse = ", "),
        water_temperature_c = input$water_temperature_c %||% NA_real_,
        salinity_ppt = input$salinity_ppt %||% NA_real_,
        event_notes = trimws(input$event_notes %||% "")
      )
    })
  })
}

