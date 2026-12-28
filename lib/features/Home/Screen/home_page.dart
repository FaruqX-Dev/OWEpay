import 'package:flutter/material.dart';
import 'package:owe_pay/features/Home/dashboardpage.dart';
import 'package:owe_pay/features/Tracker/presentation/screens/people_page.dart';
import 'package:owe_pay/features/navigation/widgets/nav_shell.dart';
import 'package:owe_pay/features/reports/screens/reports_page.dart';
import 'package:owe_pay/features/settings/screens/settings_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => const NavShell(
    pages: [DashboardPage(), PeoplePage(), ReportsPage(), SettingsPage()],
  );
}
