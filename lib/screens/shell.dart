import 'package:material_ui/material_ui.dart';

import '../data/scope.dart';
import '../theme/app_tokens.dart';
import '../ui/common.dart';
import '../ui/icons.dart';
import 'beranda.dart';
import 'rak.dart';
import 'rencana.dart';
import 'rutin.dart';
import 'tambah.dart';

/// Bingkai dengan navigasi bawah: Beranda, Rencana, +, Rak, Rutin.
class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  static const _tabs = <Widget>[
    BerandaScreen(),
    RencanaScreen(),
    RakScreen(),
    RutinScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return ShellScope(
      goTab: (i) => setState(() => _tab = i),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(fit: StackFit.expand, children: [
          Positioned.fill(
            child: Stack(fit: StackFit.expand, children: [
              for (var i = 0; i < _tabs.length; i++)
                Offstage(
                  offstage: i != _tab,
                  child: TickerMode(enabled: i == _tab, child: _tabs[i]),
                ),
            ]),
          ),
          ToastBar(store: store),
          Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _NavBar(
                  tab: _tab,
                  onTab: (i) => setState(() => _tab = i),
                  onAdd: () => openTambah(context))),
        ]),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.tab, required this.onTab, required this.onAdd});
  final int tab;
  final void Function(int) onTab;
  final VoidCallback onAdd;

  Widget _item(int i, String label, String icon) {
    final on = tab == i;
    final color = on ? AppColors.textPrimary : AppColors.textSecondary;
    return Semantics(
      selected: on,
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTab(i),
        child: SizedBox(
          width: AppSize.navItemWidth,
          height: AppSize.navItemHeight,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: AppSize.navIndicatorWidth,
              height: AppSize.navIndicatorHeight,
              decoration: BoxDecoration(
                  color: on ? AppColors.surfaceMuted : const Color(0x00000000),
                  borderRadius: BorderRadius.circular(14)),
              alignment: Alignment.center,
              child: AppIcon(icon, color: color),
            ),
            const SizedBox(height: 3),
            Text(label,
                style: AppTypography.navLabel.copyWith(
                    color: color, fontWeight: on ? FontWeight.w800 : FontWeight.w600)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
        height: AppSize.bottomNavHeight,
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 14),
        decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border))),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _item(0, 'Beranda', Ic.home),
          _item(1, 'Rencana', Ic.list),
          Tap(
            label: 'Catat pembelian',
            onTap: onAdd,
            child: Container(
              width: AppSize.fab,
              height: AppSize.fab,
              decoration:
                  const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: const AppIcon(Ic.plus, size: 24, stroke: 2.6, color: AppColors.onAccent),
            ),
          ),
          _item(2, 'Rak', Ic.grid),
          _item(3, 'Rutin', Ic.repeat),
        ]),
      );
}
