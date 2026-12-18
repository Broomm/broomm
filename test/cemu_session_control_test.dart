import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:broomm/src/cemu_process.dart';
import 'package:broomm/src/cemu_session_control.dart';
import 'package:broomm/src/pairing.dart';
import 'package:broomm/src/remote/cemu_sources.dart';
import 'package:broomm/src/remote/protocol.dart';
import 'package:broomm/src/session.dart';
import 'package:flutter_test/flutter_test.dart';

class NativeCemu implements CemuControlProcess {
  Completer<bool>? heldPause;
  final pauseEntered = Completer<void>();
  bool paused = false, freezeSample = false;
  String title = '0005000010101000';
  bool applicationReady = true, idle = false;
  int revision = 1;
  int sample = 0;
  final commands = <(bool, bool)>[];
  @override
  int get pid => 123;
  @override
  Map<String, Object> get target => {
    'pid': pid,
    'birth': '456',
    'name': 'Cemu',
  };
  @override
  Future<void> admit() async {}
  @override
  Future<Map<String, dynamic>?> receipt() async => {
    'pid': pid,
    'ack': revision,
    'title': title,
    'applicationReady': applicationReady,
    'idle': idle,
    'sample': freezeSample ? sample : ++sample,
  };
  @override
  Future<int> command({required bool active, bool quit = false}) async {
    commands.add((active, quit));
    return ++revision;
  }

  @override
  Future<bool> state({bool? paused}) async {
    if (paused == true && !pauseEntered.isCompleted) pauseEntered.complete();
    if (paused == true && heldPause != null) {
      this.paused = await heldPause!.future;
      heldPause = null;
    } else if (paused != null)
      this.paused = paused;
    return this.paused;
  }
}

Future<void> until(bool Function() predicate) async {
  final end = DateTime.now().add(const Duration(seconds: 2));
  while (!predicate()) {
    if (DateTime.now().isAfter(end))
      fail('Cemu control did not reach the expected observable state.');
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late CemuControllerSources sources;
  late CemuSessionControl control;
  late NativeCemu native;
  late RawDatagramSocket reader;
  var now = 0;
  final statuses = <BridgeStatus>[], problems = <String>[];
  void subscribe() {
    const packet = '44535543e9030c00d8c84d2204030201020010000100000000000000';
    reader.send(
      Uint8List.fromList([
        for (var i = 0; i < packet.length; i += 2)
          int.parse(packet.substring(i, i + 2), radix: 16),
      ]),
      InternetAddress.loopbackIPv4,
      control.input.port!,
    );
  }

  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(CemuProcess.channel, (_) async => null);
    now = 0;
    statuses.clear();
    problems.clear();
    sources = CemuControllerSources(milliseconds: () => now);
    native = NativeCemu()..heldPause = Completer<bool>();
    control = CemuSessionControl(
      sources,
      '0005000010101000',
      changed: statuses.add,
      problem: problems.add,
    );
    await control.prepare();
    await control.attach(native);
    reader = await RawDatagramSocket.bind(InternetAddress.loopbackIPv4, 0);
  });
  tearDown(() async {
    if (native.heldPause?.isCompleted == false)
      native.heldPause!.complete(true);
    await control.close();
    reader.close();
    await sources.close();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(CemuProcess.channel, null);
  });
  void refreshPad() {
    sources.update(
      remote: false,
      device: 'local',
      pad: RemotePad.neutral,
      connected: true,
    );
  }

  Future<void> play() async {
    subscribe();
    native.heldPause!.complete(true);
    refreshPad();
    await until(() => statuses.any((s) => s.inputReady));
    await control.command([
      PlayerAssignment(control.devices.single.id),
    ], active: true);
  }

  for (final mode in WiiUController.values) {
    test(
      '${mode.label} forwards buttons and only GamePad carries touch',
      () async {
        await control.close();
        control = CemuSessionControl(
          sources,
          native.title,
          controller: mode,
          changed: statuses.add,
          problem: problems.add,
        );
        await control.prepare();
        await control.attach(native);
        await play();
        final connected = Completer<void>();
        final report = Completer<Uint8List>();
        reader.listen((event) {
          if (event != RawSocketEvent.read) return;
          for (
            var packet = reader.receive();
            packet != null;
            packet = reader.receive()
          ) {
            final bytes = packet.data;
            if (bytes.length == 100 &&
                bytes[31] == 1 &&
                !connected.isCompleted) {
              connected.complete();
            }
            if (bytes.length == 100 &&
                bytes[37] & 0x40 != 0 &&
                !report.isCompleted) {
              report.complete(bytes);
            }
          }
        });
        // Touch is cancelled while the DSU source is still gated.
        await connected.future.timeout(const Duration(seconds: 2));
        sources.touch(const RemoteTouch(true, 200, 100));
        sources.update(
          remote: false,
          device: 'local',
          pad: RemotePad(1, RemotePad.neutral.axes),
          connected: true,
        );
        final data = await report.future.timeout(const Duration(seconds: 2));
        expect(data[56], mode == WiiUController.gamePad ? 1 : 0);
        expect(problems, isEmpty);
      },
    );
  }

  Future<void> observe(int time, String title) async {
    now = time;
    refreshPad();
    native.title = title;
    // The fixture increments its sample before the asynchronous receipt
    // reaches session control. Wait for the resulting host status instead.
    final before = statuses.length;
    await until(() => statuses.length > before);
  }

  test(
    'missing titles separated by gameplay or a lost window do not end play',
    () async {
      await play();
      native.idle = true;
      await observe(1, '0000000000000000');
      await observe(300, '0005000010101000');
      await observe(2100, '0000000000000000');
      native.applicationReady = false;
      await observe(4200, '0000000000000000');
      native.applicationReady = true;
      await observe(4300, '0005000010101000');
      expect(native.commands, [(true, false)]);
      expect(statuses.last.blocked, isFalse);
      expect(problems, isEmpty);
    },
  );

  test('a running game without an FPS caption stays open', () async {
    await play();
    await observe(1, '0000000000000000');
    await observe(5000, '0000000000000000');
    await observe(5100, '0005000010101000');
    expect(native.commands, [(true, false)]);
    expect(problems, isEmpty);
  });

  test(
    'sustained return to the Cemu application requests one normal close',
    () async {
      await play();
      native.idle = true;
      await observe(1, '0000000000000000');
      await observe(2000, '0000000000000000');
      expect(native.commands, [(true, false)]);
      await observe(2001, '0000000000000000');
      await observe(4100, '0000000000000000');
      expect(native.commands, [(true, false), (false, true)]);
    },
  );

  test(
    'startup reports a missing game once and accepts a late ready title',
    () async {
      native.title = '0000000000000000';
      now = 90000;
      await until(() => problems.isNotEmpty);
      await observe(96000, '0000000000000000');
      expect(problems.single, contains('game'));
      expect(native.commands, isEmpty);
      subscribe();
      native.heldPause!.complete(true);
      native.title = '0005000010101000';
      await until(() => statuses.last.inputReady);
      expect(native.paused, isTrue);
    },
  );

  test(
    'a changed nonzero title blocks gameplay without closing the new title',
    () async {
      await play();
      await observe(100, '0005000012345678');
      expect(problems.single, contains('changed'));
      expect(statuses.last.blocked, isTrue);
      expect(native.commands, [(true, false)]);
    },
  );

  test(
    'startup with the right title but no DSU reader remains cancellable',
    () async {
      now = 90000;
      await until(() => problems.isNotEmpty);
      expect(problems.single, contains('DSU'));
      expect(native.pauseEntered.isCompleted, isFalse);
      await control.command([], active: false, quit: true);
      expect(native.commands, [(false, true)]);
    },
  );

  test('pairing waits for actual kernel pause confirmation', () async {
    subscribe();
    await native.pauseEntered.future;
    expect(statuses.any((s) => s.inputReady), isFalse);
    native.heldPause!.complete(true);
    await until(() => statuses.any((s) => s.inputReady));
    expect(statuses.last.paused, 1);
    expect(statuses.last.blocked, true);
    expect(problems, isEmpty);
  });
  test('replacing a source pauses its assignment and cannot silently reuse the old controller ID', () async {
    subscribe();
    native.heldPause!.complete(true);
    sources.update(
      remote: false,
      device: 'first',
      pad: RemotePad.neutral,
      connected: true,
    );
    await until(() => statuses.any((s) => s.inputReady));
    final first = control.devices.single.id;
    await control.command([PlayerAssignment(first)], active: true);
    expect(statuses.last.blocked, false);
    sources.update(
      remote: false,
      device: 'second',
      pad: RemotePad.neutral,
      connected: true,
    );
    await until(() => statuses.any((s) => s.request == 'disconnect'));
    expect(native.paused, true);
    expect(control.devices.single.id, isNot(first));
    await expectLater(
      control.command([PlayerAssignment(first)], active: true),
      throwsStateError,
    );
    expect(native.commands.where((c) => c.$1), hasLength(1));
  });
  test('closing while Start is held cancels pending resume before it can activate gameplay', () async {
    subscribe();
    native.heldPause!.complete(true);
    sources.update(
      remote: false,
      device: 'first',
      pad: const RemotePad(1 << 6, [0, 0, 0, 0, 0, 0]),
      connected: true,
    );
    await until(() => statuses.any((s) => s.inputReady));
    final resume = control.command([
      PlayerAssignment(control.devices.single.id),
    ], active: true);
    final rejected = expectLater(resume, throwsStateError);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    await control.command([], active: false, quit: true);
    await rejected;
    expect(native.commands, [(false, true)]);
    expect(statuses.last.blocked, true);
  });
  test('resuming a long kernel pause tolerates the frozen native receipt until a fresh sample arrives', () async {
    subscribe();
    native.heldPause!.complete(true);
    await until(() => statuses.any((s) => s.inputReady));
    native.freezeSample = true;
    now = 60000;
    final before = statuses.length;
    await until(() => statuses.length > before);
    expect(problems, isEmpty); // A paused native worker cannot publish.
    sources.update(
      remote: false,
      device: 'first',
      pad: RemotePad.neutral,
      connected: true,
    );
    await control.command([
      PlayerAssignment(control.devices.single.id),
    ], active: true);
    final resumed = statuses.length;
    await until(() => statuses.length > resumed);
    expect(native.paused, false);
    expect(statuses.last.blocked, false);
    expect(problems, isEmpty);
    native.freezeSample = false;
  });

  test('an unpaused native worker that stops advancing its heartbeat blocks input and reports once', () async {
    subscribe();
    native.heldPause!.complete(true);
    sources.update(
      remote: false,
      device: 'first',
      pad: RemotePad.neutral,
      connected: true,
    );
    await until(() => statuses.any((s) => s.inputReady));
    await control.command([
      PlayerAssignment(control.devices.single.id),
    ], active: true);
    native.freezeSample = true;
    now = 1000;
    sources.update(
      remote: false,
      device: 'first',
      pad: RemotePad.neutral,
      connected: true,
    );
    await control.command([
      PlayerAssignment(control.devices.single.id),
    ], active: true);
    now = 2001;
    sources.update(
      remote: false,
      device: 'first',
      pad: RemotePad.neutral,
      connected: true,
    );
    await until(() => problems.isNotEmpty);
    expect(statuses.last.blocked, true);
    expect(problems.single, contains('stopped updating'));
    final failed = statuses.length;
    await until(() => statuses.length > failed);
    expect(problems, hasLength(1));
  });
}
