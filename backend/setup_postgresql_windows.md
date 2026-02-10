# 🐘 PostgreSQL Setup for Windows

## Step 1: Install PostgreSQL

### Option A: Download Installer (Recommended)
1. Go to: https://www.postgresql.org/download/windows/
2. Download PostgreSQL installer
3. Run installer and follow these settings:
   - **Password**: Choose a password (remember it!)
   - **Port**: 5432 (default)
   - **Locale**: Default
4. Install pgAdmin (included)

### Option B: Using Chocolatey
```powershell
# If you have Chocolatey installed
choco install postgresql
```

## Step 2: Create Database

### Using pgAdmin (GUI)
1. Open pgAdmin
2. Connect to PostgreSQL server
3. Right-click "Databases" → Create → Database
4. Name: `reunite_db`

### Using Command Line
```bash
# Open Command Prompt as Administrator
createdb -U postgres reunite_db
```

## Step 3: Update Django Settings

Create `.env` file in backend folder:
```env
# Database Configuration
DB_NAME=reunite_db
DB_USER=postgres
DB_PASSWORD=your_password_here
DB_HOST=localhost
DB_PORT=5432

# Django Settings
SECRET_KEY=your-secret-key-here-make-it-long-and-random
DEBUG=True
```

## Step 4: Test Connection

```bash
# Test if PostgreSQL is running
psql -U postgres -d reunite_db
```

If this works, you're ready!

## Step 5: Run Django Setup

```bash
cd backend
venv\Scripts\python manage.py migrate
venv\Scripts\python manage.py createsuperuser
venv\Scripts\python manage.py runserver
```

## Troubleshooting

### "psql is not recognized"
Add PostgreSQL to PATH:
1. Find PostgreSQL bin folder (usually `C:\Program Files\PostgreSQL\15\bin`)
2. Add to Windows PATH environment variable

### "Connection refused"
- Check PostgreSQL service is running
- Windows Services → PostgreSQL → Start

### "Authentication failed"
- Check password in `.env` file
- Try connecting with pgAdmin first

## Quick Commands

```bash
# Start PostgreSQL service
net start postgresql-x64-15

# Stop PostgreSQL service  
net stop postgresql-x64-15

# Connect to database
psql -U postgres -d reunite_db
```

Once PostgreSQL is installed and running, your Django backend will work perfectly!