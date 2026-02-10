# Reunite Django Backend

A comprehensive Django REST API backend for the Reunite lost & found mobile application.

## Features

- 🔐 **JWT Authentication** - Secure user registration and login
- 📱 **RESTful API** - Complete API for mobile app integration
- 🤖 **AI Matching** - Smart matching algorithm for lost/found items
- 🗺️ **Location Services** - Proximity-based item discovery
- 🏆 **Karma System** - Gamified reward system with user tiers
- 📊 **Admin Dashboard** - Comprehensive admin interface
- 🔄 **Real-time Updates** - WebSocket support for live notifications
- 📧 **Email Notifications** - Automated email alerts
- 🚀 **Background Tasks** - Celery integration for async processing

## Quick Start

### Option 1: Automated Setup (Recommended)

```bash
cd backend
python setup_and_run.py
```

This script will:
- Create virtual environment
- Install dependencies
- Set up database
- Create superuser (optional)
- Start development server

### Option 2: Manual Setup

1. **Create virtual environment**
```bash
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
```

2. **Install dependencies**
```bash
pip install -r requirements.txt
```

3. **Environment setup**
```bash
cp .env.example .env
# Edit .env with your database credentials
```

4. **Database setup**
```bash
python manage.py makemigrations
python manage.py migrate
python manage.py createsuperuser
```

5. **Start development server**
```bash
python manage.py runserver
```

## Database Options

### Supabase (Recommended)
🚀 **Cloud PostgreSQL with built-in features**

```bash
# Quick setup with Supabase
python setup_database.py
```

📖 **Complete guide**: [SUPABASE_GUIDE.md](SUPABASE_GUIDE.md)

Benefits:
- ✅ No local PostgreSQL installation needed
- ✅ Built-in authentication and storage
- ✅ Real-time subscriptions
- ✅ Auto-scaling and backups
- ✅ Free tier available

### SQLite (Development)
For quick development, uncomment SQLite configuration in `settings.py`:

```python
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': BASE_DIR / 'db.sqlite3',
    }
}
```

### PostgreSQL (Local)
1. Install PostgreSQL
2. Create database: `createdb reunite_db`
3. Update `.env` with your credentials

## API Endpoints

### Authentication
- `POST /api/auth/register/` - User registration
- `POST /api/auth/login/` - User login
- `POST /api/auth/token/refresh/` - Refresh JWT token
- `GET /api/auth/profile/` - Get user profile
- `PUT /api/auth/profile/` - Update user profile
- `POST /api/auth/verify/` - Verify user account
- `POST /api/auth/patrol/toggle/` - Toggle community patrol

### Items
- `GET /api/feed/` - Get item feed
- `POST /api/report/` - Report lost/found item
- `GET /api/my-items/` - Get user's items
- `GET /api/nearby/` - Get nearby items

### AI Matching
- `GET /api/matches/` - Get AI matches
- `POST /api/matches/{id}/confirm/` - Confirm match

## Project Structure

```
backend/
├── reunite_backend/          # Main project settings
├── authentication/           # User authentication & profiles
├── items/                   # Item reports & management
├── matching/                # AI matching system
├── notifications/           # Real-time notifications
├── api/                     # Main API endpoints
├── requirements.txt         # Python dependencies
├── setup_and_run.py        # Automated setup script
└── README.md               # This file
```

## Key Models

### UserProfile
- Karma points and tier system
- Verification status
- Community patrol tracking
- Trust level calculation

### ItemReport
- Lost/found item details
- Location data (lat/lng)
- Category and status tracking
- Image upload support

### SmartMatch
- AI-powered matching results
- Confidence scoring
- Match confirmation system

## Development Features

- **Debug Mode**: Detailed error messages
- **Admin Interface**: `/admin/` for data management
- **API Documentation**: Auto-generated API docs
- **CORS Support**: Frontend integration ready
- **Media Handling**: Image upload and serving

## Production Deployment

1. **Environment Variables**
```bash
DEBUG=False
SECRET_KEY=your-production-secret-key
DB_NAME=your-production-db
```

2. **Static Files**
```bash
python manage.py collectstatic
```

3. **WSGI/ASGI**
- Use Gunicorn for WSGI
- Use Daphne for ASGI (WebSockets)

## Background Services

### Redis (Required for production)
```bash
# Install Redis
sudo apt-get install redis-server

# Start Redis
redis-server
```

### Celery (Background tasks)
```bash
# Start Celery worker
celery -A reunite_backend worker -l info

# Start Celery beat (scheduled tasks)
celery -A reunite_backend beat -l info
```

## Testing

```bash
python manage.py test
```

## Contributing

1. Fork the repository
2. Create feature branch
3. Make changes
4. Run tests
5. Submit pull request

## Support

For issues and questions:
- Check the logs in `logs/django.log`
- Review Django documentation
- Check API responses for error details

## License

This project is licensed under the MIT License.