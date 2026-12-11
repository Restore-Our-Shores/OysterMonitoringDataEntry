# Restore Our Shores — Oyster Reef Monitoring

`rosoyster` is a golem/Shiny R package for field entry, review and Excel workbook download of oyster reef monitoring events. Version 0.4.1 uses a download-only workflow and requires no Google account, spreadsheet, credentials or storage backend.

## Run locally

Use R 4.5.1 or a compatible newer R release. From the project directory:

```r
install.packages("renv") # first setup only
renv::restore()
golem::run_dev()
```

The standard development command uses `inst/golem-config.yml`. You can also run `source("dev/run_dev.R")` directly. An installed package can be launched with `rosoyster::run_app()`. The root `app.R` loads the package sources for deployment.

## Update the observer roster

Edit [inst/observers.csv](inst/observers.csv) in Excel or a text editor. Keep the `first_name` and `last_name` headers and enter one person per row. Save as CSV UTF-8 and include it when regenerating the manifest and redeploying the app. The dropdown sorts staff by first name. Choose **Other** to enter additional full names and separate them with semicolons.

## Review and download

1. Enter the **Monitoring group** with the event details. For each visual observation, shell sample, and structural observation, enter the **Site name** and transect point number, then select the reef position (Waterward, Top or Shoreward). For a shell height entered from unclear handwriting, check **Unclear handwriting** before adding the measurement. Shell samples accept 1 to 50 measurements. Notes can be separated with semicolons.
2. Open **Review & Download**. All six data types have full-data views, including every individual shell measurement and associated-species record.
3. Select **Finalize event**. Validation runs and the event is frozen with a stable Event ID. Entered records remain visible.
4. Select **Download event workbook (.xlsx)** to save one file containing all six data types. The filename includes the monitoring date, monitoring group and Event ID. Optional individual CSV downloads are in a collapsed section.
5. Select **Return to editing** to revise the records, then finalize and download the revised workbook again. A revised finalization gets a new Event ID; repeated downloads of the same finalized event retain its ID and content.

The six sheets are Events, Visual_Observations, Oyster_Samples, Oyster_Measurements, Species_Observations and Structural_Observations. Shared Event IDs and sample IDs link the sheets. Every workbook includes all six sheets, even when some have only headers. Column names start in row 1 and stay consistent for future database imports. `export_schema()` is the canonical schema.

The Events sheet stores `monitoring_group` once per event. The visual, shell sample and structural sheets store `site_name` for each record, `transect_point_number` as a number, and reef position in `transect_point` using W, T or S. On `Oyster_Samples`, `oysters_through_unit_na` is TRUE when the count is marked N/A. On `Oyster_Measurements`, `shell_height_uncertain` is TRUE for flagged readings, and `shell_height_mm` stays numeric.

Visual observations and shell samples each have an optional Module type field with Bags, Gabion, Corral and Other. The `module_type` column records the type for each row in `Visual_Observations` and `Oyster_Samples`. The visual `reef_type` column retains older records' values.

In `Species_Observations`, `fouling_load` records Low, Medium or High for each rated species from Ivory barnacles through Algae. The sample-level export column is retained for older records and stays blank for new samples.

**Save location:** **Choose save location** opens a Save As picker in supported desktop browsers over HTTPS or localhost. The workbook download button works through normal browser download controls in other browsers; configure the browser to ask where to save the file when needed. The app cannot choose a directory on a user's computer through a server-side path selector.

No finalized data is written to a database or permanent server file. Download the workbook before closing the application.

Draft and backup controls and browser draft persistence are currently disabled. Keep the workbook before closing or refreshing the app.

## Checks

```powershell
Rscript --vanilla scripts/check.R
node --test tests/js/form-state.test.cjs tests/js/workbook-downloads.test.cjs
Rscript --vanilla scripts/build_and_check.R
```

See [DEPLOYMENT.md](DEPLOYMENT.md) for deployment and browser save behavior, and [DEPLOYMENT_TEST_RESULTS.md](DEPLOYMENT_TEST_RESULTS.md) for acceptance results and repeatable browser tests.
