import 'package:cash_on_board/utils/color_utils.dart';
import 'package:flutter/material.dart';
import '../home/homescreen.dart';
import '../refferal/refferalscreen.dart';
import '../setting/settingscreen.dart';
import '../wallet/walletscreen.dart';
import 'dart:ui';

class BottomBar extends StatefulWidget {
  const BottomBar({Key? key}) : super(key: key);

  @override
  _BottomBarState createState() => _BottomBarState();
}

class _BottomBarState extends State<BottomBar> with AutomaticKeepAliveClientMixin {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    HomeScreen(),
    WalletScreen(),
    ReferralScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return Scaffold(
      backgroundColor: ColorUtils.bgcolor,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
            child: BottomNavigationBar(
              backgroundColor: Colors.white.withOpacity(0.8),
              elevation: 0,
              currentIndex: _currentIndex,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: ColorUtils.primaryBlue,
              unselectedItemColor: ColorUtils.textGrey,
              selectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
              onTap: (index) {
                setState(() => _currentIndex = index);
              },
              items: [
                _buildNavItem(Icons.home, 'Home', 0),
                _buildNavItem(Icons.account_balance_wallet, 'Wallet', 1),
                _buildNavItem(Icons.group, 'Referrals', 2),
                _buildNavItem(Icons.settings, 'Settings', 3),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _currentIndex == index;
    return BottomNavigationBarItem(
      icon: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isSelected ? ColorUtils.Gradientcolor : null,
          color: isSelected ? null : Colors.transparent,
        ),
        child: Icon(
          icon,
          color: isSelected ? Colors.white : ColorUtils.textGrey,
          size: 24,
        ),
      ),
      label: label,
      tooltip: label,
    );
  }

  @override
  bool get wantKeepAlive => true;
}
