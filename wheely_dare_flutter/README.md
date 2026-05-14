# WheelyDare — Flutter 2.0

Modernisation de l'application **Action ou Vérité** initialement écrite en .NET MAUI + Supabase. Cette version :

- **Flutter 3.22+** multiplateforme (Android, iOS, Windows, macOS, Linux, Web).
- **SQLite local** (sqflite) à la place de Supabase → fonctionne 100 % hors-ligne et sans clé serveur.
- **Riverpod 2** pour la gestion d'état, **go_router** pour la navigation.
- Roue animée en **CustomPainter** natif (plus de SkiaSharp).
- Stats par joueur, **éditeur de défis personnalisés** avec import/export JSON.
- Catégories de défis (Soft, Soirée, Couple, Famille) + chronomètre, confettis, haptics.

---

## 1. Démarrer

```bash
cd wheely_dare_flutter
flutter pub get
flutter run
```

> Pré-requis : Flutter SDK ≥ 3.22, Dart ≥ 3.4. Sur desktop (Windows/macOS/Linux) `sqflite_common_ffi` est utilisé automatiquement.

Au premier lancement, la base SQLite `wheely_dare.db` est créée dans le dossier `ApplicationDocuments`, et **les défis présents dans [`assets/data/challenges_seed.json`](./assets/data/challenges_seed.json) sont automatiquement importés**.

---

## 2. Architecture

```
lib/
├── app.dart                       # MaterialApp.router
├── main.dart                      # ProviderScope + binding
├── core/
│   ├── theme/                     # AppTheme dark, AppColors
│   ├── router/app_router.dart     # go_router
│   └── utils/                     # enums, haptics
├── data/
│   ├── database/database_helper.dart
│   ├── models/                    # Player, Challenge, GameEvent, PlayerStats
│   └── repositories/              # PlayerRepository, ChallengeRepository, StatsRepository
├── providers/                     # Riverpod (database, settings, players, challenges, game)
└── features/
    ├── splash/
    ├── players/
    ├── difficulty/                # difficulté + catégories + préférences
    ├── game/                      # roue animée + chronomètre + confettis
    ├── stats/                     # fl_chart + tableaux
    └── challenges_editor/         # CRUD + import/export JSON
```

### Mapping MAUI → Flutter

| MAUI (avant) | Flutter (après) |
|---|---|
| `Models/Player.cs`, `Challenge.cs` | `data/models/player.dart`, `challenge.dart` |
| `Services/ChallengeService.cs` + Supabase | `data/repositories/challenge_repository.dart` + SQLite |
| `Services/PlayerService.cs` (en mémoire) | `PlayerRepository` (persistant SQLite) |
| `ViewModels/MainViewModel.cs` | `providers/game_provider.dart` (Riverpod `Notifier`) |
| `MainPage.xaml` + SKCanvasView | `features/game/game_page.dart` + `WheelPainter` (CustomPainter) |
| `Controls/CustomChallengeAlert.cs` | `features/game/widgets/challenge_dialog.dart` |
| `Preferences.Set/Get` | `SharedPreferences` + `SettingsNotifier` |

---

## 3. Schéma SQLite

```sql
players(id PK, name UNIQUE, avatar_emoji, is_active, created_at)
challenges(id PK, type, difficulty, category, text, is_custom, created_at)
game_events(id PK, player_id FK, challenge_id FK, outcome, played_at)
```

Trois `CHECK` constraints garantissent que `type ∈ {truth, dare}`, `difficulty ∈ {easy, medium, hard}` et `category ∈ {soft, party, couple, family}`. Une **clé étrangère** `ON DELETE CASCADE` nettoie les `game_events` quand un joueur ou un défi est supprimé.

---

## 4. Améliorations apportées par rapport à la version MAUI

| # | Avant (MAUI) | Maintenant (Flutter) |
|---|---|---|
| 1 | Défis stockés dans **Supabase** (clé exposée dans le code, dépendance réseau) | **SQLite local** + seed JSON, totalement offline |
| 2 | Joueurs **volatils** (`ObservableCollection` en mémoire) | Joueurs persistés en base, avec **émoji avatar** |
| 3 | 1 dimension (difficulté) | **2 dimensions** : difficulté × catégorie (Soft/Soirée/Couple/Famille) |
| 4 | Pas d'historique | **Stats par joueur** (tours, réussis, passés, refusés, ratio) + **graphique** fl_chart |
| 5 | Défis figés en base | **CRUD complet** + **import/export JSON** via Share / FilePicker |
| 6 | Animation roue gérée par timer manuel (16 ms) | `AnimationController` + courbe `Curves.decelerate` |
| 7 | Aucun retour haptique / sonore | **Haptics** (selection / light / medium / heavy) + **confettis** sur défi réussi + **chronomètre** pour les Actions |
| 8 | Pas de validation de schéma | `CHECK` + `FOREIGN KEY ON DELETE CASCADE` + index `idx_challenges_filter` |
| 9 | Code MVVM dispersé | Riverpod : *state* immuable + `Notifier`/`AsyncNotifier` testables |
| 10 | Navigation `Shell.GoToAsync("//...")` (chaînes magiques) | **go_router** typé avec `AppRoutes.*` |

---

## 5. Axes d'amélioration (roadmap proposée)

### Court terme (1-2 jours)
- **Tests unitaires** sur `ChallengeRepository.pickRandom` (fallback de filtres) et `playerFromAngle`.
- **Internationalisation** (FR/EN) via `flutter_localizations` + `intl`.
- **Thème clair** : `ThemeMode` exposé dans Settings.
- **Onboarding** au premier lancement (3 slides : règles, catégories, mode soirée).

### Moyen terme (1 semaine)
- **Mode équipes** : score cumulatif, gage final pour les perdants.
- **Mode "rôle obligatoire"** : forcer Truth ou Dare pour un tour.
- **Sons** : tic-tac roue, bip chronomètre, applause à la réussite (`audioplayers`).
- **Migrations SQLite** : `onUpgrade` avec ALTER TABLE versionné.
- **Recherche / filtres** dans l'éditeur de défis.

### Long terme
- **Synchronisation cloud optionnelle** : Drift + un backend (Supabase peut revenir, mais en *opt-in*, pour partager ses packs entre amis).
- **Mode multijoueur en ligne** via WebSocket (chacun sur son téléphone, roue partagée).
- **Modération de contenu** : tag NSFW / Safe, contrôle parental, code PIN sur la difficulté "Hard".
- **Packs de défis téléchargeables** depuis un serveur (signés JSON).
- **Animations Lottie** sur les transitions de défi.
- **Accessibilité** : Semantics, polices dynamiques, contraste AAA, mode daltonien sur la roue.
- **CI/CD** : GitHub Actions → `flutter test` + `flutter build apk/ipa/web` + release Play Store / TestFlight.

### Refactors techniques recommandés
- Passer aux **records Dart 3** pour les DTO simples (`(Type, Difficulty, Categories)` au lieu de `_PickArgs`).
- Générer les modèles avec **freezed** + **json_serializable** (immutabilité + égalité de valeur).
- Extraire les requêtes SQLite vers **drift** (type-safe, migrations versionnées).
- Découper `game_provider.dart` en plusieurs `Notifier` plus petits (spin state, challenge state, score state).

---

## 6. Limites connues

- Le seed JSON est chargé uniquement à la **création** de la base. Pour le rafraîchir après une mise à jour, il faudra implémenter une migration ou un bouton "Restaurer les défis intégrés".
- `flutter_vibrate` est dans `pubspec.yaml` pour anticiper des patterns custom mais le code utilise `HapticFeedback` (suffit pour 95 % des cas — vous pouvez le retirer).
- Les sons ne sont pas câblés ; `audioplayers` est installé et le toggle existe dans Settings, mais il reste à brancher des fichiers `.mp3` dans `assets/sounds/`.

---

## 7. Licence & auteur

Projet original : **Victor Ngounou** — modernisation Flutter 2026.
