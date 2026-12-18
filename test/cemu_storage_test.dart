import 'dart:io';

import 'package:broomm/src/cemu.dart';
import 'package:broomm/src/emulators.dart';
import 'package:broomm/src/managed_emulators.dart';
import 'package:broomm/src/progress/files.dart';
import 'package:broomm/src/progress/layout.dart';
import 'package:broomm/src/remote/cemu_layout.dart';
import 'package:broomm/src/session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml.dart';

void main() {
  late Directory data;
  late String root, portable;
  Future<File> write(String path, String content) async {
    final file = File(path);
    await file.parent.create(recursive: true);
    return file.writeAsString(content);
  }

  PreparedEmulator emulator({String title = '0005000012345678'}) =>
      PreparedEmulator(
        'Cemu',
        root,
        '$root/launcher/${'a' * 64}/Cemu/Cemu',
        0,
        null,
        null,
        userDirectory: portable,
        contentId: title,
      )..remoteScreen = true;
  setUp(() async {
    data = await Directory.systemTemp.createTemp('broomm-cemu-storage-');
    root = '${data.path}/profiles/${'b' * 32}/emulators/cemu';
    portable = '$root/launcher/${'a' * 64}/Cemu/portable';
    await write('$root/profile.json', '{"version":1,"emulator":"cemu"}');
  });
  tearDown(() => data.delete(recursive: true));

  test('local game recovers a missing output on the next launch after interruption', () async {
    final e = emulator()..remoteScreen = false;
    final file = await write(
      '$portable/settings.xml',
      '<content><Audio><api>3</api><TVDevice>Head &amp; phones</TVDevice>'
          '<PadDevice/><TVVolume>0</TVVolume></Audio></content>',
    );
    expect(
      await CemuRemoteLayout.prepare(
        e,
        outputAvailable: (uid) async {
          expect(uid, 'Head & phones');
          return false;
        },
      ),
      true,
    );
    final temporary = cemuXml(await file.readAsString(), 'content').rootElement;
    expect(temporary.getElement('open_pad'), isNull);
    final audio = temporary.getElement('Audio')!;
    expect(audio.getElement('TVDevice')!.innerText, 'default');
    expect(audio.getElement('PadDevice')!.innerText, isEmpty);
    expect(audio.getElement('TVVolume')!.innerText, '0');
    expect(
      await CemuRemoteLayout.prepare(e, outputAvailable: (uid) async => true),
      false,
    );
    final restored = cemuXml(await file.readAsString(), 'content');
    expect(
      restored.findAllElements('TVDevice').single.innerText,
      'Head & phones',
    );
    expect(await CemuRemoteLayout.journal(root).exists(), false);
  });

  test('remote game preserves connected output and in-game changes during recovery', () async {
    final file = await write(
      '$portable/settings.xml',
      '<content><open_pad>false</open_pad><Audio><api>3</api>'
          '<TVDevice>speaker</TVDevice><PadDevice>away</PadDevice></Audio></content>',
    );
    expect(
      await CemuRemoteLayout.prepare(
        emulator(),
        outputAvailable: (uid) async => uid == 'speaker',
      ),
      true,
    );
    final temporary = cemuXml(await file.readAsString(), 'content');
    expect(temporary.findAllElements('TVDevice').single.innerText, 'speaker');
    expect(temporary.findAllElements('PadDevice').single.innerText, 'default');
    await file.writeAsString(
      patchCemuSettings(await file.readAsString(), {
        'Audio': <String, Object>{'PadDevice': 'replacement', 'TVVolume': 42},
      }),
    );
    await CemuRemoteLayout.restore(root);
    final recovered = cemuXml(await file.readAsString(), 'content');
    expect(
      recovered.findAllElements('PadDevice').single.innerText,
      'replacement',
    );
    expect(recovered.findAllElements('TVVolume').single.innerText, '42');
    expect(recovered.findAllElements('open_pad').single.innerText, 'false');
  });

  test('failed device observation leaves settings and journal untouched', () async {
    const original =
        '<content><Audio><api>3</api><TVDevice>speaker</TVDevice></Audio></content>';
    final file = await write('$portable/settings.xml', original);
    await expectLater(
      CemuRemoteLayout.prepare(emulator(), outputAvailable: (_) async => null),
      throwsStateError,
    );
    expect(await file.readAsString(), original);
    expect(await CemuRemoteLayout.journal(root).exists(), false);
  });

  test('native save boundary excludes other accounts, titles and console identity across builds', () async {
    final base = '$root/user/mlc01';
    final own = '$base/usr/save/00050000/12345678/user';
    await write('$own/80000001/slot/data.bin', 'personal');
    await write('$own/common/shared.bin', 'common');
    for (final p in [
      '$own/80000002/other.bin',
      '$base/usr/save/00050000/87654321/user/80000001/data.bin',
      '$base/usr/save/0005000e/12345678/user/80000001/update.bin',
      '$base/usr/account/80000001/account.dat',
      '$base/otp.bin',
    ]) {
      await write(p, 'keep');
    }
    final session = ResolvedSession(emulator(), '', '1' * 64, {});
    final layout = await gameProgressLayout(session, 'wiiu');
    expect((await layout.files()).keys.toSet(), {
      'save/slot/data.bin',
      'common/shared.bin',
    });
    final otherBuild = PreparedEmulator(
      'Cemu',
      root,
      '$root/new-Cemu',
      0,
      null,
      null,
      userDirectory: '$root/launcher/${'c' * 64}/Cemu/portable',
      contentId: '0005000012345678',
    );
    final upgraded = await gameProgressLayout(
      ResolvedSession(otherBuild, '', '2' * 64, {}),
      'wiiu',
    );
    expect(
      (await upgraded.files()).map((k, v) => MapEntry(k, v.path)),
      (await layout.files()).map((k, v) => MapEntry(k, v.path)),
    );
    await expectLater(
      layout.target('save/../../another-account'),
      throwsFormatException,
    );
    await expectLater(
      gameProgressLayout(
        ResolvedSession(emulator(title: '0005000e12345678'), '', '1' * 64, {}),
        'wiiu',
      ),
      throwsFormatException,
    );
  });

  for (final anchor in ['portable', 'Cemu/portable']) {
    test(
      'restores moved windows at $anchor and removes new geometry',
      () async {
        portable = '$root/launcher/${'a' * 64}/$anchor';
        final file = await write(
          '$portable/settings.xml',
          '<content><window_position><x>-100</x><y>10</y></window_position><window_size><x>800</x><y>600</y></window_size></content>',
        );
        await CemuRemoteLayout.prepare(emulator());
        await file.writeAsString(
          patchCemuSettings(await file.readAsString(), {
            for (final key in [
              'window_position',
              'window_size',
              'pad_position',
            ])
              key: <String, Object>{'x': 123, 'y': 456},
          }),
        );
        await CemuRemoteLayout.restore(root);
        final settings = cemuXml(
          await file.readAsString(),
          'content',
        ).rootElement;
        expect(
          settings.getElement('window_position')!.getElement('x')!.innerText,
          '-100',
        );
        expect(
          settings.getElement('window_size')!.getElement('y')!.innerText,
          '600',
        );
        expect(settings.getElement('pad_position'), isNull);
      },
    );
  }

  test(
    'legacy journal restores only settings recorded by that version',
    () async {
      final file = await write(
        '$portable/settings.xml',
        '<content><pad_position><x>20</x></pad_position><open_pad>true</open_pad></content>',
      );
      await progressWrite(CemuRemoteLayout.journal(root), {
        'version': 1,
        'config': 'launcher/${'a' * 64}/Cemu/portable/settings.xml',
        'keys': {
          'fullscreen': null,
          'open_pad': '<open_pad>false</open_pad>',
          'pad_size': null,
          'pad_maximized': null,
          'window_maximized': null,
        },
      });
      await CemuRemoteLayout.restore(root);
      final settings = cemuXml(
        await file.readAsString(),
        'content',
      ).rootElement;
      expect(
        settings.getElement('pad_position')!.getElement('x')!.innerText,
        '20',
      );
      expect(settings.getElement('open_pad')!.innerText, 'false');
    },
  );

  test('remote layout restores only owned preferences after interruption and launcher change', () async {
    final config = await write(
      '$portable/settings.xml',
      '<content><fullscreen>true</fullscreen><open_pad>false</open_pad><pad_size><x>500</x><y>300</y></pad_size><Graphic><VSync>2</VSync></Graphic></content>',
    );
    await CemuRemoteLayout.prepare(emulator());
    expect(
      cemuXml(
        await config.readAsString(),
        'content',
      ).rootElement.getElement('open_pad')!.innerText,
      'true',
    );
    await config.writeAsString(
      patchCemuSettings(await config.readAsString(), {
        'Graphic': <String, Object>{'VSync': 3},
        'open_pad': false,
      }),
    );
    // A new application instance reads the journal's original anchor rather than
    // guessing from the currently selected emulator release.
    portable = '$root/launcher/${'c' * 64}/Cemu/portable';
    await CemuRemoteLayout.restore(root);
    final restored = cemuXml(
      await config.readAsString(),
      'content',
    ).rootElement;
    expect(restored.getElement('fullscreen')!.innerText, 'true');
    expect(restored.getElement('open_pad')!.innerText, 'false');
    expect(restored.getElement('pad_size')!.getElement('x')!.innerText, '500');
    expect(restored.getElement('Graphic')!.getElement('VSync')!.innerText, '3');
    expect(await CemuRemoteLayout.journal(root).exists(), false);
    await CemuRemoteLayout.restore(root); // confirmed cleanup is repeatable
    final unchanged = await config.readAsString();
    await progressWrite(CemuRemoteLayout.journal(root), {
      'version': 1,
      'config': 'launcher/${'a' * 64}/Cemu/portable/settings.xml',
      'keys': {'open_pad': null},
    });
    await expectLater(CemuRemoteLayout.restore(root), throwsFormatException);
    expect(await config.readAsString(), unchanged);
    await progressWrite(CemuRemoteLayout.journal(root), {
      'version': 1,
      'config': '../../foreign.xml',
      'keys': {},
    });
    final before = await config.readAsString();
    await expectLater(CemuRemoteLayout.restore(root), throwsFormatException);
    expect(await config.readAsString(), before);
  });

  test('reset removes Cemu settings and caches while preserving saves and native identity', () async {
    final removed = <File>[];
    for (final p in [
      'settings.xml',
      'controllerProfiles/controller0.xml',
      'shaderCache/game.bin',
      'title_list_cache.xml',
    ]) {
      removed.add(await write('$portable/$p', 'cache'));
    }
    final kept = <File>[];
    for (final p in [
      '$root/user/mlc01/usr/save/00050000/12345678/user/80000001/save',
      '$root/user/mlc01/usr/account/80000001/account.dat',
      '$portable/otp.bin',
      '$portable/seeprom.bin',
      '$portable/unrelated.txt',
    ]) {
      kept.add(await write(p, 'keep'));
    }
    final manager = ManagedEmulators(
      data,
      asset: (p) => File(p).readAsString(),
    );
    try {
      await manager.resetAll();
      expect(manager.error, isNull);
      for (final f in removed) {
        expect(await f.exists(), false);
      }
      for (final f in kept) {
        expect(await f.readAsString(), 'keep');
      }
    } finally {
      manager.dispose();
    }
  });
}
