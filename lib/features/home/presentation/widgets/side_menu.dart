import 'package:flutter/material.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';
import 'package:focus_flow_flutter/features/calendar/presentation/screens/calendar_screen.dart';
import 'package:focus_flow_flutter/features/dear_future/presentation/screens/dear_future_screen.dart';
import 'package:focus_flow_flutter/features/journeys/presentation/screens/journeys_screen.dart';

class SideMenu extends StatelessWidget {
  /// Called when the user taps a navigation item that requires closing the drawer first.
  final VoidCallback? onCloseDrawer;

  const SideMenu({super.key, this.onCloseDrawer});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.backgroundLight,
      body: SafeArea(
        child: Container(
          width: 288,
          height: double.infinity,
          padding: const EdgeInsets.only(left: 24, top: 24, right: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo
              Padding(
                padding: const EdgeInsets.only(left: 16, bottom: 40),
                child: Row(
                  children: [
                    Icon(Icons.spa_rounded, color: AppPalette.primary, size: 32),
                    const SizedBox(width: 8),
                    Text(
                      'ZenFocus',
                      style: TextStyle(
                        fontFamily: 'Merriweather',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppPalette.textMain,
                      ),
                    ),
                  ],
                ),
              ),

              // Menu Items
              _buildMenuItem(
                icon: Icons.analytics_rounded,
                title: 'Analytics',
                isActive: false,
                onTap: () {
                  onCloseDrawer?.call();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CalendarScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              _buildMenuItem(
                icon: Icons.check_circle_rounded,
                title: 'My Tasks',
                isActive: true,
              ),
              const SizedBox(height: 8),
              _buildMenuItem(
                icon: Icons.explore_rounded,
                title: 'Journeys',
                isActive: false,
                onTap: () {
                  onCloseDrawer?.call();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const JourneysScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              _buildMenuItem(
                icon: Icons.mail_outline_rounded,
                title: 'Dear Future',
                isActive: false,
                onTap: () {
                  onCloseDrawer?.call();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DearFutureScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              _buildMenuItem(
                icon: Icons.self_improvement_rounded,
                title: 'Meditation',
                isActive: false,
              ),
              const SizedBox(height: 8),
              _buildMenuItem(
                icon: Icons.yard_rounded,
                title: 'Garden',
                isActive: false,
              ),
              const SizedBox(height: 8),
              _buildMenuItem(
                icon: Icons.settings_rounded,
                title: 'Settings',
                isActive: false,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required bool isActive,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: isActive
          ? BoxDecoration(
              color: AppPalette.backgroundLight,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Colors.white,
                  offset: Offset(-5, -5),
                  blurRadius: 10,
                ),
                BoxShadow(
                  color: Color(0xFFD1D9E6), // Neumorphic shadow color
                  offset: Offset(5, 5),
                  blurRadius: 10,
                ),
              ],
            )
          : null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap ?? () {},
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                if (isActive)
                  Container(
                    width: 4,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppPalette.primary,
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(4),
                        bottomRight: Radius.circular(4),
                      ),
                    ),
                  )
                else
                  const SizedBox(width: 4), // Placeholder to align
                  
                const SizedBox(width: 12),
                Icon(
                  icon,
                  color: isActive ? AppPalette.primary : AppPalette.textSub,
                  size: 24,
                ),
                const SizedBox(width: 16),
                Text(
                  title,
                  style: TextStyle(
                    color: isActive ? AppPalette.textMain : AppPalette.textSub,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
