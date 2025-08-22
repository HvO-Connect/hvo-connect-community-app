import 'package:flutter/material.dart';
import 'package:app/pages/home_page.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'notifier/navbar_notifier.dart';
import 'options_menu.dart';

class NavBar extends StatelessWidget {
  const NavBar({
    super.key,
    this.fabLocation = FloatingActionButtonLocation.endDocked,
    this.shape = const CircularNotchedRectangle(),
  });

  final FloatingActionButtonLocation fabLocation;
  final NotchedShape? shape;

  static const List<FloatingActionButtonLocation> centerLocations = [
    FloatingActionButtonLocation.centerDocked,
    FloatingActionButtonLocation.centerFloat,
  ];

  void onDestinationSelected(BuildContext context, int index, BottomNavNotifier navNotifier) {
    navNotifier.setIndex(index);

    void pushWithoutAnimation(Widget page) {
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        transitionsBuilder: (_, __, ___, child) => child,
      ));
    }

    switch (index) {
      case 0:
        pushWithoutAnimation(const HomePage());
        break;
      case 1:
        MoreOptionsMenu.show(context);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final navNotifier = context.watch<BottomNavNotifier>();
    final selectedIndex = navNotifier.currentIndex;
        return BottomAppBar(
      shape: shape,
      color: Theme.of(context).colorScheme.surface,
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 40),
        child: NavigationBar(
          selectedIndex: selectedIndex.clamp(0, 1),
          onDestinationSelected: (index) {
            onDestinationSelected(context, index, navNotifier);
          },
          elevation: 0,
          backgroundColor: Colors.transparent,
          indicatorColor: Theme.of(context).colorScheme.primary,
          indicatorShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.description_outlined, size: 30),
              selectedIcon: const Icon(Icons.description, size: 30),
              label: AppLocalizations.of(context)!.navBarItemHome,
            ),
            NavigationDestination(
              icon: Icon(Icons.more_horiz, size: 30),
              selectedIcon: Icon(Icons.more_vert_sharp, size: 30),
              label: AppLocalizations.of(context)!.settingsButton,
            ),
          ],
        ),
      ),
    );
  }
}
