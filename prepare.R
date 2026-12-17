# Optional: from the project root, run Rscript prepare.R "path/to/Case 31 Data_efcu_Prepped.sav"
f <- commandArgs(trailingOnly=TRUE)
if (!length(f)) f <- file.choose()
d <- foreign::read.spss(f[1],to.data.frame=TRUE,use.value.labels=FALSE)
items <- d[paste0("q",3:6)]
stopifnot(nrow(d)==128, all(abs(rowMeans(items)-d$at_emp)<1e-8))
ratings <- data.frame(rating=c("Excellent","Good","Average","Poor","Very poor","Missing"),
 n=as.integer(table(factor(d$q37,levels=1:5),useNA="always")))
service <- data.frame(item=c("Courtesy","Helpfulness","Professionalism","Availability"),mean=colMeans(items))
groups <- data.frame(headquarters=c("Yes","No"),n=as.integer(table(d$q38)),mean=as.numeric(tapply(d$at_emp,d$q38,mean)))
for (x in c("ratings","service","groups")) write.csv(get(x),paste0("data/",x,".csv"),row.names=FALSE)
