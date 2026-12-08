# ExamReport pilot
Extract the application into an approved local folder. Double-click Setup.bat once (internet access to CRAN is required). Double-click Launch.bat to open the application. Keep its console window open while working; close it when finished.

Choose the folder containing UCC Excel exports and a fresh destination folder. Select reports and click Generate Reports. Review every result, then click Open reports folder. Each successful module has its own folder. Existing module folders are not overwritten. Only PDF reports are generated; no cleaned student CSV is saved.

All processing is local. Do not upload student records or reports to GitHub. Numeric Total/100 marks are used; missing marks are excluded and judgement codes are not filtered. Verify counts and marks against official records before use. This pilot is not yet validated on managed university PCs.

## Obtain source workbooks from UCC DMIS

1. Open DMIS > Module Results.
2. Select `MR005_Module_Actual_Marks_inc_Qual_Code and_Percentage`.
3. Run the report for each module required and export each as an Excel (.xlsx) file.
4. Save the workbooks together in an approved folder outside the application directory. Select that folder in ExamReport. No renaming is required.

## Available reports

1. Overall ranked module marks
2. Ranked module marks by programme
3. Module summary statistics
4. Programme performance summary
5. Borderline marks and exceptions (includes missing numeric marks; judgement codes are not interpreted)

Reports 1–3 are selected by default. Report 5 uses proposed review ranges [38,40), [48,50), [58,60), [68,70), plus hard/soft fails and exact marks 29, 39, 49, 59, 69. No marks are changed. All reports require at least one numeric mark in the module.

## Future development

Assessment component statistics: dynamically identify component weightings, distributions, missingness and correlations; validate against varied MR005 exports before implementation.

## Report 6: School-wide examination summary
Select this optional report to generate one PDF in the destination root, including successful modules only. It can run independently of reports 1–5. Academic years and sessions are separated; duplicate module codes in a batch are rejected. Counts are marked module enrolments, not unique students. Failed workbook counts are disclosed. Existing summary PDFs are not overwritten.

Folder addresses can also be typed or pasted directly into the editable address fields. Windows Explorer Copy as path (including surrounding double quotes) is supported. Both folders must already exist and must be separate.
