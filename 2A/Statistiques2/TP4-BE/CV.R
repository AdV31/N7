# TP4 HPC-BigData : script d'evaluation des modeles

library(MASS)

data=read.table(file="DataTP4.txt",header=TRUE)
data$CouvTot=as.factor(data$CouvTot)

BIAIS=function(obs,pr){
return(mean(pr-obs))}

RMSE=function(obs,pr){
return(sqrt(mean((pr-obs)^2)))}

# Choix automatique de predicteurs a partir du modele complet, sans puis avec interactions
lmbic=stepAIC(lm(P60~.,data),k=log(nrow(data)),trace=0)
lmbicint=stepAIC(lm(P60~.*.,data),k=log(nrow(data)),trace=0)
lmint=stepAIC(lm(P60~.*.,data),k=27,trace=0)


k=100

tab_BIAIS=matrix(nrow=k,ncol=8)
tab_RMSE=matrix(nrow=k,ncol=8)

for (i in 1:k) {

# Creation archives d'apprentissage et de test
nappr=round(0.7*nrow(data))
ii=sample(1:nrow(data),nappr)
datapp=data[ii,]
datatest=data[-ii,]

# Estimation des modeles
lmcomp=lm(P60~.,datapp)
lmbic=lm(formula(lmbic),datapp)
lmbicint=lm(formula(lmbicint),datapp)
lmint=lm(formula(lmint),datapp)

# Scores sur apprentissage

tab_BIAIS[i,1]=BIAIS(datapp$P60,predict(lmcomp))
tab_BIAIS[i,2]=BIAIS(datapp$P60,predict(lmbic))
tab_BIAIS[i,3]=BIAIS(datapp$P60,predict(lmbicint))
tab_BIAIS[i,4]=BIAIS(datapp$P60,predict(lmint))

tab_RMSE[i,1]=RMSE(datapp$P60,predict(lmcomp))
tab_RMSE[i,2]=RMSE(datapp$P60,predict(lmbic))
tab_RMSE[i,3]=RMSE(datapp$P60,predict(lmbicint))
tab_RMSE[i,4]=RMSE(datapp$P60,predict(lmint))

# Scores sur test

tab_BIAIS[i,5]=BIAIS(datatest$P60,predict(lmcomp,datatest))
tab_BIAIS[i,6]=BIAIS(datatest$P60,predict(lmbic,datatest))
tab_BIAIS[i,7]=BIAIS(datatest$P60,predict(lmbicint,datatest))
tab_BIAIS[i,8]=BIAIS(datatest$P60,predict(lmint,datatest))

tab_RMSE[i,5]=RMSE(datatest$P60,predict(lmcomp,datatest))
tab_RMSE[i,6]=RMSE(datatest$P60,predict(lmbic,datatest))
tab_RMSE[i,7]=RMSE(datatest$P60,predict(lmbicint,datatest))
tab_RMSE[i,8]=RMSE(datatest$P60,predict(lmint,datatest))

}

x11()
name = c("AScomp","ASbic","ASbicint","ASint","AScomp","ASbic","ASbicint","ASint")
par(mfrow = c(1,2))
boxplot(tab_BIAIS,col=c(rep("blue",4),rep("red",4)),xlab="bleu=apprentissage - rouge=test",names=name,main="Modele lineaire gaussien - Score BIAIS")
boxplot(tab_RMSE,col=c(rep("blue",4),rep("red",4)),xlab="bleu=apprentissage - rouge=test",names=name,main="Modele lineaire gaussien - Score RMSE")
