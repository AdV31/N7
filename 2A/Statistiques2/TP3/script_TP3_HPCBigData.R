# Script TP3 HPC-BigData : Regression logistique

rm(list=ls())

#####################
#1-Phase preliminaire
#####################

data=read.table("DataTP.txt",header=TRUE)
data$JJ=as.factor(data$JJ)
data$STATION=as.factor(data$STATION)
summary(data)

library(MASS)
library(verification)


# creation du predictand OCC et de la prevision brute de depassement de seuil OCCp
data$OCC=as.factor(as.numeric(data$O3o>180))
data$OCCp=as.factor(as.numeric(data$O3p>180))
summary(data)

source("scores.R")


########################
#2-Regression logistique
########################

?glm
?family

# On exclut O3o qui ne peut etre exploite comme un predicteur (O3o=mesures du lendemain, donnees indisponibles au moment du calcul de la prevision statistique en conditions operationnelles)
glm.out=glm(OCC~.,data[,-2],family=binomial)
summary(glm.out)

# Modele selectionne en utilisant le critere BIC, permet d'estimer des la phase d'apprentissage un modele parcimonieux
glm.outBIC=stepAIC(glm.out,k=log(nrow(data))) 
formula(glm.outBIC)
# le modele BIC n'utilise que 3 predicteurs : O3p, TEMPE et RMH2O
summary(glm.outBIC)


# Calcul des scores sur apprentissage
# Attention le Taux Global n'est pas adapte en cas de phenomene rare a prevoir (= frequence climatologique < 0.2), ce qui est notre cas ici
# il sera en effet systematiquement bon ou tres bon, laissant penser a tort que les modeles sont tous performants
# (pour obtenir un bon taux global, il suffit en effet de ne jamais prevoir l'occurrence du phenomene rare...)

# Scores prevision brute
scores(data$OCCp,data$OCC)
# PSS=0.29, H=0.37, F=0.08

# Scores regression logistique BIC avec seuil de proba de 0.5 (seuil qu'un utilisateur aurait envie de choisir assez naturellement)
scores(predict(glm.outBIC,type="response")>0.5,data$OCC)
# ou scores(fitted(glm.outBIC)>0.5,data$OCC)
# PSS=0.35, H=0.37, F=0.02

# Exploitation de la courbe ROC pour choisir le seuil de proba a exploiter (on cherche a maximiser le score PSS)
roc.plot(as.numeric(data$OCC)-1,fitted(glm.outBIC))
# Un seuil de proba proche de 0.1 (voire moins) optimisera le PSS
scores(predict(glm.outBIC,type="response")>0.1,data$OCC)
# PSS=0.66, H=0.79, F=0.13
# Le seuil de proba optimal a exploiter est ici tres different de 0.5 (il depend de l'archive d'apprentissage)


# Exploitation d'un modele lineaire gaussien (strategie pouvant etre tentante) :
# prevoir O3o puis seuiller les previsions statistiques pour en deduire une prevision de depassement de seuil

#On retire OCC qui n'est pas un predicteur exploitable (car issu de mesures du lendemain)
lm.out=lm(O3o~.,data[,-9])
scores(predict(lm.out)>180,data$OCC)
# PSS=0.1, H=0.1, F=0.004
# cette strategie mene a de mauvais resultats, meme moins bons que ceux obtenus par la prevision non post-traitee OCCp!
# --> Conclusion : pour prevoir un depassement de seuil il faut absolument proposer un modele permettant la discrimination de l'occurrence, une regression logistique par exemple.

#Remarque :
# L'evaluation sur fichier test devrait également etre pratiquee comme au TP2, le script CV.R pouvant etre adapte
# pour permettre de confronter des modeles de regression logistique (autre mode de selection, modeles avec interactions...)
# en analysant des boites a moustaches de scores PSS, H et/ou F.

# Attention lors de l'exploitation d'une archive de test predict(glm.out,datatest) renvoie par defaut le logit de la proba d'occurrence et non la proba, 
# predict(glm.out,datatest,type="response") renvoie la proba (cf. ?predict.glm)





