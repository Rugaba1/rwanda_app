import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/language_service.dart';
import '../services/traffic_notification_service.dart';

class IgazetiScreen extends StatefulWidget {
  const IgazetiScreen({super.key});

  @override
  State<IgazetiScreen> createState() => _IgazetiScreenState();
}

class _IgazetiScreenState extends State<IgazetiScreen> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, languageService, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('IGAZETI - Traffic Laws'),
            backgroundColor: const Color(0xFF7B2CBF),
            foregroundColor: Colors.white,
            bottom: TabBar(
              controller: _tabController,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              indicatorColor: Colors.white,
              tabs: const [
                Tab(text: 'Laws', icon: Icon(Icons.gavel)),
                Tab(text: 'Fines', icon: Icon(Icons.money_off)),
                Tab(text: 'Signs', icon: Icon(Icons.warning)),
                Tab(text: 'Updates', icon: Icon(Icons.update)),
              ],
            ),
          ),
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.purple.shade100,
                  Colors.white,
                ],
              ),
            ),
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTrafficLawsTab(),
                _buildFinesTab(),
                _buildTrafficSignsTab(),
                _buildUpdatesTab(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTrafficLawsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader('Rwanda Traffic and Road Safety Law'),
        _buildLawCard(
          'Law No. 30/2021',
          'Traffic and Road Safety Law',
          'This law governs traffic and road safety in Rwanda, establishing rules for drivers, passengers, and pedestrians.',
          Icons.book,
          Colors.blue,
          [
            'All drivers must possess a valid driving license',
            'Speed limits must be observed at all times',
            'Seat belts are mandatory for all occupants',
            'Use of mobile phones while driving is prohibited',
            'Drunk driving is strictly forbidden',
          ],
        ),
        const SizedBox(height: 16),
        _buildLawCard(
          'Chapter III - Traffic Rules',
          'General Traffic Regulations',
          'Basic rules that all road users must follow for safe transportation.',
          Icons.traffic,
          Colors.green,
          [
            'Keep to the right side of the road',
            'Overtake only when safe and legal',
            'Give way to emergency vehicles',
            'Stop at red lights and stop signs',
            'Yield to pedestrians at crossings',
          ],
        ),
        const SizedBox(height: 16),
        _buildLawCard(
          'Chapter IV - Vehicle Standards',
          'Vehicle Safety Requirements',
          'Technical standards and safety requirements for all vehicles.',
          Icons.car_repair,
          Colors.orange,
          [
            'Vehicles must pass annual technical inspection',
            'Proper lighting systems required',
            'Functional brakes and steering mandatory',
            'Valid insurance coverage required',
            'Registration documents must be current',
          ],
        ),
        const SizedBox(height: 16),
        _buildOfficialLinkCard(),
      ],
    );
  }

  Widget _buildFinesTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader('Traffic Violation Fines (2024)'),
        _buildFineCard('Speeding', '10,000 - 50,000 RWF', 'Depends on speed exceeded', Icons.speed, Colors.red),
        _buildFineCard('Drunk Driving', '100,000 RWF + License Suspension', '6-12 months suspension', Icons.local_drink, Colors.red),
        _buildFineCard('No Seat Belt', '5,000 RWF', 'Driver and passengers', Icons.security, Colors.orange),
        _buildFineCard('Mobile Phone Use', '15,000 RWF', 'While driving', Icons.phone_android, Colors.orange),
        _buildFineCard('No License', '20,000 RWF', 'Driving without license', Icons.assignment, Colors.red),
        _buildFineCard('Red Light Violation', '10,000 RWF', 'Running red lights', Icons.traffic, Colors.red),
        _buildFineCard('Illegal Parking', '5,000 RWF', 'Unauthorized parking', Icons.local_parking, Colors.yellow),
        _buildFineCard('No Insurance', '25,000 RWF', 'Driving without insurance', Icons.shield, Colors.red),
        _buildFineCard('Overloading', '15,000 - 30,000 RWF', 'Exceeding weight limits', Icons.fitness_center, Colors.orange),
        _buildFineCard('Reckless Driving', '50,000 RWF + License Suspension', 'Dangerous driving behavior', Icons.warning, Colors.red),
        const SizedBox(height: 16),
        _buildPaymentInfoCard(),
      ],
    );
  }

  Widget _buildTrafficSignsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader('Common Traffic Signs in Rwanda'),
        _buildSignCategoryCard('Warning Signs', 'Yellow triangular signs that warn of hazards ahead', [
          'Sharp curve ahead',
          'School zone',
          'Pedestrian crossing',
          'Road works',
          'Animal crossing',
        ], Icons.warning, Colors.yellow),
        const SizedBox(height: 16),
        _buildSignCategoryCard('Prohibitory Signs', 'Red circular signs that prohibit certain actions', [
          'No entry',
          'No parking',
          'No overtaking',
          'Speed limit',
          'No motorcycles',
        ], Icons.block, Colors.red),
        const SizedBox(height: 16),
        _buildSignCategoryCard('Mandatory Signs', 'Blue circular signs showing what you must do', [
          'Compulsory roundabout',
          'Keep right',
          'Minimum speed',
          'Compulsory cycle lane',
          'Head lights on',
        ], Icons.circle, Colors.blue),
        const SizedBox(height: 16),
        _buildSignCategoryCard('Information Signs', 'Green/blue rectangular signs providing information', [
          'Hospital',
          'Fuel station',
          'Rest area',
          'Tourist information',
          'Emergency phone',
        ], Icons.info, Colors.green),
      ],
    );
  }

  Widget _buildUpdatesTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader('Latest Traffic Law Updates'),
        _buildUpdateCard(
          'New Speed Cameras Installed',
          'December 2024',
          'Additional speed cameras have been installed on major highways to improve road safety.',
          Icons.camera_alt,
          Colors.blue,
          isNew: true,
        ),
        _buildUpdateCard(
          'Digital Driver\'s License',
          'November 2024',
          'Rwanda introduces digital driver\'s licenses accessible through mobile app.',
          Icons.smartphone,
          Colors.green,
          isNew: true,
        ),
        _buildUpdateCard(
          'Updated Motorcycle Regulations',
          'October 2024',
          'New safety requirements for motorcycle riders including mandatory protective gear.',
          Icons.motorcycle,
          Colors.orange,
        ),
        _buildUpdateCard(
          'E-Payment for Traffic Fines',
          'September 2024',
          'All traffic fines can now be paid electronically through mobile money and banks.',
          Icons.payment,
          Colors.purple,
        ),
        _buildUpdateCard(
          'Road Safety Campaign',
          'August 2024',
          'National road safety awareness campaign launched across all provinces.',
          Icons.campaign,
          Colors.indigo,
        ),
        const SizedBox(height: 16),
        _buildSubscribeCard(),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF7B2CBF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildLawCard(String title, String subtitle, String description, IconData icon, Color color, List<String> points) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(subtitle),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  description,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Key Points:',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                ...points.map((point) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: color, size: 16),
                      const SizedBox(width: 8),
                      Expanded(child: Text(point)),
                    ],
                  ),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFineCard(String violation, String fine, String notes, IconData icon, Color color) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          violation,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(notes),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              fine,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignCategoryCard(String title, String description, List<String> signs, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(description),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: signs.map((sign) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.traffic, color: color, size: 20),
                    const SizedBox(width: 12),
                    Expanded(child: Text(sign)),
                  ],
                ),
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpdateCard(String title, String date, String description, IconData icon, Color color, {bool isNew = false}) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Stack(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.2),
              child: Icon(icon, color: color),
            ),
            if (isNew)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (isNew)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'NEW',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              date,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(description),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  Widget _buildOfficialLinkCard() {
    return Card(
      elevation: 4,
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.link, color: Colors.blue, size: 32),
            const SizedBox(height: 8),
            const Text(
              'Official Rwanda Traffic Laws',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Access the complete official traffic law documents from the Government of Rwanda.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _launchOfficialSite(),
              icon: const Icon(Icons.open_in_browser),
              label: const Text('View Official Document'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentInfoCard() {
    return Card(
      elevation: 4,
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.payment, color: Colors.green, size: 32),
            const SizedBox(height: 8),
            const Text(
              'How to Pay Traffic Fines',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pay your traffic fines through:',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            Column(
              children: [
                _buildPaymentMethod('Mobile Money (MTN, Airtel)', Icons.phone_android),
                _buildPaymentMethod('Bank Transfer', Icons.account_balance),
                _buildPaymentMethod('RRA Offices', Icons.location_on),
                _buildPaymentMethod('Online Portal', Icons.computer),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _showPaymentInfo(),
              icon: const Icon(Icons.info),
              label: const Text('Payment Guide'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethod(String method, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.green, size: 20),
          const SizedBox(width: 12),
          Text(method),
        ],
      ),
    );
  }

  Widget _buildSubscribeCard() {
    return Card(
      elevation: 4,
      color: Colors.orange.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.notifications_active, color: Colors.orange, size: 32),
            const SizedBox(height: 8),
            const Text(
              'Get Law Updates',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Subscribe to receive notifications about new traffic law updates and changes.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _subscribeToUpdates(),
              icon: const Icon(Icons.notification_add),
              label: const Text('Subscribe to Updates'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchOfficialSite() async {
    const url = 'https://www.rura.rw/index.php?id=traffic-and-transport';
    try {
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      } else {
        _showMessage('Could not open the official website. Please visit rura.rw manually.');
      }
    } catch (e) {
      _showMessage('Error opening website: Please check your internet connection.');
    }
  }

  void _showPaymentInfo() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Payment Information'),
          content: const SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('To pay traffic fines:'),
                SizedBox(height: 12),
                Text('1. Mobile Money:'),
                Text('   • Dial *182# (MTN) or *500# (Airtel)'),
                Text('   • Follow prompts for government payments'),
                SizedBox(height: 8),
                Text('2. Bank Transfer:'),
                Text('   • Account: RRA Collections'),
                Text('   • Include your fine reference number'),
                SizedBox(height: 8),
                Text('3. RRA Offices:'),
                Text('   • Visit any RRA office nationwide'),
                Text('   • Pay in cash or by card'),
                SizedBox(height: 8),
                Text('4. Online Portal:'),
                Text('   • Visit www.rra.gov.rw'),
                Text('   • Use online payment system'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _subscribeToUpdates() async {
    final notificationService = context.read<TrafficNotificationService>();
    
    await notificationService.showLocalNotification(
      title: 'Subscribed to Updates!',
      body: 'You will receive notifications about new traffic law updates and changes.',
      payload: 'law_updates_subscription',
    );

    _showMessage('Successfully subscribed to traffic law updates!');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}