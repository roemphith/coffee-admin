// app/stores/budget.ts
import { defineStore } from 'pinia'

export const useBudgetStore = defineStore('budget', () => {
  const supabase = useSupabaseClient()
  const user = useSupabaseUser()

  const totalBudget = ref(3000)
  const budgetBorrowed = ref(0)
  const amountRepaid = ref(0)
  const salaryDate = ref<string | null>(null)

  const equipmentSpent = ref(0)
  const otherSpent = ref(0)
  const dailyTotal = ref(0)

  // Computed
  const totalSpent = computed(() => equipmentSpent.value + otherSpent.value)
  const remaining = computed(() => totalBudget.value - totalSpent.value)
  const stillOwe = computed(() => budgetBorrowed.value - amountRepaid.value)
  const percentUsed = computed(() =>
    totalBudget.value > 0 ? (totalSpent.value / totalBudget.value) * 100 : 0
  )

  // Load settings from Supabase
  async function loadSettings() {
    if (!user.value) return
    const { data } = await supabase
      .from('budget_settings')
      .select('*')
      .eq('user_id', user.value.id)
      .single()

    if (data) {
      totalBudget.value = data.total_budget
      budgetBorrowed.value = data.budget_borrowed
      amountRepaid.value = data.amount_repaid
      salaryDate.value = data.salary_date
    }
  }

  // Save settings to Supabase
  async function saveSettings() {
    if (!user.value) return
    await supabase.from('budget_settings').upsert({
      user_id: user.value.id,
      total_budget: totalBudget.value,
      budget_borrowed: budgetBorrowed.value,
      amount_repaid: amountRepaid.value,
      salary_date: salaryDate.value,
      updated_at: new Date().toISOString(),
    }, { onConflict: 'user_id' })
  }

  // Load totals for dashboard
  async function loadTotals() {
    if (!user.value) return

    const [{ data: equip }, { data: other }, { data: daily }] = await Promise.all([
      supabase.from('equipment').select('actual_cost').eq('user_id', user.value.id),
      supabase.from('other_costs').select('actual_cost').eq('user_id', user.value.id),
      supabase.from('daily_expenses').select('amount').eq('user_id', user.value.id),
    ])

    equipmentSpent.value = equip?.reduce((s, r) => s + (r.actual_cost || 0), 0) ?? 0
    otherSpent.value = other?.reduce((s, r) => s + (r.actual_cost || 0), 0) ?? 0
    dailyTotal.value = daily?.reduce((s, r) => s + (r.amount || 0), 0) ?? 0
  }

  return {
    totalBudget, budgetBorrowed, amountRepaid, salaryDate,
    equipmentSpent, otherSpent, dailyTotal,
    totalSpent, remaining, stillOwe, percentUsed,
    loadSettings, saveSettings, loadTotals,
  }
})
