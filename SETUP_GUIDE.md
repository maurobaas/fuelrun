# FuelRun - iPhone Install Guide (from Windows)

This guide gets FuelRun built in the cloud and installed on your iPhone.
No Mac needed - GitHub Actions builds it for free.

---

## Overview

```
Your Windows PC → push code to GitHub → GitHub Actions (free Mac in cloud)
→ builds .ipa file → you download it → install on iPhone via AltStore
```

---

## Step 1: Apple Developer Account Setup

You need a paid Apple Developer account ($99/year).

1. Go to https://developer.apple.com/programs/
2. Enroll with your Apple ID
3. Pay the $99/year fee
4. Wait for approval (usually instant)

---

## Step 2: Register Your iPhone

1. Connect your iPhone to your PC with a USB cable
2. Install iTunes from Microsoft Store if you don't have it
3. Open iTunes → click the phone icon → note your **UDID**
   (Click on "Serial Number" until it shows "UDID", then right-click → Copy)
4. Go to https://developer.apple.com/account/resources/devices/list
5. Click **+** → Enter a name and paste your UDID → Register

---

## Step 3: Create a Certificate

### 3a: Create a Certificate Signing Request (CSR)

Since you're on Windows, use this online tool OR OpenSSL:

**Using OpenSSL (Git Bash has it):**
```bash
# Generate private key
openssl genrsa -out fuelrun_key.key 2048

# Generate CSR
openssl req -new -key fuelrun_key.key -out fuelrun.csr -subj "/CN=FuelRun/O=maurobaas"
```

### 3b: Upload CSR to Apple

1. Go to https://developer.apple.com/account/resources/certificates/add
2. Select **Apple Distribution**
3. Upload your `fuelrun.csr` file
4. Download the resulting `.cer` file

### 3c: Convert to .p12

```bash
# Convert Apple's .cer to .pem
openssl x509 -inform DER -in distribution.cer -out distribution.pem

# Create .p12 bundle (it will ask you to set a password - REMEMBER IT)
openssl pkcs12 -export -out fuelrun_cert.p12 -inkey fuelrun_key.key -in distribution.pem
```

---

## Step 4: Create a Provisioning Profile

1. Go to https://developer.apple.com/account/resources/profiles/add
2. Select **Ad Hoc**
3. Select App ID: create a new one if needed:
   - Description: "FuelRun"
   - Bundle ID: Explicit → `com.fuelrun.app`
4. Select the certificate you just created
5. Select your registered device
6. Name it: "FuelRun AdHoc"
7. Download the `.mobileprovision` file

---

## Step 5: Add Secrets to GitHub

You need to add 5 secrets to your GitHub repo:

1. Go to https://github.com/maurobaas/fuelrun/settings/secrets/actions
2. Click **New repository secret** for each:

| Secret Name                  | Value                                                    |
|------------------------------|----------------------------------------------------------|
| `CERTIFICATE_BASE64`         | Run: `base64 -i fuelrun_cert.p12` and paste the output   |
| `CERTIFICATE_PASSWORD`       | The password you set when creating the .p12               |
| `PROVISION_PROFILE_BASE64`   | Run: `base64 -i FuelRun_AdHoc.mobileprovision` and paste |
| `DEVELOPMENT_TEAM`           | Your 10-character Team ID from developer.apple.com/account → Membership |
| `PROVISIONING_PROFILE_NAME`  | "FuelRun AdHoc" (the name you gave the profile)          |
| `KEYCHAIN_PASSWORD`          | Any random password (e.g., "build123")                    |

**To base64 encode files on Windows (Git Bash):**
```bash
base64 -w 0 fuelrun_cert.p12
base64 -w 0 FuelRun_AdHoc.mobileprovision
```

---

## Step 6: Trigger the Build

1. Go to https://github.com/maurobaas/fuelrun/actions
2. Click "Build FuelRun iOS" workflow
3. Click "Run workflow" → "Run workflow"
4. Wait ~10 minutes for it to finish (green checkmark)
5. Click the completed run → scroll down → download **FuelRun.ipa**

---

## Step 7: Install on iPhone

### Option A: AltStore (Recommended for Windows)

1. Download AltStore for Windows: https://altstore.io
2. Install AltStore on your PC
3. Connect your iPhone via USB
4. Open AltStore → it installs AltStore app on your iPhone
5. On your iPhone: Open AltStore → My Apps → tap **+** → select the FuelRun.ipa
6. Done! FuelRun is on your home screen.

### Option B: Apple Configurator (if you find a Mac later)

1. Install Apple Configurator 2 from Mac App Store
2. Connect iPhone via USB
3. Drag the .ipa onto your device

### Option C: Diawi (quick wireless install)

1. Go to https://www.diawi.com
2. Upload the FuelRun.ipa
3. It gives you a link/QR code
4. Open the link on your iPhone → Install
5. Go to Settings → General → VPN & Device Management → Trust the certificate

---

## Troubleshooting

**Build fails with signing error:**
- Double-check all 6 GitHub secrets are set correctly
- Make sure the provisioning profile includes your device UDID
- Make sure the bundle ID matches: `com.fuelrun.app`

**App won't install on iPhone:**
- Your device UDID must be in the provisioning profile
- Ad-hoc profiles support up to 100 devices

**App crashes on launch:**
- Make sure you're on iOS 17.0 or later
- Check Settings → General → About → iOS Version

**AltStore won't install:**
- Make sure iTunes is installed (Microsoft Store version)
- Try restarting both your PC and iPhone
- Make sure your iPhone trusts this computer
