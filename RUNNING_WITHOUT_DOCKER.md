# Running Tolgee without Docker

This guide explains how to run Tolgee with a local PostgreSQL database instead of Docker containers.

## Prerequisites

- Java 21 or higher
- PostgreSQL 11 or higher installed locally
- Node.js 22.x (for webapp development)

## Quick Setup

1. **Set up local PostgreSQL database:**
   ```bash
   ./setup-local-postgres.sh
   ```

2. **Run the application:**
   ```bash
   ./gradlew bootRun -Dspring.profiles.active=local
   ```

3. **Access the application:**
   - Web interface: http://localhost:8080
   - API documentation: http://localhost:8080/swagger-ui.html

## Manual PostgreSQL Setup

If you prefer to set up PostgreSQL manually:

1. **Install PostgreSQL:**
   - macOS: `brew install postgresql`
   - Ubuntu/Debian: `sudo apt-get install postgresql postgresql-contrib`
   - CentOS/RHEL: `sudo yum install postgresql-server postgresql-contrib`

2. **Start PostgreSQL service:**
   - macOS: `brew services start postgresql`
   - Linux: `sudo systemctl start postgresql`

3. **Create database and user:**
   ```bash
   createdb tolgee
   createuser -s postgres
   psql -c "ALTER USER postgres WITH PASSWORD 'postgres';"
   ```

## Configuration

The local configuration is defined in `backend/app/src/main/resources/application-local.yaml`:

```yaml
spring:
  datasource:
    url: jdbc:postgresql://localhost:5432/tolgee
    username: postgres
    password: postgres

tolgee:
  postgres-autostart:
    enabled: false  # Disable automatic PostgreSQL management
```

## Running Different Components

### Backend Only
```bash
./gradlew bootRun -Dspring.profiles.active=local
```

### Backend with Webapp
```bash
# Terminal 1: Start backend
./gradlew bootRun -Dspring.profiles.active=local

# Terminal 2: Start webapp
cd webapp
npm install
npm run dev
```

### Running Tests
```bash
# Unit tests
./gradlew test

# E2E tests (requires backend running)
./gradlew runE2e
```

## Database Management

### Connect to Database
```bash
psql -h localhost -U postgres -d tolgee
```

### Reset Database
```bash
dropdb tolgee
createdb tolgee
```

### Database Migrations
Migrations are automatically applied when the application starts. To manually run migrations:
```bash
./gradlew bootRun -Dspring.profiles.active=local -Dspring.liquibase.enabled=true
```

## Troubleshooting

### PostgreSQL Connection Issues
1. Ensure PostgreSQL is running: `pg_isready`
2. Check connection: `psql -h localhost -U postgres -d tolgee`
3. Verify credentials in `application-local.yaml`

### Port Conflicts
- Default port 8080 may conflict with other applications
- Change port in configuration or use: `./gradlew bootRun -Dserver.port=8081`

### Memory Issues
For development with limited memory, you can reduce JVM heap size:
```bash
./gradlew bootRun -Dspring.profiles.active=local -Xmx1g
```

## Environment Variables

You can override configuration using environment variables:

```bash
export SPRING_DATASOURCE_URL=jdbc:postgresql://localhost:5432/tolgee
export SPRING_DATASOURCE_USERNAME=postgres
export SPRING_DATASOURCE_PASSWORD=postgres
./gradlew bootRun -Dspring.profiles.active=local
```

## Development Tips

1. **Hot Reload**: The application supports hot reload for development
2. **Debug Mode**: Add `-Ddebug=true` for verbose logging
3. **Profile-specific configs**: Create `application-local-{username}.yaml` for personal settings
4. **IDE Integration**: Import as Gradle project in IntelliJ IDEA or Eclipse

## Migration from Docker

If you were previously using Docker and want to migrate your data:

1. Export data from Docker PostgreSQL:
   ```bash
   docker exec tolgee_postgres pg_dump -U postgres postgres > backup.sql
   ```

2. Import to local PostgreSQL:
   ```bash
   psql -h localhost -U postgres -d tolgee < backup.sql
   ```