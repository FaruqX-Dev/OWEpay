import 'package:flutter/material.dart';
import 'package:owe_pay/features/navigation/nav_items.dart';

/// Bottom nav on phones, sidebar from 800 px up.
class NavShell extends StatefulWidget {
  const NavShell({super.key, required this.pages});
  final List<Widget> pages; // same order as navItems

  @override
  State<NavShell> createState() => _NavShellState();
}

class _NavShellState extends State<NavShell> {
  int index = 0;

  void _go(int i) => setState(() => index = i);

  @override
  Widget build(BuildContext context) {
    final child = IndexedStack(index: index, children: widget.pages);
    final wide = MediaQuery.sizeOf(context).width >= 800;
    return Scaffold(
      body: wide
          ? Row(
              children: [
                NavigationRail(
                  extended: true,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Image.asset(
                      'assets/images/owepay_logo.png',
                      height: 48,
                      fit: BoxFit.contain,
                      semanticLabel: 'OwePay',
                    ),
                  ),
                  selectedIndex: index,
                  onDestinationSelected: _go,
                  destinations: [
                    for (final n in navItems)
                      NavigationRailDestination(
                        icon: Icon(n.icon),
                        label: Text(n.label),
                      ),
                  ],
                ),
                Expanded(child: child),
              ],
            )
          : child,
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: index,
              onDestinationSelected: _go,
              destinations: [
                for (final n in navItems)
                  NavigationDestination(icon: Icon(n.icon), label: n.label),
              ],
            ),
    );
  }
}
