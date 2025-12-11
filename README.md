# StreamFusion - Professional Mobile Streaming Platform

A comprehensive, production-ready mobile streaming application built with Flutter that provides professional streaming capabilities with remote OBS control, mobile streaming, and comprehensive admin dashboard.

## 🚀 Features

### Core Streaming Features
- **Mobile Streaming**: Stream directly from your mobile device using camera and microphone
- **OBS Remote Control**: Full remote control of OBS Studio via WebSocket
- **Real-time Analytics**: Live stream statistics and viewer metrics
- **Multi-platform Support**: RTMP/RTMPS streaming to any platform
- **Professional Quality**: Configurable video/audio encoding settings

### OBS Remote Control
- ✅ Start/Stop streaming and recording
- ✅ Scene switching and management
- ✅ Source visibility control
- ✅ Audio mixer adjustments
- ✅ Real-time performance statistics
- ✅ Live event monitoring

### User Management
- 🔐 Secure authentication with JWT tokens
- 👤 User roles and permissions (Viewer, Streamer, Moderator, Admin)
- 🔒 Secure credential storage
- 📧 Email verification and password reset

### Admin Dashboard
- 📊 Comprehensive analytics and reporting
- 👥 User management and moderation
- 📺 Stream monitoring and control
- 🚨 Content moderation tools
- 📈 System health monitoring

### Technical Features
- 🏗 Clean Architecture with Domain-Driven Design
- 🌊 Riverpod state management
- 🚀 GoRouter navigation
- 💾 Local storage with Hive and Secure Storage
- 🌐 HTTP/WebSocket networking with Dio
- 🎨 Material Design 3 with custom theming
- 📱 Responsive design for all screen sizes

## 📋 Prerequisites

- Flutter 3.16.0 or higher
- Dart 3.0.0 or higher
- Android Studio / Xcode
- OBS Studio 28.0+ (for remote control features)

## 🛠️ Installation

### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/streamfusion.git
cd streamfusion
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Generate Code

```bash
# Generate Freezed models and Riverpod providers
flutter pub run build_runner build --delete-conflicting-outputs
```

### 4. Configure Environment

Create a `.env` file in the root directory:

```env
# API Configuration
API_BASE_URL=https://api.streamfusion.com/v1
WEBSOCKET_URL=wss://ws.streamfusion.com

# Firebase Configuration (optional)
FIREBASE_API_KEY=your_firebase_api_key
FIREBASE_PROJECT_ID=your_firebase_project_id

# Analytics
ENABLE_ANALYTICS=true
ENABLE_CRASHLYTICS=true
```

### 5. Run the App

```bash
# Development
flutter run

# Production
flutter run --release
```

## 🏗️ Architecture

### Project Structure

```
lib/
├── src/
│   ├── core/
│   │   ├── config/          # App configuration
│   │   ├── constants/       # App constants
│   │   ├── di/             # Dependency injection
│   │   ├── errors/         # Error handling
│   │   ├── services/       # Core services
│   │   └── utils/          # Utility functions
│   ├── features/
│   │   ├── auth/           # Authentication feature
│   │   │   ├── data/       # Data layer
│   │   │   ├── domain/     # Domain layer
│   │   │   └── presentation/ # Presentation layer
│   │   ├── streaming/      # Streaming feature
│   │   ├── obs_remote/     # OBS remote control
│   │   ├── admin_dashboard/ # Admin dashboard
│   │   └── ui_kit/         # UI components
└── main.dart
```

### Layer Architecture

1. **Presentation Layer**: Riverpod controllers, screens, and widgets
2. **Domain Layer**: Business logic, entities, and use cases
3. **Data Layer**: Repository implementations, API services, and data models

## 🌐 OBS WebSocket Setup

### Local Connection

1. **Enable OBS WebSocket Server**:
   - Open OBS Studio
   - Go to `Tools` → `WebSocket Server Settings`
   - Enable "Enable WebSocket server"
   - Set port (default: 4455)
   - Set password (recommended)
   - Click "Show Connect Info" for details

2. **Connect from App**:
   - Host: `localhost` or `127.0.0.1`
   - Port: `4455` (or your custom port)
   - Password: Your WebSocket password

### Remote Connection

1. **Configure OBS for Remote Access**:
   - In OBS WebSocket settings, enable "Enable authentication"
   - Set a strong password
   - Note your computer's IP address

2. **Network Configuration**:
   - **Same Network**: Use local IP (e.g., 192.168.1.100)
   - **Different Network**: Configure port forwarding on your router
   - **Secure Connection**: Use VPN or reverse proxy

3. **Connect from App**:
   - Host: Your computer's IP address
   - Port: Your configured port
   - Password: Your WebSocket password

### Security Best Practices

- ✅ Use strong passwords
- ✅ Enable authentication
- ✅ Use VPN for remote connections
- ✅ Keep OBS updated
- ✅ Configure firewall rules
- ❌ Don't expose directly to internet without protection

## 📱 Mobile Streaming Setup

### Permissions

Add to `ios/Runner/Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>StreamFusion needs camera access for streaming</string>
<key>NSMicrophoneUsageDescription</key>
<string>StreamFusion needs microphone access for streaming</string>
```

Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.INTERNET" />
```

### Streaming Configuration

```dart
// Example streaming setup
await streamingController.startMobileStream(
  streamKey: 'your-stream-key',
  serverUrl: 'rtmp://your-streaming-server.com/live',
  videoSettings: VideoSettings(
    width: 1920,
    height: 1080,
    fps: 30,
    bitrate: 6000,
  ),
  audioSettings: AudioSettings(
    sampleRate: 48000,
    bitrate: 160,
  ),
);
```

## 🔧 Development

### Code Generation

```bash
# Generate Freezed models
flutter pub run build_runner build

# Watch for changes
flutter pub run build_runner watch

# Clean generated files
flutter pub run build_runner clean
```

### Testing

```bash
# Run tests
flutter test

# Run tests with coverage
flutter test --coverage

# Generate coverage report
genhtml coverage/lcov.info -o coverage/html
```

### Linting

```bash
# Analyze code
flutter analyze

# Fix formatting
flutter format .
```

## 🚀 Deployment

### Android Release

```bash
# Build APK
flutter build apk --release

# Build App Bundle
flutter build appbundle --release
```

### iOS Release

```bash
# Build for iOS
flutter build ios --release

# Build IPA
flutter build ipa --release
```

### Environment Configuration

Create different environment files:

- `.env.development`
- `.env.staging`
- `.env.production`

## 📊 Monitoring & Analytics

### Firebase Integration

1. **Setup Firebase Project**:
   - Create project at [Firebase Console](https://console.firebase.google.com)
   - Add Android/iOS apps
   - Download configuration files

2. **Configure App**:
   - Add `google-services.json` to `android/app/`
   - Add `GoogleService-Info.plist` to `ios/Runner/`

3. **Enable Services**:
   - Analytics
   - Crashlytics
   - Performance Monitoring

### Custom Analytics

```dart
// Track events
ref.read(analyticsProvider).logEvent(
  name: 'stream_started',
  parameters: {
    'duration': streamDuration,
    'quality': videoQuality,
  },
);
```

## 🔒 Security

### Data Protection

- **Token Management**: Secure storage for auth tokens
- **Encryption**: Sensitive data encrypted at rest
- **HTTPS**: All API calls use HTTPS
- **Input Validation**: Client and server-side validation

### Privacy

- **Permissions**: Request only necessary permissions
- **Data Collection**: Transparent privacy policy
- **GDPR Compliance**: Data handling and user rights

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

### Code Style

- Follow Flutter style guidelines
- Use `flutter format` before committing
- Write meaningful commit messages
- Add tests for new features

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

- 📧 Email: support@streamfusion.com
- 💬 Discord: [Join our community](https://discord.gg/streamfusion)
- 📚 Documentation: [docs.streamfusion.com](https://docs.streamfusion.com)
- 🐛 Issues: [GitHub Issues](https://github.com/yourusername/streamfusion/issues)

## 🙏 Acknowledgments

- [Flutter Team](https://flutter.dev) for the amazing framework
- [OBS Studio](https://obsproject.com) for open-source streaming software
- [WebSocket Protocol](https://github.com/obsproject/obs-websocket) for OBS integration
- All open-source contributors and maintainers

## 📞 Contact

- **Project Maintainer**: StreamFusion Team
- **Email**: team@streamfusion.com
- **Website**: [https://streamfusion.com](https://streamfusion.com)
- **Twitter**: [@StreamFusionApp](https://twitter.com/StreamFusionApp)

---

## 🔄 Changelog

### v1.0.0 (Initial Release)
- ✅ Basic authentication system
- ✅ OBS WebSocket integration
- ✅ Mobile streaming capabilities
- ✅ Real-time statistics
- ✅ Admin dashboard
- ✅ Material Design 3 UI
- ✅ Responsive design
- ✅ Dark/light theme support

---

**Made with ❤️ by the StreamFusion Team**