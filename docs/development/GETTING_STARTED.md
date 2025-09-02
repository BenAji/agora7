# Getting Started with AGORA Development

## 🎯 Prerequisites

Before you begin development, ensure you have the following installed:

- **Node.js 18+** with npm 10+
- **Docker Desktop** (for Supabase local development)
- **Git** for version control
- **VS Code** or **Cursor AI** (recommended IDE)

## 🚀 Initial Setup

### 1. Clone and Install

```bash
# Clone the repository
git clone <repository-url>
cd agora-investment-platform

# Install all dependencies
npm install

# Verify installation
npm run --workspaces run setup
```

### 2. Environment Configuration

```bash
# Copy environment templates
cp .env.example .env.local
cp frontend/.env.local.example frontend/.env.local
cp backend/.env.example backend/.env

# Edit environment files with your values
```

### 3. Start Supabase Local Development

```bash
# Initialize Supabase (if not already done)
npx supabase init

# Start local Supabase stack
npx supabase start

# Note the output URLs and keys for your .env files
```

### 4. Database Setup

```bash
# Apply existing migrations
npx supabase db reset

# Verify database is running
npx supabase status
```

## 💻 Development Workflow

### Daily Development

```bash
# Start all development servers
npm run dev

# OR start individually
npm run dev:frontend   # React development server
npm run dev:backend    # Supabase services (if not already running)
```

### Working with the Database

```bash
# Create a new migration
npx supabase migration new your_migration_name

# Apply migrations to local database
npx supabase db reset

# Generate TypeScript types from database
npx supabase gen types typescript --local > shared/types/database.ts
```

### Code Quality

```bash
# Lint all code
npm run lint

# Format all code
npm run format

# Type check
npx tsc --noEmit

# Run tests
npm test
```

## 🏗️ Project Structure Deep Dive

### Frontend (`/frontend`)

- React application with TypeScript
- Uses Vite for development and building
- TailwindCSS for styling
- React Query for data fetching

### Backend (`/backend`)

- Supabase configuration and migrations
- Edge Functions for custom server-side logic
- Database schema and seed data

### Shared (`/shared`)

- Common TypeScript types and interfaces
- Utility functions used across frontend and backend
- Constants and configuration

## 🔧 Available Commands

### Root Level Commands

```bash
npm run dev              # Start all development servers
npm run build            # Build all workspaces
npm run test             # Run all tests
npm run lint             # Lint all code
npm run format           # Format all code
npm run supabase         # Shortcut for npx supabase
```

### Workspace-Specific Commands

```bash
# Frontend
npm run dev --workspace=frontend
npm run build --workspace=frontend
npm run test --workspace=frontend

# Backend
npm run dev --workspace=backend
npm run type-check --workspace=backend

# Shared
npm run build --workspace=shared
npm run type-check --workspace=shared
```

## 🐛 Troubleshooting

### Common Issues

1. **Supabase won't start**

   ```bash
   # Check Docker is running
   docker --version

   # Stop and restart Supabase
   npx supabase stop
   npx supabase start
   ```

2. **TypeScript errors**

   ```bash
   # Clear TypeScript cache
   rm -rf node_modules/.cache

   # Reinstall dependencies
   npm install

   # Generate fresh types
   npx supabase gen types typescript --local > shared/types/database.ts
   ```

3. **Port conflicts**

   ```bash
   # Check what's running on common ports
   netstat -an | grep :3000
   netstat -an | grep :54321

   # Kill conflicting processes or change ports in config
   ```

### Getting Help

- Check the [Architecture documentation](./ARCHITECTURE.md)
- Review [Troubleshooting guide](./TROUBLESHOOTING.md)
- Look at existing code for patterns and examples
- Check the Supabase documentation
- Review React and TypeScript best practices

## 📈 Next Steps

Once you have the development environment running:

1. **Explore the codebase** - Start with the shared types to understand the data models
2. **Review the database schema** - Check the migrations in `backend/supabase/migrations/`
3. **Understand the API** - Look at the Edge Functions in `backend/supabase/functions/`
4. **Try making changes** - Start with small UI updates in the frontend
5. **Write tests** - Add tests for any new functionality you build

Happy coding! 🚀
