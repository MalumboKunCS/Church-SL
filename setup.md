# Setup Instructions

## Quick Start

1. **Install Flutter Dependencies**
   ```bash
   flutter pub get
   ```

2. **Configure Supabase**
   - Create a Supabase project at https://supabase.com
   - Run the SQL schema from `supabase_schema.sql` in your Supabase SQL editor
   - Update `lib/core/config/supabase_config.dart` with your credentials:
   ```dart
   static const String url = 'YOUR_SUPABASE_URL';
   static const String anonKey = 'YOUR_SUPABASE_ANON_KEY';
   ```

3. **Run the App**
   ```bash
   flutter run
   ```

## Database Setup

1. Go to your Supabase project dashboard
2. Navigate to the SQL Editor
3. Copy and paste the contents of `supabase_schema.sql`
4. Run the SQL script to create all tables and policies

## Sample Data

The schema includes sample lessons to get you started. You can add more lessons through the admin interface or directly in the database.

## Configuration

### Supabase Configuration
Update the following in `lib/core/config/supabase_config.dart`:
- `url`: Your Supabase project URL
- `anonKey`: Your Supabase anonymous key

### Android Configuration
- Update `android/app/build.gradle` with your package name
- Update `android/app/src/main/AndroidManifest.xml` if needed

## Features Included

✅ **Authentication System**
- Email/password registration and login
- Anonymous guest access
- User profile management

✅ **Lesson Management**
- Browse lessons by date, book, or topic
- Calendar view for lesson scheduling
- Download lessons for offline reading
- Clean, mobile-friendly lesson display

✅ **Notes and Highlights**
- Text highlighting with multiple colors
- Personal note taking
- Cloud synchronization
- Export to PDF or text

✅ **User Experience**
- Material Design 3 theming
- Dark mode support
- Accessibility features
- Weekly notification reminders

✅ **Offline Support**
- Download lessons for offline access
- Local storage of notes and highlights
- Sync when connection is restored

## Next Steps

1. **Test the App**: Run the app and test all features
2. **Add Content**: Upload your church's lesson content
3. **Customize Branding**: Update colors and themes to match your church
4. **Deploy**: Build and deploy to Google Play Store

## Troubleshooting

### Common Issues

1. **Dependencies not found**: Run `flutter pub get`
2. **Supabase connection failed**: Check your URL and API key
3. **Build errors**: Ensure you have the latest Flutter SDK
4. **Database errors**: Verify the SQL schema was run correctly

### Support

For issues and questions:
- Check the Flutter documentation
- Review Supabase documentation
- Create an issue in the repository

## Admin Features (Coming Soon)

The admin web interface for uploading and managing lessons will be implemented in the next phase. For now, you can add lessons directly to the database using the Supabase dashboard.
