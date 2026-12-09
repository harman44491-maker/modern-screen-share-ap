# Implementation plan

## Phase 1 — Foundation
- Flutter Android + Windows UI
- Sender and receiver screens
- WebRTC peer-connection foundation
- Socket.IO signaling service scaffold

## Phase 2 — Android sender
- Android MediaProjection consent flow
- Screen video track and optional audio capture
- Foreground notification while sharing
- Rotation, stop-sharing, and lifecycle handling

## Phase 3 — Receiver devices
- Android phone receiver
- Android TV launcher and D-pad navigation
- Windows desktop capture and receiver rendering
- Full-screen viewing and quality selector

## Phase 4 — Offline discovery
- Local network service discovery
- Manual IP / PIN fallback
- LAN-only WebRTC negotiation without internet
- Hotspot tests across Android versions and Windows firewall

## Phase 5 — Internet connectivity
- HTTPS/WSS signaling deployment
- STUN + TURN configuration
- Expiring room credentials and authentication
- NAT and mobile-network tests

## Phase 6 — Release
- App icon, privacy notice, and permissions
- Android APK and TV compatibility testing
- Windows installer packaging
- Release checklist and update mechanism

A successful build is not equivalent to a successful screen-sharing test. Android MediaProjection, Windows capture, TV playback, LAN discovery, and internet NAT traversal each need physical-device validation.
