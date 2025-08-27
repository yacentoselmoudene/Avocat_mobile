import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

class navBar extends StatelessWidget {
  final Widget child;
  final int currentIndex;

  const navBar({
    Key? key,
    required this.child,
    required this.currentIndex,
  }) : super(key: key);

  void _onTabTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/dashboard');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/affaires');
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/factures');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/calendrier');
        break;
      case 4:
        Navigator.pushReplacementNamed(context, '/messages');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      body: child,
      bottomNavigationBar: SafeArea(
        bottom: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BottomNavigationBar(
                type: BottomNavigationBarType.fixed,
                backgroundColor: Colors.white,
                elevation: 0,
                currentIndex: currentIndex,
                selectedItemColor: Colors.blue[700],
                unselectedItemColor: Colors.grey[600],
                items: [
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.dashboard),
                    label: AppLocalizations.of(context)!.navHome,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.folder),
                    label: AppLocalizations.of(context)!.navAffaires,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.receipt_long),
                    label: AppLocalizations.of(context)!.navFactures,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.calendar_today),
                    label: AppLocalizations.of(context)!.navCalendrier,
                  ),
                ],
                onTap: (index) => _onTabTapped(context, index),
              ),
            ),
          ),
        ),
      ),
    );
  }
} 