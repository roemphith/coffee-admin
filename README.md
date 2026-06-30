# ☕ Coffee Stall Admin System

A lightweight admin system built with Nuxt 4 + Supabase + Nuxt UI to manage your coffee stall budget, equipment, and daily expenses.

---

## Tech Stack

| Tool | Purpose |
|------|---------|
| Nuxt 4 | Frontend framework |
| Nuxt UI | Component library (tables, forms, cards) |
| Supabase | Database + Auth (free tier) |
| Pinia | State management |
| Chart.js | Dashboard charts |

---

## Project Structure

```
coffee-admin/
├── app/
│   ├── pages/
│   │   ├── index.vue              # Dashboard
│   │   ├── equipment/
│   │   │   └── index.vue          # Equipment tracker
│   │   ├── other-costs/
│   │   │   └── index.vue          # Other startup costs
│   │   ├── daily-expenses/
│   │   │   └── index.vue          # Daily expenses + repayment
│   │   └── auth/
│   │       └── login.vue          # Login page
│   ├── components/
│   │   ├── AppHeader.vue          # Top nav bar
│   │   ├── AppSidebar.vue         # Side navigation
│   │   ├── BudgetSummaryCard.vue  # Reusable summary card
│   │   └── ExpenseTable.vue       # Reusable table component
│   ├── composables/
│   │   ├── useEquipment.ts        # Equipment CRUD logic
│   │   ├── useOtherCosts.ts       # Other costs CRUD logic
│   │   └── useDailyExpenses.ts    # Daily expenses logic
│   ├── stores/
│   │   ├── budget.ts              # Global budget state
│   │   └── auth.ts                # Auth state
│   ├── middleware/
│   │   └── auth.ts                # Protect routes
│   └── app.vue
├── server/
│   └── (Nuxt server routes if needed)
├── supabase/
│   └── schema.sql                 # Database schema
├── .env.example
├── nuxt.config.ts
└── package.json
```

---

## Setup Instructions

### Step 1 — Create Nuxt 4 project

```bash
npx nuxi@latest init coffee-admin
cd coffee-admin
```

When prompted, select:
- Package manager: **npm** (or your preference)
- Git: **Yes**

### Step 2 — Install dependencies

```bash
npm install @nuxt/ui @nuxtjs/supabase @pinia/nuxt pinia chart.js vue-chartjs
```

### Step 3 — Configure nuxt.config.ts

```ts
export default defineNuxtConfig({
  compatibilityDate: '2024-11-01',
  future: { compatibilityVersion: 4 },
  modules: [
    '@nuxt/ui',
    '@nuxtjs/supabase',
    '@pinia/nuxt',
  ],
  supabase: {
    redirectOptions: {
      login: '/auth/login',
      callback: '/confirm',
      exclude: ['/auth/login'],
    }
  }
})
```

### Step 4 — Set up Supabase

1. Go to https://supabase.com and create a free account
2. Create a new project called `coffee-admin`
3. Go to **Project Settings → API**
4. Copy your `Project URL` and `anon public key`

### Step 5 — Create .env file

```bash
cp .env.example .env
```

Fill in your keys:
```env
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_KEY=your-anon-public-key
```

### Step 6 — Run the database schema

Go to Supabase → **SQL Editor** and run the contents of `supabase/schema.sql`

### Step 7 — Start the dev server

```bash
npm run dev
```

Open http://localhost:3000

---

## Pages Overview

| Route | Page | Description |
|-------|------|-------------|
| `/` | Dashboard | Budget overview, category totals, charts |
| `/equipment` | Equipment | Add/edit/delete equipment & actual costs |
| `/other-costs` | Other Costs | Permits, inventory, marketing costs |
| `/daily-expenses` | Daily Expenses | Log spending, track repayment |
| `/auth/login` | Login | Email/password login via Supabase |

---

## Key Features

- ✅ Login protected — only you can access it
- ✅ Real-time data from Supabase
- ✅ Dashboard auto-calculates budget vs spent
- ✅ Add/edit/delete rows in all tables
- ✅ Daily expense logger with repayment tracker
- ✅ Works on mobile browser too
