import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../data/models.dart';
import '../data/scope.dart';
import '../theme/app_tokens.dart';
import '../ui/common.dart';
import '../ui/icons.dart';
import 'tambah.dart';

void openDetail(BuildContext context, Item item) {
  Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => DetailScreen(itemId: item.id)));
}

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.itemId});
  final String itemId;

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final it = s.byId(itemId);
    if (it == null) {
      return const Scaffold(backgroundColor: AppColors.background);
    }
    final cycle = it.cycle;
    final days = s.daysLeft(it);
    final manual = it.manualOffset != 0;
    final hist = it.sortedPurchases.reversed.toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(fit: StackFit.expand, children: [
        Positioned.fill(
          child: ScreenBody(bottom: 110, children: [
            const TopBar(left: BackButton44(), title: 'Detail barang'),
            Headline(it.name,
                cycle != null ? 'Rata-rata habis tiap $cycle hari.' : 'Baru ${hist.length} catatan.',
                subStyle: null),
            if (it.tracking && cycle != null && days != null)
              _Hero(item: it, days: days, manual: manual)
            else if (it.tracking)
              DashedBox(
                child: vstack(gap: 6, [
                  Text('Catat 1x lagi untuk perkiraan', style: AppTypography.title),
                  Text('Setelah pembelian kedua, aku bisa kira-kira kapan ${_lower(it.name)} ini habis.',
                      style: ts(14, 400, color: AppColors.textSecondary, h: 1.5)),
                ]),
              )
            else
              DashedBox(
                child: vstack(gap: 6, [
                  Text('Tidak diingatkan', style: AppTypography.title),
                  Text('${it.name} tidak tampil di Rak. Riwayat beli tetap tersimpan.',
                      style: ts(14, 400, color: AppColors.textSecondary, h: 1.5)),
                ]),
              ),
            _Settings(item: it, manual: manual, canShift: cycle != null),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Riwayat beli', style: AppTypography.title),
            ),
            SageCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: vstack([
                for (var i = 0; i < hist.length; i++)
                  Container(
                    constraints: const BoxConstraints(minHeight: 52),
                    decoration: BoxDecoration(
                        border: i < hist.length - 1
                            ? const Border(bottom: BorderSide(color: AppColors.divider))
                            : null),
                    child: Row(children: [
                      Expanded(child: Text(fmtDMY(hist[i]), style: ts(16, 700))),
                      Text(
                          i < hist.length - 1
                              ? '${diffDays(hist[i + 1], hist[i])} hari'
                              : 'Pertama',
                          style: ts(13, 600, color: AppColors.textSecondary)),
                      const SizedBox(width: 8),
                      Transform.translate(
                        offset: const Offset(10, 0),
                        child: Tap(
                          label: 'Hapus catatan ${fmtDMY(hist[i])}',
                          onTap: () => s.removePurchase(it, hist[i]),
                          child: const SizedBox(
                              width: 44,
                              height: 44,
                              child: Center(
                                  child: AppIcon(Ic.trash,
                                      size: 18, stroke: 2.2, color: AppColors.textSecondary))),
                        ),
                      ),
                    ]),
                  ),
              ]),
            ),
          ]),
        ),
        ToastBar(store: s),
        Positioned(
          left: 20,
          right: 20,
          bottom: 28,
          child: PillButton('Catat pembelian baru', onTap: () => openTambah(context)),
        ),
      ]),
    );
  }

  String _lower(String n) => n.toLowerCase();
}

class _Hero extends StatelessWidget {
  const _Hero({required this.item, required this.days, required this.manual});
  final Item item;
  final int days;
  final bool manual;
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final shown = days < 0 ? 0 : days;
    final p = item.predicted!;
    final pct = s.pctLeft(item);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: AppColors.surfaceStrong, borderRadius: BorderRadius.circular(28)),
        child: vstack(gap: 14, [
          Text(manual ? 'Perkiraan manual' : 'Kira-kira habis dalam',
              style: AppTypography.label.copyWith(color: AppColors.onSurfaceStrongMuted)),
          Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('$shown',
                          style: AppTypography.displayXl.copyWith(color: AppColors.onSurfaceStrong)),
                      const SizedBox(width: 8),
                      Text('hari lagi',
                          style: ts(18, 700, color: AppColors.onSurfaceStrong)),
                    ]),
                Text('${hariPenuh[p.weekday % 7]},\n${p.day} ${bulanPenuh[p.month - 1]}',
                    textAlign: TextAlign.right,
                    style: AppTypography.label.copyWith(color: AppColors.onSurfaceStrongMuted)),
              ]),
          Row(children: [
            Expanded(
                child: Gauge(pct,
                    track: AppColors.trackOnStrong,
                    fill: AppColors.accent,
                    label: 'Sisa kira-kira $pct persen')),
            const SizedBox(width: 10),
            Text('sisa ±$pct%',
                style: ts(12, 700, color: AppColors.onSurfaceStrongMuted)),
          ]),
          if (manual)
            Align(
              alignment: Alignment.centerLeft,
              child: Chip12('Perkiraan manual, berlaku sampai beli berikutnya',
                  bg: AppColors.surface, fg: AppColors.textPrimary),
            ),
        ]),
      ),
    );
  }
}

class _Settings extends StatelessWidget {
  const _Settings({required this.item, required this.manual, required this.canShift});
  final Item item;
  final bool manual;
  final bool canShift;
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final on = item.tracking;
    const line = BorderSide(color: AppColors.divider);
    return SageCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: vstack([
        Tap(
          label: 'Ingatkan sebelum habis',
          onTap: () => s.setTracking(item, !on),
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            decoration: BoxDecoration(border: on ? const Border(bottom: line) : null),
            child: Row(children: [
              Expanded(
                child: vstack(gap: 2, cross: CrossAxisAlignment.start, [
                  Text('Ingatkan sebelum habis', style: AppTypography.bodyStrong.copyWith(height: 1.3)),
                  Text('Matikan untuk barang yang belum tentu dibeli lagi',
                      style: AppTypography.caption
                          .copyWith(fontWeight: FontWeight.w400, color: AppColors.textSecondary)),
                ]),
              ),
              const SizedBox(width: 12),
              Container(
                width: 52,
                height: 32,
                decoration: BoxDecoration(
                    color: on ? AppColors.selected : AppColors.divider,
                    borderRadius: BorderRadius.circular(16)),
                child: Stack(children: [
                  Positioned(
                    top: 4,
                    left: on ? 24 : 4,
                    child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                            color: AppColors.surface, shape: BoxShape.circle)),
                  ),
                ]),
              ),
            ]),
          ),
        ),
        if (on && canShift)
          Container(
            constraints: const BoxConstraints(minHeight: 56),
            decoration: const BoxDecoration(border: Border(bottom: line)),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Ubah perkiraan', style: AppTypography.bodyStrong.copyWith(height: 1.3)),
              Row(children: [
                if (manual)
                  Tap(
                    onTap: () => s.resetForecast(item),
                    child: Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        alignment: Alignment.center,
                        child: Text('Otomatis',
                            style: ts(13, 700,
                                color: AppColors.textSecondary,
                                deco: TextDecoration.underline))),
                  ),
                const SizedBox(width: 8),
                StepperButton('−',
                    label: 'Majukan sehari',
                    onTap: (s.daysLeft(item) ?? 0) > 1 ? () => s.shiftForecast(item, -1) : null),
                const SizedBox(width: 8),
                StepperButton('+',
                    label: 'Mundurkan sehari', onTap: () => s.shiftForecast(item, 1)),
              ]),
            ]),
          ),
        if (on)
          Container(
            constraints: const BoxConstraints(minHeight: 56),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Ingatkan', style: AppTypography.bodyStrong.copyWith(height: 1.3)),
              Row(children: [
                for (final n in const [1, 3, 7]) ...[
                  if (n != 1) const SizedBox(width: 6),
                  Tap(
                    onTap: () => s.setRemind(item, n),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44, minWidth: 48),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                          color: item.remind == n ? AppColors.selected : AppColors.surface,
                          borderRadius: BorderRadius.circular(22)),
                      alignment: Alignment.center,
                      child: Text('H-$n',
                          style: ts(13, 700,
                              color: item.remind == n
                                  ? AppColors.onSelected
                                  : AppColors.textPrimary)),
                    ),
                  ),
                ],
              ]),
            ]),
          ),
      ]),
    );
  }
}
