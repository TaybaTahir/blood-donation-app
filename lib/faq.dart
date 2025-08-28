import "package:flutter/material.dart";
import 'package:flutter_svg/flutter_svg.dart';

import 'home.dart';
import 'notifications.dart';

class FAQ extends StatefulWidget {
  const FAQ({super.key});
  @override
  State<FAQ> createState() => _FAQState();
}

class _FAQState extends State<FAQ> {
  final List<Map<String, String>> faqList = [
    {
      'question': 'Who can donate blood?',
      'answer':
      'Generally, healthy individuals between the ages of 18 and 65 (varies by country) can donate blood. Donors must meet a minimum weight requirement of 50 kg (110 lbs) and pass a basic health screening, ensuring they have no infections, anemia, or recent surgeries.'
    },
    {
      'question': 'How often can I donate blood?',
      'answer':
      'The frequency of blood donation depends on the type of donation. Whole blood can be donated every 90 days (about 12 weeks), while platelet donation can be done every 7 days, up to 24 times a year. Plasma donation is allowed every 28 days, up to 13 times a year.'
    },
    {
      'question': 'Is blood donation safe?',
      'answer':
      'Yes, donating blood is completely safe. The process is conducted using sterile, disposable equipment, which eliminates the risk of infections. Medical professionals oversee the donation to ensure the donor’s well-being throughout the procedure.'
    },
    {
      'question': 'How long does blood donation take?',
      'answer':
      'The actual blood donation takes about 10–15 minutes, but the entire process, including registration, a quick health screening, and rest time after donation, takes approximately 45–60 minutes.'
    },
    {
      'question': 'What should I do before and after donating blood?',
      'answer':
      'Before donating, it is important to drink plenty of water, eat a light, healthy meal (avoiding fatty foods), and get enough sleep. After donating, donors should rest for 10–15 minutes, stay hydrated, and avoid heavy exercise for the next 24 hours to ensure a smooth recovery.'
    },
    {
      'question': 'Can I donate blood if I have a medical condition?',
      'answer':
      'It depends on the condition. Certain medical conditions like diabetes or high blood pressure may not prevent you from donating, as long as they are under control. Conditions like active infections, hepatitis, or recent surgery may disqualify you from donating blood.'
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            const Text(
              "Frequently Asked Questions",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurpleAccent,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: faqList.length,
                itemBuilder: (context, index) {
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        dividerColor: Colors.transparent,
                      ),
                      child: ExpansionTile(
                        leading: const CircleAvatar(
                          backgroundImage: AssetImage('assets/img/q.png'),
                        ),
                        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        title: Text(
                          faqList[index]['question']!,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.deepPurpleAccent,
                          ),
                        ),
                        children: [
                          Text(
                            faqList[index]['answer']!,
                            style: const TextStyle(
                                fontSize: 14, color: Colors.black87),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
