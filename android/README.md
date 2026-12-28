# VolleyStatsPro – APK Android

Application Android qui affiche VolleyStatsPro dans une WebView. La page est dans `assets/index.html`, et les matchs sont enregistrés sur le téléphone.

## Construire l'APK sur Ubuntu

```bash
sudo apt-get install -y aapt dalvik-exchange apksigner android-sdk-build-tools android-sdk-platform-23
bash build.sh
```

Le fichier obtenu est `build/VolleyStatsPro.apk`.

## Construire l'APK sur GitHub

1. Créez un dépôt GitHub et envoyez-y le contenu de ce dossier.
2. Ouvrez l'onglet **Actions** : le workflow « Build APK » se lance tout seul.
3. Téléchargez `VolleyStatsPro-apk` dans les résultats du workflow.
4. Pour publier un lien de téléchargement, créez un tag `v1.0` : une **Release** est créée avec l'APK.

## Mettre à jour l'application

Remplacez `assets/index.html` par la nouvelle version de la page, puis reconstruisez l'APK.

## Installer sur Android

Transférez le fichier `.apk` sur le téléphone, puis autorisez l'installation depuis le navigateur ou le gestionnaire de fichiers (« Installer des applications inconnues »). Android demande une confirmation avant l'installation.

## Limites

- L'APK est signé avec une clé de test. Il s'installe, mais il ne peut pas être publié sur le Play Store.
- Les données restent sur chaque téléphone : elles ne sont pas synchronisées avec le lien web.
- Android 6 ou plus est requis, avec une WebView à jour pour les fonctions les plus récentes.
- L'APK cible Android 14 (API 34). Android 15 refuse d'installer une application qui cible une version inférieure à 24, donc un SDK cible plus ancien provoque l'erreur « INSTALL_FAILED_DEPRECATED_SDK_VERSION ».
