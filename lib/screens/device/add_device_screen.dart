import 'package:flutter/material.dart';

class AddDeviceScreen extends StatefulWidget {
  const AddDeviceScreen({super.key});

  @override
  State<AddDeviceScreen> createState() => _AddDeviceScreenState();
}

class _AddDeviceScreenState extends State<AddDeviceScreen>
    with SingleTickerProviderStateMixin {
  static const Color backgroundColor = Color(0xFF071C24);
  static const Color cardColor = Color(0xFF102C36);
  static const Color primaryColor = Color(0xFF41D6C3);

  late final AnimationController _animationController;

  bool _isScanning = true;
  String? _connectingDevice;

  final List<_NearbyDevice> _nearbyDevices = const [
    _NearbyDevice(
      name: 'Smart Plug',
      macAddress: 'MAC: A0:C9:A0:12:34:01',
      icon: Icons.outlet_rounded,
    ),
    _NearbyDevice(
      name: 'Smart Bulb',
      macAddress: 'MAC: B8:27:EB:20:31:11',
      icon: Icons.lightbulb_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _scanDevices() async {
    if (_isScanning) return;

    setState(() {
      _isScanning = true;
    });

    _animationController.repeat();

    await Future<void>.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      _isScanning = false;
    });

    _animationController.stop();
  }

  Future<void> _connectDevice(_NearbyDevice device) async {
    if (_connectingDevice != null) return;

    setState(() {
      _connectingDevice = device.name;
    });

    await Future<void>.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    setState(() {
      _connectingDevice = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('เชื่อมต่อ ${device.name} สำเร็จ'),
        backgroundColor: cardColor,
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.pop(context, device.name);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'เพิ่มอุปกรณ์',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: primaryColor,
          backgroundColor: cardColor,
          onRefresh: _scanDevices,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
            children: [
              _buildBluetoothScanner(),
              const SizedBox(height: 34),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'อุปกรณ์ที่ค้นพบ',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _isScanning ? null : _scanDevices,
                    icon: const Icon(
                      Icons.refresh_rounded,
                      size: 18,
                    ),
                    label: const Text('ค้นหาอีกครั้ง'),
                    style: TextButton.styleFrom(
                      foregroundColor: primaryColor,
                      disabledForegroundColor: Colors.white24,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ..._nearbyDevices.map(
                (device) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildDeviceCard(device),
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'ตรวจสอบว่าอุปกรณ์เปิดอยู่และอยู่ใกล้โทรศัพท์ '
                'ก่อนเริ่มเชื่อมต่อ',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),

      // ไม่ใส่ bottomNavigationBar
    );
  }

  Widget _buildBluetoothScanner() {
    return Column(
      children: [
        SizedBox(
          width: 190,
          height: 190,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  final double value =
                      _isScanning ? _animationController.value : 0.40;

                  return Container(
                    width: 105 + (value * 75),
                    height: 105 + (value * 75),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primaryColor.withValues(
                        alpha: 0.02 + ((1 - value) * 0.035),
                      ),
                      border: Border.all(
                        color: primaryColor.withValues(
                          alpha: 0.04 + ((1 - value) * 0.06),
                        ),
                      ),
                    ),
                  );
                },
              ),
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primaryColor.withValues(alpha: 0.06),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withValues(alpha: 0.10),
                      blurRadius: 35,
                      spreadRadius: 7,
                    ),
                  ],
                ),
              ),
              Container(
                width: 63,
                height: 63,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primaryColor,
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withValues(alpha: 0.35),
                      blurRadius: 24,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.bluetooth_rounded,
                  color: Colors.white,
                  size: 34,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _isScanning
              ? 'กำลังค้นหาอุปกรณ์ใกล้เคียง...'
              : 'ค้นหาอุปกรณ์เสร็จแล้ว',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _isScanning
              ? 'กรุณารอสักครู่'
              : 'พบ ${_nearbyDevices.length} อุปกรณ์',
          style: const TextStyle(
            color: Colors.white38,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildDeviceCard(_NearbyDevice device) {
    final bool isConnecting = _connectingDevice == device.name;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.04),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              device.icon,
              color: Colors.white,
              size: 23,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  device.macAddress,
                  style: const TextStyle(
                    color: Colors.white38,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 38,
            height: 38,
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: _connectingDevice == null
                  ? () => _connectDevice(device)
                  : null,
              style: IconButton.styleFrom(
                backgroundColor: primaryColor,
                disabledBackgroundColor: primaryColor.withValues(alpha: 0.30),
                foregroundColor: Colors.white,
                shape: const CircleBorder(),
              ),
              icon: isConnecting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(
                      Icons.add_rounded,
                      size: 24,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NearbyDevice {
  final String name;
  final String macAddress;
  final IconData icon;

  const _NearbyDevice({
    required this.name,
    required this.macAddress,
    required this.icon,
  });
}
