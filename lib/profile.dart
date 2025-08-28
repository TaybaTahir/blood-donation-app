import 'dart:convert';
import 'package:blood_donation/main.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:cached_network_image/cached_network_image.dart';

Future<Map<String, dynamic>?> fetchProfile() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('token');

  print("Retrieved Token: $token");

  if (token == null) return null;

  final response = await http.get(
    Uri.parse('$baseURL/profile'),
    headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    },
  );

  print("Status: ${response.statusCode}");
  print("Body: ${response.body}");

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    return null;
  }
}

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  Map<String, dynamic>? profile;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final data = await fetchProfile();
    setState(() {
      profile = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: profile == null
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.deepPurpleAccent,
            backgroundImage: CachedNetworkImageProvider(profile!['profile_pic']),
            ),
            const SizedBox(height: 16),
            Text(
              profile!['name'] ?? 'N/A',
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(profile!['email'] ?? '',
                style: const TextStyle(color: Colors.grey)),
            const Divider(height: 30),
            buildProfileTile(Icons.bloodtype, 'Blood Group',
                profile!['blood_group'] ?? 'N/A'),
            buildProfileTile(Icons.calendar_month, 'Date of birth',
                profile!['dob'] ?? 'N/A'),
            buildProfileTile(Icons.phone, 'Contact No.',
                profile!['contact_no'] ?? 'N/A'),
            buildProfileTile(Icons.location_city, 'City',
                profile!['city'] ?? 'N/A'),
            buildProfileTile(Icons.man, 'Gender',
                profile!['gender'] ?? 'N/A'),
            buildProfileTile(Icons.home, 'Address',
                profile!['address'] ?? 'N/A'),
          ],
        ),
      ),
    );
  }

  Widget buildProfileTile(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.deepPurpleAccent),
      title: Text(label),
      subtitle: Text(value),
    );
  }
}