import 'dart:convert';
import 'package:blood_donation/main.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

Future<Map<String, dynamic>> fetchAcceptedRequests(String token) async {
  final response = await http.get(
    Uri.parse('$baseURL/accepted-requests'),
    headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    },
  );

  if (response.statusCode == 200) {
    print("Fetched ➜ ${response.body}");
    return json.decode(response.body);
  } else {
    throw Exception('Failed to load accepted requests');
  }
}

Future<void> markAsDonated(String token, int requestId) async {
  try {
    final response = await http.post(
      Uri.parse('$baseURL/donation/store'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
      body: {'request_id': requestId.toString()},
    );
    print("Donated ➜ ${response.body}");
  } catch (e) {
    print("Donation failed ➜ $e");
  }
}

Future<void> markAsReceived(String token, int requestId, int donorId) async {
  try {
    final response = await http.post(
      Uri.parse('$baseURL/donation/markAsReceived'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
      body: {
        'request_id': requestId.toString(),
        'donor_id': donorId.toString(),
      },
    );
    print("Received ➜ ${response.body}");
  } catch (e) {
    print("Receipt failed ➜ $e");
  }
}

class RequestReceived extends StatefulWidget {
  const RequestReceived({super.key});

  @override
  State<RequestReceived> createState() => _RequestReceivedState();
}

class _RequestReceivedState extends State<RequestReceived> {
  String? _token;
  Future<Map<String, dynamic>>? _futureRequests;

  @override
  void initState() {
    super.initState();
    _loadToken();
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token != null) {
      setState(() {
        _token = token;
        _futureRequests = fetchAcceptedRequests(token);
      });
    }
  }

  void _refresh() {
    if (_token != null) {
      setState(() {
        _futureRequests = fetchAcceptedRequests(_token!);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _token == null || _futureRequests == null
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder<Map<String, dynamic>>(
        future: _futureRequests,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final role = snapshot.data!['role'];
          final List<dynamic> requests = snapshot.data!['requests'];

          if (requests.isEmpty) {
            return const Center(child: Text("No accepted requests."));
          }

          return ListView.builder(
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              final requestId = request['id'];
              final contactNo = request['contact_no'];
              final bloodGroup = request['blood_group'];
              final neededBy = request['needed_by'];

              // Donor View
              if (role == 1) {
                final recipient = request['recipient'];
                final pivotStatus = request['pivot_status'] ?? 'accepted';
                final alreadyDonated = pivotStatus == 'donated';

                return _buildCard(
                  name: recipient?['name'] ?? 'Unknown',
                  subtitle:
                  "Blood Group: $bloodGroup\nNeeded By: $neededBy\nContact no.: $contactNo",
                  status: pivotStatus,
                  actionText: alreadyDonated ? 'Already Donated' : 'Donated',
                  onAction: alreadyDonated
                      ? null
                      : () async {
                    await markAsDonated(_token!, requestId);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Marked as Donated")),
                    );
                    _refresh();
                  },
                );
              }

              // Recipient View
              else if (role == 2 && request['donors'] != null) {
                final List<dynamic> donors = request['donors'];
                final requestStatus = request['status'];
                final acceptedDonors = donors
                    .where((d) =>
                    ['accepted', 'donated', 'received']
                        .contains(d['pivot']['status']))
                    .toList();

                if (acceptedDonors.isEmpty) {
                  return const SizedBox.shrink();
                }

                return Column(
                  children: acceptedDonors.map((donor) {
                    final donorId = donor['id'];
                    final status = requestStatus;
                    final alreadyReceived = status == 'donated';

                    return _buildCard(
                      name: donor['name'],
                      subtitle:
                      "Email: ${donor['email']}\nPhone: ${donor['contact_no']}",
                      status: status,
                      actionText: alreadyReceived ? 'Already Received' : 'Received',
                      onAction: alreadyReceived
                          ? null
                          : () async {
                        await markAsReceived(_token!, requestId, donorId);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Marked as Received")),
                        );
                        _refresh();
                      },
                    );
                  }).toList(),
                );
              }

              return const SizedBox.shrink();
            },
          );
        },
      ),
    );
  }

  Widget _buildCard({
    required String name,
    required String subtitle,
    required String status,
    required String actionText,
    required VoidCallback? onAction,
  }) {
    return Card(
      margin: const EdgeInsets.all(12),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text("Name: $name",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 6),
          Text(subtitle),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Chip(
                label: Text(status.toUpperCase(),
                    style: TextStyle(
                      color: status == 'donated' || status == 'received'
                          ? Colors.green.shade800
                          : Colors.orange.shade800,
                    )),
                backgroundColor: status == 'donated' || status == 'received'
                    ? Colors.green.shade100
                    : Colors.orange.shade100,
              ),
              ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  onAction != null ? Colors.deepPurpleAccent : Colors.grey,
                ),
                child: Text(actionText,
                    style: const TextStyle(color: Colors.white)),
              ),
            ],
          )
        ]),
      ),
    );
  }
}
