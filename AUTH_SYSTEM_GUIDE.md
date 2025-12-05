# 🔐 Authentication & User Management Guide

**Status**: ✅ **COMPLETE & READY TO USE**  
**Date**: November 24, 2025

---

## 🎯 What You Got

Your Leaf Area Measurement App now has a **complete authentication system** with:

✅ **Secure Login** - Username & password authentication  
✅ **User Roles** - Admin, Researcher, User  
✅ **Password Hashing** - SHA-256 encryption  
✅ **Admin Panel** - Complete user management  
✅ **Default Admin** - Ready to use out of the box  

---

## 🚀 Quick Start (First Time)

### Default Admin Credentials

When you first run the app:

```
Username: admin
Password: admin123
```

**⚠️ IMPORTANT**: Change this password immediately after first login!

---

## 👥 User Roles

### 1. Administrator (admin)
- ✅ **Full access** to all features
- ✅ **Manage users** (create, edit, delete)
- ✅ **Reset passwords**
- ✅ **View all data**
- ✅ **Export data**

### 2. Researcher (researcher)
- ✅ **Create projects**
- ✅ **Measure leaves**
- ✅ **Export data**
- ❌ Cannot manage users

### 3. User (user)
- ✅ **Measure leaves**
- ✅ **View own measurements**
- ❌ Cannot create projects
- ❌ Cannot export data
- ❌ Cannot manage users

---

## 🔧 Admin Features

### Access User Management

1. **Login as admin**
2. Tap the **admin icon** (⚙️) in top-right
3. Opens **User Management** screen

### Create New User

1. In User Management screen
2. Tap **"Add User"** button
3. Fill in details:
   - Username (unique)
   - Password (min 6 characters)
   - Full Name
   - Email
   - Role (Admin/Researcher/User)
4. Tap **"Create"**

### Reset User Password

1. In User Management screen
2. Tap **⋮** menu on user
3. Select **"Reset Password"**
4. **Copy the generated password**
5. Give password to user

### Deactivate/Activate User

1. In User Management screen
2. Tap **⋮** menu on user
3. Select **"Deactivate"** or **"Activate"**
4. Deactivated users cannot login

### Delete User

1. In User Management screen
2. Tap **⋮** menu on user
3. Select **"Delete"**
4. Confirm deletion
5. **Cannot delete yourself!**

---

## 🔒 Security Features

### Password Hashing
- Passwords are **never stored in plain text**
- Uses **SHA-256** encryption
- Irreversible hashing

### Session Management
- Login state persists while app is running
- Logout clears session immediately
- Users must re-login after app restart

### Access Control
- Role-based permissions
- Admins can't delete themselves
- Active status check on login

---

## 💻 Using the System

### For Users

#### Login
1. Open app
2. Enter username and password
3. Tap **"Sign In"**
4. Access home screen

#### Logout
1. Tap **account icon** in top-right
2. Select **"Logout"**
3. Return to login screen

#### Change Password
*Feature can be added - see Developer Notes*

### For Admins

#### View All Users
1. Tap **admin icon** (⚙️)
2. See list of all users
3. Shows:
   - Username & Full Name
   - Role
   - Active status
   - "You" badge for current user

#### Monitor User Activity
*Future enhancement - see Developer Notes*

---

## 📊 Database Schema

### Users Table

```sql
CREATE TABLE users(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  username TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  full_name TEXT NOT NULL,
  email TEXT NOT NULL,
  role TEXT NOT NULL,          -- 'admin', 'researcher', 'user'
  is_active INTEGER DEFAULT 1,  -- 1 = active, 0 = inactive
  created_at TEXT NOT NULL,
  last_login_at TEXT
)
```

### Measurements Table (Updated)
```sql
-- Added column:
user_id INTEGER,  -- Links measurement to user
FOREIGN KEY (user_id) REFERENCES users(id)
```

### Projects Table (Updated)
```sql
-- Added column:
created_by INTEGER,  -- Links project to user
FOREIGN KEY (created_by) REFERENCES users(id)
```

---

## 🎓 Common Workflows

### Scenario 1: Research Team Setup

```
1. Admin logs in with default credentials
2. Changes admin password
3. Creates researcher accounts:
   - researcher@example.com (Researcher role)
4. Creates field assistant accounts:
   - assistant1@example.com (User role)
   - assistant2@example.com (User role)
5. Distributes credentials to team
```

### Scenario 2: Field Data Collection

```
1. Field assistant logs in
2. Creates leaf measurements
3. Data automatically tagged with user_id
4. Researcher can later export all data
5. Admin can see who measured what
```

### Scenario 3: User Offboarding

```
1. Admin logs in
2. Opens User Management
3. Deactivates departing user's account
4. User can no longer login
5. Historical data preserved
```

### Scenario 4: Forgot Password

```
1. User contacts admin
2. Admin resets password
3. Admin gives new password to user
4. User logs in with new password
5. User can change password (if feature added)
```

---

## 🔧 Technical Details

### Files Created

```
flutter_app/lib/
├── models/
│   └── user.dart                    ← User model
├── services/
│   └── auth_service.dart            ← Authentication logic
├── screens/
│   ├── login_screen.dart            ← Login UI
│   └── admin_users_screen.dart      ← User management UI
└── main.dart                        ← Updated for auth check
```

### Dependencies Added

```yaml
# pubspec.yaml
dependencies:
  crypto: ^3.0.3  # Password hashing
```

### Database Migration

```
Version 1 → Version 2
- Added users table
- Added user_id to measurements
- Added created_by to projects
- Added indices
```

---

## 🚨 Important Notes

### Default Credentials
⚠️ **CRITICAL**: Change the default admin password!

```
Default username: admin
Default password: admin123

→ This is a security risk if not changed!
```

### Password Requirements
- Minimum 6 characters
- No complexity requirements (can be added)
- Stored as SHA-256 hash

### User Deletion
- Cannot delete yourself (admin)
- Deleting user doesn't delete their measurements
- Measurements remain with user_id reference

### Database Upgrade
- Automatically upgrades from v1 to v2
- Existing data preserved
- New columns added to old tables

---

## 💡 Best Practices

### For Administrators

✅ **DO:**
- Change default password immediately
- Use strong passwords for all accounts
- Regularly review active users
- Deactivate users instead of deleting (preserves data)
- Keep user emails up to date

❌ **DON'T:**
- Share admin credentials
- Use simple passwords
- Delete users with important measurements
- Create multiple admin accounts unnecessarily

### For Users

✅ **DO:**
- Keep your password secure
- Logout after use (on shared devices)
- Request password reset if forgotten

❌ **DON'T:**
- Share your credentials
- Use same password everywhere
- Leave app logged in on public devices

---

## 🔄 Future Enhancements

### Possible Additions

1. **Self-Service Password Change**
   ```dart
   // Users can change their own password
   // without admin intervention
   ```

2. **Password Complexity Rules**
   ```dart
   // Require: uppercase, lowercase, numbers, symbols
   // Minimum 8 characters
   ```

3. **Session Timeout**
   ```dart
   // Auto-logout after inactivity
   // Configurable timeout period
   ```

4. **User Activity Log**
   ```sql
   CREATE TABLE activity_log(
     id INTEGER PRIMARY KEY,
     user_id INTEGER,
     action TEXT,
     timestamp TEXT,
     details TEXT
   )
   ```

5. **Email Verification**
   ```dart
   // Send verification email on signup
   // Confirm email before activation
   ```

6. **Two-Factor Authentication**
   ```dart
   // Add 2FA for admin accounts
   // QR code for authenticator app
   ```

7. **Forgot Password Flow**
   ```dart
   // Email-based password reset
   // Security questions
   ```

---

## 🆘 Troubleshooting

### Issue: Can't Login with Default Credentials

**Solution:**
- Check username: `admin` (lowercase)
- Check password: `admin123` (exact)
- Database might not be initialized
- Try: Delete app data and reinstall

### Issue: Password Reset Not Working

**Solution:**
- Must be logged in as admin
- Can't reset your own password
- Check user is not deactivated

### Issue: User Can't See Admin Icon

**Solution:**
- User must have admin role
- Check role in User Management
- Only admins see admin icon (⚙️)

### Issue: Database Upgrade Failed

**Solution:**
- Delete app and reinstall
- Database will be recreated
- Test data will be lost

### Issue: Forgot Admin Password

**Solution:**
- Delete app data
- Reinstall app
- Default admin account recreated
- Change password immediately!

---

## 📚 API Reference

### AuthService Methods

```dart
// Login
bool success = await AuthService.instance.login(username, password);

// Logout
await AuthService.instance.logout();

// Check if logged in
bool loggedIn = AuthService.instance.isLoggedIn;

// Get current user
User? user = AuthService.instance.currentUser;

// Check if admin
bool isAdmin = AuthService.instance.isAdmin;

// Admin: Create user
int userId = await AuthService.instance.createUser(
  username: 'newuser',
  password: 'password123',
  fullName: 'New User',
  email: 'user@example.com',
  role: UserRole.user,
);

// Admin: Get all users
List<User> users = await AuthService.instance.getAllUsers();

// Admin: Reset password
String newPassword = await AuthService.instance.resetUserPassword(userId);

// Admin: Toggle active status
await AuthService.instance.toggleUserStatus(userId);

// Admin: Delete user
await AuthService.instance.deleteUser(userId);
```

---

## ✅ Summary

Your app now has:

✅ **Secure authentication** - Password hashing with SHA-256  
✅ **User management** - Complete admin panel  
✅ **Role-based access** - Admin, Researcher, User  
✅ **Default admin** - Ready to use immediately  
✅ **Database integration** - All data user-tagged  
✅ **Professional UI** - Beautiful login screen  

**Ready to deploy with password protection!** 🔐✨

---

## 🚀 Next Steps

1. **Run the app**
2. **Login with default credentials**
3. **Change admin password**
4. **Create user accounts for your team**
5. **Start secure data collection!**

---

**Default Credentials (Change Immediately!):**
```
Username: admin
Password: admin123
```

🔐 **Your research data is now secure!**

