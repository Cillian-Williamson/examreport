dir.create("examples/synthetic",recursive=TRUE,showWarnings=FALSE)
for(k in 1:2){
 n <- 65
 d <- rbind(c(paste0("Module Selected: ZZ100",k),rep("",5)),c("Academic Year: 2026_2027",rep("",5)),c("Exam Month Selected: 1 - Winter",rep("",5)),c("","","","A/20","Total/100",""),c("Qual Year","Student No","Student Name","Mark","Mark","%"),cbind(rep(c("Demo A","Demo B"),c(40,25)),sprintf("S%04d",seq_len(n)),rep("Synthetic",n),rep("12",n),as.character(seq(0,100,length.out=n)),as.character(seq(0,1,length.out=n))))
 writexl::write_xlsx(as.data.frame(d),paste0("examples/synthetic/ZZ100",k,".xlsx"),col_names=FALSE)
}
