source("R/reporting.R")
source("examples/create_example.R")
out <- tempfile(); dir.create(out)
for(f in list.files("examples/synthetic",full.names=TRUE,pattern="\\.xlsx$")){
 x <- read_module(f); stopifnot(nrow(x$data)==65,min(x$data$module_percent)==0,max(x$data$module_percent)==100)
 process_module(f,out,programme=TRUE,exceptions=TRUE)
}
stopifnot(length(list.files(out,recursive=TRUE,pattern="\\.pdf$"))==10)
unlink(out,recursive=TRUE)
stopifnot(identical(review_flags(c(29,30,39,40,49,59,69,NA)),c("Hard fail / Review 9","Soft fail","Soft fail / Review 9","","Review 9","Review 9","Review 9","Missing numeric mark")))
cat("Smoke tests passed\n")
