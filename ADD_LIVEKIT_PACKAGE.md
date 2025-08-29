# Adding LiveKit Package to Xcode Project

Since the project.pbxproj file is complex and auto-generated, please add the LiveKit package manually in Xcode:

## Steps:
1. **Open Xcode** and open the Xophie.xcodeproj file
2. **Select the Xophie project** in the navigator (top-level item)
3. **Go to Package Dependencies tab** (next to Info, Build Settings, etc.)
4. **Click the + button** to add a new package
5. **Enter the URL**: `https://github.com/livekit/client-sdk-swift`
6. **Click Add Package**
7. **Select the Xophie target** when prompted
8. **Click Add Package** to finish

## Alternative Method:
If the above doesn't work, you can also:
1. **File → Add Package Dependencies...**
2. **Enter the URL**: `https://github.com/livekit/client-sdk-swift`
3. **Click Add Package**
4. **Select the Xophie target**
5. **Click Add Package**

## Verify:
After adding, you should see:
- LiveKit package in Package Dependencies
- LiveKit framework linked to your target
- No build errors related to missing LiveKit imports

## Note:
The Package.swift file I created is for reference, but Xcode projects typically manage dependencies through the Package Dependencies tab rather than a separate Package.swift file.
