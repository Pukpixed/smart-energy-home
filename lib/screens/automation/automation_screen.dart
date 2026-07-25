import 'package:flutter/material.dart';

class AutomationScreen extends StatefulWidget {
  const AutomationScreen({super.key});

  @override
  State<AutomationScreen> createState() => _AutomationScreenState();
}

class _AutomationScreenState extends State<AutomationScreen> {
  static const Color backgroundColor = Color(0xFF071C24);
  static const Color cardColor = Color(0xFF102C36);
  static const Color primaryColor = Color(0xFF41D6C3);

  final List<AutomationItem> _automations = [
    AutomationItem(
      title: 'ออกจากบ้าน',
      description: 'ปิดไฟ เครื่องปรับอากาศ และอุปกรณ์ทั้งหมด',
      icon: Icons.directions_walk_rounded,
      iconColor: Colors.orange,
      isEnabled: true,
      schedule: 'เมื่อไม่มีคนอยู่ในบ้าน',
    ),
    AutomationItem(
      title: 'กลับบ้าน',
      description: 'เปิดไฟห้องนั่งเล่นและเครื่องปรับอากาศ',
      icon: Icons.home_rounded,
      iconColor: primaryColor,
      isEnabled: true,
      schedule: 'ทุกวัน เวลา 18:00 น.',
    ),
    AutomationItem(
      title: 'ก่อนนอน',
      description: 'ปิดไฟชั้นล่างและปรับแอร์เป็น 25°C',
      icon: Icons.bedtime_rounded,
      iconColor: Colors.indigoAccent,
      isEnabled: false,
      schedule: 'ทุกวัน เวลา 22:30 น.',
    ),
    AutomationItem(
      title: 'ประหยัดพลังงาน',
      description: 'ปิดอุปกรณ์ที่ไม่ได้ใช้งานเมื่อใช้ไฟสูง',
      icon: Icons.eco_rounded,
      iconColor: Colors.lightGreenAccent,
      isEnabled: true,
      schedule: 'เมื่อกำลังไฟเกิน 2,500 W',
    ),
  ];

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: cardColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _runAutomation(AutomationItem item) {
    if (!item.isEnabled) {
      _showMessage('กรุณาเปิดใช้งานสถานการณ์ก่อน');
      return;
    }

    _showMessage('เริ่มใช้งานสถานการณ์ “${item.title}” แล้ว');
  }

  void _addAutomation() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: cardColor,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              5,
              20,
              20 + MediaQuery.of(bottomSheetContext).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.add_task_rounded,
                  color: primaryColor,
                  size: 48,
                ),
                const SizedBox(height: 12),
                const Text(
                  'เพิ่มสถานการณ์ใหม่',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'ระบบเพิ่มและบันทึกสถานการณ์ลงฐานข้อมูล\nจะพัฒนาในขั้นตอนเชื่อมต่อ Firestore',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(bottomSheetContext);
                    },
                    style: ElevatedButton.styleFrom(
                      foregroundColor: backgroundColor,
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'ตกลง',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAutomationDetails(AutomationItem item) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: cardColor,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 5, 22, 25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: item.iconColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    item.icon,
                    color: item.iconColor,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  item.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      color: Colors.white38,
                      size: 17,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        item.schedule,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: item.isEnabled
                        ? () {
                            Navigator.pop(bottomSheetContext);
                            _runAutomation(item);
                          }
                        : null,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      item.isEnabled
                          ? 'เริ่มใช้งานตอนนี้'
                          : 'สถานการณ์ถูกปิดอยู่',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: backgroundColor,
                      backgroundColor: primaryColor,
                      disabledForegroundColor: Colors.white38,
                      disabledBackgroundColor: Colors.white12,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final int enabledCount =
        _automations.where((item) => item.isEnabled).length;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'อัตโนมัติ',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _addAutomation,
            tooltip: 'เพิ่มสถานการณ์',
            icon: const Icon(
              Icons.add_circle_outline_rounded,
              color: primaryColor,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
          children: [
            _buildSummaryCard(enabledCount),
            const SizedBox(height: 25),
            const Text(
              'สถานการณ์ของฉัน',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'ควบคุมอุปกรณ์หลายเครื่องพร้อมกัน',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 16),
            ...List.generate(_automations.length, (index) {
              final AutomationItem item = _automations[index];

              return Padding(
                padding: const EdgeInsets.only(bottom: 13),
                child: AutomationCard(
                  item: item,
                  onChanged: (value) {
                    setState(() {
                      item.isEnabled = value;
                    });
                  },
                  onRun: () => _runAutomation(item),
                  onTap: () => _showAutomationDetails(item),
                ),
              );
            }),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 53,
              child: OutlinedButton.icon(
                onPressed: _addAutomation,
                icon: const Icon(Icons.add_rounded),
                label: const Text(
                  'เพิ่มสถานการณ์ใหม่',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryColor,
                  side: const BorderSide(color: primaryColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      // ไม่ใส่ bottomNavigationBar ในหน้านี้
      // เพราะ DashboardScreen เป็นผู้ควบคุมเมนูด้านล่าง
    );
  }

  Widget _buildSummaryCard(int enabledCount) {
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
      child: Row(
        children: [
          Container(
            width: 59,
            height: 59,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white,
              size: 31,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ระบบอัตโนมัติ',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'เปิดใช้งาน $enabledCount สถานการณ์',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'ช่วยควบคุมบ้านและลดการใช้พลังงาน',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AutomationCard extends StatelessWidget {
  final AutomationItem item;
  final ValueChanged<bool> onChanged;
  final VoidCallback onRun;
  final VoidCallback onTap;

  const AutomationCard({
    super.key,
    required this.item,
    required this.onChanged,
    required this.onRun,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF41D6C3);

    return Material(
      color: const Color(0xFF102C36),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 53,
                height: 53,
                decoration: BoxDecoration(
                  color: item.iconColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  item.icon,
                  color: item.iconColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Switch(
                          value: item.isEnabled,
                          onChanged: onChanged,
                          activeThumbColor: primaryColor,
                          activeTrackColor:
                              primaryColor.withValues(alpha: 0.35),
                          inactiveThumbColor: Colors.white54,
                          inactiveTrackColor: Colors.white12,
                        ),
                      ],
                    ),
                    Text(
                      item.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          color: Colors.white38,
                          size: 16,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            item.schedule,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white38,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: item.isEnabled ? onRun : null,
                          tooltip: 'เริ่มใช้งาน',
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.play_circle_outline_rounded,
                            color:
                                item.isEnabled ? primaryColor : Colors.white24,
                          ),
                        ),
                      ],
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

class AutomationItem {
  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;
  final String schedule;
  bool isEnabled;

  AutomationItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.schedule,
    required this.isEnabled,
  });
}
