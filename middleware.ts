import { createClient } from '@/lib/supabase/middleware'
import { NextRequest, NextResponse } from 'next/server'

/**
 * Middleware for protecting routes and managing authentication
 * 
 * This middleware:
 * 1. Protects all routes under /(protected) from unauthenticated users
 * 2. Redirects unauthenticated users to the login page
 * 3. Refreshes auth tokens when needed
 * 4. Updates user's last active timestamp
 */
export async function middleware(request: NextRequest) {
  try {
    // Create Supabase client and get user
    const { supabase, response, user } = await createClient(request)
    
    // Define protected routes - any route starting with /(protected)
    const isProtectedRoute = request.nextUrl.pathname.startsWith('/dahboard') ||
                            request.nextUrl.pathname.startsWith('/(protected)')
    
    // Define auth routes (login, signup)
    const isAuthRoute = request.nextUrl.pathname.startsWith('/login') ||
                       request.nextUrl.pathname.startsWith('/signup')

    // If user is trying to access protected route without being authenticated
    if (isProtectedRoute && !user) {
      // Redirect to login page with return URL
      const redirectUrl = new URL('/login', request.url)
      redirectUrl.searchParams.set('redirect', request.nextUrl.pathname)
      return NextResponse.redirect(redirectUrl)
    }

    // If authenticated user tries to access auth pages, redirect to dashboard
    if (isAuthRoute && user) {
      return NextResponse.redirect(new URL('/dahboard', request.url))
    }

    // Update last active timestamp for authenticated users
    if (user && isProtectedRoute) {
      try {
        await supabase
          .from('profiles')
          .update({ last_active_at: new Date().toISOString() })
          .eq('id', user.id)
      } catch (error) {
        // Don't block the request if updating last active fails
        console.error('Failed to update last active:', error)
      }
    }

    return response
  } catch (error) {
    // If there's an error with the middleware, allow the request to continue
    console.error('Middleware error:', error)
    return NextResponse.next()
  }
}

/**
 * Configure which routes the middleware should run on
 */
export const config = {
  matcher: [
    /*
     * Match all request paths except for the ones starting with:
     * - _next/static (static files)
     * - _next/image (image optimization files)
     * - favicon.ico (favicon file)
     * - public folder
     */
    '/((?!_next/static|_next/image|favicon.ico|.*\\.(?:svg|png|jpg|jpeg|gif|webp)$).*)',
  ],
}