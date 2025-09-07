import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';


class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {

  Future<void> _launchPartnerApp() async {
    final Uri url = Uri.parse('https://play.google.com/store/apps/details?id=com.grofers.customerapp');

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication); // Recommended
    } else {
      throw 'Could not launch $url';
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        toolbarHeight: 80,
        backgroundColor: Colors.white,
        elevation: 6,
        shadowColor: Colors.black,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Hello, Customer',
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.black, fontSize: 20),
            ),
            SizedBox(height: 2),
            Text(
              '+91 7814335905',
              style: TextStyle(color: Colors.grey, fontSize: 15),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),

            // 🔴 Quick Access Section with custom icons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey[400]!, width: 1),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildQuickAccessTile('Order History', 'assets/icons/order_history.png', () {
                      Navigator.pushNamed(context, '/orderHistory');
                    }),
                    _buildQuickAccessTile('My Vehicles', 'assets/icons/my_vehicle.png', () {
                      Navigator.pushNamed(context, '/myVehicles');
                    }),
                    _buildQuickAccessTile('Help & Support', 'assets/icons/help_support.png', () {
                      Navigator.pushNamed(context, '/helpSupport');
                    }),

                  ],
                ),
              ),
            ),


            const SizedBox(height: 30),

            //  GoApp Money Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                color: Colors.yellow[50],
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.yellow,
                    child: Text('G',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
                  ),
                  title: const Text('Vaahan Suraksha App Money'),
                  subtitle: const Text('₹ 1,500'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),

                  /// 🔴 Add your navigation here
                  onTap: () {
                    Navigator.pushNamed(context, '/vaahanMoney');
                  },
                ),
              ),
            ),


            const SizedBox(height: 10),

            // 🔴 Our Premium Plan Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                color: Colors.purple[50],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 6,
                shadowColor: Colors.black87,
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.purple,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.stars, color: Colors.white),
                  ),
                  title: const Text(
                    'Choose Our Premium Plan',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'Get Free Roadside Assistance and Big Savings',
                    style: TextStyle(fontSize: 13),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.pushNamed(context, '/premiumPlan'); // 🔁 Update route if needed
                  },
                ),
              ),
            ),


            const SizedBox(height: 30),

            // 🔴 Profile Options Container
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey[400]!, width: 1),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    _buildOptionTile(Icons.person, 'Profile', 'Incomplete', () {
                      Navigator.pushNamed(context, '/profile');
                    }),
                    _buildOptionTile(Icons.settings, 'Set Preferences', null, () {
                      Navigator.pushNamed(context, '/setPreferences');
                    }),
                    _buildOptionTile(Icons.card_giftcard, 'Refer and Earn', null, () {
                      Navigator.pushNamed(context, '/referAndEarn');
                    }),
                    _buildOptionTile(Icons.handshake, 'Register as Partner', null, () {
                      _launchPartnerApp();
                    }),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // 🔴 Logout Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton.icon(
                onPressed: () {

                  // TODO: add logout logic
                },
                icon: const Icon(Icons.logout, color: Colors.white),
                label: const Text('Logout', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  elevation: 6,
                  shadowColor: Colors.black,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // 🔴 Bottom Links
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Text('Privacy Policy'),
                SizedBox(width: 15),
                Text('•'),
                SizedBox(width: 15),
                Text('v1.0.0'),
              ],
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  /// 🔴 Helper Widget for Quick Access Tiles with custom image
  Widget _buildQuickAccessTile(String label, String assetPath, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: Colors.white,
            child: Image.asset(assetPath, height: 40, width: 40),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 15)),
        ],
      ),
    );
  }


  /// 🔴 Helper Widget for Options List
  Widget _buildOptionTile(IconData icon, String title, String? trailingText, VoidCallback onTap) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: Icon(icon, color: Colors.red),
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            Text(trailingText, style: const TextStyle(color: Colors.grey)),
          const Icon(Icons.arrow_forward_ios, size: 16),
        ],
      ),
      onTap: onTap,
    );
  }

}
