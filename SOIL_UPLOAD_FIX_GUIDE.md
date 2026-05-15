# Soil Image Upload Fix - Testing Guide

## What Was Fixed

### 1. **soil_card_service.dart** - Multipart Upload Handler
- **Priority Issue**: Now prioritizes `imageBytes` over `filePath` (more reliable)
- **File Validation**: Verifies file exists before attempting upload on mobile
- **Multipart Format**: Correctly uses `http.MultipartRequest` with `'file'` field name
- **Error Handling**: Better error messages for debugging
- **Cross-Platform Support**: Works on Android, iOS, and Web

### 2. **soil_health_upload_screen.dart** - Upload Screen
- **Optimization**: Removed redundant image rotation (already done in `_pickImage()`)
- **Error State**: Proper loading indicator and error display
- **Async Safety**: All state changes check `mounted` before `setState()`

---

## Flow Verification

### When User Selects Image:
1. FilePicker opens → user selects soil report image
2. Image bytes extracted and corrected for orientation → stored in `_selectedImageBytes`
3. File path also stored in `_selectedFilePath` as fallback
4. Image preview displayed to user

### When User Clicks "Upload and Extract Soil Values":
1. Loading spinner appears
2. Service receives both `imageBytes` (corrected) and `filePath`
3. Service prioritizes `imageBytes` → creates `MultipartFile.fromBytes('file', imageBytes, filename: 'soil_report.jpg')`
4. MultipartRequest sends to `POST /api/soil/upload`

### Backend Processing:
1. Multer middleware captures multipart file → available as `req.file`
2. File saved to `uploads/` directory
3. Python OCR script extracts: N, P, K, pH, Organic Carbon
4. Results returned as JSON

### Response Handling:
1. If successful: Fields populated with extracted values
2. If error: Clear error message displayed + snackbar shown
3. Loading spinner disappears (in finally block)

---

## Testing Checklist

### Mobile (Android/iOS)
- [ ] Open "AgriSense AI Soil Upload" screen
- [ ] Click "Select Soil Image"
- [ ] Pick an image from gallery
- [ ] Image preview displays correctly
- [ ] Click "Upload and Extract Soil Values"
- [ ] Loading spinner appears
- [ ] After 3-5 seconds, values populate: N, P, K, pH, Organic Carbon
- [ ] "Proceed to Yield Prediction" button appears
- [ ] Click button to navigate to next screen

### Web (Browser)
- [ ] Same flow as mobile
- [ ] File input dialog appears instead of FilePicker
- [ ] Image bytes handled correctly on web platform

### Error Cases
- [ ] No image selected → shows "Please select a soil report image to continue."
- [ ] Network timeout → shows "Upload timed out. Please try again."
- [ ] File not found → shows "Selected image file not found: [path]"
- [ ] Backend error → shows backend error message from response

---

## Backend Verification

The backend expects:
```
POST /api/soil/upload
Content-Type: multipart/form-data

Field: "file" (binary image data)
```

Check backend logs:
```bash
# In backend directory
node server.js
# Should see: "Server running on port 3000"
```

Test with curl:
```bash
curl -X POST http://localhost:3000/api/soil/upload \
  -F "file=@/path/to/soil_image.jpg"
```

Expected response:
```json
{
  "success": true,
  "data": {
    "n": 120,
    "p": 45,
    "k": 200,
    "ph": 6.8,
    "organicCarbon": 2.5
  }
}
```

---

## Key Improvements

| Issue | Before | After |
|-------|--------|-------|
| **Upload Method** | Mixed (sometimes path, sometimes bytes) | Always bytes (most reliable) |
| **File Validation** | No check if file exists | Verifies existence before upload |
| **Error Messages** | Generic errors | Specific, actionable messages |
| **Cross-Platform** | Inconsistent | Works on Android, iOS, Web |
| **Async Handling** | Potential race conditions | Safe with mounted checks |
| **Performance** | Redundant image corrections | Optimized - correct once |

---

## Debug Commands

If issues persist, check:

1. **Backend is running**: `http://10.0.2.2:3000/api/soil/upload` should respond to POST
2. **Python OCR works**: `python3 ml/extract_soil_data.py uploads/test_image.jpg`
3. **Uploads directory exists**: `ls -la backend/uploads/`
4. **Check Flutter logs**: Run app in debug mode, monitor console for errors

---

## Notes

- Base URL: `http://10.0.2.2:3000` (Android emulator localhost)
- For iOS simulator: Change to `http://localhost:3000`
- For web testing: Change to `http://localhost:3000`
- Multipart field name MUST be exactly `"file"` (backend expects this)
