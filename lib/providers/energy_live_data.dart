import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';

/// Adapter between the existing MQTTProvider and the dashboard.
/// Keep the existing MQTT broker, authentication, and connection lifecycle.
class EnergyLiveData extends ChangeNotifier {
  EnergyLiveData._();
  static final instance = EnergyLiveData._();

  // Assumed contract: home/ch1/data ... home/ch3/data and .../set.
  // Change this prefix to the actual, private device topic prefix.
  static const topicPrefix = 'home';
  static const staleAfter = Duration(seconds: 15);

  final _readings = <int, ChannelReading>{};
  final _pending = <int, _Pending>{};
  final _errors = <int, String>{};
  bool _connected = false;
  Timer? _clock;
  void Function(String topic, String payload)? _publish;

  bool get connected => _connected;
  ChannelReading? reading(int channel) => _readings[channel];
  bool fresh(int channel) {
    final r = reading(channel);
    return connected && r != null &&
        DateTime.now().difference(r.receivedAt) < staleAfter;
  }

  bool pending(int channel) => _pending.containsKey(channel);
  String? error(int channel) => _errors[channel];

  /// Call from the actual MQTT connected/subscribed callback, not before it.
  /// publish must throw if it cannot enqueue a command.
  void onConnected(void Function(String topic, String payload) publish) {
    _publish = publish;
    _connected = true;
    _readings.clear();
    _pending.clear();
    _errors.clear();
    _clock?.cancel();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = DateTime.now();
      for (final channel in _pending.keys.toList()) {
        if (now.difference(_pending[channel]!.sentAt) >=
            const Duration(seconds: 8)) {
          _pending.remove(channel);
          _errors[channel] = 'ไม่ได้รับการยืนยันจาก ESP32';
        }
      }
      notifyListeners();
    });
    notifyListeners();
  }

  /// Call from every disconnect/error/logout callback.
  void onDisconnected() {
    _connected = false;
    _publish = null;
    _clock?.cancel();
    _clock = null;
    _pending.clear();
    _errors.clear();
    _readings.clear();
    notifyListeners();
  }

  /// Call with the decoded text of each MQTT message received.
  /// Non-matching topics and malformed payloads are ignored.
  void onMessage(String topic, String payload) {
    if (!connected) return;
    final match = RegExp('^${RegExp.escape(topicPrefix)}/ch([1-3])/data\$')
        .firstMatch(topic);
    if (match == null) return;
    final channel = int.parse(match.group(1)!);
    try {
      final decoded = jsonDecode(payload);
      if (decoded is! Map<String, dynamic>) return;
      final id = decoded['channel'];
      if (id != null && id != channel) return;

      final r = ChannelReading.fromJson(decoded);
      _readings[channel] = r;
      final waiting = _pending[channel];
      if (waiting != null && r.relay == waiting.target) {
        _pending.remove(channel);
        _errors.remove(channel);
      }
      notifyListeners();
    } catch (_) {
      // Invalid telemetry must never create fake zero measurements.
    }
  }

  /// Do not change the displayed relay until fresh telemetry confirms it.
  /// The command is never retained or retried here.
  void setRelay(int channel, bool on) {
    final send = _publish;
    if (!fresh(channel) || send == null ||
        reading(channel)?.relay == null || pending(channel)) return;
    _errors.remove(channel);
    _pending[channel] = _Pending(on, DateTime.now());
    notifyListeners();
    try {
      send('$topicPrefix/ch$channel/set', on ? 'ON' : 'OFF');
    } catch (_) {
      _pending.remove(channel);
      _errors[channel] = 'ส่งคำสั่งไม่สำเร็จ';
      notifyListeners();
    }
  }

  /// All three measurements must be fresh before showing a system total.
  double? total(double? Function(ChannelReading r) getValue) {
    double sum = 0;
    for (var i = 1; i <= 3; i++) {
      if (!fresh(i)) return null;
      final v = getValue(_readings[i]!);
      if (v == null) return null;
      sum += v;
    }
    return sum;
  }
}

class _Pending {
  final bool target;
  final DateTime sentAt;
  const _Pending(this.target, this.sentAt);
}

class ChannelReading {
  final double? voltage, current, power, energy, frequency, powerFactor;
  final bool? relay;
  final DateTime receivedAt;

  const ChannelReading({
    required this.voltage, required this.current,
    required this.power, required this.energy,
    required this.frequency, required this.powerFactor,
    required this.relay, required this.receivedAt,
  });

  static double? _number(dynamic raw, {double? max}) {
    if (raw is! num) return null;
    final v = raw.toDouble();
    if (!v.isFinite || v < 0 || (max != null && v > max)) return null;
    return v;
  }

  factory ChannelReading.fromJson(Map<String, dynamic> json) {
    return ChannelReading(
      voltage: _number(json['voltage']),
      current: _number(json['current']),
      power: _number(json['power']),
      energy: _number(json['energy']),
      frequency: _number(json['frequency']),
      powerFactor: _number(json['powerFactor'], max: 1),
      relay: json['relay'] is bool ? json['relay'] as bool : null,
      receivedAt: DateTime.now(),
    );
  }
}
