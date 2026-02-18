import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  String _selectedLocation = 'lilongwe';
  String _selectedLanguage = 'english';

  bool _pushNotifications = true;
  bool _emailNotifications = false;
  bool _smsNotifications = true;

  final List<String> _locations = [
    'blantyre',
    'lilongwe',
    'mzuzu',
    'zomba',
    'kasungu',
  ];

  final List<String> _languages = ['english'];

  final SupabaseClient _supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadNotificationSettings();
    _loadLanguageSettings();
    
  }

  String? get _currentUserId {
    return _supabase.auth.currentUser?.id;
  }

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    if (_currentUserId == null) {
      _loadFromSharedPreferences(prefs);
      return;
    }

    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', _currentUserId as Object)
          .single();

      String normalizedLocation =
          (response['location'] as String?)?.toLowerCase() ?? 'lilongwe';
      
      // Cache data locally
      await prefs.setString('userName', response['full_name'] ?? '');
      await prefs.setString('userEmail', response['email'] ?? '');
      await prefs.setString('userLocation', normalizedLocation);
      await prefs.setString(
          'userPhone', response['phone'] ?? '+265 991 234 567');

      setState(() {
        _nameController.text = response['full_name'] ?? 'John Doe';
        _emailController.text = response['email'] ?? 'john.doe@example.com';
        _phoneController.text = response['phone'] ?? '+265 991 234 567';
        _selectedLocation = normalizedLocation;
      });
    } catch (e) {
      print('Error fetching user data: $e');
      _loadFromSharedPreferences(prefs);
    }
  }

  void _loadFromSharedPreferences(SharedPreferences prefs) {
    setState(() {
      _nameController.text = prefs.getString('userName') ?? 'John Doe';
      _emailController.text =
          prefs.getString('userEmail') ?? 'john.doe@example.com';
      _phoneController.text =
          prefs.getString('userPhone') ?? '+265 991 234 567';
      _selectedLocation = prefs.getString('userLocation')?.toLowerCase() ?? 'lilongwe';
    });
  }

  Future<void> _loadNotificationSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _pushNotifications = prefs.getBool('pushNotifications') ?? true;
      _emailNotifications = prefs.getBool('emailNotifications') ?? false;
      _smsNotifications = prefs.getBool('smsNotifications') ?? true;
    });
  }

  Future<void> _loadLanguageSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectedLanguage = prefs.getString('selectedLanguage') ?? 'english';
    });
  }

  Future<void> _saveNotifications(bool value, String key) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
    setState(() {
      if (key == 'pushNotifications') _pushNotifications = value;
      if (key == 'emailNotifications') _emailNotifications = value;
      if (key == 'smsNotifications') _smsNotifications = value;
    });
  }

  Future<void> _saveLanguage(String value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedLanguage', value);
    setState(() {
      _selectedLanguage = value;
    });
  }

  Future<void> _saveProfile() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      
      // Save data locally
      await prefs.setString('userName', _nameController.text);
      await prefs.setString('userEmail', _emailController.text);
      await prefs.setString('userLocation', _selectedLocation);
      await prefs.setString('userPhone', _phoneController.text);

      // Save to Supabase if user is logged in
      if (_currentUserId != null) {
        await _supabase.from('users').upsert({
          'id': _currentUserId,
          'full_name': _nameController.text,
          'email': _emailController.text,
          'location': _selectedLocation,
          'phone': _phoneController.text,
          'updated_at': DateTime.now().toIso8601String(),
        });
      }

      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('Error updating profile: $e');
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update profile. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _logout() async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                // ignore: use_build_context_synchronously
                Navigator.of(context).pop();
                // ignore: use_build_context_synchronously
                Navigator.pushReplacementNamed(context, '/login');
              },
              child: const Text('Logout', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildProfileCard(),
                  const SizedBox(height: 16),
                  _buildNotificationsCard(),
                  const SizedBox(height: 16),
                  _buildLanguageCard(),
                  const SizedBox(height: 16),
                  _buildSecurityCard(),
                  const SizedBox(height: 16),
                  _buildLogoutCard(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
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
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Settings',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'Manage your account and preferences',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    return _buildSettingsCard(
      'Profile Information',
      Icons.person,
      [
        CustomTextField(
          controller: _nameController,
          label: 'Full Name',
          prefixIcon: Icons.person_outline,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          controller: _emailController,
          label: 'Email',
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          controller: _phoneController,
          label: 'Phone Number',
          prefixIcon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _selectedLocation,
          decoration: InputDecoration(
            labelText: 'Location',
            prefixIcon: const Icon(Icons.location_on_outlined),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          items: _locations.map((String location) {
            return DropdownMenuItem<String>(
              value: location,
              child: Text(location.toUpperCase()),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              setState(() {
                _selectedLocation = newValue;
              });
            }
          },
        ),
        const SizedBox(height: 20),
        CustomButton(
          text: 'Update Profile',
          onPressed: _saveProfile,
        ),
      ],
    );
  }

  Widget _buildNotificationsCard() {
    return _buildSettingsCard(
      'Notifications',
      Icons.notifications,
      [
        _buildSwitchTile(
          'Push Notifications',
          'Receive alerts on your device',
          _pushNotifications,
          (value) => _saveNotifications(value, 'pushNotifications'),
        ),
        const Divider(),
        _buildSwitchTile(
          'Email Notifications',
          'Receive alerts via email',
          _emailNotifications,
          (value) => _saveNotifications(value, 'emailNotifications'),
        ),
        const Divider(),
        _buildSwitchTile(
          'SMS Notifications',
          'Receive alerts via SMS',
          _smsNotifications,
          (value) => _saveNotifications(value, 'smsNotifications'),
        ),
      ],
    );
  }

  Widget _buildLanguageCard() {
    return _buildSettingsCard(
      'Language',
      Icons.language,
      [
        DropdownButtonFormField<String>(
          initialValue: _selectedLanguage,
          decoration: InputDecoration(
            labelText: 'App Language',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          items: _languages.map((String language) {
            return DropdownMenuItem<String>(
              value: language,
              child: Text(language.toUpperCase()),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              _saveLanguage(newValue);
            }
          },
        ),
      ],
    );
  }

  Widget _buildSecurityCard() {
    return _buildSettingsCard(
      'Security',
      Icons.security,
      [
        ElevatedButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Change password feature coming soon!')),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[100],
            foregroundColor: Colors.grey[700],
            elevation: 0,
          ),
          child: const Text('Change Password'),
        ),
      ],
    );
  }

  Widget _buildLogoutCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            label: const Text('Log Out'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsCard(String title, IconData icon, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppTheme.primaryBlue, size: 24),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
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
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppTheme.primaryBlue,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}