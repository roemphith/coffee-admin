<template>
  <div class="space-y-4">
    <!-- Header actions -->
    <div class="flex items-center justify-between">
      <div>
        <p class="text-sm text-gray-500">Track your equipment purchases and actual costs</p>
      </div>
      <UButton icon="i-heroicons-plus" color="amber" @click="openModal()">Add Item</UButton>
    </div>

    <!-- Summary bar -->
    <div class="grid grid-cols-3 gap-4">
      <UCard v-for="s in summary" :key="s.label" class="text-center">
        <p class="text-xs text-gray-500 uppercase">{{ s.label }}</p>
        <p class="text-xl font-bold mt-1" :class="s.color">${{ s.value.toFixed(2) }}</p>
      </UCard>
    </div>

    <!-- Table -->
    <UCard>
      <UTable
        :rows="items"
        :columns="columns"
        :loading="loading"
        class="w-full"
      >
        <template #budgeted-data="{ row }">
          ${{ row.budgeted.toFixed(2) }}
        </template>
        <template #actual_cost-data="{ row }">
          <span :class="row.actual_cost > row.budgeted ? 'text-red-500 font-semibold' : ''">
            ${{ row.actual_cost.toFixed(2) }}
          </span>
        </template>
        <template #variance-data="{ row }">
          <span :class="(row.budgeted - row.actual_cost) >= 0 ? 'text-green-600' : 'text-red-500'">
            ${{ (row.budgeted - row.actual_cost).toFixed(2) }}
          </span>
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
          <h3 class="font-semibold">{{ editing ? 'Edit Item' : 'Add Equipment' }}</h3>
        </template>
        <div class="space-y-4">
          <UFormGroup label="Item Name">
            <UInput v-model="form.name" placeholder="e.g. Espresso Machine" />
          </UFormGroup>
          <UFormGroup label="Budgeted ($)">
            <UInput v-model.number="form.budgeted" type="number" placeholder="0.00" />
          </UFormGroup>
          <UFormGroup label="Actual Cost ($)">
            <UInput v-model.number="form.actual_cost" type="number" placeholder="0.00" />
          </UFormGroup>
          <UFormGroup label="Notes">
            <UInput v-model="form.notes" placeholder="Optional notes" />
          </UFormGroup>
        </div>
        <template #footer>
          <div class="flex gap-2 justify-end">
            <UButton variant="ghost" @click="showModal = false">Cancel</UButton>
            <UButton color="amber" :loading="saving" @click="saveItem">
              {{ editing ? 'Update' : 'Add Item' }}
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

const form = reactive({ name: '', budgeted: 0, actual_cost: 0, notes: '' })

const columns = [
  { key: 'name',        label: 'Item' },
  { key: 'budgeted',    label: 'Budgeted' },
  { key: 'actual_cost', label: 'Actual Cost' },
  { key: 'variance',    label: 'Variance' },
  { key: 'notes',       label: 'Notes' },
  { key: 'actions',     label: '' },
]

const summary = computed(() => [
  { label: 'Total Budgeted', value: items.value.reduce((s, r) => s + r.budgeted, 0), color: 'text-amber-700' },
  { label: 'Total Spent',    value: items.value.reduce((s, r) => s + r.actual_cost, 0), color: 'text-blue-600' },
  { label: 'Variance',       value: items.value.reduce((s, r) => s + (r.budgeted - r.actual_cost), 0), color: 'text-green-600' },
])

async function load() {
  loading.value = true
  const { data } = await supabase
    .from('equipment')
    .select('*')
    .eq('user_id', user.value!.id)
    .order('created_at')
  items.value = data ?? []
  loading.value = false
}

function openModal(row?: any) {
  editing.value = row ?? null
  if (row) {
    Object.assign(form, { name: row.name, budgeted: row.budgeted, actual_cost: row.actual_cost, notes: row.notes ?? '' })
  } else {
    Object.assign(form, { name: '', budgeted: 0, actual_cost: 0, notes: '' })
  }
  showModal.value = true
}

async function saveItem() {
  if (!form.name) return
  saving.value = true
  if (editing.value) {
    await supabase.from('equipment').update({ ...form }).eq('id', editing.value.id)
  } else {
    await supabase.from('equipment').insert({ ...form, user_id: user.value!.id })
  }
  await load()
  budgetStore.loadTotals()
  showModal.value = false
  saving.value = false
}

async function deleteItem(id: string) {
  await supabase.from('equipment').delete().eq('id', id)
  await load()
  budgetStore.loadTotals()
}

onMounted(load)
</script>
