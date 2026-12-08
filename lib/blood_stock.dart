
import 'package:flutter/material.dart';

class BloodStock extends StatefulWidget {
  @override
  State<BloodStock> createState() => BloodStockState();
}

class BloodStockState extends State<BloodStock> {

  final List<Map<String, dynamic>> bloodGroups = [
    {"group": "A+", "units": 12},
    {"group": "A-", "units": 3},
    {"group": "B+", "units": 9},
    {"group": "B-", "units": 2},
    {"group": "AB+", "units": 5},
    {"group": "AB-", "units": 1},
    {"group": "O+", "units": 14},
    {"group": "O-", "units": 0},
  ];

  List<Map<String, String>> pendingDonations = [
    {
      "name": "Ahmed K.",
      "group": "O+",
      "request": "Req #12",
    },
    {
      "name": "Sara M.",
      "group": "B+",
      "request": "Req #14",
    },
  ];

  void updateUnits(int index, int change) {
    setState(() {
      int units = bloodGroups[index]["units"];

      if (units + change >= 0) {
        bloodGroups[index]["units"] = units + change;
      }
    });
  }

  void updateStock() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Blood stock updated successfully"),
        backgroundColor: Colors.green,
      ),
    );
  }

  void confirmDonation(int index) {
    setState(() {
      pendingDonations.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Donation confirmed"),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFF5F5),

      appBar: AppBar(
        title: Text(
          "Blood Stock",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: Color(0xFFFFCDD2),
        foregroundColor: Color(0xFF263238),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 15),
            child: Center(
              child: Text(
                "Updated: today",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(15),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              "Available units",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),

            SizedBox(height: 10),

            GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: bloodGroups.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 2.5,
              ),

              itemBuilder: (context, index) {
                final blood = bloodGroups[index];

                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 7),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),

                  child: Row(
                    children: [

                      CircleAvatar(
                        radius: 13,
                        backgroundColor: Color(0xFFF44336),
                        child: Text(
                          blood["group"],
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      Spacer(),

                      IconButton(
                        onPressed: () {
                          updateUnits(index, -1);
                        },
                        icon: Icon(
                          Icons.remove,
                          size: 14,
                          color: Colors.grey,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(),
                      ),

                      SizedBox(width: 5),

                      Text(
                        "${blood["units"]}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),

                      SizedBox(width: 5),

                      IconButton(
                        onPressed: () {
                          updateUnits(index, 1);
                        },
                        icon: Icon(
                          Icons.add,
                          size: 14,
                          color: Colors.red,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(),
                      ),
                    ],
                  ),
                );
              },
            ),

            SizedBox(height: 12),

            Center(
              child: SizedBox(
                width: 180,
                height: 38,
                child: ElevatedButton(
                  onPressed: updateStock,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFF44336),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: Text(
                    "Update Stock",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(height: 25),

            Text(
              "Pending donation confirmations",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),

            SizedBox(height: 10),

            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: pendingDonations.length,

              itemBuilder: (context, index) {
                final donation = pendingDonations[index];

                return Container(
                  margin: EdgeInsets.only(bottom: 8),
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),

                  child: Row(
                    children: [

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Text(
                              "${donation["name"]} - ${donation["group"]}",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),

                            SizedBox(height: 3),

                            Text(
                              donation["request"]!,
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),

                      ElevatedButton(
                        onPressed: () {
                          confirmDonation(index);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          minimumSize: Size(65, 30),
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Text(
                          "Confirm",
                          style: TextStyle(fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
