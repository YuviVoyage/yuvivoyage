import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  bool _loading = false;
  String? _location;

  // 📍 Get & Share Location
  Future<void> _shareLocation() async {
    setState(() => _loading = true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _loading = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final url = 'https://maps.google.com/?q=${pos.latitude},${pos.longitude}';

      setState(() {
        _location =
            'Lat: ${pos.latitude.toStringAsFixed(5)}, Lng: ${pos.longitude.toStringAsFixed(5)}';
      });

      await Share.share(
        '🆘 Emergency! My location: $url',
        subject: 'Emergency Location',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() => _loading = false);
  }

  // 📞 Call Emergency Number
  Future<void> _callEmergency() async {
    final uri = Uri.parse("tel:112");

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  // 🚨 SOS Button
  Future<void> _sos() async {
    HapticFeedback.heavyImpact();

    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("🆘 SOS"),
        content: const Text("This will call emergency and share location."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Continue"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _shareLocation();
      await _callEmergency();
    }
  }

  // UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Emergency"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _shareLocation,
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // SOS BUTTON
          ElevatedButton(
            onPressed: _sos,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text(
              "🆘 SOS",
              style: TextStyle(fontSize: 18),
            ),
          ),

          const SizedBox(height: 20),

          // LOCATION CARD
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text("📍 Share Location"),
                  const SizedBox(height: 10),
                  if (_location != null) Text(_location!),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _loading ? null : _shareLocation,
                    child: Text(
                      _loading ? "Getting Location..." : "Share Now",
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // QUICK CALLS
          const Text(
            "Quick Emergency Contacts",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          ListTile(
            title: const Text("🆘 112"),
            onTap: _callEmergency,
          ),

          ListTile(
            title: const Text("🇮🇳 Indian Embassy"),
            onTap: () async {
              final uri = Uri.parse("tel:+911124198000");
              if (await canLaunchUrl(uri)) {
                launchUrl(uri);
              }
            },
          ),

          ListTile(
            title: const Text("📋 FRRO"),
            onTap: () async {
              final uri = Uri.parse("tel:1800111363");
              if (await canLaunchUrl(uri)) {
                launchUrl(uri);
              }
            },
          ),
        ],
      ),
    );
  }
}
