import 'package:flutter/material.dart';

class HomeManagementScreen extends StatefulWidget {
  const HomeManagementScreen({super.key});

  @override
  State<HomeManagementScreen> createState() => _HomeManagementScreenState();
}

class _HomeManagementScreenState extends State<HomeManagementScreen> {
  static const Color backgroundColor = Color(0xFF071C24);
  static const Color cardColor = Color(0xFF102C36);
  static const Color primaryColor = Color(0xFF41D6C3);

  String _homeName = 'บ้านของฉัน';
  String _homeType = 'บ้านเดี่ยว 2 ชั้น';
  String _address = '123 หมู่ 1 ถนนเทพกระษัตรี\nอำเภอเมือง จังหวัดภูเก็ต 83000';

  final List<_RoomItem> _rooms = [
    const _RoomItem(
      name: 'ห้องนั่งเล่น',
      icon: Icons.weekend_rounded,
    ),
    const _RoomItem(
      name: 'ห้องครัว',
      icon: Icons.kitchen_rounded,
    ),
    const _RoomItem(
      name: 'ห้องนอนใหญ่',
      icon: Icons.bed_rounded,
    ),
    const _RoomItem(
      name: 'ห้องทำงาน',
      icon: Icons.computer_rounded,
    ),
  ];

  Future<void> _editHome() async {
    final nameController = TextEditingController(text: _homeName);
    final typeController = TextEditingController(text: _homeType);
    final addressController = TextEditingController(text: _address);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: const Text(
            'แก้ไขข้อมูลบ้าน',
            style: TextStyle(color: Colors.white),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTextField(
                  controller: nameController,
                  label: 'ชื่อบ้าน',
                  icon: Icons.home_rounded,
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  controller: typeController,
                  label: 'ประเภทบ้าน',
                  icon: Icons.apartment_rounded,
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  controller: addressController,
                  label: 'ที่อยู่',
                  icon: Icons.location_on_outlined,
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'ยกเลิก',
                style: TextStyle(color: Colors.white54),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.trim().isEmpty) {
                  return;
                }

                setState(() {
                  _homeName = nameController.text.trim();
                  _homeType = typeController.text.trim();
                  _address = addressController.text.trim();
                });

                Navigator.pop(dialogContext);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: backgroundColor,
              ),
              child: const Text(
                'บันทึก',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );

    nameController.dispose();
    typeController.dispose();
    addressController.dispose();
  }

  Future<void> _addRoom() async {
    final controller = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: const Text(
            'เพิ่มห้อง',
            style: TextStyle(color: Colors.white),
          ),
          content: _buildTextField(
            controller: controller,
            label: 'ชื่อห้อง',
            icon: Icons.meeting_room_outlined,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'ยกเลิก',
                style: TextStyle(color: Colors.white54),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final roomName = controller.text.trim();

                if (roomName.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('กรุณากรอกชื่อห้อง'),
                    ),
                  );
                  return;
                }

                setState(() {
                  _rooms.add(
                    _RoomItem(
                      name: roomName,
                      icon: Icons.meeting_room_rounded,
                    ),
                  );
                });

                Navigator.pop(dialogContext);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: backgroundColor,
              ),
              child: const Text(
                'เพิ่ม',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );

    controller.dispose();
  }

  Future<void> _editRoom(int index) async {
    final controller = TextEditingController(
      text: _rooms[index].name,
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: const Text(
            'แก้ไขห้อง',
            style: TextStyle(color: Colors.white),
          ),
          content: _buildTextField(
            controller: controller,
            label: 'ชื่อห้อง',
            icon: Icons.meeting_room_outlined,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'ยกเลิก',
                style: TextStyle(color: Colors.white54),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _confirmDeleteRoom(index);
              },
              child: const Text(
                'ลบห้อง',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final roomName = controller.text.trim();

                if (roomName.isEmpty) return;

                setState(() {
                  _rooms[index] = _RoomItem(
                    name: roomName,
                    icon: _rooms[index].icon,
                  );
                });

                Navigator.pop(dialogContext);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: backgroundColor,
              ),
              child: const Text(
                'บันทึก',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );

    controller.dispose();
  }

  Future<void> _confirmDeleteRoom(int index) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: const Text(
            'ลบห้อง',
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            'ต้องการลบ “${_rooms[index].name}” หรือไม่?',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'ยกเลิก',
                style: TextStyle(color: Colors.white54),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              child: const Text('ลบ'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      setState(() {
        _rooms.removeAt(index);
      });
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: primaryColor),
        filled: true,
        fillColor: backgroundColor,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: primaryColor),
        ),
      ),
    );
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
          'จัดการบ้าน',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
          children: [
            _buildHomeInformationCard(),
            const SizedBox(height: 22),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'ห้อง',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${_rooms.length} ห้อง',
                  style: const TextStyle(
                    color: Colors.white38,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildRoomList(),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 51,
              child: ElevatedButton.icon(
                onPressed: _addRoom,
                icon: const Icon(Icons.add_rounded),
                label: const Text(
                  'เพิ่มห้อง',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: cardColor,
                  foregroundColor: primaryColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeInformationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.04),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  _homeName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: _editHome,
                tooltip: 'แก้ไขข้อมูลบ้าน',
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.edit_outlined,
                  color: Colors.white70,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _homeType,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            _address,
            style: const TextStyle(
              color: Colors.white38,
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomList() {
    if (_rooms.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.meeting_room_outlined,
              color: Colors.white24,
              size: 42,
            ),
            SizedBox(height: 10),
            Text(
              'ยังไม่มีห้อง',
              style: TextStyle(color: Colors.white54),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: List.generate(_rooms.length, (index) {
          final room = _rooms[index];

          return Column(
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _editRoom(index),
                  borderRadius: BorderRadius.vertical(
                    top: index == 0 ? const Radius.circular(15) : Radius.zero,
                    bottom: index == _rooms.length - 1
                        ? const Radius.circular(15)
                        : Radius.zero,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 17,
                      vertical: 16,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          room.icon,
                          color: Colors.white54,
                          size: 20,
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Text(
                            room.name,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: Colors.white38,
                          size: 21,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (index != _rooms.length - 1)
                const Divider(
                  height: 1,
                  indent: 17,
                  endIndent: 17,
                  color: Colors.white10,
                ),
            ],
          );
        }),
      ),
    );
  }
}

class _RoomItem {
  final String name;
  final IconData icon;

  const _RoomItem({
    required this.name,
    required this.icon,
  });
}
