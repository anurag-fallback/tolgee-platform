#!/bin/bash

PG_PASSWORD="12345678"

# Tolgee Local Development Runner
# This script helps run Tolgee locally without Docker

set -e

echo "🚀 Starting Tolgee in local development mode..."

# Check Java version first
export PATH="/opt/homebrew/opt/openjdk@21/bin:$PATH"
echo "🔍 Checking Java version..."
if ! ./check-java.sh; then
    echo "❌ Java version check failed. Please install Java 21 first."
    exit 1
fi

# Check if PostgreSQL is running
echo "🔍 Checking PostgreSQL status..."
if ! pg_isready -h localhost -p 5432 -U postgres >/dev/null 2>&1; then
    echo "❌ PostgreSQL is not running on localhost:5432"
    echo "Please start PostgreSQL first:"
    echo "  - macOS: brew services start postgresql"
    echo "  - Linux: sudo systemctl start postgresql"
    echo "  - Windows: Start PostgreSQL service"
    exit 1
fi

# Check if tolgee database exists
echo "🔍 Checking tolgee database..."
if ! PGPASSWORD="$PG_PASSWORD" psql -h localhost -p 5432 -U postgres -d tolgee -c "SELECT 1;" >/dev/null 2>&1; then
    echo "❌ tolgee database does not exist"
    echo "Please run: ./setup-local-postgres.sh"
    exit 1
fi

# Build the backend if needed
echo "🔨 Building backend..."
if [ "$SKIP_BUILD" != "true" ]; then
    ./gradlew bootJar --no-daemon
fi

# Start backend in background
echo "🏃 Starting backend server..."
./gradlew server-app:bootRun --args='--spring.profiles.active=local' > backend_startup.log 2>&1 &
BACKEND_PID=$!

# Wait for backend to start
echo "⏳ Waiting for backend to start..."
sleep 60

# Check if backend is running
if ! curl -s http://localhost:8080/actuator/health >/dev/null 2>&1; then
    echo "❌ Backend failed to start"
    kill $BACKEND_PID 2>/dev/null || true
    exit 1
fi

echo "✅ Backend is running on http://localhost:8080"

# Install frontend dependencies if needed
echo "📦 Installing frontend dependencies..."
cd webapp
if [ ! -d "node_modules" ]; then
    npm ci
fi

# Start frontend in background
echo "🏃 Starting frontend development server..."
npm run start &
FRONTEND_PID=$!

cd ..

echo "✅ Frontend is starting on http://localhost:3000"
echo ""
echo "🎉 Tolgee is now running!"
echo "   Frontend: http://localhost:3000"
echo "   Backend:  http://localhost:8080"
echo ""
echo "To stop the services:"
echo "   Ctrl+C to stop this script"
echo "   Or run: kill $BACKEND_PID $FRONTEND_PID"

# Wait for interrupt
trap 'kill $BACKEND_PID $FRONTEND_PID 2>/dev/null || true; exit 0' INT TERM
wait