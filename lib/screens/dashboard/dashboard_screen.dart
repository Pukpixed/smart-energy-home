import 'package:flutter/material.dart';

import '../automation/automation_screen.dart';
import '../device/device_screen.dart';
import '../device/add_device_screen.dart';
import '../energy/energy_statistics_screen.dart';
import '../home/home_management_screen.dart';
import '../notification/notification_screen.dart';
import '../report/electricity_report_screen.dart';
import '../settings/settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  void _openPage(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  void _changePage(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _DashboardHomePage(
        onViewAllDevices: () => _changePage(1),
        onOpenAutomation: () =>
            _openPage(const AutomationScreen()),
        onOpenReport: () =>
            _openPage(const ElectricityReportScreen()),
        onAddDevice: () =>
            _openPage(const AddDeviceScreen()),
        onManageHome: () =>
            _openPage(const HomeManagementScreen()),
      ),
      const DeviceScreen(),
      const EnergyStatisticsScreen(),
      const NotificationScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF071C24),

      // เก็บสถานะของแต่ละหน้าไว้
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),

      // เมนูด้านล่างหลักเพียงแถบเดียว
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _changePage,
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF0B2731),
        selectedItemColor: const Color(0xFF41D6C3),
        unselectedItemColor: Colors.white54,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        elevation: 10,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'หน้าหลัก',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.devices_outlined),
            activeIcon: Icon(Icons.devices),
            label: 'อุปกรณ์',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            activeIcon: Icon(Icons.bar_chart_rounded),
            label: 'สถิติ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_outlined),
            activeIcon: Icon(Icons.notifications),
            label: 'แจ้งเตือน',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'ตั้งค่า',
          ),
        ],
      ),
    );
  }
}

// ============================================================
// หน้าหลัก
// ============================================================

class _DashboardHomePage extends StatefulWidget {
  final VoidCallback onViewAllDevices;
  final VoidCallback onOpenAutomation;
  final VoidCallback onOpenReport;
  final VoidCallback onAddDevice;
  final VoidCallback onManageHome;

  const _DashboardHomePage({
    required this.onViewAllDevices,
    required this.onOpenAutomation,
    required this.onOpenReport,
    required this.onAddDevice,
    required this.onManageHome,
  });

  @override
  State<_DashboardHomePage> createState() => _DashboardHomePageState();
}

class _DashboardHomePageState extends State<_DashboardHomePage> {
  bool _airConditionerOn = true;
  bool _livingRoomLightOn = true;
  bool _fanOn = false;

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF071C24);
    const primaryColor = Color(0xFF41D6C3);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: primaryColor,
          backgroundColor: const Color(0xFF102C36),
          onRefresh: () async {
            await Future<void>.delayed(
              const Duration(milliseconds: 700),
            );
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _DashboardHeader(),
                const SizedBox(height: 26),

                const Text(
                  'ภาพรวมการใช้พลังงาน',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                // การ์ดพลังงานวันนี้
                Container(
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
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 14,
                        offset: const Offset(0, 7),
                      ),
                    ],
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.bolt_rounded,
                            color: Colors.amber,
                            size: 30,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'พลังงานวันนี้',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 14),
                      Text(
                        '12.45 kWh',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 35,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 9),
                      Row(
                        children: [
                          Icon(
                            Icons.arrow_downward_rounded,
                            color: Color(0xFF79E8C7),
                            size: 18,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'ลดลง 8.2% จากเมื่อวาน',
                            style: TextStyle(
                              color: Color(0xFFB7F5E4),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // การ์ดสรุป 3 รายการ
                const Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        icon: Icons.electrical_services_rounded,
                        iconColor: primaryColor,
                        title: 'กำลังไฟ',
                        value: '1,250 W',
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: _SummaryCard(
                        icon: Icons.payments_outlined,
                        iconColor: Colors.amber,
                        title: 'ค่าไฟวันนี้',
                        value: '52.29 ฿',
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: _SummaryCard(
                        icon: Icons.wifi_rounded,
                        iconColor: Colors.lightGreenAccent,
                        title: 'ออนไลน์',
                        value: '3 เครื่อง',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                const Text(
                  'เมนูเพิ่มเติม',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 14),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.65,
                  children: [
                    _ExtraMenuCard(
                      icon: Icons.auto_awesome_motion_rounded,
                      title: 'ระบบอัตโนมัติ',
                      subtitle: 'ตั้งเวลาและสถานการณ์',
                      iconColor: primaryColor,
                      onTap: widget.onOpenAutomation,
                    ),
                    _ExtraMenuCard(
                      icon: Icons.receipt_long_rounded,
                      title: 'รายงานค่าไฟ',
                      subtitle: 'สรุปค่าใช้จ่ายรายเดือน',
                      iconColor: Colors.amber,
                      onTap: widget.onOpenReport,
                    ),
                    _ExtraMenuCard(
                      icon: Icons.add_circle_outline_rounded,
                      title: 'เพิ่มอุปกรณ์',
                      subtitle: 'ค้นหาและเชื่อมต่อ',
                      iconColor: Colors.lightBlueAccent,
                      onTap: widget.onAddDevice,
                    ),
                    _ExtraMenuCard(
                      icon: Icons.home_work_outlined,
                      title: 'จัดการบ้าน/ห้อง',
                      subtitle: 'เพิ่มและแก้ไขห้อง',
                      iconColor: Colors.purpleAccent,
                      onTap: widget.onManageHome,
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'อุปกรณ์ที่ใช้งาน',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onViewAllDevices,
                      child: const Text(
                        'ดูทั้งหมด',
                        style: TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                _DeviceCard(
                  icon: Icons.ac_unit_rounded,
                  name: 'เครื่องปรับอากาศ',
                  room: 'ห้องนอน',
                  power: '850 W',
                  isOn: _airConditionerOn,
                  onChanged: (value) {
                    setState(() {
                      _airConditionerOn = value;
                    });
                  },
                ),

                const SizedBox(height: 12),

                _DeviceCard(
                  icon: Icons.lightbulb_rounded,
                  name: 'ไฟห้องนั่งเล่น',
                  room: 'ห้องนั่งเล่น',
                  power: '60 W',
                  isOn: _livingRoomLightOn,
                  onChanged: (value) {
                    setState(() {
                      _livingRoomLightOn = value;
                    });
                  },
                ),

                const SizedBox(height: 12),

                _DeviceCard(
                  icon: Icons.air_rounded,
                  name: 'พัดลม',
                  room: 'ห้องนอน',
                  power: '45 W',
                  isOn: _fanOn,
                  onChanged: (value) {
                    setState(() {
                      _fanOn = value;
                    });
                  },
                ),

                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: widget.onViewAllDevices,
                    icon: const Icon(Icons.devices_outlined),
                    label: const Text(
                      'ดูอุปกรณ์ทั้งหมด',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryColor,
                      side: const BorderSide(
                        color: primaryColor,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// การ์ดเมนูเพิ่มเติม
// ============================================================

class _ExtraMenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;
  final VoidCallback onTap;

  const _ExtraMenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF102C36),
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 10,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// ส่วนหัว
// ============================================================

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: Color(0xFF102C36),
          child: Icon(
            Icons.person_rounded,
            color: Color(0xFF41D6C3),
            size: 29,
          ),
        ),
        SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'สวัสดี',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Smart Energy Home',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Icon(
          Icons.wifi_rounded,
          color: Color(0xFF41D6C3),
          size: 25,
        ),
      ],
    );
  }
}

// ============================================================
// การ์ดข้อมูลสรุป
// ============================================================

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;

  const _SummaryCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 125,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFF102C36),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: iconColor,
            size: 26,
          ),
          const Spacer(),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// การ์ดอุปกรณ์
// ============================================================

class _DeviceCard extends StatelessWidget {
  final IconData icon;
  final String name;
  final String room;
  final String power;
  final bool isOn;
  final ValueChanged<bool> onChanged;

  const _DeviceCard({
    required this.icon,
    required this.name,
    required this.room,
    required this.power,
    required this.isOn,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = isOn ? const Color(0xFF41D6C3) : Colors.white38;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF102C36),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Container(
            width: 51,
            height: 51,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: statusColor,
              size: 27,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '$room • $power',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: isOn,
            onChanged: onChanged,
            activeThumbColor: const Color(0xFF41D6C3),
            activeTrackColor: const Color(0xFF41D6C3).withValues(alpha: 0.35),
            inactiveThumbColor: Colors.white54,
            inactiveTrackColor: Colors.white12,
          ),
        ],
      ),
    );
  }
}
