import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../data/describe.dart';
import '../data/models.dart';
import '../data/scope.dart';
import '../theme/app_tokens.dart';
import '../ui/common.dart';
import '../ui/icons.dart';
import 'tambah.dart';
import 'ubah.dart';

String _freqWord(Item it) {
  switch (it.freq ?? Freq.mingguan) {
    case Freq.harian:
      return 'harian';
    case Freq.mingguan:
      return 'mingguan';
    case Freq.bulanan:
      return 'bulanan';
    case Freq.custom:
      return 'tiap ${it.n} hari';
  }
}

class RutinScreen extends StatelessWidget {
  const RutinScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final list = s.items.where((i) => i.kind == Kind.rutin).toList()
      ..sort((a, b) => a.due!.compareTo(b.due!));

    if (list.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 52, 20, 120),
        child: vstack(gap: 14, [
          const TopBar(title: 'Belanja rutin', left: SizedBox()),
          EmptyState(
            icon: Ic.repeat,
            title: 'Belum ada belanja rutin.',
            text:
                'Untuk yang dibeli tiap hari, minggu, atau bulan. Contoh: galon tiap Senin, token listrik tiap tanggal 1.',
            cta: 'Tambah belanja rutin',
            onCta: () => openTambah(context, preset: Kind.rutin),
          ),
        ]),
      );
    }

    return ScreenBody(children: [
      const TopBar(title: 'Belanja rutin', left: SizedBox()),
      const Headline('Yang pasti berulang',
          'Contoh: galon tiap Senin, token listrik tiap tanggal 1.'),
      Tap(
        onTap: () => openTambah(context, preset: Kind.rutin),
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          decoration: BoxDecoration(
              color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(26)),
          alignment: Alignment.center,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const AppIcon(Ic.plus, size: 18, stroke: 2.6, color: AppColors.textPrimary),
            const SizedBox(width: 8),
            Text('Tambah belanja rutin', style: ts(15, 800)),
          ]),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: SageCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: vstack([
            for (var i = 0; i < list.length; i++) _Row(item: list[i], last: i == list.length - 1),
          ]),
        ),
      ),
      Text('Ketuk salah satu untuk ubah atau hapus.',
          textAlign: TextAlign.center, style: ts(12, 400, color: AppColors.textSecondary)),
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: vstack(gap: 8, [
          Text('Dua cara hitung', style: AppTypography.title),
          _Para('Hitung dari tanggal beli:',
              ' jadwal 1 Nov, baru dibeli 30 Nov, maka berikutnya 30 Des.'),
          _Para('Tetap di tanggal jadwal:',
              ' jadwal 1 Nov, baru dibeli 30 Nov, berikutnya tetap 1 Des.'),
        ]),
      ),
    ]);
  }
}

class _Para extends StatelessWidget {
  const _Para(this.bold, this.rest);
  final String bold;
  final String rest;
  @override
  Widget build(BuildContext context) => Text.rich(TextSpan(children: [
        TextSpan(text: bold, style: ts(14, 700, h: 1.5)),
        TextSpan(text: rest, style: ts(14, 400, color: AppColors.textSecondary, h: 1.5)),
      ]));
}

class _Row extends StatelessWidget {
  const _Row({required this.item, required this.last});
  final Item item;
  final bool last;
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final due = item.due!;
    final n = diffDays(s.today, due);
    final done = s.isDoneToday(item);
    final String chip;
    Color bg;
    Color fg;
    if (n < 0 && !done) {
      chip = 'Terlewat ${-n} hari';
      bg = AppColors.accent;
      fg = AppColors.onAccent;
    } else if (n == 0 && !done) {
      chip = 'Hari ini';
      bg = AppColors.accentSoft;
      fg = AppColors.onAccentSoft;
    } else {
      chip = fmtDM(due);
      bg = AppColors.surface;
      fg = AppColors.textPrimary;
    }
    return Tap(
      onTap: () => showItemSheet(context,
          name: item.name,
          info: 'Rutin ${_freqWord(item)} · jadwal berikutnya ${fmtShort(due)}',
          delLabel: 'Hapus belanja rutin',
          onEdit: () => openUbah(context, item),
          onDelete: () => s.remove(item)),
      child: Container(
        constraints: const BoxConstraints(minHeight: 68),
        decoration: BoxDecoration(
            border: last ? null : const Border(bottom: BorderSide(color: AppColors.divider))),
        child: Row(children: [
          Expanded(
            child: vstack(gap: 2, cross: CrossAxisAlignment.start, [
              Text(item.name, style: ts(16, 800)),
              Text('${rutinDesc(item)} · ${modeDesc(item.mode)}',
                  style: ts(13, 400, color: AppColors.textSecondary)),
            ]),
          ),
          const SizedBox(width: 10),
          Chip12(chip, bg: bg, fg: fg),
        ]),
      ),
    );
  }
}
