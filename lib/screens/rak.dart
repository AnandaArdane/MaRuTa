import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../data/models.dart';
import '../data/scope.dart';
import '../theme/app_tokens.dart';
import '../ui/common.dart';
import '../ui/icons.dart';
import 'detail.dart';
import 'tambah.dart';

class RakScreen extends StatefulWidget {
  const RakScreen({super.key});
  @override
  State<RakScreen> createState() => _RakScreenState();
}

class _RakScreenState extends State<RakScreen> {
  String? _open;

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final rak = s.items.where((i) => i.kind == Kind.stok && i.tracking).toList();

    if (rak.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 52, 20, 120),
        child: vstack(gap: 14, [
          const TopBar(title: 'Rak', left: SizedBox()),
          EmptyState(
            icon: Ic.grid,
            title: 'Rak masih kosong.',
            text:
                'Barang yang sudah kamu catat muncul di sini, diurutkan dari yang paling cepat habis.',
            cta: 'Catat barang yang sudah dibeli',
            onCta: () => openTambah(context, preset: Kind.stok),
          ),
        ]),
      );
    }

    int? dl(Item i) => s.daysLeft(i);
    final known = rak.where((i) => dl(i) != null).toList()
      ..sort((a, b) => dl(a)!.compareTo(dl(b)!));
    final unknown = rak.where((i) => dl(i) == null).toList();
    final soon = known.where((i) => dl(i)! <= 7).toList();
    final trip = soon.where((i) => i.planDate == null && !s.isDoneToday(i)).toList();

    final we = diffDays(s.today, s.weekEnd);
    final groups = <_Group>[
      _Group('Minggu ini', 's/d Min ${fmtDM(s.weekEnd)}', AppColors.dangerText,
          AppColors.accent, AppColors.onAccent, known.where((i) => dl(i)! <= we).toList()),
      _Group(
          'Minggu depan',
          rangeText(addDays(s.weekEnd, 1), addDays(s.weekEnd, 7)),
          AppColors.textPrimary,
          AppColors.selected,
          AppColors.onSelected,
          known.where((i) => dl(i)! > we && dl(i)! <= we + 7).toList()),
      _Group('Nanti', 'lebih dari 2 minggu', AppColors.textPrimary, AppColors.surfaceMuted,
          AppColors.textPrimary, known.where((i) => dl(i)! > we + 7).toList()),
      _Group('Belum ada perkiraan', '', AppColors.textSecondary, AppColors.surfaceMuted,
          AppColors.textPrimary, unknown),
    ].where((g) => g.items.isNotEmpty).toList();

    return Stack(children: [
      ScreenBody(children: [
        const TopBar(title: 'Rak', left: SizedBox()),
        Text.rich(TextSpan(children: [
          TextSpan(
              text: '${soon.length} barang',
              style: AppTypography.headline.copyWith(color: AppColors.dangerText)),
          TextSpan(text: ' habis', style: AppTypography.headline),
          TextSpan(
              text: '\ndalam 7 hari.',
              style: AppTypography.headline.copyWith(
                  fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        ])),
        if (!s.tripHidden && trip.isNotEmpty) _TripCard(items: trip),
        Padding(
          padding: const EdgeInsets.only(top: 4, left: 128),
          child: Transform.translate(offset: const Offset(0, -6), child: const _Axis()),
        ),
        for (final g in groups) _GroupView(g: g, open: _open, onOpen: (id) => setState(() => _open = _open == id ? null : id)),
        Text('Geser baris ke kiri untuk catat Sudah beli.',
            textAlign: TextAlign.center,
            style: ts(12, 400, color: AppColors.textSecondary)),
        Center(
          child: Tap(
            onTap: () => openTambah(context, preset: Kind.stok),
            child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.center,
                child: Text('Tambah barang', style: AppTypography.labelStrong)),
          ),
        ),
      ]),
    ]);
  }
}

class _Group {
  _Group(this.title, this.range, this.color, this.badgeBg, this.badgeFg, this.items);
  final String title;
  final String range;
  final Color color;
  final Color badgeBg;
  final Color badgeFg;
  final List<Item> items;
}

class _Axis extends StatelessWidget {
  const _Axis();
  @override
  Widget build(BuildContext context) {
    final st = ts(11, 700, color: AppColors.textSecondary);
    return SizedBox(
      height: 16,
      child: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        Widget at(double f, String t) => Positioned(
            left: f * w - 20, width: 40, child: Text(t, textAlign: TextAlign.center, style: st));
        return Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, child: Text('Hari ini', style: st)),
          at(0.233, '1 mgg'),
          at(0.467, '2 mgg'),
          Positioned(right: 0, child: Text('30 hari', style: st)),
        ]);
      }),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.items});
  final List<Item> items;
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.surfaceStrong, borderRadius: BorderRadius.circular(24)),
      child: vstack(gap: 12, [
        Text('Sekali jalan', style: ts(13, 700, color: AppColors.onSurfaceStrongMuted)),
        Text('Beli sekalian ${hariPenuh[s.tripDay.weekday % 7]}, ${fmtDM(s.tripDay)}?',
            style: ts(18, 800, color: AppColors.onSurfaceStrong, h: 1.3)),
        Text('${items.map((e) => e.name).join(', ')}.',
            style: ts(14, 400, color: AppColors.onSurfaceStrongMuted, h: 1.4)),
        Row(children: [
          Expanded(
            child: Tap(
              onTap: () => s.planStok(items,
                  say: '${items.length} barang masuk rencana ${hariPenuh[s.tripDay.weekday % 7]}'),
              child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                      color: AppColors.accent, borderRadius: BorderRadius.circular(24)),
                  alignment: Alignment.center,
                  child: Text('Masukkan ke Rencana',
                      style: ts(14, 800, color: AppColors.onAccent))),
            ),
          ),
          const SizedBox(width: 8),
          Tap(
            onTap: s.hideTrip,
            child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                    color: AppColors.ghostOnStrong, borderRadius: BorderRadius.circular(24)),
                alignment: Alignment.center,
                child: Text('Nanti', style: ts(14, 700, color: AppColors.onSurfaceStrong))),
          ),
        ]),
      ]),
    );
  }
}

class _GroupView extends StatelessWidget {
  const _GroupView({required this.g, required this.open, required this.onOpen});
  final _Group g;
  final String? open;
  final void Function(String) onOpen;
  @override
  Widget build(BuildContext context) => vstack(gap: 4, [
        Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.only(bottom: 6),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
          child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text.rich(TextSpan(children: [
                  TextSpan(text: g.title, style: AppTypography.title.copyWith(color: g.color)),
                  if (g.range.isNotEmpty)
                    TextSpan(
                        text: ' ${g.range}',
                        style: ts(13, 600, color: AppColors.textSecondary)),
                ])),
                Chip12('${g.items.length}', bg: g.badgeBg, fg: g.badgeFg),
              ]),
        ),
        for (final it in g.items) _RakRow(item: it, open: open == it.id, onOpen: () => onOpen(it.id)),
      ]);
}

class _RakRow extends StatefulWidget {
  const _RakRow({required this.item, required this.open, required this.onOpen});
  final Item item;
  final bool open;
  final VoidCallback onOpen;
  @override
  State<_RakRow> createState() => _RakRowState();
}

class _RakRowState extends State<_RakRow> {
  final _ctrl = ScrollController();
  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _snap() {
    if (!_ctrl.hasClients) return;
    final max = _ctrl.position.maxScrollExtent;
    _ctrl.animateTo(_ctrl.offset > max / 2 ? max : 0,
        duration: const Duration(milliseconds: 160), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final it = widget.item;
    final d = s.daysLeft(it);
    final known = d != null;
    final dd = known ? math.max(d, 0) : 0;
    final planned = it.planDate != null;
    final fill = !known
        ? AppColors.surfaceMuted
        : dd <= 3
            ? AppColors.accent
            : dd <= 7
                ? AppColors.accentSoft
                : AppColors.divider;
    void bought() =>
        s.recordStok(it.name, s.today, say: '${it.name} tercatat dibeli hari ini');

    return vstack([
      LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        return NotificationListener<ScrollEndNotification>(
          onNotification: (_) {
            _snap();
            return true;
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SingleChildScrollView(
              controller: _ctrl,
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              child: Row(children: [
                SizedBox(
                  width: w,
                  child: Tap(
                    onTap: widget.onOpen,
                    label:
                        '${it.name}, ${known ? (dd == 0 ? 'habis hari ini' : '$dd hari lagi') : 'catat 1x lagi'}',
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 52),
                      color: AppColors.background,
                      child: Row(children: [
                        SizedBox(
                          width: 120,
                          child: vstack(gap: 1, cross: CrossAxisAlignment.start, [
                            Text(it.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.labelStrong),
                            if (planned)
                              Row(children: [
                                const AppIcon(Ic.calendar,
                                    size: 12, stroke: 2.4, color: AppColors.selected),
                                const SizedBox(width: 4),
                                Text(
                                    'Mau dibeli ${hariSingkat[it.planDate!.weekday % 7]} ${it.planDate!.day}',
                                    style: ts(11, 700, color: AppColors.selected)),
                              ]),
                          ]),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: known
                              ? _Bar(days: dd, fill: fill)
                              : DashedBox(
                                  radius: 14,
                                  padding: const EdgeInsets.only(left: 12),
                                  child: SizedBox(
                                      height: 25,
                                      child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text('catat 1x lagi untuk perkiraan',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: ts(12, 700, color: AppColors.textSecondary)))),
                                ),
                        ),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Tap(
                  label: 'Sudah beli ${it.name}',
                  onTap: bought,
                  child: Container(
                    width: AppSize.swipeActionWidth,
                    height: 52,
                    decoration: BoxDecoration(
                        color: AppColors.accent, borderRadius: BorderRadius.circular(16)),
                    alignment: Alignment.center,
                    child: Text('Sudah beli', style: ts(13, 800, color: AppColors.onAccent)),
                  ),
                ),
              ]),
            ),
          ),
        );
      }),
      if (widget.open)
        Padding(
          padding: const EdgeInsets.only(left: 128, bottom: 8),
          child: vstack(gap: 8, cross: CrossAxisAlignment.start, [
            Text(
                known
                    ? 'Terakhir beli ${fmtDM(it.lastPurchase!)}. Biasanya tiap ${it.cycle} hari.'
                    : 'Baru ${it.purchases.length} catatan (${fmtDM(it.lastPurchase!)}). Perkiraan muncul setelah pembelian berikutnya.',
                style: ts(13, 400, color: AppColors.textSecondary, h: 1.4)),
            Wrap(spacing: 6, runSpacing: 6, children: [
              SmallPill('Sudah beli',
                  bg: AppColors.accent, fg: AppColors.onAccent, weight: 800, size: 13, onTap: bought),
              SmallPill(planned ? 'Hapus dari rencana' : 'Masukkan rencana',
                  bg: AppColors.surfaceMuted,
                  size: 13,
                  onTap: () => planned
                      ? s.unplanStok(it)
                      : s.planStok([it],
                          say: '${it.name} masuk rencana ${hariPenuh[s.tripDay.weekday % 7]}')),
              SmallPill('Detail',
                  bg: AppColors.surfaceMuted, size: 13, onTap: () => openDetail(context, it)),
            ]),
          ]),
        ),
    ]);
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.days, required this.fill});
  final int days;
  final Color fill;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        final fw = math.max(52.0, math.min(1.0, days / 30) * w);
        Widget mark(double f) => Positioned(
            left: f * w, top: 0, bottom: 0, child: Container(width: 1, color: AppColors.divider));
        return ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: AppSize.stockBar,
            color: AppColors.surfaceMuted,
            child: Stack(children: [
              mark(0.233),
              mark(0.467),
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: fw,
                child: Container(
                  padding: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(14)),
                  alignment: Alignment.centerRight,
                  child: Text('$days hr', style: ts(12, 800, color: AppColors.textPrimary)),
                ),
              ),
            ]),
          ),
        );
      });
}
