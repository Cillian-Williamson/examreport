userlib <- Sys.getenv("R_LIBS_USER")
userlib <- strsplit(userlib,.Platform$path.sep,fixed=TRUE)[[1]][1]
if(is.na(userlib)||!nzchar(userlib)) stop("R_LIBS_USER is not configured")
dir.create(userlib,recursive=TRUE,showWarnings=FALSE)
if(file.access(userlib,2)!=0) stop("Personal R library is not writable: ",userlib)
.libPaths(c(userlib,.libPaths()))
packages <- c("shiny","shinyFiles","readxl","dplyr","stringr","ggplot2","gridExtra","writexl")
missing <- packages[!vapply(packages,requireNamespace,logical(1),quietly=TRUE)]
if(length(missing)) install.packages(missing,lib=userlib,repos="https://cloud.r-project.org")
if(!all(vapply(packages,requireNamespace,logical(1),quietly=TRUE))) stop("Some packages could not be installed")
cat("Setup complete. Run Launch.bat.\n")
