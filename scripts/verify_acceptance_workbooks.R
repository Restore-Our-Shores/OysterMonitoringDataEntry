source("scripts/project_library.R")
pkgload::load_all(quiet = TRUE)
report <- jsonlite::fromJSON("tmp/browser-acceptance-report.json")
read_tables <- function(path) {
  stopifnot(identical(readxl::excel_sheets(path), names(export_schema())))
  tables <- stats::setNames(lapply(names(export_schema()), function(name) {
    data <- readxl::read_xlsx(path, sheet = name, col_types = "text")
    stopifnot(identical(names(data), names(export_schema()[[name]])))
    data
  }), names(export_schema()))
  for (table in tables) if (nrow(table)) stopifnot(all(table$event_id == tables$Events$event_id))
  tables
}
original <- read_tables(report$workbookFiles[[1]])
species <- original$Species_Observations
fouling <- species[match(c("ivory_barnacles", "algae", "slipper_shells"), species$species_code), ]
stopifnot(identical(vapply(original, nrow, integer(1)), c(Events = 1L, Visual_Observations = 1L,
  Oyster_Samples = 1L, Oyster_Measurements = 3L, Species_Observations = 33L, Structural_Observations = 1L)),
  original$Events$event_id == report$firstReceipt,
  original$Events$observers == paste(report$rosterObserver, "Synthetic Observer", "Inline Observer",
    "Additional Observer", "Visiting Observer", sep = ", "),
  original$Visual_Observations$module_type == "bags",
  is.na(original$Visual_Observations$reef_type),
  as.numeric(original$Visual_Observations$transect_point_number) == 4,
  original$Visual_Observations$transect_point == "W",
  identical(as.integer(unlist(original$Visual_Observations[names(COVER_FIELDS)])), c(23L, 27L, 0L, 0L, 0L)),
  as.numeric(original$Oyster_Samples$transect_point_number) == 7,
  original$Oyster_Samples$transect_point == "W",
  as.numeric(original$Structural_Observations$transect_point_number) == 9,
  original$Structural_Observations$transect_point == "T",
  as.numeric(original$Oyster_Samples$total_oysters) == 3,
  is.na(original$Oyster_Samples$oysters_through_unit),
  as.logical(original$Oyster_Samples$oysters_through_unit_na),
  is.na(original$Oyster_Samples$fouling_load),
  identical(fouling$fouling_load, c("Low", "High", NA_character_)),
  identical(as.logical(fouling$present), c(TRUE, TRUE, FALSE)),
  identical(as.integer(original$Oyster_Measurements$oyster_number), 1:3),
  identical(as.numeric(original$Oyster_Measurements$shell_height_mm), as.numeric(21:23)),
  identical(as.logical(original$Oyster_Measurements$shell_height_uncertain), c(FALSE, TRUE, FALSE)),
  all(original$Oyster_Measurements$sample_id == original$Oyster_Samples$sample_id),
  all(original$Species_Observations$sample_id == original$Oyster_Samples$sample_id))
for (path in report$workbookFiles[-1]) stopifnot(identical(read_tables(path), original))
mobile <- read_tables(report$mobileWorkbook)
stopifnot(original$Events$monitoring_group == "SB/TT",
  original$Oyster_Samples$site_name == "Kramer",
  original$Oyster_Samples$module_type == "gabion",
  original$Visual_Observations$site_name == "Visual survey site",
  original$Structural_Observations$site_name == "Structural monitoring site")
stopifnot(mobile$Events$event_id == report$mobileReceipt, mobile$Events$monitoring_group == "Mobile Synthetic Reef",
  mobile$Visual_Observations$module_type == "gabion")
for (i in seq_along(report$concurrentWorkbooks)) {
  tables <- read_tables(report$concurrentWorkbooks[[i]])
  stopifnot(tables$Events$event_id == report$concurrentReceipts[[i]],
    tables$Events$monitoring_group == paste("Synthetic Concurrent Reef", i),
    tables$Visual_Observations$module_type == c("corral", "other")[[i]],
    nrow(tables$Oyster_Measurements) == 0L)
}
revised <- read_tables(report$revisedWorkbook)
stopifnot(revised$Events$event_id == report$revisedReceipt,
  revised$Events$event_id != report$firstReceipt, revised$Events$monitoring_group == "Revised Synthetic Reef")
cat("Downloaded workbooks verified: six exact sheets/headers, row counts, text IDs, sample links, repeated downloads, mobile events, independent events and revisions.\n")
