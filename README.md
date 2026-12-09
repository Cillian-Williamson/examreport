# ExamReport

Local examination reporting and external examiner documentation for the UCC School of Mathematical Sciences. Pilot v0.3.3.

**[Download the one-page quick-start guide (PDF)](docs/ExamReport_Quick_Start_Guide.pdf)** · [Download application (ZIP)](https://github.com/Cillian-Williamson/examreport/archive/refs/heads/main.zip) · [Data protection](PRIVACY.md)

## Getting started (Windows)

Follow the PDF guide for installation, desktop shortcut creation and report generation. Standard [R for Windows](https://cran.r-project.org/bin/windows/base/) is required; RStudio, Git and a GitHub account are not. Extract the ZIP to an approved permanent folder, run `Setup.bat` once (CRAN internet access required), then use the desktop shortcut to `Launch.bat`. Keep the console open while working and close it when finished.

Input: DMIS > Module Results > `MR005_Module_Actual_Marks_inc_Qual_Code and_Percentage`, exported as .xlsx. Use one workbook per module code per batch. Source and fresh destination folders must exist, be separate and outside the application directory. Folder addresses can be browsed or pasted, including Windows Copy as path quotes.

## Reports

All six are selected by default; deselect any not required.

| Report | Output |
|---|---|
| 1. Overall ranked module marks | Per module |
| 2. Ranked module marks by programme (including cohort counts) | Per module |
| 3. Module summary statistics and grade charts | Per module |
| 4. Programme performance summary and comparative charts | Per module |
| 5. Borderline marks and exceptions | Per module |
| 6. School-wide examination summary | One PDF per batch |

Five successful modules with all options selected produce 26 PDFs. Report 6 is saved in the destination root and can run independently. Existing module folders and summary PDFs are not overwritten. No cleaned student CSV is saved.

## Interpretation and checks

Numeric Total/100 marks are used regardless of judgement codes. Missing marks are excluded from distributions and listed in Report 5; modules without numeric marks fail processing. Hard fail: below 30%; soft fail: 30% to below 40%. Report 5 flags exact marks 29, 39, 49, 59, 69 and proposed review ranges [38,40), [48,50), [58,60), [68,70). No marks are changed.

Report 6 includes successful workbooks only, separates academic years and sessions, discloses failed workbook counts and counts marked module enrolments rather than unique students. Duplicate module codes in a batch are rejected. Check all processing results and verify marks and counts against official records before sharing.

## Updates and troubleshooting

For ZIP installations, close the app, extract the updated ZIP into a new approved application folder, run Setup.bat if needed and recreate the shortcut. Retain the old version until the new one is checked.

If setup fails, check R installation and CRAN access with IT. If reporting fails, check the export format, folder permissions and existing outputs; retry with a fresh destination.

## Data protection

Reporting runs locally. Use approved institutional storage; never upload student records or generated examination reports to GitHub. See [PRIVACY.md](PRIVACY.md). This pilot has not undergone formal security audit or institutional approval.

## Development

After setup, run `Rscript tests/smoke.R` from the repository root using synthetic workbooks only. Future development: assessment component weightings, distributions, missingness and correlations, validated against varied MR005 exports.
