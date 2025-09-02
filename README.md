# AGORA Investment Platform

> **Enterprise-grade event calendar and subscription management platform for investment analysts**

## 📋 Overview

AGORA is a comprehensive investment platform that enables investment analysts to discover, subscribe to, and manage events across various GICS sectors. The platform features real-time event calendars, subscription management, payment integration, and Microsoft Outlook synchronization.

## ✨ Key Features

- 📅 **Event Calendar Management** - Interactive calendar with real-time updates
- 🏢 **Company Event Tracking** - Track earnings calls, conferences, and investor events
- 📊 **GICS Sector Subscriptions** - Subscribe to specific industry sectors
- 💳 **Payment Integration** - Secure subscription management with Stripe
- 📧 **Microsoft SSO** - Seamless authentication with Microsoft accounts
- 📱 **Office Add-in** - Native Microsoft Outlook integration
- 🔔 **Real-time Notifications** - WebSocket-powered live updates
- 👥 **Role-based Access** - Investment Analyst and Executive Assistant roles

## 🏗️ Architecture

This is a **monorepo** containing:

- **Frontend**: React + TypeScript application
- **Backend**: Supabase (PostgreSQL + Edge Functions)
- **Shared**: Common types and utilities
- **Tools**: Development scripts and configurations

## 🚀 Quick Start

### Prerequisites

- Node.js 18+
- npm 10+
- Docker (for Supabase local development)
- Git

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd agora-investment-platform

# Install dependencies
npm install

# Set up environment variables
cp .env.example .env.local
# Edit .env.local with your configuration

# Start development environment
npm run dev
```

### Development Workflow

```bash
# Start all services
npm run dev

# Start individual workspaces
npm run dev:frontend    # React development server
npm run dev:backend     # Supabase local development

# Run tests
npm test

# Lint and format
npm run lint
npm run format

# Type checking
npx tsc --noEmit
```

## 📁 Project Structure

```
agora-investment-platform/
├── frontend/              # React application
│   ├── src/
│   ├── public/
│   └── package.json
├── backend/               # Supabase backend
│   ├── supabase/
│   │   ├── migrations/    # Database migrations
│   │   └── functions/     # Edge Functions
│   ├── scripts/
│   └── types/
├── shared/                # Shared utilities
│   ├── types/            # TypeScript interfaces
│   └── constants/        # Application constants
├── docs/                  # Documentation
│   ├── development/      # Development guides
│   └── deployment/       # Deployment instructions
└── tools/                # Development tools
    ├── scripts/          # Build and utility scripts
    └── configs/          # Configuration files
```

## 🔧 Development

### Environment Setup

1. **Supabase Setup**:

   ```bash
   # Initialize Supabase project
   npx supabase init

   # Start local Supabase
   npx supabase start
   ```

2. **Frontend Development**:

   ```bash
   # Install frontend dependencies
   npm install --workspace=frontend

   # Start development server
   npm run dev:frontend
   ```

3. **Database Migrations**:

   ```bash
   # Create new migration
   npx supabase migration new <migration_name>

   # Apply migrations
   npx supabase db reset
   ```

### Testing

```bash
# Run all tests
npm test

# Run frontend tests
npm test --workspace=frontend

# Run backend tests
npm test --workspace=backend
```

### Code Quality

```bash
# Lint code
npm run lint

# Format code
npm run format

# Type check
npx tsc --noEmit
```

## 🚢 Deployment

### Production Deployment

1. **Deploy to Supabase**:

   ```bash
   # Link to production project
   npx supabase link --project-ref <project-id>

   # Deploy database changes
   npx supabase db push

   # Deploy Edge Functions
   npx supabase functions deploy
   ```

2. **Deploy Frontend**:

   ```bash
   # Build for production
   npm run build

   # Deploy to your hosting platform
   ```

### Environment Variables

Required environment variables:

```bash
# Supabase
NEXT_PUBLIC_SUPABASE_URL=your_supabase_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_supabase_anon_key

# Microsoft Authentication
MICROSOFT_CLIENT_ID=your_microsoft_client_id
MICROSOFT_CLIENT_SECRET=your_microsoft_client_secret

# Stripe (for payments)
STRIPE_PUBLISHABLE_KEY=your_stripe_publishable_key
STRIPE_SECRET_KEY=your_stripe_secret_key
```

## 📚 Documentation

- [Development Guide](./docs/development/GETTING_STARTED.md)
- [Architecture Overview](./docs/development/ARCHITECTURE.md)
- [API Documentation](./docs/development/API.md)
- [Deployment Guide](./docs/deployment/README.md)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/your-feature`
3. Make your changes
4. Run tests: `npm test`
5. Commit your changes: `git commit -m 'Add some feature'`
6. Push to the branch: `git push origin feature/your-feature`
7. Submit a pull request

### Coding Standards

- Use TypeScript for all new code
- Follow the existing code style (enforced by ESLint + Prettier)
- Write tests for new features
- Update documentation as needed

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

- 📧 Email: support@agora-platform.com
- 📚 Documentation: [docs.agora-platform.com](https://docs.agora-platform.com)
- 🐛 Bug Reports: [GitHub Issues](https://github.com/your-org/agora-investment-platform/issues)

## 📊 Tech Stack

- **Frontend**: React, TypeScript, Vite, TailwindCSS
- **Backend**: Supabase (PostgreSQL, Edge Functions)
- **Authentication**: Microsoft SSO
- **Payments**: Stripe
- **Real-time**: WebSockets
- **Deployment**: Vercel (Frontend), Supabase (Backend)
- **Development**: ESLint, Prettier, Jest, Cypress

---

**Built with ❤️ for the investment community**
