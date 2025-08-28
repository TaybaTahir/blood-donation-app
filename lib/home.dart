import 'package:blood_donation/main.dart';
import 'package:blood_donation/notifications.dart';
import 'package:blood_donation/request_received.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dashboard.dart';
import 'find_donors.dart';
import 'profile.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'login.dart';

Future<void> logoutUser(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('token');

  try {
    final uri = await http.post(
      Uri.parse('$baseURL/logout'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    print("Logout status: ${uri.statusCode}");
    print("Logout body: ${uri.body}");

    if (uri.statusCode == 200 || uri.statusCode == 204) {
      await prefs.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.deepPurpleAccent.shade100,
          content: const Text("Logout successful"),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text("Logout failed: ${uri.statusCode}"),
        ),
      );
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
    );
  } catch (e) {
    print("Logout error: $e");
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.red,
        content: Text("An error occurred while logging out."),
      ),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int currentPage = 0;
  static final List<Widget> _pages = <Widget>[
    const Dashboard(),
    const FindDonors(),
    const RequestReceived(),
    const Profile(),
  ];

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        navigationBarTheme: NavigationBarThemeData(
          labelTextStyle: MaterialStateProperty.all(
            const TextStyle(color: Colors.white),
          ),
          iconTheme: MaterialStateProperty.all(
            const IconThemeData(color: Colors.white),
          ),
          backgroundColor: Colors.deepPurpleAccent,
          indicatorColor: Colors.deepPurpleAccent.shade100,
        ),
      ),
      child: Scaffold(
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
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          centerTitle: true,
          automaticallyImplyLeading: false,
          leading: currentPage == 0
              ? null
              : IconButton(
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                setState(() {
                  currentPage = 0;
                });
              }
            },
            icon: const Icon(Icons.arrow_back_ios),
            color: Colors.white,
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
        bottomNavigationBar: NavigationBar(
          selectedIndex: currentPage,
          onDestinationSelected: (int index) {
            setState(() {
              currentPage = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: "Home",
            ),
            NavigationDestination(
              icon: Icon(Icons.search),
              label: "Find Donors",
            ),
            NavigationDestination(
              icon: Icon(Icons.file_open_outlined),
              label: "Requests",
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outlined),
              label: "Profile",
            ),
          ],
        ),
        body: _pages[currentPage],
      ),
    );
  }
}
