import { createClient } from '@/lib/supabase/server'
import { User } from '@supabase/supabase-js'
import { Profile } from '@/lib/auth'

/**
 * Server-side authentication utilities
 * These functions can only be used in server components, API routes, and middleware
 */

/**
 * Gets the current authenticated user from the server
 * Returns null if no user is authenticated
 */
export async function getCurrentUser(): Promise<User | null> {
  try {
    const supabase = await createClient()
    const {
      data: { user },
      error,
    } = await supabase.auth.getUser()

    if (error) {
      console.error('Error fetching user:', error)
      return null
    }

    return user
  } catch (error) {
    console.error('Error in getCurrentUser:', error)
    return null
  }
}

/**
 * Gets the current user's profile from the database
 * Returns null if no profile exists or user is not authenticated
 */
export async function getCurrentUserProfile(): Promise<Profile | null> {
  try {
    const user = await getCurrentUser()
    if (!user) return null

    const supabase = await createClient()
    const { data: profile, error } = await supabase
      .from('profiles')
      .select('*')
      .eq('id', user.id)
      .single()

    if (error) {
      console.error('Error fetching profile:', error)
      return null
    }

    return profile as Profile
  } catch (error) {
    console.error('Error in getCurrentUserProfile:', error)
    return null
  }
}

/**
 * Updates the user's last active timestamp
 * This should be called on important user actions
 */
export async function updateLastActive(): Promise<void> {
  try {
    const user = await getCurrentUser()
    if (!user) return

    const supabase = await createClient()
    await supabase
      .from('profiles')
      .update({ last_active_at: new Date().toISOString() })
      .eq('id', user.id)
  } catch (error) {
    console.error('Error updating last active:', error)
  }
}

/**
 * Creates or updates a user profile
 * This is typically called after OAuth sign in
 */
export async function upsertUserProfile(
  userId: string,
  data: Partial<Profile>
): Promise<Profile | null> {
  try {
    const supabase = await createClient()
    const { data: profile, error } = await supabase
      .from('profiles')
      .upsert({
        id: userId,
        ...data,
        updated_at: new Date().toISOString(),
      })
      .select()
      .single()

    if (error) {
      console.error('Error upserting profile:', error)
      return null
    }

    return profile as Profile
  } catch (error) {
    console.error('Error in upsertUserProfile:', error)
    return null
  }
}