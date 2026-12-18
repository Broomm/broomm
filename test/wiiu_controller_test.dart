import 'dart:io';

import 'package:broomm/src/app_model.dart';
import 'package:broomm/src/catalogue.dart';
import 'package:broomm/src/cemu.dart';
import 'package:broomm/src/emulators.dart';
import 'package:broomm/src/pairing.dart';
import 'package:broomm/src/remote/cemu_sources.dart';
import 'package:broomm/src/remote/protocol.dart';
import 'package:broomm/src/shell/game_session_screen.dart';
import 'package:broomm/src/widgets/controller_tester.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml.dart';

import 'overlay_state_test.dart' show PausedSession, RecordingHost;

const game = LaunchGame(
  'u',
  'Test',
  'Wii U',
  'Cemu',
  'game.wua',
  1,
  0,
  target: ControllerTarget.wiiu,
);

class _Session extends PausedSession {
  @override
  final CemuControllerSources cemuControllers = CemuControllerSources(
    milliseconds: () => 0,
  );
}

void main() {
  test('each Cemu launch replaces the previous profile and maps the correct native controls', () async {
    final root = await Directory.systemTemp.createTemp('wiiu-pairing-');
    addTearDown(() => root.delete(recursive: true));
    final e = PreparedEmulator(
      'Cemu',
      root.path,
      'unused',
      0,
      null,
      null,
      contentId: '0005000010147700',
      userDirectory: '${root.path}/launcher/test/portable',
    );
    for (final mode in [WiiUController.pro, WiiUController.gamePad]) {
      final pro = mode == WiiUController.pro;
      await const CemuAdapter().prepare(
        e,
        game.withWiiUController(mode),
        game.rom,
        4567,
      );
      final doc = cemuXml(
        await File('${e.user}/controllerProfiles/controller0.xml')
            .readAsString(),
        'emulated_controller',
      );
      expect(
        doc.rootElement.getElement('type')!.innerText,
        pro ? 'Wii U Pro Controller' : 'Wii U GamePad',
      );
      final controller = doc.findAllElements('controller').single;
      expect(controller.getElement('api')!.innerText, 'DSUController');
      expect(controller.getElement('port')!.innerText, '4567');
      final bindings = {
        for (final node in controller.findAllElements('entry'))
          int.parse(node.getElement('mapping')!.innerText): int.parse(
            node.getElement('button')!.innerText,
          ),
      };
      expect(bindings.length, 24);
      expect(bindings[1], 13);
      expect(bindings[10], 0);
      if (pro) expect(bindings.containsKey(11), isFalse);
      expect(bindings[pro ? 12 : 11], 4);
      expect(bindings[pro ? 16 : 15], 1);
      expect(bindings[pro ? 25 : 24], 40);
    }
  });

  for (final disconnected in [false, true]) {
    testWidgets(
      'Wii U chooses type before launch and handles startup disconnect=$disconnected',
      (t) async {
        final session = _Session()..alive = false;
        final model = PrototypeModel(
          '/unused',
          host: RecordingHost(),
          gameSession: session,
        );
        addTearDown(model.dispose);
        addTearDown(session.cemuControllers.close);
        Future<void> sample(int buttons) async {
          session.cemuControllers.update(
            remote: false,
            device: 'local',
            pad: RemotePad(buttons, RemotePad.neutral.axes),
            connected: true,
          );
          await t.pump(const Duration(milliseconds: 40));
        }

        await t.pumpWidget(
          MaterialApp(
            home: GameSessionScreen(model: model, game: game),
          ),
        );
        await t.pump(const Duration(milliseconds: 350));
        const shoulders = (1 << 9) | (1 << 10);
        await sample(0);
        await sample(shoulders);
        await sample(0);
        ControllerTester live() => t
            .widgetList<ControllerTester>(find.byType(ControllerTester))
            .singleWhere((item) => !item.miniature);
        expect(live().wiiUController, WiiUController.gamePad);
        final swapped = live().assignment.swapFaces;
        await sample(shoulders);
        await sample(0);
        expect(live().wiiUController, WiiUController.pro);
        expect(live().assignment.swapFaces, swapped);
        await t.tap(find.text('GamePad').last);
        await t.pump();
        expect(live().wiiUController, WiiUController.gamePad);
        await t.tap(find.text('Pro Controller').last);
        await t.pump();
        expect(session.launchModes, isEmpty);
        await t.tap(find.text('Apply & play'));
        await t.pump();
        expect(session.game!.wiiUController, WiiUController.pro);
        expect(session.commands, 0);
        session.emit(
          devices: [
            {
              'id': disconnected ? 2 : 1,
              'name': 'Local',
              'buttons': 0,
              'x': 0,
              'y': 0,
            },
          ],
        );
        await t.pump();
        if (disconnected) {
          expect(model.screen, Screen.pairing);
          expect(model.pairing!.players, isEmpty);
          expect(session.commands, 0);
          model.join(2);
          model.cycleMode(2);
          expect(model.pairing!.wiiUController, WiiUController.pro);
          await model.play();
        }
        expect(model.screen, Screen.playing);
        expect(session.launchModes.length, 1);
        expect(session.applied.single.$1.single.deviceId, disconnected ? 2 : 1);
        await t.pumpWidget(const SizedBox());
      },
    );
  }
}
