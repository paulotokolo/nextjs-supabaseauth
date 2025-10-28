/**
 * Database types for our application
 */
export interface Profile {
  id: string
  email: string
  full_name: string | null
  avatar_url: string | null
  created_at: string
  updated_at: string
  last_active_at: string
  is_active: boolean
  provider: string
  provider_id: string | null
  preferences: Record<string, any>
}

export interface UserSession {
  id: string
  user_id: string
  session_start: string
  session_end: string | null
  ip_address: string | null
  user_agent: string | null
  device_info: Record<string, any>
  is_active: boolean
  created_at: string
}

/**
 * Formats the "member since" date for display
 */
export function formatMemberSince(dateString: string): string {
  const date = new Date(dateString)
  return date.toLocaleDateString('en-US', {
    year: 'numeric',
    month: 'long',
  })
}

/**
 * Formats the "last active" date for display
 */
export function formatLastActive(dateString: string): string {
  const date = new Date(dateString)
  const now = new Date()
  const diffInMinutes = Math.floor((now.getTime() - date.getTime()) / (1000 * 60))

  if (diffInMinutes < 1) return 'Just now'
  if (diffInMinutes < 60) return `${diffInMinutes} minutes ago`
  
  const diffInHours = Math.floor(diffInMinutes / 60)
  if (diffInHours < 24) return `${diffInHours} hours ago`
  
  const diffInDays = Math.floor(diffInHours / 24)
  if (diffInDays < 7) return `${diffInDays} days ago`
  
  return date.toLocaleDateString()
}

/**
 * Gets initials from a full name for avatar fallback
 */
export function getInitials(name: string | null): string {
  if (!name) return 'U'
  
  return name
    .split(' ')
    .map(part => part.charAt(0).toUpperCase())
    .join('')
    .slice(0, 2)
}