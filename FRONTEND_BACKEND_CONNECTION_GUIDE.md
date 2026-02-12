# Frontend-Backend Connection Guide

## Overview
I've successfully connected your Flutter frontend to the Django backend by replacing the dummy data with real API calls. Here's what has been implemented:

## What's Been Done

### 1. Added HTTP Dependencies
Updated `pubspec.yaml` with:
- `http: ^1.1.0` - For API calls
- `shared_preferences: ^2.2.2` - For storing authentication tokens
- `provider: ^6.1.1` - For state management

### 2. Created API Services

#### API Configuration (`lib/services/api_config.dart`)
- Centralized API endpoint configuration
- Base URL: `http://127.0.0.1:8000/api` (change this to your backend URL)
- All endpoint URLs defined in one place

#### Authentication Service (`lib/services/auth_service.dart`)
- Login and registration with JWT tokens
- Token storage and refresh
- User profile management
- Logout functionality

#### Items Service (`lib/services/items_service.dart`)
- Get all items with filtering
- Get nearby items
- Get user's own items
- Create new item reports
- Mark items as resolved
- Toggle favorites
- Get categories

### 3. State Management (`lib/providers/app_provider.dart`)
- Centralized app state using Provider pattern
- Authentication state management
- Items data management
- Loading states
- Error handling

### 4. Updated UI Components

#### Main App (`lib/main.dart`)
- Integrated Provider for state management
- Automatic authentication check on startup
- Proper navigation between auth and main screens

#### Authentication Screen (`lib/screens/auth_screen.dart`)
- Real API calls for login/registration
- Error handling and user feedback
- Token storage

#### Home Screen (`lib/screens/home_screen.dart`)
- Loads real data from API
- Pull-to-refresh functionality
- Loading and empty states
- Search functionality

#### Profile Screen (`lib/screens/profile_screen.dart`)
- Displays real user profile data
- Logout functionality

#### Report Screen (`lib/screens/report_screen.dart`)
- Creates real item reports via API
- Form validation
- Loading states during submission

## Setup Instructions

### 1. Install Dependencies
Run in your Flutter project directory:
```bash
flutter pub get
```

### 2. Update API Base URL
In `lib/services/api_config.dart`, change the `baseUrl` to match your backend:
```dart
static const String baseUrl = 'http://YOUR_BACKEND_IP:8000/api';
```

For local development:
- Android Emulator: `http://10.0.2.2:8000/api`
- iOS Simulator: `http://127.0.0.1:8000/api`
- Physical Device: `http://YOUR_COMPUTER_IP:8000/api`

### 3. Start Your Django Backend
Make sure your Django backend is running:
```bash
cd backend
python manage.py runserver 0.0.0.0:8000
```

### 4. Test the Connection
1. Run the Flutter app: `flutter run`
2. Try logging in with the demo accounts:
   - Username: `testuser`, Password: `password123`
   - Username: `admin`, Password: `admin123`

## API Endpoints Used

### Authentication
- `POST /api/auth/login/` - User login
- `POST /api/auth/register/` - User registration
- `GET /api/auth/profile/` - Get user profile
- `POST /api/auth/token/refresh/` - Refresh access token

### Items
- `GET /api/items/reports/` - Get all items
- `POST /api/items/reports/` - Create new item report
- `GET /api/items/reports/nearby/` - Get nearby items
- `GET /api/items/reports/my_items/` - Get user's items
- `GET /api/items/categories/` - Get available categories

## Features Implemented

### ✅ Working Features
- User authentication (login/register)
- Token-based authentication with refresh
- Real-time item loading from backend
- Item creation (lost/found reports)
- Search functionality
- Pull-to-refresh
- Loading states and error handling
- User profile display
- Logout functionality

### 🚧 Features to Implement Later
- Image upload for items
- Real-time notifications
- GPS location services
- User verification
- Chat/messaging
- Push notifications
- Favorites functionality

## Troubleshooting

### Common Issues

1. **Network Error**: Check if backend is running and accessible
2. **CORS Issues**: Ensure Django CORS settings allow your frontend domain
3. **Authentication Errors**: Check if JWT tokens are properly configured
4. **API Not Found**: Verify the base URL in `api_config.dart`

### Debug Tips
- Check Flutter console for error messages
- Use Django admin to verify data is being created
- Test API endpoints directly with tools like Postman
- Enable Django debug mode to see detailed error messages

## Next Steps

1. Run `flutter pub get` to install dependencies
2. Update the API base URL in `api_config.dart`
3. Start your Django backend
4. Test the app with real API calls
5. Create some test users and items to verify everything works

The app now uses real data from your Django backend instead of dummy data!