# Next.js 15 + Supabase Authentication Boilerplate

A modern, production-ready authentication boilerplate built with Next.js 15, Supabase, and Shadcn UI.

## ✨ Features

- 🔐 **Secure Authentication** - Email/password and Google OAuth
- 🛡️ **Protected Routes** - Middleware-based route protection
- 🎨 **Modern UI** - Beautiful components with Shadcn UI
- 📱 **Responsive Design** - Mobile-first approach
- 🚀 **Performance** - Built with Next.js 15 and React 19
- 🗄️ **Database** - PostgreSQL with Supabase
- 🔄 **Real-time** - Real-time user state management
- 📧 **Email Ready** - Resend integration for notifications

## 🛠️ Tech Stack

- **Framework**: Next.js 15 with App Router
- **Authentication**: Supabase Auth
- **Database**: PostgreSQL (Supabase)
- **UI Components**: Shadcn UI + Tailwind CSS
- **State Management**: React Context + Hooks
- **Email**: Resend (ready to integrate)

## 🚀 Quick Start

### 1. Clone and Install

```bash
git clone <your-repo-url>
cd nextjs16-supabaseauth
npm install
```

### 2. Environment Setup

Copy the environment variables:

```bash
cp .env.example .env.local
```

Update `.env.local` with your Supabase credentials:

```env
NEXT_PUBLIC_SUPABASE_URL=your-project-url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
RESEND_API_KEY=your-resend-api-key  # Optional
```

### 3. Database Setup

Run the SQL migrations in your Supabase SQL editor:

1. `supabase/migrations/001_create_profiles_table.sql`
2. `supabase/migrations/002_create_sessions_table.sql`
3. `supabase/migrations/003_auth_configuration.sql`

### 4. OAuth Configuration

1. Go to your Supabase dashboard
2. Navigate to Authentication > Settings > Auth Providers
3. Enable Google provider
4. Add your Google OAuth credentials:
   - Client ID
   - Client Secret
   - Redirect URL: `http://localhost:3000/auth/callback`

### 5. Run Development Server

```bash
npm run dev
```

Visit `http://localhost:3000` to see your application!

## 📁 Project Structure

```
├── app/
│   ├── (protected)/           # Protected routes
│   │   └── dahboard/         # User dashboard
│   ├── auth/
│   │   └── callback/         # OAuth callback handler
│   ├── login/                # Login page
│   ├── signup/               # Signup page
│   ├── layout.tsx            # Root layout with providers
│   └── page.tsx              # Landing page
├── components/
│   ├── ui/                   # Shadcn UI components
│   ├── login-form.tsx        # Login form component
│   ├── signup-form.tsx       # Signup form component
│   ├── navigation.tsx        # Navigation with auth state
│   └── profile-card.tsx      # User profile display
├── lib/
│   ├── supabase/            # Supabase client configurations
│   ├── auth.ts              # Authentication utilities
│   ├── auth-provider.tsx    # React context for auth
│   └── utils.ts             # Utility functions
├── supabase/
│   └── migrations/          # Database migration files
└── middleware.ts            # Route protection middleware
```

## 🔐 Authentication Flow

### Sign Up Process
1. User fills signup form or uses Google OAuth
2. Email confirmation sent (if email signup)
3. Profile automatically created via database trigger
4. User redirected to dashboard

### Sign In Process
1. User provides credentials or uses Google OAuth
2. Supabase validates authentication
3. Middleware checks protected routes
4. User session managed via React context

### Route Protection
- All routes under `/(protected)` are automatically protected
- Unauthenticated users redirected to login
- Authenticated users redirected away from auth pages

## 🗄️ Database Schema

### Profiles Table
- Extends Supabase's built-in `auth.users`
- Stores additional user information
- Automatically created via triggers
- Row Level Security (RLS) enabled

### Sessions Table (Optional)
- Tracks user login sessions
- Useful for analytics and security
- Can be extended for device management

## 🎨 UI Components

Built with Shadcn UI components:
- `Avatar` - User profile pictures with fallbacks
- `Button` - Consistent button styling
- `Card` - Content containers
- `Form` - Form components with validation
- `Input` - Form inputs
- `DropdownMenu` - User menu
- `Badge` - Status indicators
- `Sonner` - Toast notifications

## 🚀 Deployment

### Vercel Deployment

1. Connect your GitHub repository to Vercel
2. Add environment variables in Vercel dashboard
3. Update OAuth redirect URLs to production domain
4. Deploy!

### Environment Variables for Production

```env
NEXT_PUBLIC_SUPABASE_URL=your-production-url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-production-anon-key
RESEND_API_KEY=your-resend-api-key
```

## 🔧 Customization

### Adding New OAuth Providers

1. Enable provider in Supabase dashboard
2. Update OAuth buttons in login/signup forms
3. Add provider configuration to auth callbacks

### Extending User Profiles

1. Add columns to `profiles` table
2. Update TypeScript interfaces in `lib/auth.ts`
3. Modify profile forms and display components

### Custom Email Templates

1. Configure Resend API key
2. Create email templates in `lib/emails/`
3. Update auth flow to send custom emails

## 📚 API Reference

### Auth Context

```tsx
const { user, profile, loading, signOut } = useAuth()
```

### Server-side Auth

```tsx
import { getCurrentUser, getCurrentUserProfile } from '@/lib/auth-server'

const user = await getCurrentUser()
const profile = await getCurrentUserProfile()
```

### Supabase Clients

```tsx
import { createClient } from '@/lib/supabase/client'      // Client-side
import { createClient } from '@/lib/supabase/server'      // Server-side  
import { createClient } from '@/lib/supabase/middleware'  // Middleware
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

- Check the [Supabase Documentation](https://supabase.com/docs)
- Visit [Shadcn UI Documentation](https://ui.shadcn.com)
- Read [Next.js Documentation](https://nextjs.org/docs)

---

Built with ❤️ by developers, for developers.
