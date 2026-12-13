import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../data/describe.dart';
import '../data/models.dart';
import '../data/scope.dart';
import '../data/store.dart';
import '../theme/app_tokens.dart';
import '../ui/common.dart';
import '../ui/icons.dart';
import 'detail.dart';
import 'tambah.dart';
import 'ubah.dart';

/// Satu entri di linimasa Rencana.
class _Entry {
  _Entry(this.item, this.date, {this.projected = false});
  final Item item;
  final Day? date; // null = tanpa tanggal
  final bool projected; // jadwal rutin berikutnya, belum bisa dicentang
}

class RencanaScreen extends StatefulWidget {
  const RencanaScreen({super.key});
  @override
  State<RencanaScreen> createState() => _RencanaScreenState();
}

class _RencanaScreenState extends State<RencanaScreen> {
  Kind? _filter;

  List<_Entry> _entries(AppStore s) {
    final out = <_Entry>[];
    for (final i in s.items) {
      if (_filter != null && i.kind != _filter) continue;
      if (i.kind == Kind.stok) {
        if (!i.tracking) continue;
        final d = i.planDate ?? i.predicted;
        if (d == null) continue;
        out.add(_Entry(i, s.isDoneToday(i) ? s.today : d));
      } else if (s.isDoneToday(i)) {
        out.add(_Entry(i, s.today));
      } else if (i.kind == Kind.sekali && i.doneAt != null) {
        continue;
      } else {
        out.add(_Entry(i, i.due));
      }
      if (i.kind == Kind.rutin) {
        final t = s.today;
        final until = DateTime(t.year, t.month + 2, 0);
        final mainDate = out.isEmpty ? null : out.last.date;
        for (final d in s.upcoming(i, until)) {
          if (d != mainDate) out.add(_Entry(i, d, projected: true));
        }
      }
    }
    out.sort((a, b) {
      if (a.date == null) return b.date == null ? 0 : 1;
      if (b.date == null) return -1;
      return a.date!.compareTo(b.date!);
    });
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final empty = !s.items.any((i) => i.kind != Kind.stok || (i.tracking && i.predicted != null));
    if (s.items.isEmpty || (empty && _filter == null)) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 52, 20, 120),
        child: vstack(gap: 14, [
          const TopBar(title: 'Rencana belanja', left: SizedBox()),
          EmptyState(
            icon: Ic.list,
            title: 'Belum ada rencana.',
            text: 'Baru ingat mau beli sesuatu? Tulis sekarang, nanti diingatkan.',
            cta: 'Tambah rencana',
            onCta: () => openTambah(context, preset: Kind.sekali),
          ),
        ]),
      );
    }

    final t = s.today;
    final we = s.weekEnd;
    final eom = DateTime(t.year, t.month + 1, 0);
    final nextMonth = DateTime(t.year, t.month + 1, 1);
    final groups = <_G>[
      _G('Terlewat', 'Belum dibeli', AppColors.dangerText, AppColors.accent, AppColors.onAccent,
          (d) => d != null && d.isBefore(t)),
      _G('Minggu ini', rangeText(t, we), AppColors.textPrimary, AppColors.selected,
          AppColors.onSelected, (d) => d != null && !d.isBefore(t) && !d.isAfter(we)),
      _G('Minggu depan', rangeText(addDays(we, 1), addDays(we, 7)), AppColors.textPrimary,
          AppColors.surfaceMuted, AppColors.textPrimary,
          (d) => d != null && d.isAfter(we) && !d.isAfter(addDays(we, 7))),
      _G('Sisa ${bulanPenuh[t.month - 1]}', rangeText(addDays(we, 8), eom), AppColors.textPrimary,
          AppColors.surfaceMuted, AppColors.textPrimary,
          (d) => d != null && d.isAfter(addDays(we, 7)) && !d.isAfter(eom)),
      _G('Bulan depan', bulanPenuh[nextMonth.month - 1], AppColors.textPrimary,
          AppColors.surfaceMuted, AppColors.textPrimary,
          (d) => d != null && d.isAfter(eom) && d.month == nextMonth.month && d.year == nextMonth.year),
      _G('Setelahnya', '', AppColors.textPrimary, AppColors.surfaceMuted, AppColors.textPrimary,
          (d) => d != null && d.isAfter(eom) && !(d.month == nextMonth.month && d.year == nextMonth.year)),
      _G('Tanpa tanggal', 'Rencana "Nanti"', AppColors.textPrimary, AppColors.surfaceMuted,
          AppColors.textPrimary, (d) => d == null),
    ];

    final entries = _entries(s);
    final blocks = <Widget>[];
    for (final g in groups) {
      final its = entries.where((e) => g.test(e.date)).toList();
      if (its.isEmpty) continue;
      blocks.add(_GroupHeader(g: g, count: its.length));
      if (g.title == 'Tanpa tanggal') {
        blocks.add(_DateRow(date: null, entries: its));
      } else {
        // kelompokkan per tanggal
        final byDay = <Day, List<_Entry>>{};
        for (final e in its) {
          byDay.putIfAbsent(e.date!, () => []).add(e);
        }
        for (final k in byDay.keys) {
          blocks.add(_DateRow(date: k, entries: byDay[k]!));
        }
      }
    }

    final filters = <(Kind?, String)>[
      (null, 'Semua'),
      (Kind.stok, 'Kira-kira'),
      (Kind.rutin, 'Rutin'),
      (Kind.sekali, 'Sekali'),
    ];

    return ScreenBody(children: [
      const TopBar(title: 'Semua belanja', left: SizedBox()),
      const Headline('Rencana belanja', 'Per periode, urut tanggal.'),
      SizedBox(
        height: 52,
        child: ListView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          padding: const EdgeInsets.only(top: 2, bottom: 4),
          children: [
            for (final f in filters) ...[
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Tap(
                  onTap: () => setState(() => _filter = f.$1),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                        color: _filter == f.$1 ? AppColors.selected : AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(22)),
                    alignment: Alignment.center,
                    child: Text(f.$2,
                        style: ts(14, 700,
                            color: _filter == f.$1
                                ? AppColors.onSelected
                                : AppColors.textPrimary)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      if (blocks.isEmpty)
        Text('Belum ada yang cocok dengan pilihan ini.',
            style: ts(14, 400, color: AppColors.textSecondary)),
      ...blocks,
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text('Ketuk kartu rencana atau rutin untuk ubah atau hapus.',
            textAlign: TextAlign.center, style: ts(12, 400, color: AppColors.textSecondary)),
      ),
    ]);
  }
}

class _G {
  _G(this.title, this.range, this.color, this.badgeBg, this.badgeFg, this.test);
  final String title;
  final String range;
  final Color color;
  final Color badgeBg;
  final Color badgeFg;
  final bool Function(Day?) test;
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.g, required this.count});
  final _G g;
  final int count;
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.only(bottom: 6),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Flexible(
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(g.title, style: AppTypography.title.copyWith(color: g.color)),
                  if (g.range.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Flexible(
                        child: Text(g.range,
                            overflow: TextOverflow.ellipsis,
                            style: ts(13, 600, color: AppColors.textSecondary))),
                  ],
                ]),
          ),
          Chip12('$count item', bg: g.badgeBg, fg: g.badgeFg),
        ]),
      );
}

class _DateRow extends StatelessWidget {
  const _DateRow({required this.date, required this.entries});
  final Day? date;
  final List<_Entry> entries;
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final late = date != null && date!.isBefore(s.today);
    final isToday = date != null && date == s.today;
    final color = late ? AppColors.dangerText : date == null ? AppColors.textSecondary : AppColors.textPrimary;
    final dow = date == null ? '' : late ? 'Lewat' : isToday ? 'Hari ini' : hariSingkat[date!.weekday % 7];
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(
        width: 48,
        child: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(children: [
            Text(dow, style: ts(12, 700, color: color)),
            Text(date == null ? '–' : '${date!.day}', style: ts(24, 800, color: color, h: 1.1)),
          ]),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Container(
          padding: const EdgeInsets.only(left: 12),
          decoration: const BoxDecoration(
              border: Border(left: BorderSide(color: AppColors.divider, width: 2))),
          child: vstack(gap: 8, [for (final e in entries) _Card(entry: e)]),
        ),
      ),
    ]);
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.entry});
  final _Entry entry;
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final it = entry.item;
    final rak = it.kind == Kind.stok;
    final done = s.isDoneToday(it);
    final d = entry.date;
    final n = d == null ? 0 : diffDays(s.today, d);
    final overdue = d != null && n < 0 && !done;
    final String num;
    final String unit;
    if (done) {
      num = '✓';
      unit = 'selesai';
    } else if (d == null) {
      num = '–';
      unit = 'kapan saja';
    } else if (n < 0) {
      num = '${-n}';
      unit = 'hari lewat';
    } else if (n == 0) {
      num = 'Hari ini';
      unit = '';
    } else {
      num = '$n';
      unit = 'hari lagi';
    }
    final small = n == 0 && !done && d != null;
    final String note;
    if (it.kind == Kind.rutin) {
      note = rutinDesc(it);
    } else if (d == null) {
      note = 'Rencana · nanti';
    } else if (d.month != s.today.month && d.isAfter(s.today) && d.day == 1) {
      note = 'Rencana bulan depan';
    } else {
      note = 'Rencana';
    }
    final pct = s.pctLeft(it);

    return SageCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: vstack(gap: 10, [
        Tap(
          onTap: () {
            if (rak) {
              openDetail(context, it);
            } else {
              showItemSheet(context,
                  name: it.name,
                  info: (it.kind == Kind.rutin ? 'Rutin · ${rutinDesc(it)}' : 'Sekali beli') +
                      (it.due != null ? ' · ${fmtShort(it.due!)}' : ' · tanpa tanggal'),
                  delLabel: it.kind == Kind.rutin ? 'Hapus belanja rutin' : 'Hapus rencana',
                  onEdit: () => openUbah(context, it),
                  onDelete: () => s.remove(it));
            }
          },
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Expanded(
              child: vstack(gap: 4, cross: CrossAxisAlignment.start, [
                Text(it.name,
                    style: ts(16, 800,
                        deco: done ? TextDecoration.lineThrough : null)),
                Row(children: [
                  KindTag(it.kind),
                  const SizedBox(width: 6),
                  Flexible(
                      child: Text(d == null ? 'Tanpa tanggal' : fmtShort(d),
                          style: ts(13, 400, color: AppColors.textSecondary, h: 1.4))),
                ]),
              ]),
            ),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(num,
                  style: ts(small ? 18 : 28, 800,
                      ls: -1, h: 1.1, color: overdue ? AppColors.dangerText : AppColors.textPrimary)),
              if (unit.isNotEmpty)
                Text(unit, style: ts(12, 700, color: AppColors.textSecondary)),
            ]),
          ]),
        ),
        Row(children: [
          if (rak) ...[
            Expanded(child: Gauge(pct, label: 'Sisa kira-kira $pct%')),
            const SizedBox(width: 10),
            Text('sisa ±$pct%', style: ts(12, 700, color: AppColors.textSecondary)),
          ] else
            Expanded(child: Text(note, style: ts(13, 600, color: AppColors.textSecondary))),
          const SizedBox(width: 10),
          if (!entry.projected)
          SmallPill(done ? 'Urungkan' : (rak ? 'Beli hari ini' : 'Sudah beli'),
              bg: done ? const Color(0x00000000) : AppColors.surface,
              fg: done ? AppColors.textSecondary : AppColors.textPrimary,
              onTap: () => done ? s.unbuy(it) : s.buy(it)),
        ]),
      ]),
    );
  }
}
