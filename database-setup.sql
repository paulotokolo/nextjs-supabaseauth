-- =============================================
-- Complete Authentication Database Schema
-- =============================================
-- This file contains all the necessary database setup for the 
-- Next.js + Supabase authentication boilerplate
-- 
-- Run this entire file in your Supabase SQL editor
-- =============================================

-- =============================================
-- Extensions
-- =============================================
-- Enable necessary PostgreSQL extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- =============================================
-- User Profiles Table
-- =============================================
-- This table extends the built-in auth.users table
-- It stores additional user information for our application
CREATE TABLE IF NOT EXISTS public.profiles (
  -- Primary key references auth.users
  id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  
  -- Basic user information
  email TEXT UNIQUE NOT NULL,
  full_name TEXT,
  avatar_url TEXT,
  
  -- Membership tracking
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL,
  last_active_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL,
  
  -- Profile status
  is_active BOOLEAN DEFAULT TRUE NOT NULL,
  
  -- OAuth provider information
  provider TEXT DEFAULT 'email' NOT NULL, -- 'email', 'google', 'spotify', etc.
  provider_id TEXT,
  
  -- User preferences (JSON storage for flexibility)
  preferences JSONB DEFAULT '{}' NOT NULL,
  
  -- Additional metadata
  metadata JSONB DEFAULT '{}' NOT NULL
);

-- =============================================
-- User Sessions Tracking Table (Optional)
-- =============================================
-- This table tracks user login sessions for analytics
-- and security purposes
CREATE TABLE IF NOT EXISTS public.user_sessions (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  
  -- Session information
  session_start TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL,
  session_end TIMESTAMP WITH TIME ZONE,
  
  -- Device and location info
  ip_address INET,
  user_agent TEXT,
  device_info JSONB DEFAULT '{}',
  location_info JSONB DEFAULT '{}',
  
  -- Session status
  is_active BOOLEAN DEFAULT TRUE NOT NULL,
  
  -- Timestamps
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL
);

-- =============================================
-- User Activity Log Table (Optional)
-- =============================================
-- This table tracks user activities for audit purposes
CREATE TABLE IF NOT EXISTS public.user_activity_log (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  
  -- Activity details
  activity_type TEXT NOT NULL, -- 'login', 'logout', 'profile_update', 'password_change', etc.
  activity_description TEXT,
  
  -- Context information
  ip_address INET,
  user_agent TEXT,
  metadata JSONB DEFAULT '{}',
  
  -- Timestamp
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL
);

-- =============================================
-- Row Level Security (RLS) Policies
-- =============================================

-- Enable RLS on all tables
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_activity_log ENABLE ROW LEVEL SECURITY;

-- Profiles table policies
CREATE POLICY "Users can view own profile" 
ON public.profiles 
FOR SELECT 
USING (auth.uid() = id);

CREATE POLICY "Users can update own profile" 
ON public.profiles 
FOR UPDATE 
USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile" 
ON public.profiles 
FOR INSERT 
WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can delete own profile" 
ON public.profiles 
FOR DELETE 
USING (auth.uid() = id);

-- User sessions table policies
CREATE POLICY "Users can view own sessions" 
ON public.user_sessions 
FOR SELECT 
USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own sessions" 
ON public.user_sessions 
FOR INSERT 
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own sessions" 
ON public.user_sessions 
FOR UPDATE 
USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own sessions" 
ON public.user_sessions 
FOR DELETE 
USING (auth.uid() = user_id);

-- User activity log policies
CREATE POLICY "Users can view own activity" 
ON public.user_activity_log 
FOR SELECT 
USING (auth.uid() = user_id);

CREATE POLICY "System can insert activity logs" 
ON public.user_activity_log 
FOR INSERT 
WITH CHECK (true); -- Allow system to log activities

-- =============================================
-- Database Indexes for Performance
-- =============================================

-- Profiles table indexes
CREATE INDEX IF NOT EXISTS profiles_email_idx ON public.profiles(email);
CREATE INDEX IF NOT EXISTS profiles_created_at_idx ON public.profiles(created_at);
CREATE INDEX IF NOT EXISTS profiles_last_active_idx ON public.profiles(last_active_at);
CREATE INDEX IF NOT EXISTS profiles_provider_idx ON public.profiles(provider);
CREATE INDEX IF NOT EXISTS profiles_is_active_idx ON public.profiles(is_active);

-- User sessions table indexes
CREATE INDEX IF NOT EXISTS user_sessions_user_id_idx ON public.user_sessions(user_id);
CREATE INDEX IF NOT EXISTS user_sessions_active_idx ON public.user_sessions(is_active, session_start);
CREATE INDEX IF NOT EXISTS user_sessions_created_at_idx ON public.user_sessions(created_at);

-- User activity log indexes
CREATE INDEX IF NOT EXISTS user_activity_log_user_id_idx ON public.user_activity_log(user_id);
CREATE INDEX IF NOT EXISTS user_activity_log_activity_type_idx ON public.user_activity_log(activity_type);
CREATE INDEX IF NOT EXISTS user_activity_log_created_at_idx ON public.user_activity_log(created_at);

-- =============================================
-- Database Functions
-- =============================================

-- Function to automatically create a profile when a user signs up
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER 
LANGUAGE plpgsql 
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  user_provider TEXT;
BEGIN
  -- Determine the provider from app metadata
  user_provider := COALESCE(NEW.raw_app_meta_data->>'provider', 'email');
  
  -- Insert new profile
  INSERT INTO public.profiles (
    id, 
    email, 
    full_name, 
    avatar_url, 
    provider,
    provider_id,
    metadata
  ) VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.raw_user_meta_data->>'name'),
    NEW.raw_user_meta_data->>'avatar_url',
    user_provider,
    NEW.raw_user_meta_data->>'provider_id',
    NEW.raw_user_meta_data
  );
  
  -- Log the user registration activity
  INSERT INTO public.user_activity_log (
    user_id,
    activity_type,
    activity_description,
    metadata
  ) VALUES (
    NEW.id,
    'user_registered',
    'User account created via ' || user_provider,
    jsonb_build_object(
      'provider', user_provider,
      'email', NEW.email,
      'confirmed_at', NEW.confirmed_at
    )
  );
  
  RETURN NEW;
END;
$$;

-- Function to update the updated_at timestamp
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER 
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

-- Function to update last_active_at when user performs actions
CREATE OR REPLACE FUNCTION public.update_last_active(user_uuid UUID)
RETURNS void
LANGUAGE plpgsql 
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  UPDATE public.profiles 
  SET last_active_at = NOW() 
  WHERE id = user_uuid;
END;
$$;

-- Function to log user activity
CREATE OR REPLACE FUNCTION public.log_user_activity(
  user_uuid UUID,
  activity_type_param TEXT,
  activity_description_param TEXT DEFAULT NULL,
  ip_address_param INET DEFAULT NULL,
  user_agent_param TEXT DEFAULT NULL,
  metadata_param JSONB DEFAULT '{}'
)
RETURNS void
LANGUAGE plpgsql 
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.user_activity_log (
    user_id,
    activity_type,
    activity_description,
    ip_address,
    user_agent,
    metadata
  ) VALUES (
    user_uuid,
    activity_type_param,
    activity_description_param,
    ip_address_param,
    user_agent_param,
    metadata_param
  );
END;
$$;

-- Function to create or update user session
CREATE OR REPLACE FUNCTION public.manage_user_session(
  user_uuid UUID,
  ip_address_param INET DEFAULT NULL,
  user_agent_param TEXT DEFAULT NULL,
  device_info_param JSONB DEFAULT '{}',
  location_info_param JSONB DEFAULT '{}'
)
RETURNS UUID
LANGUAGE plpgsql 
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  session_id UUID;
BEGIN
  -- End any existing active sessions for this user
  UPDATE public.user_sessions 
  SET 
    is_active = FALSE,
    session_end = NOW(),
    updated_at = NOW()
  WHERE user_id = user_uuid AND is_active = TRUE;
  
  -- Create new session
  INSERT INTO public.user_sessions (
    user_id,
    ip_address,
    user_agent,
    device_info,
    location_info
  ) VALUES (
    user_uuid,
    ip_address_param,
    user_agent_param,
    device_info_param,
    location_info_param
  ) RETURNING id INTO session_id;
  
  -- Update last active
  PERFORM public.update_last_active(user_uuid);
  
  -- Log the login activity
  PERFORM public.log_user_activity(
    user_uuid,
    'user_login',
    'User logged in',
    ip_address_param,
    user_agent_param,
    jsonb_build_object('session_id', session_id)
  );
  
  RETURN session_id;
END;
$$;

-- Function to end user session
CREATE OR REPLACE FUNCTION public.end_user_session(user_uuid UUID)
RETURNS void
LANGUAGE plpgsql 
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  -- End active sessions
  UPDATE public.user_sessions 
  SET 
    is_active = FALSE,
    session_end = NOW(),
    updated_at = NOW()
  WHERE user_id = user_uuid AND is_active = TRUE;
  
  -- Log the logout activity
  PERFORM public.log_user_activity(
    user_uuid,
    'user_logout',
    'User logged out'
  );
END;
$$;

-- Function to clean up old sessions (call this periodically)
CREATE OR REPLACE FUNCTION public.cleanup_old_sessions(days_old INTEGER DEFAULT 30)
RETURNS INTEGER
LANGUAGE plpgsql 
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  deleted_count INTEGER;
BEGIN
  DELETE FROM public.user_sessions 
  WHERE created_at < NOW() - INTERVAL '1 day' * days_old;
  
  GET DIAGNOSTICS deleted_count = ROW_COUNT;
  RETURN deleted_count;
END;
$$;

-- =============================================
-- Database Triggers
-- =============================================

-- Trigger to call handle_new_user when a user is created
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Trigger to automatically update updated_at on profiles
DROP TRIGGER IF EXISTS on_profiles_updated ON public.profiles;
CREATE TRIGGER on_profiles_updated
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- Trigger to automatically update updated_at on user_sessions
DROP TRIGGER IF EXISTS on_user_sessions_updated ON public.user_sessions;
CREATE TRIGGER on_user_sessions_updated
  BEFORE UPDATE ON public.user_sessions
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- =============================================
-- Grant Permissions
-- =============================================

-- Grant usage on the schema
GRANT USAGE ON SCHEMA public TO anon, authenticated;

-- Grant permissions on tables
GRANT ALL ON public.profiles TO authenticated;
GRANT SELECT ON public.profiles TO anon;

GRANT ALL ON public.user_sessions TO authenticated;
GRANT ALL ON public.user_activity_log TO authenticated;

-- Grant execute permissions on functions
GRANT EXECUTE ON FUNCTION public.update_last_active(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.log_user_activity(UUID, TEXT, TEXT, INET, TEXT, JSONB) TO authenticated;
GRANT EXECUTE ON FUNCTION public.manage_user_session(UUID, INET, TEXT, JSONB, JSONB) TO authenticated;
GRANT EXECUTE ON FUNCTION public.end_user_session(UUID) TO authenticated;

-- =============================================
-- Views for Common Queries (Optional)
-- =============================================

-- View for user profile with activity summary
CREATE OR REPLACE VIEW public.user_profile_summary AS
SELECT 
  p.*,
  (
    SELECT COUNT(*) 
    FROM public.user_sessions s 
    WHERE s.user_id = p.id
  ) as total_sessions,
  (
    SELECT MAX(session_start) 
    FROM public.user_sessions s 
    WHERE s.user_id = p.id AND s.is_active = false
  ) as last_login,
  (
    SELECT COUNT(*) 
    FROM public.user_activity_log a 
    WHERE a.user_id = p.id AND a.created_at > NOW() - INTERVAL '30 days'
  ) as activities_last_30_days
FROM public.profiles p;

-- Grant access to the view
GRANT SELECT ON public.user_profile_summary TO authenticated;

-- =============================================
-- Sample Data Functions (Development Only)
-- =============================================

-- Function to create sample user data (remove in production)
CREATE OR REPLACE FUNCTION public.create_sample_activity(user_uuid UUID)
RETURNS void
LANGUAGE plpgsql 
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  -- Only run if in development
  IF current_setting('app.environment', true) = 'development' THEN
    INSERT INTO public.user_activity_log (user_id, activity_type, activity_description)
    VALUES
      (user_uuid, 'profile_view', 'User viewed their profile'),
      (user_uuid, 'settings_update', 'User updated their settings'),
      (user_uuid, 'dashboard_access', 'User accessed dashboard');
  END IF;
END;
$$;

-- =============================================
-- Database Comments for Documentation
-- =============================================

COMMENT ON TABLE public.profiles IS 'User profiles extending auth.users with additional application-specific data';
COMMENT ON TABLE public.user_sessions IS 'Tracks user login sessions for security and analytics';
COMMENT ON TABLE public.user_activity_log IS 'Logs user activities for audit and analytics purposes';

COMMENT ON COLUMN public.profiles.provider IS 'Authentication provider: email, google, spotify, etc.';
COMMENT ON COLUMN public.profiles.preferences IS 'User preferences stored as JSON';
COMMENT ON COLUMN public.profiles.metadata IS 'Additional metadata from OAuth providers';

COMMENT ON FUNCTION public.handle_new_user() IS 'Automatically creates profile when user registers';
COMMENT ON FUNCTION public.update_last_active(UUID) IS 'Updates user last active timestamp';
COMMENT ON FUNCTION public.log_user_activity(UUID, TEXT, TEXT, INET, TEXT, JSONB) IS 'Logs user activity for audit purposes';
COMMENT ON FUNCTION public.manage_user_session(UUID, INET, TEXT, JSONB, JSONB) IS 'Creates/manages user login sessions';

-- =============================================
-- Completion Message
-- =============================================

DO $$
BEGIN
  RAISE NOTICE 'Authentication database schema setup completed successfully!';
  RAISE NOTICE 'Tables created: profiles, user_sessions, user_activity_log';
  RAISE NOTICE 'Functions created: handle_new_user, update_last_active, log_user_activity, manage_user_session';
  RAISE NOTICE 'Triggers created: on_auth_user_created, on_profiles_updated, on_user_sessions_updated';
  RAISE NOTICE 'RLS policies enabled for all tables';
  RAISE NOTICE 'Ready for Next.js + Supabase authentication!';
END $$;