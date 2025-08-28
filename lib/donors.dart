import 'package:blood_donation/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'home.dart';
import 'notifications.dart';
import 'request.dart';
import 'package:geolocator/geolocator.dart';
import 'models/donor.dart';

Future<List<Donor>> fetchDonors(String bloodGroup, double latitude, double longitude, double radius) async {
  final url = Uri.parse(
    '$baseURL/findDonors?blood_group=${Uri.encodeComponent(bloodGroup)}&latitude=$latitude&longitude=$longitude&radius=$radius',
  );

  try {
    final response = await http.get(
      url,
      headers: {
        'Accept': 'application/json',
      },
    );

    print("Donor API response: ${response.body}");

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List donorsJson = data['data'] ?? [];
      return donorsJson.map((json) => Donor.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load donors, status code: ${response.statusCode}');
    }
  } catch (e) {
    throw Exception('Error fetching donors: $e');
  }
}

Future<Position> getCurrentLocation() async {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    await Geolocator.openLocationSettings();
    throw Exception('Location services are disabled.');
  }

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      throw Exception('Location permissions are denied');
    }
  }

  if (permission == LocationPermission.deniedForever) {
    throw Exception('Location permissions are permanently denied.');
  }

  return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
}

class Donors extends StatefulWidget {
  final String selectedBloodGroup;
  final double lat;
  final double lng;
  final double radius;

  const Donors({
    Key? key,
    required this.selectedBloodGroup,
    required this.lat,
    required this.lng,
    required this.radius,
  }) : super(key: key);

  @override
  State<Donors> createState() => _DonorsState();
}

class _DonorsState extends State<Donors> {
  List<Donor> donors = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadDonors();
  }

  Future<void> loadDonors() async {
    try {
      print('Fetching donors at: ${widget.lat}, ${widget.lng} with radius ${widget.radius} km');

      final fetchedDonors = await fetchDonors(
        widget.selectedBloodGroup,
        widget.lat,
        widget.lng,
        widget.radius,
      );

      print('Donors fetched: ${fetchedDonors.length}');

      if (!mounted) return;

      setState(() {
        donors = fetchedDonors;
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      print('Error loading donors: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade300,
          content: Text(
            'Failed to load donors: $e',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurpleAccent,
        title: Row(
          children: [
            SvgPicture.asset(
              'assets/img/drop.svg',
              width: 24,
              height: 24,
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            const Text(
              'Blood Donation',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notification_add_outlined, color: Colors.white),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsPage()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              logoutUser(context);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Text(
                '${widget.selectedBloodGroup} Donors',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                  color: Colors.deepPurpleAccent,
                ),
              ),
            ),
          ),
          ...donors.map((donor) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  Checkbox(
                    value: donor.isSelected,
                    onChanged: (value) {
                      setState(() {
                        donor.isSelected = value ?? false;
                      });
                    },
                    side: const BorderSide(color: Colors.deepPurpleAccent),
                    fillColor: MaterialStateProperty.resolveWith<Color>((states) {
                      if (states.contains(MaterialState.selected)) {
                        return Colors.deepPurpleAccent;
                      }
                      return Colors.white;
                    }),
                  ),
                  Expanded(
                    child: Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(donor.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 12,
                              runSpacing: 4,
                              children: [
                                _buildDetail("City", donor.city),
                                _buildDetail("Blood Group", donor.bloodGroup),
                                _buildDetail("Contact", donor.contactNo),
                                _buildDetail("Distance", donor.distance),
                              ],
                            ),
                            const SizedBox(height: 5),
                            _buildDetail("Address", donor.address),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          const SizedBox(height: 20),
          Center(
            child: OutlinedButton.icon(
              onPressed: () {
                final selectedDonors = donors.where((d) => d.isSelected).toList();
                if (selectedDonors.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: Colors.red.shade300,
                      content: const Text(
                        'Please select at least one donor to request.',
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                    ),
                  );
                  return;
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Request(selectedDonors: selectedDonors),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.real_estate_agent_outlined, size: 20, color: Colors.deepPurpleAccent),
              label: const Text(
                'Request',
                style: TextStyle(
                  color: Colors.deepPurpleAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                side: BorderSide(width: 2, color: Colors.deepPurpleAccent.shade100),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildDetail(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 7, color: Color.fromARGB(255, 108, 108, 108))),
        Text(value, style: const TextStyle(fontSize: 10, color: Color.fromARGB(255, 34, 34, 34))),
      ],
    );
  }
}
