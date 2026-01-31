# 🚀 FLUTTER APP QUICK START

## Get Your App Running in 5 Minutes

### 1. Open Terminal in Your Flutter Project
```bash
cd your_flutter_project_folder
```

### 2. Clean and Get Dependencies
```bash
flutter clean
flutter pub get
```

### 3. Run the App
```bash
flutter run -d chrome
```

## 🔑 Test Login Accounts

### Regular User
- **Email**: `user@test.com`
- **Password**: `password123`
- **Features**: Standard app access

### Admin User  
- **Email**: `admin@reunite.com`
- **Password**: `admin123`
- **Features**: Admin panel access + all standard features

### High Karma User
- **Email**: `alex@test.com`
- **Password**: `alex123`
- **Features**: Gold tier user with high karma

## ✅ What Should Work

1. **Login Screen**: Tap demo account cards to auto-fill
2. **Home Screen**: 
   - Community Patrol toggle
   - AI Smart Matches horizontal scroll
   - Recent reports list
   - Pull to refresh
3. **Map Screen**: 
   - Interactive markers
   - Zoom controls
   - Item details on tap
4. **Inbox Screen**:
   - Chat conversations
   - Proximity alerts
   - Tap to open full chat
5. **Profile Screen**:
   - Karma dashboard
   - Edit profile
   - Admin panel (for admin users)

## 🐛 If Something Doesn't Work

### Common Issues:
1. **Import errors**: Run `flutter clean && flutter pub get`
2. **Build errors**: Check console for specific error
3. **Screen not responsive**: Try hot reload (press 'r' in terminal)

### Quick Fixes:
```bash
# If imports fail
flutter clean
flutter pub get

# If build fails
flutter doctor
flutter upgrade

# If hot reload doesn't work
flutter run --hot
```

## 📱 App Features Overview

- **Authentication**: Complete login/signup with JWT-ready structure
- **Home Feed**: Items list with AI matching
- **Interactive Map**: Location-based item discovery  
- **Messaging**: Full chat system with alerts
- **Profile Management**: Karma system with tiers
- **Admin Panel**: User and content management
- **Report System**: Lost/found item reporting with GPS

## 🎯 Next Steps After App Works

1. **Choose Backend**:
   - Simple: JSON Server
   - Medium: Firebase
   - Advanced: Django (already created)

2. **Add Real Data**: Replace mock data with API calls

3. **Deploy**: Build for production

## Need Help?
Focus on getting the Flutter app running first. Everything else can wait!