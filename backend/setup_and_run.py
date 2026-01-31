#!/usr/bin/env python3
"""
Setup script for Reunite Django Backend
Run this script to set up and start the Django backend
"""

import os
import sys
import subprocess
import platform

def run_command(command, description):
    """Run a command and handle errors"""
    print(f"\n🔄 {description}...")
    try:
        result = subprocess.run(command, shell=True, check=True, capture_output=True, text=True)
        print(f"✅ {description} completed successfully")
        if result.stdout:
            print(result.stdout)
        return True
    except subprocess.CalledProcessError as e:
        print(f"❌ {description} failed")
        print(f"Error: {e.stderr}")
        return False

def main():
    print("🚀 Setting up Reunite Django Backend")
    print("=" * 50)
    
    # Check if we're in the backend directory
    if not os.path.exists('manage.py'):
        print("❌ Please run this script from the backend directory")
        sys.exit(1)
    
    # Check Python version
    if sys.version_info < (3, 8):
        print("❌ Python 3.8 or higher is required")
        sys.exit(1)
    
    print(f"✅ Python {sys.version.split()[0]} detected")
    
    # Create virtual environment if it doesn't exist
    if not os.path.exists('venv'):
        print("\n📦 Creating virtual environment...")
        if not run_command('python -m venv venv', 'Virtual environment creation'):
            sys.exit(1)
    
    # Determine activation command based on OS
    if platform.system() == 'Windows':
        activate_cmd = 'venv\\Scripts\\activate'
        pip_cmd = 'venv\\Scripts\\pip'
        python_cmd = 'venv\\Scripts\\python'
    else:
        activate_cmd = 'source venv/bin/activate'
        pip_cmd = 'venv/bin/pip'
        python_cmd = 'venv/bin/python'
    
    # Install requirements
    if not run_command(f'{pip_cmd} install -r requirements.txt', 'Installing requirements'):
        sys.exit(1)
    
    # Create .env file if it doesn't exist
    if not os.path.exists('.env'):
        print("\n📝 Creating .env file...")
        if os.path.exists('.env.example'):
            if platform.system() == 'Windows':
                run_command('copy .env.example .env', 'Copying .env.example to .env')
            else:
                run_command('cp .env.example .env', 'Copying .env.example to .env')
        print("⚠️  Please edit .env file with your database credentials")
    
    # Create logs directory
    if not os.path.exists('logs'):
        os.makedirs('logs')
        print("✅ Created logs directory")
    
    # Run migrations
    if not run_command(f'{python_cmd} manage.py makemigrations', 'Creating migrations'):
        print("⚠️  Migrations creation failed, but continuing...")
    
    if not run_command(f'{python_cmd} manage.py migrate', 'Running migrations'):
        print("⚠️  Database migration failed. Please check your database settings in .env")
        print("For development, you can use SQLite by commenting out PostgreSQL settings in settings.py")
    
    # Create superuser (optional)
    print("\n👤 Would you like to create a superuser? (y/n): ", end="")
    if input().lower().startswith('y'):
        run_command(f'{python_cmd} manage.py createsuperuser', 'Creating superuser')
    
    # Collect static files
    run_command(f'{python_cmd} manage.py collectstatic --noinput', 'Collecting static files')
    
    print("\n" + "=" * 50)
    print("🎉 Setup completed successfully!")
    print("\n📋 Next steps:")
    print("1. Edit .env file with your database credentials")
    print("2. Start the development server:")
    if platform.system() == 'Windows':
        print("   venv\\Scripts\\activate")
    else:
        print("   source venv/bin/activate")
    print("   python manage.py runserver")
    print("\n3. Visit http://127.0.0.1:8000/admin/ to access admin panel")
    print("4. API endpoints will be available at http://127.0.0.1:8000/api/")
    
    # Ask if user wants to start the server
    print("\n🚀 Would you like to start the development server now? (y/n): ", end="")
    if input().lower().startswith('y'):
        print("\n🌐 Starting Django development server...")
        print("Press Ctrl+C to stop the server")
        try:
            subprocess.run(f'{python_cmd} manage.py runserver', shell=True)
        except KeyboardInterrupt:
            print("\n👋 Server stopped. Goodbye!")

if __name__ == '__main__':
    main()