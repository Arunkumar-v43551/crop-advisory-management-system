import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../providers/farm_provider.dart';
import 'widgets/app_header.dart';
import 'widgets/input_form.dart';
import 'widgets/results_dashboard.dart';
import 'widgets/chat_overlay.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final farmProvider = Provider.of<FarmProvider>(context);

    return Scaffold(
      backgroundColor: Colors.green[50], // Very light green background
      appBar: const AppHeader(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Input Form Section
            InputForm(
              onGenerate: (data) {
                farmProvider.updateFarmData(data);
                farmProvider.generateInsights();
              },
            ),

            const SizedBox(height: 24),

            // Results Section (Only visible when data exists)
            // The ResultsDashboard widget handles the null check internally
            // but we can also do it here directly for clarity or
            // if we want to show a "placeholder" state.
            // Current input_form design implies we just show results below.
            const ResultsDashboard(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: const ChatOverlay(),
            ),
          );
        },
        backgroundColor: Colors.green[700], // Dark primary green
        child: const Icon(LucideIcons.messageCircle, color: Colors.white),
      ),
    );
  }
}
