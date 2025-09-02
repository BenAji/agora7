# Troubleshooting Guide

## 🐛 Common Development Issues

### Supabase Issues

#### Supabase won't start

```bash
# Check Docker is running
docker --version

# Check port availability
netstat -an | grep :54321
netstat -an | grep :54322

# Stop and restart Supabase
npx supabase stop
npx supabase start
```

#### Database connection errors

```bash
# Reset local database
npx supabase db reset

# Check database status
npx supabase status

# Manually connect to database
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres
```

### TypeScript Issues

#### Type errors after pulling changes

```bash
# Clear TypeScript cache
rm -rf node_modules/.cache
rm -rf .next
rm -rf dist

# Reinstall dependencies
npm install

# Generate fresh types
npx supabase gen types typescript --local > shared/types/database.ts
```

#### Cannot find module errors

```bash
# Check workspace references
npm run type-check

# Verify path mappings in tsconfig.json
cat tsconfig.json | grep -A 10 "paths"
```

### Frontend Issues

#### Development server won't start

```bash
# Check port 3000 availability
lsof -i :3000
netstat -an | grep :3000

# Clear Vite cache
rm -rf node_modules/.vite
rm -rf frontend/dist

# Restart development server
npm run dev:frontend
```

#### Hot reloading not working

```bash
# Check file watching limits (Linux/Mac)
echo fs.inotify.max_user_watches=524288 | sudo tee -a /etc/sysctl.conf

# Restart development server
npm run dev:frontend
```

### Dependencies Issues

#### npm install fails

```bash
# Clear npm cache
npm cache clean --force

# Delete node_modules and package-lock.json
rm -rf node_modules package-lock.json
rm -rf frontend/node_modules frontend/package-lock.json
rm -rf backend/node_modules backend/package-lock.json
rm -rf shared/node_modules shared/package-lock.json

# Reinstall from scratch
npm install
```

#### Version conflicts

```bash
# Check for version mismatches
npm list --depth=0
npm outdated

# Update specific packages
npm update <package-name>
```

### Git Issues

#### Line ending problems (Windows)

```bash
# Configure Git line endings
git config core.autocrlf true

# Refresh repository
git rm --cached -r .
git reset --hard
```

#### Branch synchronization issues

```bash
# Fetch latest changes
git fetch origin

# Reset to remote branch
git reset --hard origin/develop
```

## 🔧 Environment Issues

### Environment Variables

#### Missing environment variables

```bash
# Check current environment
npx supabase status
cat .env.local

# Copy from template
cp .env.example .env.local
```

#### Supabase keys not working

```bash
# Get fresh keys from local instance
npx supabase status

# Or from dashboard for production
echo "Check your Supabase dashboard for API keys"
```

### Port Conflicts

#### Common ports in use

```bash
# Frontend (3000)
lsof -i :3000
kill $(lsof -t -i:3000)

# Supabase API (54321)
lsof -i :54321

# Supabase DB (54322)
lsof -i :54322

# Supabase Studio (54323)
lsof -i :54323
```

## 📊 Performance Issues

### Slow Development Server

#### Large bundle size

```bash
# Analyze bundle
npm run build
npm run analyze

# Check for duplicate dependencies
npx npm-check-duplicates
```

#### Memory issues

```bash
# Increase Node.js memory limit
export NODE_OPTIONS="--max-old-space-size=4096"

# Monitor memory usage
htop
```

### Database Performance

#### Slow queries

```sql
-- Enable query logging
ALTER SYSTEM SET log_statement = 'all';
SELECT pg_reload_conf();

-- Check slow queries
SELECT query, mean_exec_time, calls
FROM pg_stat_statements
ORDER BY mean_exec_time DESC
LIMIT 10;
```

## 🔍 Debugging Tips

### Browser DevTools

#### Network Issues

1. Open DevTools → Network tab
2. Check for failed API requests
3. Verify request headers and payloads
4. Check response status codes

#### Console Errors

1. Open DevTools → Console tab
2. Check for JavaScript errors
3. Look for network connection issues
4. Verify environment variables

### Backend Debugging

#### Supabase Logs

```bash
# View Supabase logs
npx supabase functions logs

# View specific function logs
npx supabase functions logs <function-name>
```

#### Database Debugging

```sql
-- Check active connections
SELECT * FROM pg_stat_activity;

-- Check table sizes
SELECT
  schemaname,
  tablename,
  pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) as size
FROM pg_tables
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;
```

## 🆘 Getting Help

### Before Asking for Help

1. Check this troubleshooting guide
2. Search existing GitHub issues
3. Check Supabase documentation
4. Review React/TypeScript documentation
5. Try the steps in a clean environment

### How to Report Issues

Include the following information:

1. **Environment Details**:
   - OS and version
   - Node.js version
   - npm version
   - Browser and version

2. **Error Details**:
   - Exact error message
   - Stack trace
   - Steps to reproduce
   - Expected vs actual behavior

3. **Code Context**:
   - Relevant code snippets
   - Configuration files
   - Environment variables (without secrets)

### Useful Commands for Bug Reports

```bash
# System information
node --version
npm --version
npx supabase --version
git --version

# Project information
npm list --depth=0
npx supabase status

# Error logs
npm run lint 2>&1 | tee lint-errors.log
npm run type-check 2>&1 | tee type-errors.log
```

## 📚 Additional Resources

- [Supabase Documentation](https://supabase.com/docs)
- [React Documentation](https://react.dev)
- [TypeScript Documentation](https://www.typescriptlang.org/docs)
- [Vite Documentation](https://vitejs.dev)
- [Node.js Troubleshooting](https://nodejs.org/en/docs/guides/debugging-getting-started)

Remember: Most issues can be resolved by carefully reading error messages and following the steps systematically. Don't hesitate to ask for help if you're stuck!
