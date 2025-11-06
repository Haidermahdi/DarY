# 🔥 Firebase Deployment Guide for DarY

## Prerequisites
1. Firebase CLI installed: `npm install -g firebase-tools`
2. Firebase project created: `dary-9506e` (or your project ID)
3. Firebase APIs enabled:
   - Authentication
   - Cloud Firestore
   - Cloud Storage
   - Cloud Functions
   - Firebase Analytics

## 🚀 Deployment Steps

### 1. Login to Firebase
```bash
firebase login
```

### 2. Initialize Project (if not already done)
```bash
firebase init
# Select:
# - Firestore
# - Functions
# - Storage
```

### 3. Deploy Firestore Indexes
```bash
firebase deploy --only firestore:indexes
```

**Expected Output:**
```
✔ Deploy complete!
Indexes:
  - properties (for, created_at)
  - properties (type, created_at)
  - properties (region, price, created_at)
  - conversations (participants, last_ts)
```

### 4. Deploy Firestore Rules
```bash
firebase deploy --only firestore:rules
```

**Expected Output:**
```
✔ firestore: released rules firestore.rules to cloud.firestore
✔ Deploy complete!
```

### 5. Setup Cloud Functions
```bash
cd functions
npm install
npm run build
cd ..
```

### 6. Deploy Cloud Functions
```bash
firebase deploy --only functions
```

**Expected Output:**
```
✔ functions: Finished running predeploy script.
✔ functions[storageOnImageUpload]: Successful create operation.
✔ functions[firestoreOnPropertyCreated]: Successful create operation.
✔ functions[firestoreOnPropertyUpdated]: Successful create operation.
✔ functions[firestoreOnMessageCreated]: Successful create operation.
✔ functions[authOnUserCreated]: Successful create operation.
✔ functions[callableSetUserRole]: Successful create operation.
✔ functions[callableCheckListingQuota]: Successful create operation.

✔ Deploy complete!
```

### 7. Deploy All at Once (Full Deployment)
```bash
firebase deploy
```

## 🔧 Configuration

### Environment Variables (Optional)
Create `functions/.env`:
```env
ADMIN_EMAIL=admin@dary.app
FIREBASE_REGION=us-central1
MAX_IMAGE_SIZE=5242880
THUMBNAIL_SIZES=600,1200
```

### Storage CORS Configuration
Create `storage.cors.json`:
```json
[
  {
    "origin": ["*"],
    "method": ["GET"],
    "maxAgeSeconds": 3600
  }
]
```

Apply CORS:
```bash
gsutil cors set storage.cors.json gs://dary-9506e.appspot.com
```

## 📊 Verify Deployment

### Check Firestore Rules
```bash
firebase firestore:rules:list
```

### Check Indexes
```bash
firebase firestore:indexes
```

### Check Functions
```bash
firebase functions:list
```

### View Logs
```bash
firebase functions:log
# Or specific function:
firebase functions:log --only storageOnImageUpload
```

## 🧪 Testing

### Test Firestore Rules
```bash
firebase emulators:start --only firestore
# Then run tests in another terminal
```

### Test Functions Locally
```bash
cd functions
npm run serve
```

### Test Complete Setup
```bash
firebase emulators:start
# Starts: Firestore, Functions, Auth, Storage
```

## 🛡️ Security Checklist
- [x] Firestore rules deployed
- [x] Authentication required for writes
- [x] Ownership validation for updates/deletes
- [x] Array field size limits enforced
- [x] Storage access limited by authentication
- [x] Functions using admin SDK securely

## 📈 Monitoring

### Firebase Console URLs
- **Project Overview:** https://console.firebase.google.com/project/dary-9506e
- **Firestore Database:** https://console.firebase.google.com/project/dary-9506e/firestore
- **Functions:** https://console.firebase.google.com/project/dary-9506e/functions
- **Analytics:** https://console.firebase.google.com/project/dary-9506e/analytics

### Set Up Alerts
1. Go to Functions → Logs
2. Create alert for errors
3. Set notification email

## 🔄 Update Workflow

### 1. Update Firestore Rules
```bash
# Edit firestore.rules
firebase deploy --only firestore:rules
```

### 2. Update Functions
```bash
cd functions
# Edit src/*.ts
npm run build
firebase deploy --only functions
# Or specific function:
firebase deploy --only functions:storageOnImageUpload
```

### 3. Update Indexes
```bash
# Edit firestore.indexes.json
firebase deploy --only firestore:indexes
```

## 🐛 Troubleshooting

### Functions Not Deploying
```bash
# Check Node version (must be 18)
node --version

# Reinstall dependencies
cd functions
rm -rf node_modules package-lock.json
npm install
```

### Rules Validation Error
```bash
# Test rules locally
firebase emulators:start --only firestore
# Check syntax in firestore.rules
```

### Index Creation Failed
```bash
# Check if index already exists
firebase firestore:indexes
# Delete conflicting index from console
# Redeploy
firebase deploy --only firestore:indexes
```

## 💰 Cost Estimation

### Free Tier Limits
- **Firestore Reads:** 50,000/day
- **Firestore Writes:** 20,000/day
- **Storage:** 5GB
- **Functions Invocations:** 2,000,000/month
- **Functions GB-seconds:** 400,000/month

### Expected Monthly Usage (1000 users)
- **Firestore Reads:** ~300,000 ($0.18)
- **Firestore Writes:** ~50,000 ($0.27)
- **Storage:** 2GB ($0.05)
- **Functions:** ~500,000 invocations ($0.00 - within free tier)
- **Bandwidth:** ~20GB ($0.24)

**Total Estimated Cost:** ~$0.74/month (very low!)

## 📞 Support
- **Firebase Docs:** https://firebase.google.com/docs
- **Firebase Support:** https://firebase.google.com/support
- **Community:** https://stackoverflow.com/questions/tagged/firebase

---
**Last Updated:** November 3, 2025  
**Project:** DarY | داري  
**Firebase Project ID:** dary-9506e

