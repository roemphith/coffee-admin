<template>
  <div class="space-y-4">
    <div class="flex items-center justify-between">
      <p class="text-sm text-gray-500">Log daily personal spending from the budget</p>
      <UButton icon="i-heroicons-plus" color="amber" @click="openModal()">Add Expense</UButton>
    </div>

    <!-- Repayment Summary -->
    <div class="grid grid-cols-2 lg:grid-cols-4 gap-4">
      <UCard class="text-center">
        <p class="text-xs text-gray-500 uppercase">Budget Borrowed</p>
        <UInput
          v-model.number="budgetStore.budgetBorrowed"
          type="number"
          class="mt-2 text-center font-bold text-amber-700"
          size="sm"
          @change="budgetStore.saveSettings()"
        />
      </UCard>
      <UCard class="text-center">
        <p class="text-xs text-gray-500 uppercase">Total Spent</p>
        <p class="text-2xl font-bold text-blue-600 mt-1">${{ totalSpent.toFixed(2) }}</p>
      </UCard>
      <UCard class="text-center">
        <p class="text-xs text-gray-500 uppercase">Amount Repaid</p>
        <UInput
          v-model.number="budgetStore.amountRepaid"
          type="number"
          class="mt-2 text-center font-bold text-green-600"
          size="sm"
          @change="budgetStore.saveSettings()"
        />
      </UCard>
      <UCard class="text-center">
        <p class="text-xs text-gray-500 uppercase">Still Owe</p>
        <p class="text-2xl font-bold mt-1" :class="stillOwe > 0 ? 'text-red-500' : 'text-green-600'">
          ${{ stillOwe.toFixed(2) }}
        </p>
      </UCard>
    </div>

    <!-- Salary date reminder -->
    <UAlert
      v-if="budgetStore.salaryDate"
      icon="i-heroicons-calendar"
      color="amber"
      variant="soft"
      :title="`Salary arrives on ${formatDate(budgetStore.salaryDate)}`"
      :description="`You still owe $${stillOwe.toFixed(2)} to put back into the budget.`"
    />

    <!-- Expenses Table -->
    <UCard>
      <UTable :rows="items" :columns="columns" :loading="loading">
        <template #amount-data="{ row }">
          <span class="font-medium text-blue-600">${{ row.amount.toFixed(2) }}</span>
        </template>
        <template #date-data="{ row }">
          {{ formatDate(row.date) }}
        </template>
        <template #category-data="{ row }">
          <UBadge v-if="row.category" variant="soft" color="amber" size="xs">{{ row.category }}</UBadge>
          <span v-else class="text-gray-400 text-xs">—</span>
        </template>
        <template #actions-data="{ row }">
          <div class="flex gap-2">
            <UButton size="xs" variant="ghost" icon="i-heroicons-pencil" @click="openModal(row)" />
            <UButton size="xs" variant="ghost" color="red" icon="i-heroicons-trash" @click="deleteItem(row.id)" />
          </div>
        </template>
      </UTable>
    </UCard>

    <!-- Add/Edit Modal -->
    <UModal v-model="showModal">
      <UCard>
        <template #header>
          <h3 class="font-semibold">{{ editing ? 'Edit Expense' : 'Add Expense' }}</h3>
        </template>
        <div class="space-y-4">
          <UFormGroup label="Date">
            <UInput v-model="form.date" type="date" />
          </UFormGroup>
          <UFormGroup label="Description">
            <UInput v-model="form.description" placeholder="e.g. Lunch, Transport" />
          </UFormGroup>
          <UFormGroup label="Category">
            <USelect v-model="form.category" :options="categories" placeholder="Select category" />
          </UFormGroup>
          <UFormGroup label="Amount ($)">
            <UInput v-model.number="form.amount" type="number" placeholder="0.00" />
          </UFormGroup>
          <UFormGroup label="Notes">
            <UInput v-model="form.notes" placeholder="Optional" />
          </UFormGroup>
        </div>
        <template #footer>
          <div class="flex gap-2 justify-end">
            <UButton variant="ghost" @click="showModal = false">Cancel</UButton>
            <UButton color="amber" :loading="saving" @click="saveItem">
              {{ editing ? 'Update' : 'Add' }}
            </UButton>
          </div>
        </template>
      </UCard>
    </UModal>
  </div>
</template>

<script setup lang="ts">
const supabase = useSupabaseClient()
const user = useSupabaseUser()
const budgetStore = useBudgetStore()

const items = ref<any[]>([])
const loading = ref(false)
const saving = ref(false)
const showModal = ref(false)
const editing = ref<any>(null)

const today = new Date().toISOString().split('T')[0]
const form = reactive({ date: today, description: '', category: '', amount: 0, notes: '' })

const categories = ['Food & Drink', 'Transport', 'Groceries', 'Utilities', 'Personal Care', 'Entertainment', 'Other']

const columns = [
  { key: 'date',        label: 'Date' },
  { key: 'description', label: 'Description' },
  { key: 'category',    label: 'Category' },
  { key: 'amount',      label: 'Amount' },
  { key: 'notes',       label: 'Notes' },
  { key: 'actions',     label: '' },
]

const totalSpent = computed(() => items.value.reduce((s, r) => s + r.amount, 0))
const stillOwe = computed(() => budgetStore.budgetBorrowed - budgetStore.amountRepaid)

function formatDate(d: string) {
  return new Date(d).toLocaleDateString('en-US', { day: 'numeric', month: 'short', year: 'numeric' })
}

async function load() {
  loading.value = true
  const { data } = await supabase
    .from('daily_expenses')
    .select('*')
    .eq('user_id', user.value!.id)
    .order('date', { ascending: false })
  items.value = data ?? []
  budgetStore.dailyTotal = totalSpent.value
  loading.value = false
}

function openModal(row?: any) {
  editing.value = row ?? null
  Object.assign(form, row
    ? { date: row.date, description: row.description, category: row.category ?? '', amount: row.amount, notes: row.notes ?? '' }
    : { date: today, description: '', category: '', amount: 0, notes: '' }
  )
  showModal.value = true
}

async function saveItem() {
  if (!form.description || !form.amount) return
  saving.value = true
  if (editing.value) {
    await supabase.from('daily_expenses').update({ ...form }).eq('id', editing.value.id)
  } else {
    await supabase.from('daily_expenses').insert({ ...form, user_id: user.value!.id })
  }
  await load()
  budgetStore.loadTotals()
  showModal.value = false
  saving.value = false
}

async function deleteItem(id: string) {
  await supabase.from('daily_expenses').delete().eq('id', id)
  await load()
  budgetStore.loadTotals()
}

onMounted(load)
</script>
