import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:power_maji/screens/models/alert_models.dart';
import '../../theme/app_theme.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  _ScheduleScreenState createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  String _filterType = 'all';
  List<ScheduleItem> _scheduledOutages = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchSchedules();
  }

  Future<void> _fetchSchedules() async {
    try {
      final response = await Supabase.instance.client
          .from('schedules') // 👈 table name in Supabase
          .select();

      final data = response as List;
      setState(() {
        _scheduledOutages = data.map((e) => ScheduleItem.fromMap(e)).toList();
        _isLoading = false;
      });
    } catch (e) {
      print('Error fetching schedules: $e');
      setState(() => _isLoading = false);
    }
  }

  List<ScheduleItem> get _filteredOutages {
    return _scheduledOutages.where((outage) {
      if (_filterType != 'all') {
        String outageType = outage.type == AlertType.power ? 'power' : 'water';
        if (outageType != _filterType) return false;
      }
      return true;
    }).toList();
  }

  List<ScheduleItem> get _upcomingOutages {
    return _filteredOutages.where((outage) => outage.status == 'upcoming').toList();
  }

  List<ScheduleItem> get _completedOutages {
    return _filteredOutages.where((outage) => outage.status == 'completed').toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [AppTheme.primaryBlue, AppTheme.waterBlue],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Schedule',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Planned outages and maintenance',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Content
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Controls Card
                        Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Row(
                              children: [
                                // Filter Buttons
                                Flexible(
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _buildFilterChip('All', 'all'),
                                        SizedBox(width: 8),
                                        _buildFilterChip('Power', 'power', Icons.flash_on),
                                        SizedBox(width: 8),
                                        _buildFilterChip('Water', 'water', Icons.water_drop),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: 16),

                        // Upcoming Outages
                        if (_upcomingOutages.isNotEmpty) ...[
                          _buildSectionHeader('Upcoming Outages', Icons.schedule, Colors.orange),
                          SizedBox(height: 12),
                          ..._upcomingOutages.map((outage) => _buildScheduleCard(outage, true)),
                          SizedBox(height: 24),
                        ],

                        // Completed Outages
                        if (_completedOutages.isNotEmpty) ...[
                          _buildSectionHeader('Recent Completed', Icons.check_circle, Colors.green),
                          SizedBox(height: 12),
                          ..._completedOutages.map((outage) => _buildScheduleCard(outage, false)),
                        ],

                        // Empty State
                        if (_filteredOutages.isEmpty)
                          Card(
                            child: Padding(
                              padding: EdgeInsets.all(32),
                              child: Column(
                                children: [
                                  Icon(Icons.calendar_month, size: 48, color: Colors.grey[400]),
                                  SizedBox(height: 16),
                                  Text(
                                    'No scheduled outages found',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color iconColor) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 24),
        SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String value, [IconData? icon]) {
    bool isSelected = _filterType == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _filterType = value;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primaryBlue : Colors.grey[300]!,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: isSelected ? Colors.white : Colors.grey[600],
              ),
              SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[700],
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleCard(ScheduleItem outage, bool isUpcoming) {
    Color borderColor = isUpcoming ? Colors.orange : Colors.green;
    Color backgroundColor = isUpcoming ? Colors.orange[50]! : Colors.green[50]!;

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: backgroundColor,
          border: Border.all(color: borderColor.withOpacity(0.3)),
        ),
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                outage.type == AlertType.power ? Icons.flash_on : Icons.water_drop,
                color: outage.type == AlertType.power ? AppTheme.yellowAccent : AppTheme.waterBlue,
                size: 24,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          outage.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: Colors.grey[800],
                          ),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: borderColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isUpcoming ? 'Upcoming' : 'Completed',
                          style: TextStyle(
                            color: borderColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 14, color: Colors.grey[500]),
                      SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          outage.location,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Text(
                    outage.description,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        outage.provider,
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 12,
                        ),
                      ),
                      Text(' • ', style: TextStyle(color: Colors.grey[500])),
                      Text(
                        outage.date,
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 12,
                        ),
                      ),
                      Text(' • ', style: TextStyle(color: Colors.grey[500])),
                      Text(
                        outage.time,
                        style: TextStyle(
                          color: borderColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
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
    );
  }
}

class ScheduleItem {
  final String id;
  final AlertType type;
  final String title;
  final String date;
  final String time;
  final String location;
  final String provider;
  final String description;
  final String status;

  ScheduleItem({
    required this.id,
    required this.type,
    required this.title,
    required this.date,
    required this.time,
    required this.location,
    required this.provider,
    required this.description,
    required this.status,
  });

  // ✅ Convert Supabase row -> ScheduleItem
  factory ScheduleItem.fromMap(Map<String, dynamic> map) {
    return ScheduleItem(
      id: map['id'].toString(),
      type: map['type'] == 'power' ? AlertType.power : AlertType.water,
      title: map['title'] ?? '',
      date: map['date'] ?? '',
      time: map['time'] ?? '',
      location: map['location'] ?? '',
      provider: map['provider'] ?? '',
      description: map['description'] ?? '',
      status: map['status'] ?? '',
    );
  }
}
