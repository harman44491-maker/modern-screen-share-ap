import 'dart:async';

import 'package:socket_io_client/socket_io_client.dart' as io;

/// Socket.IO room pairing. This exchanges room/PIN signalling only; media
/// capture and WebRTC offer/answer wiring are separate platform tasks.
class SignalingService {
  io.Socket? _socket;

  Future<Map<String, dynamic>> _request(
    String url,
    String event,
    Map<String, dynamic> payload,
  ) async {
    final socket = io.io(
      url.trim(),
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .disableReconnection()
          .setTimeout(10000)
          .build(),
    );
    _socket = socket;

    final connected = Completer<void>();
    socket.onConnect((_) {
      if (!connected.isCompleted) connected.complete();
    });
    socket.onConnectError((error) {
      if (!connected.isCompleted) {
        connected.completeError(Exception('Cannot connect to signaling server: $error'));
      }
    });
    socket.onError((error) {
      if (!connected.isCompleted) {
        connected.completeError(Exception('Signaling error: $error'));
      }
    });

    socket.connect();
    try {
      await connected.future.timeout(
        const Duration(seconds: 12),
        onTimeout: () => throw Exception('Connection timed out. Check server URL and network.'),
      );
      final response = Completer<Map<String, dynamic>>();
      socket.emitWithAck(event, payload, ack: (dynamic data) {
        if (response.isCompleted) return;
        if (data is Map) {
          response.complete(Map<String, dynamic>.from(data));
        } else {
          response.completeError(Exception('Invalid response from signaling server.'));
        }
      });
      return await response.future.timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Server did not respond. Please try again.'),
      );
    } catch (_) {
      socket.disconnect();
      _socket = null;
      rethrow;
    }
  }

  Future<String> createRoom(String url) async {
    final result = await _request(url, 'room:create', {});
    if (result['ok'] != true || result['pin'] == null) {
      throw Exception(result['error'] ?? 'Could not create a room.');
    }
    return result['pin'].toString();
  }

  Future<void> joinRoom(String url, String pin) async {
    final result = await _request(url, 'room:join', {'pin': pin});
    if (result['ok'] != true) {
      throw Exception(result['error'] ?? 'Could not join this room.');
    }
  }

  void disconnect() {
    _socket?.disconnect();
    _socket = null;
  }
}
