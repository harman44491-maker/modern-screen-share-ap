# Modren Screen Share AP

Cross-platform screen-sharing app project for Android phones, Android TV, and Windows PCs.

## Implemented in this branch
- Flutter home screen for sender and receiver roles.
- Signaling server health endpoint.
- Six-digit room creation and PIN joining through Socket.IO.
- Basic room lifecycle handling, peer limit, PIN validation, and room expiry.
- GitHub Actions build jobs for Android APK and Windows installer EXE.
- Render Blueprint for hosting the signaling server.

## Still in development — not yet a complete screen-sharing app
- Android MediaProjection screen capture and foreground-service lifecycle.
- Windows desktop screen capture.
- WebRTC offer/answer/ICE exchange wired into the app's signaling client.
- Live video rendering on receiving devices.
- QR-code scanning/pairing.
- Automatic LAN discovery and connection without manually entering a server IP.
- Production TURN service, authentication, abuse protection, and end-to-end device testing.
- Android TV remote-control navigation and physical TV testing.

The current PIN flow establishes a signaling room only. It does **not** yet transmit screen video.

## Connection modes

### Internet
Deploy the signaling server using the included `render.yaml` Blueprint, then enter the deployed HTTPS URL in both devices.

### Local Wi-Fi / mobile hotspot without internet
Run the signaling server on a computer connected to the same router or phone hotspot:
```bash
cd server
npm install
npm start
``
Find that computer's LAN IPv4 address and enter `http://LAN-IP:3000` on both devices. Keep both devices on the same Wi-Fi/hotspot network. The server computer must remain running.

## Build installers
GitHub Actions → **Build Android APK and Windows EXE**. Each successful run uploads:
- Android APK (phone launcher plus Android TV Leanback launcher category)
- Windows installer EXE

Artifacts are available from the successful workflow run for 14 days. A successful build confirms compilation only, not successful screen streaming on physical devices.

## Local Flutter development
Install Flutter stable, Android SDK, and Visual Studio with Desktop development with C++ for Windows builds.

```bash
flutter create . --platforms=android,windows
flutter pub get
flutter run
``

## Server deployment
The repository's `render.yaml` defines a Node web service rooted at `server/` with `/health` health checks. Review the service settings before deploying to a public network. The current server is a development signaling service and should not be exposed as a production service until authentication, rate limiting, and TURN/media security are completed.
