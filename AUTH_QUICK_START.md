# 🔐 Authentication - Quick Start (2 Minutes)

## ✅ What's New

Your app now requires **login** and supports **multiple users** with different roles!

---

## 🚀 First Login (30 seconds)

### Default Admin Account

```
Username: admin
Password: admin123
```

**⚠️ Change this password immediately after login!**

---

## 👥 User Roles

| Role | Can Measure | Can Create Projects | Can Export Data | Can Manage Users |
|------|-------------|---------------------|-----------------|------------------|
| **Admin** | ✅ | ✅ | ✅ | ✅ |
| **Researcher** | ✅ | ✅ | ✅ | ❌ |
| **User** | ✅ | ❌ | ❌ | ❌ |

---

## 🔧 Admin Tasks (1 minute each)

### Create New User

1. Login as admin
2. Tap **⚙️ admin icon** (top-right)
3. Tap **"Add User"** button
4. Fill in:
   - Username
   - Password (min 6 chars)
   - Full Name
   - Email
   - Role
5. Tap **"Create"**

### Reset User Password

1. Go to **User Management**
2. Tap **⋮** menu on user
3. Select **"Reset Password"**
4. **Copy** the generated password
5. Give to user

### Deactivate User

1. Go to **User Management**
2. Tap **⋮** menu on user
3. Select **"Deactivate"**
4. User can no longer login

---

## 💻 User Tasks

### Login

1. Enter username
2. Enter password
3. Tap **"Sign In"**

### Logout

1. Tap **account icon** (top-right)
2. Select **"Logout"**

---

## 📱 What Users See

### Login Screen
```
┌─────────────────────────┐
│    🌿 Leaf Icon         │
│                         │
│ Leaf Area Measurement   │
│ Sign in to continue     │
│                         │
│ [Username Field    ]    │
│ [Password Field    ]    │
│                         │
│ [     Sign In      ]    │
│                         │
│ ℹ️ First Time?          │
│ Username: admin         │
│ Password: admin123      │
└─────────────────────────┘
```

### Home Screen (After Login)
```
┌─────────────────────────┐
│ Leaf Area Measurement   │
│ John Doe              ⚙️🔄👤 │ ← Admin icon, Refresh, Account
├─────────────────────────┤
│ [Dashboard Stats]       │
│ [New Measurement]       │
│ [History]               │
│ [Projects]              │
└─────────────────────────┘
```

### User Management (Admin Only)
```
┌─────────────────────────┐
│ User Management        │
│                    [+Add] │
├─────────────────────────┤
│ 👤 John Doe (You)       │
│    @admin               │
│    Administrator     ⋮  │
├─────────────────────────┤
│ 👤 Jane Smith           │
│    @jsmith              │
│    Researcher        ⋮  │
├─────────────────────────┤
│ 👤 Bob Wilson [Inactive]│
│    @bwilson             │
│    User              ⋮  │
└─────────────────────────┘
```

---

## 🔒 Security Features

✅ **Password Hashing** - SHA-256 encryption  
✅ **Role-Based Access** - Different permissions  
✅ **Active Status** - Enable/disable users  
✅ **Audit Trail** - Track who measured what  

---

## 📊 What Changed

### For Existing Users

If you already have the app:
- Database will auto-upgrade
- Existing measurements preserved
- Login required on next launch

### New Features

- **Login screen** on app start
- **User management** panel (admins only)
- **Account menu** (logout option)
- **User info** in app bar

---

## 🆘 Quick Troubleshooting

### Can't Login?
- Check username is lowercase
- Default: `admin` / `admin123`
- Try deleting app data and reinstalling

### Don't See Admin Icon?
- Only admins see ⚙️ icon
- Check your role in User Management
- Contact your administrator

### Forgot Password?
- Contact administrator
- They can reset your password
- You'll get a new temporary password

---

## 💡 Common Scenarios

### Scenario 1: Setting Up a Team

```
1. Admin logs in (admin/admin123)
2. Admin changes password
3. Admin creates accounts:
   - researcher1 (Researcher role)
   - assistant1 (User role)
   - assistant2 (User role)
4. Admin distributes credentials
5. Team members login and start measuring!
```

### Scenario 2: Someone Leaving

```
1. Admin logs in
2. Opens User Management
3. Deactivates user account
4. User can't login anymore
5. Historical data preserved
```

### Scenario 3: Field Work

```
1. Field worker logs in
2. Takes leaf measurements
3. Data auto-tagged with their user ID
4. Researcher reviews all measurements
5. Export data with user attribution
```

---

## 📚 Full Documentation

- **Complete Guide**: `AUTH_SYSTEM_GUIDE.md`
- **API Reference**: See AuthService section
- **Security Details**: See Security Features section

---

## ✅ Checklist

Before deploying to your team:

- [ ] Login with admin/admin123
- [ ] Change admin password
- [ ] Create researcher accounts
- [ ] Create user accounts
- [ ] Test each role's permissions
- [ ] Distribute credentials securely
- [ ] Brief team on login process

---

## 🎯 Key Points

✅ **Default Admin**: `admin` / `admin123` (change this!)  
✅ **3 Roles**: Admin, Researcher, User  
✅ **Admin Powers**: Manage users, reset passwords  
✅ **Secure**: Password hashing, role-based access  
✅ **User-Friendly**: Simple login screen  

---

**Your app is now secure and ready for team use!** 🔐✨

**Default Credentials:**
```
Username: admin
Password: admin123
```

**⚠️ CHANGE PASSWORD IMMEDIATELY AFTER FIRST LOGIN!**

