import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;

/// WebRTC session foundation. Platform capture is separate because Android
/// MediaProjection and Windows desktop capture have different lifecycles.
class SessionService {
  rtc.RTCPeerConnection? _peer;
  rtc.MediaStream? _localStream;

  Future<void> createPeerConnection({
    required void Function(rtc.RTCIceCandidate candidate) onIceCandidate,
    required void Function(rtc.MediaStream stream) onRemoteStream,
  }) async {
    final config = <String, dynamic>{
      'iceServers': [
        {'urls': 'stun:stun.l.google.com:19302'},
      ],
      'sdpSemantics': 'unified-plan',
    };

    _peer = await rtc.createPeerConnection(config);
    _peer!.onIceCandidate = onIceCandidate;
    _peer!.onTrack = (event) {
      if (event.streams.isNotEmpty) onRemoteStream(event.streams.first);
    };
  }

  Future<void> addLocalStream(rtc.MediaStream stream) async {
    _localStream = stream;
    for (final track in stream.getTracks()) {
      await _peer?.addTrack(track, stream);
    }
  }

  Future<rtc.RTCSessionDescription> createOffer() async {
    final offer = await _peer!.createOffer({
      'offerToReceiveAudio': true,
      'offerToReceiveVideo': true,
    });
    await _peer!.setLocalDescription(offer);
    return offer;
  }

  Future<void> setRemoteDescription(
    rtc.RTCSessionDescription description,
  ) async {
    await _peer?.setRemoteDescription(description);
  }

  Future<void> addIceCandidate(rtc.RTCIceCandidate candidate) async {
    await _peer?.addCandidate(candidate);
  }

  Future<void> dispose() async {
    await _localStream?.dispose();
    await _peer?.close();
    _peer = null;
    _localStream = null;
  }
}
