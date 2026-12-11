app_server <- function(input, output, session) {
  event <- mod_event_server("event")
  visual <- mod_visual_server("visual")
  measured <- mod_measured_server("measured")
  structural <- mod_structural_server("structural")
  submission <- reactiveVal(NULL)
  last_entry_tab <- reactiveVal("event_information")
  return_to_entry <- function() {
    bslib::nav_select("main_nav", selected = last_entry_tab(), session = session)
  }
  mod_review_server("review", event, visual, measured, structural, submission, return_to_entry)

  review_prompt_shown <- reactiveVal(FALSE)
  observe({
    tab <- input$main_nav %||% ""
    if (tab %in% c("event_information", "measured_oysters", "visual_survey", "structural_monitoring")) {
      last_entry_tab(tab)
    }
    if (tab != "review_submit") {
      review_prompt_shown(FALSE)
      return()
    }
    if (!review_prompt_shown() && is.null(submission()) && measured$in_progress()) {
      review_prompt_shown(TRUE)
      title <- "Shell sample in progress"
      prompt <- modalDialog(
        title = title,
        "Select Add shell sample to include this sample in your event. You can return to the form or review the records already added.",
        footer = tagList(
          modalButton("Review staged records"),
          actionButton("return_to_shell_sample", "Return to shell sample", class = "btn-primary")
        )
      )
      showModal(tagAppendAttributes(prompt, `aria-label` = title))
    }
  })

  observeEvent(input$return_to_shell_sample, {
    removeModal()
    bslib::nav_select("main_nav", selected = "measured_oysters", session = session)
  })

  observeEvent(input$go_visual, {
    bslib::nav_select("main_nav", selected = "visual_survey", session = session)
  })

  observeEvent(input$go_review, {
    bslib::nav_select("main_nav", selected = "review_submit", session = session)
  })

  observeEvent(input$go_measured, {
    bslib::nav_select("main_nav", selected = "measured_oysters", session = session)
  })

  observeEvent(input$go_field_guide, {
    bslib::nav_select("main_nav", selected = "about", session = session)
  })

  observeEvent(input$go_structural, {
    bslib::nav_select("main_nav", selected = "structural_monitoring", session = session)
  })
}

