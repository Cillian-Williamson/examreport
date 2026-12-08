library(shiny)
library(shinyFiles)
source("R/reporting.R")
ui <- fluidPage(
 tags$head(tags$link(rel="stylesheet",href="styles.css")),
 div(class="hero",div(class="brand",icon("chart-bar")," ExamReport"),div(class="subtitle","Examination reporting, made simple"),div(class="profile","UCC School of Mathematical Sciences | Pilot")),
 div(class="privacy",icon("shield-alt"),span("Local processing. Student records are not sent to GitHub or external servers. Choose approved folders outside the application.")),
 fluidRow(
 column(6,div(class="panel-card",h3(icon("folder-open")," 1. Source files"),p("Choose the folder containing your examination Excel workbooks."),div(class="hint",strong("How to obtain the files from UCC DMIS"),tags$ol(tags$li("Open DMIS > Module Results."),tags$li(tags$code("MR005_Module_Actual_Marks_inc_Qual_Code and_Percentage")),tags$li("Run the report for each required module and export it as an Excel (.xlsx) file."),tags$li("Save the exported workbooks together in an approved folder outside ExamReport."))),shinyDirButton("src","Choose Excel folder","Select source folder",class="btn btn-default"),div(class="path",textOutput("source")))),
 column(6,div(class="panel-card",h3(icon("folder")," 2. Destination"),p("Choose a fresh folder for the generated PDF reports."),shinyDirButton("dst","Choose reports folder","Select destination folder",class="btn btn-default"),div(class="path",textOutput("destination"))))),
 div(class="panel-card",h3(icon("sliders-h")," 3. Report options"),
 fluidRow(column(6,checkboxInput("rank","Ranked marks by programme",TRUE),p(class="hint","Student numbers and marks, ranked within each programme.")),column(6,checkboxInput("stats","Module summary statistics",TRUE),p(class="hint","Descriptive statistics and grade distribution charts."))),
 p(class="hint","Numeric marks are included regardless of judgement; missing marks are excluded."),
 actionButton("run","Generate reports",icon=icon("play"),class="btn-primary")),
 div(class="panel-card",h3(icon("tasks")," 4. Review results"),p("Check the outcome for each workbook before sharing reports."),tableOutput("results"),actionButton("open","Open reports folder",icon=icon("folder-open"))),
 div(class="footer","ExamReport | Pilot v0.2.2 | Keep examination records in approved institutional storage.")
)
server <- function(input,output,session){
 roots <- shinyFiles::getVolumes()
 shinyDirChoose(input,"src",roots=roots,session=session)
 shinyDirChoose(input,"dst",roots=roots,session=session)
 src <- reactive({if(is.list(input$src)) as.character(parseDirPath(roots,input$src)) else ""})
 dst <- reactive({if(is.list(input$dst)) as.character(parseDirPath(roots,input$dst)) else ""})
 output$source <- renderText(if(nzchar(src())) src() else "No folder selected")
 output$destination <- renderText(if(nzchar(dst())) dst() else "No folder selected")
 results <- reactiveVal(NULL)
 output$results <- renderTable(results(),striped=TRUE,hover=TRUE,spacing="m")
 observeEvent(input$run,{
 if(!dir.exists(src())||!dir.exists(dst())||!any(c(input$rank,input$stats))){showNotification("Select both folders and at least one report.",type="error");return()}
 if(protected_path(dst()) || protected_path(src())) {showNotification("Choose folders outside the ExamReport application directory.",type="error");return()}
 f <- list.files(src(),pattern="\\.xlsx$",full.names=TRUE,ignore.case=TRUE)
 f <- f[!startsWith(basename(f),"~$")]
 if(!length(f)){showNotification("No Excel workbooks found.",type="error");return()}
 results(NULL)
 withProgress(message="Generating reports",value=0,{
 for(i in seq_along(f)){
 msg <- tryCatch(process_module(f[i],dst(),input$rank,input$stats),error=function(e) "FAILED: Check workbook format, marks and destination; no diagnostic data retained.")
 results(rbind(results(),data.frame(File=basename(f[i]),Status=if(startsWith(msg,"FAILED")) "Needs attention" else "Complete",Result=msg)))
 incProgress(1/length(f))
 }
 })
 })
 observeEvent(input$open,{if(dir.exists(dst())){if(.Platform$OS.type=="windows") shell.exec(normalizePath(dst())) else browseURL(dst())}})
}
shinyApp(ui,server)
