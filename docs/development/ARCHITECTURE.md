# AGORA Platform Architecture

## 🏛️ High-Level Architecture

AGORA follows a modern, cloud-native architecture designed for scalability, maintainability, and developer productivity.

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Frontend      │    │   Backend       │    │   External      │
│   (React)       │    │   (Supabase)    │    │   Services      │
├─────────────────┤    ├─────────────────┤    ├─────────────────┤
│ • React App     │◄──►│ • PostgreSQL    │    │ • Microsoft SSO │
│ • TypeScript    │    │ • Edge Functions│◄──►│ • Stripe        │
│ • Vite          │    │ • Real-time     │    │ • Email Service │
│ • TailwindCSS   │    │ • Auth          │    │ • Office 365    │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## 📁 Monorepo Structure

### Why Monorepo?

- **Shared Code**: Common types and utilities across frontend/backend
- **Consistent Tooling**: Unified linting, formatting, and build processes
- **Atomic Changes**: Make changes across multiple packages in single commits
- **Simplified Dependencies**: Manage all dependencies from root level

### Workspace Organization

```
agora-investment-platform/
├── frontend/          # React application
├── backend/           # Supabase configuration
├── shared/            # Shared utilities and types
├── docs/              # Documentation
└── tools/             # Development tools
```

## 🎨 Frontend Architecture

### Technology Stack

- **React 18+**: Latest React with concurrent features
- **TypeScript**: Type safety and developer experience
- **Vite**: Fast development and optimized builds
- **TailwindCSS**: Utility-first CSS framework
- **React Query**: Server state management
- **React Router**: Client-side routing
- **React Hook Form**: Form management
- **Zustand**: Client state management

### Component Architecture

```
src/
├── components/        # Reusable UI components
│   ├── ui/           # Basic UI primitives
│   ├── forms/        # Form components
│   └── layout/       # Layout components
├── pages/            # Page-level components
├── hooks/            # Custom React hooks
├── services/         # API service functions
├── stores/           # Global state stores
├── utils/            # Utility functions
└── types/            # Frontend-specific types
```

### State Management Strategy

- **Server State**: React Query for API data
- **Client State**: Zustand for UI state
- **Form State**: React Hook Form for forms
- **URL State**: React Router for navigation state

## 🗄️ Backend Architecture

### Supabase Stack

- **PostgreSQL**: Primary database with Row Level Security
- **Edge Functions**: Serverless functions for custom logic
- **Real-time**: WebSocket connections for live updates
- **Auth**: Built-in authentication with Microsoft SSO
- **Storage**: File storage for documents and images

### Database Design Principles

- **Row Level Security (RLS)**: Fine-grained access control
- **Normalized Schema**: Proper relational design
- **Audit Trails**: Track data changes
- **Soft Deletes**: Preserve data integrity
- **Indexing Strategy**: Optimized for common queries

### Key Database Tables

```sql
-- Core entities
users              # User accounts and profiles
companies           # Public companies
events              # Company events (earnings, conferences)
subscriptions       # User GICS sector subscriptions
event_responses     # User responses to events
payments            # Payment history

-- Supporting tables
gics_sectors        # GICS classification system
notifications       # In-app notifications
audit_logs          # Change tracking
```

## 🔒 Security Architecture

### Authentication Flow

1. **Microsoft SSO**: Primary authentication method
2. **JWT Tokens**: Secure session management
3. **Refresh Tokens**: Automatic token renewal
4. **Role-based Access**: Investment Analyst vs Executive Assistant

### Authorization Strategy

- **Row Level Security**: Database-level access control
- **API Policies**: Endpoint-level permissions
- **Frontend Guards**: UI-level access control
- **Audit Logging**: Track all user actions

### Data Protection

- **Encryption at Rest**: Database encryption
- **Encryption in Transit**: HTTPS/WSS only
- **Input Validation**: Sanitize all user inputs
- **Rate Limiting**: Prevent abuse
- **CORS Configuration**: Restrict cross-origin requests

## 🔄 Real-time Architecture

### WebSocket Implementation

- **Supabase Real-time**: Built-in WebSocket support
- **Event Streaming**: Live event updates
- **Presence**: User online status
- **Selective Subscriptions**: Only relevant data updates

### Real-time Features

- **Event Updates**: Live calendar changes
- **New Events**: Instant notifications
- **User Responses**: Real-time RSVP updates
- **System Notifications**: Important alerts

## 💳 Payment Architecture

### Stripe Integration

- **Subscription Management**: Recurring payments
- **Webhook Handling**: Event processing
- **Payment Methods**: Credit cards, bank transfers
- **Invoice Generation**: Automated billing

### Payment Flow

1. User selects GICS sector subscription
2. Frontend creates Stripe checkout session
3. User completes payment with Stripe
4. Webhook updates subscription status
5. User gains access to sector events

## 📱 Office Add-in Architecture

### Microsoft Office Integration

- **Outlook Add-in**: Calendar synchronization
- **Manifest Configuration**: Office app settings
- **SSO Integration**: Seamless authentication
- **Calendar API**: Two-way sync with Outlook

### Add-in Features

- **Event Import**: Add company events to Outlook
- **Meeting Creation**: Schedule follow-up meetings
- **Contact Sync**: Import company contacts
- **Document Sharing**: Share event documents

## 🚀 Deployment Architecture

### Development Environment

- **Local Supabase**: Docker-based development stack
- **Hot Reloading**: Instant code changes
- **Local Database**: PostgreSQL with sample data
- **Mock Services**: External service mocking

### Production Environment

- **Supabase Cloud**: Managed backend services
- **Vercel/Netlify**: Frontend hosting
- **CDN**: Global content delivery
- **Monitoring**: Error tracking and performance monitoring

### CI/CD Pipeline

```
Feature Branch → Pull Request → Automated Tests → Review → Merge → Deploy
```

## 📊 Data Flow Architecture

### User Event Discovery Flow

1. User logs in with Microsoft SSO
2. System loads user's GICS subscriptions
3. Frontend fetches relevant events
4. Real-time updates for new events
5. User responds to events
6. Calendar integration updates

### Payment Processing Flow

1. User selects new subscription
2. Stripe checkout created
3. Payment processed
4. Webhook confirms payment
5. Database updated
6. User access granted
7. Notification sent

## 🔧 Development Architecture

### Code Quality Tools

- **TypeScript**: Type checking
- **ESLint**: Code linting
- **Prettier**: Code formatting
- **Jest**: Unit testing
- **Cypress**: E2E testing

### Development Workflow

1. **Feature Branch**: Create from develop
2. **Local Development**: Use local Supabase
3. **Testing**: Run automated tests
4. **Code Review**: Pull request review
5. **Deployment**: Automated deployment

## 📈 Scalability Considerations

### Performance Optimization

- **Database Indexing**: Optimized queries
- **Caching Strategy**: Redis for frequently accessed data
- **CDN Usage**: Static asset delivery
- **Code Splitting**: Lazy loading
- **Image Optimization**: Compressed images

### Monitoring and Observability

- **Error Tracking**: Sentry for error monitoring
- **Performance Monitoring**: Web vitals tracking
- **Database Monitoring**: Query performance
- **User Analytics**: Usage patterns
- **Uptime Monitoring**: Service availability

This architecture provides a solid foundation for building a scalable, maintainable, and secure investment platform.
