import 'package:flutter/material.dart';

class ElectricityReportScreen extends StatefulWidget {
  const ElectricityReportScreen({super.key});

  @override
  State<ElectricityReportScreen> createState() =>
      _ElectricityReportScreenState();
}

class _ElectricityReportScreenState extends State<ElectricityReportScreen> {
  static const Color backgroundColor = Color(0xFF071C24);
  static const Color cardColor = Color(0xFF102C36);
  static const Color primaryColor = Color(0xFF41D6C3);

  String _selectedMonth = 'กรกฎาคม 2569';

  final List<String> _months = [
    'กรกฎาคม 2569',
    'มิถุนายน 2569',
    'พฤษภาคม 2569',
    'เมษายน 2569',
  ];

  final List<_ElectricityUsageItem> _usageItems = [
    const _ElectricityUsageItem(
      name: 'เครื่องปรับอากาศ',
      icon: Icons.ac_unit_rounded,
      energy: 92.50,
      cost: 388.50,
      color: Colors.lightBlueAccent,
    ),
    const _ElectricityUsageItem(
      name: 'เครื่องทำน้ำอุ่น',
      icon: Icons.shower_rounded,
      energy: 48.20,
      cost: 202.44,
      color: Colors.orangeAccent,
    ),
    const _ElectricityUsageItem(
      name: 'ตู้เย็น',
      icon: Icons.kitchen_rounded,
      energy: 35.80,
      cost: 150.36,
      color: Colors.purpleAccent,
    ),
    const _ElectricityUsageItem(
      name: 'หลอดไฟ',
      icon: Icons.lightbulb_rounded,
      energy: 22.40,
      cost: 94.08,
      color: Colors.amber,
    ),
    const _ElectricityUsageItem(
      name: 'อุปกรณ์อื่น ๆ',
      icon: Icons.electrical_services_rounded,
      energy: 15.90,
      cost: 66.78,
      color: primaryColor,
    ),
  ];

  double get _totalEnergy {
    return _usageItems.fold(
      0,
      (sum, item) => sum + item.energy,
    );
  }

  double get _totalCost {
    return _usageItems.fold(
      0,
      (sum, item) => sum + item.cost,
    );
  }

  void _downloadReport() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ระบบดาวน์โหลดรายงาน PDF จะเพิ่มในขั้นตอนถัดไป'),
        backgroundColor: cardColor,
        behavior: SnackBarBehavior.floating,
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
          'รายงานค่าไฟ',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _downloadReport,
            tooltip: 'ดาวน์โหลดรายงาน',
            icon: const Icon(
              Icons.file_download_outlined,
              color: primaryColor,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
          children: [
            _buildMonthSelector(),
            const SizedBox(height: 18),
            _buildTotalCostCard(),
            const SizedBox(height: 18),
            _buildComparisonCard(),
            const SizedBox(height: 24),
            const Text(
              'สรุปการใช้พลังงาน',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'แยกตามประเภทอุปกรณ์',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 15),
            _buildUsageSummaryCard(),
            const SizedBox(height: 24),
            const Text(
              'รายละเอียดค่าใช้จ่าย',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            ..._usageItems.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _UsageCard(
                  item: item,
                  totalEnergy: _totalEnergy,
                ),
              ),
            ),
            const SizedBox(height: 10),
            _buildBillSummaryCard(),
            const SizedBox(height: 20),
            _buildDownloadButton(),
          ],
        ),
      ),

      // ไม่ใส่ bottomNavigationBar ในหน้านี้
    );
  }

  Widget _buildMonthSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedMonth,
          isExpanded: true,
          dropdownColor: cardColor,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: primaryColor,
          ),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          items: _months.map((month) {
            return DropdownMenuItem<String>(
              value: month,
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_month_rounded,
                    color: primaryColor,
                    size: 21,
                  ),
                  const SizedBox(width: 11),
                  Text(month),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value == null) return;

            setState(() {
              _selectedMonth = value;
            });
          },
        ),
      ),
    );
  }

  Widget _buildTotalCostCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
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
            color: primaryColor.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.receipt_long_rounded,
                color: Colors.white70,
                size: 19,
              ),
              SizedBox(width: 7),
              Text(
                'ค่าไฟประจำเดือน',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${_totalCost.toStringAsFixed(2)} บาท',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            'ใช้พลังงานทั้งหมด ${_totalEnergy.toStringAsFixed(2)} kWh',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 11,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: Colors.white70,
                  size: 17,
                ),
                SizedBox(width: 7),
                Text(
                  'คำนวณในอัตราเฉลี่ย 4.20 บาท/kWh',
                  style: TextStyle(
                    color: Colors.white70,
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

  Widget _buildComparisonCard() {
    const double previousMonthCost = 956.40;
    final double difference = previousMonthCost - _totalCost;
    final double percentage = (difference / previousMonthCost) * 100;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 51,
            height: 51,
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.trending_down_rounded,
              color: primaryColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'เทียบกับเดือนก่อน',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'ลดลง ${difference.toStringAsFixed(2)} บาท',
                  style: const TextStyle(
                    color: primaryColor,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'ประหยัดได้ ${percentage.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.eco_rounded,
            color: Colors.lightGreenAccent,
            size: 28,
          ),
        ],
      ),
    );
  }

  Widget _buildUsageSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Column(
        children: [
          ..._usageItems.map((item) {
            final double percentage = item.energy / _totalEnergy;

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(
                        item.icon,
                        color: item.color,
                        size: 20,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          item.name,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Text(
                        '${item.energy.toStringAsFixed(1)} kWh',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: percentage,
                      minHeight: 7,
                      backgroundColor: Colors.white12,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        item.color,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildBillSummaryCard() {
    const double serviceFee = 38.22;
    const double vat = 65.82;
    final double grandTotal = _totalCost + serviceFee + vat;

    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: primaryColor.withValues(alpha: 0.20),
        ),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(
                Icons.summarize_outlined,
                color: primaryColor,
              ),
              SizedBox(width: 9),
              Text(
                'สรุปค่าไฟโดยประมาณ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          _BillRow(
            title: 'ค่าพลังงานไฟฟ้า',
            value: '${_totalCost.toStringAsFixed(2)} บาท',
          ),
          const SizedBox(height: 11),
          const _BillRow(
            title: 'ค่าบริการรายเดือน',
            value: '38.22 บาท',
          ),
          const SizedBox(height: 11),
          const _BillRow(
            title: 'ภาษีมูลค่าเพิ่ม',
            value: '65.82 บาท',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 15),
            child: Divider(
              color: Colors.white12,
              height: 1,
            ),
          ),
          _BillRow(
            title: 'รวมทั้งสิ้น',
            value: '${grandTotal.toStringAsFixed(2)} บาท',
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildDownloadButton() {
    return SizedBox(
      width: double.infinity,
      height: 53,
      child: ElevatedButton.icon(
        onPressed: _downloadReport,
        icon: const Icon(Icons.picture_as_pdf_outlined),
        label: const Text(
          'ดาวน์โหลดรายงาน PDF',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          foregroundColor: backgroundColor,
          backgroundColor: primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }
}

class _UsageCard extends StatelessWidget {
  final _ElectricityUsageItem item;
  final double totalEnergy;

  const _UsageCard({
    required this.item,
    required this.totalEnergy,
  });

  @override
  Widget build(BuildContext context) {
    final double percentage = (item.energy / totalEnergy) * 100;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF102C36),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Container(
            width: 49,
            height: 49,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              item.icon,
              color: item.color,
              size: 26,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${item.energy.toStringAsFixed(2)} kWh • '
                  '${percentage.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${item.cost.toStringAsFixed(2)} บาท',
            style: const TextStyle(
              color: Color(0xFF41D6C3),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _BillRow extends StatelessWidget {
  final String title;
  final String value;
  final bool isTotal;

  const _BillRow({
    required this.title,
    required this.value,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: isTotal ? Colors.white : Colors.white60,
              fontSize: isTotal ? 16 : 13,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isTotal ? const Color(0xFF41D6C3) : Colors.white,
            fontSize: isTotal ? 18 : 13,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ElectricityUsageItem {
  final String name;
  final IconData icon;
  final double energy;
  final double cost;
  final Color color;

  const _ElectricityUsageItem({
    required this.name,
    required this.icon,
    required this.energy,
    required this.cost,
    required this.color,
  });
}
