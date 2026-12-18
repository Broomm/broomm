import 'dart:async';

import 'package:flutter/services.dart';

class DesktopHost {
  static const channel = MethodChannel('app.broomm/prototype');
  // A hidden launcher is normal during play. Only a known foreground owner
  // can tell us whether the emulator actually lost focus.
  final _focusQuery = Stopwatch();
  Future<int?> foregroundPid() async {
    if (_focusQuery.isRunning && _focusQuery.elapsedMilliseconds < 100)
      return null;
    _focusQuery
      ..reset()
      ..start();
    try {
      return await channel
          .invokeMethod<int>('foregroundPid')
          .timeout(const Duration(seconds: 1), onTimeout: () => null);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<bool> isFullscreen() async {
    try {
      return await channel.invokeMethod<bool>('isFullscreen') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> setExecutableIcon() async {
    try {
      return await channel.invokeMethod<bool>('setExecutableIcon') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> show({List<double>? frame, bool overlay = false}) async {
    try {
      await channel.invokeMethod<void>('show', {
        'frame': frame,
        'overlay': overlay,
      });
    } on MissingPluginException {
      /* Other hosts can preview Flutter UI. */
    }
  }

  Future<void> hide(int pid) async {
    try {
      await channel.invokeMethod<void>('hide', {'pid': pid});
    } on MissingPluginException {}
  }

  Future<void> showEmulatorMenu(Map<String, Object> target) =>
      channel.invokeMethod<void>('showEmulatorMenu', target);

  Future<void> yieldToEmulator(Map<String, Object> target) =>
      channel.invokeMethod<void>('yieldToEmulator', target);

  Future<void> hideLauncher() => channel.invokeMethod<void>('hide');

  Future<void> close() async {
    try {
      await channel.invokeMethod<void>('close');
    } on MissingPluginException {}
  }

  Future<Map<String, dynamic>?> gameWriter(String root) async {
    try {
      return await channel.invokeMapMethod<String, dynamic>('gameWriter', {
        'root': root,
      });
    } on MissingPluginException {
      return null;
    }
  }

  Future<void> controlGameWriter(String token, String action) =>
      channel.invokeMethod<void>('controlGameWriter', {
        'token': token,
        'action': action,
      });
}
