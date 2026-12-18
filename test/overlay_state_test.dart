import 'dart:async';

import 'package:broomm/src/app_model.dart';
import 'package:broomm/src/catalogue.dart';
import 'package:broomm/src/host.dart';
import 'package:broomm/src/pairing.dart';
import 'package:broomm/src/pairing_gestures.dart';
import 'package:broomm/src/session.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class RecordingHost extends DesktopHost {
  int? foreground;
  Completer<int?>? pendingFocus;
  @override
  Future<int?> foregroundPid() async =>
      pendingFocus == null ? foreground : await pendingFocus!.future;
  bool fullscreen = false;
  @override
  Future<bool> isFullscreen() async => fullscreen;
  int shown = 0, hidden = 0;
  @override
  Future<void> show({List<double>? frame, bool overlay = false}) async {
    shown++;
  }

  @override
  Future<void> hide(int pid) async {
    hidden++;
  }
}

class PausedSession extends GameSession {
  PausedSession() : super('/unused');
  Completer<void>? pauseAck;
  int commands = 0;
  final applied = <(List<PlayerAssignment>, bool)>[];
  final launchModes = <bool>[];
  bool alive = true, failCommands = false;
  @override
  bool get running => alive;
  @override
  Future<void> launch(TestGame selected, {bool fullscreen = false}) async {
    launchModes.add(fullscreen);
    alive = true;
    game = selected;
    status = null;
  }

  @override
  Future<void> waitFor(
    bool Function(BridgeStatus) ready, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    await pauseAck?.future;
  }

  @override
  Future<int> command(
    List<PlayerAssignment> players, {
    required bool active,
    bool quit = false,
  }) async {
    commands++;
    applied.add((List.of(players), active));
    if (failCommands) throw StateError('Command file is unavailable');
    return commands;
  }

  void exit(int code) {
    alive = false;
    onExit?.call(code);
  }

  void emit({
    String request = 'initial',
    int serial = 0,
    int paused = 1,
    List<Map<String, dynamic>>? devices,
    int? requestDevice,
    bool inputReady = true,
    bool blocked = true,
    bool gameWindowVisible = false,
    bool pauseRequestTimedOut = false,
    Map<String, dynamic>? loading,
  }) {
    status = BridgeStatus({
      'inputReady': inputReady,
      'protocol': 4,
      'pid': 123,
      'sample': 1,
      'ack': 1,
      'requestSerial': serial,
      'request': request,
      'requestDevice': requestDevice,
      'blocked': blocked,
      'gameWindowVisible': gameWindowVisible,
      'pauseRequestTimedOut': pauseRequestTimedOut,
      'paused': paused,
      'window': [0, 0, 1000, 720],
      'devices':
          devices ??
          [
            {'id': 10, 'name': 'Pad', 'buttons': 0, 'x': 0, 'y': 0},
          ],
      if (loading != null) 'loading': loading,
    });
    onStatus?.call(status!);
  }
}

class GamescopeSession extends PausedSession {
  int mapped = 0;
  bool Function(BridgeStatus)? condition;
  final visibility = Completer<void>();

  @override
  bool get gamescopeHandoff => true;

  @override
  Future<void> launcherMapped() async => mapped++;

  @override
  Future<void> waitFor(
    bool Function(BridgeStatus) ready, {
    Duration timeout = const Duration(seconds: 15),
  }) {
    condition = ready;
    return visibility.future;
  }
}

class MappingHost extends RecordingHost {
  final mapped = Completer<void>();

  @override
  Future<void> show({List<double>? frame, bool overlay = false}) async {
    await super.show(frame: frame, overlay: overlay);
    await mapped.future;
  }
}

class MacWindowSession extends PausedSession {
  static const target = <String, Object>{'pid': 123};
  final windowRequests = <bool>[];
  Completer<void>? restoredWindow;
  bool fullscreen = true, windowHidden = false;
  @override
  bool get macWindowResumePending => windowHidden;
  @override
  Map<String, Object>? get macWindowTarget => running ? target : null;

  @override
  Future<bool> switchMacWindow({required bool menu}) async {
    windowRequests.add(menu);
    if (!menu) await restoredWindow?.future;
    windowHidden = menu && fullscreen;
    return windowHidden;
  }
}

class MacWindowHost extends RecordingHost {
  final menuTargets = <Map<String, Object>>[];
  final resumeTargets = <Map<String, Object>>[];
  Completer<void>? menuVisible, gameVisible;
  Object? menuError;

  @override
  Future<void> showEmulatorMenu(Map<String, Object> target) async {
    menuTargets.add(target);
    if (menuError case final error?) throw error;
    await menuVisible?.future;
  }

  @override
  Future<void> yieldToEmulator(Map<String, Object> target) async {
    resumeTargets.add(target);
    await gameVisible?.future;
  }

  @override
  Future<void> hideLauncher() async => hidden++;
}

void main() {
  test(
    'focus loss pauses once, preserves mappings and requires explicit resume',
    () async {
      final session = PausedSession();
      final host = RecordingHost();
      final model = PrototypeModel('/unused', host: host, gameSession: session)
        ..screen = Screen.playing
        ..pairing = (Pairing(1)
          ..join(10)
          ..toggleLayout(10));
      addTearDown(model.dispose);
      Future<void> foreground(int? pid) async {
        host.foreground = pid;
        session.emit(blocked: false, paused: 0);
        await Future<void>.delayed(Duration.zero);
      }

      await foreground(777); // Still handing off from the launcher.
      await foreground(123);
      await foreground(null);
      expect(session.commands, 0);
      session.pauseAck = Completer<void>();
      await foreground(456);
      expect(session.applied.single.$2, isFalse);
      expect(host.shown, 0);
      session.emit();
      session.pauseAck!.complete();
      await Future<void>.delayed(Duration.zero);
      expect(model.screen, Screen.menu);
      expect(host.shown, 1);
      expect(model.canPlay, isTrue);
      await model.play();
      expect(model.screen, Screen.playing);
      expect(session.applied.last.$2, isTrue);
      expect(session.applied.last.$1.single.deviceId, 10);
      expect(session.applied.last.$1.single.swapFaces, isTrue);
      await foreground(456);
      expect(session.commands, 2);
      await foreground(123);
      await foreground(456);
      expect(session.commands, 3);
    },
  );

  test('a late focus result cannot replace a disconnect with a menu', () async {
    final session = PausedSession();
    final host = RecordingHost()..foreground = 123;
    final model = PrototypeModel('/unused', host: host, gameSession: session)
      ..screen = Screen.playing
      ..pairing = (Pairing(1)..join(10));
    addTearDown(model.dispose);
    session.emit(blocked: false, paused: 0);
    await Future<void>.delayed(Duration.zero);
    host.pendingFocus = Completer<int?>();
    session.emit(blocked: false, paused: 0);
    session.emit(request: 'disconnect', serial: 1, devices: []);
    host.pendingFocus!.complete(456);
    await Future<void>.delayed(Duration.zero);
    expect(model.screen, Screen.pairing);
    expect(model.pairing!.players, isEmpty);
    expect(session.commands, 0);
  });

  test('disconnect while already paused routes to pairing without a second request', () async {
    final session = PausedSession();
    final model =
        PrototypeModel('/unused', host: RecordingHost(), gameSession: session)
          ..screen = Screen.playing
          ..pairing = (Pairing(1)..join(10));
    addTearDown(model.dispose);
    session.emit(request: 'menu', serial: 1);
    await Future<void>.delayed(Duration.zero);
    expect(model.screen, Screen.menu);
    session.emit(request: 'menu', serial: 1, devices: []);
    expect(model.screen, Screen.pairing);
    expect(model.pairing!.players, isEmpty);
    expect(model.canPlay, isFalse);
  });

  testWidgets('a failed fullscreen query does not prevent a normal launch', (
    tester,
  ) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    final session = PausedSession()..alive = false;
    final model = PrototypeModel('/unused', gameSession: session);
    addTearDown(model.dispose);
    var queries = 0;
    messenger.setMockMethodCallHandler(DesktopHost.channel, (call) async {
      if (call.method == 'isFullscreen') {
        queries++;
        throw PlatformException(code: 'window_unavailable');
      }
      return null;
    });
    await model.select(testGames.first);
    expect(queries, 1);
    expect(session.launchModes, [false]);
    expect(model.error, isNull);
  });

  test(
    'each Play samples the launcher again after a fullscreen change',
    () async {
      final session = PausedSession()..alive = false;
      final host = RecordingHost()..fullscreen = true;
      final model = PrototypeModel('/unused', host: host, gameSession: session);
      await model.select(testGames.first);
      session.exit(0);
      host.fullscreen = false;
      await model.select(testGames.first);
      expect(session.launchModes, [true, false]);
      model.dispose();
    },
  );

  test('Cemu startup warning stays visible until pairing is ready', () async {
    final session = PausedSession()..alive = false;
    final host = RecordingHost();
    final model = PrototypeModel('/unused', host: host, gameSession: session);
    addTearDown(model.dispose);
    await model.select(
      const LaunchGame(
        'wiiu',
        'Game',
        'Wii U',
        'Cemu',
        'game.wua',
        1,
        0,
        target: ControllerTarget.wiiu,
      ),
    );
    session.onControlLost!('Waiting for DSU');
    session.emit(paused: 0, inputReady: false);
    expect(model.screen, Screen.loading);
    expect(model.error, 'Waiting for DSU');
    expect(session.running, isTrue);
    session.emit();
    await Future<void>.delayed(Duration.zero);
    expect(model.screen, Screen.pairing);
    expect(model.error, isNull);
  });

  test('a macOS visibility acknowledgement failure uses the overlay without a notice', () async {
    final session = MacWindowSession()..alive = false;
    final host = MacWindowHost()
      ..menuError = StateError(
        'macOS did not confirm the emulator window switch',
      );
    final model = PrototypeModel('/unused', host: host, gameSession: session);
    await model.select(testGames.first);
    session.emit();
    await Future<void>.delayed(Duration.zero);
    expect(host.shown, 2);
    expect(model.screen, Screen.pairing);
    expect(model.canPair, true);
    expect(model.error, isNull);
    model.dispose();
  });

  test(
    'a startup pause timeout surfaces recovery and a later pause opens pairing',
    () async {
      final session = MacWindowSession()..alive = false;
      final host = MacWindowHost();
      final model = PrototypeModel('/unused', host: host, gameSession: session);
      await model.select(testGames.first);
      session.emit(paused: 0, pauseRequestTimedOut: true);
      await Future<void>.delayed(Duration.zero);
      expect(model.error, contains('Press F5'));
      expect(model.screen, Screen.loading);
      expect(model.canPair, false);
      expect(host.shown, 2);
      session.emit(paused: 0, pauseRequestTimedOut: true);
      await Future<void>.delayed(Duration.zero);
      expect(host.shown, 2);
      session.emit();
      await Future<void>.delayed(Duration.zero);
      expect(model.error, isNull);
      expect(model.screen, Screen.pairing);
      expect(model.canPair, true);
      expect(host.menuTargets, [MacWindowSession.target]);
      model.dispose();
    },
  );

  test('Fullscreen startup waits for pause and the menu window handoff before enabling pairing', () async {
    final session = MacWindowSession()..alive = false;
    final host = MacWindowHost()..menuVisible = Completer<void>();
    final model = PrototypeModel('/unused', host: host, gameSession: session);
    await model.select(testGames.first);
    session.emit(paused: 0, blocked: false);
    expect(host.menuTargets, isEmpty);
    session.emit();
    await Future<void>.delayed(Duration.zero);
    expect(session.windowRequests, [true]);
    expect(host.menuTargets, [MacWindowSession.target]);
    expect(model.canPair, false);
    host.menuVisible!.complete();
    await Future<void>.delayed(Duration.zero);
    expect(model.screen, Screen.pairing);
    expect(model.canPair, true);
    model.dispose();
  });

  test('Fullscreen pause and resume wait for their controller and window acknowledgements', () async {
    final session = MacWindowSession()
      ..pauseAck = Completer<void>()
      ..restoredWindow = Completer<void>();
    final host = MacWindowHost()..gameVisible = Completer<void>();
    final model = PrototypeModel('/unused', host: host, gameSession: session)
      ..screen = Screen.playing
      ..pairing = (Pairing(1)..join(10));
    session.emit(request: 'menu', serial: 1);
    expect(host.menuTargets, isEmpty);
    session.pauseAck!.complete();
    await Future<void>.delayed(Duration.zero);
    expect(host.menuTargets, [MacWindowSession.target]);
    final resume = model.play();
    await Future<void>.delayed(Duration.zero);
    expect(host.resumeTargets, [MacWindowSession.target]);
    expect(session.applied, isEmpty);
    expect(host.hidden, 0);
    expect(model.screen, Screen.menu);
    host.gameVisible!.complete();
    await Future<void>.delayed(Duration.zero);
    expect(session.applied, isEmpty);
    expect(host.hidden, 0);
    session.restoredWindow!.complete();
    await resume;
    expect(session.windowRequests, [true, false]);
    expect(session.applied.single.$2, true);
    expect(host.hidden, 1);
    expect(model.screen, Screen.playing);
    model.dispose();
  });

  test('a failed fullscreen window return closes the gameplay gate and shows pairing again', () async {
    final session = MacWindowSession()..windowHidden = true;
    final host = MacWindowHost()..gameVisible = Completer<void>();
    final model = PrototypeModel('/unused', host: host, gameSession: session)
      ..screen = Screen.menu
      ..pairing = (Pairing(1)..join(10));
    session.emit();
    final resume = model.play();
    await Future<void>.delayed(Duration.zero);
    host.gameVisible!.completeError(StateError('Activation refused'));
    await resume;
    expect(session.applied.map((a) => a.$2), [false]);
    expect(host.menuTargets, [MacWindowSession.target]);
    expect(model.screen, Screen.pairing);
    expect(model.error, contains('Activation refused'));
    model.dispose();
  });

  test(
    'a windowed launch uses the overlay until the game enters fullscreen',
    () async {
      final session = MacWindowSession()
        ..alive = false
        ..fullscreen = false;
      final host = MacWindowHost();
      final model = PrototypeModel('/unused', host: host, gameSession: session);
      await model.select(testGames.first);
      session.emit();
      await Future<void>.delayed(Duration.zero);
      expect(model.screen, Screen.pairing);
      expect(host.menuTargets, isEmpty);
      model.pairing!.join(10);
      await model.play();
      expect(model.screen, Screen.playing);
      expect(host.resumeTargets, isEmpty);

      session.fullscreen = true;
      session.emit(request: 'menu', serial: 1);
      await Future<void>.delayed(Duration.zero);
      expect(host.menuTargets, [MacWindowSession.target]);
      await model.play();
      expect(host.resumeTargets, [MacWindowSession.target]);
      expect(session.windowRequests, [true, true, false]);
      expect(model.screen, Screen.playing);
      model.dispose();
    },
  );

  test('Gamescope publishes handoff only after the launcher maps', () async {
    final session = GamescopeSession(), host = MappingHost();
    final model = PrototypeModel('/unused', host: host, gameSession: session)
      ..screen = Screen.playing
      ..pairing = (Pairing(1)..join(10));
    session.emit(request: 'menu', serial: 1);
    expect(session.mapped, 0);
    session.visibility.complete();
    await Future<void>.delayed(Duration.zero);
    expect(host.shown, 1);
    expect(session.mapped, 0);
    host.mapped.complete();
    await Future<void>.delayed(Duration.zero);
    expect(session.mapped, 1);
    expect(model.screen, Screen.menu);
  });

  test(
    'Gamescope keeps launcher visible until the game window is ready',
    () async {
      final session = GamescopeSession(), host = RecordingHost();
      final model = PrototypeModel('/unused', host: host, gameSession: session)
        ..screen = Screen.menu
        ..pairing = (Pairing(1)..join(10));
      session.emit();
      final play = model.play();
      await Future<void>.delayed(Duration.zero);
      session.emit(paused: 0, blocked: false);
      expect(session.condition!(session.status!), isFalse);
      expect(host.hidden, 0);
      session.emit(paused: 0, blocked: false, gameWindowVisible: true);
      expect(session.condition!(session.status!), isTrue);
      session.visibility.complete();
      await play;
      expect(host.hidden, 1);
      expect(model.screen, Screen.playing);
    },
  );

  test(
    'startup waits for input discovery and pause before exposing join actions',
    () async {
      final session = PausedSession()..alive = false;
      final host = RecordingHost();
      final model = PrototypeModel('/unused', host: host, gameSession: session);
      await model.select(testGames.first);
      expect(model.screen, Screen.loading);
      expect(model.canPair, false);
      session.emit(inputReady: false, paused: -1);
      expect(model.screen, Screen.loading);
      session.emit(inputReady: true, paused: 0);
      expect(model.screen, Screen.loading);
      session.emit(inputReady: true, paused: 1, blocked: false);
      expect(model.screen, Screen.loading);
      final held = [
        {
          'id': 10,
          'name': 'Pad',
          'buttons': (1 << 9) | (1 << 10),
          'x': 0,
          'y': 0,
        },
      ];
      session.emit(devices: held);
      await Future<void>.delayed(Duration.zero);
      expect(model.screen, Screen.pairing);
      expect(model.canPair, true);
      session.emit(devices: held);
      expect(model.pairing!.players, isEmpty);
      session.emit();
      session.emit(devices: held);
      expect(model.pairing!.players.single.deviceId, 10);
    },
  );
  test('initial control failure stays on loading and recovers only after readiness', () async {
    final session = PausedSession()..alive = false;
    final model = PrototypeModel(
      '/unused',
      host: RecordingHost(),
      gameSession: session,
    );
    await model.select(testGames.first);
    session.onControlLost?.call('Bridge unavailable');
    expect(model.screen, Screen.loading);
    expect(model.canPair, false);
    session.emit(inputReady: false);
    await Future<void>.delayed(Duration.zero);
    expect(model.screen, Screen.loading);
    session.emit();
    await Future<void>.delayed(Duration.zero);
    expect(model.screen, Screen.pairing);
    expect(model.canPair, true);
  });
  test(
    'exit before startup readiness cannot reveal stale pairing afterward',
    () async {
      final session = PausedSession()..alive = false;
      final model = PrototypeModel(
        '/unused',
        host: RecordingHost(),
        gameSession: session,
      );
      await model.select(testGames.first);
      session.exit(1);
      session.emit();
      await Future<void>.delayed(Duration.zero);
      expect(model.screen, Screen.library);
      expect(model.busy, false);
      expect(model.pairing, isNull);
    },
  );
  test('native gyro request applies once while playing and keeps accelerometer policy independent', () async {
    final session = PausedSession(), host = RecordingHost();
    final model = PrototypeModel('/unused', host: host, gameSession: session)
      ..screen = Screen.playing;
    model.pairing = Pairing(2, target: ControllerTarget.wii)..join(10);
    session.emit(paused: 0);
    session.emit(request: 'gyro', serial: 1, requestDevice: 10);
    await Future<void>.delayed(Duration.zero);
    expect(model.pairing!.players.single.gyroEnabled, false);
    expect(session.applied.map((a) => a.$2), [false, true]);
    expect(session.applied.every((a) => !a.$1.single.gyroEnabled), true);
    expect(host.shown, 0);
    expect(model.screen, Screen.playing);
    session.emit(request: 'gyro', serial: 1, requestDevice: 10);
    expect(session.commands, 2);
  });
  test(
    'disconnect during a gyro update never resumes the interrupted game',
    () async {
      final session = PausedSession()..pauseAck = Completer<void>();
      final model = PrototypeModel(
        '/unused',
        host: RecordingHost(),
        gameSession: session,
      )..screen = Screen.playing;
      model.pairing = Pairing(2, target: ControllerTarget.wii)..join(10);
      session.emit(request: 'gyro', serial: 1, requestDevice: 10);
      session.emit(request: 'disconnect', serial: 2, devices: []);
      session.pauseAck!.complete();
      await Future<void>.delayed(Duration.zero);
      expect(session.applied.any((a) => a.$2), false);
      expect(model.screen, Screen.pairing);
      expect(model.busy, false);
    },
  );
  test('failed gyro publication remains in recoverable pairing', () async {
    final session = PausedSession()..failCommands = true;
    final host = RecordingHost();
    final model = PrototypeModel('/unused', host: host, gameSession: session)
      ..screen = Screen.playing;
    model.pairing = Pairing(2)..join(10);
    session.emit(request: 'gyro', serial: 1, requestDevice: 10);
    await Future<void>.delayed(Duration.zero);
    expect(model.screen, Screen.pairing);
    expect(model.error, contains('Could not apply gyro'));
    expect(model.busy, false);
    expect(host.shown, 1);
  });
  for (final target in [ControllerTarget.wii, ControllerTarget.ps3]) {
    test(
      'raw pairing chords keep face swaps and supported controller types independent for $target',
      () {
        final session = PausedSession();
        final model = PrototypeModel(
          '/unused',
          host: RecordingHost(),
          gameSession: session,
        )..screen = Screen.pairing;
        model.pairing = Pairing(4, target: target);
        void input(int bits, {int rt = 0}) => session.emit(
          devices: [
            {
              'id': 10,
              'name': 'Pad',
              'buttons': bits,
              'x': 0,
              'y': 0,
              'rt': rt,
            },
          ],
        );
        input(0);
        input((1 << 9) | (1 << 10));
        expect(model.pairing!.players.length, 1);
        final face = model.pairing!.players.single.swapFaces;
        input(0);
        input((1 << 9) | (1 << 10));
        final mode = model.pairing!.players.single.wiiMode;
        expect(
          mode,
          target == ControllerTarget.wii ? WiiMode.sideways : WiiMode.nunchuk,
        );
        expect(model.pairing!.players.single.swapFaces, face);
        input(0);
        input((1 << 7) | (1 << 10));
        expect(model.pairing!.players.single.wiiMode, mode);
        expect(model.pairing!.players.single.swapFaces, !face);
        input(0);
        input(1 << 7, rt: 32767);
        expect(model.pairing!.players.single.gyroEnabled, false);
        expect(model.pairing!.players.single.swapFaces, !face);
        expect(model.pairing!.players.single.wiiMode, mode);
        expect(session.commands, 0);
      },
    );
  }
  test(
    'input uncertainty opens pairing without removing a connected player',
    () async {
      final host = RecordingHost(), session = PausedSession();
      final model = PrototypeModel('/unused', host: host, gameSession: session);
      model.screen = Screen.playing;
      model.pairing = Pairing(4)..join(10);
      session.emit(request: 'input-error', serial: 1);
      await Future<void>.delayed(Duration.zero);
      expect(model.screen, Screen.pairing);
      expect(model.pairing!.players.single.deviceId, 10);
      expect(model.notice, contains('could not be read safely'));
      expect(host.shown, 1);
    },
  );
  test(
    'lost bridge clears an unfinished hold before a held controller recovers',
    () {
      final session = PausedSession();
      final model = PrototypeModel(
        '/unused',
        host: RecordingHost(),
        gameSession: session,
      );
      model.screen = Screen.pairing;
      model.pairing = Pairing(1)..join(10);
      const neutral = ControllerDevice(10, 'Pad', 0, 0, 0),
          held = ControllerDevice(10, 'Pad', 64, 0, 0);
      model.gestures.update([neutral], {10}, Duration.zero, enabled: true);
      model.gestures.update(
        [held],
        {10},
        const Duration(milliseconds: 100),
        enabled: true,
      );
      session.onControlLost!('Controller bridge lost');
      expect(
        model.gestures.update(
          [held],
          {10},
          const Duration(seconds: 10),
          enabled: true,
        ),
        isEmpty,
      );
      model.gestures.update(
        [neutral],
        {10},
        const Duration(seconds: 11),
        enabled: true,
      );
      model.gestures.update(
        [held],
        {10},
        const Duration(seconds: 12),
        enabled: true,
      );
      expect(
        model.gestures.update(
          [held],
          {10},
          const Duration(seconds: 13),
          enabled: true,
        ),
        [(10, PairingAction.play)],
      );
    },
  );
  test(
    'lost bridge returns pairing without claiming pause or ending the writer',
    () async {
      final host = RecordingHost(), session = PausedSession();
      final model = PrototypeModel('/unused', host: host, gameSession: session);
      model.screen = Screen.playing;
      model.pairing = Pairing(2)..join(10);
      session.status = null;
      session.onControlLost?.call('Pause could not be confirmed');
      await Future<void>.delayed(Duration.zero);
      expect(model.screen, Screen.pairing);
      expect(model.canPlay, isFalse);
      expect(session.running, isTrue);
      expect(model.pairing!.players.single.deviceId, 10);
      expect(host.shown, 1);
      expect(session.commands, 1);
    },
  );
  test(
    'logging failures are visible without stealing gameplay focus',
    () async {
      final host = RecordingHost(), session = PausedSession();
      final model = PrototypeModel('/unused', host: host, gameSession: session);
      model.screen = Screen.playing;
      session.onProblem?.call('Session logging failed');
      expect(model.screen, Screen.playing);
      expect(model.error, contains('logging'));
      expect(host.shown, 0);
    },
  );
  for (final code in [0, 1]) {
    test(
      'exit $code during a pending pause returns to a usable library',
      () async {
        final host = RecordingHost(), session = PausedSession();
        final model = PrototypeModel(
          '/unused',
          host: host,
          gameSession: session,
        );
        model.screen = Screen.playing;
        model.pairing = Pairing(4)..join(10);
        session.pauseAck = Completer<void>();
        session.emit(request: 'menu', serial: 1);
        session.exit(code);
        session.pauseAck!.completeError(StateError('The emulator exited'));
        await Future<void>.delayed(Duration.zero);
        expect(model.screen, Screen.library);
        expect(model.busy, isFalse);
        expect(model.pairing, isNull);
        expect(host.shown, 1);
        expect(model.error != null, code != 0);
        await model.select(testGames.first);
        expect(model.screen, Screen.loading);
        expect(model.error, isNull);
        session.emit();
        await Future<void>.delayed(Duration.zero);
        expect(model.screen, Screen.pairing);
      },
    );
  }
  test(
    'exit during Apply cannot hide the library or send a stale rollback',
    () async {
      final host = RecordingHost(), session = PausedSession();
      final model = PrototypeModel('/unused', host: host, gameSession: session);
      model.screen = Screen.pairing;
      model.pairing = Pairing(1)..join(10);
      session.emit();
      session.pauseAck = Completer<void>();
      final applying = model.play();
      await Future<void>.delayed(Duration.zero);
      session.exit(1);
      session.pauseAck!.completeError(StateError('The emulator exited'));
      await applying;
      expect(model.screen, Screen.library);
      expect(model.busy, isFalse);
      expect(session.commands, 1);
      expect(host.hidden, 0);
      expect(host.shown, 1);
    },
  );
  test('failed Apply and failed pause rollback leave pairing usable', () async {
    final host = RecordingHost(), session = PausedSession();
    final model = PrototypeModel('/unused', host: host, gameSession: session);
    model.screen = Screen.pairing;
    model.pairing = Pairing(1)..join(10);
    session.emit();
    session.failCommands = true;
    await model.play();
    expect(model.screen, Screen.pairing);
    expect(model.busy, isFalse);
    expect(model.error, contains('Could not request pause'));
    expect(host.shown, 1);
    session.failCommands = false;
    await model.play();
    expect(model.screen, Screen.playing);
    expect(host.hidden, 1);
  });
  test('menu presentation waits for pause acknowledgement and ignores duplicate events', () async {
    final host = RecordingHost(), session = PausedSession();
    final model = PrototypeModel('/unused', host: host, gameSession: session);
    model.screen = Screen.playing;
    model.pairing = Pairing(4)..join(10);
    session.pauseAck = Completer<void>();
    session.emit(request: 'menu', serial: 1);
    expect(model.busy, isTrue);
    expect(host.shown, 0);
    session.pauseAck!.complete();
    await Future<void>.delayed(Duration.zero);
    expect(model.screen, Screen.menu);
    expect(host.shown, 1);
    expect(model.busy, isFalse);
    session.emit(request: 'menu', serial: 1);
    await Future<void>.delayed(Duration.zero);
    expect(host.shown, 1);
  });
  test(
    'disconnect opens shared pairing and retains the connected player',
    () async {
      final host = RecordingHost(), session = PausedSession();
      final model = PrototypeModel('/unused', host: host, gameSession: session);
      model.screen = Screen.playing;
      model.pairing = Pairing(4)
        ..join(10)
        ..join(11);
      session.emit(
        request: 'disconnect',
        serial: 1,
        devices: [
          {'id': 11, 'name': 'Other pad', 'buttons': 0, 'x': 0, 'y': 0},
        ],
      );
      await Future<void>.delayed(Duration.zero);
      expect(model.screen, Screen.pairing);
      expect(model.pairing!.players.single.deviceId, 11);
      expect(model.notice, contains('disconnected'));
      expect(session.commands, 0);
      expect(host.shown, 1);
    },
  );
  test('Start cannot launch or apply while native pause is unknown', () async {
    final session = PausedSession();
    final model = PrototypeModel(
      '/unused',
      host: RecordingHost(),
      gameSession: session,
    );
    model.screen = Screen.pairing;
    model.pairing = Pairing(1)..join(10);
    session.emit(paused: -1);
    session.emit(
      paused: -1,
      devices: [
        {'id': 10, 'name': 'Pad', 'buttons': 64, 'x': 0, 'y': 0},
      ],
    );
    await Future<void>.delayed(Duration.zero);
    expect(model.canPlay, isFalse);
    expect(session.commands, 0);
  });
}
