import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter/material.dart';

import '../core/services/mqtt_service.dart';
import '../core/services/firebase_service.dart';
import 'energy_live_data.dart';

class MQTTProvider extends ChangeNotifier {
  final MQTTService mqtt = MQTTService.instance;
  final FirebaseService firebase = FirebaseService.instance;
  final EnergyLiveData _live = EnergyLiveData.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  StreamSubscription<User?>? _authSubscription;
  String? _ownerUid;
  String? _queuedUid;

  MQTTProvider() {
    _authSubscription = _auth.authStateChanges().listen((user) {
      if (_ownerUid != null && user?.uid != _ownerUid) {
        disconnectMQTT();
      }
    });
  }

  bool _ownsSession(String uid, int session) =>
      !_disposed && _session == session && _ownerUid == uid &&
      _auth.currentUser?.uid == uid;

  // Broker MUST authenticate the account and enforce owner-scoped ACLs.
  // This Dart-side scoping is not a substitute for server authorization.
  String _userTopic(String uid) => 'smart_home/users/$uid';

  bool _connected = false;
  bool _connecting = false;
  bool _disposed = false;
  int _session = 0;
  int? _subscribedSession;

  bool get connected => _connected && _ownerUid != null &&
      _auth.currentUser?.uid == _ownerUid;
  bool get connecting => _connecting;

  Map<String, dynamic>? _latestEnergy;
  // Retain the original getter for screens using device01.
  Map<String, dynamic>? get latestEnergy => connected ? _latestEnergy : null;

  final Map<int, Map<String, dynamic>> _channels = {};
  Map<int, Map<String, dynamic>> get channels =>
      !connected ? const <int, Map<String, dynamic>>{} : Map.unmodifiable(_channels.map(
        (key, value) => MapEntry(key, Map<String, dynamic>.unmodifiable(value)),
      ));

  // Logical channel IDs on the existing MQTT topic structure.
  // All three can be published by a single ESP32.
  static const _deviceIds = <int, String>{
    1: 'device01',
    2: 'device02',
    3: 'device03',
  };

  Future<void> connectMQTT() async {
    if (_disposed) return;
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      disconnectMQTT();
      return;
    }
    if (_connecting) {
      if (_ownerUid != uid) _queuedUid = uid;
      return;
    }
    if (connected && _ownerUid == uid) return;
    if (_ownerUid != null && _ownerUid != uid) disconnectMQTT();

    _ownerUid = uid;
    _connecting = true;
    final session = ++_session;
    notifyListeners();

    try {
      await mqtt.connect();

      if (!_ownsSession(uid, session)) {
        mqtt.disconnect();
        return;
      }

      _connected = true;

      // The adapter uses home/chN internally; broker topics include UID.
      // Use only an authenticated client whose broker ACL matches the UID.
      _live.onConnected((String topic, String payload) {
        if (!_ownsSession(uid, session) || !connected) {
          throw StateError('Account session changed');
        }
        final match = RegExp(
          '^${RegExp.escape(EnergyLiveData.topicPrefix)}/ch([1-3])/set\$',
        ).firstMatch(topic);

        if (match == null || (payload != 'ON' && payload != 'OFF')) {
          throw ArgumentError('Invalid channel command');
        }

        final channel = int.parse(match.group(1)!);
        sendDeviceCommand(_deviceIds[channel]!, payload == 'ON');
      });

      subscribeEnergy();
    } catch (e) {
      debugPrint('MQTT Provider Error: $e');

      if (!_disposed && session == _session) {
        _clearConnection();
        try {
          mqtt.disconnect();
        } catch (disconnectError) {
          debugPrint('MQTT Disconnect Error: $disconnectError');
        }
      }
    } finally {
      _connecting = false;
      final queued = _queuedUid;
      _queuedUid = null;
      if (!_disposed) {
        notifyListeners();
        if (queued != null && _auth.currentUser?.uid == queued && !connected) {
          unawaited(connectMQTT());
        }
      }
    }
  }

  void subscribeEnergy() {
    final uid = _ownerUid;
    if (_disposed || !connected || uid == null ||
        _subscribedSession == _session) return;

    final session = _session;
    _subscribedSession = session;

    for (final entry in _deviceIds.entries) {
      final channel = entry.key;
      final deviceId = entry.value;

      mqtt.subscribe(
        '\${_userTopic(uid)}/energy/$deviceId',
        onMessage: (String message) async {
          if (!_ownsSession(uid, session) || !connected) return;

          try {
            final decoded = jsonDecode(message);
            if (decoded is! Map<String, dynamic>) return;

            // Require owner and channel in telemetry, in addition to topic ACL.
            if (decoded['userId'] != uid) return;
            final id = decoded['channel'];
            if (int.tryParse(id.toString()) != channel) {
              debugPrint('MQTT channel does not match topic: $deviceId');
              return;
            }

            final data = <String, dynamic>{
              ...decoded,
              'userId': uid,
              'channel': channel,
              'deviceId': deviceId,
              'voltage': _measurement(decoded['voltage']),
              'current': _measurement(decoded['current']),
              'power': _measurement(decoded['power']),
              'energy': _measurement(decoded['energy']),
              'frequency': _measurement(decoded['frequency']),
              'powerFactor': _measurement(
                decoded['powerFactor'] ?? decoded['pf'],
                max: 1,
              ),
              // No assumed relay state if telemetry has no confirmation.
              'relay': _relayStatus(decoded['relay'] ?? decoded['status']),
            };

            // Update both the existing Provider and the new dashboard.
            _channels[channel] = Map<String, dynamic>.unmodifiable(data);
            if (channel == 1) {
              _latestEnergy = _channels[channel];
            }

            _live.onMessage(
              '${EnergyLiveData.topicPrefix}/ch$channel/data',
              jsonEncode(data),
            );
            notifyListeners();

            // Preserve Firebase logging; only complete, valid measurements
            // are saved. Never substitute zero for a missing sensor reading.
            if (_ownsSession(uid, session)) {
              await _saveEnergyLog(uid, channel, deviceId, data);
            }
          } catch (e) {
            debugPrint('MQTT DATA ERROR ($deviceId): $e');
          }
        },
      );
    }
  }

  static double? _measurement(dynamic raw, {double? max}) {
    final value = raw is num
        ? raw.toDouble()
        : raw is String
            ? double.tryParse(raw)
            : null;
    if (value == null ||
        !value.isFinite ||
        value < 0 ||
        (max != null && value > max)) {
      return null;
    }
    return value;
  }

  static bool? _relayStatus(dynamic raw) {
    if (raw is bool) return raw;
    if (raw == 1) return true;
    if (raw == 0) return false;
    if (raw is String) {
      switch (raw.trim().toUpperCase()) {
        case 'ON':
        case 'TRUE':
        case '1':
          return true;
        case 'OFF':
        case 'FALSE':
        case '0':
          return false;
      }
    }
    return null;
  }

  Future<void> _saveEnergyLog(
    String uid,
    int channel,
    String deviceId,
    Map<String, dynamic> data,
  ) async {
    // The Firestore rules must enforce request.auth.uid == userId.
    if (_auth.currentUser?.uid != uid) return;
    if (data['voltage'] == null ||
        data['current'] == null ||
        data['power'] == null ||
        data['energy'] == null) {
      return;
    }

    try {
      await firebase.addData(
        collection: 'energy_logs',
        data: {
          'userId': uid,
          'channel': channel,
          'deviceId': deviceId,
          'voltage': data['voltage'],
          'current': data['current'],
          'power': data['power'],
          'energy': data['energy'],
          'frequency': data['frequency'],
          'powerFactor': data['powerFactor'],
          'relay': data['relay'],
          'timestamp': DateTime.now(),
        },
      );
    } catch (e) {
      // Cloud logging must not block local real-time display.
      debugPrint('ENERGY LOG ERROR ($deviceId): $e');
    }
  }

  void sendDeviceCommand(String deviceId, bool status) {
    final uid = _ownerUid;
    if (_disposed || !connected || uid == null) {
      throw StateError('MQTT is not connected for this account');
    }
    if (!_deviceIds.containsValue(deviceId)) {
      throw ArgumentError('Unregistered channel');
    }

    // Keep the original control topic and JSON format.
    // MQTTService.publish must send commands with retain=false.
    mqtt.publish(
      '\${_userTopic(uid)}/device/$deviceId/control',
      jsonEncode({'userId': uid, 'status': status ? 'ON' : 'OFF'}),
    );
  }

  // Call on actual MQTT disconnect (including unexpected disconnect)
  // when MQTTService exposes a connection-state callback.
  void handleConnectionLost() {
    if (_disposed) return;
    _clearConnection();
    notifyListeners();
  }

  void _clearConnection() {
    ++_session;
    _connected = false;
    _ownerUid = null;
    _queuedUid = null;
    _subscribedSession = null;
    _latestEnergy = null;
    _channels.clear();
    _live.onDisconnected();
  }

  void disconnectMQTT() {
    if (_disposed) return;
    _clearConnection();

    try {
      mqtt.disconnect();
    } catch (e) {
      debugPrint('MQTT Disconnect Error: $e');
    } finally {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _authSubscription?.cancel();
    _authSubscription = null;
    _clearConnection();

    try {
      mqtt.disconnect();
    } catch (e) {
      debugPrint('MQTT Dispose Error: $e');
    }

    super.dispose();
  }
}
