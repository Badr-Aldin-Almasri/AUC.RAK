import 'package:flutter/material.dart';

class CustomCountryPickerDialog extends StatelessWidget {
  const CustomCountryPickerDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> countries = [
      {'flag': '🇦🇫', 'code': '+93'}, // Afghanistan
      {'flag': '🇫🇮', 'code': '+358'}, // Finland
      {'flag': '🇦🇱', 'code': '+355'}, // Albania
      {'flag': '🇩🇿', 'code': '+213'}, // Algeria
      {'flag': '🇻🇬', 'code': '+1684'}, // British Virgin Islands
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      height: 300,
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: countries.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: Text(
                    countries[index]['flag']!,
                    style: const TextStyle(fontSize: 24),
                  ),
                  title: Text(countries[index]['code']!),
                  onTap: () {
                    Navigator.pop(context, countries[index]);
                  },
                );
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text("OK"),
              ),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text("Cancel"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
