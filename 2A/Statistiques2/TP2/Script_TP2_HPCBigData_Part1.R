# Script TP2 HPC-BigData - Modele linaire gaussien - Part 1

rm(list=ls()) # purge memoire


######################
#Partie 1 :
######################


# 1 - Chargement des donnees

data=read.table(file="DataTP.txt",header=TRUE)

names(data)
summary(data)
dim(data)

#Assurez-vous que R considere bien par defaut les variables JJ et STATION comme etant de type factor 
#(effectifs par modalite affiches dans le summary), sinon forcez le type comme ceci : 
#data$JJ=as.factor(data$JJ)
#data$STATION=as.factor(data$STATION)


# 2 - Etude preliminaire et regression simple

aix=subset(data,STATION=="Aix")
summary(aix)
var(aix$O3o)
var(aix$O3p)

par(mfrow=c(1,2))
hist(aix$O3o,breaks=seq(0,300,30),ylim=c(0,100))
hist(aix$O3p,breaks=seq(0,300,30),ylim=c(0,100))
# on impose ici les memes classes pour pouvoir comparer les histogrammes

x11()
boxplot(aix$O3o,aix$O3p,names=c("[O3]obs","[O3]prevu"))
# Les previsions semblent surestimer globalement les mesures

var.test(aix$O3o,aix$O3p)
# -> les variances peuvent etre considerees comme egales
t.test(aix$O3o,aix$O3p,var.equal=T)
# -> les moyennes sont significativement differentes : les previsions 03p sont biaisees (biais positif)

cor(aix$O3o,aix$O3p)
cor.test(aix$O3o,aix$O3p)
#liaison linéaire significative detectee (d'intensite moyenne)

x11()
plot(aix$O3p,aix$O3o,xlab="O3 PREVU MOCAGE",ylab="O3 OBSERVE", main="PREVISIONS 24H",pch='+')

regsimple=lm(O3o~O3p,data=aix)
summary(regsimple)
# -> les 2 parametres du modele sont juges significativement differents de 0
# -> la regression simple n'explique que 23% de la variance totale du predictand
# en considerant d'autres predicteurs, le modele statistique peut certainement etre ameliore

abline(regsimple,col="red")


x11()
plot(aix$O3o,type ="l",lwd=2,main="Concentration d'ozone à Aix",xlab="Date",ylab="[O3]")
points(aix$O3p,col="blue",pch="+")
points(fitted(regsimple),col="red",pch="+")
legend(0,268,lty=1,col=c("black"),legend=c("observée"),bty="n")
legend(0,256,pch="+",col=c("blue","red"),legend=c("       prevue","       ASsimple"),bty="n") 
# -> le traitement statistique tire les previsions brutes vers la moyenne du predictand mais est incapable d'atteindre les valeurs extremes
# la variabilité du predictand est mal reproduite, il faut enrichir la regression pour obtenir une flexibilite plus forte du modele.


# 3 - Regression multiple : predicteurs continus

x11()
par(mfrow=c(3,2))
hist(data$O3p)
hist(data$TEMPE)
hist(data$FF)
hist(data$RMH2O)
hist(data$NO2)
hist(log(data$NO2))
cor(data$O3o,data$NO2)
cor(data$O3o,log(data$NO2))
cor.test(data$O3o,log(data$NO2))
# -> la distribution de NO2 est tres dissymetrique, l'emploi de la fonction log permet ici d'obtenir un profil mieux correle au predictand.
# -> on utilisera donc plutot la variable log(NO2) comme prédicteur par la suite.

x11()
pairs(data[,c(-1,-7)])
# -> on cherche à reperer sur cette matrice graphique d'une part les pb de colinearite entre predicteurs et d'autre part les fortes correlations entre 
# les differents predicteurs et le predictand O3o
# -> pas de pb de colinearite trop marquee entre predicteurs ici, les variables les mieux correlees avec O3o sont O3p et TEMPE qui constitueront 
# les meilleurs predicteurs

regmult=lm(O3o~O3p+TEMPE+RMH2O+log(NO2)+FF,data)
summary(regmult)
# -> l'analyse des tests de Student montre que l'influence de NO2 n'est pas significative, malgre le pre-traitement
# le % de variance expliquee passe à 51%, ce qui n'est pas formidable
# Les predicteurs a conserver seraient a ce stade : O3p, TEMPE, RMH2O et FF (car p_val<0.05)
model.matrix(regmult)[1:10,]

plot(fitted(regmult),residuals(regmult),main="Hypothèse d'homoscédasticité",xlab="Valeurs ajustées (Y*)",ylab="Résidus")
# -> heteroscedasticite observee : la variabilite de l'erreur n'est pas stable, une structure en cone apparait, hypothese d'homoscedasticite non verifiee

qqnorm(residuals(regmult))
hist(residuals(regmult))
# residus centres par construction sur apprentissage: mean(residuals(regmult))=0,
# les queues de distribution s'eloignent de la normalite, mais globalement l'hypothèse de normalite ne pose pas de probleme sur la plage classique des valeurs prises par O3o

acf(residuals(regmult))
# -> autocorrelation marquee pendant une bonne semaine, moins nette ensuite, hypothèse d'independance des erreurs non respectee

# Les 2 hypotheses non respectees par les donnees expliquent les performances decevantes de la regression lineaire ici






