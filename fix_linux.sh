#!/bin/bash

# 1. Ajouter Linux à firebase_options.dart
sed -i '/case TargetPlatform.windows:/a\    case TargetPlatform.linux:\n      return web;' lib/firebase_options.dart

# 2. Créer les dossiers d'assets
mkdir -p assets/images assets/sounds

# 3. Commenter les assets dans pubspec.yaml
sed -i 's/^  assets:/  # assets:/' pubspec.yaml
sed -i 's/^    - assets\/images\//  #   - assets\/images\//' pubspec.yaml
sed -i 's/^    - assets\/sounds\//  #   - assets\/sounds\//' pubspec.yaml

# 4. Nettoyer et relancer
flutter clean
flutter pub get

echo "Corrections terminées! Lancez 'flutter run -d linux'"
