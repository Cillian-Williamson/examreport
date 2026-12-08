library(shiny)
library(shinyFiles)
source("R/reporting.R")
ui <- fluidPage(
 tags$head(tags$link(rel="stylesheet",href="styles.css")),
 div(class="hero",div(class="brand",icon("chart-bar")," ExamReport"),div(class="subtitle","Module Examination Reports"),div(class="profile","UCC School of Mathematical Sciences | Pilot")),
 div(class="privacy",icon("shield-alt"),span("Local processing. Student records are not sent to GitHub or external servers. Choose approved folders outside the application.")),
 fluidRow(
 column(6,div(class="panel-card",h3(icon("folder-open")," 1. Source files"),p("Choose the folder containing your examination Excel workbooks."),div(class="hint",strong("How to obtain the files from UCC DMIS"),tags$ol(tags$li("Open DMIS > Module Results."),tags$li(tags$code("MR005_Module_Actual_Marks_inc_Qual_Code and_Percentage")),tags$li("Run the report for each required module and export it as an Excel (.xlsx) file."),tags$li("Save the exported workbooks together in an approved folder outside ExamReport."))),shinyDirButton("src","Choose Excel folder","Select source folder",class="btn btn-default"),textInput("source_path","Excel folder address",placeholder="Type or paste a folder path",width="100%"))),
 column(6,div(class="panel-card",h3(icon("folder")," 2. Destination"),p("Choose a fresh folder for the generated PDF reports."),shinyDirButton("dst","Choose reports folder","Select destination folder",class="btn btn-default"),textInput("destination_path","Reports folder address",placeholder="Type or paste a folder path",width="100%")))),
 div(class="panel-card",h3(icon("sliders-h")," 3. Report options"),
 fluidRow(column(6,checkboxInput("overall","1. Overall ranked module marks",TRUE),checkboxInput("rank","2. Ranked module marks by programme",TRUE),checkboxInput("stats","3. Module summary statistics",TRUE)),column(6,checkboxInput("programme","4. Programme performance summary",FALSE),checkboxInput("exceptions","5. Borderline marks and exceptions",FALSE),checkboxInput("school","6. School-wide examination summary (one PDF per batch)",FALSE))),
 p(class="hint","Numeric marks are included regardless of judgement; missing marks are excluded except in Report 5."),
 actionButton("run","Generate reports",icon=icon("play"),class="btn-primary")),
 div(class="panel-card",h3(icon("tasks")," 4. Review results"),p("Check the outcome for each workbook before sharing reports."),uiOutput("run_summary"),tableOutput("results"),actionButton("open","Open reports folder",icon=icon("folder-open"))),
 div(class="footer","ExamReport | Pilot v0.3.2 | Keep examination records in approved institutional storage.")
)
server <- function(input,output,session){
 roots <- shinyFiles::getVolumes()
 shinyDirChoose(input,"src",roots=roots,session=session)
 shinyDirChoose(input,"dst",roots=roots,session=session)
 clean_path <- function(p) {
 if(is.null(p)||length(p)!=1L||is.na(p)) return("")
 p <- trimws(p)
 if(startsWith(p,'"') && endsWith(p,'"') && nchar(p)>=2L) p <- substr(p,2,nchar(p)-1L)
 if(nzchar(p)&&dir.exists(p)) normalizePath(p,winslash="/",mustWork=TRUE) else p
 }
 observeEvent(input$src,{
 if(is.list(input$src)) {
 p <- as.character(parseDirPath(roots,input$src))
 if(length(p)==1L && dir.exists(p)) updateTextInput(session,"source_path",value=p)
 }
 },ignoreInit=TRUE)
 observeEvent(input$dst,{
 if(is.list(input$dst)) {
 p <- as.character(parseDirPath(roots,input$dst))
 if(length(p)==1L && dir.exists(p)) updateTextInput(session,"destination_path",value=p)
 }
 },ignoreInit=TRUE)
 src <- reactive(clean_path(input$source_path))
 dst <- reactive(clean_path(input$destination_path))
 results <- reactiveVal(NULL)
 summary <- reactiveVal(NULL)
 output$run_summary <- renderUI({
  s <- summary(); if(is.null(s)) return(NULL)
  metric <- function(label,value) column(4,div(class="run-metric",div(class="metric-label",label),div(class="metric-value",value)))
  div(class="run-summary",h4(icon(if(s$failed==0 && !s$school_failed) "check-circle" else "exclamation-circle"),if(s$failed==0 && !s$school_failed) "Report generation complete" else "Report generation finished with issues"),fluidRow(metric("Modules processed",paste(s$ok,"/",s$total)),metric("PDF reports generated",s$pdfs),metric("Processing time",sprintf("%.1f s",s$elapsed))),p(if(s$failed==0 && !s$school_failed) "All workbooks processed successfully." else paste(s$failed,"workbook(s) require attention.",if(s$school_failed) "School summary not saved." else "")))
 })
 output$results <- renderTable(results(),striped=TRUE,hover=TRUE,spacing="m")
 observeEvent(input$run,{
 if(!dir.exists(src())||!dir.exists(dst())){showNotification("Enter or choose two existing folders.",type="error");return()}
 if(identical(tolower(src()),tolower(dst()))){showNotification("Choose separate source and destination folders.",type="error");return()}
 if(!any(c(input$rank,input$stats,input$overall,input$programme,input$exceptions,input$school))){showNotification("Select both folders and at least one report.",type="error");return()}
 if(protected_path(dst()) || protected_path(src())) {showNotification("Choose folders outside the ExamReport application directory.",type="error");return()}
 f <- list.files(src(),pattern="\\.xlsx$",full.names=TRUE,ignore.case=TRUE)
 f <- f[!startsWith(basename(f),"~$")]
 if(!length(f)){showNotification("No Excel workbooks found.",type="error");return()}
 results(NULL); summary(NULL)
 started <- proc.time()[["elapsed"]]
 reports_per_module <- sum(c(input$rank,input$stats,input$overall,input$programme,input$exceptions))
 school_data <- list(); school_ok <- 0L; school_failed <- FALSE
 withProgress(message="Generating reports",value=0,{
 for(i in seq_along(f)){
 msg <- tryCatch({
 x <- if(input$school) read_module(f[i]) else NULL
 if(input$school && (!nrow(x$data)||x$code %in% names(school_data))) stop("Empty or duplicate module")
 msg <- if(reports_per_module>0) process_module(f[i],dst(),input$rank,input$stats,input$overall,input$programme,input$exceptions) else paste(x$code,":",nrow(x$data),"numeric marks;",x$excluded,"missing marks excluded")
 if(input$school) school_data[[x$code]] <- x
 msg
 },error=function(e) "FAILED: Check workbook format, marks and destination; no diagnostic data retained.")
 results(rbind(results(),data.frame(File=basename(f[i]),Status=if(startsWith(msg,"FAILED")) "Needs attention" else "Complete",Result=msg)))
 incProgress(1/length(f))
 }
 })
 ok <- sum(results()$Status=="Complete")
 if(input$school) {
 school_ok <- tryCatch({school_summary(school_data,dst(),length(f)-ok);1L},error=function(e) 0L)
 school_failed <- school_ok==0L
 results(rbind(results(),data.frame(File="School-wide summary",Status=if(school_failed) "Needs attention" else "Complete",Result=if(school_failed) "Summary not saved; check destination and successful modules." else "Report 6 saved in destination folder.")))
 }
 summary(list(ok=ok,total=length(f),failed=length(f)-ok,pdfs=ok*reports_per_module+school_ok,school_failed=school_failed,elapsed=proc.time()[["elapsed"]]-started))
 })
 observeEvent(input$open,{if(dir.exists(dst())){if(.Platform$OS.type=="windows") shell.exec(normalizePath(dst())) else browseURL(dst())}})
}
shinyApp(ui,server)
