# Tolgee Docker-Free Setup Guide

This guide walks you through setting up Tolgee for local development without Docker.

## Prerequisites

1. **Java 21** (Required)
   - Check current version: `java -version`
   - If not Java 21, install it:
     ```bash
     # macOS
     brew install openjdk@21
     export PATH="/opt/homebrew/opt/openjdk@21/bin:$PATH"
     
     # Ubuntu/Debian
     sudo apt update && sudo apt install openjdk-21-jdk
     
     # Fedora/RHEL
     sudo dnf install java-21-openjdk-devel
     ```

2. **PostgreSQL 12+** (Required)
   - Install PostgreSQL:
     ```bash
     # macOS
     brew install postgresql
     brew services start postgresql
     
     # Ubuntu/Debian
     sudo apt update && sudo apt install postgresql postgresql-contrib
     sudo systemctl start postgresql
     
     # Fedora/RHEL
     sudo dnf install postgresql-server postgresql-contrib
     sudo postgresql-setup --initdb
     sudo systemctl start postgresql
     ```

3. **Node.js 18+** (Required for frontend)
   - Install Node.js from https://nodejs.org/ or use a version manager like nvm

## Step-by-Step Setup

### Step 1: Verify Java Version
```bash
./check-java.sh
```
If Java 21 is not installed, follow the instructions provided by the script.

### Step 2: Setup PostgreSQL Database
```bash
./setup-local-postgres.sh
```
This script will:
- Check if PostgreSQL is running
- Create the `tolgee` database
- Create the `tolgee` user with appropriate permissions
- Set up the database schema
- Test the connection

### Step 3: Build the Backend
```bash
# Build the backend JAR
./gradlew bootJar --no-daemon

# Or build everything
./gradlew build --no-daemon
```

### Step 4: Run the Application

#### Option A: Use the automated script
```bash
./run-local.sh
```
This will:
- Check prerequisites
- Start the backend server
- Install frontend dependencies
- Start the frontend development server
- Open the application in your browser

#### Option B: Manual startup
1. **Start Backend**:
   ```bash
   ./gradlew server-app:bootRun --args='--spring.profiles.active=local'
   ```

2. **Start Frontend** (in a new terminal):
   ```bash
   cd webapp
   npm ci
   npm run start
   ```

### Step 5: Access the Application
- Frontend: http://localhost:3000
- Backend API: http://localhost:8080
- Health Check: http://localhost:8080/actuator/health

## Configuration Details

### Database Configuration
- **Host**: localhost:5432
- **Database**: tolgee
- **Username**: tolgee
- **Password**: tolgee
- **Profile**: local

### Application Configuration
The `application-local.yaml` file contains:
- PostgreSQL connection settings
- Disabled authentication (for development)
- Local file storage configuration
- Development-friendly settings

## Troubleshooting

### PostgreSQL Issues
1. **Service not running**:
   ```bash
   # macOS
   brew services start postgresql
   
   # Linux
   sudo systemctl start postgresql
   ```

2. **Authentication failed**:
   - Check PostgreSQL logs: `/usr/local/var/log/postgresql.log` (macOS) or `/var/log/postgresql/` (Linux)
   - Reset PostgreSQL password if needed

### Java Issues
1. **Wrong Java version**:
   - Use the provided `check-java.sh` script
   - Install Java 21 using the instructions above

2. **Gradle build fails**:
   - Clear Gradle cache: `rm -rf ~/.gradle/caches`
   - Use `--no-daemon` flag
   - Check for Java version compatibility

### Port Conflicts
If ports 3000 or 8080 are already in use:
- Frontend: Set `PORT=3001` before running `npm run start`
- Backend: Add `--server.port=8081` to the bootRun arguments

## Development Workflow

### Making Changes
1. **Backend changes**: Restart the backend server
2. **Frontend changes**: Hot reload is enabled, changes appear automatically
3. **Database changes**: Use `./gradlew diffChangeLog` to generate migrations

### Testing
1. **Backend tests**: `./gradlew test`
2. **Frontend tests**: `cd webapp && npm test`
3. **E2E tests**: `./gradlew runE2e` (requires running backend)

## Migration from Docker

If you were previously using Docker and want to migrate your data:

1. **Export Docker data** (if you have existing data):
   ```bash
   # From your old Docker setup
   docker exec -t tolgee-postgres pg_dump -U postgres tolgee > backup.sql
   ```

2. **Import to local PostgreSQL**:
   ```bash
   psql -h localhost -U postgres -d tolgee -f backup.sql
   ```

## Next Steps

- Read the main [README.md](README.md) for project overview
- Check [DEVELOPMENT.md](DEVELOPMENT.md) for development guidelines
- Review [RUNNING_WITHOUT_DOCKER.md](RUNNING_WITHOUT_DOCKER.md) for detailed configuration options

## Support

If you encounter issues:
1. Check the troubleshooting section above
2. Review the logs in the terminal
3. Ensure all prerequisites are installed correctly
4. Check the main documentation for additional help