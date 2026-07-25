import 'package:flutter/material.dart';

class DeviceScreen extends StatefulWidget {
  const DeviceScreen({super.key});

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen> {
  int _selectedCategory = 0;

  static const Color backgroundColor = Color(0xFF071C24);
  static const Color cardColor = Color(0xFF102A33);
  static const Color primaryColor = Color(0xFF41D6C3);
  static const Color secondaryTextColor = Color(0xFF8FA8AE);

  final List<String> _categories = const <String>[
    'ทั้งหมด',
    'ห้องนอน',
    'ห้องครัว',
    'ห้องนั่งเล่น',
  ];

  final List<DeviceItem> _devices = <DeviceItem>[
    DeviceItem(
      name: 'เครื่องปรับอากาศ',
      room: 'ห้องนอน',
      type: DeviceType.airConditioner,
      isOn: true,
    ),
    DeviceItem(
      name: 'เครื่องทำน้ำอุ่น',
      room: 'ห้องน้ำ',
      type: DeviceType.waterHeater,
      isOn: true,
    ),
    DeviceItem(
      name: 'ไฟห้องครัว',
      room: 'ห้องครัว',
      type: DeviceType.light,
      isOn: false,
    ),
    DeviceItem(
      name: 'ตู้เย็น',
      room: 'ห้องครัว',
      type: DeviceType.refrigerator,
      isOn: true,
    ),
    DeviceItem(
      name: 'เครื่องซักผ้า',
      room: 'ห้องซักล้าง',
      type: DeviceType.washingMachine,
      isOn: false,
    ),
    DeviceItem(
      name: 'ปลั๊กไฟห้องทำงาน',
      room: 'ห้องทำงาน',
      type: DeviceType.smartPlug,
      isOn: true,
    ),
  ];

  List<DeviceItem> get _filteredDevices {
    if (_selectedCategory == 0) {
      return _devices;
    }

    final String selectedRoom = _categories[_selectedCategory];

    return _devices
        .where((DeviceItem device) => device.room == selectedRoom)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        foregroundColor: Colors.white,
        leading: IconButton(
          onPressed: () {
            Navigator.maybePop(context);
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text(
          'อุปกรณ์ทั้งหมด',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'เพิ่มอุปกรณ์',
            onPressed: _showAddDeviceDialog,
            icon: const Icon(
              Icons.add_rounded,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildCategoryTabs(),
            const SizedBox(height: 8),
            Expanded(
              child: _filteredDevices.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        8,
                        16,
                        24,
                      ),
                      itemCount: _filteredDevices.length,
                      separatorBuilder: (_, __) {
                        return const SizedBox(height: 10);
                      },
                      itemBuilder: (
                        BuildContext context,
                        int index,
                      ) {
                        final DeviceItem device =
                            _filteredDevices[index];

                        return _buildDeviceCard(device);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 4,
        ),
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) {
          return const SizedBox(width: 8);
        },
        itemBuilder: (
          BuildContext context,
          int index,
        ) {
          final bool isSelected = _selectedCategory == index;

          return ChoiceChip(
            selected: isSelected,
            showCheckmark: false,
            label: Text(_categories[index]),
            labelStyle: TextStyle(
              color: isSelected
                  ? backgroundColor
                  : secondaryTextColor,
              fontSize: 12,
              fontWeight: isSelected
                  ? FontWeight.w700
                  : FontWeight.w500,
            ),
            selectedColor: primaryColor,
            backgroundColor: cardColor,
            side: BorderSide(
              color: isSelected
                  ? primaryColor
                  : Colors.white.withValues(alpha: 0.08),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            onSelected: (_) {
              setState(() {
                _selectedCategory = index;
              });
            },
          );
        },
      ),
    );
  }

  Widget _buildDeviceCard(DeviceItem device) {
    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          _showDeviceDetails(device);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: device.isOn
                      ? primaryColor.withValues(alpha: 0.14)
                      : Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _iconForDevice(device.type),
                  color: device.isOn
                      ? primaryColor
                      : secondaryTextColor,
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      device.isOn
                          ? '${device.room} • กำลังทำงาน'
                          : '${device.room} • ปิด',
                      style: TextStyle(
                        color: device.isOn
                            ? primaryColor
                            : secondaryTextColor,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Transform.scale(
                scale: 0.85,
                child: Switch(
                  value: device.isOn,
                  activeTrackColor: primaryColor,
                  activeThumbColor: Colors.white,
                  inactiveTrackColor:
                      const Color(0xFF33484E),
                  inactiveThumbColor:
                      const Color(0xFF9BA9AC),
                  onChanged: (bool value) {
                    setState(() {
                      device.isOn = value;
                    });

                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            value
                                ? 'เปิด ${device.name} แล้ว'
                                : 'ปิด ${device.name} แล้ว',
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.devices_other_rounded,
            color: secondaryTextColor,
            size: 48,
          ),
          SizedBox(height: 12),
          Text(
            'ไม่พบอุปกรณ์ในห้องนี้',
            style: TextStyle(
              color: secondaryTextColor,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  void _showPageNotReady(String pageName) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$pageName กำลังพัฒนา'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _showAddDeviceDialog() async {
    final TextEditingController nameController =
        TextEditingController();

    final TextEditingController roomController =
        TextEditingController();

    final bool? shouldAdd = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'เพิ่มอุปกรณ์',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'ชื่ออุปกรณ์',
                  labelStyle: TextStyle(
                    color: secondaryTextColor,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: roomController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'ชื่อห้อง',
                  labelStyle: TextStyle(
                    color: secondaryTextColor,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('ยกเลิก'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: backgroundColor,
              ),
              child: const Text('เพิ่ม'),
            ),
          ],
        );
      },
    );

    final String name = nameController.text.trim();
    final String room = roomController.text.trim();

    nameController.dispose();
    roomController.dispose();

    if (shouldAdd != true || name.isEmpty || room.isEmpty) {
      return;
    }

    setState(() {
      _devices.add(
        DeviceItem(
          name: name,
          room: room,
          type: DeviceType.smartPlug,
          isOn: false,
        ),
      );
    });
  }

  void _showDeviceDetails(DeviceItem device) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              18,
              20,
              28,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 20),
                Icon(
                  _iconForDevice(device.type),
                  color: primaryColor,
                  size: 42,
                ),
                const SizedBox(height: 12),
                Text(
                  device.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  device.room,
                  style: const TextStyle(
                    color: secondaryTextColor,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  device.isOn
                      ? 'สถานะ: กำลังทำงาน'
                      : 'สถานะ: ปิด',
                  style: TextStyle(
                    color: device.isOn
                        ? primaryColor
                        : secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _iconForDevice(DeviceType type) {
    switch (type) {
      case DeviceType.airConditioner:
        return Icons.ac_unit_rounded;
      case DeviceType.waterHeater:
        return Icons.water_drop_outlined;
      case DeviceType.light:
        return Icons.lightbulb_outline_rounded;
      case DeviceType.refrigerator:
        return Icons.kitchen_rounded;
      case DeviceType.washingMachine:
        return Icons.local_laundry_service_outlined;
      case DeviceType.smartPlug:
        return Icons.power_outlined;
    }
  }
}

enum DeviceType {
  airConditioner,
  waterHeater,
  light,
  refrigerator,
  washingMachine,
  smartPlug,
}

class DeviceItem {
  final String name;
  final String room;
  final DeviceType type;
  bool isOn;

  DeviceItem({
    required this.name,
    required this.room,
    required this.type,
    required this.isOn,
  });
}
