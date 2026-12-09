# ExamReport user guide — pilot v0.3.3

## 1. Install once (Windows)

- Install [R for Windows](https://cran.r-project.org/bin/windows/base/) if it is not already available. RStudio, Git and a GitHub account are not required. Contact IT if installation is restricted.
- Open [ExamReport on GitHub](https://github.com/Cillian-Williamson/examreport), select **Code > Download ZIP**, then right-click the ZIP and choose **Extract All**.
- Move the extracted folder to an approved permanent location, e.g. Documents/ExamReport, subject to local IT policy.
- Double-click `Setup.bat` to install required R packages into your personal R library. Internet access to CRAN is required.
- Right-click `Launch.bat` and select **Show more options** (if shown) > **Send to > Desktop (create shortcut)**. Rename the shortcut **ExamReport**. Do not move the batch file itself.

## 2. Obtain source workbooks

1. Open UCC DMIS > Module Results.
2. Select `MR005_Module_Actual_Marks_inc_Qual_Code and_Percentage`.
3. Run the report for each required module and export as Excel (.xlsx).
4. Save the workbooks together in an approved folder outside the application. No renaming is required. Use one workbook per module code per batch.

## 3. Generate reports

- Open the ExamReport desktop shortcut (or double-click Launch.bat). Keep the console window open.
- Choose the Excel source folder and a fresh reports destination folder, or type/paste their addresses directly. Windows Explorer Copy as path, including surrounding quotes, is supported. Both folders must exist, be separate and outside the application directory.
- All six reports are selected by default. Deselect any not needed.
- Click **Generate reports**, check every result and the PDF count, then click **Open reports folder**.
- Close the console when finished.

## Available reports

| Report | Contents |
|---|---|
| 1 | Overall ranked module marks |
| 2 | Ranked module marks by programme, including cohort counts |
| 3 | Module summary statistics and grade distribution charts |
| 4 | Programme performance summary and comparative charts |
| 5 | Borderline marks and exceptions |
| 6 | School-wide examination summary |

Reports 1–5 are saved in individual module folders. Report 6 is saved in the destination root and can be generated independently. Five successful modules with all options selected produce 26 PDFs. Existing module folders and summary PDFs are not overwritten. No cleaned student CSV is saved.

## Interpretation and checks

Numeric Total/100 marks are used regardless of judgement codes. Missing numeric marks are excluded from mark distributions and listed in Report 5. Modules without any numeric marks fail processing. Hard fail means below 30%; soft fail means 30% to below 40%. Report 5 flags exact marks 29, 39, 49, 59, 69 and proposed review ranges [38,40), [48,50), [58,60), [68,70). Flags are for review only; no marks are changed.

Report 6 includes successful workbooks only, separates academic years and sessions, discloses failed workbook counts and uses module enrolments rather than unique students. Duplicate module codes in a batch are rejected. Verify marks and counts against official records before sharing.

## Updates and troubleshooting

For ZIP installations, close ExamReport, download and extract the updated version into a new approved application folder, run Setup.bat if needed and recreate the shortcut to the new Launch.bat. Do not copy student records into the application folder. Retain the old version until the new one is checked.

If setup fails, check R installation and CRAN access with IT. If reporting fails, check the DMIS export format, folder permissions and whether output already exists; retry with a fresh destination. Do not send confidential workbooks or reports to GitHub.

## Data protection

Use approved institutional storage for all examination records and reports. Reporting runs locally; see [PRIVACY.md](PRIVACY.md). The pilot has not undergone formal security audit or institutional approval.

## Future development

Assessment component statistics: dynamically identify component weightings, distributions, missingness and correlations; validate against varied MR005 exports before implementation.
