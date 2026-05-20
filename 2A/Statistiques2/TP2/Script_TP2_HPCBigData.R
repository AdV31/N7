# Script TP2 HPC-BigData - Modele linaire gaussien 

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



######################
#Partie 2 :
######################

# 4 - Analyse de variance (ANOVA) : predicteurs qualitatifs

anova.out=lm(O3o~STATION,data)
summary(anova.out)
model.matrix(anova.out)
# Par defaut, R a pris une des modalites du predicteur qualitatif comme reference (ici Aix, la 1ere modalite figurant dans l'archive).
# L'effet de cette modalite est inclus dans le terme constant du modele (intercept).
# Les parametres estimes par R sont alors les effets differentiels des autres modalites par rapport a la reference et doivent etre interpretes comme tels.
# Un prédicteur qualitatif sera interressant pour le modele si l'un au moins des effets differentiels est juge significatif.



# 5 - Analyse de covariance (ANCOVA) : predicteurs quantitatifs et qualitatifs, selection automatique

# Modele complet

regcomplet=lm(O3o~O3p+TEMPE+RMH2O+log(NO2)+FF+STATION+JJ,data)

# On ajoute les facteurs STATION et JJ. On cherche donc ici à estimer un seul modele statistique capable d'adapter sa prevision selon au site considere.

summary(regcomplet)
# Deux contraintes ont ici ete imposees puisqu'il y a 2 facteurs. Au vu des sorties R, le logiciel a pris comme references la modalite F de JJ et la modalite Aix de STATION. 
# L'analyse des tests de Student indique que le facteur JJ n'est pas significativement influent, par contre certaines modalites du facteur STATION menent a des effets differentiels juges significatifs.
# O3o se comporte differemment aux stations Pla et Cad par rapport à Aix alors que Als et Ram ont des comportements moyens très proches d'Aix. 
# Il faut donc conserver le predicteur STATION qui enrichit notre modele, lui permettant une adaptation plus fine sur certaines stations.
# On remarque que la variable FF semble plus influente qu'à la question 3, de meme pour NO2. FF et NO2 doivent donc avoir un impact significatif sur O3o sur certains sites seulement.
# Manuellement, seule la variable JJ serait a retirer car jugee inutile.


# Selection automatique des predicteurs

library(MASS)

regaic=stepAIC(regcomplet)
summary(regaic)
formula(regaic)
# la sélection automatique descendante utilisant le critere AIC ne retire que le facteur JJ

regbic=stepAIC(regcomplet,k=log(nrow(data)))
summary(regbic)
formula(regbic)
# la selection automatique descendante utilisant le critere BIC retire le facteur JJ et les variables RMH2O et NO2
# la selection BIC est plus severe et mène en general à des modeles plus parcimonieux (moins de predicteurs selectionnes qu'avec le critere AIC)
# le terme de penalisation de la dimension du modele dans l'indice BIC est en effet plus important que pour l'indice l'AIC.
# Le % de variance expliquee passe à 52%

#L'interet de tels algorithmes intervient en cas de modele complet plus complexe, par exemple si on cherche a tester toutes les interactions d'ordre 2 possibles
# l'algorithme effectue un premier tri, essayez :
regint=lm(O3o~.*.,data)
length(regint$coefficients)
summary(regint)
regbicint=stepAIC(regint,k=log(nrow(data)))
summary(regbicint)
formula(regbicint)
length(regbicint$coefficients)
# Ce modele ne sera pas forcement meilleur que les precedents : de complexite plus importante, il pourrait manquer de robustesse


# 6 - Evaluation des modeles

plot(data$O3o,type ="l",main="Concentration d'ozone",xlab="Indice",ylab="[O3]")
points(data$O3p,col="blue",pch="+",cex=1.2)
regsimple=lm(O3o~O3p,data)
points(fitted(regbicint),col="green",pch="+",cex=1.2)
points(fitted(regsimple),col="red",pch="+",cex=1.2)
legend(0,330,lty=1,col=c("black"),legend=c("O3o"),bty="n")
legend(0,320,pch="+",col=c("blue","red","green"),legend=c("       O3p","       regsimple","       regbicint"),bty="n") 
# On voit que le modele regbicint en vert ameliore la regression simple en rouge en donnant une plus grande variabilite aux previsions statistiques

# Calcul des scores :

# fonction calculant le biais et le RMSE
score=function(obs,prev) {
rmse=sqrt(mean((prev-obs)**2))
biais=mean(prev-obs)
print("Biais  RMSE") 
return(round(c(biais,rmse),3))
}

score(data$O3o,data$O3p)
# biais=11.82 RMSE=38.34
# -> la prevision brute est biaisee
score(data$O3o,fitted(regsimple))
# biais=0 RMSE=33.01
# -> la regression simple debiaise la prevision brute et reduit la variabilite de l'erreur
score(data$O3o,fitted(regbic))
# biais=0 RMSE=28.24
# -> la regression BIC reduit encore la variabilite de l'erreur
score(data$O3o,fitted(regbicint))
# biais=0 RMSE=25.45
# -> la regression BICint reduit encore la variabilite de l'erreur, le modele le plus complexe etant sans surprise le plus performant sur les donnees d'apprentissage

# Mais les ecarts constates sont-ils signigicatifs ? Rien ne permet de l'affirmer a ce stade.
# De plus quel serait le comportement des modeles sur de nouvelles donnees ?

# Ces scores ont ete calcules sur fichier d'apprentissage, c'est à dire sur les donnees qui ont servi à l'estimation du modele statistique.
# Il faut pour valider le modele le tester sur de nouvelles donnees (non utilisees pour estimer les parametres du modele) 
# Les scores sur fichier test servent à apprecier la robustesse du modele (= capacite à generaliser à de nouvelles donnees).

#Creation des fichiers d'apprentissage et de test
nappr=round(0.7*nrow(data))
ii=sample(1:nrow(data),nappr)
datapp=data[ii,]
datatest=data[-ii,]

regsimple=lm(O3o~O3p,datapp)
regbic=lm(formula(regbic),datapp)
regbicint=lm(formula(regbicint),datapp)
regsurap=lm(O3o~.*.*.,datapp) # modele volontairement trop complexe, avec interactions d'ordres 2 et 3
length(regsurap$coefficients)

score(datapp$O3o,datapp$O3p) # scores bruts de MOCAGE
score(datapp$O3o,fitted(regsimple))
score(datapp$O3o,fitted(regbic))
score(datapp$O3o,fitted(regbicint))
score(datapp$O3o,fitted(regsurap))
# Sans surprise plus le modele est complexe et plus il est performant sur les donnees d'apprentissage,
# les biais sont nuls par construction.


score(datatest$O3o,datatest$O3p)
score(datatest$O3o,predict(regsimple,datatest))
score(datatest$O3o,predict(regbic,datatest))
score(datatest$O3o,predict(regbicint,datatest))
score(datatest$O3o,predict(regsurap,datatest))
# Les scores se degradent sur test, des biais semblent apparaitre, le modele le plus complexe est le moins robuste.

# Pour avoir acces a la variabilite des estimateurs de scores (= sensibilite des estimations a l'echantillonnage) et ainsi conclure sur la significativite des ecarts,
# on peut pratiquer de la validation croisee en tirant plusieurs fois de façon aleatoire des sous-echantillons d'apprentissage et test, permettant d'acceder au final a plusieurs
# estimations des modeles et scores et de comparer des boites a moustaches de scores (les ecarts etant juges significatifs si les boites n'ont pas de zones communes) :

source("CV.R") 

# Sur le graphe genere, scores RMSE sur fichier d'apprentissage en bleu puis fichier test en rouge, le modele complexe avec interactions est clairement sur-apprenti, 
# les modeles simple, bic et bicint sont robustes, le bicint etant significativement le meilleur sur test c'est le modele a proposer au final.
# Par ailleurs, le principe de parcimonie est tres important, c'est un gage de robustesse : si des modeles de complexites differentes menaient a des performances proches, il faudrait alors privilegier le plus simple.




