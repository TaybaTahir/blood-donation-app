import "package:flutter/material.dart";
import 'package:flutter_svg/flutter_svg.dart';

import 'home.dart';
import 'notifications.dart';

class BloodTypes extends StatefulWidget {
  const BloodTypes({super.key});

  @override
  State<BloodTypes> createState() => _BloodTypesState();
}

class _BloodTypesState extends State<BloodTypes> {
  final List<Map<String, String>> _bloodCompatibilityData = const [
    {
      'type': 'A+',
      'donateTo': 'A+, AB+',
      'receiveFrom': 'A+, A-, O+, O-',
    },
    {
      'type': 'A-',
      'donateTo': 'A+, A-, AB+, AB-',
      'receiveFrom': 'A-, O-',
    },
    {
      'type': 'B+',
      'donateTo': 'B+, AB+',
      'receiveFrom': 'B+, B-, O+, O-',
    },
    {
      'type': 'B-',
      'donateTo': 'B+, B-, AB+, AB-',
      'receiveFrom': 'B-, O-',
    },
    {
      'type': 'AB+',
      'donateTo': 'AB+',
      'receiveFrom': 'All types',
    },
    {
      'type': 'AB-',
      'donateTo': 'AB+, AB-',
      'receiveFrom': 'AB-, A-, B-, O-',
    },
    {
      'type': 'O+',
      'donateTo': 'O+, A+, B+, AB+',
      'receiveFrom': 'O+, O-',
    },
    {
      'type': 'O-',
      'donateTo': 'All types',
      'receiveFrom': 'O-',
    },
  ];

  @override
  Widget build(BuildContext context) {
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
              Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_)=> const NotificationsPage()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: (){
              logoutUser(context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            const Text(
              "Blood Compatibility Chart",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurpleAccent,
              ),
            ),
            const SizedBox(height: 20),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 24,
                headingRowColor: MaterialStateProperty.all(Colors.deepPurpleAccent),
                border: TableBorder.all(color: Colors.grey.shade300),
                columns: const [
                  DataColumn(
                      label: Text('Blood Type',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                  DataColumn(
                      label: Text('Can Donate To',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                  DataColumn(
                      label: Text('Can Receive From',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                ],
                rows: _bloodCompatibilityData.map((row) {
                  return DataRow(cells: [
                    DataCell(Text(row['type']!)),
                    DataCell(Text(row['donateTo']!)),
                    DataCell(Text(row['receiveFrom']!)),
                  ]);
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
