# Tension — app Apple Watch (SE 2)

⚠️ **L'Apple Watch SE 2 ne peut pas mesurer la tension artérielle.** Elle n'a qu'un capteur
optique de fréquence cardiaque, et aucune Apple Watch ne donne de valeurs en mmHg (la
« notification d'hypertension » des modèles récents ne donne pas de chiffres, n'est pas
proposée sur la SE et n'est pas accessible aux développeurs). Une app qui afficherait une
tension calculée à partir du poignet donnerait des chiffres faux.

Cette app fait donc ce qui est possible et fiable : **un carnet de tension sur la montre**,
alimenté par un vrai tensiomètre à brassard.

## Fonctions

- Saisie rapide SYS / DIA / pouls avec la Digital Crown (pouls prérempli avec la dernière
  fréquence cardiaque mesurée par la montre).
- Enregistrement dans l'app **Santé** (visible aussi sur l'iPhone, partageable avec le médecin).
- Classification de chaque mesure (ESC/ESH) avec code couleur et conseils, dont l'alerte
  ≥ 180/110 → appeler le 15 en cas de symptômes.
- Moyenne sur 7 jours comparée au seuil d'automesure de 135/85.
- Historique des 30 derniers jours et rappel de la « règle des 3 ».

## Installer sur la montre

Il faut un Mac avec Xcode 15 ou plus récent.

```sh
brew install xcodegen
cd TensionWatch
xcodegen            # crée TensionWatch.xcodeproj
open TensionWatch.xcodeproj
```

Dans Xcode : cible **TensionWatch** → *Signing & Capabilities* → choisissez votre équipe
(un identifiant Apple gratuit suffit) et changez l'identifiant `com.example.tensionwatch` si
besoin. Branchez l'iPhone jumelé, choisissez la montre comme destination, puis ▶︎ Run.
Au premier lancement, autorisez l'accès à Santé.

Cette app aide au suivi ; elle ne remplace pas un avis médical.
