name: Build iOS IPA

on:
  workflow_dispatch:

jobs:
  build:
    runs-on: macos-latest
    
    steps:
    - name: Checkout
      uses: actions/checkout@v4
    
    - name: Setup XcodeGen
      run: |
        brew install xcodegen
        echo "XcodeGen installed"
    
    - name: Generate Project
      run: |
        cd ChessHelper
        xcodegen generate
        ls -la
    
    - name: Build App
      id: build
      run: |
        cd ChessHelper
        xcodebuild -project ChessHelper.xcodeproj \
          -scheme ChessHelper \
          -configuration Debug \
          -destination 'platform=iOS Simulator,name=iPhone 15' \
          CODE_SIGN_IDENTITY="" \
          CODE_SIGNING_REQUIRED=NO \
          CODE_SIGNING_ALLOWED=NO \
          BUILD_LIBRARY_FOR_DISTRIBUTION=NO \
          2>&1 | tail -20
    
    - name: Find Built App
      run: |
        find ~/Library/Developer/Xcode/DerivedData -name "ChessHelper.app" -type d 2>/dev/null | head -1
    
    - name: Create IPA
      run: |
        APP_PATH=$(find ~/Library/Developer/Xcode/DerivedData -name "ChessHelper.app" -type d 2>/dev/null | head -1)
        if [ -z "$APP_PATH" ]; then
          echo "ERROR: App not found"
          exit 1
        fi
        echo "Found app at: $APP_PATH"
        
        cd ChessHelper
        mkdir -p Payload
        cp -r "$APP_PATH" Payload/
        zip -r ChessHelper.ipa Payload
        rm -rf Payload
        ls -la *.ipa
    
    - name: Upload IPA
      uses: actions/upload-artifact@v4
      with:
        name: ChessHelper-IPA
        path: ChessHelper/ChessHelper.ipa

  success:
    needs: build
    runs-on: ubuntu-latest
    steps:
    - name: Success
      run: |
        echo "✅ Build completed!"
        echo ""
        echo "📱 Download the IPA from the Artifacts section above"
        echo ""
        echo "📋 Installation:"
        echo "1. Download the .ipa file"
        echo "2. Open TrollStore"
        echo "3. Import and install"
