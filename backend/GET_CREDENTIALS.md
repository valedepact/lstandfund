# 🔑 Get Your Supabase Credentials

Your project ID is: `jtghsyfngabqknflveft`

## Step 1: Get Database Password

1. Go to: https://supabase.com/dashboard/project/jtghsyfngabqknflveft
2. Click **Settings** (gear icon in sidebar)
3. Click **Database**
4. Scroll down to **Connection parameters**
5. You'll see your database password there (or reset it if needed)

## Step 2: Get Service Role Key

1. In the same project, click **Settings** → **API**
2. Copy the **service_role** key (the long one starting with `eyJ...`)
3. ⚠️ **Keep this secret!** Don't share it publicly

## Step 3: Update Your .env File

Replace these values in `backend/.env`:

```env
SUPABASE_SERVICE_KEY=your-actual-service-role-key-here
SUPABASE_DB_PASSWORD=your-actual-database-password-here
```

## Step 4: Test Connection

```bash
cd backend
venv\Scripts\python.exe test_connection.py
```

If you see "✅ Connected to PostgreSQL", you're ready!

## Step 5: Setup Database

```bash
venv\Scripts\python.exe setup_database.py
```

---

## 🆘 If You Get Errors

### "Name or service not known"
- Your database password might be wrong
- Try resetting the database password in Supabase dashboard

### "Connection refused"
- Your Supabase project might still be starting up
- Wait 2-3 minutes and try again

### "Authentication failed"
- Double-check your database password
- Make sure you're copying the right password from the dashboard

---

Once you update the credentials, run the test again!