# ProxiArtisan BF — Documentation projet

Marketplace mobile Flutter pour trouver et contacter des artisans à **Ouagadougou, Burkina Faso**.  
Application locale (SQLite) avec double espace : **client** et **artisan**.

---

## Sommaire

1. [Vue d'ensemble](#1-vue-densemble)
2. [Stack technique](#2-stack-technique)
3. [Architecture](#3-architecture)
4. [Navigation & écrans](#4-navigation--écrans)
5. [Modèles de données](#5-modèles-de-données)
6. [Base de données SQLite](#6-base-de-données-sqlite)
7. [État global (AppState)](#7-état-global-appstate)
8. [Services & utilitaires](#8-services--utilitaires)
9. [Design system](#9-design-system)
10. [Performance](#10-performance)
11. [Structure des dossiers](#11-structure-des-dossiers)
12. [Fonctionnalités à venir](#12-fonctionnalités-à-venir)

---

## 1. Vue d'ensemble

| Élément | Détail |
|---------|--------|
| **Nom** | ProxiArtisan BF |
| **Version** | 1.0.0+1 |
| **Plateforme** | Flutter (Android / iOS / desktop) |
| **Langue UI** | Français |
| **Zone géo** | Ouagadougou |
| **Mode données** | Local-first (SQLite sur l'appareil) |
| **Auth** | Simulée (login / logout en local) |

### Rôles utilisateur

| Rôle | Description |
|------|-------------|
| **Client** | Recherche artisans, carte, favoris, avis, profil |
| **Artisan** | Tableau de bord, gestion commerces, avis reçus, statistiques |

---

## 2. Stack technique

| Couche | Technologie |
|--------|-------------|
| UI | Flutter 3.x, Material 3 |
| État | `provider` (`ChangeNotifier` + `Selector`) |
| Persistance | `sqflite` |
| Carte | `flutter_map` + `latlong2` |
| Géolocalisation | `geolocator`, `geocoding` |
| Images réseau | `cached_network_image` |
| Icônes | `iconsax`, `font_awesome_flutter` |
| Polices | `google_fonts` |
| Liens externes | `url_launcher` (téléphone, WhatsApp) |

---

## 3. Architecture

### 3.1 Pattern général

Architecture en **couches** avec séparation claire :

```
UI (features/)  →  State (AppState)  →  Repository  →  SQLite (AppDatabase)
```

- **Pas de logique métier dans les widgets** : les écrans consomment `AppState` via `Provider`.
- **Repository unique** (`AppRepository`) : point d'accès aux données.
- **Recherche en mémoire** : les artisans sont chargés une fois, filtrés côté `AppState` (pas de requête SQL à chaque frappe).

### 3.2 Diagramme de flux

```mermaid
flowchart TB
    subgraph UI["Couche UI"]
        RS[RootShell]
        CS[ClientShell]
        AS[ArtisanShell]
        Screens[Écrans & widgets]
    end

    subgraph State["Couche État"]
        AppState[AppState ChangeNotifier]
    end

    subgraph Data["Couche Données"]
        Repo[AppRepository]
        DB[(AppDatabase SQLite)]
    end

    subgraph Services["Services"]
        Loc[LocationService]
        Launch[launch_utils]
        Map[map_utils / geo_utils]
    end

    RS --> CS
    RS --> AS
    CS --> Screens
    AS --> Screens
    Screens -->|read/write| AppState
    AppState --> Repo
    Repo --> DB
    Screens --> Loc
    Screens --> Launch
    Screens --> Map
```

### 3.3 Point d'entrée

```
main.dart
  └── ChangeNotifierProvider<AppState>
        └── MaterialApp
              └── RootShell
                    ├── AppLoadingScreen (init BD)
                    ├── LoginScreen (non connecté)
                    ├── ClientShell (mode client)
                    └── ArtisanShell (mode artisan)
```

### 3.4 Gestion de la navigation

| Mécanisme | Usage |
|-----------|-------|
| `LazyIndexedStack` | Onglets bottom nav — construction lazy au 1er affichage |
| `CachedTabScreen` | Conservation de l'état scroll / keep-alive entre onglets |
| `Navigator.push` | Écrans secondaires (détail artisan, profil, paramètres, carte plein écran) |
| `RootShell` enum `AppMode` | Bascule client ↔ artisan |

---

## 4. Navigation & écrans

### 4.1 Arborescence complète

```
RootShell
├── LoginScreen                          [auth]
│
├── ClientShell (5 onglets)
│   ├── [0] HomeScreen                   Accueil
│   │         ├── HomeTopSection         Header vert (logo, recherche, filtres)
│   │         ├── CategorySelector       Catégories horizontales
│   │         ├── MapSection             Carte preview
│   │         ├── FavoriteArtisanCard    Liste artisans
│   │         └── ArtisanCtaBanner       Bannière « Vous êtes artisan ? »
│   │
│   ├── [1] SearchScreen                 Rechercher
│   │         └── FullscreenMapScreen    Carte résultats (push)
│   │
│   ├── [2] FavoritesScreen              Mes favoris
│   │
│   ├── [3] MyReviewsScreen              Mes avis
│   │
│   └── [4] ProfileScreen                Profil
│             ├── EditProfileScreen      (push)
│             ├── SettingsScreen         (push)
│             ├── HelpSupportScreen      (push)
│             └── AboutScreen            (push)
│
├── NotificationsScreen                  (push depuis cloche accueil)
│
├── ArtisanDetailScreen                  (push depuis carte / liste)
│
└── ArtisanShell (4 onglets)
    ├── [0] ArtisanDashboardScreen       Tableau de bord
    ├── [1] MyBusinessesScreen           Mes commerces
    ├── [2] ArtisanReviewsScreen         Avis reçus
    └── [3] ArtisanProfileScreen         Profil artisan
              ├── EditProfileScreen      (push)
              ├── ArtisanStatsScreen     (push)
              ├── SettingsScreen         (push)
              ├── HelpSupportScreen      (push)
              └── AboutScreen            (push)
```

---

### 4.2 Écrans — Espace client

#### LoginScreen
| | |
|---|---|
| **Fichier** | `lib/features/profile/login_screen.dart` |
| **Accès** | Au démarrage si `isLoggedIn = false` |
| **Contenu** | Logo, titre ProxiArtisan BF, bouton connexion simulée |
| **Actions** | `AppState.login()` |

#### HomeScreen — Accueil
| | |
|---|---|
| **Fichier** | `lib/features/home/home_screen.dart` |
| **Onglet** | Accueil (index 0) |
| **Sections** | Header vert → Catégories → Carte → Liste artisans → Bannière CTA |
| **Filtres** | Catégorie, « Autour de moi » (géolocalisation) |
| **Actions** | Ouvrir recherche, profil, détail artisan, carte plein écran, espace artisan |

**Widgets clés :**
- `HomeTopSection` — logo, titre, cloche notifications, avatar, barre recherche + bouton Filtres
- `CategorySelector` — Tous, Mécanicien, Couturier, Coiffeur, Soudeur, Électricien, Plombier
- `MapSection` — carte interactive avec marqueurs, « Autour de moi », agrandir
- `ArtisanCard` / `FavoriteArtisanCard` — fiche artisan (note, distance, appel, WhatsApp, favori)

#### SearchScreen — Rechercher
| | |
|---|---|
| **Fichier** | `lib/features/search/search_screen.dart` |
| **Onglet** | Rechercher (index 1) |
| **Contenu** | Header vert + champ recherche actif + bouton carte |
| **Comportement** | Debounce 350 ms, résultats en temps réel, pull-to-refresh |
| **Actions** | Ouvrir fiche artisan, carte plein écran des résultats |

#### FavoritesScreen — Mes favoris
| | |
|---|---|
| **Fichier** | `lib/features/favorites/favorites_screen.dart` |
| **Onglet** | Mes favoris (index 2) |
| **Contenu** | Liste des artisans favoris avec état vide |
| **Layout** | `ClientSubPageLayout` |

#### MyReviewsScreen — Mes avis
| | |
|---|---|
| **Fichier** | `lib/features/reviews/my_reviews_screen.dart` |
| **Onglet** | Mes avis (index 3) |
| **Contenu** | Avis laissés par le client (note, commentaire, date) |
| **Layout** | `ClientSubPageLayout` |

#### ProfileScreen — Profil
| | |
|---|---|
| **Fichier** | `lib/features/profile/profile_screen.dart` |
| **Onglet** | Profil (index 4) |
| **Contenu** | Carte profil, bannière CTA artisan, menus groupés |
| **Menus** | Modifier profil, Paramètres, Espace artisan, Aide, À propos, Déconnexion |

#### Écrans secondaires client (push)

| Écran | Fichier | Description |
|-------|---------|-------------|
| **ArtisanDetailScreen** | `home/artisan_detail_screen.dart` | Fiche artisan : photo, note, description, Appeler, WhatsApp, favori |
| **FullscreenMapScreen** | `home/fullscreen_map_screen.dart` | Carte plein écran + carrousel fiches au tap marqueur |
| **NotificationsScreen** | `notifications/notifications_screen.dart` | Liste notifications, badge non lues, tout marquer lu |
| **EditProfileScreen** | `profile/edit_profile_screen.dart` | Formulaire nom, e-mail, localisation |
| **SettingsScreen** | `profile/settings_screen.dart` | Toggles notifications (global, avis, promos) |
| **HelpSupportScreen** | `profile/help_support_screen.dart` | FAQ + contact |
| **AboutScreen** | `profile/about_screen.dart` | Infos app, version |

---

### 4.3 Écrans — Espace artisan

#### ArtisanDashboardScreen — Tableau de bord
| | |
|---|---|
| **Fichier** | `lib/features/artisan/artisan_dashboard_screen.dart` |
| **Onglet** | Accueil artisan (index 0) |
| **Contenu** | Header « Bonjour [nom] », stats, commerces récents, avis récents |
| **Widgets** | `ArtisanHeader`, `WelcomeCard`, `StatsRow`, `BusinessCard`, `ReviewCard` |

#### MyBusinessesScreen — Mes commerces
| | |
|---|---|
| **Fichier** | `lib/features/artisan/my_businesses_screen.dart` |
| **Onglet** | Commerces (index 1) |
| **Contenu** | Onglets Publiés / Brouillons, cartes commerce |
| **Actions** | Publier / dépublier (`toggleBusinessPublish`) |

#### ArtisanReviewsScreen — Avis
| | |
|---|---|
| **Fichier** | `lib/features/artisan/artisan_reviews_screen.dart` |
| **Onglet** | Avis (index 2) |
| **Contenu** | Liste avis clients reçus |

#### ArtisanProfileScreen — Profil artisan
| | |
|---|---|
| **Fichier** | `lib/features/artisan/artisan_profile_screen.dart` |
| **Onglet** | Profil (index 3) |
| **Contenu** | Carte profil, menus (stats, paramètres, retour client, déconnexion) |

#### ArtisanStatsScreen
| | |
|---|---|
| **Fichier** | `lib/features/artisan/artisan_stats_screen.dart` |
| **Accès** | Push depuis profil artisan |
| **Contenu** | Statistiques commerces et avis |

---

### 4.4 Bottom navigation

**Client** (`AppBottomNavBar`) — 5 onglets :
1. Accueil
2. Rechercher
3. Mes favoris
4. Mes avis
5. Profil

**Artisan** (`ArtisanBottomNavBar`) — 4 onglets :
1. Tableau de bord
2. Mes commerces
3. Avis
4. Profil

---

## 5. Modèles de données

| Modèle | Fichier | Rôle |
|--------|---------|------|
| `Artisan` | `models/artisan.dart` | Artisan catalogue (coords, note, contact) |
| `Business` | `models/business.dart` | Commerce artisan (publié / brouillon) |
| `UserProfile` | `models/user_profile.dart` | Profil client (id=1) ou artisan (id=2) |
| `UserReview` | `models/user_review.dart` | Avis laissé par un client |
| `Review` | `models/user_review.dart` | Avis reçu par un artisan |
| `AppSettings` | `models/app_settings.dart` | Préférences notifications + session |
| `AppNotification` | `models/app_notification.dart` | Notification in-app |
| `CategoryItem` | `models/category_item.dart` | Item catégorie (label + icône) |
| `UserLocationData` | `models/user_location.dart` | Position utilisateur + label |

---

## 6. Base de données SQLite

| Propriété | Valeur |
|-----------|--------|
| **Fichier** | `proxiartisan.db` |
| **Version schéma** | 3 |
| **Singleton** | `AppDatabase.instance` |

### Tables

| Table | Description |
|-------|-------------|
| `artisans` | Catalogue artisans (nom, catégorie, coords, note, téléphone…) |
| `favorites` | IDs artisans favoris (clé = `artisan_id`) |
| `client_reviews` | Avis écrits par le client |
| `businesses` | Commerces artisan (statut publié/brouillon) |
| `artisan_reviews` | Avis reçus par l'artisan |
| `user_profiles` | Profils client (id=1) et artisan (id=2) |
| `app_settings` | Clé/valeur (notifications, session) |
| `notifications` | Notifications in-app (type, lu/non lu, artisan lié) |

### Migrations

| Version | Changement |
|---------|------------|
| v1 → v2 | Table `app_settings` + seed paramètres |
| v2 → v3 | Table `notifications` + 5 notifications d'exemple |

### Données seed (démo)

- **4 artisans** : Garage Abdou, Atelier Couture Fatim, Salon Coiffure Elite, Électricité Pro
- **2 favoris** pré-enregistrés
- **2 commerces** artisan (1 publié, 1 brouillon)
- **Profils** : Issa Konaté (client), Abdou Traoré (artisan)

---

## 7. État global (AppState)

**Fichier :** `lib/state/app_state.dart`

### Propriétés exposées

```dart
bool isInitialLoading, isRefreshing
List<Artisan> artisans
Set<int> favoriteIds
List<UserReview> clientReviews
List<Business> businesses
List<Review> artisanReviews
UserProfile? clientProfile, artisanProfile
AppSettings settings
List<AppNotification> notifications
int unreadNotificationCount
List<Artisan> favoriteArtisans  // getter cache
```

### Méthodes principales

| Méthode | Action |
|---------|--------|
| `init()` | Ouvre BD + premier `refresh()` |
| `refresh()` | Recharge toutes les données en parallèle |
| `toggleFavorite(id)` | Ajoute/retire favori |
| `searchArtisans(query, category)` | Filtre en mémoire |
| `updateProfile(profile)` | Met à jour profil client ou artisan |
| `updateSettings(settings)` | Sauvegarde préférences |
| `login()` / `logout()` | Session simulée |
| `toggleBusinessPublish(id)` | Publie / met en brouillon |
| `markNotificationRead(id)` | Marque une notification lue |
| `markAllNotificationsRead()` | Tout marquer lu |

### Consommation UI

Les écrans utilisent `Selector<AppState, T>` pour ne rebuild que sur les données nécessaires.

---

## 8. Services & utilitaires

| Module | Fichier | Rôle |
|--------|---------|------|
| **LocationService** | `services/location_service.dart` | GPS, permissions, statuts |
| **geo_utils** | `core/utils/geo_utils.dart` | Tri par distance, labels |
| **map_utils** | `core/utils/map_utils.dart` | Validation LatLng, fit bounds carte |
| **launch_utils** | `core/utils/launch_utils.dart` | Appels téléphone, WhatsApp |
| **list_memo** | `core/performance/list_memo.dart` | Mémoisation listes filtrées accueil |

---

## 9. Design system

### Couleurs (`AppColors`)

| Token | Hex | Usage |
|-------|-----|-------|
| `primaryGreen` | `#215454` | Header, boutons principaux |
| `accentYellow` | `#FFC107` | Logo, étoiles titre |
| `notificationBadge` | `#f6b32f` | Badge cloche |
| `lightGreen` / `lightGreenBg` | `#E8F5E9` / `#F1F8F4` | Fonds légers |
| `screenBg` | `#f4f8f6` | Fond écrans secondaires |

### Composants réutilisables

| Widget | Fichier | Usage |
|--------|---------|-------|
| `HeaderPatternBackground` | `widgets/header_pattern_background.dart` | Fond vert + motif africain |
| `AppLogo` / `AppTitleText` | `widgets/shared_ui.dart` | Branding ProxiArtisan BF |
| `ClientSubPageLayout` | `features/client/widgets/client_page_header.dart` | Header vert + corps blanc arrondi |
| `ArtisanSubPageLayout` | `features/artisan/widgets/artisan_sub_page_layout.dart` | Idem côté artisan |
| `appCardDecoration` | `widgets/shared_ui.dart` | Cartes avec ombre légère |
| `AppEmptyState` | `widgets/ux_helpers.dart` | États vides |
| `AppSnackBar` | `widgets/ux_helpers.dart` | Retours utilisateur |
| `AppHaptics` | `widgets/ux_helpers.dart` | Retour tactile |

### Responsive

Toutes les dimensions UI sont **proportionnelles à la largeur écran** : `width * 0.0XX`.

### Assets

| Asset | Chemin |
|-------|--------|
| Motif header | `assets/images/header_pattern.jpg` |

---

## 10. Performance

| Optimisation | Implémentation |
|--------------|----------------|
| Lazy tabs | `LazyIndexedStack` — onglet construit au 1er affichage |
| Keep-alive | `CachedTabScreen` + `AutomaticKeepAliveClientMixin` |
| Rebuilds ciblés | `Selector` au lieu de `context.watch` global |
| Carte différée | `MapSection` : affichage carte après 1 frame |
| Cache images | `cached_network_image` + limite cache dans `main.dart` |
| Listes mémoïsées | `ListMemo` pour filtres accueil |
| Pull-to-refresh | Sans notification au début (notifie seulement à la fin) |
| Préchargement | Motif header préchargé post-frame |

---

## 11. Structure des dossiers

```
lib/
├── main.dart                          Point d'entrée
├── core/
│   ├── theme/                         AppColors, AppTheme
│   ├── utils/                         geo, map, launch
│   └── performance/                   list_memo
├── data/
│   ├── database/                      AppDatabase (SQLite)
│   └── repositories/                  AppRepository
├── models/                            Entités Dart
├── services/                          LocationService
├── state/                             AppState (Provider)
├── features/
│   ├── main/                          RootShell, ClientShell
│   ├── home/                          Accueil, carte, fiche artisan
│   ├── search/                        Recherche
│   ├── favorites/                     Favoris
│   ├── reviews/                       Mes avis client
│   ├── profile/                       Profil, login, paramètres
│   ├── notifications/                 Notifications in-app
│   ├── artisan/                       Espace artisan complet
│   └── client/                        Layouts header client
└── widgets/                           Composants partagés
```

---

## 12. Fonctionnalités à venir

| Fonctionnalité | État actuel |
|----------------|-------------|
| Ajouter un commerce (formulaire) | Sheet « bientôt disponible » |
| Changement photo profil | Sheet « bientôt disponible » |
| Filtres avancés accueil | Redirige vers onglet Rechercher |
| Backend / API distante | Non implémenté (100 % local) |
| Push notifications système | Non implémenté (notifications in-app seulement) |
| Authentification réelle | Simulée (toggle local) |

---

## Lancer le projet

```bash
flutter pub get
flutter run
```

### Tests

```bash
flutter analyze lib
flutter test
```

---

*Documentation générée pour ProxiArtisan BF — v1.0.0*
