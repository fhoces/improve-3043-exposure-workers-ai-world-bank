suppressPackageStartupMessages(library(data.table)); options(width=220)
W <- commandArgs(TRUE)[1]; sc <- fread(file.path(W,"out/scores_census.csv"),colClasses=c(CensusCode="character"))
pos <- list(hh=c(47,10),fm=c(583,10),lg=c(593,10),or=c(603,10),ss=c(613,10),vt=c(623,10),cmp=c(846,10),age=c(122,2),sex=c(129,2),hga=c(137,2),mlr=c(180,2),occ=c(860,4),metro=c(105,1))
f <- paste(sprintf("substr($0,%d,%d)",sapply(pos,`[`,1),sapply(pos,`[`,2)),collapse="\",\"")
d <- fread(cmd=sprintf("unzip -p '%s' | awk '{print %s}'",file.path(W,"inputs/cps/jul18pub.zip"),f),header=FALSE); setnames(d,names(pos))
d <- d[occ>0]; d[,CensusCode:=sprintf("%04d",occ)]; print(d[,.N,mlr][order(mlr)])
for(pop in 1:2){ x <- merge(if(pop==1) d[mlr%in%1:2] else d,sc,by="CensusCode"); cat("n",nrow(x),"\n"); x[,one:=1]
 a <- x[age>14&age<65]; for(w in c("one","hh","fm","lg","or","ss","vt","cmp")){ a[,w_:=as.numeric(get(w))]; m<-function(i) a[i,sum(index*w_)/sum(w_)]
 cat(sprintf("%-4s",w),sprintf("%.4f",c(m(a$age>0),m(a$sex==2),m(a$sex==1),m(a$metro==1),m(a$metro==2),m(a$age<25),m(a$age%in%25:34),m(a$age>34),m(a$hga==31),m(a$hga%in%32:34),m(a$hga%in%35:39),m(a$hga>39))),"\n")}}
cat("GOAL 62.7501 67.3466 58.1983 63.8971 56.6858 50.5238 62.7464 65.5095 38.8759 28.4838 46.8273 71.6856\n")
