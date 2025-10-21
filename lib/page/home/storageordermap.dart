import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:washlover_driver/page/home/storageordermap/storagefirs.dart';

// Class for individual history item data
class HistoryItem {
  final String title;
  final String tel;
  final String type;
  final String time;
  final String status;
  final DateTime date;

  HistoryItem({
    required this.title,
    required this.tel,
    required this.type,
    required this.time,
    required this.status,
    required this.date,
  });
}

// Mock history data
final List<HistoryItem> mockHistoryData = [
  HistoryItem(
    title: "#WASH987u6863372",
    tel: "098-765-4321",
    type: "Fix Yoga",
    time: "09:30 - 10:00 น.",
    date: DateTime.now(),
    status: "อยู่ในระยะเวลา",
  ),
  HistoryItem(
    title: "#WASH987u6863372",
    tel: "098-765-4321",
    type: 'Gold Boxing',
    time: "09:30 - 10:00 น.",
    date: DateTime.now(),
    status: 'เกินเวลา 2 นาที',
  ),
  HistoryItem(
    title: "#WASH987u6863372",
    tel: "098-765-4321",
    type: 'Body Fit',
    time: "09:30 - 10:00 น.",
    date: DateTime.now(),
    status: 'อยู่ในระยะเวลา',
  ),
];

class storageordermap extends StatefulWidget {
  const storageordermap({super.key});

  @override
  State<storageordermap> createState() => _storageordermapState();
}

class _storageordermapState extends State<storageordermap> {
  DateTime _selectedDate = DateTime.now();
  List<HistoryItem> _filteredHistoryData = [];

  @override
  void initState() {
    super.initState();

    _filterHistoryByDate();
  }

  void _filterHistoryByDate() {
    setState(() {
      _filteredHistoryData = mockHistoryData
          .where((item) => DateUtils.isSameDay(item.date, _selectedDate))
          .toList();
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _filterHistoryByDate();
      });
    }
  }

  Widget _buildHistoryCard(HistoryItem item) {
    Color statusColor = item.status == 'อยู่ในระยะเวลา'
        ? Colors.green
        : Colors.red;
    final formattedDate = DateFormat('dd MMM yyyy', 'en_US').format(item.date);
    // final formattedDate = DateFormat('dd MMMM yyyy', 'th_TH').format(item.date);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    item.status,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ชื่อ',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.type,
                      style: TextStyle(fontSize: 16, color: Colors.blue[800]),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'วันที่',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formattedDate,
                      style: TextStyle(fontSize: 16, color: Colors.blue[800]),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'เบอร์',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.tel,
                      style: TextStyle(fontSize: 16, color: Colors.blue[800]),
                    ),
                    Text(
                      'เวลา',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.time,
                      style: TextStyle(fontSize: 16, color: Colors.blue[800]),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formattedSelectedDate = DateFormat(
      'dd MMM yyyy',
      'en_US',
    ).format(_selectedDate);

    return Scaffold(
      body: Column(
        children: [
          GestureDetector(
            onTap: () => _selectDate(context),
            child: Container(
              margin: const EdgeInsets.all(16.0),
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              decoration: BoxDecoration(
                color: Colors.blue[100],
                borderRadius: BorderRadius.circular(16.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, color: Colors.blue),
                  const SizedBox(width: 12),
                  Text(
                    'วันที่: $formattedSelectedDate',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right, color: Colors.blue),
                ],
              ),
            ),
          ),
          Expanded(
            child: _filteredHistoryData.isEmpty
                ? const Center(child: Text('ไม่พบประวัติในวันนี้'))
                : ListView.builder(
                    itemCount: _filteredHistoryData.length,
                    itemBuilder: (context, index) {
                      final item = _filteredHistoryData[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ScheduleJamesUi(),
                            ),
                          );
                        },
                        child: _buildHistoryCard(item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// New Detail Page Widget
class HistoryDetailPage extends StatelessWidget {
  final HistoryItem item;

  const HistoryDetailPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('dd MMMM yyyy', 'en_US').format(item.date);

    return Scaffold(
      appBar: AppBar(
        title: Text(item.title),
        backgroundColor: Colors.blue[100],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min, // Make the card wrap its content
              children: [
                Text(
                  'Type: ${item.type}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                _buildDetailRow(
                  icon: Icons.calendar_today,
                  label: 'Date',
                  value: formattedDate,
                ),
                const SizedBox(height: 16),
                _buildDetailRow(
                  icon: Icons.access_time,
                  label: 'Time',
                  value: item.time,
                ),
                const SizedBox(height: 16),
                _buildDetailRow(
                  icon: Icons.info_outline,
                  label: 'Status',
                  value: item.status,
                  valueColor: item.status == 'อยู่ในระยะเวลา'
                      ? Colors.green
                      : Colors.red,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.grey[600], size: 28),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 16, color: Colors.grey[700]),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: valueColor ?? Colors.black87,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
