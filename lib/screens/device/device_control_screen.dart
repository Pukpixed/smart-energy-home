import 'package:flutter/material.dart';

class DeviceControlScreen extends StatefulWidget {
  final String deviceName;
  final String roomName;

  const DeviceControlScreen({
    super.key,
    this.deviceName = 'เครื่องปรับอากาศ',
    this.roomName = 'ห้องนอน',
  });

  @override
  State<DeviceControlScreen> createState() => _DeviceControlScreenState();
}

class _DeviceControlScreenState extends State<DeviceControlScreen> {
  bool _isOn = true;
  double _temperature = 24;
  String _selectedMode = 'เย็น';
  int _fanSpeed = 2;

  static const Color backgroundColor = Color(0xFF071C24);
  static const Color cardColor = Color(0xFF102C36);
  static const Color primaryColor = Color(0xFF41D6C3);

  void _increaseTemperature() {
    if (_temperature < 30) {
      setState(() {
        _temperature++;
      });
    }
  }

  void _decreaseTemperature() {
    if (_temperature > 16) {
      setState(() {
        _temperature--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        foregroundColor: Colors.white,
        title: const Text(
          'ควบคุมอุปกรณ์',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDeviceHeader(),
              const SizedBox(height: 20),
              _buildPowerCard(),
              const SizedBox(height: 18),
              _buildTemperatureCard(),
              const SizedBox(height: 18),
              _buildModeCard(),
              const SizedBox(height: 18),
              _buildFanSpeedCard(),
              const SizedBox(height: 18),
              _buildEnergyCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceHeader() {
    return Row(
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(17),
          ),
          child: const Icon(
            Icons.ac_unit_rounded,
            color: primaryColor,
            size: 31,
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.deviceName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                widget.roomName,
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: _isOn ? Colors.greenAccent : Colors.white38,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }

  Widget _buildPowerCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: (_isOn ? primaryColor : Colors.white38)
                  .withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.power_settings_new_rounded,
              color: _isOn ? primaryColor : Colors.white38,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'สถานะอุปกรณ์',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isOn ? 'กำลังทำงาน' : 'ปิดอยู่',
                  style: TextStyle(
                    color: _isOn ? primaryColor : Colors.white70,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: _isOn,
            onChanged: (value) {
              setState(() {
                _isOn = value;
              });
            },
            activeThumbColor: primaryColor,
            activeTrackColor: primaryColor.withValues(alpha: 0.35),
            inactiveThumbColor: Colors.white54,
            inactiveTrackColor: Colors.white12,
          ),
        ],
      ),
    );
  }

  Widget _buildTemperatureCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF087A70),
            Color(0xFF10565A),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          const Text(
            'อุณหภูมิ',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '${_temperature.toInt()}°C',
            style: TextStyle(
              color: _isOn ? Colors.white : Colors.white38,
              fontSize: 52,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _TemperatureButton(
                icon: Icons.remove_rounded,
                enabled: _isOn && _temperature > 16,
                onPressed: _decreaseTemperature,
              ),
              const SizedBox(width: 25),
              _TemperatureButton(
                icon: Icons.add_rounded,
                enabled: _isOn && _temperature < 30,
                onPressed: _increaseTemperature,
              ),
            ],
          ),
          const SizedBox(height: 13),
          const Text(
            'ปรับได้ตั้งแต่ 16°C ถึง 30°C',
            style: TextStyle(
              color: Colors.white60,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeCard() {
    const modes = [
      ('เย็น', Icons.ac_unit_rounded),
      ('แห้ง', Icons.water_drop_outlined),
      ('พัดลม', Icons.air_rounded),
      ('อัตโนมัติ', Icons.autorenew_rounded),
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'โหมดการทำงาน',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: modes.map((mode) {
              final selected = _selectedMode == mode.$1;

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: InkWell(
                    onTap: _isOn
                        ? () {
                            setState(() {
                              _selectedMode = mode.$1;
                            });
                          }
                        : null,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 13,
                        horizontal: 4,
                      ),
                      decoration: BoxDecoration(
                        color: selected && _isOn
                            ? primaryColor.withValues(alpha: 0.16)
                            : Colors.white.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected && _isOn
                              ? primaryColor
                              : Colors.transparent,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            mode.$2,
                            color: selected && _isOn
                                ? primaryColor
                                : Colors.white38,
                          ),
                          const SizedBox(height: 7),
                          Text(
                            mode.$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: selected && _isOn
                                  ? primaryColor
                                  : Colors.white54,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFanSpeedCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ความแรงพัดลม',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 17),
          Row(
            children: List.generate(3, (index) {
              final speed = index + 1;
              final selected = _fanSpeed == speed;

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: OutlinedButton(
                    onPressed: _isOn
                        ? () {
                            setState(() {
                              _fanSpeed = speed;
                            });
                          }
                        : null,
                    style: OutlinedButton.styleFrom(
                      foregroundColor:
                          selected ? backgroundColor : Colors.white60,
                      backgroundColor:
                          selected ? primaryColor : Colors.transparent,
                      side: BorderSide(
                        color: selected ? primaryColor : Colors.white24,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: Text(
                      'ระดับ $speed',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildEnergyCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(19),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.bolt_rounded,
            color: Colors.amber,
            size: 30,
          ),
          SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'กำลังไฟขณะนี้',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 13,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  '850 W',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '3.57 บาท/ชม.',
            style: TextStyle(
              color: Color(0xFF41D6C3),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TemperatureButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onPressed;

  const _TemperatureButton({
    required this.icon,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: enabled
          ? Colors.white.withValues(alpha: 0.15)
          : Colors.white.withValues(alpha: 0.05),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: enabled ? onPressed : null,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 55,
          height: 55,
          child: Icon(
            icon,
            color: enabled ? Colors.white : Colors.white24,
            size: 30,
          ),
        ),
      ),
    );
  }
}
