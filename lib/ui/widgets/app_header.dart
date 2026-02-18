import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../providers/farm_provider.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final farmProvider = Provider.of<FarmProvider>(context);

    return AppBar(
      title: Row(
        children: [
          const Icon(LucideIcons.sprout, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            "AgriAI",
            style: GoogleFonts.inter(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
      backgroundColor: Colors.green[700], // Green 700
      elevation: 0,
      actions: [
        IconButton(
          icon: const Icon(LucideIcons.languages, color: Colors.white),
          tooltip: "Switch Language",
          onPressed: () {
            if (farmProvider.language == 'en') {
              farmProvider.setLanguage('ta');
            } else {
              farmProvider.setLanguage('en');
            }
          },
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
