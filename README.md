# Coire

Coire is a community-first emergency resilience app built to help neighbours coordinate quickly, share verified capabilities, and stay connected during disruptions.

The app combines locality mapping, disaster readiness planning, Bluetooth community messaging, and an on-device assistant to support real-world response and preparedness workflows.

## What Coire Provides

- Guided onboarding with location, profile, and first-responder skill capture
- `My Locality` live map with emergency services and community resource pins
- `Disaster Ready` preparedness framework with actionable checklists
- `Community` Bluetooth P2P messaging for communication without internet
- `AskEd` local assistant for instant recommendations using community/resource context
- Personal profile area (`You`) showing contact details and contribution skills

## Core Feature Breakdown

### 1) Onboarding Flow

The onboarding sequence captures:
- Postcode and country for locality context
- Name, email, and phone number
- First responder and practical support skills (for example: first aid, electrician, logistics)

This structured data drives matching, preparedness planning, and assistant recommendations throughout the app.

### 2) My Locality

`My Locality` is the operational map view:
- Top map panel with categorized service/resource markers
- Emergency and community location cards with details
- Fast locality context display using postcode + country
- Pin and list synchronization for rapid resource lookup

### 3) Disaster Ready

`Disaster Ready` provides a complete community preparedness layer:
- Curated readiness domains (water, power, food, comms, health, mobility, etc.)
- Expandable tactical guidance and action points
- Community capability view showing who can provide which resources
- Practical planning prompts to support whole-neighbourhood coordination

### 4) Community (Bluetooth P2P)

The `Community` tab enables offline neighbour communication:
- Bluetooth visibility toggle to broadcast device availability
- Nearby peer discovery and profile listing
- Tap-to-message chat flow
- Rapid local signalling during network outages

### 5) AskEd (On-device Assistant)

`AskEd` is a lightweight local assistant integrated in the app:
- Conversational interface with quick prompts
- Uses local disaster-readiness and community-resource context
- Provides structured recommendations for preparedness and response
- Works as an always-available local guidance layer

## Tech Stack

- Flutter (Material 3)
- `flutter_map` + OpenStreetMap tiles
- `latlong2`
- `flutter_blue_plus`
- `flutter_ble_peripheral`
- `permission_handler`

## Requirements

Before running Coire, make sure you have:

- Flutter SDK installed and configured
- Xcode (for iOS builds)
- Android Studio / Android SDK (for Android builds)
- A physical device for Bluetooth feature validation (recommended)

Check your setup:

```bash
flutter doctor
```

## How to Run the App

1. Clone and open the project directory:

```bash
git clone <your-repo-url>
cd Coire
```

2. Install dependencies:

```bash
flutter pub get
```

3. Launch on a connected device:

```bash
flutter run
```

4. Choose platform target if needed:

```bash
flutter run -d ios
flutter run -d android
```

## Build Commands

### Android APK

```bash
flutter build apk --release
```

### Android App Bundle

```bash
flutter build appbundle --release
```

### iOS Release Build

```bash
flutter build ios --release
```

## Permissions Used

Coire requests permissions required for communication and locality capabilities:

- Bluetooth scan/connect/advertise
- Platform-level Bluetooth usage permissions (iOS/Android)

These are used to enable local peer messaging and neighbour discovery workflows.

## Project Structure (High Level)

- `lib/main.dart` - app entry point and theme setup
- `lib/models/` - core domain models
- `lib/data/` - readiness/resource data providers
- `lib/screens/` - product screens and navigation tabs
- `lib/services/` - Bluetooth and coordination services

## Quality Checks

Run static checks and tests:

```bash
flutter analyze
flutter test
```

## Product Vision

Coire is designed to be the trusted neighbourhood operating layer for preparedness and emergency response:

- faster local coordination
- clearer visibility of who can help
- resilient communication when infrastructure is under pressure
- better community outcomes through practical, actionable tooling
