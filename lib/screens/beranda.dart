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

/// Barang rutin atau sekali yang jatuh tempo hari ini, terlewat, atau baru dicentang hari ini.
List<Item> todayItems(AppStore s) {
  final t = s.today;
  bool pending(Item i) =>
      !s.isDoneToday(i) && i.due != null && !i.due!.isAfter(t);
  final list = s.items
      .where((i) => i.kind != Kind.stok && (pending(i) || s.isDoneToday(i)))
      .toList();
  Day key(Item i) => s.isDoneToday(i) ? t : i.due!;
  list.sort((a, b) => key(a).compareTo(key(b)));
  return list;
}

class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final go = ShellScope.of(context).goTab;
    final date = Text(fmtLong(s.today),
        style: AppTypography.label.copyWith(color: AppColors.textSecondary));

    if (s.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 52, 20, 120),
        child: vstack(gap: 14, [
          TopBar(title: null, left: date, right: const SizedBox()),
          EmptyState(
            icon: Ic.bag,
            title: 'Belum ada',
            title2: 'yang dicatat.',
            text: 'Catat barang yang baru dibeli, nanti aku kira-kira kapan habisnya.',
            cta: 'Catat pembelian pertama',
            onCta: () => openTambah(context),
            note:
                'Contoh: Gas LPG, galon air, beras. Setelah 2 kali catat, perkiraan habis muncul di sini.',
          ),
        ]),
      );
    }

    final today = todayItems(s);
    final left = today.where((i) => !s.isDoneToday(i)).length;
    final urgent = _urgent(s);
    final offer = s.offer;

    return ScreenBody(children: [
      TopBar(
        left: date,
        right: _Bell(),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Headline(
          left == 0 && today.isNotEmpty || today.isEmpty
              ? 'Hari ini beres'
              : '$left hal untuk hari ini',
          left == 0 || today.isEmpty
              ? 'Tinggal pantau yang segera habis.'
              : 'Yang terlewat paling atas.',
        ),
      ),
      if (today.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: SageCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: vstack([
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Hari ini', style: AppTypography.title),
                      Text('rutin & sekali beli',
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                    ]),
              ),
              for (final i in today) _TodayRow(item: i),
            ]),
          ),
        ),
      if (offer != null) _Offer(name: offer.name, last: offer.last, prev: offer.prev),
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text.rich(TextSpan(children: [
            TextSpan(text: 'Segera ', style: AppTypography.title),
            TextSpan(
                text: '· 7 hari ke depan',
                style: ts(14, 600, color: AppColors.textSecondary)),
          ])),
          Tap(
            onTap: () => go(1),
            child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.center,
                child: Text('Lihat semua', style: AppTypography.labelStrong)),
          ),
        ]),
      ),
      Transform.translate(
        offset: const Offset(0, -6),
        child: vstack(gap: 10, [
          if (urgent.isEmpty)
            Text('Belum ada yang perlu dibeli dalam 7 hari.',
                style: ts(14, 400, color: AppColors.textSecondary))
          else
            for (final u in urgent) _UrgentCard(item: u.$1, at: u.$2),
        ]),
      ),
    ]);
  }

  /// Barang yang perlu dibeli dalam 7 hari ke depan, plus yang baru dicatat.
  List<(Item, Day)> _urgent(AppStore s) {
    final t = s.today;
    final out = <(Item, Day)>[];
    for (final i in s.items) {
      if (i.kind == Kind.stok) {
        if (!i.tracking || i.predicted == null) continue;
        final d = s.daysLeft(i)!;
        if (d <= 7 || s.justDone.contains(i.id)) out.add((i, i.predicted!));
      } else if (i.due != null) {
        final d = diffDays(t, i.due!);
        if ((d >= 1 && d <= 7 && !s.isDoneToday(i)) || s.justDone.contains(i.id)) {
          out.add((i, i.due!));
        }
      }
      // Jadwal rutin berikutnya yang jatuh dalam 7 hari (selain yang sudah masuk di atas).
      if (i.kind == Kind.rutin) {
        for (final d in s.upcoming(i, addDays(t, 7))) {
          if (!out.any((e) => e.$1 == i && e.$2 == d)) out.add((i, d));
        }
      }
    }
    out.sort((a, b) => diffDays(t, a.$2).clamp(0, 99).compareTo(diffDays(t, b.$2).clamp(0, 99)));
    return out;
  }
}

class _Bell extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Stack(clipBehavior: Clip.none, children: [
        RoundButton(
          label: 'Notifikasi',
          onTap: () {},
          child: const AppIcon(Ic.bell, color: AppColors.textPrimary),
        ),
        Positioned(
          top: 9,
          right: 10,
          child: Container(
            width: AppSize.badgeDot,
            height: AppSize.badgeDot,
            decoration: BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surfaceMuted, width: 2)),
          ),
        ),
      ]);
}

class _TodayRow extends StatelessWidget {
  const _TodayRow({required this.item});
  final Item item;

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final done = s.isDoneToday(item);
    final late = !done && item.due != null && item.due!.isBefore(s.today);
    final overdueBy = late ? diffDays(item.due!, s.today) : 0;
    final String sub;
    if (done) {
      sub = 'Selesai hari ini';
    } else if (item.kind == Kind.rutin) {
      sub = rutinDesc(item);
    } else {
      final dd = diffDays(item.due!, s.today);
      sub = dd == 0 ? 'Rencana hari ini' : dd == 1 ? 'Rencana kemarin' : 'Rencana ${fmtShort(item.due!)}';
    }
    final chip = done ? 'Selesai' : late ? 'Terlewat $overdueBy hari' : 'Hari ini';
    final chipBg = done ? AppColors.surface : late ? AppColors.accent : AppColors.accentSoft;
    final chipFg = done ? AppColors.textSecondary : late ? AppColors.onAccent : AppColors.onAccentSoft;

    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.divider))),
      child: Row(children: [
        Tap(
          label: (done ? 'Batal tandai ' : 'Tandai sudah dibeli: ') + item.name,
          onTap: () => done ? s.unbuy(item) : s.buy(item),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: done ? AppColors.selected : AppColors.surface, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: AppIcon(Ic.check,
                size: 16, stroke: 3, color: done ? AppColors.onSelected : AppColors.divider),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Tap(
            onTap: () => ShellScope.of(context).goTab(item.kind == Kind.rutin ? 3 : 1),
            child: vstack(gap: 2, cross: CrossAxisAlignment.start, [
              Text(item.name,
                  style: AppTypography.bodyStrong.copyWith(
                      decoration: done ? TextDecoration.lineThrough : null)),
              Row(children: [
                KindTag(item.kind),
                const SizedBox(width: 6),
                Flexible(
                    child: Text(sub,
                        style: AppTypography.caption.copyWith(
                            fontWeight: FontWeight.w400, color: AppColors.textSecondary))),
              ]),
            ]),
          ),
        ),
        const SizedBox(width: 12),
        Chip12(chip, bg: chipBg, fg: chipFg),
      ]),
    );
  }
}

class _Offer extends StatelessWidget {
  const _Offer({required this.name, required this.last, required this.prev});
  final String name;
  final Day last;
  final Day prev;
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.divider, width: 1.5)),
      child: vstack(gap: 10, [
        Text('$name sudah dibeli 2x. Ingatkan sebelum habis?',
            style: ts(15, 800, h: 1.35)),
        Text('Terakhir ${fmtDM(last)}, sebelumnya ${fmtDM(prev)}.',
            style: ts(13, 400, color: AppColors.textSecondary, h: 1.4)),
        Row(children: [
          Expanded(
              child: SmallPill('Ya, ingatkan',
                  bg: AppColors.selected,
                  fg: AppColors.onSelected,
                  weight: 800,
                  onTap: () => s.acceptOffer(name))),
          const SizedBox(width: 8),
          Expanded(
              child: SmallPill('Tidak usah',
                  bg: AppColors.surfaceMuted, onTap: () => s.declineOffer(name))),
        ]),
      ]),
    );
  }
}

class _UrgentCard extends StatelessWidget {
  const _UrgentCard({required this.item, required this.at});
  final Item item;
  final Day at;

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final rak = item.kind == Kind.stok;
    final projected = !rak && at != item.due;
    final done = !projected && s.isDoneToday(item);
    final d = diffDays(s.today, at).clamp(0, 99);
    final Day when = at;
    final sub = done ? 'Dicatat hari ini' : whenWord(d, when);
    final num = done ? (rak ? '${item.cycle ?? '–'}' : '–') : '$d';
    final pct = done ? 100 : s.pctLeft(item);

    return SageCard(
      child: vstack(gap: 10, [
        Tap(
          onTap: () => rak
              ? openDetail(context, item)
              : ShellScope.of(context).goTab(1),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Expanded(
              child: vstack(gap: 4, cross: CrossAxisAlignment.start, [
                Text(item.name, style: ts(16, 800)),
                Row(children: [
                  KindTag(item.kind),
                  const SizedBox(width: 6),
                  Text(sub,
                      style: ts(13, 400, color: AppColors.textSecondary, h: 1.4)),
                ]),
              ]),
            ),
            Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              Text(num, style: AppTypography.number),
              const SizedBox(width: 4),
              Text('hari', style: ts(12, 700, color: AppColors.textSecondary)),
            ]),
          ]),
        ),
        Row(children: [
          if (rak) ...[
            Expanded(child: Gauge(pct, label: 'Sisa kira-kira $pct%')),
            const SizedBox(width: 10),
            Text('sisa ±$pct%', style: ts(12, 700, color: AppColors.textSecondary)),
          ] else
            Expanded(
                child: Text(
                    item.kind == Kind.rutin
                        ? '${rutinDesc(item)} · ${hariPenuh[when.weekday % 7]}, ${fmtDM(when)}'
                        : 'Rencana ${hariPenuh[when.weekday % 7]}, ${fmtDM(when)}',
                    style: ts(13, 600, color: AppColors.textSecondary))),
          const SizedBox(width: 10),
          if (projected)
            const SizedBox.shrink()
          else if (!done)
            SmallPill(rak ? 'Beli hari ini' : 'Sudah beli', onTap: () => s.buy(item))
          else
            Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                  color: AppColors.selected, borderRadius: BorderRadius.circular(22)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const AppIcon(Ic.check, size: 16, stroke: 3, color: AppColors.onSelected),
                const SizedBox(width: 6),
                Text('Tercatat', style: ts(14, 700, color: AppColors.onSelected)),
              ]),
            ),
        ]),
      ]),
    );
  }
}
