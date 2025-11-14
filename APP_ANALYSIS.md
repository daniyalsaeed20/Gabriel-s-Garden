# Gratitude Garden App - Comprehensive Analysis

## App Overview
**Gratitude Garden** is a Flutter-based mobile application designed for children to practice daily gratitude journaling through an engaging, gamified experience. The app uses flowers as visual rewards for gratitude entries, creating a beautiful virtual garden that grows as users maintain daily streaks.

## Core Purpose
The app encourages children to:
- Practice daily gratitude by answering fun, age-appropriate questions
- Build healthy habits through streak tracking
- Unlock beautiful flowers as rewards for consistency
- Share gardens with friends and family for collaborative gratitude practice

## Technology Stack
- **Framework**: Flutter (Dart SDK ^3.9.2)
- **Backend**: Firebase (Firestore, Authentication)
- **State Management**: GetX (Get package)
- **Key Dependencies**:
  - Firebase Core, Auth, Firestore
  - Google Sign-In
  - Audio players (background music & sound effects)
  - Deep linking (app_links)
  - Screen utilities (flutter_screenutil)
  - Google Fonts

## Architecture Overview

### Directory Structure
```
lib/
├── controllers/     # Business logic & state management (GetX)
├── models/         # Data models (User, Garden, Gratitude, Flower, Streak)
├── services/       # Firebase services (Auth, Database)
├── utils/          # Helpers, theme, validators, images
└── views/
    ├── screens/    # Main UI screens
    └── widgets/    # Reusable UI components
```

### Key Design Patterns
- **MVC/MVP**: Controllers handle business logic, Models represent data, Views are UI screens
- **State Management**: GetX for reactive state management
- **Repository Pattern**: Services layer abstracts Firebase operations

## Core Features

### 1. Authentication System
**Location**: `lib/controllers/auth_controller.dart`, `lib/services/auth_services.dart`

**Features**:
- Email/password authentication
- Google Sign-In integration
- Email verification (required for child safety)
- Onboarding flow for first-time users
- Child-friendly error messages

**Flow**:
1. Splash screen → Onboarding (first time) → Login/Sign Up
2. Email verification required before accessing app
3. Auto-creates user garden on first sign-up

### 2. Daily Gratitude Journaling
**Location**: `lib/controllers/gratitude_controller.dart`, `lib/views/screens/nav_screens/daily_gratitude_screen.dart`

**Features**:
- 20 pre-defined gratitude questions (rotated daily)
- Same question for all users each day (date-seeded randomization)
- Text entry for gratitude responses
- Flower selection before submission
- Automatic position generation for flowers in garden

**Question Examples**:
- "🌸 What made you smile today?"
- "💝 Who are you thankful for today?"
- "⭐ What did you do that made you proud?"
- "🌺 What beautiful thing did you see in nature?"
- "🎨 What special talent are you happy you have?"
- "💪 What challenge did you overcome today?"
- "😊 What happy memory makes you smile?"
- "🎉 What are you excited about?"
- "🤗 Who was kind to you today?"
- "🏠 What makes your home special?"
- "🌞 What made today a good day?"
- "🎁 What gift are you grateful for?"
- "🍎 What yummy food are you thankful for?"
- "👨‍👩‍👧‍👦 What do you love about your family?"
- "🐾 What animal friend are you grateful for?"
- "📚 What did you learn today that was fun?"
- "🎵 What music or sound made you happy?"
- "🌈 What color made you smile today?"
- "🎨 What creative thing did you do today?"
- "💤 What made you feel cozy and safe?"

### 3. Virtual Garden Visualization
**Location**: `lib/views/screens/nav_screens/garden_screen.dart`, `lib/controllers/garden_controller.dart`

**Features**:
- Visual garden with sky and grass background
- Flowers positioned at coordinates (X, Y) from gratitude entries
- Tap flowers to view gratitude entries
- Flowers appear in bottom 1/3 of screen (grass area)
- Collision detection to prevent overlapping flowers
- Animated garden loading

### 4. Flower Collection System
**Location**: `lib/controllers/flower_controller.dart`, `lib/models/flower_model.dart`

**Features**:
- 10 different flower types:
  1. **Hibiscus** - Big, beautiful petals that bloom for one day
  2. **Coreopsis** - Bright yellow, loves sunshine
  3. **Spiderwort** - Blue flowers that open in morning
  4. **Apple Blossom White** - Sweet smelling spring flowers
  5. **Tiger Lily** - Bright orange with spots
  6. **Dahlia (Magenta-Purple)** - Colorful petals like fireworks
  7. **Gerbera Daisy** - Happy flowers in bright colors
  8. **Dahlia** - Big, soft petals
  9. **Zinnia** - Blooms all summer
  10. **Cherry Blossom** - Soft pink spring petals

- Each flower has:
  - Name
  - Description (child-friendly)
  - Unlocked image
  - Locked image (grayed out)

- Unlock system:
  - **First entry**: Random flower unlock
  - **Streak-based**: Unlocks at days 2, 3, 5, 6, 10, 14, 20, 30
  - **Special flowers**: Fixed unlocks at days 5 (Tiger Lily), 14 (Cherry Blossom), 30 (Dahlia Magenta-Purple)
  - **Random flowers**: Other milestone days

**Flower Collection Screen**: `lib/views/screens/my_flowers_screen.dart`
- Grid view of all flowers (locked/unlocked)
- Progress indicator
- Tooltips showing unlock requirements
- Next milestone preview

### 5. Streak Tracking
**Location**: `lib/controllers/gratitude_controller.dart`, `lib/views/screens/streak_screen.dart`, `lib/models/streak_model.dart`

**Features**:
- Daily streak counter (consecutive days)
- Weekly streak visualization (7-day calendar)
- Streak stored in Firestore per user
- Prevents duplicate entries on same day
- Automatic flower unlock checks on streak milestones
- Celebration screen when streak increases

**Implementation**:
- Stores streak entries with date strings for efficient querying
- Calculates continuous streak by checking backwards from today
- Weekly view shows Mon-Sun with filled/unfilled indicators
- Fetches last 30 days of streak data for calculation

### 6. Shared Gardens (Social Feature)
**Location**: `lib/controllers/shared_garden_controller.dart`, `lib/views/screens/nav_screens/shared_garden_screen.dart`, `lib/models/garden_model.dart`

**Features**:
- Users can share their garden with friends/family
- Invite system via deep links
- Turn-based gratitude entries (round-robin)
- View friends' gardens
- "Your Turn" notifications

**Garden Model**:
- `ownerId`: Creator of garden
- `participantsList`: Array of user IDs
- `gratitudeTurn`: Current user's turn to add entry
- `totalEntries`: Count of all entries
- `lastEntryBy`, `lastEntryAt`: Tracking for turn management

**Invite System**:
- Generates 12-character invite code (SHA-256 hash of gardenId)
- Deep link: `https://gratitude-garden-cc6ef.web.app/invite?code={code}`
- Web fallback page redirects to app
- Prevents duplicate joins
- Tracks processed invite codes in SharedPreferences

### 7. Navigation System
**Location**: `lib/controllers/nav_controller.dart`, `lib/views/screens/home_screen.dart`

**Features**:
- Bottom navigation with 3 tabs:
  1. Daily Gratitude (tab 1)
  2. My Garden (tab 2)
  3. Shared Gardens (tab 3)
- Profile access via avatar
- Modal overlays for forms and views

### 8. User Profile & Avatars
**Location**: `lib/views/screens/nav_screens/profile_screen.dart`, `lib/controllers/avatar_controller.dart`

**Features**:
- 15 avatar options (stored in assets/images/avatars/)
- Avatar selection screen
- Profile display with user's garden name
- Logout functionality

### 9. Audio System
**Location**: `lib/controllers/settings_controller.dart`

**Features**:
- Background music (looping garden music)
- Sound effects (button presses)
- Music pauses when app goes to background
- Settings to toggle music/sound effects
- Separate audio players for music vs. effects
- Uses `audioplayers` package with different player modes

### 10. Settings & Preferences
**Location**: `lib/controllers/settings_controller.dart`

**Features**:
- Music on/off toggle
- Sound effects on/off toggle
- Preferences stored in SharedPreferences
- Persistent across app sessions

## Data Models

### UserModel (`lib/models/user_model.dart`)
```dart
- uid: String
- email: String
- displayName: String
- profilePic: String?
- avatarIndex: int (0-14)
- phoneNumber: String?
- myGardenId: String (reference to primary garden)
- unlockedFlowers: List<String> (array of flower indices)
```

### GratitudeEntryModel (`lib/models/gratitude_entry_model.dart`)
```dart
- id: String
- question: String (the gratitude question)
- entry: String (user's text response)
- userId: String
- createdAt: Timestamp
- attachedFlower: String (flower name)
- positionX: double (X coordinate in garden)
- positionY: double (Y coordinate in garden)
```

### GardenModel (`lib/models/garden_model.dart`)
```dart
- id: String
- ownerId: String
- createdAt: Timestamp
- participantsList: List<String> (user IDs)
- gratitudeTurn: String (current turn user ID)
- gratitudeTurnName: String (current turn user name)
- lastGratitudeTurnChangedAt: Timestamp
- lastEntryBy: String
- lastEntryAt: Timestamp
- totalEntries: int
```

### StreakModel (`lib/models/streak_model.dart`)
```dart
- id: String
- userId: String
- createdAt: Timestamp
- stringDate: String (formatted date for querying)
- weekDay: String (day of week)
```

### FlowerModel (`lib/models/flower_model.dart`)
```dart
- name: String
- description: String
- imageUrl: String (unlocked flower image)
- lockedImageUrl: String? (locked state image)
```

### GardenInviteModel (`lib/models/garden_invite_model.dart`)
```dart
- id: String
- gardenId: String
- ownerId: String
- createdAt: Timestamp
- used: bool
```

## Firebase Structure

### Collections:
```
users/
  {userId}/
    - email, displayName, avatarIndex, myGardenId, unlockedFlowers
    streak/
      {dateString}/ - Streak entries (one per day)

garden/
  {gardenId}/
    - ownerId, participantsList, gratitudeTurn, totalEntries, inviteCode
    gratitude_entries/
      {entryId}/ - Gratitude entries with positions

gardenInvites/
  {inviteCode}/ - Invite tracking (optional)
```

## Key User Flows

### 1. First-Time User Flow
1. Splash screen → Onboarding screen (3 pages)
2. Sign up / Login
3. Email verification screen
4. Auto-create garden on first sign-up
5. First gratitude entry → Random flower unlock
6. Streak screen celebration

### 2. Daily Gratitude Flow
1. Open app → Daily Gratitude tab
2. See today's question (same for all users)
3. Write gratitude entry
4. Select flower from collection
5. Submit → Flower appears in garden at random position
6. If new streak day → Streak celebration → Flower unlock check

### 3. Garden Sharing Flow
1. User shares garden link (via share button)
2. Friend clicks link → Deep link opens app
3. App processes invite code from URL
4. Friend joins garden (added to participantsList)
5. Turn-based system activates
6. "Your Turn" card appears in Shared Gardens tab

### 4. Flower Unlock Flow
1. User reaches streak milestone (e.g., day 5)
2. `FlowerController.checkAndUnlockFlower()` called
3. Determines unlock type (random vs. special)
4. Updates user's `unlockedFlowers` array in Firestore
5. Shows `FlowerUnlockedPage` with animation
6. Flower available in collection screen

## Important Implementation Details

### Daily Question System
- Uses date as seed for consistent daily questions
- Same question for all users on same day
- After answering, gets new random question (different from daily)
- 20 questions total, shuffled based on date hash

### Turn-Based System
- Round-robin: Participants take turns in order
- After entry, turn moves to next participant
- Wraps around to first participant after last
- Tracks last entry by and timestamp

### Position Generation
- Flowers positioned in bottom 1/3 of screen (grass area)
- Collision detection: Minimum 80px distance between flowers
- Up to 50 attempts to find non-overlapping position
- Falls back to random position if no valid spot found
- Uses screen dimensions for positioning

### Deep Linking
- Handles both initial app launch from link and runtime link reception
- Prevents duplicate processing of same invite code
- Uses SharedPreferences to track processed links
- Web fallback page at `/invite.html` redirects to app

### Streak Calculation
- Fetches last 30 days of streak entries
- Calculates continuous streak backwards from today
- Weekly view shows current week (Mon-Sun)
- Uses date strings for efficient querying

### Flower Unlock Logic
- First entry: Random flower (index 0-8)
- Streak milestones: 2, 3, 5, 6, 10, 14, 20, 30 days
- Special flowers at days 5, 14, 30 (fixed indices)
- Random flowers at other milestones
- Prevents duplicate unlocks

## UI/UX Design

### Design Philosophy
- Child-friendly: Large buttons, emojis, simple language
- Colorful: Green garden theme with accent colors
- Animated: Smooth transitions, fade effects, scale animations
- Accessible: Clear visual feedback, error messages in kid-friendly language

### Theme Colors
- Primary Green: Garden/grass theme
- Accent colors: Purple, Pink, Blue, Orange, Yellow
- White surfaces with transparency overlays
- Gradient backgrounds for special sections

### Key Screens
1. **Splash Screen**: Initial loading with app icon
2. **Onboarding**: 3-page introduction with images
3. **Home Screen**: Main hub with bottom navigation
4. **Daily Gratitude**: Question + entry form overlay
5. **Garden Screen**: Visual garden with positioned flowers
6. **Shared Gardens**: Friends' gardens and turn management
7. **Profile**: User info, avatar selection, logout
8. **My Flowers**: Collection view with progress
9. **Streak Screen**: Celebration and weekly view
10. **Flower Unlocked**: Animation page for new unlocks

## Security & Safety Features
- Email verification required (parent involvement)
- Child-friendly error messages
- Firebase security rules (implied, not in codebase)
- Invite code system prevents unauthorized access
- User data isolated per user ID

## Assets Structure

### Images
- `assets/app_icon.png` - App icon
- `assets/images/avatars/` - 15 avatar images
- `assets/images/unlocked_flowers/` - 10 unlocked flower images
- `assets/images/locked_flowers/` - 14+ locked flower images
- `assets/images/onboarding/` - 3 onboarding images
- `assets/images/garden.png` - Garden background
- `assets/images/sky.png`, `sky_white.png` - Sky backgrounds
- `assets/images/flower_background.jpeg` - Flower background

### Audio
- `assets/sounds/background_music.wav` - Background music
- `assets/sounds/garden_music.mp3` - Main garden music (looping)
- `assets/sounds/button_press.mp3` - Button sound effect

### Animations
- `assets/animations/flower_petals_falling.gif` - Petal animation

## Controllers Overview

### AuthController
- Handles authentication flow
- Manages user model
- Email verification
- Onboarding completion

### GratitudeController
- Manages daily questions
- Handles gratitude entry submission
- Manages entry text controller

### GardenController
- Loads gratitude entries
- Generates flower positions
- Manages garden view mode
- Handles entry selection

### FlowerController
- Manages flower collection
- Handles unlock logic
- Tracks unlock plan
- Special flower mapping

### HomeController
- Manages UI state (modals, overlays)
- Toggles various views
- Handles navigation state

### NavController
- Manages bottom navigation
- Tracks current tab index

### SettingsController
- Audio management
- Music playback
- Sound effects
- Preferences storage

### SharedGardenController
- Invite code generation
- Garden sharing
- Join garden logic
- Deep link processing

### AvatarController
- Avatar selection
- Avatar management

## Services Overview

### AuthServices (`lib/services/auth_services.dart`)
- Firebase authentication methods
- Sign up, sign in, sign out
- Email verification
- Password reset

### DbServices (`lib/services/db_services.dart`)
- Firestore operations
- User data CRUD
- Garden management
- Gratitude entries
- Streak management
- Invite handling

## Utilities

### AppTheme (`lib/utils/app_theme.dart`)
- Color definitions
- Theme configuration
- Material theme setup

### AppImages (`lib/utils/app_images.dart`)
- Image path constants
- Asset references

### AppValidators (`lib/utils/app_validators.dart`)
- Form validation
- Input validation

### Helpers (`lib/utils/helpers.dart`)
- Utility functions
- Date formatting
- Common helpers

### AppExtensions (`lib/utils/app_extentions.dart`)
- Dart extensions
- Date extensions
- String extensions

## Potential Areas for Enhancement
1. Push notifications for "Your Turn" reminders
2. Social features: Comments, reactions on entries
3. More flower varieties (expand beyond 10)
4. Seasonal themes (spring, summer, fall, winter)
5. Export/print garden as image
6. Parent dashboard for monitoring child's progress
7. Achievement badges beyond flowers
8. Multi-language support
9. Offline mode support
10. Data export functionality
11. Custom gratitude questions
12. Photo attachments to entries
13. Garden themes/customization
14. Friend search and add
15. Statistics and insights dashboard

## File Locations Reference

### Controllers
- `lib/controllers/auth_controller.dart`
- `lib/controllers/avatar_controller.dart`
- `lib/controllers/flower_controller.dart`
- `lib/controllers/garden_controller.dart`
- `lib/controllers/gratitude_controller.dart`
- `lib/controllers/home_controller.dart`
- `lib/controllers/nav_controller.dart`
- `lib/controllers/settings_controller.dart`
- `lib/controllers/shared_garden_controller.dart`

### Models
- `lib/models/flower_model.dart`
- `lib/models/garden_invite_model.dart`
- `lib/models/garden_model.dart`
- `lib/models/gratitude_entry_model.dart`
- `lib/models/streak_model.dart`
- `lib/models/user_model.dart`

### Services
- `lib/services/auth_services.dart`
- `lib/services/db_services.dart`

### Screens
- `lib/views/screens/splash_screen.dart`
- `lib/views/screens/onboarding_screen.dart`
- `lib/views/screens/home_screen.dart`
- `lib/views/screens/auth_screens/login_screen.dart`
- `lib/views/screens/auth_screens/sign_up_screen.dart`
- `lib/views/screens/auth_screens/email_verification_screen.dart`
- `lib/views/screens/nav_screens/daily_gratitude_screen.dart`
- `lib/views/screens/nav_screens/garden_screen.dart`
- `lib/views/screens/nav_screens/shared_garden_screen.dart`
- `lib/views/screens/nav_screens/profile_screen.dart`
- `lib/views/screens/my_flowers_screen.dart`
- `lib/views/screens/streak_screen.dart`
- `lib/views/screens/flower_unlocked_page.dart`
- `lib/views/screens/gratitude_detail_screen.dart`
- `lib/views/screens/select_avatar_screen.dart`

## Dependencies (from pubspec.yaml)
- `flutter`: SDK
- `cupertino_icons: ^1.0.8`
- `firebase_core: ^4.1.0`
- `firebase_auth: ^6.0.2`
- `cloud_firestore: ^6.0.1`
- `firebase_ui_firestore: ^2.0.0`
- `get: ^4.7.2` (State management)
- `flutter_screenutil: ^5.9.3` (Responsive design)
- `google_fonts: ^6.3.1`
- `google_sign_in: ^7.2.0`
- `intl: ^0.20.2` (Internationalization)
- `share_plus: ^12.0.1` (Sharing)
- `app_links: ^6.4.1` (Deep linking)
- `flutter_launcher_icons: ^0.14.4`
- `introduction_screen: ^4.0.0` (Onboarding)
- `shared_preferences: ^2.5.3` (Local storage)
- `paginate_firestore_plus: ^1.0.3+4` (Pagination)
- `shimmer: ^3.0.0` (Loading animations)
- `audioplayers: ^6.0.0` (Audio playback)

## Platform Support
- Android (configured)
- iOS (configured)
- Web (configured with Firebase hosting)
- macOS (configured)
- Linux (configured)
- Windows (configured)

## Build Configuration
- Design size: 390x844 (iPhone 12/13 standard)
- Min text adapt: true
- Split screen mode: true
- Material design: enabled

---

**Last Updated**: Analysis completed based on codebase review
**App Version**: 1.0.0+1
**Flutter SDK**: ^3.9.2

