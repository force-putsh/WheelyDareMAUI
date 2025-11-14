# WheelyDare - Application Action ou Vérité

WheelyDare est une application .NET MAUI de type "Action ou Vérité" moderne et interactive, conçue pour animer vos soirées entre amis. Cette application offre une expérience ludique avec une roue tournante qui sélectionne aléatoirement les joueurs et propose des défis variés adaptés à différents niveaux de difficulté.

## Fonctionnalités

- **Roue interactive** pour la sélection aléatoire des joueurs
- **Animation fluide** de la roue lors de sa rotation
- **Gestion des joueurs** (ajout/suppression)
- **Défis de type "Vérité" et "Action"**
- **Trois niveaux de difficulté** (Facile, Moyen, Difficile)
- **Interface utilisateur moderne** et intuitive

## Captures d'écran

[Emplacement pour les captures d'écran]

## Technologies utilisées

- **.NET MAUI** (Multi-platform App UI) pour le développement multi-plateformes
- **SkiaSharp** pour le rendu graphique de la roue
- **Architecture MVVM** (Model-View-ViewModel) pour une séparation claire des responsabilités
- **Supabase** comme backend pour stocker les défis

## Structure du projet

- **Models**: Contient les classes de données comme `Player` et `Challenge`
- **ViewModels**: Implémente la logique de présentation avec MVVM
- **Views**: Définit l'interface utilisateur en XAML
- **Services**: Gère l'accès aux données et la logique métier
- **Controls**: Composants UI personnalisés comme l'alerte de défi

## Fonctionnement

1. **Ajout des joueurs** : Commencez par ajouter au moins deux joueurs
2. **Sélection de la difficulté** : Choisissez entre Facile, Moyen ou Difficile
3. **Tour de jeu** :
   - Tournez la roue pour sélectionner un joueur au hasard
   - Le joueur choisit entre "Vérité" ou "Action"
   - Un défi correspondant à la difficulté sélectionnée est proposé
   - Après avoir réalisé le défi, passez au joueur suivant

## Installation

1. Téléchargez l'application depuis le store de votre plateforme (Google Play, Apple App Store, Microsoft Store)
2. Installez l'application sur votre appareil
3. Lancez WheelyDare et commencez à jouer!

## Configuration requise

- **Android**: Android 5.0 (API 21) ou supérieur
- **iOS**: iOS 14.0 ou supérieur
- **Windows**: Windows 10.0.17763.0 ou supérieur
- **Mac**: macOS 11 ou supérieur

## Développement

Ce projet a été développé avec Visual Studio 2022 et .NET 9. Pour contribuer:

1. Clonez le dépôt
2. Ouvrez la solution dans Visual Studio 2022
3. Restaurez les packages NuGet
4. Compilez et exécutez l'application

## Licence

[Votre licence ici]

## Auteur

Victor Ngounou

---

Merci d'avoir choisi WheelyDare pour animer vos soirées entre amis!
