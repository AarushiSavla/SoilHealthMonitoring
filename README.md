# Soil Monitor App

A Flutter application for monitoring soil conditions with AI-powered recommendations.

## Features

- **Live Monitoring**: Real-time sensor data visualization
- **Historical Data**: View past readings with date filtering
- **AI Recommendations**: Get intelligent suggestions for soil improvement
- **Report Generation**: Export data in CSV and PDF formats
- **Firebase Integration**: Cloud storage and authentication
- **Zepto-style UI**: Modern, clean interface with rounded cards and soft shadows

## Setup Instructions

### 1. Firebase Configuration

#### Android Setup:
1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Add an Android app with package name: `com.example.soil_monitor_app`
3. Download `google-services.json` and place it in `android/app/`
4. Update `android/app/google-services.json.example` with your actual configuration

#### iOS Setup:
1. Add an iOS app to your Firebase project
2. Download `GoogleService-Info.plist` and place it in `ios/Runner/`
3. Follow iOS setup instructions in Firebase Console

### 2. Environment Configuration

1. Copy `env.example` to `.env`
2. Update the values with your actual Firebase and API credentials:
   ```
   FIREBASE_PROJECT_ID=your-actual-project-id
   FIREBASE_API_KEY=your-actual-api-key
   API_KEY=your-actual-api-key
   ```

### 3. Dependencies

Run the following command to install dependencies:
```bash
flutter pub get
```

### 4. Running the App

```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # App entry point with theme configuration
├── src/
│   ├── models/
│   │   └── sensor_reading.dart    # Data model for sensor readings
│   ├── services/
│   │   ├── firestore_service.dart # Firebase Firestore operations
│   │   ├── auth_service.dart      # Firebase Authentication
│   │   └── api_service.dart       # External API calls
│   ├── ui/
│   │   ├── home_screen.dart       # Main dashboard
│   │   ├── live_screen.dart       # Real-time monitoring
│   │   ├── past_screen.dart       # Historical data
│   │   ├── report_screen.dart     # Report generation
│   │   └── recommendation_screen.dart # AI recommendations
│   ├── widgets/
│   │   ├── big_card.dart          # Reusable card component
│   │   └── reading_tile.dart      # Sensor reading display
│   └── utils/
│       ├── csv_exporter.dart      # CSV export functionality
│       └── constants.dart         # App constants and configuration
```

## Dependencies

- **firebase_core**: Firebase initialization
- **cloud_firestore**: Database operations
- **firebase_auth**: User authentication
- **firebase_analytics**: Usage analytics (optional)
- **http**: API requests
- **provider**: State management
- **intl**: Date/time formatting
- **csv**: CSV file handling
- **path_provider**: File system access
- **flutter_pdfview**: PDF generation
- **flutter_dotenv**: Environment variables

## Theme Features

The app uses a Zepto-inspired Material Design theme with:
- **Grid Layout**: Dashboard with 2x2 card grid
- **Rounded Cards**: 24px border radius for modern look
- **Big CTA Buttons**: Prominent action buttons with comfortable padding
- **Soft Shadows**: Subtle elevation with 5% opacity shadows
- **Comfortable Padding**: 20px default padding throughout
- **Green Color Scheme**: Nature-inspired primary color (#00C853)

## State Management

The app uses Provider for state management with the following providers:
- **AuthService**: Handles user authentication
- **FirestoreService**: Manages sensor data operations

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is licensed under the MIT License.
