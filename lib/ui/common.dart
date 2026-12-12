import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../theme/app_tokens.dart';
import 'icons.dart';

FontWeight _fw(int w) => const {
      300: FontWeight.w300,
      400: FontWeight.w400,
      500: FontWeight.w500,
      600: FontWeight.w600,
      700: FontWeight.w700,
      800: FontWeight.w800,
    }[w]!;

/// Gaya teks langsung dari angka di mockup (ukuran, bobot).
TextStyle ts(double size, int weight,
        {Color color = AppColors.textPrimary,
        double? h,
        double ls = 0,
        TextDecoration? deco}) =>
    TextStyle(
        fontFamily: kFontFamily,
        fontSize: size,
        fontWeight: _fw(weight),
        color: color,
        height: h,
        letterSpacing: ls,
        decoration: deco);

/// Susun anak dalam kolom dengan jarak tetap.
Widget vstack(List<Widget> kids,
        {double gap = 0,
        CrossAxisAlignment cross = CrossAxisAlignment.stretch,
        MainAxisAlignment main = MainAxisAlignment.start,
        MainAxisSize size = MainAxisSize.max}) =>
    Column(
      crossAxisAlignment: cross,
      mainAxisAlignment: main,
      mainAxisSize: size,
      children: [
        for (var i = 0; i < kids.length; i++) ...[
          if (i > 0 && gap > 0) SizedBox(height: gap),
          kids[i],
        ]
      ],
    );

Widget hstack(List<Widget> kids,
        {double gap = 0,
        CrossAxisAlignment cross = CrossAxisAlignment.center,
        MainAxisAlignment main = MainAxisAlignment.start,
        MainAxisSize size = MainAxisSize.max}) =>
    Row(
      crossAxisAlignment: cross,
      mainAxisAlignment: main,
      mainAxisSize: size,
      children: [
        for (var i = 0; i < kids.length; i++) ...[
          if (i > 0 && gap > 0) SizedBox(width: gap),
          kids[i],
        ]
      ],
    );

/// Area ketuk tanpa efek riak, supaya tampilannya datar seperti mockup.
class Tap extends StatelessWidget {
  const Tap({super.key, required this.onTap, required this.child, this.label});
  final VoidCallback? onTap;
  final Widget child;
  final String? label;
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        enabled: onTap != null,
        child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    onTap!();
                  },
            child: child),
      );
}

/// Layar dengan padding standar (20 sisi, 52 atas) dan jarak antar blok 14.
class ScreenBody extends StatelessWidget {
  const ScreenBody(
      {super.key,
      required this.children,
      this.gap = AppSpace.sectionGap,
      this.bottom = AppSpace.screenBottom});
  final List<Widget> children;
  final double gap;
  final double bottom;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding:
            EdgeInsets.fromLTRB(AppSpace.screenX, AppSpace.screenTop, AppSpace.screenX, bottom),
        child: vstack(children, gap: gap),
      );
}

class TopBar extends StatelessWidget {
  const TopBar({super.key, this.title, this.left, this.right});
  final String? title;
  final Widget? left;
  final Widget? right;
  @override
  Widget build(BuildContext context) {
    final t = title == null
        ? null
        : Text(title!, style: AppTypography.label.copyWith(color: AppColors.textSecondary));
    final Widget row;
    if (left is SizedBox && right == null || left == null) {
      // Hanya judul, rata kiri.
      row = Row(children: [?t]);
    } else if (right == null && title != null) {
      // Tombol kembali, judul di tengah.
      row = Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [left!, t!, const SizedBox(width: 44)]);
    } else {
      row = Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        left!,
        ?t,
        ?right,
      ]);
    }
    return ConstrainedBox(constraints: const BoxConstraints(minHeight: 44), child: row);
  }
}

class RoundButton extends StatelessWidget {
  const RoundButton(
      {super.key,
      required this.child,
      required this.onTap,
      this.label,
      this.bg = AppColors.surfaceMuted,
      this.size = 44});
  final Widget child;
  final VoidCallback? onTap;
  final String? label;
  final Color bg;
  final double size;
  @override
  Widget build(BuildContext context) => Tap(
        onTap: onTap,
        label: label,
        child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: child),
      );
}

class BackButton44 extends StatelessWidget {
  const BackButton44({super.key, this.onTap});
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => RoundButton(
      label: 'Kembali',
      onTap: onTap ?? () => Navigator.of(context).maybePop(),
      child: const AppIcon(Ic.back, color: AppColors.textPrimary, stroke: 2.2));
}

/// Judul besar dengan satu baris abu-abu di bawahnya.
class Headline extends StatelessWidget {
  const Headline(this.title, this.sub,
      {super.key, this.style, this.subStyle, this.titleColor});
  final String title;
  final String? sub;
  final TextStyle? style;
  final TextStyle? subStyle;
  final Color? titleColor;
  @override
  Widget build(BuildContext context) {
    final base = style ?? AppTypography.headline;
    return Text.rich(TextSpan(children: [
      TextSpan(text: title, style: base.copyWith(color: titleColor ?? AppColors.textPrimary)),
      if (sub != null)
        TextSpan(
            text: '\n$sub',
            style: (subStyle ?? base.copyWith(fontWeight: FontWeight.w600))
                .copyWith(color: AppColors.textSecondary)),
    ]));
  }
}

class SageCard extends StatelessWidget {
  const SageCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      this.radius = 24,
      this.color = AppColors.surfaceMuted});
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
      padding: padding,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius)),
      child: child);
}

/// Pil kecil: Kira-kira, Rutin, Sekali.
class KindTag extends StatelessWidget {
  const KindTag(this.kind, {super.key});
  final Kind kind;
  @override
  Widget build(BuildContext context) {
    final (bg, fg, border, text) = switch (kind) {
      Kind.rutin => (AppColors.tagRutinBg, AppColors.tagRutinFg, AppColors.tagRutinBg, 'Rutin'),
      Kind.stok => (AppColors.tagStokBg, AppColors.tagStokFg, AppColors.tagStokBg, 'Kira-kira'),
      Kind.sekali => (AppColors.tagSekaliBg, AppColors.tagSekaliFg, AppColors.tagSekaliBorder, 'Sekali'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border, width: 1)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (kind == Kind.rutin) ...[
          AppIcon(Ic.repeat, size: 12, stroke: 2.6, color: fg),
          const SizedBox(width: 4),
        ],
        Text(text, style: AppTypography.tag.copyWith(color: fg)),
      ]),
    );
  }
}

class Chip12 extends StatelessWidget {
  const Chip12(this.text, {super.key, required this.bg, required this.fg});
  final String text;
  final Color bg;
  final Color fg;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(text, softWrap: false, style: AppTypography.chip.copyWith(color: fg)));
}

/// Meteran sisa (tinggi 8).
class Gauge extends StatelessWidget {
  const Gauge(this.pct,
      {super.key,
      this.track = AppColors.surface,
      this.fill = AppColors.selected,
      this.label});
  final int pct;
  final Color track;
  final Color fill;
  final String? label;
  @override
  Widget build(BuildContext context) => Semantics(
        label: label ?? 'Sisa kira-kira $pct persen',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Container(
            height: 8,
            color: track,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
                widthFactor: pct / 100,
                child: Container(
                    decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(4)))),
          ),
        ),
      );
}

/// Tombol pil tinggi 56 (coral = aksi utama, sage = sekunder).
class PillButton extends StatelessWidget {
  const PillButton(this.text,
      {super.key,
      required this.onTap,
      this.bg = AppColors.accent,
      this.fg = AppColors.onAccent,
      this.height = 56,
      this.style});
  final String text;
  final VoidCallback? onTap;
  final Color bg;
  final Color fg;
  final double height;
  final TextStyle? style;
  @override
  Widget build(BuildContext context) => Tap(
        onTap: onTap,
        child: Container(
          height: height,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(height / 2)),
          alignment: Alignment.center,
          child: Text(text, style: (style ?? AppTypography.button).copyWith(color: fg)),
        ),
      );
}

/// Tombol kecil di dalam kartu (tinggi 44).
class SmallPill extends StatelessWidget {
  const SmallPill(this.text,
      {super.key,
      required this.onTap,
      this.bg = AppColors.surface,
      this.fg = AppColors.textPrimary,
      this.weight = 700,
      this.size = 14,
      this.hPad = 14,
      this.icon});
  final String text;
  final VoidCallback? onTap;
  final Color bg;
  final Color fg;
  final int weight;
  final double size;
  final double hPad;
  final Widget? icon;
  @override
  Widget build(BuildContext context) => Tap(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: EdgeInsets.symmetric(horizontal: hPad),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(22)),
          alignment: Alignment.center,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[icon!, const SizedBox(width: 6)],
            Text(text, softWrap: false, style: ts(size, weight, color: fg, h: 1.2)),
          ]),
        ),
      );
}

/// Tombol − atau + bulat 44.
class StepperButton extends StatelessWidget {
  const StepperButton(this.glyph, {super.key, required this.onTap, this.label});
  final String glyph;
  final VoidCallback? onTap;
  final String? label;
  @override
  Widget build(BuildContext context) => RoundButton(
      onTap: onTap,
      label: label,
      bg: AppColors.surface,
      child: Text(glyph, style: AppTypography.stepperGlyph.copyWith(color: AppColors.textPrimary)));
}

/// Pesan Urungkan di bawah layar.
class ToastBar extends StatelessWidget {
  const ToastBar({super.key, required this.store});
  final AppStore store;
  @override
  Widget build(BuildContext context) {
    final t = store.toast;
    if (t == null) return const SizedBox.shrink();
    return Positioned(
      left: 16,
      right: 16,
      bottom: 100,
      child: Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 4, 6, 4),
          decoration: BoxDecoration(
              color: AppColors.toastBg, borderRadius: BorderRadius.circular(AppRadius.toast + 2)),
          child: Row(children: [
            Expanded(child: Text(t.message, style: AppTypography.label.copyWith(color: AppColors.toastFg))),
            Tap(
              onTap: store.undo,
              child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  child: Text('Urungkan', style: ts(14, 800, color: AppColors.toastAction))),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Sheet dari bawah: nama, info, Ubah, Hapus.
Future<void> showItemSheet(BuildContext context,
    {required String name,
    required String info,
    required String delLabel,
    required VoidCallback onEdit,
    required VoidCallback onDelete}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.background,
    barrierColor: const Color(0x731C2522),
    elevation: 0,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: vstack(size: MainAxisSize.min, gap: 14, [
        Center(
            child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(3)))),
        vstack(gap: 4, [
          Text(name, style: ts(22, 800, ls: -0.4)),
          Text(info, style: ts(14, 400, color: AppColors.textSecondary)),
        ]),
        Tap(
          onTap: () {
            Navigator.of(ctx).pop();
            onEdit();
          },
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(20)),
            child: Row(children: [
              const AppIcon(Ic.pencil, size: 20, stroke: 2.2, color: AppColors.textPrimary),
              const SizedBox(width: 12),
              Text('Ubah', style: ts(16, 700)),
            ]),
          ),
        ),
        Tap(
          onTap: () {
            Navigator.of(ctx).pop();
            onDelete();
          },
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: AppColors.accentSoft, borderRadius: BorderRadius.circular(20)),
            child: Row(children: [
              const AppIcon(Ic.trash, size: 20, stroke: 2.2, color: AppColors.onAccentSoft),
              const SizedBox(width: 12),
              Text(delLabel, style: ts(16, 700, color: AppColors.onAccentSoft)),
            ]),
          ),
        ),
      ]),
    ),
  );
}

/// Layar kosong: ikon 88, judul, penjelasan, tombol coral.
class EmptyState extends StatelessWidget {
  const EmptyState(
      {super.key,
      required this.icon,
      required this.title,
      this.title2,
      required this.text,
      required this.cta,
      required this.onCta,
      this.note});
  final String icon;
  final String title;
  final String? title2;
  final String text;
  final String cta;
  final VoidCallback onCta;
  final String? note;
  @override
  Widget build(BuildContext context) => Expanded(
        child: vstack(main: MainAxisAlignment.center, gap: 18, [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(28)),
              alignment: Alignment.center,
              child: AppIcon(icon, size: 36, color: AppColors.selected),
            ),
          ),
          Headline(title, title2),
          Text(text, style: ts(16, 400, color: AppColors.textSecondary, h: 1.5)),
          Padding(
              padding: const EdgeInsets.only(top: 6),
              child: PillButton(cta, onTap: onCta)),
          if (note != null)
            Text(note!, style: ts(13, 400, color: AppColors.textSecondary, h: 1.45)),
        ]),
      );
}

/// Kotak berbingkai putus-putus (dipakai untuk "belum ada perkiraan").
class DashedBox extends StatelessWidget {
  const DashedBox(
      {super.key,
      required this.child,
      this.radius = 24,
      this.padding = const EdgeInsets.all(18),
      this.color = AppColors.divider});
  final Widget child;
  final double radius;
  final EdgeInsets padding;
  final Color color;
  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _DashPainter(radius, color),
        child: Padding(padding: padding, child: child),
      );
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.radius, this.color);
  final double radius;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(0.75, 0.75, size.width - 1.5, size.height - 1.5),
        Radius.circular(radius));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()..addRRect(rrect);
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 4.5), paint);
        d += 7.5;
      }
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.radius != radius || old.color != color;
}
