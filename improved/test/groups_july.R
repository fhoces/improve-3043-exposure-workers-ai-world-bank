suppressPackageStartupMessages(library(data.table)); options(width=200)
W <- commandArgs(TRUE)[1]; sc <- fread(file.path(W,"out/scores_census.csv"),colClasses=c(CensusCode="character"))
pos <- list(w=c(47,10),age=c(122,2),hga=c(137,2),mlr=c(180,2),occ=c(860,4),cbsa=c(96,5),pcs=c(104,1),metro=c(105,1),indiv=c(106,1),size=c(107,1),cnty=c(101,3),pr=c(161,2))
f <- paste(sprintf("substr($0,%d,%d)",sapply(pos,`[`,1),sapply(pos,`[`,2)),collapse="\",\"")
d <- fread(cmd=sprintf("unzip -p '%s' | awk '{print %s}'",file.path(W,"inputs/cps/jul18pub.zip"),f),header=FALSE); setnames(d,names(pos)); d[,w:=as.numeric(w)]
d <- merge(d[occ>0&mlr%in%1:2][,CensusCode:=sprintf("%04d",occ)],sc,by="CensusCode")[age>14&age<65]
for(v in c("hga","metro","pcs","indiv","size")){cat("==",v,"\n");print(d[,.(n=.N,w=sum(w)/1e4,mean=sum(index*w)/sum(w)),keyby=v])}
m<-function(i) d[i,sum(index*w)/sum(w)]
cat("cut after grade: primary up to 32,33,34 ->",m(d$hga%in%32),m(d$hga%in%32:33),m(d$hga%in%32:34)," goal 28.48381\n")
cat("secondary from 33,34,35 ->",m(d$hga%in%33:39),m(d$hga%in%34:39),m(d$hga%in%35:39)," goal 46.82727\n")
