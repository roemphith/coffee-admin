<template>
  <div class="min-h-screen bg-amber-50 flex">
    <!-- Sidebar -->
    <aside class="w-60 bg-amber-900 text-white flex flex-col fixed h-full z-10">
      <div class="p-5 border-b border-amber-800">
        <p class="text-2xl">☕</p>
        <h1 class="text-lg font-bold mt-1">Coffee Admin</h1>
        <p class="text-xs text-amber-300 mt-0.5">Stall Manager</p>
      </div>

      <nav class="flex-1 p-4 space-y-1">
        <NuxtLink
          v-for="item in nav"
          :key="item.to"
          :to="item.to"
          class="flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm transition-colors"
          :class="route.path === item.to
            ? 'bg-amber-700 text-white font-semibold'
            : 'text-amber-200 hover:bg-amber-800 hover:text-white'"
        >
          <UIcon :name="item.icon" class="w-5 h-5" />
          {{ item.label }}
        </NuxtLink>
      </nav>

      <div class="p-4 border-t border-amber-800">
        <p class="text-xs text-amber-400 mb-2 truncate">{{ user?.email }}</p>
        <UButton size="sm" variant="ghost" color="white" icon="i-heroicons-arrow-right-on-rectangle" block @click="signOut">
          Sign Out
        </UButton>
      </div>
    </aside>

    <!-- Main content -->
    <div class="ml-60 flex-1 flex flex-col">
      <header class="bg-white border-b border-gray-200 px-6 py-4 flex items-center justify-between sticky top-0 z-10">
        <h2 class="text-lg font-semibold text-gray-800">{{ pageTitle }}</h2>
        <div class="flex items-center gap-2">
          <UBadge color="amber" variant="soft">Budget: ${{ budgetStore.totalBudget.toFixed(2) }}</UBadge>
          <UBadge :color="budgetStore.remaining >= 0 ? 'green' : 'red'" variant="soft">
            Remaining: ${{ budgetStore.remaining.toFixed(2) }}
          </UBadge>
        </div>
      </header>

      <main class="flex-1 p-6">
        <slot />
      </main>
    </div>
  </div>
</template>

<script setup lang="ts">
const supabase = useSupabaseClient()
const user = useSupabaseUser()
const route = useRoute()
const budgetStore = useBudgetStore()

const nav = [
  { to: '/',                label: 'Dashboard',       icon: 'i-heroicons-home' },
  { to: '/equipment',       label: 'Equipment',       icon: 'i-heroicons-wrench-screwdriver' },
  { to: '/other-costs',     label: 'Other Costs',     icon: 'i-heroicons-document-text' },
  { to: '/daily-expenses',  label: 'Daily Expenses',  icon: 'i-heroicons-banknotes' },
]

const pageTitles: Record<string, string> = {
  '/':                'Dashboard',
  '/equipment':       'Equipment & Supplies',
  '/other-costs':     'Other Startup Costs',
  '/daily-expenses':  'Daily Expenses',
}

const pageTitle = computed(() => pageTitles[route.path] ?? 'Coffee Admin')

async function signOut() {
  await supabase.auth.signOut()
  navigateTo('/auth/login')
}

onMounted(() => {
  budgetStore.loadSettings()
  budgetStore.loadTotals()
})
</script>
