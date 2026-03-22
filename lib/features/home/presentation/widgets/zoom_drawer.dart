import 'package:flutter/material.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';
import 'package:focus_flow_flutter/features/home/presentation/widgets/side_menu.dart';
import 'package:focus_flow_flutter/features/home/presentation/screens/home_screen.dart';

class ZoomDrawer extends StatefulWidget {
  const ZoomDrawer({super.key});

  @override
  State<ZoomDrawer> createState() => _ZoomDrawerState();
}

class _ZoomDrawerState extends State<ZoomDrawer> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _radiusAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));

    _scaleAnimation = Tween<double>(begin: 1, end: 0.85).animate(CurvedAnimation(
        parent: _animationController, curve: Curves.fastOutSlowIn));

    _slideAnimation = Tween<double>(begin: 0, end: 220).animate(CurvedAnimation(
        parent: _animationController, curve: Curves.fastOutSlowIn)); // Slide amount
    
    _radiusAnimation = Tween<double>(begin: 0, end: 48).animate(CurvedAnimation(
        parent: _animationController, curve: Curves.fastOutSlowIn));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void toggleDrawer() {
    if (_animationController.isDismissed) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.backgroundLight,
      body: Stack(
        children: [
          // Background / Menu Layer
          SideMenu(onCloseDrawer: toggleDrawer),
          
          // Main Screen Layer
          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Transform(
                alignment: Alignment.centerLeft,
                transform: Matrix4.identity()
                  ..translate(_slideAnimation.value)
                  ..scale(_scaleAnimation.value),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(_radiusAnimation.value),
                  child: Stack(
                    children: [
                      // The actual HomeScreen
                      HomeScreen(
                        onMenuPressed: toggleDrawer,
                      ),
                      
                      // Overlay to darken screen when menu is open and capture taps to close
                      if (_animationController.value > 0)
                        GestureDetector(
                          onTap: toggleDrawer,
                          child: Container(
                            color: Colors.black.withValues(alpha: _animationController.value * 0.1),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
