# Resolve existing paths, including ordinary symlinks, before comparison.
app_root <- normalizePath(getwd(),winslash="/",mustWork=TRUE)
protected_path <- function(path) {
 if(length(path)!=1L || !dir.exists(path)) return(TRUE)
 p <- normalizePath(path,winslash="/",mustWork=TRUE)
 root <- app_root
 if(.Platform$OS.type=="windows") {p <- tolower(p); root <- tolower(root)}
 p == root || startsWith(p,paste0(root,"/"))
}
library(readxl)
library(dplyr)
library(stringr)
library(ggplot2)
library(gridExtra)
library(grid)
read_module <- function(path) {
 raw <- read_excel(path,col_names=FALSE,.name_repair="minimal",col_types="text")
 h <- which(apply(raw,1,function(x) any(str_detect(x,regex("Student No",ignore_case=TRUE)),na.rm=TRUE)))[1]
 if(is.na(h)||h<2) stop("Student No header not found")
 a <- as.character(unlist(raw[h-1,])); b <- as.character(unlist(raw[h,]))
 a[is.na(a)] <- ""; b[is.na(b)] <- ""
 nm <- paste(a,b,sep="_") |> str_replace_all("/","_out_of_") |> str_replace_all("%","percent") |> str_replace_all("[^A-Za-z0-9_]","_") |> str_replace_all("_+","_") |> str_replace_all("^_|_$","")
 nm[nm==""] <- paste0("col_",which(nm==""))
 names(raw) <- make.unique(tolower(nm))
 d <- raw[-seq_len(h),]
 p <- grep("qual|prog",names(d))[1]; s <- grep("student.*no",names(d))[1]; m <- grep("total_out_of_100_mark",names(d))[1]
 if(anyNA(c(p,s,m))) stop("Required columns missing")
 meta <- as.character(raw[[1]][seq_len(h-1)])
 code <- str_extract(meta[grepl("Module Selected",meta)],"[A-Z]{2,}[0-9]{3,}")[1]
 if(is.na(code)) stop("Module code missing")
 year <- str_extract(meta[grepl("Academic Year",meta)],"[0-9]{4}([_/-][0-9]{4})?")[1]
 sem <- str_extract(meta[grepl("Exam Month Selected|Semester",meta)],"[0-9]+\\s*-\\s*[A-Za-z]+")[1]
 z <- data.frame(programme=trimws(d[[p]]),student_no=trimws(d[[s]]),module_percent=suppressWarnings(as.numeric(gsub("[%,]","",d[[m]]))))
 z <- z[!is.na(z$student_no)&nzchar(z$student_no)&!is.na(z$programme)&nzchar(z$programme)&!grepl("Total Headcount|Average|Summary",z$programme,ignore.case=TRUE),]
 excluded <- sum(is.na(z$module_percent)); z <- distinct(z[!is.na(z$module_percent),])
 if(!nrow(z)) stop("No numeric student marks")
 if(any(!is.finite(z$module_percent)|z$module_percent<0|z$module_percent>100)) stop("Marks outside 0-100")
 if(anyDuplicated(z[c("student_no","programme")])) stop("Conflicting duplicate records")
 list(code=code,year=year,semester=sem,data=z,excluded=excluded)
}
rank_report <- function(z,code,path) {
 pdf(path,width=8.27,height=11.69); on.exit(dev.off())
 for(p in sort(unique(z$programme))) {
 d <- z[z$programme==p,] |> arrange(desc(module_percent),student_no)
 t <- data.frame(Rank=seq_len(nrow(d)),"Student No"=d$student_no,"Module Mark (%)"=round(d$module_percent,1),check.names=FALSE)
 pages <- split(t,ceiling(seq_len(nrow(t))/30))
 for(i in seq_along(pages)) {
 grid.newpage()
 grid.text(paste("Report 1: Ranked Module Marks -",code),y=.96,gp=gpar(fontsize=14,fontface="bold"))
 grid.text(paste(p," | Page",i,"of",length(pages)),y=.92,gp=gpar(fontsize=10))
 g <- tableGrob(pages[[i]],rows=NULL,theme=ttheme_default(base_size=9,padding=unit(c(2,3),"mm"),core=list(bg_params=list(col="grey75")),colhead=list(bg_params=list(col="grey75"))))
 pushViewport(viewport(x=.5,y=.88,just=c("center","top"),height=sum(g$heights),width=sum(g$widths))); grid.draw(g); popViewport()
 }
 }
}
stats_report <- function(x,path) {
 z <- x$data; v <- z$module_percent
 t <- data.frame(Statistic=c("Module Code","Semester","Academic Year","Student Count","Mean","Standard Deviation","Minimum","Q1","Median","Q3","Maximum"),Value=c(x$code,x$semester,x$year,length(v),round(c(mean(v),sd(v),min(v),quantile(v,.25),median(v),quantile(v,.75),max(v)),1)))
 z$band <- cut(v,c(0,30,40,50,70,Inf),right=FALSE,labels=c("0-29%","30-39%","40-49%","50-69%","70-100%"))
 z$decile <- cut(v,c(seq(0,90,10),Inf),right=FALSE,labels=c(paste0(seq(0,80,10),"-",seq(9,89,10)),"90-100"))
 pie <- count(z,band) |> mutate(label=paste0(round(100*n/sum(n),1),"%"))
 a <- ggplot(pie,aes("",n,fill=band))+geom_col(color="white")+geom_text(aes(label=label),position=position_stack(vjust=.5),size=3)+coord_polar(theta="y")+theme_void()+labs(title="Students by Grade Band",fill="Band")
 b <- ggplot(z,aes(band))+geom_bar(fill="steelblue")+scale_x_discrete(drop=FALSE)+theme_minimal(base_size=10)+labs(title="Grade Classification Bands",x=NULL,y="Students")
 c <- ggplot(z,aes(decile))+geom_bar(fill="steelblue")+scale_x_discrete(drop=FALSE)+theme_minimal(base_size=10)+theme(axis.text.x=element_text(angle=45,hjust=1))+labs(title="Grade Deciles",x=NULL,y="Students")
 pdf(path,width=11.69,height=8.27); on.exit(dev.off())
 grid.newpage()
 grid.draw(arrangeGrob(tableGrob(t,rows=NULL,theme=ttheme_default(base_size=9,padding=unit(c(1,2),"mm"))),a,b,c,ncol=2,top=textGrob(paste("Report 2: Module Statistics -",x$code),gp=gpar(fontsize=15,fontface="bold")),bottom=textGrob("Numeric marks only; judgement codes are not filtered.",gp=gpar(fontsize=9))))
}
process_module <- function(path,out,rank=TRUE,stats=TRUE,csv=FALSE) {
 if(protected_path(out)) stop("Output must be outside application directory")
 x <- read_module(path); dest <- file.path(out,x$code)
 if(file.exists(dest)||dir.exists(dest)) stop("Module output folder already exists; choose a fresh destination")
 tmp <- tempfile("examreport-",tmpdir=out); dir.create(tmp); on.exit(unlink(tmp,recursive=TRUE))
 if(rank) rank_report(x$data,x$code,file.path(tmp,paste0(x$code,"_Report_1_ranked_marks_by_programme.pdf")))
 if(stats) stats_report(x,file.path(tmp,paste0(x$code,"_Report_2_module_statistics.pdf")))
 if(csv) write.csv(x$data,file.path(tmp,paste0(x$code,"_cleaned_student_data.csv")),row.names=FALSE)
 if(!file.rename(tmp,dest)) stop("Could not save module folder")
 paste(x$code,":",nrow(x$data),"numeric marks;",x$excluded,"missing marks excluded")
}
