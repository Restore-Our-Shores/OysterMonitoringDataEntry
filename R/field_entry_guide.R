field_entry_guide_ui <- function() {
  guide_card <- function(title, ...) {
    card(class = "section-card",
      card_header(h2(title, class = "h5 m-0")),
      card_body(...)
    )
  }

  div(class = "container-xl py-4",
    div(class = "page-heading",
      h1("Field Entry Guide"),
      p("Use this guide to match each part of the BZ Oyster Monitoring data sheet to the right app tab.")
    ),
    layout_columns(col_widths = c(6, 6),
      guide_card("Event Information",
        p("Copy the shared details from the top of the workbook sheets once per monitoring visit."),
        tags$ul(
          tags$li("Enter Date, Time, Project, and the Monitoring group used to process the reef (for example, SB/TT). Record each specific site with its sample or observation."),
          tags$li("Use ", strong("Observers"), " for Names or Observers from the workbook. Select staff from the list or choose Other for additional full names."),
          tags$li("Water Temp or Temp. goes in Water temperature. Salinity or Sal. goes in Salinity. Use Event notes for details that apply across the visit.")
        )
      ),
      guide_card("Shell Measurements",
        p(class = "mb-2", "Workbook sheet ", strong("50 Measured")),
        tags$ul(
          tags$li("Enter the specific Site name, Module number, Transect point number, and Reef position (Waterward, Top, or Shoreward)."),
          tags$li("Select the Module type for this shell sample when known. A site can have samples from different module types."),
          tags$li("Enter each Size as a shell height in millimeters. The app accepts 1 to 50 heights per sample. For an uncertain reading, check ",
            strong("Unclear handwriting"), " before selecting ", strong("Add measurement.")),
          tags$li("Sample totals and condition include total oysters, mortality (oyster boxes), oysters through unit, bridging within unit, volume estimate, and anoxic shell percentage."),
          tags$li("Use Mark oysters through unit as N/A when that count does not apply."),
          tags$li("Use Associated species for Other Species Observed and COUNT. Enter the four counts and mark presence or absence where prompted. Use Fouling load for Ivory barnacles through Algae."),
          tags$li("Copy Notes and any compass direction recorded under Transect pt. (N/S/E/W) into Sample notes.")
        ),
        p(class = "mb-0", "Select ", strong("Add shell sample"), " to include the sample in Review.")
      ),
      guide_card("Visual Survey",
        p(class = "mb-2", "Workbook sheet ", strong("Visual (Edit)")),
        tags$ul(
          tags$li("Enter the specific Site name. Copy Module # and Transect Pt. into Module number and Transect point number. Select Reef position. Module type is optional and can be filled in by automated processing later."),
          tags$li("Enter % Cover (Count out of 50) under Quadrat cover counts. Check the total across live oysters, SAV, fouling, substrate, and sediment."),
          tags$li("Enter Depth (W, T, S) and Sed. (W, T, S) under Depth measurements and Sediment accrual."),
          tags$li("Enter Live (1) and Live (2) as the two visible live oyster counts. Copy Notes into Observation notes.")
        ),
        p(class = "mb-0", "Select ", strong("Add observation"), " for each visual record.")
      ),
      guide_card("Structural Monitoring",
        p(class = "mb-2", "Workbook sheets ", strong("Topsheet (Corral)"), " and ", strong("Topsheet (Bag & Gabion)")),
        tags$ul(
          tags$li("Split Site/Module # into Site name and Module number. Enter Transect Pt. as the transect point number. Select Reef position and Structure type."),
          tags$li("Depth (cm) for Bag and Gabion uses W, T, and S. Corral uses W, WS, TS, SS, and S."),
          tags$li("Sediment accrual at Waterward, Top, and Shoreward."),
          tags$li("Use Condition for Structural Damage, Macroalgal Presence, and Missing Reef Materials. Copy Notes into Structural notes.")
        ),
        p(class = "mb-0", "Select ", strong("Add structural observation"), " for each structural record.")
      ),
      guide_card("Review & Download",
        p("Compare all six tables with the data sheet. Check Event information, Visual observations, Shell sample totals, Individual shell measurements, Associated species, and Structural observations."),
        p(class = "mb-0", "Select ", strong("Finalize event"), " when your records are complete. Then select ",
          strong("Download event workbook (.xlsx)"), " to save all six sheets in one file.")
      ),
      guide_card("Before you finish",
        tags$ol(class = "mb-0",
          tags$li("Use semicolons between separate notes or typed observer names."),
          tags$li("Check that every sample and observation you entered appears in Review."),
          tags$li("Confirm you have downloaded the workbook before you close the app.")
        )
      )
    )
  )
}
