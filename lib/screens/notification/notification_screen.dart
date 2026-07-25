import 'package:flutter/material.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF071C24),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF071C24),
        elevation: 0,
        title: const Text(
          'การแจ้งเตือน',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _NotificationCard(
            icon: Icons.warning_amber_rounded,
            iconColor: Colors.orange,
            title: 'ใช้พลังงานสูง',
            message: 'ตรวจพบการใช้พลังงานสูงกว่าปกติ',
            time: '5 นาทีที่แล้ว',
          ),
          SizedBox(height: 12),
          _NotificationCard(
            icon: Icons.devices,
            iconColor: Color(0xFF41D6C3),
            title: 'อุปกรณ์เปิดอยู่',
            message: 'เครื่องปรับอากาศยังเปิดทำงานอยู่',
            time: '20 นาทีที่แล้ว',
          ),
          SizedBox(height: 12),
          _NotificationCard(
            icon: Icons.bolt,
            iconColor: Colors.amber,
            title: 'สรุปพลังงาน',
            message: 'วันนี้ใช้พลังงานทั้งหมด 8.5 kWh',
            time: '1 ชั่วโมงที่แล้ว',
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final String time;

  const _NotificationCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF102C36),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  time,
                  style: const TextStyle(
                    color: Colors.white38,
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
