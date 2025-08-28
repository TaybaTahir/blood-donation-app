import 'dart:convert';
import 'package:blood_donation/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'home.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<dynamic> unread = [];
  List<dynamic> read = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User not logged in")),
      );
      return;
    }

    final response = await http.get(
      Uri.parse('$baseURL/notifications'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      setState(() {
        unread = jsonData['unread'];
        read = jsonData['read'];
        isLoading = false;
      });
    } else {
      print("Failed to load notifications: ${response.body}");
      setState(() => isLoading = false);
    }
  }

  Future<void> markAsRead(String notificationId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return;

    final response = await http.post(
      Uri.parse('$baseURL/notifications/$notificationId/read'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      fetchNotifications();
    } else {
      print("Failed to mark as read: ${response.body}");
    }
  }

  Future<void> respondToNotification(String notificationId, bool accept) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return;

    final endpoint = accept ? 'accept' : 'reject';

    final response = await http.post(
      Uri.parse('$baseURL/notifications/$notificationId/$endpoint'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      fetchNotifications();
    } else {
      print("Failed to respond: ${response.body}");
    }
  }
  Future<void> markAllAsRead() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) return;

    final response = await http.post(
      Uri.parse('$baseURL/notifications/mark-all-read'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.deepPurpleAccent,
            content: Text("All notifications marked as read.")),
      );
      fetchNotifications(); // refresh UI
    } else {
      print("Failed to mark all as read: ${response.body}");
    }
  }

  Widget buildNotificationItem(Map<String, dynamic> data, {bool isUnread = false}) {
    final type = data['data']['type'];
    final notificationId = data['id'];
    final title = type == 'donor_request'
        ? "New Blood Request"
        : type == 'recipient_update'
        ? "Request Response"
        : type == 'donation_made'
        ? "Donated Blood"
        : type == 'donation_received'
        ? "Received Blood"
        : "Notification";

    final subtitle = type == 'donor_request'
        ? "${data['data']['recipient_name']} needs ${data['data']['blood_group']} blood at ${data['data']['location']}"
        : type == 'donation_received'
        ? "${data['data']['name']} received ${data['data']['blood_group']} blood from donor"
        : type == 'donation_made'
        ? "${data['data']['name']} donated ${data['data']['blood_group']} blood"
        : type == 'recipient_update'
        ? data['data']['message'] ?? "No details"
        : "No details";


    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: isUnread ? Colors.deepPurple.shade50 : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: Icon(
              type == 'donor_request' ? Icons.bloodtype : Icons.check_circle_outline,
              color: Colors.deepPurpleAccent,
            ),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(subtitle),
            trailing: isUnread
                ? const Icon(Icons.circle, color: Colors.deepPurpleAccent, size: 12)
                : null,
          ),
          if (isUnread)
            Padding(
              padding: const EdgeInsets.only(left: 12, right: 12, bottom: 10),
              child: Row(
                children: [
                  if (type == 'donor_request') ...[
                    ElevatedButton(
                      onPressed: () => respondToNotification(notificationId, true),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      child: const Text("Accept",style: TextStyle(color: Colors.white)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => respondToNotification(notificationId, false),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: const Text("Reject",style: TextStyle(color: Colors.white),),
                    ),
                  ],
                  const Spacer(),
                  TextButton(
                    onPressed: () => markAsRead(notificationId),
                    child: const Text("Mark as Read"),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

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
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: (){
              logoutUser(context);
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: fetchNotifications,
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: markAllAsRead,
                icon: const Icon(Icons.done_outline_sharp, color: Colors.white),
                label: const Text(
                  "Mark All as Read",
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurpleAccent, // background color
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),

            if (unread.isNotEmpty)
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text("Unread", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ...unread.map((n) => buildNotificationItem(n, isUnread: true)).toList(),

            if (read.isNotEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 16, left: 8, right: 8),
                child: Text("Read", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ...read.map((n) => buildNotificationItem(n)).toList(),
          ],
        ),
      ),
    );
  }
}
