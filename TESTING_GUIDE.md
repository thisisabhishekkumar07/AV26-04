# AI Sell Hub Testing Guide

## 🔴 **Current Issue: No Firebase Authentication**
The app uses OTP login (SharedPreferences) but NOT Firebase Auth. Products won't sync to Firebase automatically.

---

## ✅ **How to Test AI Sell Hub**

### **Option 1: Manual Firebase Data Entry (Fastest)**

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your AgriSense AI project
3. Go to **Firestore Database**
4. Create collection: `crop_listings`
5. Add document with this data:
```json
{
  "farmerId": "demo_farmer_123",
  "crop": "Wheat",
  "quantityKg": 500,
  "location": "Punjab",
  "expectedPricePerKg": 25.5,
  "qualityGrade": "A",
  "createdAt": "2024-05-09T10:00:00Z"
}
```
6. Then update FirebaseAuth in code to work with demo users
7. Run app → AI Sell Hub will find this data → Click "Find Perfect Match"

---

### **Option 2: Use SharedPreferences (Current Working Method)**

1. Open Android Studio / XCode
2. Open the app's SharedPreferences:
   - **Android**: Android Device Monitor → SharedPreferences folder
   - **iOS**: Use Xcode console
3. Verify these keys exist:
   ```
   session_logged_in: true
   session_phone: 9876543210
   session_name: Rajesh Kumar
   session_role: farmer
   ```

4. Also check `farmer_crop_listings` - if empty, products won't show

---

### **Option 3: Upload Crops First (App Flow)**

1. Login with:
   - Phone: 9876543210
   - OTP: 123456
   - Name: Rajesh Kumar
   - Role: Farmer

2. Complete Farmer Onboarding

3. Go to Farmer Dashboard → Click **"Upload Produce"**

4. Fill details:
   - Crop: Wheat
   - Quantity: 500 kg
   - Price: ₹25/kg
   - Quality: A
   - Harvest Date: Today
   - Photo: Take one

5. Submit

6. Now open **AI Sell Hub** → Your crop should appear in the list

---

## 🎯 **Testing Perfect Match**

1. Select your uploaded crop
2. Click **"Find Perfect Match"**
3. Wait ~4 seconds for animated loading
4. You should see vendor cards with:
   - Vendor name
   - Location
   - Price offered
   - Match score (percentage)

**If nothing happens:**
- Check Firebase console → Firestore → `vendor_requirements` collection
- If empty, that's the issue (demo vendors aren't auto-created)

---

## 👍 **Testing Approve/Reject (Vendor Side)**

1. First, create a sell request as Farmer:
   - Find Perfect Match
   - Click "Request to Sell" on a vendor
   - Check Firebase → `sell_requests` collection

2. Login as different user (Vendor role):
   - Phone: 9999999999
   - OTP: 654321
   - Name: Ramesh Buyer
   - Role: VENDOR

3. Go to Profile → Click "Incoming Sell Requests"
4. Should see the request with Approve/Reject buttons
5. Click Approve or Reject
6. Check Firebase → `sell_requests` → status should update to "approved"/"rejected"

---

## 🔧 **Firebase Collections Structure**

```
Firestore Database:
├── crop_listings/
│   └── {docId}: {
│       farmerId, crop, quantityKg, location, 
│       expectedPricePerKg, qualityGrade, createdAt
│     }
├── vendor_requirements/
│   └── {docId}: {
│       vendorId, vendorName, vendorPhone, crop, 
│       location, quantityNeeded, offeredPricePerKg
│     }
├── sell_requests/
│   └── {docId}: {
│       farmerId, farmerName, farmerPhone,
│       vendorId, vendorName, vendorPhone,
│       cropName, quantity, status (pending/approved/rejected),
│       createdAt, approvedAt, rejectedAt
│     }
└── notifications/
    └── {docId}: {user notifications}
```

---

## 💡 **Recommended: Add Firebase Auth Integration**

To properly connect OTP with Firebase:

1. Use Firebase Phone Authentication instead of demo OTP
2. Or create demo Firebase users on app launch
3. Then all Firestore queries will work automatically

For now, use **Option 2 or 3** above to test the feature.
