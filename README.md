# 🌾 Crop Advisory & Management System

An AI-powered Flutter mobile application designed to help farmers make smarter agricultural decisions using real-time data and AI-driven insights.

---

## 🚀 Project Overview

The Crop Advisory & Management System is built using Flutter and integrates AI via Groq API to provide intelligent crop recommendations, disease detection, and farm management support.

This system aims to bridge the gap between modern technology and traditional farming practices.

---

## 🛠️ Tech Stack

- **Frontend:** Flutter
- **Language:** Dart
- **AI Integration:** Groq API (Grok Model)
- **API Handling:** HTTP package
- **Platform:** Android

---

## 🤖 AI Features (Powered by Groq)

The application sends structured prompts to the Groq API and processes intelligent responses for:

- 🌱 Crop recommendations
- 🦠 Plant disease analysis
- 📈 Agricultural advisory insights
- 📊 Market-based suggestions

---

## ✨ Core Features

### 🌱 Crop Recommendation
- Suggests suitable crops based on:
  - Soil type
  - Temperature
  - Rainfall
  - Humidity

### 🦠 Disease Detection
- Upload crop image
- AI-based disease identification
- Treatment suggestions

### 📊 Smart Advisory
- AI-driven farming insights
- Seasonal suggestions

### 📱 User-Friendly Interface
- Clean Flutter UI
- Responsive layout
- Real-time API response display

---

## 🔌 How API Integration Works

1. User enters agricultural input data
2. Flutter app formats structured prompt
3. Sends POST request to Groq API
4. Receives AI-generated advisory response
5. Displays formatted result to user

---

## ⚙️ Installation

```bash
git clone https://github.com/Arunkumar-v43551/crop-advisory-management-system.git
cd crop-advisory-management-system
flutter pub get
flutter run
