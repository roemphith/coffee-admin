<template>
  <div class="min-h-screen flex items-center justify-center bg-amber-50">
    <div class="w-full max-w-md bg-white rounded-xl shadow-xl p-8">
      <div class="text-center mb-6">
        <p class="text-4xl mb-2">☕</p>
        <h1 class="text-2xl font-bold text-amber-900">Coffee Stall Admin</h1>
        <p class="text-sm text-gray-500 mt-1">Sign in to manage your stall</p>
      </div>

      <div class="space-y-4">
        <div>
          <label class="block text-sm font-medium text-gray-700 mb-1">Email</label>
          <input
              type="email"
              :value="email"
              @input="email = $event.target.value"
              placeholder="you@email.com"
              class="w-full border border-gray-300 rounded-lg px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-amber-400"
          />
        </div>

        <div>
          <label class="block text-sm font-medium text-gray-700 mb-1">Password</label>
          <input
              type="password"
              :value="password"
              @input="password = $event.target.value"
              placeholder="••••••••"
              class="w-full border border-gray-300 rounded-lg px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-amber-400"
          />
        </div>

        <p v-if="error" class="text-red-500 text-sm text-center bg-red-50 p-2 rounded">{{ error }}</p>
        <p v-if="success" class="text-green-600 text-sm text-center bg-green-50 p-2 rounded">{{ success }}</p>

        <button
            @click="handleLogin"
            :disabled="loading"
            class="w-full bg-amber-700 hover:bg-amber-800 text-white font-semibold py-2 px-4 rounded-lg transition-colors disabled:opacity-50"
        >
          {{ loading ? 'Signing in...' : 'Sign In' }}
        </button>

        <button
            @click="handleSignUp"
            :disabled="loading"
            class="w-full border border-amber-700 text-amber-700 hover:bg-amber-50 font-semibold py-2 px-4 rounded-lg transition-colors disabled:opacity-50"
        >
          {{ loading ? 'Creating...' : 'Create Account' }}
        </button>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
definePageMeta({ layout: false })

const supabase = useSupabaseClient()
const router = useRouter()

const email = ref('')
const password = ref('')
const loading = ref(false)
const error = ref('')
const success = ref('')

async function handleLogin() {
  error.value = ''
  if (!email.value || !password.value) {
    error.value = 'Please enter your email and password'
    return
  }
  loading.value = true
  const { error: err } = await supabase.auth.signInWithPassword({
    email: email.value,
    password: password.value,
  })
  if (err) error.value = err.message
  else router.push('/')
  loading.value = false
}

async function handleSignUp() {
  error.value = ''
  success.value = ''
  if (!email.value || !password.value) {
    error.value = 'Please enter your email and password'
    return
  }
  loading.value = true
  const { error: err } = await supabase.auth.signUp({
    email: email.value,
    password: password.value,
  })
  if (err) {
    error.value = err.message
    loading.value = false
    return
  }
  success.value = 'Account created! Signing you in...'
  const { error: loginErr } = await supabase.auth.signInWithPassword({
    email: email.value,
    password: password.value,
  })
  if (loginErr) error.value = loginErr.message
  else router.push('/')
  loading.value = false
}
</script>
