# ExamReport

A local R Shiny application for automated examination reporting and external examiner documentation. Developed for the UCC School of Mathematical Sciences. Current pilot: v0.3.3.

## Getting started (Windows)

1. Install [R for Windows](https://cran.r-project.org/bin/windows/base/) if needed. RStudio and Git are not required.
2. Select **Code > Download ZIP** on this repository and extract the archive to an approved permanent application folder.
3. Double-click `Setup.bat` once to install required R packages (internet access to CRAN required).
4. Double-click `Launch.bat`, or create a desktop shortcut to it. Keep the console window open while using the app.

See the [user guide](USER_GUIDE.md) for DMIS exports, folder selection, shortcuts, updates and troubleshooting.

## Reports

All six reports are selected by default; deselect any not required.

| Report | Output |
|---|---|
| 1. Overall ranked module marks | Per module |
| 2. Ranked module marks by programme | Per module |
| 3. Module summary statistics | Per module |
| 4. Programme performance summary | Per module |
| 5. Borderline marks and exceptions | Per module |
| 6. School-wide examination summary | One PDF per batch |

Input: UCC DMIS MR005 Excel exports. Output: PDFs in a separate approved destination folder. Existing module folders and summary PDFs are not overwritten.

## Data handling and limitations

Reporting runs locally. Never upload examination records or generated reports to this repository. See [data handling](PRIVACY.md). Numeric marks are used regardless of judgement codes; verify reports against official records before use. This is pilot software, not a formally audited or institutionally approved system.

## Development

From the repository root, run `Rscript tests/smoke.R` after setup to exercise synthetic workbooks. Do not use real student records in repository tests. Assessment component analysis is deferred.
