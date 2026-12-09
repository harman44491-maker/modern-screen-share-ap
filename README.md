# Modren Screen Share AP

Cross-platform screen-sharing starter for Android phones, Android TV, and Windows.

## Current status
This repository contains the initial Flutter UI, a WebRTC peer-connection foundation, and a Socket.IO signaling-server scaffold. It is **not yet a finished screen-sharing product**: platform screen capture, live sender/receiver wiring, QR pairing, LAN discovery, TURN configuration, and end-to-end tests remain to be implemented.

## Modes planned
- Local Wi-Fi / hotspot without internet
- Internet connections through signaling + WebRTC ICE/STUN/TURN
- Android ↔ Android, Android ↔ Android TV, Android ↔ Windows, Windows ↔ Windows

## Build artifacts
GitHub Actions builds:
- Android APK (phone + Android TV launcher entry)
- Windows installer EXE (Inno Setup)

Open **Actions → Build Android APK and Windows EXE → Run workflow**. Artifacts are attached to each successful run.

## Local development
Install Flutter stable, Android SDK, and (for Windows) Visual Studio with Desktop development with C++.

```bash
flutter create . --platforms=android,windows
flutter pub get
flutter run
```

Signaling server:
```bash
cd server
npm install
npm start
```

## Important
A successful CI build confirms compilation only; it does not prove screen sharing works on physical devices. Android capture requires the system MediaProjection consent prompt. Windows desktop capture and Android TV remote navigation need platform-specific implementation and testing. Internet mode requires HTTPS/WSS signaling and a production TURN server. LAN mode must work without a cloud server.
