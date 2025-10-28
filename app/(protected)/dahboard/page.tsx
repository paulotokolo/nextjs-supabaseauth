import { getCurrentUserProfile } from '@/lib/auth-server'
import { ProfileCard } from '@/components/profile-card'
import { redirect } from 'next/navigation'

/**
 * Dashboard Page
 * 
 * This is a protected route that displays the user's profile information.
 * Users must be authenticated to access this page (enforced by middleware).
 */
export default async function DashboardPage() {
  // Get current user profile (this will be null if not authenticated)
  const profile = await getCurrentUserProfile()
  
  // If no profile found, redirect to login (shouldn't happen due to middleware)
  if (!profile) {
    redirect('/login')
  }

  return (
    <div className="container mx-auto px-4 py-8">
      <div className="max-w-2xl mx-auto">
        <h1 className="text-3xl font-bold mb-8">Dashboard</h1>
        
        {/* User Profile Card */}
        <ProfileCard profile={profile} />
        
        {/* Additional dashboard content can go here */}
        <div className="mt-8 grid gap-6 md:grid-cols-2">
          <div className="p-6 border rounded-lg">
            <h3 className="font-semibold mb-2">Quick Actions</h3>
            <p className="text-sm text-muted-foreground">
              Manage your account settings, update your profile, and more.
            </p>
          </div>
          
          <div className="p-6 border rounded-lg">
            <h3 className="font-semibold mb-2">Recent Activity</h3>
            <p className="text-sm text-muted-foreground">
              View your recent login activity and session history.
            </p>
          </div>
        </div>
      </div>
    </div>
  )
}