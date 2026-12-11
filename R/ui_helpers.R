transect_number_input <- function(ns) {
  numericInput(ns("transect_point_number"), span("Transect point number", class = "required-label"),
    value = NA, min = 0, step = 1)
}

reef_position_input <- function(ns) {
  selectInput(ns("transect_point"), span("Reef position", class = "required-label"),
    choices = c("Select..." = "", TRANSECT_POINTS))
}

notes_label <- function(label) {
  tagList(label, " ", bslib::tooltip(
    tags$span("i", class = "notes-info", tabindex = "0", role = "button",
      `aria-label` = "Notes formatting help"),
    "Separate individual notes with a semicolon (;)."
  ))
}
