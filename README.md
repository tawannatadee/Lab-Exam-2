# Smart Vision Journal

## How to Run

### Prerequisites
- Flutter SDK (>= 3.0.0)
- Dart SDK (>= 3.0.0)
- Android Studio / VS Code with Flutter extensions

### Setup Instructions

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd flutter_application_1
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Create environment file**
   ```bash
   cp .env.example .env
   # Add your API keys to .env file
   ```

4. **Run the application**
   ```bash
   flutter run
   ```

### Environment Variables
Create a `.env` file in the root directory:
```env
GEMINI_API_KEY=your_gemini_api_key_here
```

## Architecture

### Clean Architecture Structure
```
lib/
├── core/                 # Core utilities and constants
├── domain/              # Business logic and entities
│   ├── entities/        # Domain entities
│   ├── repositories/    # Repository interfaces
│   └── usecases/        # Business use cases
├── data/                # Data layer
│   ├── datasources/     # Local and remote data sources
│   ├── models/          # Data models
│   └── repositories/    # Repository implementations
├── presentation/        # UI layer
│   ├── bloc/           # State management
│   ├── pages/          # App screens
│   └── widgets/        # Reusable UI components
└── services/            # External services
├── services/            # App services (Database, Cache, AI)
└── main.dart           # App entry point
```

## Key Features Implementation

### 1. Clean Architecture
- Separation of concerns with clear layer boundaries
- Dependency inversion with repository pattern
- Testable business logic with use cases

### 2. State Management
- BLoC pattern for predictable state management
- Event-driven architecture for user interactions
- Proper error handling and loading states

### 3. Offline-First Design
- SQLite database for local data persistence
- Hive for caching and settings
- App works fully offline

### 4. AI Integration
- Google ML Kit for on-device text recognition
- Gemini/OpenAI APIs for cloud-based AI features
- Intelligent caching to reduce API calls

### 5. Form Validation
- GlobalKey<FormState> for form management
- Real-time validation feedback
- Proper error messages

### 6. Animations
- Implicit animations (AnimatedContainer, AnimatedOpacity)
- Explicit animations (Hero widgets for transitions)
- Smooth user experience

## Testing

The project includes comprehensive testing:

### Unit Tests
- Business logic testing
- Repository testing with mocks
- Use case testing

### Widget Tests
- UI component testing
- Form validation testing
- User interaction testing

### Integration Tests
- End-to-end user flows
- Database operations
- API integration testing

Run tests with:
```bash
# Unit tests
flutter test

# Widget tests
flutter test test/widget/

# Integration tests
flutter test integration_test/
```

## API Configuration

### Gemini API Setup
1. Get API key from [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Add to `.env` file as `GEMINI_API_KEY`

### OpenAI API Setup (Alternative)
1. Get API key from [OpenAI Platform](https://platform.openai.com/api-keys)
2. Add to `.env` file as `OPENAI_API_KEY`

## Environment Variables

The app uses the following environment variables:

- `GEMINI_API_KEY`: Google Gemini API key for text summarization
- `OPENAI_API_KEY`: OpenAI API key (alternative to Gemini)
- `DATABASE_NAME`: SQLite database filename
- `DATABASE_VERSION`: Database schema version
- `APP_NAME`: Application name
- `APP_VERSION`: Application version

## Build and Deployment

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## Contributing

1. Fork repository: https://github.com/tawannatadee/lab-Exam-2.git
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Run all tests and ensure they pass
6. Submit a pull request

## Support

For issues and questions, please refer to the Flutter documentation or create an issue in the repository.

**Developer:**
- **Name**: Tawannatadee
- **Email**: 6611130078@mut.ac.th
- **GitHub**: https://github.com/tawannatadee/lab-Exam-2.git

## License

This project is developed as part of Flutter Lab Exam 2 for educational purposes.

## Requirements Fulfilled

✅ **Architecture & State Management**
- Clean Architecture with clear layer separation
- BLoC state management
- Dependency Injection with GetIt

✅ **Offline-First & Local Storage**
- SQLite database with sqflite
- Hive for caching and settings
- SharedPreferences for app settings

✅ **Networking & API**
- REST API integration with Dio
- JSON serialization with json_annotation
- Error handling and interceptors

✅ **AI & Machine Learning**
- Google ML Kit for text recognition
- Gemini/OpenAI API integration
- On-device and cloud AI features

✅ **UI, UX & Routing**
- Auto Route for navigation
- Form validation with GlobalKey<FormState>
- Implicit and Explicit animations

✅ **Testing**
- Unit tests with mocking
- Widget tests for UI components
- Integration tests for end-to-end flows

## Troubleshooting

### Build Issues
- Run `flutter clean` and `flutter pub get`
- Ensure all dependencies are compatible
- Check Flutter and Dart SDK versions

### API Issues
- Verify API keys are correctly set in `.env`
- Check network connectivity
- Monitor API usage limits

### Database Issues
- Clear app data if schema changes
- Check database permissions
- Verify database initialization

## Support

For issues and questions, please refer to the Flutter documentation or create an issue in the repository.
