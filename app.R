library(shiny)
library(shinyFiles)
source("R/reporting.R")
ui <- fluidPage(
 tags$head(tags$style(HTML("body{background:#f4f6f8;color:#233143}.container-fluid{max-width:1000px}.well{background:white;border:1px solid #ddd}.btn-primary{background:#8c1732;border-color:#8c1732}"))),
 titlePanel("ExamReport"),
 tags$p("Automated Examination Reporting | UCC SoMS profile"),
 wellPanel(h3("1. Select folders"),
 shinyDirButton("src","Choose Excel folder","Select source folder"),textOutput("source"),
 shinyDirButton("dst","Choose reports folder","Select destination folder"),textOutput("destination")),
 wellPanel(h3("2. Report options"),
 checkboxInput("rank","Ranked marks by programme",TRUE),
 checkboxInput("stats","Module summary statistics",TRUE),
 checkboxInput("csv","Export student numbers and marks (CSV)",FALSE),
 tags$p("Numeric marks are included regardless of judgement. Missing marks are excluded. Use a fresh output folder."),
 actionButton("run","Generate Reports",class="btn-primary")),
 wellPanel(h3("3. Results"),tableOutput("results"),actionButton("open","Open reports folder")),
 tags$p("All processing takes place locally. Version 0.1.0 — pilot build.")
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
 output$results <- renderTable(results())
 observeEvent(input$run,{
 if(!dir.exists(src())||!dir.exists(dst())||!any(c(input$rank,input$stats,input$csv))){showNotification("Select both folders and at least one report.",type="error");return()}
 f <- list.files(src(),pattern="\\.xlsx$",full.names=TRUE,ignore.case=TRUE)
 f <- f[!startsWith(basename(f),"~$")]
 if(!length(f)){showNotification("No Excel workbooks found.",type="error");return()}
 results(NULL)
 withProgress(message="Generating reports",value=0,{
 for(i in seq_along(f)){
 msg <- tryCatch(process_module(f[i],dst(),input$rank,input$stats,input$csv),error=function(e) paste("FAILED:",conditionMessage(e)))
 results(rbind(results(),data.frame(File=basename(f[i]),Result=msg)))
 incProgress(1/length(f))
 }
 })
 })
 observeEvent(input$open,{if(dir.exists(dst())){if(.Platform$OS.type=="windows") shell.exec(normalizePath(dst())) else browseURL(dst())}})
}
shinyApp(ui,server)
