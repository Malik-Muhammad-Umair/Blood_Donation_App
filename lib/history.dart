
import 'package:flutter/material.dart';

class MyHistory extends StatefulWidget {
  @override
  State<MyHistory> createState() => MyHistoryState();
}

class MyHistoryState extends State<MyHistory>
    with SingleTickerProviderStateMixin {

  late TabController tabController;

  final List<Map<String, dynamic>> activeRequests = [
    {
      "group": "B+",
      "hospital": "PIMS Hospital",
      "date": "2 units - 21 Nov",
      "description": "3 donors notified",
      "status": "Pending",
      "color": Colors.orange,
      "action": "View details >",
    },
    {
      "group": "O-",
      "hospital": "Shifa Intl.",
      "date": "2 units - 21 Nov",
      "description": "Donor: Ahmed K.",
      "status": "Accepted",
      "color": Colors.green,
      "action": "View contact >",
    },
    {
      "group": "A+",
      "hospital": "Holy Family",
      "date": "2 units - 21 Nov",
      "description": "Blood bank confirmed",
      "status": "Confirmed",
      "color": Colors.red,
      "action": "View details >",
    },
  ];

  final List<Map<String, dynamic>> completedRequests = [
    {
      "group": "B+",
      "hospital": "PIMS Hospital",
      "date": "2 units - 15 Nov",
      "description": "Donation completed",
      "status": "Completed",
      "color": Colors.green,
      "action": "View details >",
    },
    {
      "group": "O+",
      "hospital": "Holy Family",
      "date": "1 unit - 10 Nov",
      "description": "Blood received successfully",
      "status": "Completed",
      "color": Colors.green,
      "action": "View details >",
    },
  ];

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  Widget requestCard(Map<String, dynamic> request) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),

      child: Column(
        children: [

          Row(
            children: [

              CircleAvatar(
                radius: 13,
                backgroundColor: Color(0xFFF44336),
                child: Text(
                  request["group"],
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      request["hospital"],
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),

                    SizedBox(height: 3),

                    Text(
                      request["date"],
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: request["color"],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  request["status"],
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 7),

          Row(
            children: [

              Expanded(
                child: Text(
                  request["description"],
                  style: TextStyle(fontSize: 10),
                ),
              ),

              GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        title: Text(request["hospital"]),
                        content: Text(
                          "Blood Group: ${request["group"]}\n"
                              "Request: ${request["date"]}\n"
                              "Status: ${request["status"]}\n"
                              "${request["description"]}",
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: Text(
                              "Close",
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
                child: Text(
                  request["action"],
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget requestList(List<Map<String, dynamic>> requests) {
    return ListView.builder(
      padding: EdgeInsets.all(12),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        return requestCard(requests[index]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFF5F5),

      appBar: AppBar(
        title: Text(
          "My Requests",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: Color(0xFFFFCDD2),
        foregroundColor: Color(0xFF263238),
        automaticallyImplyLeading: true,

        bottom: TabBar(
          controller: tabController,
          indicatorColor: Colors.red,
          indicatorWeight: 3,
          labelColor: Colors.red,
          unselectedLabelColor: Colors.grey,
          labelStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
          tabs: [
            Tab(text: "Active"),
            Tab(text: "Completed"),
          ],
        ),
      ),

      body: TabBarView(
        controller: tabController,
        children: [
          requestList(activeRequests),
          requestList(completedRequests),
        ],
      ),
    );
  }
}
