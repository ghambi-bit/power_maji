import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:power_maji/screens/models/alert_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/alert_card.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  _AlertsScreenState createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  String _selectedRegion = 'all';
  String _selectedType = 'all';
  bool _pushNotifications = true;

  final List<String> _regions = ['all', 'blantyre', 'lilongwe', 'mzuzu', 'zomba'];
  final List<String> _types = ['all', 'power', 'water'];

  List<Alert> _alerts = [];
  bool _isLoading = true;

  final supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _fetchAlerts();
  }

  Future<void> _fetchAlerts() async {
    final response = await supabase.from('alerts').select();

    setState(() {
      _alerts = (response as List).map((data) {
        // Safely parse and format the time
        String formattedTime = '';
        if (data['time'] != null && data['time'].toString().isNotEmpty) {
          try {
            final parsedTime = DateTime.parse(data['time']);
            formattedTime = DateFormat('MMM d, yyyy – HH:mm').format(parsedTime);
          } catch (e) {
            formattedTime = data['time'].toString(); // fallback if parsing fails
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
      _isLoading = false;
    });
  }

  List<Alert> get _filteredAlerts {
    return _alerts.where((alert) {
      if (_selectedRegion != 'all') {
        String alertRegion =
            alert.location.toLowerCase().contains('lilongwe')
                ? 'lilongwe'
                : alert.location.toLowerCase().contains('blantyre')
                    ? 'blantyre'
                    : alert.location.toLowerCase().contains('mzuzu')
                        ? 'mzuzu'
                        : alert.location.toLowerCase().contains('zomba')
                            ? 'zomba'
                            : 'other';
        if (alertRegion != _selectedRegion) return false;
      }
      if (_selectedType != 'all') {
        String alertType =
            alert.type == AlertType.power ? 'power' : 'water';
        if (alertType != _selectedType) return false;
      }
      return true;
    }).toList();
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
                    Text('Alerts',
                        style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                    Text('Stay updated on outages',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 16,
                        )),
                  ],
                ),
              ),
            ),
          ),

          // Content
          Expanded(
            child: Column(
              children: [
                // Filters Card (always visible)
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.filter_list,
                                  size: 20, color: AppTheme.primaryBlue),
                              SizedBox(width: 8),
                              Text(
                                'Filters',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Region',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w500)),
                                    SizedBox(height: 8),
                                    DropdownButtonFormField<String>(
                                      value: _selectedRegion,
                                      decoration: InputDecoration(
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        contentPadding: EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 8),
                                      ),
                                      items: _regions.map((String region) {
                                        return DropdownMenuItem<String>(
                                          value: region,
                                          child: Text(region == 'all'
                                              ? 'All Regions'
                                              : region.toUpperCase()),
                                        );
                                      }).toList(),
                                      onChanged: (String? newValue) {
                                        setState(() {
                                          _selectedRegion = newValue!;
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Alert Type',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w500)),
                                    SizedBox(height: 8),
                                    DropdownButtonFormField<String>(
                                      value: _selectedType,
                                      decoration: InputDecoration(
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        contentPadding: EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 8),
                                      ),
                                      items: _types.map((String type) {
                                        return DropdownMenuItem<String>(
                                          value: type,
                                          child: Text(type == 'all'
                                              ? 'All Types'
                                              : type.toUpperCase()),
                                        );
                                      }).toList(),
                                      onChanged: (String? newValue) {
                                        setState(() {
                                          _selectedType = newValue!;
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                          Row(
                            children: [
                              Icon(Icons.notifications,
                                  size: 16, color: AppTheme.primaryBlue),
                              SizedBox(width: 8),
                              Text('Push Notifications'),
                              Spacer(),
                              Switch(
                                value: _pushNotifications,
                                onChanged: (bool value) {
                                  setState(() {
                                    _pushNotifications = value;
                                  });
                                },
                                activeThumbColor: AppTheme.primaryBlue,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Alerts List (below filters)
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _filteredAlerts.isNotEmpty
                          ? ListView.builder(
                              padding: EdgeInsets.all(16),
                              itemCount: _filteredAlerts.length,
                              itemBuilder: (context, index) {
                                return AlertCard(
                                    alert: _filteredAlerts[index]);
                              },
                            )
                          : Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.search_off,
                                      size: 48, color: Colors.grey[400]),
                                  SizedBox(height: 16),
                                  Text(
                                    'No alerts match your current filters',
                                    style: TextStyle(color: Colors.grey[600]),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: 16),
                                  ElevatedButton(
                                    onPressed: () {
                                      setState(() {
                                        _selectedRegion = 'all';
                                        _selectedType = 'all';
                                      });
                                    },
                                    child: Text('Clear Filters'),
                                  ),
                                ],
                              ),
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
