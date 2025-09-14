# Church Sabbath School Lessons App

A Flutter mobile application for Church Sabbath School Lessons with Supabase backend integration. This app allows users to browse, read, highlight, annotate, and share Sabbath School lessons with offline support and cloud synchronization.

## Features

### Core Features
- **Lesson Browsing**: Browse lessons by date, book, or topic with calendar view
- **Lesson Reading**: Clean, mobile-friendly lesson display with metadata
- **Text Highlighting**: Highlight important text with multiple colors
- **Note Taking**: Add personal notes to specific verses or text sections
- **Offline Support**: Download lessons for offline reading
- **Cloud Sync**: Synchronize notes and highlights across devices
- **User Authentication**: Optional account creation with anonymous access support
- **Weekly Notifications**: Reminders for new weekly lessons

### User Experience
- **Clean UI**: Designed for non-tech-savvy users with large, readable fonts
- **Accessibility**: High-contrast modes and font size adjustments
- **Responsive Design**: Optimized for all phone sizes
- **Dark Mode**: System-based dark mode support
- **Tutorial**: In-app tutorial for new users

### Data Management
- **Export Notes**: Export notes and highlights as PDF or text
- **Data Backup**: Automatic backup of user data when logged in
- **Privacy Compliant**: Minimal data collection with privacy best practices

## Technical Architecture

### Frontend
- **Framework**: Flutter 3.0+
- **State Management**: Bloc Pattern with flutter_bloc
- **Navigation**: GoRouter for declarative routing
- **UI Components**: Material Design 3 with custom theming
- **Local Storage**: SharedPreferences and SQLite for offline data

### Backend
- **Database**: Supabase (PostgreSQL)
- **Authentication**: Supabase Auth with anonymous support
- **Real-time**: Supabase real-time subscriptions
- **Storage**: Supabase Storage for file uploads
- **API**: RESTful API with Row Level Security (RLS)

### Key Dependencies
```yaml
dependencies:
  flutter:
    sdk: flutter
  supabase_flutter: ^2.3.4
  flutter_bloc: ^8.1.3
  go_router: ^12.1.3
  google_fonts: ^6.1.0
  table_calendar: ^3.0.9
  flutter_local_notifications: ^16.3.2
  pdf: ^3.10.7
  share_plus: ^7.2.2
  cached_network_image: ^3.3.0
  flutter_colorpicker: ^1.0.3
```

## Setup Instructions

### Prerequisites
- Flutter SDK 3.0 or higher
- Dart SDK 3.0 or higher
- Android Studio / VS Code with Flutter extensions
- Supabase account

### 1. Clone the Repository
```bash
git clone <repository-url>
cd church-sabbath-school
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Supabase Setup

#### Create Supabase Project
1. Go to [Supabase](https://supabase.com) and create a new project
2. Note down your project URL and anon key

#### Database Setup
1. Run the SQL schema from `supabase_schema.sql` in your Supabase SQL editor
2. This will create all necessary tables, indexes, and RLS policies

#### Configure Supabase
1. Update `lib/core/config/supabase_config.dart` with your Supabase credentials:
```dart
class SupabaseConfig {
  static const String url = 'YOUR_SUPABASE_URL';
  static const String anonKey = 'YOUR_SUPABASE_ANON_KEY';
  // ... rest of the config
}
```

### 4. Android Configuration
1. Update `android/app/build.gradle` with your package name
2. Update `android/app/src/main/AndroidManifest.xml` if needed
3. Generate signing keys for release builds

### 5. Run the App
```bash
# For development
flutter run

# For release build
flutter build apk --release
```

## Project Structure

```
lib/
├── core/
│   ├── config/           # App configuration
│   ├── models/           # Data models
│   ├── router/           # Navigation configuration
│   └── theme/            # App theming
├── features/
│   ├── auth/             # Authentication feature
│   │   ├── data/         # Auth repository
│   │   └── presentation/ # Auth UI and BLoC
│   ├── lessons/          # Lessons feature
│   │   ├── data/         # Lessons repository
│   │   └── presentation/ # Lessons UI and BLoC
│   ├── notes/            # Notes and highlights feature
│   │   ├── data/         # Notes repository
│   │   └── presentation/ # Notes UI and BLoC
│   ├── profile/          # User profile feature
│   └── notifications/    # Notification service
└── main.dart             # App entry point
```

## Database Schema

### Tables
- **users**: User profiles and authentication data
- **lessons**: Sabbath School lesson content
- **notes**: User-created notes
- **highlights**: Text highlights with colors
- **downloads**: Offline lesson tracking

### Security
- Row Level Security (RLS) enabled on all tables
- Users can only access their own data
- Lessons are publicly readable
- Anonymous users supported

## Features Implementation Status

### ✅ Completed
- [x] Project setup and configuration
- [x] Authentication system (email + anonymous)
- [x] Lesson browsing and reading
- [x] Text highlighting functionality
- [x] Note taking system
- [x] Offline lesson downloads
- [x] Cloud synchronization
- [x] User profile management
- [x] Weekly notification system
- [x] Export functionality (PDF/Text)
- [x] Clean, accessible UI design
- [x] Dark mode support

### 🔄 In Progress
- [ ] Admin web interface for lesson uploads
- [ ] Advanced filtering and search
- [ ] Calendar integration
- [ ] Voice reading support
- [ ] Multi-language support

### 📋 Planned
- [ ] iOS app store deployment
- [ ] Advanced analytics
- [ ] Church branding customization
- [ ] Group study features
- [ ] Social sharing enhancements

## Usage Guidelines

### For Users
1. **Anonymous Access**: Use the app without creating an account for basic lesson reading
2. **Account Creation**: Create an account to save notes, highlights, and sync across devices
3. **Offline Reading**: Download lessons for offline access
4. **Note Taking**: Highlight text and add personal notes while reading
5. **Export**: Export your notes and highlights for sharing or backup

### For Administrators
1. **Lesson Upload**: Use the admin web interface to upload new lessons
2. **Content Management**: Manage lesson metadata, books, and topics
3. **User Management**: Monitor user engagement and data usage
4. **Analytics**: Track lesson popularity and user engagement

## Performance Requirements

- **Response Time**: < 2 seconds on most devices
- **Availability**: 99.5% during peak periods (Friday-Saturday)
- **Storage**: Up to 1GB user data per 1000 users
- **Offline Support**: Full functionality without internet connection

## Security & Privacy

- **Data Protection**: All user data encrypted in transit and at rest
- **Privacy Compliant**: Minimal data collection with user consent
- **Secure Authentication**: Supabase Auth with secure token management
- **Data Backup**: Automatic backup of user notes and highlights

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Check the documentation wiki

## Roadmap

### Phase 1 (Current)
- Core mobile app functionality
- Supabase backend integration
- Basic admin features

### Phase 2 (Next 3 months)
- Advanced admin web interface
- Enhanced user features
- Performance optimizations

### Phase 3 (6 months)
- Multi-church support
- Advanced analytics
- Social features

---

**Developer**: [Your Name / Team Name]  
**Customer**: [Church Name]  
**Version**: 1.0.0  
**Last Updated**: January 2024
