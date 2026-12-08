packages <- c("shiny","shinyFiles","readxl","dplyr","stringr","ggplot2","gridExtra","writexl")
missing <- packages[!vapply(packages,requireNamespace,logical(1),quietly=TRUE)]
if(length(missing)) install.packages(missing,repos="https://cloud.r-project.org")
if(!all(vapply(packages,requireNamespace,logical(1),quietly=TRUE))) stop("Some packages could not be installed")
cat("Setup complete. Run Launch.bat.\n")
