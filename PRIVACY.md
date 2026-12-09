# Data handling
ExamReport is a local Shiny application bound to 127.0.0.1. It reads Excel files directly from selected folders and writes reports to the selected destination. It does not intentionally transmit records, use telemetry, or persist student marks in browser cookies or local storage. Browser session state includes selected paths and workbook filenames and aggregate processing results.

Source and destination folders within the application directory are rejected in the interface; the reporting engine also rejects destinations within that directory. This is not an operating-system access control. Git ignore patterns are a secondary safeguard, not a guarantee against forced commits or previously tracked files.

Use approved institutional storage. Reports and temporary report files contain confidential data. Temporary report folders are normally removed on completion or handled errors; crashes may leave files behind. Operating system backups, browser extensions, network drives and sync services are outside the application's control. Installation and updates require internet access; routine reporting is designed to work offline.

No formal security audit or institutional approval has been completed. Do not commit student data, even anonymised extracts, without institutional authorisation.

All six reports are selected by default. Reports 1, 2 and 5 include student identifiers; other reports contain aggregate statistics that may still be confidential, especially for small cohorts. Report 6 consolidates successful modules without individual identifiers. Review the intended recipients and deselect reports that are not required. Folder addresses entered or pasted into the interface remain subject to the same application-directory checks.
