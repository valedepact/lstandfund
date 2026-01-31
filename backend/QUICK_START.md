# 🚀 Django Backend - QUICK START

## Run in 2 Minutes

### 1. Setup (First time only)
```bash
cd backend
python setup_and_run.py
```

### 2. Daily Development
```bash
cd backend
source venv/bin/activate  # Windows: venv\Scripts\activate
python manage.py runserver
```

## 🔗 API Endpoints Ready

### Authentication
- `POST /api/auth/register/` - Register user
- `POST /api/auth/login/` - Login user  
- `GET /api/auth/profile/` - Get profile
- `POST /api/auth/verify/` - Verify user
- `POST /api/auth/patrol/toggle/` - Toggle patrol

### Items  
- `GET /api/items/reports/` - Get all items
- `POST /api/items/reports/` - Create item report
- `GET /api/items/reports/my_items/` - Get user's items
- `GET /api/items/reports/nearby/` - Get nearby items
- `GET /api/items/categories/` - Get categories

### AI Matching
- `GET /api/matching/matches/` - Get AI matches
- `POST /api/matching/matches/{id}/confirm/` - Confirm match

### Admin
- Visit: `http://127.0.0.1:8000/admin/`

## 🧪 Test Data

### Create Test User via API:
```bash
curl -X POST http://127.0.0.1:8000/api/auth/register/ \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com", 
    "password": "password123",
    "password_confirm": "password123",
    "first_name": "Test",
    "last_name": "User"
  }'
```

### Login:
```bash
curl -X POST http://127.0.0.1:8000/api/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "password": "password123"
  }'
```

## ✅ What's Working

- ✅ Complete authentication system
- ✅ Item CRUD operations  
- ✅ AI matching algorithm
- ✅ Location-based queries
- ✅ Karma & tier system
- ✅ Admin interface
- ✅ API documentation
- ✅ File uploads
- ✅ Filtering & search

## 🔧 Development Tips

### Use SQLite for Quick Start
In `settings.py`, uncomment SQLite config:
```python
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': BASE_DIR / 'db.sqlite3',
    }
}
```

### API Testing
- Use Postman, Insomnia, or curl
- Admin interface: `http://127.0.0.1:8000/admin/`
- Create superuser: `python manage.py createsuperuser`

### Connect Flutter App
Update Flutter app API base URL to:
`http://127.0.0.1:8000/api/`

## 🚀 Ready for Production!

Your Django backend is complete and ready to connect with the Flutter app!