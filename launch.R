userlib <- Sys.getenv("R_LIBS_USER")
.libPaths(c(strsplit(userlib,.Platform$path.sep,fixed=TRUE)[[1]],.libPaths()))
shiny::runApp(".",host="127.0.0.1",launch.browser=TRUE)
