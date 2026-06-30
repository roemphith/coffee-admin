<template>
  <div class="space-y-6">
    <!-- Summary Cards -->
    <div class="grid grid-cols-2 lg:grid-cols-4 gap-4">
      <UCard v-for="card in summaryCards" :key="card.label">
        <div class="flex items-center justify-between">
          <div>
            <p class="text-xs text-gray-500 uppercase tracking-wide">{{ card.label }}</p>
            <p class="text-2xl font-bold mt-1" :class="card.color">${{ card.value.toFixed(2) }}</p>
          </div>
          <div class="w-10 h-10 rounded-full flex items-center justify-center" :class="card.bg">
            <UIcon :name="card.icon" class="w-5 h-5" :class="card.color" />
          </div>
        </div>
      </UCard>
    </div>

    <!-- Budget Progress -->
    <UCard>
      <template #header>
        <h3 class="font-semibold text-gray-800">Budget Used</h3>
      </template>
      <div class="space-y-2">
        <div class="flex justify-between text-sm text-gray-600">
          <span>${{ budgetStore.totalSpent.toFixed(2) }} spent</span>
          <span>{{ budgetStore.percentUsed.toFixed(1) }}%</span>
        </div>
        <UProgress
          :value="budgetStore.percentUsed"
          :color="budgetStore.percentUsed > 90 ? 'red' : budgetStore.percentUsed > 70 ? 'amber' : 'green'"
        />
        <p class="text-xs text-gray-400">${{ budgetStore.remaining.toFixed(2) }} remaining of ${{ budgetStore.totalBudget.toFixed(2) }} total budget</p>
      </div>
    </UCard>

    <!-- Category Breakdown + Daily Repayment -->
    <div class="grid grid-cols-1 lg:grid-cols-2 gap-4">
      <!-- Category Breakdown -->
      <UCard>
        <template #header>
          <h3 class="font-semibold text-gray-800">Spending by Category</h3>
        </template>
        <table class="w-full text-sm">
          <thead>
            <tr class="text-left text-gray-500 border-b">
              <th class="pb-2">Category</th>
              <th class="pb-2 text-right">Spent</th>
              <th class="pb-2 text-right">Remaining</th>
            </tr>
          </thead>
          <tbody class="divide-y divide-gray-100">
            <tr v-for="cat in categories" :key="cat.label">
              <td class="py-2.5 flex items-center gap-2">
                <span class="w-2 h-2 rounded-full" :class="cat.dot"></span>
                {{ cat.label }}
              </td>
              <td class="py-2.5 text-right font-medium">${{ cat.spent.toFixed(2) }}</td>
              <td class="py-2.5 text-right" :class="cat.budgeted - cat.spent >= 0 ? 'text-green-600' : 'text-red-500'">
                ${{ (cat.budgeted - cat.spent).toFixed(2) }}
              </td>
            </tr>
          </tbody>
        </table>
      </UCard>

      <!-- Repayment Summary -->
      <UCard>
        <template #header>
          <h3 class="font-semibold text-gray-800">💸 Salary Repayment</h3>
        </template>
        <div class="space-y-3">
          <div class="flex justify-between items-center py-2 border-b border-gray-100">
            <span class="text-sm text-gray-600">Budget Borrowed</span>
            <UInput
              v-model.number="budgetStore.budgetBorrowed"
              type="number"
              size="sm"
              class="w-32 text-right"
              @change="budgetStore.saveSettings()"
            />
          </div>
          <div class="flex justify-between items-center py-2 border-b border-gray-100">
            <span class="text-sm text-gray-600">Daily Expenses Total</span>
            <span class="font-medium">${{ budgetStore.dailyTotal.toFixed(2) }}</span>
          </div>
          <div class="flex justify-between items-center py-2 border-b border-gray-100">
            <span class="text-sm text-gray-600">Amount Repaid</span>
            <UInput
              v-model.number="budgetStore.amountRepaid"
              type="number"
              size="sm"
              class="w-32 text-right"
              @change="budgetStore.saveSettings()"
            />
          </div>
          <div class="flex justify-between items-center py-2">
            <span class="text-sm font-semibold text-gray-800">Still Owe</span>
            <span class="text-lg font-bold" :class="budgetStore.stillOwe > 0 ? 'text-red-500' : 'text-green-600'">
              ${{ budgetStore.stillOwe.toFixed(2) }}
            </span>
          </div>
          <div class="pt-1">
            <label class="text-xs text-gray-500">Salary Date</label>
            <UInput
              v-model="budgetStore.salaryDate"
              type="date"
              size="sm"
              class="mt-1"
              @change="budgetStore.saveSettings()"
            />
          </div>
        </div>
      </UCard>
    </div>
  </div>
</template>

<script setup lang="ts">
const budgetStore = useBudgetStore()

const summaryCards = computed(() => [
  {
    label: 'Total Budget',
    value: budgetStore.totalBudget,
    color: 'text-amber-700',
    bg: 'bg-amber-100',
    icon: 'i-heroicons-banknotes',
  },
  {
    label: 'Total Spent',
    value: budgetStore.totalSpent,
    color: 'text-blue-600',
    bg: 'bg-blue-100',
    icon: 'i-heroicons-arrow-trending-up',
  },
  {
    label: 'Remaining',
    value: budgetStore.remaining,
    color: budgetStore.remaining >= 0 ? 'text-green-600' : 'text-red-500',
    bg: budgetStore.remaining >= 0 ? 'bg-green-100' : 'bg-red-100',
    icon: 'i-heroicons-wallet',
  },
  {
    label: 'Still Owe',
    value: budgetStore.stillOwe,
    color: budgetStore.stillOwe > 0 ? 'text-red-500' : 'text-green-600',
    bg: budgetStore.stillOwe > 0 ? 'bg-red-100' : 'bg-green-100',
    icon: 'i-heroicons-arrow-uturn-left',
  },
])

const categories = computed(() => [
  { label: 'Equipment', spent: budgetStore.equipmentSpent, budgeted: 2140, dot: 'bg-amber-500' },
  { label: 'Other Costs', spent: budgetStore.otherSpent, budgeted: 860, dot: 'bg-blue-500' },
  { label: 'Daily Expenses', spent: budgetStore.dailyTotal, budgeted: budgetStore.budgetBorrowed, dot: 'bg-purple-500' },
])

onMounted(() => budgetStore.loadTotals())
</script>
