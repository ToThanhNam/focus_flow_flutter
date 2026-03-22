import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';
import 'package:focus_flow_flutter/features/dear_future/domain/entities/letter_entity.dart';
import 'package:focus_flow_flutter/features/dear_future/presentation/screens/letter_detail_screen.dart';
import 'package:focus_flow_flutter/features/dear_future/presentation/widgets/sealed_letter_card.dart';
import 'package:focus_flow_flutter/features/dear_future/presentation/widgets/released_letter_card.dart';

/// Dear Future dashboard — grid archive of sealed & released letters.
class DearFutureScreen extends StatefulWidget {
  const DearFutureScreen({super.key});

  @override
  State<DearFutureScreen> createState() => _DearFutureScreenState();
}

class _DearFutureScreenState extends State<DearFutureScreen> {
  List<LetterEntity> _letters = [];

  @override
  void initState() {
    super.initState();
    _letters = LetterEntity.mockLetters();
  }

  void _openCompose() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LetterDetailScreen(
          onSave: (letter) {
            setState(() => _letters.insert(0, letter));
          },
        ),
      ),
    );
  }

  void _openDetail(LetterEntity letter) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LetterDetailScreen(letter: letter),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ─── Background ──────────────────────────────────
          Positioned.fill(
            child: Image.asset(
              'assets/images/dear_future_bg.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(color: Colors.white.withOpacity(0.2)),
          ),

          // ─── Content ────────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                // Standard header — matching Journey Garden
                ClipRRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.4),
                        border: Border(
                          bottom: BorderSide(
                            color: Colors.white.withOpacity(0.3),
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppPalette.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.arrow_back,
                                color: AppPalette.primary,
                                size: 22,
                              ),
                            ),
                          ),
                          Text(
                            'Dear Future',
                            style: GoogleFonts.inter(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF0F172A),
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(width: 40),
                        ],
                      ),
                    ),
                  ),
                ),

                // Subtitle
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                  child: Text(
                    'WHAT YOU WANT TO TALK WITH YOUR FUTURE ?',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF2D5A27),
                      letterSpacing: 3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                // Card grid
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: GridView.builder(
                      padding: const EdgeInsets.only(bottom: 80),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 3 / 4,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: _letters.length,
                      itemBuilder: (context, index) {
                        final letter = _letters[index];
                        if (letter.isReleased) {
                          return ReleasedLetterCard(
                            letter: letter,
                            onTap: () => _openDetail(letter),
                          );
                        }
                        return SealedLetterCard(letter: letter);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ─── FAB ────────────────────────────────────────
          Positioned(
            bottom: 32,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                onTap: _openCompose,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF2D5A27),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2D5A27).withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 28),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
