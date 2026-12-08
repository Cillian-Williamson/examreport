# ExamReport pilot
Extract the application into an approved local folder. Double-click Setup.bat once (internet access to CRAN is required). Double-click Launch.bat to open the application. Keep its console window open while working; close it when finished.

Choose the folder containing UCC Excel exports and a fresh destination folder. Select reports and click Generate Reports. Review every result, then click Open reports folder. Each successful module has its own folder. Existing module folders are not overwritten. Only PDF reports are generated; no cleaned student CSV is saved.

All processing is local. Do not upload student records or reports to GitHub. Numeric Total/100 marks are used; missing marks are excluded and judgement codes are not filtered. Verify counts and marks against official records before use. This pilot is not yet validated on managed university PCs.

## Obtain source workbooks from UCC DMIS

1. Open DMIS > Module Results.
2. Select `MR005_Module_Actual_Marks_inc_Qual_Code and_Percentage`.
3. Run the report for each module required and export each as an Excel (.xlsx) file.
4. Save the workbooks together in an approved folder outside the application directory. Select that folder in ExamReport. No renaming is required.
