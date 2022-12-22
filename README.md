# Bunti Client

A score tracking and session management app for the Bunti game, built for my friend group.

## Overview

Handles the scorekeeping for our games. Players create a session, choose who's playing and record scores as the game goes on. The app keeps the scoreboard and leaderboards up to date, using Firebase as a backend.

## Features

- **Session management:** Create a new game session and select the participating players
- **Objective-based scoring:** Record scores for different objectives, each with its own point value
- **Cloud-synced game data:** Download objectives and their point values from Firebase, with real-time update on all connected clients
- **Leaderboards:** Compare player rankings across sessions
- **Majority-approval verification:** Session scores must be approved by a majority of participants to be certified, so no single player can validate a result alone

## How It Works

1. The app connects to Firebase and downloads the game objectives and their point values.
2. A player creates a session and selects who's playing.
3. Scores are added as players complete objectives.
4. The scoreboard and leaderboards are updated with the results.

## Screenshots

<p>
  <img src="screenshots/current_scores.jpg" alt="Current scores" width="200">
  <img src="screenshots/leaderboard.jpg" alt="Leaderboard screen" width="200">
  <img src="screenshots/session_detail.jpg" alt="Session detail" width="200">
  <img src="screenshots/session_approval.jpg" alt="Session approval" width="200">
</p>
