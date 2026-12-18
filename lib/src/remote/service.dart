import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'history.dart';
import '../progress/files.dart';
import 'connection.dart';
import 'protocol.dart';
import 'rtc_video.dart';
import 'desktop_capture.dart';
import 'cemu_sources.dart';

const remoteActions = {
  'up',
  'down',
  'left',
  'right',
  'accept',
  'back',
  'home',
  'search',
  'options',
  'space',
  'caps',
  'caret-left',
  'caret-right',
  'shift-down',
  'shift-up',
  'keyboard-enter',
};

class RemoteScreenService extends ChangeNotifier with WidgetsBindingObserver {
  RemoteScreenService(
    Directory directory, {
    this.hostEnabled,
    this.onAction,
    this.listenPort = remotePort,
    this.onEvent,
    this.monotonicMillis,
    this.datagramSocket,
  }) : history = RemoteHistory(directory);
  static const channel = MethodChannel('app.broomm/remote');
  final RemoteHistory history;
  final cemuControllers = CemuControllerSources();
  final bool? hostEnabled;
  final int listenPort;
  final void Function(String)? onEvent;
  final int Function()? monotonicMillis;
  final Future<RawDatagramSocket> Function(int port)? datagramSocket;
  final Stopwatch _clock = Stopwatch()..start();
  int get _milliseconds =>
      monotonicMillis?.call() ?? _clock.elapsedMilliseconds;
  final Set<RemoteConnection> _peers = {};
  bool _foreground = true;
  final void Function(String)? onAction;
  ServerSocket? _server;
  RawDatagramSocket? _advertiser, _discovery;
  RemoteConnection? _guest, _client;
  Timer? _heartbeat, _retry, _discoveryTimer;
  Directory? _ipc;
  String? error, discoveryError;
  String status = 'Waiting for a compatible emulator to be launched.';
  List<String> addresses = [];
  final Set<String> discovered = {};
  Uint8List? frame;
  bool connecting = false, _closed = false, _frameBusy = false;
  int _generation = 0, _authCount = 0, _pending = 0;
  DateTime _authWindow = DateTime.now();
  DateTime _lastInput = DateTime.now();
  DateTime _lastHost = DateTime.now();
  int _ticks = 0;
  RemotePad _pad = RemotePad.neutral;
  Object? _sourceDevice;
  bool _padPresent = false;
  RemoteTouch _touch = RemoteTouch.released;
  bool touchSupported = false;
  RemoteScreenSize screenSize = RemoteScreenSize.ds;
  String? _targetKey;
  Future<void>? _targetWork;
  bool _captureCancelling = false;
  int _captureId = 0;
  Timer? _firstFrameDeadline;
  bool _videoActive = false, _videoDiagnostics = false;
  bool _guestWebRtc = false, _clientWebRtc = false, _guestGeometry = false;
  int _lastVideoOffer = 0;
  RemoteRtcVideo? _rtcHost;
  DesktopWindowCapture? _desktopCapture;
  RemoteRtcVideo? rtcVideo;
  bool get rtcVideoReady =>
      rtcVideo?.firstFrame == true && rtcVideo?.renderer != null;
  int _videoWindow = 0,
      _sentFrames = 0,
      _sentBytes = 0,
      _receivedFrames = 0,
      _decodedFrames = 0,
      _decodeErrors = 0;
  double _writeMillis = 0, _decodeMillis = 0;
  int _lastPeerVideoReport = -10000;
  int? _gamePid;
  String? _gameName;
  Map<String, Object>? _target;
  bool get canHost =>
      hostEnabled ??
      (Platform.isMacOS || Platform.isLinux || Platform.isWindows);
  bool get connected => _client != null;
  bool get hasGuest => _guest != null;
  int? get port => _server?.port;
  String? _inputSocket;
  String? get socketPath => _inputSocket;
  String? newInputSocket() {
    if (_ipc == null) return null;
    _inputSocket = '${_ipc!.path}/p-${progressNonce().substring(0, 12)}';
    return _inputSocket;
  }

  String get clientHost => _clientAddress?.label ?? '';
  RemoteAddress? _clientAddress;

  Future<void>? _startup, _closeWork;
  Future<void>? _discoveryWork;
  Future<void> start() => _startup ??= _start();
  Future<void> _start() async {
    try {
      await history.load();
      if (_closed) return;
      WidgetsBinding.instance.addObserver(this);
      if (canHost) {
        _ipc = await Directory.systemTemp.createTemp('brm-remote-');
        await _startHost();
      }
      if (_closed) return;
      channel.setMethodCallHandler((call) async {
        if (call.method == 'frame') await _sendFrame(call.arguments);
        if (call.method == 'videoFrame') {
          final args = call.arguments;
          if (args is Map && args['id'] == _captureId && _guestWebRtc)
            _markVideoActive();
        }
        if (call.method == 'captureError') {
          final args = call.arguments;
          if (args is Map && args['id'] == _captureId) {
            _firstFrameDeadline?.cancel();
            _sendStatus('Screen capture needs attention. ${args['message']}');
          }
        }
        if (call.method == 'captureStats') {
          final args = call.arguments;
          if (args is Map && args['id'] == _captureId)
            onEvent?.call(
              'Remote ${args['webrtc'] == true ? 'WebRTC source' : 'video capture'}: ${args['fps']} fps, ${args['webrtc'] == true ? 'forward' : 'encode'} ${args['encodeMs']} ms, source idle ${args['idle']}, source blank ${args['blank']}, source suspended ${args['suspended']}',
            );
        }
        if (call.method == 'pad') localPad(call.arguments);
      });
      _heartbeat = Timer.periodic(const Duration(milliseconds: 100), (_) {
        _sendPad();
        _reportVideo();
        if (_touch.pressed) _sendTouch();
        if (_client != null && ++_ticks % 10 == 0) {
          _client!.add(jsonEncode({'type': 'ping'}));
          if (DateTime.now().difference(_lastHost).inSeconds > 5)
            unawaited(_client!.close());
        }
        if (_guest != null &&
            DateTime.now().difference(_lastInput).inMilliseconds > 500) {
          _deliverPad(RemotePad.neutral, false);
          _deliverTouch(RemoteTouch.released);
        }
      });
    } catch (e) {
      error = 'Remote screen could not start. $e';
    }
    _emit();
  }

  Future<void> _startHost() async {
    try {
      _server = await ServerSocket.bind(InternetAddress.anyIPv4, listenPort);
      _server!.listen(
        (request) => unawaited(_accept(request)),
        onError: (Object e) {
          error = 'Remote server failed. $e';
          _emit();
        },
      );
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
      );
      addresses = interfaces
          .expand((i) => i.addresses)
          .map((a) => a.address)
          .toList();
      try {
        final advertiser = _advertiser = await _bindDatagram(_server!.port);
        advertiser.listen(
          (event) {
            if (event != RawSocketEvent.read) return;
            final packet = advertiser.receive();
            if (packet == null ||
                packet.data.length != 'BROOMM_DISCOVER1'.length ||
                utf8.decode(packet.data, allowMalformed: true) !=
                    'BROOMM_DISCOVER1')
              return;
            final data = utf8.encode(jsonEncode({'broomm': 1, 'port': port}));
            try {
              advertiser.send(data, packet.address, packet.port);
            } catch (e) {
              discoveryError =
                  'Host discovery is unavailable. Use a manual address.';
              _emit();
            }
          },
          onError: (Object error) {
            advertiser.close();
            if (_closed || !identical(_advertiser, advertiser)) return;
            _advertiser = null;
            discoveryError =
                'Host discovery is unavailable. Use a manual address.';
            onEvent?.call('Remote host discovery failed: $error');
            _emit();
          },
        );
      } catch (e) {
        discoveryError = 'Host discovery is unavailable. Use a manual address.';
      }
      error = null;
      onEvent?.call('Remote server listening on port $port');
    } catch (e) {
      error = 'Remote host: $e';
      // A port or network may become available after startup.
      _retry ??= Timer.periodic(const Duration(seconds: 10), (_) {
        if (!_closed && _server == null)
          unawaited(_startHost().then((_) => _emit()));
      });
    }
  }

  Future<void> refreshAddresses() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
      );
      addresses = interfaces
          .expand((i) => i.addresses)
          .map((a) => a.address)
          .toList();
      _emit();
    } catch (e) {
      error = 'Could not inspect local network addresses. $e';
      _emit();
    }
  }

  Future<void> _accept(Socket tcp) async {
    if (_closed || _pending >= 4) {
      tcp.destroy();
      return;
    }
    if (DateTime.now().difference(_authWindow).inMinutes >= 1) {
      _authWindow = DateTime.now();
      _authCount = 0;
    }
    if (++_authCount > 30) {
      tcp.destroy();
      return;
    }
    _pending++;
    RemoteConnection? socket;
    Timer? deadline;
    var authenticated = false;
    var senderAnchor = 0, hostAnchor = 0, previousSent = 0;
    try {
      socket = RemoteConnection(tcp);
      _peers.add(socket);
      deadline = Timer(const Duration(seconds: 5), () {
        if (!authenticated) socket?.close(1008, 'Connection code required');
      });
      await for (final data in socket) {
        if (data is RemoteSignal) {
          if (!authenticated || !_guestWebRtc)
            throw const FormatException('Video is not negotiated.');
          final message = readVideoSignal(data);
          if (message['id'] == _captureId) _rtcHost?.signal(message);
          continue;
        }
        final message = remoteMessage(data);
        if (!authenticated) {
          if (message['type'] != 'hello' ||
              message['version'] != remoteProtocol ||
              message['sent'] is! int ||
              message['code'] != history.code ||
              _guest != null ||
              _client != null ||
              connecting) {
            await socket.close(
              1008,
              'Check the code, or disconnect the current remote screen.',
            );
            break;
          }
          authenticated = true;
          senderAnchor = previousSent = message['sent'] as int;
          hostAnchor = _milliseconds;
          onEvent?.call('Remote screen connected to this host');
          deadline.cancel();
          _guest = socket;
          _guestWebRtc = message['video'] == 'webrtc-1';
          _guestGeometry = message['screenGeometry'] == true;
          _frameBusy = false;
          _lastInput = DateTime.now();
          socket.add(
            jsonEncode({
              'type': 'ready',
              'version': remoteProtocol,
              'videoDiagnostics': true,
              'video': _guestWebRtc ? 'webrtc-1' : 'jpeg-1',
            }),
          );
          _sendStatus('Waiting for a compatible emulator to be launched.');
          _targetKey = null;
          _syncTarget();
          _emit();
          continue;
        }
        if (message['type'] == 'action' ||
            message['type'] == 'pad' ||
            message['type'] == 'touch') {
          final sent = message['sent'];
          if (sent is! int ||
              sent < previousSent ||
              _milliseconds - hostAnchor - (sent - senderAnchor) > 300 ||
              _milliseconds - hostAnchor - (sent - senderAnchor) < -1000) {
            throw const FormatException(
              'Controller input expired in transit. Reconnect.',
            );
          }
          previousSent = sent;
        }
        switch (message['type']) {
          case 'ping':
            socket.add(jsonEncode({'type': 'pong'}));
          case 'retryCapture':
            _targetKey = null;
            _syncTarget();
          case 'action':
            final action = message['action'];
            if (action is String && remoteActions.contains(action))
              onAction?.call(action);
          case 'pad':
            _lastInput = DateTime.now();
            _deliverPad(RemotePad.read(message), message['connected'] == true);
            if (message['connected'] != true) onAction?.call('shift-up');
          case 'touch':
            final touch = RemoteTouch.read(
              message,
              size: _gameName == 'Cemu'
                  ? RemoteScreenSize.wiiu
                  : RemoteScreenSize.ds,
            );
            if (_gameName == 'Cemu' && _guestGeometry)
              cemuControllers.touch(touch);
            if (_gameName == 'melonDS' && _target?['remoteCapture'] != null) {
              _lastInput = DateTime.now();
              _deliverTouch(touch);
            }
          case 'frameAck':
            // Legacy clients may acknowledge painting; it no longer gates capture.
            break;
          case 'rtcStats':
            final report = readVideoReport(message['report']);
            if (_milliseconds - _lastPeerVideoReport >= 1000) {
              _lastPeerVideoReport = _milliseconds;
              onEvent?.call(formatVideoReport(report));
            }
          case 'videoStats':
            if (_milliseconds - _lastPeerVideoReport >= 1000) {
              final received = message['received'],
                  decoded = message['decoded'],
                  errors = message['errors'],
                  interval = message['intervalMs'],
                  decode = message['decodeMs'];
              if (received is! int ||
                  decoded is! int ||
                  errors is! int ||
                  interval is! int ||
                  decode is! num ||
                  received < 0 ||
                  received > 100000 ||
                  decoded < 0 ||
                  decoded > 100000 ||
                  errors < 0 ||
                  errors > 100000 ||
                  interval < 100 ||
                  interval > 60000 ||
                  !decode.isFinite ||
                  decode < 0 ||
                  decode > 10000)
                throw const FormatException('Invalid video diagnostics.');
              _lastPeerVideoReport = _milliseconds;
              onEvent?.call(
                'Remote video client: ${(received * 1000 / interval).toStringAsFixed(1)} fps received, ${(decoded * 1000 / interval).toStringAsFixed(1)} fps decoded, ${decode.toStringAsFixed(2)} ms decode, $errors decode failures',
              );
            }
          default:
            throw const FormatException('Unsupported remote message.');
        }
      }
    } catch (_) {
      await socket?.close(1002, 'Invalid remote message');
    } finally {
      deadline?.cancel();
      if (socket != null) _peers.remove(socket);
      _pending--;
      if (identical(_guest, socket)) {
        _guest = null;
        cemuControllers.cancelTouch();
        _guestWebRtc = false;
        onEvent?.call('Remote screen disconnected from this host');
        _frameBusy = false;
        _deliverPad(RemotePad.neutral, false);
        _deliverTouch(RemoteTouch.released);
        onAction?.call('shift-up');
        _targetKey = null;
        _syncTarget();
        _emit();
      }
    }
  }

  void _markVideoActive() {
    if (_videoActive) return;
    _videoActive = true;
    _firstFrameDeadline?.cancel();
    _sendStatus('$_gameName secondary screen', clear: false);
  }

  Future<void> _sendFrame(Object? arguments) async {
    if (arguments is! Map ||
        arguments['id'] != _captureId ||
        arguments['bytes'] is! Uint8List)
      return;
    final id = _captureId, peer = _guest;
    final bytes = arguments['bytes'] as Uint8List;
    if (peer == null ||
        _frameBusy ||
        bytes.isEmpty ||
        bytes.length > 1024 * 1024)
      return;
    _frameBusy = true;
    if (!_videoActive) {
      _videoActive = true;
      _firstFrameDeadline?.cancel();
      _sendStatus('$_gameName secondary screen', clear: false);
    }
    final watch = Stopwatch()..start();
    try {
      await peer.sendFrame(bytes);
      _sentFrames++;
      _sentBytes += bytes.length;
      _writeMillis += watch.elapsedMicroseconds / 1000;
    } catch (e) {
      if (identical(peer, _guest))
        onEvent?.call('Remote video write failed. $e');
    } finally {
      if (id == _captureId && identical(peer, _guest)) {
        _frameBusy = false;
        unawaited(
          channel
              .invokeMethod<void>('nextFrame', {'id': id})
              .catchError((Object _) {}),
        );
      }
    }
  }

  void frameDecoded(Duration elapsed) {
    _decodedFrames++;
    _decodeMillis += elapsed.inMicroseconds / 1000;
  }

  void frameDecodeFailed() {
    _decodeErrors++;
  }

  void _reportVideo() {
    final now = _milliseconds, interval = now - _videoWindow;
    if (interval < 5000) return;
    if (_sentFrames > 0)
      onEvent?.call(
        'Remote video send: ${(_sentFrames * 1000 / interval).toStringAsFixed(1)} fps, ${(_sentBytes * 1000 / interval / 1024).toStringAsFixed(0)} KiB/s, ${(_writeMillis / _sentFrames).toStringAsFixed(2)} ms socket write',
      );
    if (connected &&
        _videoDiagnostics &&
        (_receivedFrames > 0 || _decodeErrors > 0))
      _client?.add(
        jsonEncode({
          'type': 'videoStats',
          'received': _receivedFrames,
          'decoded': _decodedFrames,
          'errors': _decodeErrors,
          'intervalMs': interval.clamp(100, 60000),
          'decodeMs': _decodedFrames == 0 ? 0 : _decodeMillis / _decodedFrames,
        }),
      );
    _videoWindow = now;
    _sentFrames = _sentBytes = _receivedFrames = _decodedFrames =
        _decodeErrors = 0;
    _writeMillis = _decodeMillis = 0;
  }

  void _deliverPad(RemotePad pad, bool present) {
    cemuControllers.update(
      remote: true,
      device: _guest,
      pad: pad,
      connected: present,
    );
    if ((!Platform.isMacOS && !Platform.isLinux) || socketPath == null) return;
    unawaited(
      channel
          .invokeMethod<void>('input', {
            'path': socketPath,
            'report': '${present ? 1 : 0} ${pad.report}',
          })
          .catchError((Object e) {
            error = 'Remote controller delivery failed. $e';
            _emit();
          }),
    );
  }

  void _deliverTouch(RemoteTouch touch) {
    if (!Platform.isMacOS || socketPath == null) return;
    unawaited(
      channel
          .invokeMethod<void>('input', {
            'path': socketPath,
            'report': touch.report,
          })
          .catchError((Object e) {
            error = 'Remote touch delivery failed. $e';
            _emit();
          }),
    );
  }

  void touch(RemoteTouch value) {
    _touch = touchSupported && _foreground ? value : RemoteTouch.released;
    _sendTouch();
  }

  void _sendTouch() {
    if (touchSupported)
      _client?.add(
        jsonEncode({'type': 'touch', ..._touch.json, 'sent': _milliseconds}),
      );
  }

  void setGame(int? pid, String? name, Map<String, Object>? target) {
    _gamePid = pid;
    _gameName = name;
    _target = target;
    _syncTarget();
  }

  void _syncTarget() {
    if (!canHost || _closed) return;
    final compatible =
        hasGuest &&
        {'melonDS', 'Azahar', 'Cemu'}.contains(_gameName) &&
        (_gameName != 'Cemu' || _guestGeometry) &&
        _gamePid != null &&
        _target != null &&
        (_gameName != 'Cemu' ||
            !Platform.isMacOS ||
            _target!['remoteCapture'] != null) &&
        (_gameName != 'melonDS' ||
            !Platform.isMacOS ||
            _target!['remoteCapture'] != null);
    final key = compatible
        ? '$_gamePid:$_gameName:${_target!['birth'] ?? _target!['seconds']}:${_target!['remoteCapture']}'
        : '';
    if (_targetWork != null) {
      if (_targetKey != key && !_captureCancelling) {
        _captureCancelling = true;
        ++_captureId;
        _frameBusy = false;
        _videoActive = false;
        _firstFrameDeadline?.cancel();
        _targetKey = null;
        _desktopCapture?.close();
        unawaited(_rtcHost?.close());
        unawaited(
          channel.invokeMethod<void>('cancelCapture').catchError((Object _) {}),
        );
      }
      return;
    }
    if (_targetKey == key) return;
    _targetKey = key;
    final id = ++_captureId;
    _frameBusy = false;
    _videoActive = false;
    _firstFrameDeadline?.cancel();
    if (compatible) {
      _sendStatus('Starting $_gameName secondary screen…');
    } else if (hasGuest && _gameName == 'Cemu' && !_guestGeometry) {
      _sendStatus(
        'Wii U Remote screen needs a newer Broomm client. Update the remote device, then reconnect.',
      );
    } else {
      _sendStatus('Waiting for a compatible emulator to be launched.');
    }
    final args = compatible
        ? <String, Object>{..._target!, 'name': _gameName!, 'id': id}
        : null;
    final work = _capture(args, id);
    _targetWork = work;
    unawaited(
      work
          .then(
            (_) {
              if (_targetKey != key) return;
              // A started stream is not proof of a frame. _sendFrame marks it live.
              if (compatible && !_videoActive) {
                _firstFrameDeadline = Timer(const Duration(seconds: 4), () {
                  if (id == _captureId && !_videoActive)
                    _sendStatus(
                      'No video frames from $_gameName. Use Retry screen to reconnect capture.',
                    );
                });
              }
            },
            onError: (Object e) {
              if (id != _captureId) return;
              _firstFrameDeadline?.cancel();
              _sendStatus('Screen capture needs attention. $e');
            },
          )
          .whenComplete(() {
            _targetWork = null;
            _captureCancelling = false;
            _syncTarget();
          }),
    );
  }

  Future<void> _capture(Map<String, Object>? args, int id) async {
    _desktopCapture?.close();
    _desktopCapture = null;
    final previous = _rtcHost;
    _rtcHost = null;
    // Native capture releases its source before the plugin's stream is disposed.
    if (previous != null) {
      await channel.invokeMethod<void>('capture');
      await previous.close();
    }
    if (id != _captureId || _closed) return;
    if (args == null || !_guestWebRtc) {
      if (args != null && !Platform.isMacOS) {
        throw StateError(
          'Linux and Windows hosting require a current WebRTC remote-screen client.',
        );
      }
      await channel.invokeMethod<void>('capture', args);
      return;
    }
    final peer = _guest!;
    late final RemoteRtcVideo video;
    video = RemoteRtcVideo(
      id: id,
      sender: true,
      send: (signal) async {
        if (id == _captureId && identical(peer, _guest))
          await peer.sendSignal(signal);
      },
      changed: () {
        if (id == _captureId && !_closed && video.firstFrame)
          _markVideoActive();
      },
      event: onEvent,
      problem: (message) {
        if (id != _captureId || _closed) return;
        _sendStatus(message);
        _desktopCapture?.close();
        unawaited(
          channel.invokeMethod<void>('cancelCapture').catchError((Object _) {}),
        );
      },
    );
    _rtcHost = video;
    if (!Platform.isMacOS) {
      final desktop = DesktopWindowCapture(
        problem: (message) {
          if (id != _captureId || _closed) return;
          _sendStatus(message);
          unawaited(video.close());
        },
      );
      _desktopCapture = desktop;
      try {
        await video.startSender(
          (_) async {},
          openStream: () => desktop.open(args),
        );
      } catch (_) {
        desktop.close();
        await video.close();
        rethrow;
      }
      return;
    }
    await video.startSender((stream) async {
      if (id != _captureId || _closed) throw StateError('Capture cancelled.');
      await channel.invokeMethod<void>('capture', {
        ...args,
        'streamId': stream.id,
      });
    });
  }

  String? _lastStatus;
  void _sendStatus(String value, {bool clear = true}) {
    if (_lastStatus != value) onEvent?.call('Remote screen: $value');
    _lastStatus = value;
    _guest?.add(
      jsonEncode({
        'type': 'status',
        'message': value,
        'clear': clear,
        'touch':
            (_gameName == 'melonDS' && _target?['remoteCapture'] != null) ||
            (_gameName == 'Cemu' && _guestGeometry && _target != null),
        'geometry':
            (_gameName == 'Cemu' && _guestGeometry
                    ? RemoteScreenSize.wiiu
                    : RemoteScreenSize.ds)
                .json,
      }),
    );
  }

  Future<void> discover() {
    if (_closed) return Future.value();
    return _discoveryWork ??= _discover().whenComplete(
      () => _discoveryWork = null,
    );
  }

  Future<RawDatagramSocket> _bindDatagram(int port) =>
      datagramSocket?.call(port) ??
      RawDatagramSocket.bind(InternetAddress.anyIPv4, port);

  Future<void> _discover() async {
    _discoveryTimer?.cancel();
    _discovery?.close();
    discovered.clear();
    discoveryError = null;
    _emit();
    try {
      final socket = _discovery = await _bindDatagram(0);
      if (_closed) {
        socket.close();
        return;
      }
      socket.broadcastEnabled = true;
      socket.listen(
        (event) {
          if (event != RawSocketEvent.read) return;
          final packet = socket.receive();
          if (packet == null || packet.data.length > 200) return;
          try {
            final message = jsonDecode(utf8.decode(packet.data));
            if (message is Map &&
                message['broomm'] == 1 &&
                message['port'] is int) {
              discovered.add(
                RemoteAddress.parse(
                  '${packet.address.address}:${message['port']}',
                ).label,
              );
              _emit();
            }
          } catch (_) {
            /* Ignore unrelated discovery traffic. */
          }
        },
        onError: (Object error) {
          socket.close();
          // A queued error from a previous search must not cancel its replacement.
          if (_closed || !identical(_discovery, socket)) return;
          _discovery = null;
          _discoveryTimer?.cancel();
          discoveryError =
              'Discovery is unavailable. Enter the host address below. $error';
          _emit();
        },
      );
      socket.send(
        utf8.encode('BROOMM_DISCOVER1'),
        InternetAddress('255.255.255.255'),
        remotePort,
      );
      _discoveryTimer = Timer(const Duration(seconds: 3), () {
        socket.close();
        if (identical(_discovery, socket)) _discovery = null;
      });
    } catch (e) {
      _discovery?.close();
      discoveryError =
          'Discovery is unavailable. Enter the host address below. $e';
      _emit();
    }
  }

  Future<void> connect(String address, String code) async {
    if (connecting || connected) return;
    if (_guest != null) {
      error = 'This device already hosts a remote screen. Disconnect that client before connecting to another host.';
      _emit();
      return;
    }
    connecting = true;
    error = null;
    frame = null;
    _clientWebRtc = false;
    _lastVideoOffer = 0;
    _emit();
    final generation = ++_generation;
    RemoteConnection? socket;
    try {
      final target = RemoteAddress.parse(address);
      if (canHost &&
          target.port == port &&
          (addresses.contains(target.host) ||
              {'127.0.0.1', 'localhost', '::1'}.contains(target.host))) {
        throw StateError('Choose a Broomm host on another device.');
      }
      socket = RemoteConnection(
        await Socket.connect(
          target.host,
          target.port,
          timeout: const Duration(seconds: 5),
        ),
      );
      if (_closed || generation != _generation) {
        await socket.close();
        return;
      }
      final ready = Completer<void>();
      socket.listen(
        (data) {
          if (generation != _generation || _closed) return;
          try {
            _lastHost = DateTime.now();
            if (data is List<int>) {
              if (!connected || data.length > 1024 * 1024)
                throw const FormatException('Invalid frame.');
              _receivedFrames++;
              frame = data is Uint8List ? data : Uint8List.fromList(data);
              _emit();
              return;
            }
            if (data is RemoteSignal) {
              if (!_clientWebRtc)
                throw const FormatException('Video is not negotiated.');
              final signal = readVideoSignal(data);
              final id = signal['id'] as int;
              if (signal['type'] == 'offer' && id > _lastVideoOffer) {
                _lastVideoOffer = id;
                unawaited(rtcVideo?.close());
                late final RemoteRtcVideo video;
                video = RemoteRtcVideo(
                  id: id,
                  sender: false,
                  send: (value) async {
                    if (generation == _generation)
                      await socket?.sendSignal(value);
                  },
                  changed: () {
                    if (identical(rtcVideo, video)) _emit();
                  },
                  event: onEvent,
                  report: (value) {
                    if (generation == _generation)
                      socket?.add(
                        jsonEncode({'type': 'rtcStats', 'report': value}),
                      );
                  },
                  problem: (message) {
                    if (generation == _generation &&
                        identical(rtcVideo, video)) {
                      status = message;
                      _emit();
                    }
                  },
                );
                rtcVideo = video;
              }
              rtcVideo?.signal(signal);
              return;
            }
            final message = remoteMessage(data);
            if (message['type'] == 'ready' &&
                message['version'] == remoteProtocol &&
                !ready.isCompleted) {
              _videoDiagnostics = message['videoDiagnostics'] == true;
              _clientWebRtc = message['video'] == 'webrtc-1';
              _videoWindow = _milliseconds;
              ready.complete();
            } else if (message['type'] == 'status' &&
                message['message'] is String) {
              touch(RemoteTouch.released);
              screenSize = RemoteScreenSize.read(message['geometry']);
              touchSupported = message['touch'] == true;
              status = message['message'];
              final active =
                  status == 'melonDS secondary screen' ||
                  status == 'Azahar secondary screen' ||
                  status == 'Cemu secondary screen';
              if (message['clear'] == true ||
                  (message['clear'] != false && !active)) {
                frame = null;
                final previous = rtcVideo;
                rtcVideo = null;
                unawaited(previous?.close());
              }
              _emit();
            }
          } catch (e) {
            socket?.close(1002, 'Invalid host message');
          }
        },
        onError: (Object e) {
          if (!ready.isCompleted) ready.completeError(e);
        },
        onDone: () {
          if (!ready.isCompleted)
            ready.completeError(
              StateError('Connection refused. Check the host code.'),
            );
          if (generation == _generation) {
            _client = null;
            final video = rtcVideo;
            rtcVideo = null;
            unawaited(video?.close());
            frame = null;
            error = 'Disconnected from the host. Reconnect to continue.';
            _setInput(false);
            _emit();
          }
        },
      );
      socket.add(
        jsonEncode({
          'type': 'hello',
          'video': 'webrtc-1',
          'screenGeometry': true,
          'version': remoteProtocol,
          'sent': _milliseconds,
          'code': code.trim().toLowerCase(),
        }),
      );
      await ready.future.timeout(const Duration(seconds: 5));
      if (_closed || generation != _generation) {
        await socket.close();
        return;
      }
      _client = socket;
      _lastHost = DateTime.now();
      _clientAddress = target;
      _pad = RemotePad.neutral;
      _padPresent = false;
      _setInput(true);
      await history.remember(target, code.trim().toLowerCase());
    } catch (e) {
      await socket?.close();
      if (generation == _generation) error = 'Could not connect. $e';
    } finally {
      if (generation == _generation) {
        connecting = false;
        _emit();
      }
    }
  }

  void localPad(Object? value) {
    try {
      final device = value is Map ? value['device'] : null;
      if (_sourceDevice != null && device != _sourceDevice) {
        _client?.add(
          jsonEncode({
            'type': 'pad',
            ...RemotePad.neutral.json,
            'connected': false,
            'sent': _milliseconds,
          }),
        );
      }
      _sourceDevice = device;
      _pad = RemotePad.read(value);
      _padPresent = value is Map && value['connected'] == true;
    } catch (_) {
      _pad = RemotePad.neutral;
      _padPresent = false;
    }
    cemuControllers.update(
      remote: false,
      device: _sourceDevice,
      pad: _pad,
      connected: _padPresent,
    );
    _sendPad();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (!_foreground) {
      touch(RemoteTouch.released);
      _client?.add(
        jsonEncode({
          'type': 'action',
          'action': 'shift-up',
          'sent': _milliseconds,
        }),
      );
      _pad = RemotePad.neutral;
      _padPresent = false;
    }
    _sendPad();
  }

  Future<void> cemuPairing(bool enabled) async {
    // Linux and Windows already publish raw samples during navigation.
    if (!Platform.isMacOS) return;
    try {
      await channel
          .invokeMethod<void>('cemuPairing', enabled)
          .timeout(const Duration(seconds: 2));
    } catch (error) {
      if (enabled) rethrow;
      onEvent?.call('Could not stop Cemu controller monitoring. $error');
    }
  }

  void _setInput(bool enabled) {
    unawaited(
      channel
          .invokeMethod<void>('controller', enabled)
          .catchError((Object _) {}),
    );
  }

  void action(String action) {
    if (_foreground && remoteActions.contains(action))
      _client?.add(
        jsonEncode({'type': 'action', 'action': action, 'sent': _milliseconds}),
      );
  }

  void _sendPad() {
    _client?.add(
      jsonEncode({
        'type': 'pad',
        ..._pad.json,
        'connected': _padPresent && _foreground,
        'sent': _milliseconds,
      }),
    );
  }

  void retryCapture() => _client?.add(jsonEncode({'type': 'retryCapture'}));
  void frameDisplayed() => _client?.add(jsonEncode({'type': 'frameAck'}));
  Future<void> disconnect() async {
    ++_generation;
    connecting = false;
    touch(RemoteTouch.released);
    touchSupported = false;
    screenSize = RemoteScreenSize.ds;
    final client = _client;
    final video = rtcVideo;
    rtcVideo = null;
    _client = null;
    frame = null;
    _setInput(false);
    await client?.close();
    await video?.close();
    _emit();
  }

  void _emit() {
    if (!_closed) notifyListeners();
  }

  Future<void> close() => _closeWork ??= _close();
  Future<void> _close() async {
    _closed = true;
    await _startup;
    await _discoveryWork;
    WidgetsBinding.instance.removeObserver(this);
    await disconnect();
    _firstFrameDeadline?.cancel();
    _heartbeat?.cancel();
    _retry?.cancel();
    _discoveryTimer?.cancel();
    _advertiser?.close();
    _discovery?.close();
    for (final peer in _peers.toList()) {
      await peer.close();
    }
    await _server?.close();
    if (Platform.isMacOS) {
      try {
        await channel.invokeMethod<void>('capture');
      } on MissingPluginException {
        /* Tests and clients can run without capture. */
      }
    }
    _desktopCapture?.close();
    _desktopCapture = null;
    await _rtcHost?.close();
    _rtcHost = null;
    await cemuControllers.close();
    channel.setMethodCallHandler(null);
    // The emulator owns the IPC socket until its writer has stopped.
    if (_gamePid == null && _ipc != null) await _ipc!.delete(recursive: true);
  }
}
