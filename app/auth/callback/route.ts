import { createClient } from '@/lib/supabase/server'
import { NextRequest, NextResponse } from 'next/server'

/**
 * OAuth Callback Handler
 * 
 * This route handler processes OAuth callbacks from providers like Google.
 * It exchanges the authorization code for a session and redirects the user.
 */
export async function GET(request: NextRequest) {
  const { searchParams, origin } = new URL(request.url)
  const code = searchParams.get('code')
  const next = searchParams.get('redirect') ?? '/dahboard'

  if (code) {
    const supabase = await createClient()
    
    try {
      // Exchange the code for a session
      const { data, error } = await supabase.auth.exchangeCodeForSession(code)
      
      if (!error && data.session) {
        // OAuth login successful, redirect to intended destination
        return NextResponse.redirect(`${origin}${next}`)
      }
      
      if (error) {
        console.error('OAuth callback error:', error)
        // Redirect to login with error
        return NextResponse.redirect(`${origin}/login?error=oauth_error`)
      }
    } catch (err) {
      console.error('OAuth callback exception:', err)
      return NextResponse.redirect(`${origin}/login?error=oauth_error`)
    }
  }

  // If no code or other error, redirect to login
  return NextResponse.redirect(`${origin}/login?error=oauth_error`)
}