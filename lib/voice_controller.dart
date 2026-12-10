import 'package:flutter/services.dart';

class VoiceController {
  static const MethodChannel _channel = MethodChannel('com.izer.kidvoice/audio');
  bool _isRunning = false;

  bool get isRunning => _isRunning;

  Future<void> start({required double pitch}) async {
    final bool started = await _channel.invokeMethod<bool>(
          'start',
          <String, Object>{'pitch': pitch},
        ) ??
        false;
    _isRunning = started;
  }

  Future<void> stop() async {
    await _channel.invokeMethod<void>('stop');
    _isRunning = false;
  }

  Future<void> setPitch(double pitch) async {
    await _channel.invokeMethod<void>(
      'setPitch',
      <String, Object>{'pitch': pitch},
    );
  }

  Future<void> dispose() async {
    if (_isRunning) {
      try {
        await stop();
      } on PlatformException {
        _isRunning = false;
      }
    }
  }
}
