import { GalleryVerticalEnd } from "lucide-react"
import { SignupForm } from "@/components/signup-form"

/**
 * Sign Up Page
 * 
 * This page provides user registration functionality with:
 * - Email/password signup
 * - Google OAuth signup
 * - Consistent styling with login page
 * - Responsive design
 */
export default function SignupPage() {
  return (
    <div className="bg-muted flex min-h-svh flex-col items-center justify-center gap-6 p-6 md:p-10 font-sans">
      <div className="flex w-full max-w-sm flex-col gap-6">
        {/* Logo */}
        <a href="#" className="flex items-center gap-2 self-center font-medium">
          <div className="bg-primary text-primary-foreground flex size-6 items-center justify-center rounded-md">
            <GalleryVerticalEnd className="size-4" />
          </div>
          Acme Inc.
        </a>
        
        {/* Signup Form */}
        <SignupForm />
      </div>
    </div>
  )
}