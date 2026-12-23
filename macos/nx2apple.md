# NX2Apple — installation

Repo : https://github.com/LNPANDY/NX2Apple (fork de nxnative, jeux Switch natifs sur Mac / iPhone)

## Prérequis

| Prérequis | État (2026-12-23) |
|---|---|
| Mac Apple silicon | arm64 ✅ |
| macOS 13+ (launcher), 26.6+ (Xcode 27.2) | 27.3 ✅ |
| Xcode **27.2** + SDK iOS (`iphoneos`) | installé ✅ |
| Dumps NSP/XCI + `prod.keys` perso | à fournir (pas de `prod.keys` pour les jeux Switch 2) |
| iPhone/iPad iOS 26+, appairé au Mac | si cible iPhone |

## Xcode 27.2

Prendre la **27.2** sur developer.apple.com (pas celle de l'App Store, plus récente) : les jeux NVN
l'exigent, sauf build avec `--allow-other-metal`.

`xcode-select: error: invalid developer directory` = Xcode absent (seulement les Command Line Tools).

```sh
# après extraction du .xip
mv ~/Downloads/Xcode.app /Applications/Xcode-27.2.app
sudo xcode-select -s /Applications/Xcode-27.2.app
sudo xcodebuild -license accept
sudo xcodebuild -runFirstLaunch

# vérif
xcode-select -p          # /Applications/Xcode-27.2.app/Contents/Developer
xcodebuild -showsdks     # doit lister iphoneos27.2
```

Le **Simulateur iOS** (« Downloading iOS 27.2 Simulator », ~8 Go) n'est **pas nécessaire** :
NX2Apple compile pour un vrai appareil (`iphoneos`) ou pour le Mac, pas pour le simulateur.
Installé par erreur (`xcodebuild -downloadPlatform iOS`) puis supprimé :

```sh
xcrun simctl runtime list            # trouver l'ID
xcrun simctl runtime delete <ID>
```

## App

1. Télécharger `NX2Apple-macOS-arm64.zip` depuis la dernière release et le dézipper.
2. Premier lancement : clic droit → Ouvrir (app non signée).
3. Settings → Tools → Choose Xcode… → `Xcode-27.2.app` (ou « Use system Xcode »).
4. Le setup clone le projet dans `~/NX2Apple`.

Écran d'accueil : l'item « Vos propres fichiers de jeux » est une checklist, pas une option à
installer. Il reste décoché tant qu'aucun dump n'est fourni ; NSP/XCI + `prod.keys` sont demandés
seulement au moment de builder un jeu. On peut cliquer « Commencer » sans.
