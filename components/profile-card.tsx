import { Avatar, AvatarFallback, AvatarImage } from '@/components/ui/avatar'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { Badge } from '@/components/ui/badge'
import { 
  Profile, 
  formatMemberSince, 
  formatLastActive, 
  getInitials 
} from '@/lib/auth'
import { 
  Calendar, 
  Clock, 
  Mail, 
  Shield,
  User as UserIcon
} from 'lucide-react'

interface ProfileCardProps {
  profile: Profile
}

/**
 * Profile Card Component
 * 
 * Displays user profile information in a beautiful card format including:
 * - User avatar with fallback to initials
 * - Full name and email
 * - Member since date
 * - Last active timestamp
 * - Account provider (email, Google, etc.)
 * - Account status
 */
export function ProfileCard({ profile }: ProfileCardProps) {
  return (
    <Card className="w-full">
      <CardHeader className="pb-4">
        <div className="flex items-center gap-4">
          {/* User Avatar */}
          <Avatar className="h-20 w-20">
            <AvatarImage 
              src={profile.avatar_url || undefined} 
              alt={profile.full_name || profile.email}
            />
            <AvatarFallback className="bg-primary text-primary-foreground text-lg">
              {getInitials(profile.full_name || profile.email)}
            </AvatarFallback>
          </Avatar>
          
          {/* User Info */}
          <div className="flex-1">
            <CardTitle className="text-xl">
              {profile.full_name || 'User'}
            </CardTitle>
            <p className="text-muted-foreground mt-1 flex items-center gap-2">
              <Mail className="h-4 w-4" />
              {profile.email}
            </p>
            <div className="flex items-center gap-2 mt-2">
              <Badge variant={profile.is_active ? "default" : "secondary"}>
                {profile.is_active ? 'Active' : 'Inactive'}
              </Badge>
              <Badge variant="outline" className="capitalize">
                <Shield className="h-3 w-3 mr-1" />
                {profile.provider}
              </Badge>
            </div>
          </div>
        </div>
      </CardHeader>
      
      <CardContent className="pt-0">
        <div className="grid gap-4 md:grid-cols-2">
          {/* Member Since */}
          <div className="flex items-center gap-3 p-3 rounded-lg bg-muted/50">
            <div className="p-2 rounded-full bg-primary/10">
              <Calendar className="h-4 w-4 text-primary" />
            </div>
            <div>
              <p className="text-sm font-medium">Member Since</p>
              <p className="text-sm text-muted-foreground">
                {formatMemberSince(profile.created_at)}
              </p>
            </div>
          </div>
          
          {/* Last Active */}
          <div className="flex items-center gap-3 p-3 rounded-lg bg-muted/50">
            <div className="p-2 rounded-full bg-green-100">
              <Clock className="h-4 w-4 text-green-600" />
            </div>
            <div>
              <p className="text-sm font-medium">Last Active</p>
              <p className="text-sm text-muted-foreground">
                {formatLastActive(profile.last_active_at)}
              </p>
            </div>
          </div>
          
          {/* Account ID */}
          <div className="flex items-center gap-3 p-3 rounded-lg bg-muted/50">
            <div className="p-2 rounded-full bg-blue-100">
              <UserIcon className="h-4 w-4 text-blue-600" />
            </div>
            <div>
              <p className="text-sm font-medium">Account ID</p>
              <p className="text-xs text-muted-foreground font-mono">
                {profile.id.slice(0, 8)}...{profile.id.slice(-8)}
              </p>
            </div>
          </div>
          
          {/* Updated At */}
          <div className="flex items-center gap-3 p-3 rounded-lg bg-muted/50">
            <div className="p-2 rounded-full bg-purple-100">
              <Calendar className="h-4 w-4 text-purple-600" />
            </div>
            <div>
              <p className="text-sm font-medium">Profile Updated</p>
              <p className="text-sm text-muted-foreground">
                {formatLastActive(profile.updated_at)}
              </p>
            </div>
          </div>
        </div>
        
        {/* Additional Info */}
        {Object.keys(profile.preferences).length > 0 && (
          <div className="mt-4 p-3 rounded-lg bg-muted/50">
            <p className="text-sm font-medium mb-2">Preferences</p>
            <pre className="text-xs text-muted-foreground overflow-x-auto">
              {JSON.stringify(profile.preferences, null, 2)}
            </pre>
          </div>
        )}
      </CardContent>
    </Card>
  )
}