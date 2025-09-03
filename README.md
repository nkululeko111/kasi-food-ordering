# 🍲 Kasi Eats — Food Ordering Platform

A **mobile-first food ordering platform** built with **React Native (Expo)** and **PostgreSQL (via Supabase)**.
Inspired by UberEats, MrD, and MadFood, Kasi Eats is tailored for the township (kasi) food culture, allowing users to **discover restaurants, browse menus, order meals, and track deliveries** — all in one app.

---

## ✨ Features

✅ **Authentication** – Signup/Login with email & password (Supabase Auth)
✅ **Browse Restaurants** – Discover local kasi restaurants with categories & search
✅ **View Menus** – Explore menu items, customize meals, and view details
✅ **Cart & Checkout** – Add/remove items, adjust quantities, and checkout securely
✅ **Orders** – Place orders and track real-time status updates
✅ **Profiles** – Manage account details and view order history
✅ **Ratings & Reviews** – Leave feedback for restaurants and meals
✅ **Real-Time Updates** – Supabase subscriptions for live order tracking

---

## 🛠️ Tech Stack

**Frontend (Mobile App)**

* ⚛️ React Native (Expo)
* 🎨 Expo Google Fonts + Inter
* 🌀 React Native Reanimated & Gesture Handler
* 📱 Modern UI with smooth animations

**Backend (Database & Auth)**

* 🗄️ PostgreSQL (Supabase)
* 🔐 Supabase Auth for secure login
* 🔄 Supabase Realtime for order updates

---

## 📂 Project Structure

```
kasi-eats/
│── app/  
│   ├── (tabs)/  
│   │   ├── index.tsx         # Home (restaurants list)  
│   │   ├── search.tsx        # Search restaurants & meals  
│   │   ├── orders.tsx        # Order history & live tracking  
│   │   ├── profile.tsx       # User profile  
│   │   └── _layout.tsx       # Tab navigation  
│   │
│   ├── auth/  
│   │   ├── login.tsx  
│   │   └── signup.tsx  
│   │
│   ├── restaurant/[id].tsx   # Restaurant details + menu  
│   ├── cart.tsx              # Shopping cart  
│   ├── checkout.tsx          # Checkout & payment  
│   └── _layout.tsx           # Root layout  
│
│── lib/  
│   └── supabase.ts           # Supabase client setup  
│
│── types/  
│   └── database.ts           # Database types from Supabase  
│
│── supabase/  
│   └── migrations/  
│       └── create_kasi_ordering_schema.sql  
│
│── package.json  
│── README.md  
```

---

## 🗄️ Database Schema (Supabase / PostgreSQL)

**Tables:**

* `users` → User profiles
* `restaurants` → Registered kasi restaurants
* `menus` → Menu items linked to restaurants
* `orders` → Orders linked to users & restaurants
* `order_items` → Items inside an order
* `reviews` → Ratings & comments

📄 Migration file: `supabase/migrations/create_kasi_ordering_schema.sql`

---

## 🚀 Getting Started

### 1. Clone repo

```bash
git clone https://github.com/nkululeko111/kasi-eats.git
cd kasi-eats
```

### 2. Install dependencies

```bash
npm install
```

### 3. Run Supabase locally (or connect to hosted project)

```bash
npx supabase start
```

### 4. Apply migrations

```bash
npx supabase migration up
```

### 5. Run app

```bash
npm run dev
```

---

## 🎨 Design System

* **Primary:** `#FF6B35` (Vibrant Orange)
* **Secondary:** `#2D8659` (Deep Green)
* **Typography:** Inter (Google Fonts)
* **UI:** Card-based layouts, rounded corners, subtle shadows

---

## 📸 Screenshots (Demo Flow)

* 🔑 Login / Signup
* 🍔 Browse Restaurants
* 📖 View Menu
* 🛒 Add to Cart
* ✅ Checkout
* 📦 Track Orders

---

## 🤝 Contributing

PRs are welcome! Fork the repo and submit a pull request.

---

## 📜 License

MIT License © 2025 Kasi Eats

---

Would you like me to also **write the Supabase schema SQL file (`create_kasi_ordering_schema.sql`)** so you can just apply migrations and get the DB ready instantly?
