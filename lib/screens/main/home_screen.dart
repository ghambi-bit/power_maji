import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; 
import 'package:power_maji/screens/models/alert_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../theme/app_theme.dart';
import '../../widgets/alert_card.dart';
import '../../widgets/stat_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Alert> _activeAlerts = [];
  List<ScheduleItem> _upcomingSchedule = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final client = Supabase.instance.client;

    try {
      // Fetch alerts
      final alertsResponse = await client.from('alerts').select();
      final schedulesResponse = await client.from('schedules').select();

      setState(() {
        _activeAlerts = (alertsResponse as List).map((data) {
          // Safely parse and format the time
          String formattedTime = '';
          if (data['time'] != null && data['time'].toString().isNotEmpty) {
            try {
              final parsedTime = DateTime.parse(data['time']);
              formattedTime =
                  DateFormat('MMM d, yyyy – HH:mm').format(parsedTime.toLocal());
            } catch (e) {
              formattedTime = data['time'].toString(); // fallback
            }
          }

          return Alert(
            id: data['id'].toString(),
            type: data['type'] == 'power' ? AlertType.power : AlertType.water,
            title: data['title'] ?? '',
            time: formattedTime,
            provider: data['provider'] ?? '',
            status: data['status'] == 'ongoing'
                ? AlertStatus.ongoing
                : AlertStatus.resolved,
            location: data['location'] ?? '',
            description: data['description'] ?? '',
          );
        }).toList();

        _upcomingSchedule = (schedulesResponse as List).map((data) {
          return ScheduleItem(
            id: data['id'].toString(),
            type: data['type'] == 'power' ? AlertType.power : AlertType.water,
            title: data['title'],
            date: data['date'],
            time: data['time'],
            location: data['location'],
          );
        }).toList();

        _loading = false;
      });
    } catch (e) {
      print('Error fetching data: $e');
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Header
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [AppTheme.primaryBlue, AppTheme.waterBlue],
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.flash_on,
                                  color: Colors.white, size: 32),
                              const SizedBox(width: 8),
                              Icon(Icons.water_drop,
                                  color: Colors.white, size: 24),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'PowerMaji',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Stay Alert. Stay Connected.',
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
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Quick Stats
                        Row(
                          children: [
                            Expanded(
                              child: StatCard(
                                icon: Icons.flash_on,
                                iconColor: AppTheme.yellowAccent,
                                count: _activeAlerts
                                    .where((a) => a.type == AlertType.power)
                                    .length
                                    .toString(),
                                label: 'Power Alerts',
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: StatCard(
                                icon: Icons.water_drop,
                                iconColor: AppTheme.waterBlue,
                                count: _activeAlerts
                                    .where((a) => a.type == AlertType.water)
                                    .length
                                    .toString(),
                                label: 'Water Alerts',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Active Alerts Section
                        _buildSectionHeader(
                          'Active Alerts',
                          Icons.warning,
                          Colors.red[500]!,
                          'Current outages in your area',
                        ),
                        const SizedBox(height: 16),
                        if (_activeAlerts.isEmpty)
                          const Text('No active alerts found')
                        else
                          ..._activeAlerts
                              .map((alert) => AlertCard(alert: alert)),
                        const SizedBox(height: 24),

                        // Upcoming Schedule Section
                        _buildSectionHeader(
                          'Upcoming Schedule',
                          Icons.schedule,
                          AppTheme.primaryBlue,
                          'Planned maintenance and outages',
                        ),
                        const SizedBox(height: 16),
                        if (_upcomingSchedule.isEmpty)
                          const Text('No upcoming schedules')
                        else
                          ..._upcomingSchedule
                              .map((item) => _buildScheduleCard(item)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSectionHeader(
      String title, IconData icon, Color iconColor, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
      ],
    );
  }

 Widget _buildScheduleCard(ScheduleItem item) {
  // ✅ Format date & time as "Oct 8, 2025 – 21:02"
  String formattedDateTime = '';
  try {
    final parsedDate = DateTime.parse(item.time);
    formattedDateTime =
        DateFormat('MMM d, yyyy – HH:mm').format(parsedDate.toLocal());
  } catch (e) {
    formattedDateTime = '${item.date} • ${item.time}';
  }

  // ✅ Choose icon and color based on alert type
  IconData iconData;
  Color iconColor;

  switch (item.type) {
    case AlertType.power:
      iconData = Icons.flash_on;
      iconColor = AppTheme.yellowAccent;
      break;
    case AlertType.water:
      iconData = Icons.water_drop;
      iconColor = AppTheme.primaryBlue;
      break;
    default:
      iconData = Icons.notifications;
      iconColor = Colors.grey;
  }

  return Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.blue[50],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(
            iconData,
            color: iconColor,
            size: 28,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Colors.grey[800],
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 4),
                Text(
                  item.location,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 4),
                Text(
                  formattedDateTime,
                  style: TextStyle(
                    color: AppTheme.primaryBlue,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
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

  ScheduleItem({
    required this.id,
    required this.type,
    required this.title,
    required this.date,
    required this.time,
    required this.location,
  });
}
