import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color _primary = Color(0xFFC62828);
const Color _primaryDark = Color(0xFF8E1B1B);

class MyHistory extends StatefulWidget {
  const MyHistory({super.key});

  @override
  State<MyHistory> createState() => MyHistoryState();
}

class MyHistoryState extends State<MyHistory>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> requestedRequests = [];
  List<Map<String, dynamic>> donatedRequests = [];

  bool isLoading = true;

  String get userId => supabase.auth.currentUser!.id;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
    loadRequests();
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> loadRequests() async {
    try {
      setState(() => isLoading = true);

      final requestedData = await supabase
          .from('request_blood')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      final donatedData = await supabase
          .from('request_acceptances')
          .select(
        '*, request_blood(id, blood_group, hospital, units, required_date, status)',
      )
          .eq('donor_id', userId)
          .order('created_at', ascending: false);

      if (!mounted) return;

      setState(() {
        requestedRequests = List<Map<String, dynamic>>.from(requestedData);
        donatedRequests = List<Map<String, dynamic>>.from(donatedData);
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      showMessage('Error loading requests: $e');
    }
  }

  Future<void> updateRequestStatus(
      Map<String, dynamic> request,
      String status,
      ) async {
    try {
      await supabase
          .from('request_blood')
          .update({'status': status})
          .eq('id', request['id'])
          .eq('user_id', userId);

      if (!mounted) return;
      showMessage('Request status updated to $status');
      loadRequests();
    } catch (e) {
      if (!mounted) return;
      showMessage('Error: $e');
    }
  }

  Future<void> cancelDonation(Map<String, dynamic> donation) async {
    try {
      await supabase
          .from('request_acceptances')
          .update({'status': 'Cancelled'})
          .eq('id', donation['id'])
          .eq('donor_id', userId);

      if (!mounted) return;
      showMessage('Donation acceptance cancelled');
      loadRequests();
    } catch (e) {
      if (!mounted) return;
      showMessage('Error: $e');
    }
  }

  Widget dialogButton(String label, Color color, VoidCallback? action) {
    return TextButton(
      onPressed: () {
        Navigator.pop(context);
        action?.call();
      },
      child: Text(label, style: TextStyle(color: color)),
    );
  }

  void showRequestStatusDialog(Map<String, dynamic> request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Request Status'),
        content: const Text('Select the new status for your blood request.'),
        actions: [
          dialogButton('Close', Colors.grey, null),
          dialogButton('Fulfilled', Colors.green,
                  () => updateRequestStatus(request, 'Fulfilled')),
          dialogButton('Cancelled', Colors.red,
                  () => updateRequestStatus(request, 'Cancelled')),
        ],
      ),
    );
  }

  void showCancelDonationDialog(Map<String, dynamic> donation) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Donation'),
        content: const Text(
          'Are you sure you want to cancel this accepted request?',
        ),
        actions: [
          dialogButton('No', Colors.grey, null),
          dialogButton(
              'Yes, Cancel', Colors.red, () => cancelDonation(donation)),
        ],
      ),
    );
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
      case 'confirmed':
        return Colors.green;
      case 'fulfilled':
      case 'completed':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget statusContainer(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: getStatusColor(status),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // Shared card layout for both tabs
  Widget historyCard({
    required Map<String, dynamic> request,
    required String status,
    required String caption,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final colors = Theme.of(context).colorScheme;
    final group = request['blood_group']?.toString() ?? 'N/A';
    final hospital = request['hospital']?.toString() ?? 'N/A';
    final units = request['units']?.toString() ?? 'N/A';
    final date = request['required_date']?.toString() ?? 'N/A';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: _primary,
                child: Text(
                  group,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hospital,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$units units - $date',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              statusContainer(status),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(caption, style: const TextStyle(fontSize: 11)),
              ),
              if (actionLabel != null)
                TextButton(
                  onPressed: onAction,
                  child: Text(
                    actionLabel,
                    style: TextStyle(color: colors.primary, fontSize: 11),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget requestedCard(Map<String, dynamic> request) {
    final status = request['status']?.toString() ?? 'Pending';
    final canUpdate = status.toLowerCase() == 'pending' ||
        status.toLowerCase() == 'accepted';

    return historyCard(
      request: request,
      status: status,
      caption: 'Your blood request',
      actionLabel: canUpdate ? 'Update Status' : null,
      onAction: () => showRequestStatusDialog(request),
    );
  }

  Widget donatedCard(Map<String, dynamic> donation) {
    final request = donation['request_blood'] is Map
        ? Map<String, dynamic>.from(donation['request_blood'])
        : <String, dynamic>{};
    final status = donation['status']?.toString() ?? 'Accepted';

    return historyCard(
      request: request,
      status: status,
      caption: 'You accepted this blood request',
      actionLabel: status.toLowerCase() == 'accepted' ? 'Cancel' : null,
      onAction: () => showCancelDonationDialog(donation),
    );
  }

  Widget requestList(
      List<Map<String, dynamic>> requests,
      bool isRequested,
      ) {
    return RefreshIndicator(
      onRefresh: loadRequests,
      child: requests.isEmpty
          ? ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 250,
            child: Center(
              child: Text(
                isRequested
                    ? 'You have not created any requests yet.'
                    : 'You have not accepted any requests yet.',
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ),
          ),
        ],
      )
          : ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: requests.length,
        itemBuilder: (context, index) => isRequested
            ? requestedCard(requests[index])
            : donatedCard(requests[index]),
      ),
    );
  }

  // Same dark red header as Request Blood
  Widget header() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_primary, _primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My History',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Your requests and donations.',
                  style: TextStyle(fontSize: 13, color: Color(0xE6FFFFFF)),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: loadRequests,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh, size: 30, color: Colors.white),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: Column(
          children: [
            header(),
            TabBar(
              controller: tabController,
              indicatorColor: colors.primary,
              indicatorWeight: 3,
              labelColor: colors.primary,
              unselectedLabelColor: colors.onSurfaceVariant,
              labelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
              tabs: const [
                Tab(text: 'Requested'),
                Tab(text: 'Donated'),
              ],
            ),
            Expanded(
              child: isLoading
                  ? const Center(
                child: CircularProgressIndicator(color: _primary),
              )
                  : TabBarView(
                controller: tabController,
                children: [
                  requestList(requestedRequests, true),
                  requestList(donatedRequests, false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}