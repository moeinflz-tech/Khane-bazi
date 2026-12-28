import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AppMusic {
  AppMusic._();

  static final AppMusic instance = AppMusic._();

  final AudioPlayer _player = AudioPlayer();

  bool _enabled = true;
  bool _appInForeground = true;
  bool _started = false;
  bool _configured = false;

  bool get enabled => _enabled;

  Future<void> configure() async {
    if (_configured) return;
    _configured = true;

    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.setVolume(0.12);
    await _player.setAudioContext(
      const AudioContext(
        android: AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: false,
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.game,
          audioFocus: AndroidAudioFocus.gainTransientMayDuck,
        ),
      ),
    );
  }

  Future<void> start() async {
    if (_started) return;
    _started = true;

    try {
      await configure();

      if (_enabled && _appInForeground) {
        await _player.play(
          AssetSource('audio/calm_music.wav'),
          volume: 0.12,
        );
      }
    } catch (error) {
      debugPrint('Music could not start: $error');
    }
  }

  Future<void> setEnabled(bool value) async {
    _enabled = value;
    _started = true;

    try {
      await configure();

      if (!value || !_appInForeground) {
        await _player.pause();
      } else {
        await _player.resume();
      }
    } catch (error) {
      debugPrint('Music setting could not change: $error');
    }
  }

  Future<void> setAppInForeground(bool value) async {
    _appInForeground = value;

    if (!_started) return;

    try {
      if (!value || !_enabled) {
        await _player.pause();
      } else {
        await _player.resume();
      }
    } catch (error) {
      debugPrint('Music lifecycle update failed: $error');
    }
  }
}
