// app/middleware/auth.ts
// Automatically protects all pages — redirects to login if not signed in
// @nuxtjs/supabase handles this globally, but this gives extra control

export default defineNuxtRouteMiddleware(async (to) => {
  const user = useSupabaseUser()

  if (!user.value && to.path !== '/auth/login') {
    return navigateTo('/auth/login')
  }
})
