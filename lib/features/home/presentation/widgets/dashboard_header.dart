import 'package:flutter/material.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';

class DashboardHeader extends StatelessWidget {
  final VoidCallback? onMenuPressed;
  
  const DashboardHeader({super.key, this.onMenuPressed});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Menu Button (New)
        if (onMenuPressed != null)
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: IconButton(
            onPressed: onMenuPressed,
            icon: const Icon(Icons.menu_rounded),
            color: AppPalette.textMain, 
            iconSize: 28,
            style: IconButton.styleFrom(
              backgroundColor: Colors.transparent, 
              padding: EdgeInsets.zero
            ),
          ),
        ),
          
        Expanded(
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppPalette.textMain,
                  height: 1.2,
                  fontFamily: 'Inter', // Ensuring correct font family if set
                ),
                children: [
                  TextSpan(text: 'Ready to focus,\n'),
                  TextSpan(text: 'Nam?'),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '"The secret of getting ahead is getting started."',
              style: TextStyle(
                color: AppPalette.textSub,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        ),
        
        // Actions
        Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: IconButton(
                onPressed: () {},
                icon: const Icon(Icons.notifications_none_rounded),
                color: AppPalette.textSub,
                iconSize: 24,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                  ),
                ],
                image: const DecorationImage(
                  image: NetworkImage(
                      'https://lh3.googleusercontent.com/aida-public/AB6AXuB5VmmAXv48rqmnCJfbRC01Lm9jbqDp5sVobVHgwtngD-ghmobmBvPnjBOkrgzg8iEe6nTEM3UFldcqhsfsB14xE_8Z09c6eQbCrQ7qDKEb5vh4xWuhetqWTMlrIcUzu0oMaRHJIQCI1J_c5IVhwEOutP394hL6KS2pyPEd74CKugQlGFInl4RW_FSj2JF-nlWkEBcbWftbjMOoCSRtmNOaNM-2bP-eN5sWmiw4mXwx0svWNm-MOzIG8waTsGlTLtdwun-ofoGpMMOt'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
