# The Heist: A Frame Mini-Game Adventure

Welcome to "The Heist," an interactive adventure game built with Flutter that uses Frame glasses as the primary display.

Your mission, should you choose to accept it, is to crack a bank vault by completing a series of challenges. Scan QR codes to begin mini-games, follow the instructions on your glasses, and collect the three digits of the secret vault code.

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

- **Simon Says (`minigame:simon_says`):** An IMU-based challenge. Calibrate by holding your head still, then follow the commands on the glasses—look up, down, left, or right—to test your reflexes.

### Overall Game Flow

*The user will collect a series of digits as they complete each mini game.*
![Screenshot1](docs/flow.png)

### Loading Screen UI
![Screenshot2](docs/starting.png)