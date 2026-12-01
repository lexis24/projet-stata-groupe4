******************* FIXATION DU CHEMIN DE TRAVAIL *****************

cd "C:\Users\USER\Desktop\Project_ST"

       ********* Importation de la base de données *************
import excel "Database2.xlsx", sheet("database") firstrow clear

** Voir la base de données
browse

******* Analyses préliminaires
** Description de la base de données
describe
codebook
*** La base ne contient pas de valeurs manquantes
tabstat inflation balance_commerciale croissance_PIB,stats(N mean min max median sd)


****** Corrélation entre les variables *****
correlate inflation balance_commerciale croissance_PIB
**** Il n'y a pas de correlation linéaire forte entre les variables car les coéfficients de corrélation entre une variable et les autres, sont proches de zéro


***** Visualisation des variables en fonction du temps

** Spécifer la variable temporelle
tsset annees, yearly

*** Evolution des trois variables en fonction du temps
tsline croissance_PIB inflation balance_commerciale
** Les trois variables réprésentées à la fois ne permet pas de bien voir leurs évolutions. Faisons des réprésentations univariées et bivariées

** Evolution du PIB en fonction du temps
tsline croissance_PIB

** Evolution de l'inflation en fonction du temps
tsline inflation

** Evolution de la balance commerciale en fonction du temps
tsline balance_commerciale


** Evolution du PIB et de l'inflation en fonction du temps
tsline croissance_PIB inflation
** Ces deux variables evoluent relativement de la même manière

*** Evolution du PIB et de la balance commerciale en fonction du temps
tsline croissance_PIB balance_commerciale
** Ces deux variables evoluent relativement de la même manière, mais les fluctuations de la balance commerciale sont plus fréquentes et remarquables

*** Evolution de l'inflation et de la balance commerciale en fonction du temps
tsline inflation balance_commerciale
** Ces deux variables evoluent relativement de la même manière, mais les fluctuations de la balance commerciale restent les plus élevées et remarquables



**** Tests de stationnarité


** Stationnarité de la variable Inflation
varsoc inflation // Determiner l'ordre p intégré dans le test de Dickey-Fuller
** p = 2, selon AIC
dfuller inflation, lags(2)
*H0: Non sationnaire si p-value > 0.05 et |z(t)| < Valeur_seuil
*H1: Stationnaire si p-value <= 0.05 et |z(t)| > Valeur_seuil
// Dans notre cas, p-value = 0.0308 < 0.05 et |z(t)| = 3.046 > valeur_seuil = 2.923, on accepte H1 au risque de 5%, donc notre variable inflation est stationnaire

** Teste de ppron
pperron inflation, lags(2)
*H0: Non sationnaire si p-value > 0.05 et |z(t)| < Valeur_seuil
*H1: Stationnaire si p-value <= 0.05 et |z(t)| > Valeur_seuil
** Le test de ppron confirme la stationnarité de notre variable avec p-value = 0.0000 < 0.05 et |z(t)| = 7.680 > valeur_seuil = 2.921

**Test de KPSS
kpss inflation

** Stationnarité de la variable Croissance_du_PIB
* Même procédure que le test ci-dessus sur l'inflation 
varsoc croissance_PIB
** p = 0
dfuller croissance_PIB, lags(0)
// Dans notre cas, p-value = 0.0000 < 0.05 et |z(t)| = 8.321 > valeur_seuil = 2.921, on accepte H1 au risque de 5%, donc notre variable Croissance_du_PIB est stationnaire.

** Teste de ppron
pperron croissance_PIB, lags(0)
** Le test de ppron confirme la stationnarité de notre variable avec p-value = 0.0000 < 0.05 et |z(t)| = 8.321 > valeur_seuil = 2.921

***Test de KPSS
kpss croissance_PIB


** Stationnarité de la variable Balance_commerciale
* Même procédure que le test ci-dessus sur la croissance du PIB
varsoc balance_commerciale
** p = 2

***Test de D.Fuller
dfuller balance_commerciale, lags(2)
// Dans notre cas, p-value = 0.5488 > 0.05 et |z(t)| = 1.469 < valeur_seuil = 2.923, on accepte H0 au risquede 5%, donc notre variable Balance_commerciale n'est pas stationnaire.

***Test de KPSS
kpss balance_commerciale

// Différencions la variable
gen balance_commerciale_diff = d.balance_commerciale
* Visualisation de la série différenciée
tsline balance_commerciale_diff
// Refaisons le test de stationnarité
varsoc balance_commerciale_diff
** p = 3
dfuller balance_commerciale_diff, lags(3)
// Maintenant, nous avons p-value = 0.0001 < 0.05 et |z(t)| = 4.594 > valeur_seuil = 2.924, on accepte H1 au riqsue de 5%, donc notre variable balance_commerciale_diff est stationnaire.

** Teste de ppron
pperron balance_commerciale_diff, lags(3)
** Le test de ppron confirme la stationnarité de notre variable avec p-value = 0.0000 < 0.05 et |z(t)| = 20.296 > valeur_seuil = 2.922


*** Determination de l'ordre p du modèle

varsoc croissance_PIB inflation balance_commerciale_diff
** p = 1 selon AIC, HQIC, FPE

// Estimation des paramètres
varbasic inflation croissance_PIB balance_commerciale_diff, lags(1)

// Tester la significativité de l'ordre p
varwle
** Le p = 1 n'est pas significatif pour les variables inflation (p-value = 0.986) et croissance_PIB (p-value = 0.707). Mais il est significatif pour la variable balance_commerciale_diff (p-value = 0.000) et significatif globalement (p-value = 0.000)

// Tester la stabilité du modèle
varstable, graph
** Tous les points sont à l'intérieur du cercle unité, cela prouve que le modèle est stable.

** Les chocs de inflation sur croissance_PIB
irf graph oirf, impulse(inflation) response(croissance_PIB)

** Les Chocs de balance_commerciale sur croissance_PIB
irf graph oirf, impulse(inflation) response(croissance_PIB)

// test de causalité
vargranger
** toutes les p-valus sont supérieures à 0.05, donc les relations de causalité sont faibles entre les variables.

// Récupérer les résidus
predict residu, residual
tsline residu

// Test d'hétéroscédasticité
*hettest residu

** Test d'autocorrelation Lagrange-multiplier
* H0: absence d'autocorrelation
* H1: Présence d'autocorrelation
varlmar
** Toutes les p-values sont inférieures à 0.05 aux ordres 1 et 2, on accepte l'hypothèse de non autocorrelation. Donc les résidus sont non autocorrelés.

varnorm
// Test de normalité des erreurs
* Jacques-Bera, Skewness, Kurtosis
* H0: Présence de normalité
* H1: Absence de normalité
* Selon le test de  Jarque-Bera, pour les variables inflation et balance_commerciale_diff, les residus sont normaux car les p-valus = 0.000 < 0.05. Sauf les residus de balance_commerciale_diff qui ne le sont pas car p-value = 0.54470
* Même chose pour le test de Skewness et le test de Kurtosis



*********** Prédiction ***********

fcast compute p_, step(8)
fcast graph p_inflation p_croissance_PIB p_balance_commerciale_diff












