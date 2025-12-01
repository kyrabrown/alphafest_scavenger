# The Heist: A Frame Mini-Game Adventure
**AlphaFest B Term Version**

Welcome to "The Heist," an interactive adventure game built with Flutter that uses Frame glasses as the primary display.

Your mission, should you choose to accept it, is to crack a bank vault by completing a series of challenges. Scan QR codes to begin mini-games, follow the instructions on your glasses, and collect the three digits of the secret vault code. This vault code will then be used to open a physical lock.

## Disclaimer
This game was created by building on top of frame_flutter_camera developed from CitizenOneX.
Connects to Frame, initiates a photo capture and returns the image to the host app for display in a scrollable list.
Quality, Auto-Exposure/Gain Iterations, Metering Mode, Manual Exposure, Shutter KP/Shutter Limit, Gain KP/Gain Limit settings can be adjusted, and are displayed under each image.

## Features
- **Thematic UI:** A custom "Bank Robbery" theme with a dark, stylized interface featuring grey, green, and yellow accents.
- **Quest System:** A main quest to find a 3-digit "VAULT CODE" by completing challenges.
- **Glasses-First Gameplay:** Mini-games are designed to be played primarily by looking at the glasses, with the phone app serving as a themed controller and status display.
- **Variety of Mini-Games:** Utilizes the unique features of Frame, including QR code scanning, tap detection, and IMU-based head tracking.

## The Mini-Games

The heist is broken down into a series of challenges, each initiated by scanning a unique QR code.

- **Mission Briefing (`minigame:intro`):** Your first mission. Scan the QR code to receive your instructions. Tap the side of the glasses to progress through the narrative and receive your first digit.

- **Card Matching (`minigame:matching`):** A visual memory game. Scan QR codes on physical cards. When you find a matching pair, the phone screen displays a picture of the item. Find all pairs to get the secret code for the next challenge.

- **Tap Code (`minigame:tap_code`):** A test of skill. Input a secret sequence by tapping the side of your glasses. The phone screen remains minimal, keeping the focus on the feedback in your glasses.

- **Trivia (`minigame:trivia`):** Answer a multiple-choice question displayed on your glasses by tapping the correct number of times. The phone app provides immediate visual feedback (red/green) on your answer and displays images related to the correct choice.

- **Main Orchestrator (`main.dart`):** Contains the overall game logic and flow and the root `MaterialApp` widget.

## Technical Details: Theming in Flutter

This app's unique "Bank Robbery" look and feel is achieved by leveraging Flutter's powerful and centralized theming system rather than styling each widget individually.

- **Layout Foundation:** Every screen is built upon the `Scaffold` widget, which provides the standard layout structure (AppBar, body, drawers, etc.).

- **Uses the default Material Design colors, the root `MaterialApp` widget is configured with a custom `ThemeData` object.

- **Custom Widget Implementation:** The `simple_frame_app` library provides convenient pre-built widgets like `getCameraDrawer()` and `getFooterButtonsWidget()`. To apply the custom theme, these were replaced with custom implementations directly within the main `build` method. This allowed for full control over the styling while still using the underlying state and functions provided by the library's mixins (`isAppRunning`, `disconnect()`, etc.).

### Overall Game Flow

*The user will collect a series of digits as they complete each mini game.*
![Screenshot1](docs/flow.png)

### Loading Screen UI
![Screenshot2](docs/starting.png)