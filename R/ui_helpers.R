site_name_input <- function(ns) {
  textInput(ns("site_name"), span("Site name", class = "required-label"), placeholder = "e.g., Kramer")
}

module_type_input <- function(ns, help) {
  help_id <- ns("module_type_help")
  field <- selectInput(ns("module_type"), "Module type", choices = c("Select..." = "", MODULE_TYPES), selectize = FALSE)
  field <- tagAppendAttributes(field, `aria-describedby` = help_id, .cssSelector = "select")
  tagAppendChild(field, div(id = help_id, class = "form-text", help))
}

transect_number_input <- function(ns) {
  numericInput(ns("transect_point_number"), span("Transect point number", class = "required-label"),
    value = NA, min = 0, step = 1)
}

reef_position_input <- function(ns) {
  selectInput(ns("transect_point"), span("Reef position", class = "required-label"),
    choices = c("Select..." = "", TRANSECT_POINTS))
}

notes_input <- function(id, label, ...) {
  help_id <- paste0(id, "-help")
  field <- textAreaInput(id, label, width = "100%", ...)
  field <- tagAppendAttributes(field, `aria-describedby` = help_id, .cssSelector = "textarea")
  tagAppendChild(field, div(id = help_id, class = "form-text", "Separate individual notes with semicolons (;)."))
}
