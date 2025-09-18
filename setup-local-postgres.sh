#!/bin/bash

# Local PostgreSQL Setup Script for Tolgee
# This script helps set up a local PostgreSQL database for development

set -e

echo "=== Tolgee Local PostgreSQL Setup ==="

# Check Java version first
echo "🔍 Checking Java version..."
if ! ./check-java.sh; then
    echo "❌ Java version check failed. Please install Java 21 first."
    exit 1
fi
echo

# Check if PostgreSQL is installed
if ! command -v psql &> /dev/null; then
    echo "❌ PostgreSQL is not installed. Please install PostgreSQL first:"
    echo "   - macOS: brew install postgresql"
    echo "   - Ubuntu/Debian: sudo apt-get install postgresql postgresql-contrib"
    echo "   - CentOS/RHEL: sudo yum install postgresql-server postgresql-contrib"
    exit 1
fi

echo "✅ PostgreSQL is installed"

# Check if PostgreSQL service is running
if ! pg_isready -q; then
    echo "❌ PostgreSQL service is not running. Starting it..."
    
    # Try to start PostgreSQL service
    if command -v brew &> /dev/null; then
        # macOS with Homebrew
        brew services start postgresql
    elif command -v systemctl &> /dev/null; then
        # Linux with systemd
        sudo systemctl start postgresql
    elif command -v service &> /dev/null; then
        # Linux with init.d
        sudo service postgresql start
    else
        echo "❌ Could not start PostgreSQL service automatically. Please start it manually."
        exit 1
    fi
    
    # Wait for PostgreSQL to start
    sleep 3
    
    if ! pg_isready -q; then
        echo "❌ Failed to start PostgreSQL service. Please check your PostgreSQL installation."
        exit 1
    fi
fi

echo "✅ PostgreSQL service is running"

# Create database and user
echo "Setting up Tolgee database..."

# Check if database exists
if psql -h localhost -U postgres -lqt | cut -d \| -f 1 | grep -qw tolgee; then
    echo "✅ Database 'tolgee' already exists"
else
    echo "Creating database 'tolgee'..."
    createdb -h localhost -U postgres tolgee
    echo "✅ Database 'tolgee' created"
fi

# Check if user exists
if psql -h localhost -U postgres -tAc "SELECT 1 FROM pg_roles WHERE rolname='tolgee'" | grep -q 1; then
    echo "✅ User 'tolgee' already exists"
else
    echo "Creating user 'tolgee'..."
    createuser -h localhost -U postgres -s tolgee
    echo "✅ User 'tolgee' created"
fi

# Set password for tolgee user
echo "Setting password for tolgee user..."
psql -h localhost -U postgres -c "ALTER USER tolgee PASSWORD 'tolgee';"
echo "✅ Password set for tolgee user"

# Test connection
echo "Testing database connection..."
if psql -h localhost -p 5432 -U tolgee -d tolgee -c "SELECT 1;" >/dev/null 2>&1; then
    echo "✅ Database connection successful"
else
    echo "❌ Database connection failed. Please check your PostgreSQL configuration."
    exit 1
fi

echo
echo "=== Setup Complete ==="
echo "✅ Local PostgreSQL database is ready for Tolgee development"
echo
echo "To run Tolgee with local PostgreSQL:"
echo "  ./gradlew bootRun -Dspring.profiles.active=local"
echo
echo "Database connection details:"
echo "  URL: jdbc:postgresql://localhost:5432/tolgee"
echo "  Username: postgres"
echo "  Password: postgres"
echo
echo "To stop PostgreSQL when you're done:"
echo "  brew services stop postgresql    # macOS with Homebrew"
echo "  sudo systemctl stop postgresql     # Linux with systemd"
echo "  sudo service postgresql stop       # Linux with init.d"