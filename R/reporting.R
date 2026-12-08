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
 missing <- distinct(z[is.na(z$module_percent),]); excluded <- sum(is.na(z$module_percent)); z <- distinct(z[!is.na(z$module_percent),])
 
 if(any(!is.finite(z$module_percent)|z$module_percent<0|z$module_percent>100)) stop("Marks outside 0-100")
 if(anyDuplicated(z[c("student_no","programme")])) stop("Conflicting duplicate records")
 list(code=code,year=year,semester=sem,data=z,missing=missing,excluded=excluded)
}
rank_report <- function(z,code,path,year=NA_character_,semester=NA_character_) {
 pdf(path,width=8.27,height=11.69); on.exit(dev.off())
 cohorts <- as.data.frame(table(z$programme),stringsAsFactors=FALSE)
 names(cohorts) <- c("Programme","Students")
 cohorts <- rbind(cohorts,data.frame(Programme="Total",Students=nrow(z)))
 cover_pages <- split(cohorts,ceiling(seq_len(nrow(cohorts))/25))
 for(j in seq_along(cover_pages)) {
 grid.newpage()
 grid.text(paste("Report 2: Ranked Module Marks by Programme -",code),y=.95,gp=gpar(fontsize=16,fontface="bold"))
 grid.text(paste(year,semester,sep=" | "),y=.91,gp=gpar(fontsize=11))
 grid.text(paste("Programme cohort summary |",j,"of",length(cover_pages)),y=.87,gp=gpar(fontsize=12,fontface="bold"))
 g <- tableGrob(cover_pages[[j]],rows=NULL,theme=ttheme_default(base_size=10,padding=unit(c(3,3),"mm"),core=list(bg_params=list(col="grey75"))))
 pushViewport(viewport(x=.5,y=.83,just=c("center","top"),height=sum(g$heights),width=sum(g$widths))); grid.draw(g); popViewport()
 grid.text("Counts include numeric marks only; judgement codes are not filtered.",y=.16,gp=gpar(fontsize=9))
 grid.text("Hard fail: below 30% (red) | Soft fail: 30% to below 40% (yellow)",y=.12,gp=gpar(fontsize=10))
 grid.text("Review 9: marks of 29, 39, 49, 59 or 69. Marks are not amended.",y=.09,gp=gpar(fontsize=10))
 }
 for(p in sort(unique(z$programme))) {
 d <- z[z$programme==p,] |> arrange(desc(module_percent),student_no)
 flags <- ifelse(d$module_percent<30,"Hard fail",ifelse(d$module_percent<40,"Soft fail",""))
 nine <- d$module_percent %in% c(29,39,49,59,69)
 flags[nine] <- ifelse(nzchar(flags[nine]),paste(flags[nine],"/ Review 9"),"Review 9")
 t <- data.frame(Rank=seq_len(nrow(d)),"Student No"=d$student_no,"Module Mark (%)"=round(d$module_percent,1),"Review flag"=flags,check.names=FALSE)
 pages <- split(t,ceiling(seq_len(nrow(t))/30))
 for(i in seq_along(pages)) {
 grid.newpage()
 grid.text(paste("Report 2: Ranked Module Marks by Programme -",code),y=.96,gp=gpar(fontsize=14,fontface="bold"))
 grid.text(paste(p," | Page",i,"of",length(pages)),y=.92,gp=gpar(fontsize=10))
 g <- tableGrob(pages[[i]],rows=NULL,theme=ttheme_default(base_size=9,padding=unit(c(2,3),"mm"),core=list(bg_params=list(col="grey75")),colhead=list(bg_params=list(col="grey75"))))
 idx <- (i-1)*30+seq_len(nrow(pages[[i]]))
 marks <- d$module_percent[idx]
 for(k in seq_along(marks)) {
 if(marks[k]<40) {
 cell <- which(g$layout$name=="core-bg" & g$layout$t==k+1 & g$layout$l==3)
 for(q in cell) g$grobs[[q]]$gp$fill <- if(marks[k]<30) "#F7CCCC" else "#FFF0B3"
 }
 }
 pushViewport(viewport(x=.5,y=.88,just=c("center","top"),height=sum(g$heights),width=sum(g$widths))); grid.draw(g); popViewport()
 }
 }
}
stats_report <- function(x,path) {
 z <- x$data; v <- z$module_percent
 t <- data.frame(Statistic=c("Module Code","Semester","Academic Year","Student Count","Mean","Standard Deviation","Minimum","Q1","Median","Q3","Maximum"),Value=c(x$code,x$semester,x$year,length(v),round(c(mean(v),sd(v),min(v),quantile(v,.25),median(v),quantile(v,.75),max(v)),1)))
 z$band <- cut(v,c(0,30,40,50,70,Inf),right=FALSE,labels=c("0-29%","30-39%","40-49%","50-69%","70-100%"))
 z$decile <- cut(v,c(seq(0,90,10),Inf),right=FALSE,labels=c(paste0(seq(0,80,10),"-",seq(9,89,10)),"90-100"))
 pie <- count(z,band,.drop=FALSE) |> mutate(pct=100*n/sum(n),label=ifelse(pct>=5,paste0(round(pct,1),"%"),""))
 a <- ggplot(pie,aes("",n,fill=band))+geom_col(color="white")+geom_text(aes(label=label),position=position_stack(vjust=.5),size=3)+coord_polar(theta="y")+scale_fill_discrete(drop=FALSE,breaks=as.character(pie$band),labels=paste0(pie$band," (",round(pie$pct,1),"%)"))+theme_void()+theme(legend.text=element_text(size=8))+labs(title="Students by Grade Band",fill="Band")
 b <- ggplot(z,aes(band))+geom_bar(fill="steelblue")+scale_x_discrete(drop=FALSE)+theme_minimal(base_size=10)+labs(title="Grade Classification Bands",x=NULL,y="Students")
 c <- ggplot(z,aes(decile))+geom_bar(fill="steelblue")+scale_x_discrete(drop=FALSE)+theme_minimal(base_size=10)+theme(axis.text.x=element_text(angle=45,hjust=1))+labs(title="Grade Deciles",x=NULL,y="Students")
 pdf(path,width=11.69,height=8.27); on.exit(dev.off())
 grid.newpage()
 grid.draw(arrangeGrob(tableGrob(t,rows=NULL,theme=ttheme_default(base_size=9,padding=unit(c(1,2),"mm"))),a,b,c,ncol=2,top=textGrob(paste("Report 3: Module Statistics -",x$code),gp=gpar(fontsize=15,fontface="bold")),bottom=textGrob("Numeric marks only; judgement codes are not filtered.",gp=gpar(fontsize=9))))
}
review_flags <- function(v, borderline=FALSE) {
 f <- ifelse(is.na(v),"Missing numeric mark",ifelse(v<30,"Hard fail",ifelse(v<40,"Soft fail","")))
 add <- function(mask,label) { mask[is.na(mask)] <- FALSE; f[mask] <<- ifelse(nzchar(f[mask]),paste(f[mask],label,sep=" / "),label) }
 add(v %in% c(29,39,49,59,69),"Review 9")
 if(borderline) {
 add(v>=38 & v<40,"Pass borderline")
 add((v>=48 & v<50)|(v>=58 & v<60)|(v>=68 & v<70),"Classification borderline")
 }
 f
}
paged_table <- function(t,title,subtitle="",mark_col=NULL,marks=NULL,landscape=FALSE,rows=25) {
 if(!nrow(t)) {grid.newpage();grid.text(title,y=.95,gp=gpar(fontsize=15,fontface="bold"));grid.text("No matching records");return(invisible(NULL))}
 pages <- split(seq_len(nrow(t)),ceiling(seq_len(nrow(t))/rows))
 for(i in seq_along(pages)) {
 idx <- pages[[i]]; grid.newpage()
 grid.text(title,y=.96,gp=gpar(fontsize=14,fontface="bold"))
 grid.text(paste(subtitle,"| Page",i,"of",length(pages)),y=.92,gp=gpar(fontsize=10))
 g <- tableGrob(t[idx,,drop=FALSE],rows=NULL,theme=ttheme_default(base_size=9,padding=unit(c(2,2),"mm"),core=list(bg_params=list(col="grey75")),colhead=list(bg_params=list(col="grey75"))))
 if(!is.null(mark_col)) for(k in seq_along(idx)) {
 v <- marks[idx[k]]
 if(!is.na(v)&&v<40) for(q in which(g$layout$name=="core-bg"&g$layout$t==k+1&g$layout$l==mark_col)) g$grobs[[q]]$gp$fill <- if(v<30) "#F7CCCC" else "#FFF0B3"
 }
 pushViewport(viewport(x=.5,y=.88,just=c("center","top"),width=sum(g$widths),height=sum(g$heights)));grid.draw(g);popViewport()
 }
}
overall_report <- function(x,path) {
 d <- arrange(x$data,desc(module_percent),student_no,programme)
 pdf(path,width=11.69,height=8.27);on.exit(dev.off())
 t <- data.frame(Rank=seq_len(nrow(d)),Programme=d$programme,"Student No"=d$student_no,"Mark (%)"=round(d$module_percent,1),"Review flag"=review_flags(d$module_percent),check.names=FALSE)
 paged_table(t,paste("Report 1: Overall Ranked Module Marks -",x$code),paste(x$year,x$semester,"| Numeric marks only"),4,d$module_percent,TRUE,22)
}
programme_report <- function(x,path) {
 z <- x$data
 calc <- function(v) c(N=length(v),Mean=mean(v),Median=median(v),SD=sd(v),Min=min(v),Max=max(v),"Hard fail %"=100*mean(v<30),"Soft fail %"=100*mean(v>=30&v<40),"Pass %"=100*mean(v>=40),"70+ %"=100*mean(v>=70))
 groups <- split(z$module_percent,z$programme)
 t <- data.frame(Programme=c(names(groups),"Overall"),round(do.call(rbind,lapply(c(groups,list(z$module_percent)),calc)),1),check.names=FALSE,row.names=NULL)
 pdf(path,width=11.69,height=8.27);on.exit(dev.off())
 title <- paste("Report 4: Programme Performance Summary -",x$code)
 paged_table(t,title,"Numeric marks only; rates within programme",rows=22)
 z$band <- cut(z$module_percent,c(0,30,40,50,70,Inf),right=FALSE,labels=c("0-29%","30-39%","40-49%","50-69%","70-100%"))
 for(ps in split(names(groups),ceiling(seq_along(groups)/12))) {
 d <- z[z$programme %in% ps,]
 a <- ggplot(d,aes(programme,module_percent))+geom_boxplot()+geom_hline(yintercept=40,linetype=2,color="firebrick")+coord_flip(ylim=c(0,100))+theme_minimal()+labs(x=NULL,y="Mark (%)",title="Marks by programme")
 b <- ggplot(d,aes(programme,fill=band))+geom_bar(position="fill")+coord_flip()+scale_y_continuous(labels=function(v) paste0(100*v,"%"))+theme_minimal()+labs(x=NULL,y="Share of students",fill="Band",title="Grade distribution")
 grid.newpage();grid.draw(arrangeGrob(a,b,ncol=1,top=textGrob(title,gp=gpar(fontsize=14,fontface="bold"))))
 }
}
exceptions_report <- function(x,path) {
 d <- bind_rows(x$data,x$missing)
 d$flag <- review_flags(d$module_percent,TRUE)
 d <- arrange(d[nzchar(d$flag),],programme,module_percent,student_no)
 t <- data.frame(Programme=d$programme,"Student No"=d$student_no,"Mark (%)"=ifelse(is.na(d$module_percent),"Missing",as.character(round(d$module_percent,1))),"Review flags"=d$flag,check.names=FALSE)
 pdf(path,width=11.69,height=8.27);on.exit(dev.off())
 paged_table(t,paste("Report 5: Borderline Marks and Exceptions -",x$code),"Review only; judgement codes not interpreted",3,d$module_percent,TRUE,22)
}
process_module <- function(path,out,rank=TRUE,stats=TRUE,overall=TRUE,programme=FALSE,exceptions=FALSE) {
 if(protected_path(out)) stop("Output must be outside application directory")
 x <- read_module(path); if(!nrow(x$data)) stop("No numeric student marks"); dest <- file.path(out,x$code)
 if(file.exists(dest)||dir.exists(dest)) stop("Module output folder already exists; choose a fresh destination")
 tmp <- tempfile("examreport-",tmpdir=out); dir.create(tmp); on.exit(unlink(tmp,recursive=TRUE))
 if(rank) rank_report(x$data,x$code,file.path(tmp,paste0(x$code,"_Report_2_ranked_marks_by_programme.pdf")),year=x$year,semester=x$semester)
 if(stats) stats_report(x,file.path(tmp,paste0(x$code,"_Report_3_module_statistics.pdf")))
 if(overall) overall_report(x,file.path(tmp,paste0(x$code,"_Report_1_overall_ranked_marks.pdf")))
 if(programme) programme_report(x,file.path(tmp,paste0(x$code,"_Report_4_programme_performance.pdf")))
 if(exceptions) exceptions_report(x,file.path(tmp,paste0(x$code,"_Report_5_borderline_exceptions.pdf")))
 if(!file.rename(tmp,dest)) stop("Could not save module folder")
 paste(x$code,":",nrow(x$data),"numeric marks;",x$excluded,"missing marks excluded")
}

school_summary <- function(xs,out,failed=0L) {
 if(protected_path(out)) stop("Output must be outside application directory")
 if(!length(xs)) stop("No successful modules")
 dest <- file.path(out,"Report_6_school_wide_examination_summary.pdf")
 if(file.exists(dest)) stop("School summary already exists")
 tmp <- tempfile("school-summary-",tmpdir=out,fileext=".pdf")
 on.exit(unlink(tmp),add=TRUE)
 pdf(tmp,width=11.69,height=8.27)
 tryCatch({
 keys <- vapply(xs,function(x) paste(x$year,x$semester,sep=" | "),character(1))
 for(key in unique(keys)) {
 group <- xs[keys==key]
 calc <- function(x) {
 v <- x$data$module_percent
 data.frame(Module=x$code,N=length(v),Mean=round(mean(v),1),SD=round(sd(v),1),Hard=round(100*mean(v<30),1),Soft=round(100*mean(v>=30&v<40),1),Pass=round(100*mean(v>=40),1),First=round(100*mean(v>=70),1),Missing=x$excluded,Nines=sum(v %in% c(29,39,49,59,69)))
 }
 t <- bind_rows(lapply(group,calc))
 names(t) <- c("Module","N","Mean","SD","Hard %","Soft %","Pass %","70+ %","Missing","Review 9")
 z <- bind_rows(lapply(group,function(x) data.frame(module=x$code,mark=x$data$module_percent)))
 v <- z$mark
 title <- "Report 6: School-wide Examination Summary"
 subtitle <- paste(key,"|",nrow(t),"modules |",length(v),"marked enrolments |",failed,"failed workbooks in batch")
 paged_table(t,title,subtitle,rows=22)
 grid.newpage()
 grid.text(title,y=.95,gp=gpar(fontsize=16,fontface="bold"))
 grid.text(key,y=.90)
 grid.text(paste("Modules:",nrow(t)," | Marked module enrolments:",length(v)),y=.76,gp=gpar(fontsize=14))
 grid.text(sprintf("Enrolment-weighted mean: %.1f%% | Pass rate: %.1f%%",mean(v),100*mean(v>=40)),y=.66,gp=gpar(fontsize=14))
 grid.text(paste("Missing numeric marks:",sum(t$Missing)," | Review 9:",sum(t[["Review 9"]])),y=.56)
 grid.text(paste("Failed workbooks in entire batch:",failed),y=.46)
 grid.text("Scope: successfully processed input workbooks only; not necessarily the entire School.",y=.30)
 grid.text("Counts are module enrolments, not unique students. Judgement codes are not filtered.",y=.25)
 z$band <- cut(z$mark,c(0,30,40,50,70,Inf),right=FALSE,labels=c("0-29%","30-39%","40-49%","50-69%","70-100%"))
 for(ms in split(t$Module,ceiling(seq_len(nrow(t))/10))) {
 d <- z[z$module %in% ms,]
 a <- ggplot(d,aes(module,mark))+geom_boxplot()+geom_hline(yintercept=40,linetype=2,color="firebrick")+coord_flip(ylim=c(0,100))+theme_minimal()+labs(x=NULL,y="Mark (%)",title="Module mark distributions")
 b <- ggplot(d,aes(module,fill=band))+geom_bar(position="fill")+coord_flip()+scale_y_continuous(labels=function(v) paste0(100*v,"%"))+theme_minimal()+labs(x=NULL,y="Share of enrolments",fill="Band",title="Grade distributions")
 grid.newpage();grid.draw(arrangeGrob(a,b,ncol=1,top=textGrob(paste(title,key,sep=" | "),gp=gpar(fontsize=12,fontface="bold"))))
 }
 }
 },finally=dev.off())
 if(file.exists(dest)||!file.rename(tmp,dest)) stop("Could not save school summary")
 invisible(dest)
}
