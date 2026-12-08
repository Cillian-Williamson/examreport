source("R/reporting.R")
source("examples/create_example.R")
out <- tempfile(); dir.create(out)
for(f in list.files("examples/synthetic",full.names=TRUE,pattern="\\.xlsx$")){
 x <- read_module(f); stopifnot(nrow(x$data)==65,min(x$data$module_percent)==0,max(x$data$module_percent)==100)
 process_module(f,out)
}
stopifnot(length(list.files(out,recursive=TRUE,pattern="\\.pdf$"))==4)
unlink(out,recursive=TRUE)
cat("Smoke tests passed\n")
