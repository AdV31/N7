# Script TP2 HPC-BigData - Modele linaire gaussien 

rm(list=ls()) # purge memoire


######################
#Partie 1 :
######################


# 1 - Chargement des donnees

data = read.table("DataTP4.txt", header = T)
data$CouvTot = as.factor(data$CouvTot)

names(data)
summary(data)
dim(data)

# 2 - Analyse courte
# On peut observer qu'il y a, 12 predictand et un predicteur. Une seule variable est qualitative CouvTot. Pour les variables quantitatives elles se trouvent toutes dans des plages de donnèes très distinct.


# 3 - Lien entr P60 et CouvTot

dataA = data[data$CouvTot == "A",]
dataB = data[data$CouvTot == "B",]
dataC = data[data$CouvTot == "C",]
HistIntervalle = seq(0,3000,500)
par(mfrow = c(1,3))
hist(dataA$P60,breaks=HistIntervalle,ylim=c(0,200))
hist(dataB$P60,breaks=HistIntervalle,ylim=c(0,200))
hist(dataC$P60,breaks=HistIntervalle,ylim=c(0,200))
#On peut ainsi observer que les valeurs de production photovoltaïque sont plus importante lorsque la couverture nuageuse l'est moins.

######################
#Partie 2 :
######################

# 1 - lmcomp

lmcomp = lm(P60~.,data)
summary(lmcomp)

#Le modèle est plutôt performant car son R^2 est 0.84 il permet donc d'éxpliquer 84% du prédictand. Cependant, les prédicteurs PRECIP, rayth et VV850 sont jugé non pertinant pour notre modèle car leurs p-value >> 0.5.

# 2 - T2M et HautSoleil

#On peut observer que T2M a pour p-value 0.09 > 0.05 ainsi on ne peut pas rejeter H0: T2M = 0. On juge alors T2M comme non pertinant pour notre modèle. Tandis que pour HautSoleil, sa p-value << 0.05, on peut alors rejeter notre hypothèse H0: HautSoleil = 0 au risque 5%. On peut ainsi dire que lorsque la température augmente d'un degrès, la productivité augmente de 12,8 W en moyenne.

# 3 - Predicteurs conservé
#On conserve alors tout les prédicteurs quantitatifs dont la p-value << 0.05 donc Intercept, FFSOL, PMER, HautSoleil, HOUR, FLSOLAIRE_D, CAPE_INS et HU950.
#De plus en ce qui concerne le predicteur qualitatif CouvTot, puisque au moins un de ses effets différentiels est jugé significatif, même si les deux le sont, on conserve alors le prédicteur.
#Ainsi la liste complète est Intercept, FFSOL, PMER, HautSoleil, HOUR, FLSOLAIRE_D, CAPE_INS, HU950 et CouvTot.

# 4 - Cadre du modèle

plot(fitted(lmcomp),residuals(lmcomp),main="Hypothese d'homoscedasticite",xlab="Valeurs ajustees (Y*)",ylab="Residus")
#On observe que plus les valeurs de production photovoltaïque sont élevé, plus la variance des résidus est importante. Ainsi l'hypothèse d'homoscédasticité n'est pas réspécté.

mean(residuals(lmcomp))
#On peut observer que les résidus sont centré, ce qui est logique car ils le sont par costruction.
qqnorm(residuals(lmcomp))
#On peut observer que les queues de distribution s'eloignent de la normalite, mais globalement l'hypothèse de normalite ne pose pas de probleme sur la plage classique des valeurs prises par P60

acf(residuals(lmcomp))
#On peut observer que les autocorrélations ne sont pas signicative avant au moins 30 heures. Ainsi l'hypothèse d'indépendance des erreurs est respecté.


######################
#Partie 3 :
######################

# 1 - lmbic

library(MASS)
lmbic = stepAIC(lmcomp,k=log(nrow(data)))
formula(lmbic)
#Il a gardé FFSOL, HautSoleil, HOUR, FLSOLAIRE_D, CAPE_INS, HU950 et CouvTot. Il a donc enlevé en plus PMER comparé à notre séléction mannuelle.

# 2 - lmbicint

lmbicint = stepAIC(lm(P60~.*.,data),k=log(nrow(data)))

# 3 - dimension des modèles

length(lmcomp$coefficients)
length(lmbic$coefficients)
length(lmbicint$coefficients)
#On peut observer que la séléction BIC diminue la dimension du modèle mais que l'ajout d'intéraction même avec la séléction BIC fait éxploser la dimension

# 4 - lmint

lmint = stepAIC(lm(P60~.*.,data),k=27)


######################
#Partie 4 :
######################

plot(data$P60,type ="l",main="Production photovoltaique",xlab="Heure",ylab="W")
points(fitted(lmbic),col="blue",pch="+")
points(fitted(lmbicint),col="red",pch="+")

#On peut observer que lmbicint prévois mieux les hautes valeurs que lmbic. Cependant les deux sont assez mauvais pour prévoir les basses valeurs.


######################
#Partie 5 :
######################

source("CV.R")

#Les boites ayants toujours des zonnes communes que cela soit pour le biais ou le rmse, ainsi les écarts constaté ne sont pas significatifs, ils sont donc tous jugé suffisament robuste, dans ce cas le meilleurs modèle est le bic avec interactions car même si c'est le plus complexe, il reste suffisament robuste pour ne pas être dans la zone de surapprentissage. Deplus il a des résultats significativement meilleurs que les 3 autres (les boites rouges n'ont aucune zone communes).


######################
#Partie 6 :
######################

# creation du predictand OCC de depassement de seuil
data$OCC=as.factor(as.numeric(data$P60>1500))
summary(data)

glm.out=glm(OCC~.,data[,-1],family=binomial)
summary(glm.out)

glm.outBIC=stepAIC(glm.out,k=15) 
formula(glm.outBIC)

library(verification)
roc.plot(as.numeric(data$OCC)-1,fitted(glm.outBIC))

source("scores.R")

scores(fitted(glm.outBIC)>0.3,data$OCC)

























