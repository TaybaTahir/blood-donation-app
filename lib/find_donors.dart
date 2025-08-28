import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'donors.dart';

class FindDonors extends StatefulWidget {
  const FindDonors({super.key});

  @override
  State<FindDonors> createState() => _FindDonorsState();
}

class _FindDonorsState extends State<FindDonors> {
  late final MapController _mapController;
  LatLng? currentLocation;
  String? selectedBloodGroup;
  double selectedRadius = 20;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    centerMapToUserLocation();
  }

  Future<LatLng?> getCurrentLocation() async {
    print("Requesting location...");

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print("Location services are disabled.");
      await Geolocator.openLocationSettings();
      return null;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        print("Permission denied.");
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      print("Permission denied forever.");
      await Geolocator.openAppSettings();
      return null;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    print("Got location: ${position.latitude}, ${position.longitude}");
    return LatLng(position.latitude, position.longitude);
  }

  Future<void> centerMapToUserLocation() async {
    try {
      final location = await getCurrentLocation();
      if (!mounted || location == null) return;

      setState(() {
        currentLocation = location;
      });

      Future.delayed(const Duration(milliseconds: 500), () {
        _mapController.move(location, 13.0);
      });
    } catch (e) {
      print("Error getting user location: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    if (currentLocation == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          // Map
          Positioned(
            left: 0,
            right: 0,
            child: SizedBox(
              height: 350,
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: currentLocation!,
                  initialZoom: 13,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.blood_donation',
                    tileProvider: NetworkTileProvider(),
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: currentLocation!,
                        width: 40,
                        height: 40,
                        child: const Icon(Icons.location_pin,
                            color: Colors.blue, size: 40),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Form Panel
          Positioned(
            top: 320,
            left: 0,
            right: 0,
            child: Container(
              height: 600,
              width: screenWidth,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                children: [
                  const Text(
                    "Find Donors",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurpleAccent,
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Blood Group",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 10),

                  DropdownButtonFormField<String>(
                    value: selectedBloodGroup,
                    hint: const Text("Select Blood Group"),
                    items: ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-']
                        .map((group) => DropdownMenuItem(
                      value: group,
                      child: Text(group),
                    ))
                        .toList(),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                    ),
                    onChanged: (value) {
                      setState(() => selectedBloodGroup = value);
                    },
                  ),
                  const SizedBox(height: 30),

                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Radius (km)",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 6),

                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: Colors.deepPurpleAccent,
                      inactiveTrackColor: Colors.deepPurpleAccent.shade100,
                      thumbColor: Colors.deepPurpleAccent,
                      overlayColor: Colors.deepPurpleAccent.withOpacity(0.2),
                      valueIndicatorColor: Colors.deepPurpleAccent,
                    ),
                    child: Slider(
                      value: selectedRadius,
                      min: 1,
                      max: 500,
                      divisions: 49,
                      label: "${selectedRadius.toInt()} km",
                      onChanged: (value) {
                        setState(() {
                          selectedRadius = value;
                        });
                      },
                    ),
                  ),


                  const SizedBox(height: 20),

                  OutlinedButton.icon(
                    icon: const Icon(Icons.search_outlined,
                        color: Colors.deepPurpleAccent),
                    label: const Text(
                      'Search',
                      style: TextStyle(
                        color: Colors.deepPurpleAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      side: BorderSide(
                          color: Colors.deepPurpleAccent.shade100, width: 2),
                    ),
                    onPressed: () {
                      if (selectedBloodGroup != null && currentLocation != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Donors(
                              selectedBloodGroup: selectedBloodGroup!,
                              lat: currentLocation!.latitude,
                              lng: currentLocation!.longitude,
                              radius: selectedRadius,
                            ),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.red.shade300,
                            content: const Text(
                              "Please select blood group and enable location.",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
