import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'home.dart';
import 'main.dart';
import 'models/donor.dart';
import 'notifications.dart';

class Request extends StatefulWidget {
  final List<Donor> selectedDonors;
  const Request({super.key, required this.selectedDonors});

  @override
  State<Request> createState() => _RequestState();
}

class _RequestState extends State<Request> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final contactController = TextEditingController();
  final neededDateController = TextEditingController();
  final hospitalController = TextEditingController();
  final reasonController = TextEditingController();
  final unitsController = TextEditingController();


  String? selectedBloodGroup;
  String? selectedCity;
  String? selectedUrgency;

  Future<void> sendBloodRequest(Map<String, dynamic> formData, List<int> donorIds) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    print("Sending token: $token");

    final url = Uri.parse('$baseURL/request-blood');

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        ...formData,
        'selected_donors': donorIds,
      }),
    );
    if (unitsController.text.isEmpty || int.tryParse(unitsController.text) == null) {
      showError(context, "Please enter a valid number of units.");
      return;
    }


    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      if (responseData['status'] == 200) {
        print('Request submitted: ${response.body}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Request submitted successfully!"),
            backgroundColor: Colors.deepPurpleAccent.shade100,
          ),
        );
        Navigator.pop(context);
      } else {
        print('Server responded with error: $responseData');
        showError(context, responseData['message'] ?? 'Something went wrong.');
      }
    } else {
      print('Failed with status: ${response.statusCode}');
      showError(context, 'Server error: ${response.statusCode}');
    }

  }
  void showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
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
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const Text("Blood Request", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.deepPurpleAccent)),
                const SizedBox(height: 20),

                buildTextField("Name", nameController, "Enter your name"),
                buildTextField("Contact no.", contactController, "Enter contact number"),
                buildDatePickerField("Needed By Date", neededDateController),
                buildDropdownField("Blood Group", selectedBloodGroup, (val) => setState(() => selectedBloodGroup = val), [
                  'A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-',
                ]),
                buildDropdownField("City", selectedCity, (val) => setState(() => selectedCity = val), [
                  'Abbottabad', 'Ahmadpur East', 'Attock', 'Bahawalnagar', 'Bahawalpur', 'Bannu', 'Battagram', 'Bhakkar',
                  'Bhalwal', 'Burewala', 'Chakwal', 'Chaman', 'Charsadda', 'Chiniot', 'Dadu', 'Daska', 'Dera Ghazi Khan',
                  'Dera Ismail Khan', 'Faisalabad', 'Gojra', 'Gujranwala', 'Gujrat', 'Gwadar', 'Hafizabad', 'Hangu',
                  'Haripur', 'Hyderabad', 'Islamabad', 'Jacobabad', 'Jaranwala', 'Jhang', 'Jhelum', 'Kamoke', 'Karachi',
                  'Kasur', 'Khanewal', 'Khanpur', 'Khairpur', 'Khushab', 'Kohat', 'Kotli', 'Lahore', 'Larkana', 'Layyah',
                  'Lodhran', 'Mandi Bahauddin', 'Mansehra', 'Mardan', 'Mingora', 'Mirpur', 'Mirpur Khas', 'Multan',
                  'Muzaffargarh', 'Muzaffarabad', 'Nawabshah', 'Nowshera', 'Okara', 'Pakpattan', 'Peshawar', 'Quetta',
                  'Rahim Yar Khan', 'Rawalpindi', 'Sadiqabad', 'Sahiwal', 'Sargodha', 'Sheikhupura', 'Shikarpur',
                  'Sialkot', 'Sukkur', 'Swabi', 'Swat', 'Tando Adam', 'Tando Allahyar', 'Toba Tek Singh', 'Vehari',
                  'Wah Cantt', 'Zhob', 'Ziarat'
                ]),
                buildDropdownField("Urgency", selectedUrgency, (val) => setState(() => selectedUrgency = val), [
                  'High', 'Medium', 'Low'
                ]),
                buildTextField("Hospital Address", hospitalController, "Enter hospital address"),
                buildTextField("Required Units", unitsController, "1"),
                buildTextField("Reason for Blood Request", reasonController, "Explain the reason"),

                const SizedBox(height: 30),

                OutlinedButton.icon(
                  icon: const Icon(Icons.task, size: 20.0, color: Colors.deepPurpleAccent),
                  label: const Text(
                    'Submit',
                    style: TextStyle(color: Colors.deepPurpleAccent, fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    side: BorderSide(width: 2, color: Colors.deepPurpleAccent.shade100),
                  ),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final selectedDonorIds = widget.selectedDonors.map((d) => d.id).toList();
                      print("Donor IDs: $selectedDonorIds");

                      final formData = {
                        'name': nameController.text,
                        'contact_no': contactController.text,
                        'needed_by': neededDateController.text,
                        'blood_group': selectedBloodGroup,
                        'urgency': selectedUrgency,
                        'location': selectedCity,
                        'hospital': hospitalController.text,
                        'reason': reasonController.text,
                        'required_units': int.parse(unitsController.text),
                        'confirmation': true,
                      };


                      await sendBloodRequest(formData, selectedDonorIds);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text("Request submitted successfully!"),
                          backgroundColor: Colors.deepPurpleAccent.shade100,
                        ),
                      );

                      Navigator.pop(context);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  Widget buildTextField(String label, TextEditingController controller, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.deepPurpleAccent)),
        const SizedBox(height: 12),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.purple.shade100, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          validator: (value) => (value == null || value.isEmpty) ? 'Please enter $label' : null,
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget buildDropdownField(String label, String? value, Function(String?) onChanged, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.deepPurpleAccent)),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.purple.shade100, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          hint: Text('Select $label'),
          items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
          onChanged: onChanged,
          validator: (val) => val == null || val.isEmpty ? 'Please select $label' : null,
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget buildDatePickerField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.deepPurpleAccent)),
        const SizedBox(height: 12),
        TextFormField(
          controller: controller,
          readOnly: true,
          decoration: InputDecoration(
            hintText: 'YYYY-MM-DD',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            suffixIcon: const Icon(Icons.calendar_today),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.purple.shade100, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          onTap: () async {
            final DateTime? pickedDate = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime.now(),
              lastDate: DateTime(2100),
            );
            if (pickedDate != null) {
              String formattedDate = pickedDate.toIso8601String().split('T')[0];
              setState(() {
                controller.text = formattedDate;
              });
            }
          },
          validator: (value) => (value == null || value.isEmpty) ? 'Please select $label' : null,
        ),
        const SizedBox(height: 20),
      ],
    );
  }

}
