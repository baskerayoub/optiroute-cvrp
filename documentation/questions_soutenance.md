# 50 questions de soutenance en français et en darija

## Niveau 1 · Comprendre le problème

### 1. Que cherche-t-on à minimiser ?

La somme des distances de tous les trajets, retours au dépôt compris. La plus longue tournée n’est pas l’objectif.

**بالدارجة**

كنجمعو المسافات ديال جميع الطوموبيلات حتى الرجوع للمخزن، وبغينا هاد المجموع يكون صغير.

### 2. Que signifie CVRP ?

C’est le problème de tournées de véhicules avec une limite de charge pour chaque véhicule.

**بالدارجة**

خاصنا نقسمو الزبناء على الشاحنات ونرتبو الطريق بلا ما نفوتو الحمولة ديال حتى وحدة.

### 3. Quelle différence entre TSP, VRP et CVRP ?

Le TSP utilise une boucle unique. Le VRP répartit les clients entre plusieurs tournées. Le CVRP impose aussi une capacité.

**بالدارجة**

فـ TSP عندنا دورة وحدة، فـ VRP عندنا بزاف ديال الدورات، وفـ CVRP كل شاحنة عندها حد فالحمولة.

### 4. À quoi sert le dépôt ?

On y charge les véhicules. Chaque tournée y commence et y finit. Sa demande est nulle.

**بالدارجة**

المخزن هو فين كنعمرو الشاحنة ومنو كتنطلق وليه كترجع، وما كيطلب حتى سلعة.

### 5. Comment lire A-n32-k5 ?

La série est A. Les 32 sommets comprennent un dépôt et 31 clients. Cinq véhicules sont imposés.

**بالدارجة**

الحرف A هو المجموعة، 32 فيها حتى المخزن، يعني 31 زبون و5 شاحنات.

### 6. Pourquoi ne pas choisir librement le nombre de véhicules ?

La convention des séries A et M fixe ce nombre. Le modifier changerait le problème de comparaison.

**بالدارجة**

المكتبة حددات عدد الشاحنات. إلا بدلناه غادي نكونو كنقارنو جوج مسائل مختلفين.

### 7. Que signifie une flotte homogène ?

Les véhicules ont ici la même capacité et le même coût par unité de distance. On peut permuter leurs numéros.

**بالدارجة**

الشاحنات عندها نفس الحمولة ونفس تكلفة المسافة، نقدروا نبدلو غير الأرقام ديالها.

### 8. Peut-on livrer un même client en deux passages ?

Non. Une seule visite assure la totalité de sa demande.

**بالدارجة**

كل زبون كيتزار مرة وحدة وكياخد الطلب ديالو كامل.

### 9. Comment calculer une charge ?

On additionne les demandes de la tournée. Pour 7, 3 et 4, la charge vaut 14 et une capacité de 12 serait dépassée.

**بالدارجة**

كنجمعو 7 و3 و4 كتعطينا 14، إلا كانت الشاحنة كتهز غير 12 راه فاتت الحد.

### 10. Une solution réalisable est-elle forcément optimale ?

Elle satisfait les contraintes. Pour être optimale, aucune autre solution réalisable ne doit coûter moins.

**بالدارجة**

إلا تحترمات الشروط راه الحل مقبول، ولكن يقدر يكون حل آخر أقصر منو.

## Niveau 2 · Données et construction

### 11. Pourquoi les identifiants semblent-ils décalés ?

Dans les VRP fournis le dépôt porte le numéro 1. Dans les solutions et en Python il porte 0. En R on ajoute un pour accéder à la ligne.

**بالدارجة**

المخزن فالملف رقمو 1 وفبايثون 0. فـ R كنزيدو واحد باش نوصلو للسطر الصحيح.

### 12. Comment calcule-t-on une distance EUC_2D ?

On calcule la norme euclidienne puis la partie entière après ajout de 0,5. Le trajet de longueur 2,5 coûte 3.

**بالدارجة**

كنحسبو المسافة المستقيمة ونزيدو نص وناخدو الجزء الصحيح. جوج ونص كتولي تلاتة.

### 13. Pourquoi éviter round en Python ?

L’arrondi au pair peut donner 2 pour 2,5. TSPLIB impose ici 3. Les erreurs s’accumuleraient sur les arcs.

**بالدارجة**

بايثون يقدر يقرب جوج ونص لجوج، والقانون ديال هاد المعطيات كيطلب تلاتة.

### 14. Pourquoi arrondir avant la somme ?

Deux arcs de 1,4 coûtent ensemble 2 selon la convention. Arrondir leur total 2,8 donnerait 3.

**بالدارجة**

كل طريق كنقربوه بوحدو. واحد فاصلة ربعة جوج مرات كتعطي جوج، إلا جمعنا قبل التقريب غادي تعطينا تلاتة.

### 15. La matrice représente-t-elle une carte routière réelle ?

Les coordonnées sont cartésiennes. Il n’y a ni réseau routier réel ni temps de circulation.

**بالدارجة**

هاد النقط غير فمستوى رياضي، ماشي شوارع حقيقية وما كاينش حساب الزحام.

### 16. Comment vérifier la référence 1 015 ?

On lit les douze tournées du SOL, on contrôle les charges et on recalcule chaque arc. Le commentaire historique mentionne encore 1 053.

**بالدارجة**

كنقراو 12 دورة وكنعاودو نحسبوها. لقينا 1015، و1053 بقات غير فتعليق قديم.

### 17. Que représente une économie ?

Le gain obtenu en remplaçant deux arcs passant par le dépôt par un lien direct. Avec 8, 7 et 4, le gain vaut 11.

**بالدارجة**

بلا ما نرجعو للمخزن ونعاودو نخرجو، كنربطو الزبونين مباشرة. الربح هو 8 زايد 7 ناقص 4.

### 18. Pourquoi fusionner aux extrémités ?

Une insertion au milieu sans retirer les arcs nécessaires créerait un embranchement ou plusieurs visites.

**بالدارجة**

إلا ربطنا من الوسط بلا تبديل الروابط يقدر يتفرع الطريق ولا نزورو نفس الزبون جوج مرات.

### 19. Que signifie parallèle dans Clarke-Wright ?

Plusieurs tournées se développent ensemble selon une seule liste d’économies. L’ordinateur peut utiliser un seul fil.

**بالدارجة**

كنبنيو بزاف ديال الدورات فنفس الوقت المنطقي، وماشي ضروري نخدمو بعدة معالجات.

### 20. Que faire si la construction laisse trop de véhicules ?

On redistribue de petites tournées, puis on essaie une reconstruction par demandes décroissantes. On signale un échec explicite si nécessaire.

**بالدارجة**

كنحاولو نفرقو زبناء أصغر دورة على الباقي، وإلا ما صلحاتش كنعاودو نبنيو من الطلبات الكبار.

## Niveau 3 · Modélisation et certification

### 21. Qu’est-ce qu’un MILP ?

Un problème d’optimisation à objectif et contraintes linéaires avec des variables entières et éventuellement continues.

**بالدارجة**

الهدف والشروط خطيين، وكاينين متغيرات خاصها تكون صحيحة وأخرى تقدر تاخد قيم عشرية.

### 22. Que signifie xᵢⱼₖ ?

La valeur 1 indique que le véhicule k passe directement de i à j. La valeur 0 indique que cet arc n’est pas pris.

**بالدارجة**

إلا كانت القيمة واحد فالشاحنة رقم k غادية من i لـ j مباشرة، وإلا كانت صفر ما دازتش من تما.

### 23. Pourquoi imposer la conservation du flux ?

Le camion qui entre chez un client doit en sortir. Dans le modèle à marchandise, le flux sortant diminue de la quantité livrée.

**بالدارجة**

الشاحنة خاصها تخرج من عند الزبون اللي دخلات ليه، والسلعة اللي بقات كتنقص بقد الطلب.

### 24. Qu’est-ce qu’un sous-tour ?

Un cycle de clients déconnecté du dépôt. Il peut respecter les degrés sans représenter une livraison possible.

**بالدارجة**

هاد دورة مسدودة بين الزبناء وما مربوطةش بالمخزن، يعني السلعة ما عندها منين تجي.

### 25. Pourquoi MTZ interdit-il ces cycles ?

Le cumul augmente le long de tout arc utilisé entre clients. Un tour complet exigerait une augmentation strictement positive à position identique.

**بالدارجة**

كل مرة كنزيدو الطلب فالمجموع. إلا رجعنا لنفس النقطة مستحيل نلقاو نفس المجموع وهو تزاد.

### 26. Pourquoi agréger les véhicules dans SCIP ?

Ils sont interchangeables. Les degrés et la marchandise permettent de retrouver les tournées sans multiplier les variables par la flotte.

**بالدارجة**

حيت الشاحنات بحال بحال، نقدروا نحيدو الرقم ديالها من المتغير ونرجعو نرقمو الدورات فالأخير.

### 27. Comment le flux garantit-il la capacité ?

Le camion revient vide. En sommant les bilans d’une tournée, sa quantité initiale égale la somme livrée et ne dépasse pas Q.

**بالدارجة**

الشاحنة كترجع خاوية. داكشي اللي خرجات بيه هو مجموع الطلبات وما يفوتش السعة.

### 28. Pourquoi la relaxation donne-t-elle une borne inférieure ?

En minimisation, autoriser des fractions élargit l’ensemble des choix. Le meilleur coût relaxé ne peut donc pas être supérieur au meilleur coût entier.

**بالدارجة**

ملي كنسمحو بالكسور كتزاد الاختيارات، فأقل تكلفة ممكنة ما تقدرش تطلع.

### 29. Que font le branchement et les coupes ?

Le branchement sépare les cas, par exemple zéro ou un. Une coupe enlève des possibilités fractionnaires tout en conservant les solutions entières valides.

**بالدارجة**

التفرع كيقسم الحالات، والقطع كيحيد بعض الحلول الكسرية بلا ما يضيع الحلول الصحيحة.

### 30. Pourquoi SCIP peut-il terminer sans preuve ?

La limite de temps peut survenir avant que la borne rejoigne l’incumbent. Un écart positif demeure alors possible.

**بالدارجة**

الوقت يقدر يسالي قبل ما نوصلو للدليل. كنحتافظو بأحسن حل مقبول وبالحد اللي وصل ليه البرنامج.

## Niveau 4 · Recherche adaptative

### 31. Comment définir un optimum local ?

Aucun voisin examiné ne l’améliore. En élargissant les mouvements possibles on peut découvrir une meilleure solution.

**بالدارجة**

الحل هو الأحسن وسط التغييرات اللي جربنا حدا منو، ولكن يقدر يكون أحسن منو بعيد.

### 32. Pourquoi initialiser ALNS avec Clarke-Wright ?

C’est un départ rapide et vérifiable. Son temps est inclus dans ALNS et aucune tournée de référence n’est utilisée.

**بالدارجة**

كنبداو بحل سريع ومقبول من عندنا وكنحسبو الوقت ديالو، بلا ما ناخدو الحل الرسمي.

### 33. Que détruit-on dans ALNS ?

On retire temporairement une partie des visites. Les clients restent obligatoires et doivent tous être réinsérés.

**بالدارجة**

كنحيدو مؤقتا شي زبناء من الدورات باش نعاودو نلقاو ليهم بلايص حسن، ما كنلغيو حتى طلب.

### 34. En quoi les trois retraits diffèrent-ils ?

Le premier tire au hasard, le deuxième cible le coût marginal et le troisième regroupe des voisins d’un pivot selon position et demande.

**بالدارجة**

واحد كيختار بالزهر، واحد كيحيد اللي كيزيد المسافة بزاف، والآخر كيجمع اللي قراب فالخريطة وفالطلب.

### 35. Quel est le regret 2 pour des offres 2, 7 et 11 ?

Il vaut 5. C’est la perte si la meilleure place disparaît au profit de la deuxième.

**بالدارجة**

الفرق بين ثاني أحسن بلاصة والأولى هو 7 ناقص 2 يعني 5.

### 36. Pourquoi le regret 3 vaut-il 14 dans cet exemple ?

On additionne les pertes par rapport à la première offre, soit 5 et 9. On protège les insertions difficiles.

**بالدارجة**

كنحسبو شحال غادي نخسرو فالثانية وفالثالثة مقارنة مع الأولى. خمسة زايد تسعود كتعطي ربعتاش.

### 37. Quel est le rôle de 2-opt ?

Inverser un segment peut raccourcir deux arcs sans changer le contenu de la tournée. La charge reste identique.

**بالدارجة**

كنقلبو ترتيب جزء من الطريق ونشوفو واش المسافة نقصات. نفس الزبناء كيبقاو فنفس الشاحنة.

### 38. Pourquoi accepter un coût plus élevé ?

Le recuit permet de quitter une solution localement attractive. Le meilleur coût mémorisé ne se dégrade jamais.

**بالدارجة**

كنقبلو مؤقتا طريق أطول باش نخرجو من حل محلي. أحسن نتيجة كتبقى محفوظة.

### 39. Comment les opérateurs apprennent-ils ?

Les scores récompensent les records et les améliorations. Tous les 25 tours les poids se rapprochent des scores moyens observés.

**بالدارجة**

كنعطيو النقط للطريقة اللي نفعانا، وكل 25 دورة كنبدلو الاحتمال ديال اختيارها على حساب النتيجة.

### 40. Que se passe-t-il si une réparation échoue ?

La proposition est rejetée. La solution courante reste intacte et les opérateurs ne gagnent aucun point.

**بالدارجة**

إلا بقا شي زبون بلا بلاصة كنرفضو الاقتراح ونخليو الحل السابق، والطريقة ما كتربح حتى نقطة.

## Niveau 5 · Défense expérimentale

### 41. Pourquoi distinguer deux écarts ?

Le premier compare notre distance à une valeur externe. Le second mesure la séparation des bornes internes de SCIP. Ils répondent à deux questions différentes.

**بالدارجة**

واحد كيقارن النتيجة ديالنا بالمرجع، والآخر كيبين شحال بقا بين الحدود ديال SCIP باش يبرهن.

### 42. Pourquoi répéter ALNS dix fois ?

Les graines changent les choix aléatoires. On étudie la dispersion et la qualité typique en plus du record. Dix essais ne suffisent pas à une généralisation universelle.

**بالدارجة**

كنبدلو البذور باش نعرفو واش النتيجة مستقرة. عشر تجارب كيعطيو فكرة وما كافيينش باش نعممو على كلشي.

### 43. Un écart-type nul prouve-t-il l’optimalité ?

Non. Les dix essais sur 31 clients valent 827 alors que l’optimum officiel vaut 784. Ils sont stables sur ces graines.

**بالدارجة**

التجارب كاملين عطاو 827 ولكن المرجع هو 784. نفس النتيجة ما كتعنيش وصلنا للأحسن.

### 44. Comment comparer les temps honnêtement ?

Préciser la machine, les budgets et les étapes incluses. Le temps cumulé des dix graines est pertinent si on retient leur minimum.

**بالدارجة**

خاص نوضحو الحاسوب والمدة وشنو حسبنا. إلا اخترنا أحسن نتيجة من عشرة خاصنا نذكرو وقت العشرة كاملين.

### 45. Quel biais affecte la mémoire ?

La sonde peut manquer un pic entre deux relevés. Dans Shiny, la mémoire de R et des dépendances apparaît aussi dans le RSS.

**بالدارجة**

إلا طلعات الذاكرة وهبطات بين جوج قياسات نقدروا ما نشوفوهاش، وزيد عليها فـ Shiny حتى R كيتحسب.

### 46. Pourquoi exclure les distances du PDF IEEE ?

Les auteurs résolvent un TSP à boucle unique. Les contraintes de capacité et le nombre de tournées ne correspondent pas au CVRP.

**بالدارجة**

المقال فيه دورة وحدة وما عندوش نفس شروط الحمولة والشاحنات، لهذا ما نخلطوش الأرقام ديالو مع ديالنا.

### 47. Pourquoi ne pas calculer un écart avec BLS-PSO ?

Le texte ne garantit pas explicitement la même règle d’arrondi. Ces résultats restent identifiés comme indicatifs.

**بالدارجة**

المقال ما وضحش بالضبط كيفاش قرب المسافات، لذلك عرضنا الأرقام للاطلاع بلا مقارنة حاسمة.

### 48. Comment R exécute-t-il réellement Python ?

Reticulate importe le module du projet dans un processus R. Callr isole les calculs longs et Shiny actualise les sorties réactives quand les listes reviennent.

**بالدارجة**

R كينادي مباشرة على دوال بايثون فعملية بوحدها. ملي كترجع النتيجة Shiny كيبدل الجداول والرسوم.

### 49. Quelle méthode recommandez-vous ici ?

Clarke-Wright pour une réponse immédiate, ALNS pour réduire le coût en quelques secondes, SCIP quand une preuve justifie un budget plus grand.

**بالدارجة**

إلا بغينا السرعة ناخدو كلارك ورايت، إلا بغينا ننقصو المسافة نجربو ALNS، وللبرهان نعطيو SCIP وقت كافي.

### 50. Comment prolonger l’étude ?

Comparer sous une même limite murale, ajouter des jeux non utilisés pour le réglage et étudier des coupes de capacité spécialisées.

**بالدارجة**

نعطيو نفس الوقت لكل طريقة، نجربو معطيات جديدة، ونزيدو قيود خاصة بالحمولة باش نقويو الحل الدقيق.
