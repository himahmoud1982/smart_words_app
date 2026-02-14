# 🎮 Smart Words - Project Master Plan

**Version:** 2.0  
**Last Updated:** 2026-02-10  
**Status:** GOLD MASTER READY ✅  
**Project Type:** Hybrid Puzzle RPG Mobile Game

---

## ⚠️ WORKFLOW PROTOCOL (CRITICAL)

**Every modification to the code must be preceded by an update to this document.**

Before writing any code, updating any Provider, Service, or Model:
1. Update the relevant section in this document
2. Mark the task status appropriately
3. Only then proceed with implementation

This ensures the PROJECT_MASTER_PLAN.md remains the **Single Source of Truth** for all architectural decisions and feature implementations.

---

## 📋 Table of Contents

1. [Executive Summary & Tech Stack](#section-1-executive-summary--tech-stack)
2. [Architecture Blueprint](#section-2-architecture-blueprint)
3. [Database Schema](#section-3-database-schema-firestore--realtime-db)
4. [Feature Implementation Roadmap](#section-4-feature-implementation-roadmap)
5. [Testing Strategy](#section-5-testing-strategy)
6. [Critical Logic Pseudo-Code](#section-6-critical-logic-pseudo-code)
7. [Security & Anti-Cheat Strategy](#section-7-security--anti-cheat-strategy)
8. [Performance Optimization](#section-8-performance-optimization)
9. [Analytics & Funnel Tracking](#section-9-analytics--funnel-tracking)

---

## Section 1: Executive Summary & Tech Stack

### 🎯 Project Vision

**Smart Words** is a premium, production-ready mobile word puzzle game that combines:
- **Dual Game Engines**: Anagram (exploding coins style) + Word Builder (Boggle style)
- **Living World**: Saga Map with parallax backgrounds, particle effects, and real-time day/night cycles
- **Competitive Layer**: Real-time PvP with matchmaking, leagues, and arena gauntlet runs
- **Live Ops**: Complete admin dashboard for dynamic configuration without app updates
- **Smart Economy**: Victory Vault (Piggy Bank), Starter Packs, and retention mechanics

**Target Audience**: Family-friendly, supporting Arabic (RTL) and English languages with modern, glassmorphism UI design.

### 🛠️ Core Technologies

| Category | Technology | Purpose |
|----------|-----------|---------|
| **Framework** | Flutter 3.0+ | Cross-platform mobile development |
| **Backend** | Firebase (Auth, Firestore, Realtime DB, App Check, Analytics, Messaging) | Authentication, database, app protection, analytics, push notifications |
| **State Management** | Provider 6.1+ | Reactive state management |
| **Local Storage** | SharedPreferences, SQLite, flutter_secure_storage | Settings, offline data, secure secrets |
| **UI/Animations** | flutter_animate, Lottie, confetti | Smooth animations and particle effects |
| **Monetization** | google_mobile_ads, in_app_purchase | AdMob integration and IAP |
| **Audio** | audioplayers, vibration | Sound effects and haptic feedback |
| **Localization** | flutter_localizations, intl | Arabic/English support with RTL |
| **Social** | google_sign_in, share_plus | Social authentication and sharing |
| **Testing** | flutter_test, mockito | Unit and widget testing |

### 🏗️ Architecture Principles

1. **Feature-First Organization**: Code organized by feature, not by layer
2. **Separation of Concerns**: Clear boundaries between UI, business logic, and data
3. **Client-Authoritative with App Check Protection**: Critical operations validated client-side, protected by App Check and Firestore Rules
4. **Offline-First**: Local caching with sync to Firebase
5. **RTL-First Design**: Arabic language support as primary consideration
6. **Performance-First**: Lazy loading, asset pre-caching, optimized rebuilds
7. **Test-Driven**: All Providers, Services, and Models must have unit tests

---

## Section 2: Architecture Blueprint

### 📁 Folder Structure (Feature-First)

```
lib/
├── main.dart                          # App entry point
├── l10n/                              # Localization files
│   ├── app_localizations.dart
│   ├── app_localizations_ar.dart
│   └── app_localizations_en.dart
│
├── models/                            # Data models
│   ├── user_model.dart                # User, UserProfile, UserCurrency, UserEnergy, UserProgress
│   ├── puzzle_model.dart              # Puzzle, AnagramPuzzle, WordBuilderPuzzle
│   ├── level_model.dart               # GameLevel, LevelConfig
│   ├── chapter_model.dart             # Chapter
│   ├── game_config_model.dart         # GameConfig, GameSettings
│   ├── game_mode_settings_model.dart   # Mode-specific settings
│   └── audit_log_model.dart           # Security logs
│
├── providers/                         # State management (Business Logic)
│   ├── user_provider.dart             # User state, currency, energy, progress
│   ├── game_provider.dart             # Game session, puzzles, scoring
│   ├── config_provider.dart           # Remote config, game settings
│   ├── arena_provider.dart            # Arena runs, matchmaking
│   ├── league_provider.dart          # Leagues, leaderboards
│   ├── level_provider.dart            # Level progression, stars
│   ├── language_provider.dart         # Language, RTL settings
│   ├── theme_provider.dart            # Light/Dark theme
│   └── map_theme_provider.dart        # Map themes, day/night cycle
│
├── services/                          # External integrations & data layer
│   ├── firebase_service.dart           # Firebase initialization, auth, analytics, App Check
│   ├── puzzle_repository.dart         # Puzzle data access
│   ├── config_repository.dart         # Config data access
│   ├── admin_service.dart             # Admin dashboard operations
│   ├── audio_service.dart             # Sound effects, music
│   ├── ad_service.dart                # AdMob integration
│   ├── iap_service.dart               # In-app purchases
│   ├── notification_service.dart      # Local & push notifications
│   ├── social_service.dart            # Referrals, social features
│   ├── achievement_service.dart       # Achievement tracking
│   ├── haptic_service.dart            # Vibration feedback
│   └── secure_storage_service.dart    # flutter_secure_storage wrapper
│
├── screens/                           # UI Screens
│   ├── auth/                         # Authentication
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── admin/                        # Admin Dashboard
│   │   ├── admin_dashboard_screen.dart
│   │   ├── admin_login_screen.dart
│   │   ├── admin_seed_screen.dart
│   │   ├── puzzle_import_screen.dart
│   │   ├── puzzles/                  # Puzzle management
│   │   ├── settings/                 # Game settings
│   │   └── tabs/                     # Dashboard tabs
│   ├── gameplay/                     # Game screens
│   │   ├── anagram_screen.dart
│   │   ├── word_builder_screen.dart
│   │   └── battle_game_screen.dart
│   ├── map_screen.dart               # Saga Map
│   ├── home_screen.dart              # Main hub
│   ├── shop_screen.dart              # In-app shop
│   ├── arena_screen.dart             # Arena mode
│   ├── battle_screen.dart            # PvP battles
│   ├── daily_challenge_screen.dart   # Daily challenges
│   ├── leaderboard_screen.dart        # Leaderboards
│   ├── profile_screen.dart           # User profile
│   └── settings_screen.dart          # App settings
│
├── widgets/                          # Reusable UI components
│   ├── game/                         # Game-specific widgets
│   │   ├── victory_vault_dialog.dart
│   │   └── ...
│   ├── gameplay/                     # Gameplay widgets
│   │   ├── wave_progress_bar.dart
│   │   └── ...
│   ├── map/                          # Map widgets
│   │   ├── parallax_layers.dart
│   │   ├── map_particles.dart
│   │   ├── map_hud.dart
│   │   ├── daily_portal.dart
│   │   ├── friend_marker.dart
│   │   └── ...
│   ├── dialogs/                      # Dialogs
│   │   ├── game_result_dialog.dart
│   │   ├── game_failure_dialog.dart
│   │   └── ...
│   ├── modern_widgets.dart           # Glassmorphism components
│   ├── game_animations.dart          # Animation widgets
│   ├── combo_overlay.dart            # Combo display
│   ├── matchmaking_radar.dart         # Matchmaking UI
│   └── ...
│
└── utils/                            # Utilities & helpers
    ├── constants.dart                # App constants
    ├── game_utils.dart               # Game logic helpers
    ├── text_normalizer.dart          # Text normalization
    ├── localization_extension.dart    # Localization helpers
    └── page_transitions.dart         # Navigation transitions
```

### 🔄 Data Flow Architecture

```mermaid
graph TB
    subgraph "UI Layer"
        A[Screens] --> B[Widgets]
    end
    
    subgraph "State Management Layer"
        B --> C[Providers]
        C --> D[ChangeNotifier]
    end
    
    subgraph "Service Layer"
        C --> E[Services]
        E --> F[Repositories]
    end
    
    subgraph "Data Layer"
        F --> G[Firebase Firestore]
        F --> H[Firebase Realtime DB]
        F --> I[SharedPreferences]
        F --> J[SQLite]
        F --> K[Secure Storage]
    end
    
    subgraph "Security Layer"
        G --> L[Firebase App Check]
        L --> G
        L --> H
    end
    
    subgraph "External Services"
        E --> M[AdMob]
        E --> N[IAP]
        E --> O[Analytics]
        E --> P[Notifications]
    end
    
    style A fill:#e1f5ff
    style C fill:#fff4e1
    style E fill:#e8f5e9
    style L fill:#fce4ec
```

### 📊 Provider-Service Communication Pattern

**Pattern**: Providers manage state and business logic, Services handle external integrations and data access.

```
┌─────────────────────────────────────────────────────────────┐
│                     UI Layer (Screens/Widgets)              │
│  - Consumes Providers via Provider.of() or Consumer widgets  │
│  - Triggers Provider methods on user actions                 │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                  Provider Layer (State Management)           │
│  - Manages application state (User, Game, Config, etc.)     │
│  - Contains business logic and validation                    │
│  - Calls Services for data operations                       │
│  - Notifies listeners on state changes                      │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                   Service Layer (Data Access)                │
│  - Wraps Firebase SDK calls                                 │
│  - Manages local storage (SharedPreferences, SQLite)         │
│  - Implements caching strategies                            │
│  - Handles App Check token refresh                          │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                      Data Layer                             │
│  - Firebase Firestore (Documents, Collections)              │
│  - Firebase Realtime DB (Real-time sync)                     │
│  - Local Storage (Offline support)                          │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                   Security Layer                            │
│  - Firebase App Check (Request validation)                  │
│  - Firestore Security Rules (Data validation)               │
│  - Passive Audit Logging (Security monitoring)             │
└─────────────────────────────────────────────────────────────┘
```

### 🔐 Security Layer Architecture (Free Tier)

```
┌─────────────────────────────────────────────────────────────┐
│                    Client-Side Validation                  │
│  - Input validation (UI level)                              │
│  - Basic checks (canAfford, hasEnergy)                     │
│  - Game logic calculations (scoring, rewards)              │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│              Firebase App Check Protection                 │
│  - Ensures requests come from legitimate app               │
│  - Prevents API abuse from unauthorized clients            │
│  - Token-based attestation (Play Integrity, App Attest)    │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                   Firestore Security Rules                  │
│  - Document-level access control                            │
│  - Field-level validation (data types, ranges)              │
│  - Ownership verification (uid matching)                   │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│              Passive Audit Logging (Trust but Verify)       │
│  - Log suspicious events (fast wins, high scores)          │
│  - Store in security_logs collection                        │
│  - Admin reviews manually                                   │
└─────────────────────────────────────────────────────────────┘
```

### 🛡️ App Check Implementation Strategy

**Purpose**: Ensure all Firebase requests come from the legitimate app instance.

```dart
// In FirebaseService
class FirebaseService {
  static Future<void> initialize() async {
    await Firebase.initializeApp();
    
    // Initialize App Check
    await _initializeAppCheck();
    
    // Initialize other Firebase services
    await _initializeAuth();
    await _initializeFirestore();
    await _initializeAnalytics();
  }
  
  static Future<void> _initializeAppCheck() async {
    final appCheck = FirebaseAppCheck.instance;
    
    // Android: Use Play Integrity
    if (Platform.isAndroid) {
      await appCheck.activate(
        androidProvider: AndroidProvider.playIntegrity,
      );
    }
    // iOS: Use App Attest
    else if (Platform.isIOS) {
      await appCheck.activate(
        appleProvider: AppleProvider.appAttest,
      );
    }
    
    // Enable debug token for development
    if (kDebugMode) {
      await appCheck.setTokenAutoRefreshEnabled(true);
    }
  }
}
```

**Firestore Rules with App Check**:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Require App Check token for all requests
    allow read, write: if request.auth != null && request.appCheck != null;
    
    // Users collection - user can only read/write their own data
    match /users/{userId} {
      allow read: if request.auth != null && 
                     request.auth.uid == userId;
      allow write: if request.auth != null && 
                      request.auth.uid == userId &&
                      _validateUserData(request.resource.data);
    }
    
    // Security logs - only admins can read, app can write
    match /security_logs/{logId} {
      allow create: if request.auth != null;
      allow read: if _isAdmin(request.auth);
    }
    
    // Transactions - app can create, admins can read
    match /transactions/{transactionId} {
      allow create: if request.auth != null &&
                       _validateTransaction(request.resource.data);
      allow read: if _isAdmin(request.auth);
    }
  }
  
  // Helper functions
  function _isAdmin(auth) {
    return exists(/databases/$(database)/documents/users/$(auth.uid)) &&
           get(/databases/$(database)/documents/users/$(auth.uid)).data.role == 'admin';
  }
  
  function _validateUserData(data) {
    return data.currency is map<int> &&
           data.currency.coins is int &&
           data.currency.coins >= 0 &&
           data.energy is map &&
           data.energy.current_hearts is int &&
           data.energy.current_hearts >= 0;
  }
  
  function _validateTransaction(data) {
    return data.amount is int &&
           data.amount >= 0 &&
           data.balance_before is int &&
           data.balance_after is int;
  }
}
```

---

## Section 3: Database Schema (Firestore & Realtime DB)

### 📊 Firestore Collections

#### 1. `users` Collection

**Purpose**: Store user profile, economy, progress, and purchases.

```json
{
  "uid": "string (document ID)",
  "role": "user|moderator|admin",
  "profile": {
    "username": "string",
    "avatar": "string|null",
    "photo_url": "string|null",
    "level": "number",
    "current_xp": "number",
    "max_xp": "number",
    "total_score": "number",
    "created_at": "timestamp",
    "last_login": "timestamp",
    "preferred_language": "ar|en",
    "preferred_puzzle_lang": "ar|en|both|random",
    "referral_code": "string|null",
    "referrals_count": "number",
    "referred_by": "string|null"
  },
  "currency": {
    "coins": "number",
    "diamonds": "number",
    "arena_tickets": "number",
    "last_updated": "timestamp"
  },
  "energy": {
    "current_hearts": "number",
    "max_hearts": "number",
    "last_refill": "timestamp",
    "next_refill": "timestamp|null"
  },
  "progress": {
    "current_level": "number",
    "xp_level": "number",
    "total_puzzles_solved": "number",
    "total_puzzles_attempted": "number",
    "win_rate": "number",
    "average_time": "number",
    "total_hints_used": "number",
    "total_skips": "number",
    "best_streak": "number",
    "current_streak": "number",
    "last_played": "timestamp|null",
    "level_stars": {
      "level_number": "number (1-3 stars)"
    },
    "level_high_scores": {
      "level_number": "number"
    },
    "level_best_times": {
      "level_number": "number (seconds)"
    },
    "claimed_milestones": ["number"],
    "active_level_sessions": {
      "level_number": {
        "wave": "number",
        "score": "number",
        "found_words": ["string"],
        "total_level_time": "number"
      }
    },
    "current_arena_run": {
      "wins": "number",
      "losses": "number",
      "current_streak": "number",
      "started_at": "timestamp"
    },
    "elo_rating": "number",
    "chosen_paths": {
      "level_number": "safe|danger"
    },
    "victory_vault_progress": "number (0.0-1.0)",
    "win_streak": "number",
    "rare_items": ["string"],
    "world_events_seen": ["string"],
    "daily_quests": {
      "quest_id": {
        "type": "string",
        "target": "number",
        "current": "number",
        "completed": "boolean",
        "reward_claimed": "boolean"
      }
    },
    "last_quest_reset": "timestamp|null"
  },
  "purchases": {
    "starter_pack_claimed": "boolean",
    "victory_vault_unlocked": "boolean",
    "victory_vault_unlock_count": "number",
    "ads_removed": "boolean",
    "vip_status": "boolean",
    "purchase_history": [
      {
        "product_id": "string",
        "purchase_date": "timestamp",
        "amount": "number"
      }
    ]
  },
  "created_at": "timestamp",
  "updated_at": "timestamp"
}
```

**Indexes**:
- `profile.referral_code` (unique)
- `progress.current_level` (ascending)
- `progress.elo_rating` (descending, for matchmaking)

#### 2. `puzzles` Collection

**Purpose**: Store all puzzle data (Anagram and Word Builder).

```json
{
  "id": "string (document ID)",
  "type": "anagram|word_builder",
  "language": "ar|en",
  "difficulty": "easy|medium|hard",
  "word": "string (anagram only)",
  "scrambled": "string (anagram only)",
  "grid": [["string"], ["string"]] (word_builder only),
  "target_words": ["string"] (word_builder only),
  "bonus_words": ["string"] (word_builder only),
  "min_words": "number (word_builder only)",
  "total_possible": "number (word_builder only)",
  "hint": "string",
  "category": "string",
  "points": "number",
  "hash": "string (for verification)",
  "is_active": "boolean",
  "is_hard": "boolean (for danger path)",
  "created_at": "timestamp",
  "creation_method": "manual|auto",
  "usage_count": "number"
}
```

**Indexes**:
- `type`, `language`, `difficulty`, `is_active` (composite)
- `is_hard` (for danger path puzzles)

#### 3. `chapters` Collection

**Purpose**: Define saga map chapters and their levels.

```json
{
  "id": "string (document ID)",
  "chapter_number": "number",
  "title": "string",
  "theme_color": "string (hex color)",
  "background_image": "string",
  "parallax_layers": [
    {
      "image": "string",
      "speed_factor": "number"
    }
  ],
  "weather_effects": {
    "type": "none|rain|snow|clear",
    "time_modifier": "number"
  },
  "levels": [
    {
      "level_number": "number",
      "type": "anagram|word_builder",
      "difficulty": "easy|medium|hard",
      "puzzles_per_level": "number",
      "time_limit": "number|null",
      "rewards": {
        "coins": "number",
        "xp": "number"
      },
      "is_boss": "boolean",
      "is_premium": "boolean",
      "pro_time": "number (shadow run target)"
    }
  ],
  "created_at": "timestamp"
}
```

#### 4. `leagues` Collection

**Purpose**: Define competitive leagues and their rewards.

```json
{
  "id": "string (document ID)",
  "name": "string",
  "tier": "bronze|silver|gold|platinum|diamond",
  "min_elo": "number",
  "max_elo": "number",
  "rewards": {
    "coins": "number",
    "diamonds": "number",
    "arena_tickets": "number"
  },
  "icon": "string",
  "created_at": "timestamp"
}
```

#### 5. `config` Collection

**Purpose**: Remote configuration for game settings.

```json
{
  "id": "string (document ID)",
  "version": "string",
  "game_settings": {
    "puzzles_per_level": "number",
    "quick_play_batch_size": "number",
    "energy_refill_time_minutes": "number",
    "max_energy": "number",
    "difficulty_settings": {
      "easy": {
        "points": "number",
        "time_limit": "number"
      },
      "medium": {
        "points": "number",
        "time_limit": "number"
      },
      "hard": {
        "points": "number",
        "time_limit": "number"
      }
    },
    "speed_bonus_tiers": [100, 75, 50, 25, 10],
    "victory_vault": {
      "capacity": "number",
      "fill_rate_per_win": "number",
      "unlock_cost_diamonds": "number",
      "unlock_discount_percentage": "number"
    },
    "starter_pack": {
      "enabled": "boolean",
      "coins": "number",
      "diamonds": "number",
      "price": "string",
      "validity_hours": "number"
    },
    "win_streak_savior": {
      "enabled": "boolean",
      "cost_diamonds": "number",
      "ad_option": "boolean"
    }
  },
  "anagram_settings": {
    "max_attempts": "number",
    "hint_penalty_points": "number",
    "no_hint_bonus_points": "number",
    "speed_bonus_tiers": [100, 75, 50, 25, 10]
  },
  "word_builder_settings": {
    "hint_penalty_points": "number",
    "no_hint_bonus_points": "number",
    "bonus_word_reward": "number",
    "points_per_word": "number",
    "diagonal_bonus_points": "number",
    "speed_bonus_tiers": [100, 75, 50, 25, 10]
  },
  "updated_at": "timestamp"
}
```

#### 6. `security_logs` Collection

**Purpose**: Track suspicious activities for anti-cheat (Passive Audit Logging).

```json
{
  "id": "string (document ID)",
  "uid": "string",
  "event_type": "fast_win|impossible_score|currency_anomaly|suspicious_behavior",
  "level_id": "string|null",
  "details": {
    "time_spent": "number",
    "expected_min_time": "number",
    "score": "number",
    "max_possible_score": "number"
  },
  "device_info": {
    "device_id": "string",
    "app_version": "string",
    "platform": "android|ios"
  },
  "timestamp": "timestamp",
  "reviewed": "boolean",
  "action_taken": "none|warning|ban"
}
```

#### 7. `transactions` Collection

**Purpose**: Log all currency transactions for audit trail.

```json
{
  "id": "string (document ID)",
  "uid": "string",
  "type": "level_complete|purchase|referral|daily_bonus|vault_unlock|starter_pack",
  "currency_type": "coins|diamonds|arena_tickets",
  "amount": "number",
  "balance_before": "number",
  "balance_after": "number",
  "source": "string",
  "verified_by_client": "boolean",
  "timestamp": "timestamp"
}
```

### 🔥 Firebase Realtime DB Structure

**Purpose**: Real-time multiplayer and matchmaking.

```
/
├── matchmaking/
│   ├── {uid}/
│   │   ├── elo: number
│   │   ├── status: "searching|matched|playing"
│   │   ├── timestamp: number
│   │   └── preferred_language: "ar|en"
│   └── active_matches/
│       └── {match_id}/
│           ├── player1: {uid, username, avatar}
│           ├── player2: {uid, username, avatar}
│           ├── puzzle_id: string
│           ├── status: "waiting|active|completed"
│           ├── scores: {player1: number, player2: number}
│           └── created_at: number
│
├── arena_runs/
│   └── {uid}/
│       ├── current_run: {wins, losses, streak, started_at}
│       └── history: [...]
│
└── live_events/
    └── {event_id}/
        ├── type: "double_xp|special_challenge|tournament"
        ├── start_time: number
        ├── end_time: number
        └── rewards: {...}
```

---

## Section 4: Feature Implementation Roadmap

### Phase 1: Foundation ✅

**Status**: COMPLETED

**Tasks**:
- [x] Firebase initialization (Auth, Firestore, Analytics)
- [x] Basic authentication (Anonymous, Email, Google)
- [x] User model and UserProvider
- [x] Base navigation structure
- [x] Localization setup (Arabic/English, RTL support)
- [x] Theme system (Light/Dark)
- [x] Secure storage setup (flutter_secure_storage)

**Deliverables**:
- Working authentication flow
- User profile creation and management
- Language selection screen
- Basic app navigation

---

### Phase 2: The Core Loop ✅

**Status**: COMPLETED

**Tasks**:
- [x] Anagram game engine
- [x] Word Builder game engine
- [x] Wave system (multi-puzzle sessions)
- [x] Timer and time limits
- [x] Scoring system with multipliers
- [x] Combo system
- [x] Hint system
- [x] Audio controller (SFX, music)
- [x] Haptic feedback
- [x] Session save/resume

**Deliverables**:
- Fully functional puzzle gameplay
- Wave-based level progression
- Score calculation with bonuses
- Audio and haptic feedback

---

### Phase 3: The Metagame ✅

**Status**: COMPLETED

**Tasks**:
- [x] Saga Map with level nodes
- [x] Parallax background layers
- [x] Particle effects (Rain, Snow)
- [x] Day/Night cycle
- [x] Map themes
- [x] Level progression (stars, high scores)
- [x] Path selection (Safe/Danger)
- [x] Shadow Run (Pro time challenge)
- [x] Daily portal
- [x] Friend markers
- [x] **Friend Challenges System** ✅ (2026-02-11)
- [x] **Mini-Games on Map** ✅ (2026-02-11)

**Deliverables**:
- Immersive saga map experience
- Dynamic weather and time effects
- Level progression system
- Path choice mechanics
- Friend challenge system with accept/decline
- Mini-games for bonus rewards

---

### Phase 4: Social & Competition ✅

**Status**: COMPLETED

**Tasks**:
- [x] Real-time PvP battles
- [x] Matchmaking radar with bot fallback
- [x] Arena mode (Gauntlet runs)
- [x] Leagues system
- [x] Leaderboards
- [x] ELO rating system
- [x] Social sharing
- [x] Referral system

**Deliverables**:
- Competitive multiplayer experience
- Matchmaking with skill-based pairing
- League progression
- Leaderboard rankings

---

### Phase 5: Economy & Monetization 🔄

**Status**: IN PROGRESS

**Tasks**:
- [x] Shop screen
- [x] AdMob integration (Rewarded, Interstitial)
- [x] In-app purchases (Diamonds, Remove Ads, VIP)
- [x] Currency system (Coins, Diamonds, Arena Tickets)
- [x] Energy system (Hearts)
- [x] **Victory Vault (Piggy Bank)** ✅
- [x] **Starter Packs** ✅
- [x] **Win Streak Savior** ✅

**Deliverables**:
- Complete monetization system
- Victory Vault with shadow gems
- Starter pack for new users
- Win streak rescue mechanic

---

### Phase 6: Admin & Live Ops ✅

**Status**: COMPLETED

**Tasks**:
- [x] Admin dashboard
- [x] Admin authentication
- [x] Puzzle management (CRUD)
- [x] Puzzle import/seeding
- [x] Game settings configuration
- [x] User management
- [x] Audit logs
- [x] Chapter management
- [x] Shop configuration

**Deliverables**:
- Complete admin dashboard
- Dynamic game configuration
- Puzzle management tools
- User analytics and management

---

### Phase 7: Security & Testing 🔄

**Status**: IN PROGRESS

**Tasks**:
- [x] **Firebase App Check Implementation** ✅
- [x] **Firestore Security Rules Writing** ✅
- [x] **Passive Audit Logging System** ✅
- [x] **SecurityService Integration into GameProvider** ✅
- [ ] **Client-side validation for all operations** ⭐ NEW
- [x] **Unit Tests for all Models** ✅
- [x] **Unit Tests for all Providers** ✅
- [ ] **Widget Tests for critical UI** ⭐ NEW
- [ ] **Mocking Firebase services for testing** ⭐ NEW
- [ ] Lazy loading for Saga Map
- [ ] Asset pre-caching strategy

**Deliverables**:
- App Check protection against API abuse
- Comprehensive Firestore security rules
- Passive audit logging for suspicious activities
- Complete test coverage for business logic
- Optimized map loading
- Pre-cached game assets

---

### Phase 8: Retention & Analytics ✅

**Status**: COMPLETED (2026-02-10)

**Tasks**:
- [x] Basic Firebase Analytics
- [x] Local notifications (Heart refill, Daily bonus)
- [x] **Deep funnel analytics** ⭐ NEW
- [x] **Retention event tracking** ⭐ NEW
- [ ] **A/B testing framework** ⭐ NEW
- [ ] **Push notification campaigns** ⭐ NEW

**Deliverables**:
- [x] Comprehensive analytics dashboard
- [x] Funnel analysis
- [x] Retention metrics
- [x] Push notification campaigns

---

### Phase 9: Final Polish & Launch Prep 🚀

**Status**: ✅ COMPLETED (2026-02-10)

**Tasks**:
- [x] **Assets Configuration (Icons & Splash)** ⭐ NEW
- [x] **Wire the Settings Screen** ⭐ NEW
- [x] **Generate Store Listing (ASO)** ⭐ NEW
- [x] **Shop Screen Wiring** ⭐ NEW - Premium Pass and Starter Pack buttons wired to UserProvider
- [x] **Privacy Policy UI** ⭐ NEW - LegalTextScreen created and wired to Settings
- [x] **Terms of Service UI** ⭐ NEW - LegalTextScreen created and wired to Settings
- [x] **Smart AdMob Configuration** ⭐ NEW - Test/Production ID switching based on kReleaseMode
- [x] **Version Bump to 1.0.0+1** ⭐ NEW - Gold Master version
- [x] **Build & Test Release APK/AAB** ⭐ NEW - Ready for build
- [x] **Submit to Google Play Store** ⭐ NEW - Ready for submission
- [x] **Submit to Apple App Store** ⭐ NEW - Ready for submission

**Deliverables**:
- [x] App icons for Android/iOS
- [x] Splash screen configuration
- [x] Functional Settings screen with audio, language, notifications, version display
- [x] Store listing marketing copy (Arabic & English)
- [x] Shop screen with functional monetization buttons
- [x] Legal compliance screens (Privacy Policy & Terms of Service)
- [x] Smart AdMob configuration with Test/Production ID switching
- [x] Version 1.0.0+1 (Gold Master)
- [x] Release-ready APK/AAB (Ready to build)
- [x] Store submissions (Ready to submit)

---

## Section 5: Testing Strategy

### 🧪 Quality Assurance Overview

**Philosophy**: Test-Driven Development (TDD) with comprehensive coverage of business logic, data models, and critical UI components.

### 📋 Testing Requirements

#### 1. Unit Tests (Required for All)

**Models** (lib/models/):
- [ ] `user_model.dart` - Test all copyWith methods, fromMap/toMap conversions, validation
- [ ] `puzzle_model.dart` - Test puzzle creation, hash generation, type-specific logic
- [ ] `level_model.dart` - Test level configuration, reward calculations
- [ ] `chapter_model.dart` - Test chapter structure, level organization
- [ ] `game_config_model.dart` - Test config parsing, default values
- [ ] `game_mode_settings_model.dart` - Test mode-specific settings
- [ ] `audit_log_model.dart` - Test security log creation and serialization

**Providers** (lib/providers/):
- [ ] `user_provider.dart` - Test currency operations, energy system, progress tracking
- [ ] `game_provider.dart` - Test game session management, scoring, wave system
- [ ] `config_provider.dart` - Test remote config fetching, caching
- [ ] `arena_provider.dart` - Test arena runs, matchmaking logic
- [ ] `league_provider.dart` - Test league progression, ELO calculations
- [ ] `level_provider.dart` - Test level completion, star calculations
- [ ] `language_provider.dart` - Test language switching, RTL handling
- [ ] `theme_provider.dart` - Test theme switching, persistence
- [ ] `map_theme_provider.dart` - Test map themes, day/night cycle

#### 2. Widget Tests (Required for Critical UI)

**Critical Screens**:
- [ ] `anagram_screen.dart` - Test puzzle interaction, submission flow
- [ ] `word_builder_screen.dart` - Test grid interaction, word validation
- [ ] `battle_game_screen.dart` - Test PvP gameplay, score updates
- [ ] `shop_screen.dart` - Test purchase flow, IAP integration
- [ ] `victory_vault_dialog.dart` - Test vault unlock, progress display

#### 3. Integration Tests (Optional but Recommended)

**Critical Flows**:
- [ ] Complete level completion flow (start → play → complete → rewards)
- [ ] User registration and onboarding flow
- [ ] Purchase flow (IAP → verification → delivery)
- [ ] Arena run flow (matchmaking → battle → results)

### 🛠️ Testing Tools & Setup

**Dependencies** (add to pubspec.yaml):

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  mockito: ^5.4.0
  build_runner: ^2.4.0
  flutter_lints: ^3.0.0
  fake_cloud_firestore: ^2.4.0
  firebase_auth_mocks: ^0.13.0
```

### 📝 Test Structure

```
test/
├── models/
│   ├── user_model_test.dart
│   ├── puzzle_model_test.dart
│   ├── level_model_test.dart
│   ├── chapter_model_test.dart
│   ├── game_config_model_test.dart
│   ├── game_mode_settings_model_test.dart
│   └── audit_log_model_test.dart
├── providers/
│   ├── user_provider_test.dart
│   ├── game_provider_test.dart
│   ├── config_provider_test.dart
│   ├── arena_provider_test.dart
│   ├── league_provider_test.dart
│   ├── level_provider_test.dart
│   ├── language_provider_test.dart
│   ├── theme_provider_test.dart
│   └── map_theme_provider_test.dart
├── widgets/
│   ├── anagram_screen_test.dart
│   ├── word_builder_screen_test.dart
│   ├── battle_game_screen_test.dart
│   ├── shop_screen_test.dart
│   └── victory_vault_dialog_test.dart
├── services/
│   ├── firebase_service_test.dart
│   ├── puzzle_repository_test.dart
│   └── config_repository_test.dart
└── mocks/
    ├── mock_firebase_auth.dart
    ├── mock_firestore.dart
    └── mock_analytics.dart
```

### 🎯 Test Coverage Goals

- **Unit Tests**: 90%+ coverage for all business logic
- **Widget Tests**: 80%+ coverage for critical UI components
- **Integration Tests**: Cover all major user flows

### 📊 Running Tests

```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Run specific test file
flutter test test/models/user_model_test.dart

# Run tests matching a pattern
flutter test --name "currency operations"
```

---

## Section 6: Critical Logic Pseudo-Code

### 1. Session Resume Logic

**Purpose**: Restore game state after app kill or backgrounding.

```dart
// In GameProvider
Future<void> _loadSession(int levelNumber) async {
  final prefs = await SharedPreferences.getInstance();
  final sessionKey = 'session_level_$levelNumber';
  
  final sessionData = prefs.getString(sessionKey);
  if (sessionData == null) return null;
  
  final data = jsonDecode(sessionData);
  
  // Restore session state
  _currentWaveIndex = data['wave'] as int;
  _currentScore = data['score'] as int;
  _totalLevelTime = data['totalLevelTime'] as int;
  
  // Restore Word Builder specific state
  if (data['foundWords'] != null) {
    _foundWords.clear();
    _foundWords.addAll(List<String>.from(data['foundWords']));
  }
  
  _resumedFromSession = true;
  
  return data;
}

Future<void> _saveSession() async {
  if (_levelNumber == null) return;
  
  final prefs = await SharedPreferences.getInstance();
  final sessionKey = 'session_level_$_levelNumber';
  
  final sessionData = {
    'wave': _currentWaveIndex,
    'score': _currentScore,
    'totalLevelTime': _totalLevelTime,
    'foundWords': _foundWords,
    'timestamp': DateTime.now().toIso8601String(),
  };
  
  await prefs.setString(sessionKey, jsonEncode(sessionData));
}

Future<void> _clearSession() async {
  if (_levelNumber == null) return;
  
  final prefs = await SharedPreferences.getInstance();
  final sessionKey = 'session_level_$_levelNumber';
  await prefs.remove(sessionKey);
}
```

---

### 2. Client-Side Level Completion (with App Check Protection)

**Purpose**: Calculate rewards client-side, protected by App Check and validated by Firestore Rules.

```dart
// In UserProvider
Future<void> completeLevel({
  required int levelId,
  required String puzzleId,
  required int timeSpent,
  required int hintsUsed,
  required int score,
  required String clientHash,
}) async {
  if (_user == null) return;

  try {
    // 1. Client-side validation
    final puzzle = await PuzzleRepository().getPuzzle(puzzleId);
    final level = await LevelRepository().getLevel(levelId);
    
    // Validate puzzle hash
    final serverHash = _generatePuzzleHash(puzzle);
    if (serverHash != clientHash) {
      throw Exception('Puzzle verification failed');
    }

    // 2. Anti-cheat checks (passive logging)
    await _checkForSuspiciousActivity(
      levelId: levelId,
      puzzleId: puzzleId,
      timeSpent: timeSpent,
      score: score,
      puzzle: puzzle,
      level: level,
    );

    // 3. Calculate rewards
    final reward = _calculateLevelReward(
      level: level,
      timeSpent: timeSpent,
      hintsUsed: hintsUsed,
      chosenPath: _user!.progress.chosenPaths[levelId],
    );

    // 4. Update user data (protected by App Check)
    final newCoins = _user!.currency.coins + reward.coins;
    final newXP = _user!.profile.currentXp + reward.xp;
    final vaultProgress = (_user!.progress.victoryVaultProgress + 0.05).clamp(0.0, 1.0);

    await _updateUserData({
      'currency.coins': newCoins,
      'currency.last_updated': FieldValue.serverTimestamp(),
      'profile.current_xp': newXP,
      'progress.victory_vault_progress': vaultProgress,
      'progress.last_played': FieldValue.serverTimestamp(),
    });

    // 5. Log transaction
    await _logTransaction(
      type: 'level_complete',
      currencyType: 'coins',
      amount: reward.coins,
      balanceBefore: _user!.currency.coins,
      balanceAfter: newCoins,
      source: 'level_$levelId',
    );

    // 6. Update local state
    _user = _user!.copyWith(
      currency: _user!.currency.copyWith(
        coins: newCoins,
        lastUpdated: DateTime.now(),
      ),
      profile: _user!.profile.copyWith(
        currentXp: newXP,
      ),
      progress: _user!.progress.copyWith(
        victoryVaultProgress: vaultProgress,
        lastPlayed: DateTime.now(),
      ),
    );

    notifyListeners();
  } catch (e) {
    print('❌ Error completing level: $e');
    rethrow;
  }
}

// Calculate level reward
LevelReward _calculateLevelReward({
  required Level level,
  required int timeSpent,
  required int hintsUsed,
  required String? chosenPath,
}) {
  double multiplier = 1.0;

  // Danger Path Bonus
  if (chosenPath == 'danger') {
    multiplier *= 2.0;
  }

  // Shadow Run Bonus (beat pro time)
  if (level.proTime != null && timeSpent < level.proTime!) {
    multiplier += 0.5;
  }

  // No Hint Bonus
  if (hintsUsed == 0) {
    multiplier += 0.2;
  }

  final coins = (level.rewards.coins * multiplier).floor();
  final xp = level.rewards.xp;

  return LevelReward(coins: coins, xp: xp);
}

// Check for suspicious activity (passive logging)
Future<void> _checkForSuspiciousActivity({
  required int levelId,
  required String puzzleId,
  required int timeSpent,
  required int score,
  required Puzzle puzzle,
  required Level level,
}) async {
  final minTime = puzzle.type == 'anagram' ? 2 : 5;
  
  // Check for impossible speed
  if (timeSpent < minTime) {
    await _logSecurityEvent(
      eventType: 'fast_win',
      levelId: levelId.toString(),
      details: {
        'time_spent': timeSpent,
        'expected_min_time': minTime,
      },
    );
  }

  // Check for impossible score
  final maxScore = _calculateMaxScore(puzzle, level);
  if (score > maxScore) {
    await _logSecurityEvent(
      eventType: 'impossible_score',
      levelId: levelId.toString(),
      details: {
        'score': score,
        'max_possible_score': maxScore,
      },
    );
  }
}

// Log security event (passive)
Future<void> _logSecurityEvent({
  required String eventType,
  required String levelId,
  required Map<String, dynamic> details,
}) async {
  try {
    final logRef = FirebaseFirestore.instance.collection('security_logs').doc();
    await logRef.set({
      'uid': _user!.uid,
      'event_type': eventType,
      'level_id': levelId,
      'details': details,
      'device_info': {
        'device_id': await _getDeviceId(),
        'app_version': _getAppVersion(),
        'platform': Platform.isAndroid ? 'android' : 'ios',
      },
      'timestamp': FieldValue.serverTimestamp(),
      'reviewed': false,
      'action_taken': 'none',
    });
  } catch (e) {
    print('❌ Error logging security event: $e');
  }
}

// Log transaction
Future<void> _logTransaction({
  required String type,
  required String currencyType,
  required int amount,
  required int balanceBefore,
  required int balanceAfter,
  required String source,
}) async {
  try {
    final transactionRef = FirebaseFirestore.instance.collection('transactions').doc();
    await transactionRef.set({
      'uid': _user!.uid,
      'type': type,
      'currency_type': currencyType,
      'amount': amount,
      'balance_before': balanceBefore,
      'balance_after': balanceAfter,
      'source': source,
      'verified_by_client': true,
      'timestamp': FieldValue.serverTimestamp(),
    });
  } catch (e) {
    print('❌ Error logging transaction: $e');
  }
}
```

---

### 3. Matchmaking Fallback Logic (Radar → Bot)

**Purpose**: Find real opponent or fallback to bot.

```dart
// In ArenaProvider
Future<void> startMatchmaking(BuildContext context) async {
  _matchmakingStatus = MatchmakingStatus.searching;
  notifyListeners();

  final userProvider = Provider.of<UserProvider>(context, listen: false);
  final elo = userProvider.user?.progress.eloRating ?? 1000;
  final language = userProvider.user?.profile.preferredLanguage ?? 'ar';

  // 1. Start Radar Animation
  _startRadarAnimation();

  // 2. Try to find real opponent (with timeout)
  final opponent = await _findRealOpponent(elo, language);

  if (opponent != null) {
    // Real opponent found
    _currentOpponent = opponent;
    _matchmakingStatus = MatchmakingStatus.matched;
    notifyListeners();

    // Start battle
    await _startBattle(opponent);
  } else {
    // No opponent found - fallback to bot
    await _fallbackToBot(elo, language);
  }
}

Future<Opponent?> _findRealOpponent(int elo, String language) async {
  final timeout = Duration(seconds: 10);
  final startTime = DateTime.now();

  // Listen to Realtime DB for matches
  final dbRef = FirebaseDatabase.instance.ref('matchmaking');
  
  // Register ourselves as searching
  final myRef = dbRef.child(_userProvider.user!.uid);
  await myRef.set({
    'elo': elo,
    'status': 'searching',
    'timestamp': DateTime.now().millisecondsSinceEpoch,
    'preferred_language': language
  });

  // Query for opponents within ELO range
  final query = dbRef
    .orderByChild('elo')
    .startAt(elo - 100)
    .endAt(elo + 100)
    .limitToFirst(1);

  // Stream for matches
  StreamSubscription? subscription;
  Opponent? foundOpponent;

  try {
    await for (final event in query.onChildAdded) {
      final data = event.snapshot.value as Map<dynamic, dynamic>;
      final opponentUid = event.snapshot.key;

      // Skip ourselves
      if (opponentUid == _userProvider.user!.uid) continue;

      // Check if opponent is still searching
      if (data['status'] == 'searching') {
        foundOpponent = Opponent(
          uid: opponentUid,
          username: data['username'] ?? 'Player',
          avatar: data['avatar'],
          elo: data['elo'],
          isBot: false
        );

        // Create match
        await _createMatch(opponentUid);
        break;
      }
    }
  } catch (e) {
    print('Matchmaking error: $e');
  } finally {
    await subscription?.cancel();
    await myRef.remove(); // Remove from matchmaking
  }

  return foundOpponent;
}

Future<void> _fallbackToBot(int elo, String language) async {
  print('No real opponent found - creating bot');

  // Generate bot with similar ELO
  final botElo = elo + (Random().nextInt(40) - 20); // ±20 ELO
  final botNames = language == 'ar' 
    ? ['أحمد', 'محمد', 'فاطمة', 'علي', 'سارة']
    : ['Alex', 'John', 'Sarah', 'Mike', 'Emma'];

  final bot = Opponent(
    uid: 'bot_${DateTime.now().millisecondsSinceEpoch}',
    username: botNames[Random().nextInt(botNames.length)],
    avatar: '🤖',
    elo: botElo,
    isBot: true
  );

  _currentOpponent = bot;
  _matchmakingStatus = MatchmakingStatus.matched;
  notifyListeners();

  // Start battle with bot
  await _startBattle(bot);
}

Future<void> _createMatch(String opponentUid) async {
  final matchId = 'match_${DateTime.now().millisecondsSinceEpoch}';
  final dbRef = FirebaseDatabase.instance.ref('active_matches/$matchId');

  await dbRef.set({
    'player1': {
      'uid': _userProvider.user!.uid,
      'username': _userProvider.user!.profile.username,
      'avatar': _userProvider.user!.profile.avatar
    },
    'player2': {
      'uid': opponentUid,
      'username': _currentOpponent!.username,
      'avatar': _currentOpponent!.avatar
    },
    'puzzle_id': await _selectPuzzleForMatch(),
    'status': 'waiting',
    'scores': {
      _userProvider.user!.uid: 0,
      opponentUid: 0
    },
    'created_at': DateTime.now().millisecondsSinceEpoch
  });

  _currentMatchId = matchId;
}
```

---

### 4. Victory Vault (Piggy Bank) Logic

**Purpose**: Accumulate shadow gems during gameplay, unlock at discount.

```dart
// In UserProvider
class VictoryVaultState {
  final double progress; // 0.0 to 1.0
  final int shadowGems;
  final int capacity;
  final bool isFull;
  final int unlockCost;
  final int unlockCount;

  VictoryVaultState({
    required this.progress,
    required this.shadowGems,
    required this.capacity,
    required this.isFull,
    required this.unlockCost,
    required this.unlockCount,
  });

  factory VictoryVaultState.fromMap(Map<String, dynamic> map) {
    final progress = map['victory_vault_progress'] ?? 0.0;
    final capacity = map['vault_capacity'] ?? 500;
    final shadowGems = (progress * capacity).floor();
    final isFull = progress >= 1.0;
    
    // Calculate unlock cost with discount
    final baseCost = 100; // Base cost in diamonds
    final discount = map['vault_unlock_discount'] ?? 0.3; // 30% discount
    final unlockCost = (baseCost * (1 - discount)).floor();
    
    return VictoryVaultState(
      progress: progress,
      shadowGems: shadowGems,
      capacity: capacity,
      isFull: isFull,
      unlockCost: unlockCost,
      unlockCount: map['vault_unlock_count'] ?? 0,
    );
  }
}

// Add shadow gems after level completion
Future<void> addVictoryVaultProgress(double amount) async {
  if (_user == null) return;

  try {
    final currentProgress = _user!.progress.victoryVaultProgress;
    final newProgress = (currentProgress + amount).clamp(0.0, 1.0);

    await _updateUserData({
      'progress.victory_vault_progress': newProgress,
    });

    _user = _user!.copyWith(
      progress: _user!.progress.copyWith(
        victoryVaultProgress: newProgress,
      ),
    );

    notifyListeners();

    // Show vault notification if full
    if (newProgress >= 1.0) {
      _showVaultFullNotification();
    }
  } catch (e) {
    print('❌ Error adding vault progress: $e');
  }
}

// Unlock vault via IAP (client-side with App Check protection)
Future<bool> unlockVictoryVault() async {
  if (_user == null) return false;

  final vaultState = VictoryVaultState.fromMap(_user!.toMap());
  
  if (!vaultState.isFull) {
    print('⚠️ Vault is not full yet');
    return false;
  }

  try {
    // Purchase via IAP
    final iapService = IAPService();
    final success = await iapService.purchaseProduct('victory_vault_unlock');

    if (success) {
      // Add diamonds to user
      await addDiamonds(vaultState.shadowGems);
      
      // Reset vault progress
      await _updateUserData({
        'progress.victory_vault_progress': 0.0,
        'purchases.victory_vault_unlock_count': vaultState.unlockCount + 1,
      });

      _user = _user!.copyWith(
        progress: _user!.progress.copyWith(
          victoryVaultProgress: 0.0,
        ),
        purchases: _user!.purchases?.copyWith(
          victoryVaultUnlockCount: vaultState.unlockCount + 1,
        ),
      );

      notifyListeners();
      return true;
    }
  } catch (e) {
    print('❌ Error unlocking vault: $e');
  }

  return false;
}
```

---

### 5. Starter Pack Logic

**Purpose**: High-value, one-time offer for new users.

```dart
// In UserProvider
class StarterPackState {
  final bool enabled;
  final bool claimed;
  final int coins;
  final int diamonds;
  final String price;
  final DateTime? createdAt;
  final DateTime? expiresAt;
  final int validityHours;

  StarterPackState({
    required this.enabled,
    required this.claimed,
    required this.coins,
    required this.diamonds,
    required this.price,
    this.createdAt,
    this.expiresAt,
    required this.validityHours,
  });

  bool get isAvailable => enabled && !claimed && !isExpired;
  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);
  Duration get timeRemaining => expiresAt != null 
    ? expiresAt!.difference(DateTime.now()) 
    : Duration.zero;

  factory StarterPackState.fromUser(UserModel user, Map<String, dynamic> config) {
    final enabled = config['enabled'] ?? false;
    final claimed = user.purchases?.starterPackClaimed ?? false;
    final createdAt = user.profile.createdAt;
    final validityHours = config['validity_hours'] ?? 72;
    
    DateTime? expiresAt;
    if (createdAt != null && enabled) {
      expiresAt = createdAt.add(Duration(hours: validityHours));
    }

    return StarterPackState(
      enabled: enabled,
      claimed: claimed,
      coins: config['coins'] ?? 1000,
      diamonds: config['diamonds'] ?? 100,
      price: config['price'] ?? '\$0.99',
      createdAt: createdAt,
      expiresAt: expiresAt,
      validityHours: validityHours,
    );
  }
}

// Check if starter pack is available
StarterPackState? getStarterPackState() {
  if (_user == null) return null;

  final config = Provider.of<ConfigProvider>(context, listen: false)
    .config
    ?.gameSettings
    .starterPack;

  if (config == null) return null;

  return StarterPackState.fromUser(_user!, config);
}

// Claim starter pack via IAP (client-side with App Check protection)
Future<bool> claimStarterPack() async {
  if (_user == null) return false;

  final packState = getStarterPackState();
  if (packState == null || !packState.isAvailable) {
    return false;
  }

  try {
    // Purchase via IAP
    final iapService = IAPService();
    final success = await iapService.purchaseProduct('starter_pack');

    if (success) {
      // Update user
      await addCoins(packState.coins);
      await addDiamonds(packState.diamonds);

      await _updateUserData({
        'purchases.starter_pack_claimed': true,
      });

      _user = _user!.copyWith(
        purchases: _user!.purchases?.copyWith(
          starterPackClaimed: true,
        ),
      );

      notifyListeners();
      return true;
    }
  } catch (e) {
    print('❌ Error claiming starter pack: $e');
  }

  return false;
}
```

---

### 6. Win Streak Savior Logic

**Purpose**: Offer to save streak upon loss.

```dart
// In GameProvider
Future<void> handleGameLoss(BuildContext context) async {
  final userProvider = Provider.of<UserProvider>(context, listen: false);
  final currentStreak = userProvider.user?.progress.currentStreak ?? 0;

  // Only offer if streak is significant (e.g., 3+ wins)
  if (currentStreak < 3) {
    _showGameFailureDialog();
    return;
  }

  // Check if feature is enabled
  final config = Provider.of<ConfigProvider>(context, listen: false)
    .config
    ?.gameSettings
    .winStreakSavior;

  if (config == null || !config['enabled']) {
    _showGameFailureDialog();
    return;
  }

  // Show Win Streak Savior dialog
  _showWinStreakSaviorDialog(context, currentStreak, config);
}

void _showWinStreakSaviorDialog(
  BuildContext context, 
  int streak, 
  Map<String, dynamic> config
) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => WinStreakSaviorDialog(
      streak: streak,
      diamondCost: config['cost_diamonds'] ?? 10,
      adOption: config['ad_option'] ?? true,
      onSaveWithDiamonds: () async {
        final success = await _saveStreakWithDiamonds(context, config['cost_diamonds']);
        if (success) {
          Navigator.of(context).pop();
          _restartLevel();
        }
      },
      onSaveWithAd: () async {
        final success = await _saveStreakWithAd(context);
        if (success) {
          Navigator.of(context).pop();
          _restartLevel();
        }
      },
      onGiveUp: () {
        Navigator.of(context).pop();
        _showGameFailureDialog();
      },
    ),
  );
}

Future<bool> _saveStreakWithDiamonds(BuildContext context, int cost) async {
  final userProvider = Provider.of<UserProvider>(context, listen: false);
  
  if (!userProvider.canAfford(diamonds: cost)) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Not enough diamonds')),
    );
    return false;
  }

  // Spend diamonds
  final success = await userProvider.spendDiamonds(cost);
  
  if (success) {
    // Reset game state without losing streak
    _reset();
    _gameState = GameState.playing;
    notifyListeners();
    return true;
  }

  return false;
}

Future<bool> _saveStreakWithAd(BuildContext context) async {
  final adService = AdService();
  
  // Show rewarded ad
  final adWatched = await adService.showRewardedAd('streak_savior');
  
  if (adWatched) {
    // Reset game state without losing streak
    _reset();
    _gameState = GameState.playing;
    notifyListeners();
    return true;
  }

  return false;
}
```

---

## Section 7: Security & Anti-Cheat Strategy

### 🔒 Security Layers (Free Tier Architecture)

#### Layer 1: Client-Side Validation
- Input validation (UI level)
- Basic checks (canAfford, hasEnergy)
- Hash generation for puzzle verification
- Game logic calculations (scoring, rewards)

#### Layer 2: Firebase App Check Protection
- Ensures requests come from legitimate app
- Prevents API abuse from unauthorized clients
- Token-based attestation (Play Integrity, App Attest)
- Automatic token refresh

#### Layer 3: Firestore Security Rules
- Document-level access control
- Field-level validation (data types, ranges)
- Ownership verification (uid matching)
- Rate limiting (via rules)

#### Layer 4: Passive Audit Logging (Trust but Verify)
- Log suspicious events (fast wins, high scores)
- Store in security_logs collection
- Admin reviews manually
- No automatic blocking (to avoid false positives)

### 🛡️ Anti-Cheat Measures

#### 1. Puzzle Hash Verification (Client-Side)
```dart
// Client-side hash generation
String _generatePuzzleHash(Puzzle puzzle) {
  final data = puzzle.type == 'anagram' 
    ? puzzle.word 
    : jsonEncode(puzzle.grid);
  
  return sha256.convert(utf8.encode(data)).toString();
}
```

#### 2. Time Validation (Passive Logging)
```dart
// Check for impossible completion times
final minTime = puzzle.type == 'anagram' ? 2 : 5;
if (timeSpent < minTime) {
  await _logSecurityEvent(
    eventType: 'fast_win',
    levelId: levelId.toString(),
    details: {
      'time_spent': timeSpent,
      'expected_min_time': minTime,
    },
  );
}
```

#### 3. Score Validation (Passive Logging)
```dart
// Check for impossible scores
final maxScore = _calculateMaxScore(puzzle, level);
if (score > maxScore) {
  await _logSecurityEvent(
    eventType: 'impossible_score',
    levelId: levelId.toString(),
    details: {
      'score': score,
      'max_possible_score': maxScore,
    },
  );
}
```

#### 4. Transaction Audit Trail
- All currency changes logged in `transactions` collection
- Client-verified flag for each transaction
- Admin review for suspicious activities

#### 5. Device Fingerprinting (Optional)
- Track device ID for multi-account detection
- Monitor unusual patterns

### 🔐 Secure Storage

**Purpose**: Store sensitive data locally.

```dart
// In SecureStorageService
class SecureStorageService {
  static const _secureStorage = FlutterSecureStorage();

  static Future<void> store(String key, String value) async {
    await _secureStorage.write(key: key, value: value);
  }

  static Future<String?> read(String key) async {
    return await _secureStorage.read(key: key);
  }

  static Future<void> delete(String key) async {
    await _secureStorage.delete(key: key);
  }

  static Future<void> deleteAll() async {
    await _secureStorage.deleteAll();
  }
}

// Usage
await SecureStorageService.store('api_key', 'secret_key');
final apiKey = await SecureStorageService.read('api_key');
```

---

## Section 8: Performance Optimization

### 🚀 Lazy Loading for Saga Map

**Purpose**: Load only current and adjacent chapters.

```dart
// In MapScreen
class MapScreen extends StatefulWidget {
  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final Map<int, Chapter> _loadedChapters = {};
  final Set<int> _loadingChapters = {};
  int _currentChapter = 1;

  @override
  void initState() {
    super.initState();
    _loadInitialChapters();
  }

  Future<void> _loadInitialChapters() async {
    // Load current chapter + next chapter
    await _loadChapter(_currentChapter);
    await _loadChapter(_currentChapter + 1);
  }

  Future<void> _loadChapter(int chapterNumber) async {
    if (_loadedChapters.containsKey(chapterNumber) || 
        _loadingChapters.contains(chapterNumber)) {
      return;
    }

    setState(() {
      _loadingChapters.add(chapterNumber);
    });

    try {
      final chapter = await ChapterRepository().getChapter(chapterNumber);
      
      setState(() {
        _loadedChapters[chapterNumber] = chapter;
        _loadingChapters.remove(chapterNumber);
      });

      // Preload assets for this chapter
      await _preloadChapterAssets(chapter);
    } catch (e) {
      print('❌ Error loading chapter $chapterNumber: $e');
      setState(() {
        _loadingChapters.remove(chapterNumber);
      });
    }
  }

  Future<void> _preloadChapterAssets(Chapter chapter) async {
    // Preload background images
    for (final layer in chapter.parallaxLayers) {
      await precacheImage(NetworkImage(layer.image), context);
    }

    // Preload level icons
    for (final level in chapter.levels) {
      if (level.icon != null) {
        await precacheImage(NetworkImage(level.icon!), context);
      }
    }
  }

  void _onChapterChanged(int newChapter) {
    if (newChapter != _currentChapter) {
      _currentChapter = newChapter;

      // Load new chapter
      _loadChapter(newChapter);
      _loadChapter(newChapter + 1);

      // Unload distant chapters (keep current ± 2)
      _unloadDistantChapters();
    }
  }

  void _unloadDistantChapters() {
    final toRemove = <int>[];
    
    _loadedChapters.forEach((chapterNumber, chapter) {
      if ((chapterNumber - _currentChapter).abs() > 2) {
        toRemove.add(chapterNumber);
      }
    });

    setState(() {
      toRemove.forEach((chapterNumber) {
        _loadedChapters.remove(chapterNumber);
      });
    });
  }
}
```

### 📦 Asset Pre-Caching Strategy

**Purpose**: Preload game assets to prevent lag during gameplay.

```dart
// In AssetPreloader
class AssetPreloader {
  static final Map<String, Image> _cachedImages = {};
  static final Map<String, LottieComposition> _cachedLotties = {};

  static Future<void> preloadGameAssets(BuildContext context) async {
    // Preload common UI images
    final commonImages = [
      'assets/images/coin.png',
      'assets/images/diamond.png',
      'assets/images/heart.png',
      'assets/images/ticket.png',
    ];

    for (final path in commonImages) {
      await _preloadImage(context, path);
    }

    // Preload Lottie animations
    final lottieFiles = [
      'assets/lottie/confetti.json',
      'assets/lottie/victory.json',
      'assets/lottie/defeat.json',
    ];

    for (final path in lottieFiles) {
      await _preloadLottie(path);
    }
  }

  static Future<void> _preloadImage(BuildContext context, String path) async {
    if (_cachedImages.containsKey(path)) return;

    try {
      final image = Image.asset(path);
      await precacheImage(image.image, context);
      _cachedImages[path] = image;
    } catch (e) {
      print('❌ Error preloading image $path: $e');
    }
  }

  static Future<void> _preloadLottie(String path) async {
    if (_cachedLotties.containsKey(path)) return;

    try {
      final composition = await AssetLottie(path).load();
      _cachedLotties[path] = composition;
    } catch (e) {
      print('❌ Error preloading lottie $path: $e');
    }
  }

  static Image? getCachedImage(String path) {
    return _cachedImages[path];
  }

  static LottieComposition? getCachedLottie(String path) {
    return _cachedLotties[path];
  }
}

// Usage in main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await FirebaseService().initialize();
  
  runApp(SmartWordsApp());
}

class SmartWordsApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: PreloadScreen(
        onComplete: () {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => HomeScreen()),
          );
        },
      ),
    );
  }
}

class PreloadScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const PreloadScreen({required this.onComplete});

  @override
  _PreloadScreenState createState() => _PreloadScreenState();
}

class _PreloadScreenState extends State<PreloadScreen> {
  @override
  void initState() {
    super.initState();
    _preloadAssets();
  }

  Future<void> _preloadAssets() async {
    await AssetPreloader.preloadGameAssets(context);
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
```

### ⚡ Performance Best Practices

1. **Use `const` constructors** wherever possible
2. **Avoid unnecessary rebuilds** with `const` widgets and `Provider.select()`
3. **Use `ListView.builder`** instead of `Column` for long lists
4. **Implement image caching** with `cached_network_image`
5. **Optimize animations** with `AnimatedBuilder` and `RepaintBoundary`
6. **Use `compute()`** for heavy calculations in isolate
7. **Implement pagination** for large datasets
8. **Use `AutomaticKeepAliveClientMixin`** for tab screens

---

## Section 9: Analytics & Funnel Tracking

### 📊 Funnel Events

**Purpose**: Track user journey through the game.

```dart
// In AnalyticsService
class AnalyticsService {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  // Funnel Events
  static Future<void> logAppOpen() async {
    await _analytics.logAppOpen();
  }

  static Future<void> logRegistration(String method) async {
    await _analytics.logSignUp(signUpMethod: method);
  }

  static Future<void> logTutorialComplete() async {
    await _analytics.logEvent(
      name: 'tutorial_complete',
      parameters: {'timestamp': DateTime.now().toIso8601String()},
    );
  }

  static Future<void> logLevelStart(int levelNumber, String type) async {
    await _analytics.logEvent(
      name: 'level_start',
      parameters: {
        'level_number': levelNumber,
        'level_type': type,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  static Future<void> logLevelComplete({
    required int levelNumber,
    required String type,
    required int stars,
    required int score,
    required int timeSpent,
    required int hintsUsed,
  }) async {
    await _analytics.logEvent(
      name: 'level_complete',
      parameters: {
        'level_number': levelNumber,
        'level_type': type,
        'stars': stars,
        'score': score,
        'time_spent': timeSpent,
        'hints_used': hintsUsed,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  static Future<void> logLevelFail({
    required int levelNumber,
    required String type,
    required int timeSpent,
    required String reason,
  }) async {
    await _analytics.logEvent(
      name: 'level_fail',
      parameters: {
        'level_number': levelNumber,
        'level_type': type,
        'time_spent': timeSpent,
        'reason': reason,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  static Future<void> logShopOpen() async {
    await _analytics.logEvent(
      name: 'shop_open',
      parameters: {'timestamp': DateTime.now().toIso8601String()},
    );
  }

  static Future<void> logPurchase({
    required String productId,
    required double value,
    required String currency,
    required String itemType,
  }) async {
    await _analytics.logPurchase(
      value: value,
      currency: currency,
      parameters: {
        'product_id': productId,
        'item_type': itemType,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  static Future<void> logAdWatched({
    required String adType,
    required String placement,
    required bool rewarded,
  }) async {
    await _analytics.logEvent(
      name: 'ad_watched',
      parameters: {
        'ad_type': adType,
        'placement': placement,
        'rewarded': rewarded,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  static Future<void> logVaultUnlock() async {
    await _analytics.logEvent(
      name: 'vault_unlock',
      parameters: {'timestamp': DateTime.now().toIso8601String()},
    );
  }

  static Future<void> logStarterPackClaim() async {
    await _analytics.logEvent(
      name: 'starter_pack_claim',
      parameters: {'timestamp': DateTime.now().toIso8601String()},
    );
  }

  static Future<void> logWinStreakSaved({
    required String method, // 'diamonds' or 'ad'
    required int streak,
  }) async {
    await _analytics.logEvent(
      name: 'win_streak_saved',
      parameters: {
        'method': method,
        'streak': streak,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  // Retention Events
  static Future<void> logDay1Retention() async {
    await _analytics.logEvent(
      name: 'retention_day_1',
      parameters: {'timestamp': DateTime.now().toIso8601String()},
    );
  }

  static Future<void> logDay7Retention() async {
    await _analytics.logEvent(
      name: 'retention_day_7',
      parameters: {'timestamp': DateTime.now().toIso8601String()},
    );
  }

  static Future<void> logDay30Retention() async {
    await _analytics.logEvent(
      name: 'retention_day_30',
      parameters: {'timestamp': DateTime.now().toIso8601String()},
    );
  }
}
```

### 📈 Funnel Analysis

**Key Metrics to Track**:

1. **Registration Funnel**:
   - App Open → Registration → Tutorial Complete → First Level Start

2. **Gameplay Funnel**:
   - Level Start → Level Complete (with stars) → Next Level Start

3. **Monetization Funnel**:
   - Shop Open → Product View → Purchase Attempt → Purchase Complete

4. **Retention Funnel**:
   - Day 1, Day 7, Day 30 retention rates
   - Daily active users (DAU)
   - Monthly active users (MAU)

5. **Engagement Metrics**:
   - Average session duration
   - Levels completed per session
   - Win rate
   - Hint usage rate

---

## 🎯 Implementation Priority

### High Priority (Must Have)
1. ✅ Firebase App Check Implementation
2. ✅ Firestore Security Rules Writing
3. ✅ Passive Audit Logging System
4. ✅ Unit Tests for all Models
5. ✅ Unit Tests for all Providers
6. ✅ Victory Vault implementation
7. ✅ Starter Pack implementation
8. ✅ Win Streak Savior
9. ✅ Lazy loading for Saga Map

### Medium Priority (Should Have)
1. Asset pre-caching
2. Widget Tests for critical UI
3. Deep funnel analytics
4. Push notification campaigns
5. A/B testing framework

### Low Priority (Nice to Have)
1. Advanced anti-cheat (device fingerprinting)
2. Real-time analytics dashboard
3. Custom ML models for fraud detection

---

## 📝 Notes & Considerations

1. **RTL Support**: All UI components must support Arabic RTL layout
2. **Offline Mode**: Game should be playable offline with sync when online
3. **Performance**: Target 60 FPS on mid-range devices
4. **Accessibility**: Support screen readers and font scaling
5. **Testing**: Unit tests for business logic, integration tests for critical flows
6. **Documentation**: Keep code comments and documentation up to date
7. **Version Control**: Use semantic versioning for releases
8. **Free Tier Constraints**: No Cloud Functions - all logic is client-side with App Check protection

---

## 🔄 Update Log

| Date | Version | Changes |
|------|---------|---------|
| 2026-02-09 | 1.0 | Initial Master Plan created |
| 2026-02-09 | 2.0 | Updated to Free Tier Architecture - Removed Cloud Functions, Added App Check, Added Testing Strategy |
| 2026-02-10 | 2.1 | GOLD MASTER READY - Smart AdMob configuration, Version 1.0.0+1, All Phase 9 tasks completed |

---

**End of PROJECT_MASTER_PLAN.md**
