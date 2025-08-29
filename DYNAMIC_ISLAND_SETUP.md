# Dynamic Island & Persistent Notifications Setup Guide

## 🎯 What We've Implemented

✅ **Live Activity System**
- Dynamic Island integration with proper async handling
- Session status tracking (Connecting, Live, Ended)
- Real-time updates every second

✅ **Persistent Notifications**
- Local notification when session starts
- Action buttons (End Session, Open App)
- Notification persists until session ends

✅ **Background Audio Support**
- Background task management
- Audio session configuration
- App continues running in background

## 🚀 Critical Setup Steps in Xcode

### 1. **Add Background Modes Capability**
1. **Select Xophie project** → **Xophie target**
2. **Signing & Capabilities tab**
3. **Click + Capability**
4. **Add "Background Modes"**
5. **Check these options:**
   - ✅ Audio, AirPlay, and Picture in Picture
   - ✅ Background processing
   - ✅ Background fetch

### 2. **Create Widget Extension Target**
1. **File → New → Target**
2. **Choose "Widget Extension"**
3. **Name: "XophieWidgetExtension"**
4. **Check "Include Live Activity"** ⚠️ **CRITICAL**
5. **Click Finish**

### 3. **Copy Files to Widget Extension**
1. **Copy `SessionAttributes.swift`** to Widget Extension target
2. **Replace generated Widget Extension files** with our custom ones
3. **Ensure both targets have the same deployment target** (iOS 16.1+)

### 4. **Update Info.plist for Main App**
Add these keys to your main app's Info.plist:

```xml
<key>UIBackgroundModes</key>
<array>
    <string>audio</string>
    <string>background-processing</string>
</array>
<key>NSMicrophoneUsageDescription</key>
<string>This app needs the mic for practice sessions.</string>
```

## 🔧 Testing Dynamic Island

### **Prerequisites:**
- **Real device** (iPhone 14 Pro or newer)
- **iOS 16.1+** (required for Live Activities)
- **Background modes enabled**
- **Widget Extension built successfully**

### **Test Steps:**
1. **Build and run** on real device
2. **Start a session** - should see "Connecting…" in Dynamic Island
3. **Session connects** - should show "Live" status
4. **Minimize app** - Dynamic Island should persist
5. **Pull down notification center** - should see persistent notification
6. **Tap notification actions** - should work as expected

## 🚨 Common Issues & Solutions

### **Issue: Dynamic Island Not Appearing**
**Solution:**
- Ensure Widget Extension target is built successfully
- Check that "Include Live Activity" was checked
- Verify deployment target is iOS 16.1+
- Test on real device (not simulator)

### **Issue: Live Activity Starts But Disappears**
**Solution:**
- Check Background Modes capability is added
- Ensure audio session is properly configured
- Verify background task is started

### **Issue: Notifications Not Showing**
**Solution:**
- Check notification permissions in Settings
- Ensure notification categories are properly set
- Verify notification delegate is set

## 📱 How It Should Work

### **When Session Starts:**
1. **Live Activity appears** in Dynamic Island
2. **Persistent notification** shows in notification center
3. **Background task starts** to keep app alive

### **When App is Minimized:**
1. **Dynamic Island persists** showing session status
2. **Notification remains** in notification center
3. **Audio continues** playing/recording
4. **Timer updates** every second

### **User Interactions:**
1. **Tap Dynamic Island** → expands to show details
2. **Swipe down notification** → shows action buttons
3. **Tap "End Session"** → immediately ends conversation
4. **Tap "Open App"** → brings app to foreground

## 🎯 Expected Console Output

When working correctly, you should see:
```
✅ Live Activity started successfully
✅ Session notification shown
🔄 Background task started
✅ Live Activity updated: Live - 1s
✅ Live Activity updated: Live - 2s
...
```

## 🚀 Next Steps After Setup

1. **Test on real device** with Dynamic Island
2. **Verify background audio** continues
3. **Check notification actions** work
4. **Test app switching** and backgrounding

## 🔍 Debugging Tips

- **Check Xcode console** for Live Activity logs
- **Verify Widget Extension** builds without errors
- **Test notification permissions** in device Settings
- **Ensure background modes** are properly configured

Your Xophie app should now have **Uber/DoorDash-style persistent notifications** and **Dynamic Island integration**! 🎉

The key is getting the **Widget Extension target** set up correctly with **"Include Live Activity"** checked.
