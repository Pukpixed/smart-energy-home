import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../providers/mqtt_provider.dart';
import '../auth/welcome_screen.dart';
import '../../providers/energy_live_data.dart';

const _bg = Color(0xFF071C24);
const _card = Color(0xFF102C36);
const _accent = Color(0xFF41D6C3);
const _muted = Color(0xFF9CB7BF);
const _colors = [_accent, Color(0xFFFFD166), Color(0xFF90CAF9)];

String _format(double? value, int digits, String unit) =>
    value == null ? '—' : '${value.toStringAsFixed(digits)} $unit';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = EnergyLiveData.instance;
    return AnimatedBuilder(
      animation: data,
      builder: (context, _) {
        final allFresh = List.generate(3, (i) => data.fresh(i + 1))
            .every((v) => v);
        final power = data.total((r) => r.power);
        final energy = data.total((r) => r.energy);
        return Scaffold(
          backgroundColor: _bg,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Row(children: [
                  const Icon(Icons.home_rounded, color: _accent, size: 32),
                  const SizedBox(width: 10),
                  const Expanded(child: Text('Smart Energy Home',
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white, fontSize: 20,
                      fontWeight: FontWeight.bold))),
                  Icon(data.connected ? Icons.wifi : Icons.wifi_off,
                    color: data.connected ? _accent : _muted, size: 22),
                  IconButton(
                    tooltip: 'ตั้งค่า / บัญชีผู้ใช้',
                    icon: const Icon(Icons.settings_rounded, color: _accent),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const _SettingsPage()),
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                Text(!data.connected ? 'MQTT ยังไม่เชื่อมต่อ'
                  : allFresh ? 'รับข้อมูลจากทั้ง 3 Channel'
                  : 'MQTT เชื่อมต่อ • รอข้อมูล ESP32',
                  style: TextStyle(color: allFresh ? _accent : _muted)),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [
                      Color(0xFF087A70), Color(0xFF10565A),
                    ]),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('กำลังไฟฟ้ารวม', style: TextStyle(
                        color: Colors.white70, fontSize: 17)),
                      const SizedBox(height: 8),
                      FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                        child: Text(_format(power, 1, 'W'), style: const TextStyle(
                          color: Colors.white, fontSize: 42, fontWeight: FontWeight.bold))),
                      const SizedBox(height: 10),
                      Text('พลังงานสะสมรวม  ${_format(energy, 3, 'kWh')}',
                        style: const TextStyle(color: Colors.white70, fontSize: 14)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(children: List.generate(3, (i) {
                  final channel = i + 1;
                  final r = data.fresh(channel) ? data.reading(channel) : null;
                  return Expanded(child: Padding(
                    padding: EdgeInsets.only(right: i == 2 ? 0 : 8),
                    child: Material(color: _card, borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => Navigator.push(context, MaterialPageRoute<void>(
                          builder: (_) => _ChannelPage(channel: channel))),
                        child: Padding(padding: const EdgeInsets.all(10),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.electrical_services, color: _colors[i], size: 28),
                              const SizedBox(height: 13),
                              FittedBox(fit: BoxFit.scaleDown,
                                child: Text('Channel $channel', style: const TextStyle(
                                  color: Colors.white70, fontSize: 14))),
                              const SizedBox(height: 6),
                              FittedBox(fit: BoxFit.scaleDown,
                                child: Text(_format(r?.power, 1, 'W'), style: const TextStyle(
                                  color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold))),
                              const SizedBox(height: 12),
                              Row(children: [
                                Icon(Icons.circle, size: 8,
                                  color: r?.relay == true ? _accent : _muted),
                                const SizedBox(width: 4),
                                Expanded(child: Text(r?.relay == null ? '—' : r!.relay! ? 'ON' : 'OFF',
                                  style: const TextStyle(color: Colors.white70, fontSize: 12))),
                                const Icon(Icons.chevron_right, color: _muted, size: 15)
                              ]),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ));
                })),
                const SizedBox(height: 26),
                const _Heading('รายละเอียดพลังงานไฟฟ้า'),
                const SizedBox(height: 10),
                // Voltage, frequency and PF are not additive across channels.
                // Keep the actual measurement for each channel instead.
                _Panel(child: Column(children: [
                  Row(children: [
                    const Expanded(flex: 4, child: Text('ค่าที่วัด', style: TextStyle(color: _muted))),
                    ...List.generate(3, (i) => Expanded(flex: 3,
                      child: Text('CH ${i + 1}', textAlign: TextAlign.center,
                        style: TextStyle(color: _colors[i], fontWeight: FontWeight.bold)))),
                  ]),
                  const Divider(color: Colors.white12),
                  _row(data, 'แรงดัน (V)', (r) => r.voltage, 1),
                  _row(data, 'กระแส (A)', (r) => r.current, 2),
                  _row(data, 'กำลังไฟ (W)', (r) => r.power, 1),
                  _row(data, 'พลังงาน (kWh)', (r) => r.energy, 3),
                  _row(data, 'ความถี่ (Hz)', (r) => r.frequency, 1),
                  _row(data, 'Power Factor', (r) => r.powerFactor, 2),
                ])),
                const SizedBox(height: 20),
                const Text('พลังงานสะสมเป็นค่าจากมิเตอร์ ไม่ใช่ค่าใช้จ่าย',
                  style: TextStyle(color: _muted, fontSize: 12)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _row(EnergyLiveData data, String label,
    double? Function(ChannelReading) field, int digits) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: [
        Expanded(flex: 4, child: Text(label, style: const TextStyle(
          color: Colors.white70, fontSize: 12))),
        ...List.generate(3, (i) {
          final n = i + 1;
          final r = data.fresh(n) ? data.reading(n) : null;
          final value = r == null ? null : field(r);
          return Expanded(flex: 3, child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value?.toStringAsFixed(digits) ?? '—',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          ));
        }),
      ]),
    );
  }
}

class _ChannelPage extends StatelessWidget {
  const _ChannelPage({required this.channel});
  final int channel;

  @override
  Widget build(BuildContext context) {
    final data = EnergyLiveData.instance;
    final color = _colors[channel - 1];
    return AnimatedBuilder(animation: data, builder: (context, _) {
      final r = data.fresh(channel) ? data.reading(channel) : null;
      final relay = r?.relay;
      final pending = data.pending(channel);
      return Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(backgroundColor: _bg, foregroundColor: Colors.white,
          title: Text('Channel $channel')),
        body: SafeArea(child: ListView(padding: const EdgeInsets.all(18), children: [
          _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r == null ? 'รอข้อมูล / ไม่ออนไลน์' : 'ข้อมูลล่าสุดจาก ESP32',
              style: TextStyle(color: r == null ? _muted : color)),
            const SizedBox(height: 14),
            const Text('กำลังไฟฟ้า', style: TextStyle(color: Colors.white70)),
            FittedBox(fit: BoxFit.scaleDown, child: Text(_format(r?.power, 1, 'W'),
              style: TextStyle(color: color, fontSize: 40, fontWeight: FontWeight.bold))),
          ])),
          const SizedBox(height: 16),
          _Panel(child: Column(children: [
            _metric('แรงดันไฟฟ้า', _format(r?.voltage, 1, 'V')),
            _metric('กระแสไฟฟ้า', _format(r?.current, 2, 'A')),
            _metric('กำลังไฟฟ้า', _format(r?.power, 1, 'W')),
            _metric('พลังงานสะสม', _format(r?.energy, 3, 'kWh')),
            _metric('ความถี่', _format(r?.frequency, 1, 'Hz')),
            _metric('Power Factor', _format(r?.powerFactor, 2, '')),
          ])),
          const SizedBox(height: 16),
          _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const _Heading('ควบคุม Relay'),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: Text(pending ? 'รอยืนยันจาก ESP32'
                : relay == null ? 'ยังไม่ทราบสถานะ'
                : relay ? 'เปิด (ON)' : 'ปิด (OFF)',
                style: const TextStyle(color: Colors.white))),
            ]),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity,
              child: _RelayButton(data: data, channel: channel)),
            if (data.error(channel) != null)
              Text(data.error(channel)!, style: const TextStyle(color: Colors.amber)),
          ])),
        ])),
      );
    });
  }

  Widget _metric(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(children: [
      Expanded(child: Text(label, style: const TextStyle(color: Colors.white70))),
      const SizedBox(width: 8),
      Text(value, style: const TextStyle(color: Colors.white,
        fontSize: 16, fontWeight: FontWeight.bold)),
    ]),
  );
}

// Both screens share the same control and confirmed MQTT relay state.
// A missing or stale reading disables control instead of assuming OFF.
class _RelayButton extends StatelessWidget {
  const _RelayButton({required this.data, required this.channel});

  final EnergyLiveData data;
  final int channel;

  @override
  Widget build(BuildContext context) {
    final relay = data.fresh(channel) ? data.reading(channel)?.relay : null;
    final pending = data.pending(channel);
    final enabled = data.connected && relay != null && !pending;
    final label = pending ? 'รอยืนยัน'
        : relay == null ? 'ON/OFF'
        : relay ? 'ปิด OFF' : 'เปิด ON';
    final background = relay == true
        ? const Color(0xFFB64343) : const Color(0xFF41D6C3);

    return Tooltip(
      message: pending ? 'รอ ESP32 ยืนยันคำสั่ง'
          : relay == null ? 'รอข้อมูลสถานะ Relay จาก ESP32'
          : 'ควบคุม Channel $channel',
      child: FilledButton(
        onPressed: enabled ? () => data.setRelay(channel, !relay!) : null,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: relay == true ? Colors.white : _bg,
          disabledBackgroundColor: const Color(0xFF29434D),
          disabledForegroundColor: const Color(0xFFB0C3C9),
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (pending)
              const SizedBox(width: 14, height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2, color: Color(0xFFB0C3C9)))
            else
              const Icon(Icons.power_settings_new, size: 18),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(
              fontSize: 12, fontWeight: FontWeight.bold)),
          ]),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(16)),
    child: child,
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Text(label, style: const TextStyle(
    color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold));
}


// Account settings: only the Firebase-authenticated user's own profile.
class _SettingsPage extends StatefulWidget {
  const _SettingsPage();

  @override
  State<_SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<_SettingsPage> {
  final Stream<User?> _authStream = FirebaseAuth.instance.authStateChanges();
  bool _busy = false;

  Future<void> _signOut() async {
    if (_busy) return;
    final agreed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _card,
        title: const Text('ออกจากระบบ?', style: TextStyle(color: Colors.white)),
        content: const Text('ต้องการออกจากบัญชีนี้ใช่หรือไม่',
          style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('ยกเลิก', style: TextStyle(color: _muted))),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('ออกจากระบบ', style: TextStyle(color: _accent))),
        ],
      ),
    );
    if (!mounted || agreed != true) return;
    setState(() => _busy = true);
    try {
      // Disconnect and drop the previous user's live telemetry before signing out.
      context.read<MQTTProvider>().disconnectMQTT();
      EnergyLiveData.instance.onDisconnected();
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;
      _goWelcome();
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ออกจากระบบไม่สำเร็จ โปรดลองอีกครั้ง')),
      );
    }
  }

  void _goWelcome() {
    // Remove authenticated pages from the back stack.
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const WelcomeScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          foregroundColor: Colors.white,
          title: const Text('ตั้งค่า'),
        ),
        body: SafeArea(
          child: StreamBuilder<User?>(
            stream: _authStream,
            initialData: FirebaseAuth.instance.currentUser,
            builder: (context, snapshot) {
              final user = snapshot.data;
              final name = user?.displayName?.trim();
              return ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  const _Heading('บัญชีผู้ใช้งาน'),
                  const SizedBox(height: 12),
                  _Panel(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const CircleAvatar(radius: 26, backgroundColor: Color(0xFF1A4C53),
                          child: Icon(Icons.person_rounded, size: 28, color: _accent)),
                        const SizedBox(width: 14),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user == null ? 'ยังไม่ได้เข้าสู่ระบบ'
                              : name != null && name.isNotEmpty ? name : 'ผู้ใช้งาน',
                              style: const TextStyle(color: Colors.white, fontSize: 17,
                                fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text(user == null ? 'ไม่มีบัญชีที่ใช้งานอยู่'
                              : user.email ?? 'ไม่ระบุอีเมล',
                              style: const TextStyle(color: _muted, fontSize: 13)),
                          ],
                        )),
                      ]),
                      if (user != null) ...[
                        const SizedBox(height: 14),
                        const Divider(color: Colors.white12),
                        const SizedBox(height: 8),
                        const Text('รหัสบัญชี (Firebase UID)', style: TextStyle(color: _muted)),
                        const SizedBox(height: 5),
                        SelectableText(user.uid, style: const TextStyle(
                          color: Colors.white70, fontSize: 12)),
                        const SizedBox(height: 14),
                        const Row(children: [
                          Icon(Icons.verified_user_outlined, color: _accent, size: 20),
                          SizedBox(width: 8),
                          Text('เข้าสู่ระบบแล้ว', style: TextStyle(color: _accent)),
                        ]),
                      ],
                    ],
                  )),
                  const SizedBox(height: 22),
                  const _Heading('การเชื่อมต่อ'),
                  const SizedBox(height: 10),
                  AnimatedBuilder(
                    animation: EnergyLiveData.instance,
                    builder: (context, _) {
                      final connected = user != null && EnergyLiveData.instance.connected;
                      return _Panel(child: Row(children: [
                        Icon(connected ? Icons.wifi : Icons.wifi_off,
                          color: connected ? _accent : _muted),
                        const SizedBox(width: 12),
                        const Expanded(child: Text('MQTT', style: TextStyle(color: Colors.white))),
                        Text(connected ? 'เชื่อมต่อแล้ว' : 'ยังไม่เชื่อมต่อ',
                          style: TextStyle(color: connected ? _accent : _muted)),
                      ]));
                    },
                  ),
                  const SizedBox(height: 28),
                  SizedBox(height: 52, child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFB64343), foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _busy ? null : user == null ? _goWelcome : _signOut,
                    icon: _busy ? const SizedBox(width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.logout_rounded),
                    label: Text(_busy ? 'กำลังออกจากระบบ…'
                      : user == null ? 'กลับหน้าเข้าสู่ระบบ' : 'ออกจากระบบ',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  )),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
