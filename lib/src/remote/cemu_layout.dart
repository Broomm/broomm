import 'dart:io';

import 'package:xml/xml.dart';

import '../cemu.dart';
import '../emulators.dart';
import '../progress/files.dart';

/// Temporary window and output overrides share one recovery checkpoint.
/// A versioned portable anchor remains in the durable journal across upgrades.
class CemuRemoteLayout {
  static const _legacyKeys = {
    'fullscreen',
    'open_pad',
    'pad_size',
    'pad_maximized',
    'window_maximized',
  };
  static const keys = {
    ..._legacyKeys,
    'window_position',
    'window_size',
    'pad_position',
  };
  static File journal(String root) => File('$root/cemu-remote-layout.json');
  static const _outputs = {'TVDevice', 'PadDevice'};

  static bool _validUid(String uid) =>
      uid.isNotEmpty &&
      uid != 'default' &&
      uid.length <= 4096 &&
      !uid.contains(RegExp(r'[\x00-\x1f]'));

  static XmlElement? _unique(XmlElement? parent, String key) {
    final nodes = parent?.findElements(key);
    if (nodes == null || nodes.isEmpty) return null;
    if (nodes.length != 1 ||
        (key != 'Audio' && nodes.single.childElements.isNotEmpty)) {
      throw const FormatException('Ambiguous Cemu audio setting.');
    }
    return nodes.single;
  }

  static Future<bool> prepare(
    PreparedEmulator e, {
    Future<bool?> Function(String)? outputAvailable,
  }) async {
    await restore(e.root);
    if (!e.remoteScreen && outputAvailable == null) return false;
    final file = File('${e.user}/settings.xml');
    final document = cemuXml(
      await file.exists() ? await readCemuXml(file) : '<content/>',
      'content',
    );
    final fallback = <String, String>{};
    if (outputAvailable != null) {
      final audio = _unique(document.rootElement, 'Audio');
      final api = _unique(audio, 'api')?.innerText.trim();
      // Missing and legacy DirectSound backends become Cubeb in the adapter.
      if (api == null || api == '0' || api == '3') {
        for (final key in _outputs) {
          final uid = _unique(audio, key)?.innerText;
          if (uid == null || uid.isEmpty || uid == 'default') continue;
          if (!_validUid(uid))
            throw const FormatException('Invalid Cemu audio device.');
          final available = await outputAvailable(uid);
          if (available == null) {
            throw StateError(
              'Could not check the Cemu output. Reconnect the device or select Default Device in Cemu audio settings.',
            );
          }
          if (!available) fallback[key] = uid;
        }
      }
    }
    if (!e.remoteScreen && fallback.isEmpty) return false;
    final saved = <String, String?>{};
    for (final key in e.remoteScreen ? keys : const <String>{}) {
      final nodes = document.rootElement.findElements(key).toList();
      if (nodes.length > 1)
        throw const FormatException('Duplicate Cemu window settings.');
      saved[key] = nodes.isEmpty ? null : nodes.single.toXmlString();
    }
    final relative = file.path
        .substring(e.root.length + 1)
        .replaceAll('\\', '/');
    _path(relative);
    await progressWrite(journal(e.root), {
      'version': fallback.isEmpty ? 2 : 3,
      if (fallback.isNotEmpty) 'audio': fallback,
      'config': relative,
      'keys': saved,
    });
    await atomicText(
      file.path,
      patchCemuSettings(document.toXmlString(), {
        if (fallback.isNotEmpty)
          'Audio': <String, Object>{
            for (final key in fallback.keys) key: 'default',
          },
        if (e.remoteScreen) ...{
          'fullscreen': false,
          'open_pad': true,
          'pad_size': <String, Object>{'x': 1600, 'y': 900},
          'pad_maximized': Platform.isMacOS,
          'window_maximized': true,
        },
      }),
    );
    return fallback.isNotEmpty;
  }

  static void _path(String value) {
    if (!RegExp(r'^launcher/[a-f0-9]{64}/(?:Cemu/)?portable/settings\.xml$')
        .hasMatch(value))
      throw const FormatException('Unrecognized private Cemu layout location.');
  }

  static Future<void> restore(String root) async {
    final record = journal(root);
    if (!await record.exists()) return;
    final data = await progressJson(record);
    // Older journals have no evidence of the original window positions.
    final hasAudio = data['version'] == 3;
    final recorded = switch (data['version']) {
      1 => _legacyKeys,
      3 when data['keys'] is Map && (data['keys'] as Map).isEmpty =>
        const <String>{},
      2 || 3 => keys,
      _ => throw const FormatException('Unknown Cemu layout version.'),
    };
    if (data['config'] is! String ||
        data['keys'] is! Map ||
        (data['keys'] as Map).length != recorded.length ||
        !recorded.every((key) => (data['keys'] as Map).containsKey(key)))
      throw const FormatException('Invalid Cemu layout recovery.');
    _path(data['config']);
    final file = await progressFile(Directory(root), data['config']);
    final document = cemuXml(await readCemuXml(file), 'content');
    if (hasAudio) {
      final saved = data['audio'];
      if (saved is! Map || saved.isEmpty)
        throw const FormatException('Missing Cemu audio recovery.');
      final audio = _unique(document.rootElement, 'Audio');
      for (final entry in saved.entries) {
        final uid = entry.value;
        if (!_outputs.contains(entry.key) ||
            uid is! String ||
            !_validUid(uid)) {
          throw const FormatException('Invalid Cemu audio recovery.');
        }
        final node = _unique(audio, entry.key);
        // Preserve a new selection or explicit disable made during play.
        if (node?.innerText == 'default') node!.innerText = uid;
      }
    }
    for (final key in recorded) {
      final nodes = document.rootElement.findElements(key).toList();
      if (nodes.length > 1)
        throw const FormatException('Duplicate Cemu window settings.');
      final value = (data['keys'] as Map)[key];
      XmlElement? original;
      if (value != null) {
        if (value is! String || value.length > 4096)
          throw const FormatException('Invalid Cemu window preference.');
        final saved = cemuXml(
          '<content>$value</content>',
          'content',
        ).rootElement.childElements.toList();
        if (saved.length != 1 || saved.single.name.qualified != key)
          throw const FormatException('Invalid Cemu window preference.');
        original = saved.single.copy();
      }
      for (final node in nodes) node.remove();
      if (original != null) document.rootElement.children.add(original);
    }
    await atomicText(file.path, '${document.toXmlString(pretty: true)}\n');
    await record.delete();
  }
}
