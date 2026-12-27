import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../data/models.dart';
import '../data/scope.dart';
import '../data/store.dart';
import '../theme/app_tokens.dart';
import '../ui/common.dart';
import '../ui/icons.dart';

/// Buka form Tambah. [preset] melewati langkah pilih jenis (dari Rak, Rencana, Rutin).
void openTambah(BuildContext context, {Kind? preset}) {
  Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => FlowScreen(preset: preset)));
}

/// Buka form Ubah untuk rencana atau belanja rutin.
void openUbah(BuildContext context, Item item) {
  Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => FlowScreen(editing: item)));
}

enum _Step { jenis, barang, status, kapan, ulangi }

class _WOpt {
  _WOpt(this.id, this.label, this.d, this.t, this.desc);
  final String id;
  final String label;
  final Day d;
  final String t; // untuk ringkasan
  final String desc;
}

String _dd(Day d) => '${hariPenuh[d.weekday % 7]} ${d.day} ${bulanSingkat[d.month - 1]}';

const _freqLabel = {
  Freq.harian: 'Harian',
  Freq.mingguan: 'Mingguan',
  Freq.bulanan: 'Bulanan',
  Freq.custom: 'Tiap beberapa hari',
};
const _freqDesc = {
  Freq.harian: 'Sayur, roti',
  Freq.mingguan: 'Belanja dapur',
  Freq.bulanan: 'Token listrik, beras',
  Freq.custom: 'Atur sendiri jaraknya',
};

class FlowScreen extends StatefulWidget {
  const FlowScreen({super.key, this.preset, this.editing});
  final Kind? preset;
  final Item? editing;
  @override
  State<FlowScreen> createState() => _FlowScreenState();
}

class _FlowScreenState extends State<FlowScreen> {
  late final TextEditingController _name;
  Kind? _type;
  int _k = 0;
  bool _saved = false;
  String _summary = '';
  String _savedTitle = '';

  // jawaban
  bool? _bought; // hanya di mode ubah penuh
  String? _when;
  Day _calDay = DateTime(2000);
  bool _calOpen = false;
  late int _calY;
  late int _calM;
  bool _none = false; // "Sekali saja" dipilih di langkah ulangi (mode ubah)
  Freq? _freq;
  int _n = 3;
  Mode? _mode;
  bool? _track;
  bool _fullEdit = false;

  bool get _editing => widget.editing != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.editing?.name ?? '');
    _type = widget.preset;
    if (widget.preset != null) _k = 1;
    final e = widget.editing;
    if (e != null) {
      _type = e.kind;
      if (e.due != null) {
        _when = 'tgl';
        _calDay = e.due!;
      } else {
        _when = 'nanti';
      }
      if (e.kind == Kind.rutin) {
        _freq = e.freq;
        _n = e.n;
        _mode = e.mode;
      } else {
        _none = true;
      }
    }
    final t = DateTime.now();
    _calY = _calDay.year > 2000 ? _calDay.year : t.year;
    _calM = _calDay.year > 2000 ? _calDay.month : t.month;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------ langkah
  List<_Step> get _steps {
    if (_editing) {
      return _fullEdit
          ? [_Step.barang, _Step.status, _Step.kapan, _Step.ulangi]
          : [_Step.barang, _Step.kapan, _Step.ulangi];
    }
    switch (_type) {
      case Kind.rutin:
        return [_Step.jenis, _Step.barang, _Step.kapan, _Step.ulangi];
      case Kind.stok:
      case Kind.sekali:
      case null:
        return [_Step.jenis, _Step.barang, _Step.kapan];
    }
  }

  _Step get _cur => _steps[_k.clamp(0, _steps.length - 1)];
  bool get _isBought => _editing ? _fullEdit && _bought == true : _type == Kind.stok;
  String get _nameText => _name.text.trim();

  List<_WOpt> _options(AppStore s) {
    final t = s.today;
    if (_isBought) {
      return [
        _WOpt('today', 'Hari ini', t, 'hari ini', _dd(t)),
        _WOpt('yday', 'Kemarin', addDays(t, -1), 'kemarin', _dd(addDays(t, -1))),
        _WOpt('lusa', '2 hari lalu', addDays(t, -2), '2 hari lalu', _dd(addDays(t, -2))),
        _cal(),
      ];
    }
    final we = s.weekEnd;
    final nm = DateTime(t.year, t.month + 1, 1);
    return [
      if (_type == Kind.rutin) _WOpt('today', 'Hari ini', t, 'hari ini', _dd(t)),
      if (_type != Kind.rutin)
        _WOpt('nanti', 'Nanti', t, 'nanti (tanpa tanggal)', 'Masuk daftar tanpa tanggal'),
      _WOpt('besok', 'Besok', addDays(t, 1), 'besok', _dd(addDays(t, 1))),
      _WOpt('minggu', 'Minggu ini', we, 'minggu ini', 'Sebelum ${_dd(we)}'.replaceFirst('Sebelum Minggu', 'Sebelum Minggu')),
      _WOpt('mingdep', 'Minggu depan', addDays(we, 1), 'minggu depan',
          '${hariPenuh[addDays(we, 1).weekday % 7]} ${addDays(we, 1).day} – ${hariPenuh[addDays(we, 7).weekday % 7]} ${addDays(we, 7).day} ${bulanSingkat[addDays(we, 7).month - 1]}'),
      _WOpt('bulan', 'Bulan depan', nm, 'bulan depan', 'Diingatkan 1 ${bulanPenuh[nm.month - 1]}'),
      if (_editing || _type == Kind.rutin) _cal(),
    ];
  }

  _WOpt _cal() => _WOpt(
      'tgl',
      'Pilih tanggal',
      _calDay,
      'tanggal ${fmtShort(_calDay)}',
      _when == 'tgl'
          ? '${fmtShort(_calDay)}${_calOpen ? '' : ' · ketuk untuk ubah'}'
          : 'Buka kalender');

  _WOpt? _chosen(AppStore s) {
    final o = _options(s);
    for (final x in o) {
      if (x.id == _when) return x;
    }
    return null;
  }

  Day _next(Day d) => stepDay(d, _freq ?? Freq.mingguan, _n);

  String get _fw {
    switch (_freq) {
      case Freq.harian:
        return 'tiap hari';
      case Freq.mingguan:
        return 'tiap minggu';
      case Freq.bulanan:
        return 'tiap bulan';
      case Freq.custom:
        return 'tiap $_n hari';
      case null:
        return '';
    }
  }

  bool get _isNew {
    final nm = _nameText;
    return nm.isNotEmpty && widget.editing?.name.toLowerCase() != nm.toLowerCase() &&
        StoreScope.of(context).findStok(nm) == null;
  }

  bool get _askTrack =>
      _editing && _fullEdit && _bought == true && _none && _isNew && _cur == _Step.ulangi;

  String _makeSummary(AppStore s) {
    final nm = _nameText;
    final w = _chosen(s) ?? _options(s).first;
    final rep = _editing ? (!_none && _freq != null) : _type == Kind.rutin;
    if (nm.isEmpty) return 'Isi nama barang dulu.';
    if (rep) {
      return '$nm diulang $_fw${_mode == Mode.tetap ? ', jadwal tetap. ' : ', dihitung dari tanggal beli. '}'
          '${_isBought ? 'Dibeli ${w.t}' : 'Mulai ${w.t}'}, berikutnya ${fmtShort(_next(w.d))}.';
    }
    if (_isBought) {
      if (_type == Kind.stok && !_editing || _editing) {
        final known = s.findStok(nm);
        if (known == null) {
          if (_editing && _track == false) {
            return '$nm dicatat dibeli ${w.t}. Tidak masuk Rak dan tidak diingatkan. Tetap tersimpan di riwayat.';
          }
          return '$nm dicatat dibeli ${w.t}. Setelah kamu catat sekali lagi, aku bisa kira-kira kapan habisnya.';
        }
        final p = [...known.purchases, w.d]..sort();
        if (p.length >= 2) {
          var sum = 0;
          for (var i = 1; i < p.length; i++) {
            sum += diffDays(p[i - 1], p[i]);
          }
          final c = (sum / (p.length - 1)).round().clamp(1, 9999);
          return '$nm dicatat dibeli ${w.t}. Perkiraan beli lagi ${fmtShort(addDays(p.last, c))}.';
        }
        return '$nm dicatat dibeli ${w.t}. Perkiraan muncul setelah 2 catatan.';
      }
    }
    if (_type == Kind.sekali && !_editing) {
      return '$nm masuk rencana ${w.t}. Setelah dibeli, rencana selesai dan tidak muncul lagi.';
    }
    return '$nm masuk rencana ${w.t}.';
  }

  bool _ok(AppStore s) {
    switch (_cur) {
      case _Step.jenis:
        return _type != null;
      case _Step.barang:
        return _nameText.isNotEmpty;
      case _Step.status:
        return _bought != null;
      case _Step.kapan:
        return _when != null;
      case _Step.ulangi:
        if (_editing) {
          if (_none) return !_askTrack || _track != null;
          return _freq != null && _mode != null;
        }
        return _freq != null && _mode != null;
    }
  }

  bool get _last => _k == _steps.length - 1;

  void _save(AppStore s) {
    final w = _chosen(s)!;
    _summary = _makeSummary(s);
    final nm = _nameText;
    if (_editing) {
      final e = widget.editing!;
      if (_isBought) {
        s.remove(e);
        s.dismissToast();
        final it = s.recordStok(nm, w.d);
        if (_track == false) it.tracking = false;
      } else {
        final due = _when == 'nanti' ? null : w.d;
        s.editPlan(e, nm, due, _none ? null : _freq, _n, _mode ?? Mode.tetap);
      }
      _savedTitle = 'Perubahan tersimpan';
    } else {
      switch (_type!) {
        case Kind.stok:
          s.recordStok(nm, w.d);
          _savedTitle = 'Tercatat';
        case Kind.sekali:
          s.addSekali(nm, _when == 'nanti' ? null : w.d);
          _savedTitle = 'Masuk rencana';
        case Kind.rutin:
          s.addRutin(nm, w.d, _freq!, _n, _mode!);
          _savedTitle = 'Rutin tersimpan';
      }
    }
    setState(() => _saved = true);
  }

  void _again() {
    _name.clear();
    setState(() {
      _saved = false;
      _type = widget.preset;
      _k = widget.preset != null ? 1 : 0;
      _when = null;
      _freq = null;
      _mode = null;
      _track = null;
      _bought = null;
    });
  }

  // ------------------------------------------------------------ tampilan
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final cur = _cur;
    final ok = _ok(s);
    final steps = _steps;
    final total = steps.length;
    final pos = _k + 1;

    final String q;
    final String qSub;
    switch (cur) {
      case _Step.jenis:
        q = 'Mau catat apa?';
        qSub = 'Pilih satu, langkah berikutnya menyesuaikan.';
      case _Step.barang:
        q = 'Barang apa?';
        qSub = _editing ? 'Satu barang per catatan.' : 'Satu barang per catatan.';
      case _Step.status:
        q = 'Sudah atau belum?';
        qSub = _nameText;
      case _Step.kapan:
        q = _isBought
            ? 'Kapan belinya?'
            : (_type == Kind.rutin && !_editing) ? 'Mulai kapan?' : 'Kapan mau beli?';
        qSub = 'Kira-kira saja juga boleh.';
      case _Step.ulangi:
        q = _editing ? 'Perlu diulang?' : 'Seberapa sering?';
        qSub = _editing ? 'Untuk yang dibeli berkala.' : 'Bisa diubah nanti.';
    }
    final tName = _type == null
        ? ''
        : const {
            Kind.stok: 'Beli kalau mau habis',
            Kind.rutin: 'Beli sesuai jadwal',
            Kind.sekali: 'Beli sekali saja'
          }[_type]!;
    final sub2 = (!_editing && _k > 0) ? tName : qSub;

    final head = _editing
        ? 'Ubah · langkah $pos dari $total'
        : (_k == 0 ? 'Tambah' : 'Tambah · langkah $_k dari ${total - 1}');

    String nextLabel;
    if (!ok) {
      nextLabel = cur == _Step.barang ? 'Isi barang dulu' : 'Pilih salah satu';
    } else if (_last && (_editing || _k > 0)) {
      nextLabel = _editing
          ? 'Simpan perubahan'
          : _type == Kind.stok
              ? 'Simpan pembelian'
              : _type == Kind.rutin
                  ? 'Simpan belanja rutin'
                  : 'Simpan rencana';
    } else {
      nextLabel = 'Lanjut';
    }

    final showSummary = _last && (_editing || _k > 0) && ok;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(fit: StackFit.expand, children: [
        Positioned.fill(
          child: Column(children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
                child: vstack(gap: AppSpace.formGap, [
                  TopBar(left: const BackButton44(), title: head),
                  if (_editing && !_fullEdit)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Transform.translate(
                        offset: const Offset(0, -6),
                        child: Tap(
                          label: 'Jenis: ${_type == Kind.rutin ? 'Belanja rutin' : 'Rencana'}. Ketuk untuk mengubah jenis',
                          onTap: () => setState(() {
                            _fullEdit = true;
                            _bought ??= false;
                            _k = 1;
                          }),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 36),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                                color: AppColors.selected, borderRadius: BorderRadius.circular(18)),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              Text(_type == Kind.rutin ? 'Belanja rutin ' : 'Rencana ',
                                  style: ts(13, 700, color: AppColors.onSelected)),
                              Text('ubah',
                                  style: ts(13, 600,
                                      color: AppColors.onSurfaceStrongMuted,
                                      deco: TextDecoration.underline)),
                            ]),
                          ),
                        ),
                      ),
                    ),
                  if (!_editing && _k > 0) _Progress(total: total - 1, filled: _k),
                  if (_editing) _Dots(total: total, cur: _k, reach: _reach(s), onGo: (i) => setState(() { _k = i; _calOpen = false; })),
                  Text.rich(TextSpan(children: [
                    TextSpan(text: q, style: AppTypography.display),
                    TextSpan(
                        text: '\n$sub2',
                        style: AppTypography.titleSub.copyWith(color: AppColors.textSecondary)),
                  ])),
                  _body(s, cur),
                  if (showSummary)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppColors.border)),
                      child: Text(_makeSummary(s), style: AppTypography.body),
                    ),
                ]),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: const BoxDecoration(
                  color: AppColors.background,
                  border: Border(top: BorderSide(color: AppColors.border))),
              child: Row(children: [
                Tap(
                  label: 'Langkah sebelumnya',
                  onTap: _k == 0
                      ? null
                      : () => setState(() {
                            _k -= 1;
                            _calOpen = false;
                          }),
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                        color: AppColors.surfaceMuted, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: AppIcon(Ic.back,
                        size: 22,
                        stroke: 2.4,
                        color: _k == 0 ? AppColors.iconDisabled : AppColors.textPrimary),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PillButton(nextLabel,
                      bg: ok ? AppColors.accent : AppColors.surfaceMuted,
                      fg: ok ? AppColors.onAccent : AppColors.textSecondary,
                      onTap: !ok
                          ? null
                          : () {
                              FocusScope.of(context).unfocus();
                              if (_last && (_editing || _k > 0)) {
                                _save(s);
                              } else {
                                setState(() {
                                  _k += 1;
                                  _calOpen = false;
                                });
                              }
                            }),
                ),
              ]),
            ),
          ]),
        ),
        if (_saved) _Saved(title: _savedTitle, summary: _summary, onAgain: _editing ? null : _again),
      ]),
    );
  }

  int _reach(AppStore s) {
    final st = _steps;
    var r = 0;
    for (var i = 0; i < st.length; i++) {
      final save = _k;
      _k = i;
      final good = _ok(s);
      _k = save;
      r = i;
      if (!good) break;
    }
    return r;
  }

  // ------------------------------------------------------------ isi langkah
  Widget _body(AppStore s, _Step cur) {
    switch (cur) {
      case _Step.jenis:
        return _jenis();
      case _Step.barang:
        return _barang(s);
      case _Step.status:
        return vstack(gap: 10, [
          _Option(
              label: 'Sudah dibeli',
              desc: 'Catat pembelian, perkiraan ikut diperbarui',
              on: _bought == true,
              onTap: () => setState(() {
                    if (_bought != true) {
                      _bought = true;
                      _when = null;
                      _calOpen = false;
                    }
                  })),
          _Option(
              label: 'Mau dibeli',
              desc: 'Masuk rencana dan diingatkan',
              on: _bought == false,
              onTap: () => setState(() {
                    if (_bought != false) {
                      _bought = false;
                      _when = null;
                      _calOpen = false;
                    }
                  })),
        ]);
      case _Step.kapan:
        return _kapan(s);
      case _Step.ulangi:
        return _ulangi(s);
    }
  }

  Widget _jenis() {
    const types = [
      (Kind.stok, 'Beli kalau mau habis', 'Kapan habisnya tidak tentu. Aku kira-kira dari catatan beli.', 'Contoh: gas LPG, galon, beras', Ic.bag),
      (Kind.rutin, 'Beli sesuai jadwal', 'Tiap hari, minggu, atau bulan.', 'Contoh: sayur tiap Sabtu, token listrik', Ic.repeat),
      (Kind.sekali, 'Beli sekali saja', 'Diingatkan sekali, selesai setelah dibeli.', 'Contoh: baterai, kado, lampu', Ic.calendar),
    ];
    return vstack(gap: 10, [
      for (final t in types)
        Tap(
          onTap: () => setState(() {
            if (_type == t.$1) return;
            _type = t.$1;
            _when = null;
            _freq = null;
            _mode = null;
          }),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: _type == t.$1 ? AppColors.selected : AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(24)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                    color: _type == t.$1 ? AppColors.accent : AppColors.surface,
                    borderRadius: BorderRadius.circular(14)),
                alignment: Alignment.center,
                child: AppIcon(t.$5, size: 22, stroke: 2.2, color: AppColors.textPrimary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Builder(builder: (_) {
                  final fg = _type == t.$1 ? AppColors.onSelected : AppColors.textPrimary;
                  return vstack(gap: 3, cross: CrossAxisAlignment.start, [
                    Text(t.$2, style: ts(17, 800, color: fg)),
                    Opacity(opacity: 0.85, child: Text(t.$3, style: ts(14, 400, color: fg, h: 1.4))),
                    Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Opacity(opacity: 0.7, child: Text(t.$4, style: ts(12, 700, color: fg)))),
                  ]);
                }),
              ),
            ]),
          ),
        ),
    ]);
  }

  Widget _barang(AppStore s) {
    final sug = s.suggestions(_name.text);
    return vstack(gap: 10, [
      Text('Nama barang', style: ts(14, 800)),
      TextField(
        controller: _name,
        onChanged: (_) => setState(() {}),
        style: AppTypography.input.copyWith(color: AppColors.textPrimary),
        cursorColor: AppColors.textPrimary,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: 'Ketik di sini',
          hintStyle: AppTypography.input.copyWith(color: AppColors.textSecondary),
          filled: true,
          fillColor: AppColors.surfaceMuted,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          constraints: const BoxConstraints(minHeight: 56, maxHeight: 56),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(28), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(28), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(28), borderSide: BorderSide.none),
        ),
      ),
      if (sug.isNotEmpty)
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border)),
          child: vstack(gap: 2, [
            for (final x in sug)
              Tap(
                onTap: () => setState(() => _name.text = x.name),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                      color: AppColors.background, borderRadius: BorderRadius.circular(16)),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Flexible(child: Text(x.name, style: ts(15, 700))),
                    const SizedBox(width: 12),
                    Text(
                        x.purchases.length >= 2
                            ? 'terakhir ${fmtDM(x.lastPurchase!)}'
                            : 'baru ${x.purchases.length} catatan',
                        style: ts(12, 600, color: AppColors.textSecondary)),
                  ]),
                ),
              ),
          ]),
        ),
    ]);
  }

  Widget _kapan(AppStore s) {
    final opts = _options(s);
    return vstack(gap: 10, [
      for (final o in opts)
        _Option(
          label: o.label,
          desc: o.desc,
          on: _when == o.id,
          onTap: () => setState(() {
            if (o.id == 'tgl') {
              if (_when == 'tgl') {
                _calOpen = !_calOpen;
              } else {
                _when = 'tgl';
                _calOpen = true;
                final t = s.today;
                _calDay = _isBought ? t : addDays(t, 7);
                _calY = _calDay.year;
                _calM = _calDay.month;
              }
            } else {
              _when = o.id;
              _calOpen = false;
            }
          }),
        ),
      if (_when == 'tgl' && _calOpen) _calendar(s),
    ]);
  }

  Widget _calendar(AppStore s) {
    final t = s.today;
    final bought = _isBought;
    final first = DateTime(_calY, _calM, 1);
    final blanks = (first.weekday + 6) % 7;
    final len = DateTime(_calY, _calM + 1, 0).day;
    final cells = <Widget>[
      for (var i = 0; i < blanks; i++) const SizedBox(height: 40),
      for (var d = 1; d <= len; d++)
        Builder(builder: (_) {
          final dt = DateTime(_calY, _calM, d);
          final off = bought ? dt.isAfter(t) : dt.isBefore(t);
          final on = _when == 'tgl' && dt == _calDay;
          final isToday = dt == t;
          return Tap(
            label: '$d ${bulanPenuh[_calM - 1]}${isToday ? ', hari ini' : ''}',
            onTap: off ? null : () => setState(() { _calDay = dt; _calOpen = false; }),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                  color: on ? AppColors.selected : const Color(0x00000000),
                  borderRadius: BorderRadius.circular(20),
                  border: isToday && !on ? Border.all(color: AppColors.selected, width: 1.5) : null),
              alignment: Alignment.center,
              child: Text('$d',
                  style: ts(14, 700,
                      color: on ? AppColors.onSelected : off ? AppColors.textDisabled : AppColors.textPrimary)),
            ),
          );
        }),
    ];
    final prevOff = bought ? false : (_calY == t.year && _calM == t.month);
    final nextOff = bought ? (_calY == t.year && _calM == t.month) : (_calY * 12 + _calM >= t.year * 12 + t.month + 12);
    void move(int by) => setState(() {
          final m = DateTime(_calY, _calM + by, 1);
          _calY = m.year;
          _calM = m.month;
        });
    return SageCard(
      padding: const EdgeInsets.all(14),
      child: vstack(gap: 8, [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          RoundButton(
              label: 'Bulan sebelumnya',
              bg: AppColors.surface,
              onTap: prevOff ? null : () => move(-1),
              child: AppIcon(Ic.back, color: prevOff ? AppColors.iconDisabled : AppColors.textPrimary, stroke: 2.4)),
          Text('${bulanPenuh[_calM - 1]} $_calY', style: ts(15, 800)),
          RoundButton(
              label: 'Bulan berikutnya',
              bg: AppColors.surface,
              onTap: nextOff ? null : () => move(1),
              child: AppIcon(Ic.chevronRight, color: nextOff ? AppColors.iconDisabled : AppColors.textPrimary, stroke: 2.4)),
        ]),
        GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            childAspectRatio: 2.2,
            children: [
              for (final h in const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'])
                Center(child: Text(h, style: ts(11, 700, color: AppColors.textSecondary))),
            ]),
        GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            mainAxisExtent: null,
            childAspectRatio: 1.0,
            children: cells),
      ]),
    );
  }

  Widget _ulangi(AppStore s) {
    final freqs = Freq.values;
    final showFreqPanel = _freq != null && !_none;
    return vstack(gap: 10, [
      if (_editing)
        _Option(
            label: 'Sekali saja',
            desc: 'Tidak muncul lagi',
            on: _none,
            onTap: () => setState(() {
                  _none = true;
                  _freq = null;
                })),
      for (final f in freqs)
        _Option(
            label: _freqLabel[f]!,
            desc: _freqDesc[f]!,
            on: _freq == f && !_none,
            onTap: () => setState(() {
                  _freq = f;
                  _none = false;
                })),
      if (showFreqPanel)
        SageCard(
          radius: 22,
          padding: const EdgeInsets.all(14),
          child: vstack(gap: 12, [
            if (_freq == Freq.custom)
              Row(children: [
                Text('Tiap', style: ts(15, 600)),
                const SizedBox(width: 10),
                StepperButton('−',
                    label: 'Kurangi hari', onTap: () => setState(() { if (_n > 2) _n--; })),
                const SizedBox(width: 10),
                SizedBox(
                    width: 32,
                    child: Text('$_n', textAlign: TextAlign.center, style: AppTypography.stepperValue)),
                const SizedBox(width: 10),
                StepperButton('+',
                    label: 'Tambah hari', onTap: () => setState(() { if (_n < 60) _n++; })),
                const SizedBox(width: 10),
                Text('hari', style: ts(15, 600)),
              ]),
            vstack(gap: 8, cross: CrossAxisAlignment.start, [
              Text('Kalau belinya telat, jadwal berikutnya',
                  style: ts(13, 700, color: AppColors.textSecondary)),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final m in const [
                  (Mode.reset, 'Hitung dari tanggal beli'),
                  (Mode.tetap, 'Tetap di tanggal jadwal'),
                ])
                  SmallPill(m.$2,
                      bg: _mode == m.$1 ? AppColors.selected : AppColors.surface,
                      fg: _mode == m.$1 ? AppColors.onSelected : AppColors.textPrimary,
                      hPad: 16,
                      onTap: () => setState(() => _mode = m.$1)),
              ]),
            ]),
          ]),
        ),
      if (_editing && _none)
        Padding(
          padding: const EdgeInsets.only(top: 0),
          child: SageCard(
            radius: 22,
            padding: const EdgeInsets.all(14),
            child: vstack(gap: 12, [
              if (!_askTrack)
                Text(
                    _bought == true
                        ? 'Sekali saja: tidak dijadwalkan ulang. Perkiraan habis tetap dihitung dari riwayat beli.'
                        : 'Sekali saja: tidak muncul lagi setelah dicentang. Bisa diubah nanti.',
                    style: ts(13, 400, color: AppColors.textSecondary, h: 1.45)),
              if (_askTrack)
                vstack(gap: 8, [
                  Text('Barang baru. Bakal dibeli lagi nanti?', style: ts(15, 800)),
                  Row(children: [
                    for (final o in const [
                      (true, 'Ya, ingatkan', 'Masuk Rak, diingatkan sebelum habis'),
                      (false, 'Sekali ini saja', 'Hanya dicatat, tidak diingatkan'),
                    ]) ...[
                      Expanded(
                        child: Tap(
                          onTap: () => setState(() => _track = o.$1),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 76),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                                color: _track == o.$1 ? AppColors.selected : AppColors.surface,
                                borderRadius: BorderRadius.circular(18)),
                            child: Builder(builder: (_) {
                              final fg = _track == o.$1 ? AppColors.onSelected : AppColors.textPrimary;
                              return vstack(gap: 4, cross: CrossAxisAlignment.start, [
                                Text(o.$2, style: ts(14, 800, color: fg)),
                                Opacity(opacity: 0.85, child: Text(o.$3, style: ts(12, 400, color: fg, h: 1.35))),
                              ]);
                            }),
                          ),
                        ),
                      ),
                      if (o.$1) const SizedBox(width: 8),
                    ],
                  ]),
                ]),
            ]),
          ),
        ),
    ]);
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.label, required this.desc, required this.on, required this.onTap});
  final String label;
  final String desc;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final fg = on ? AppColors.onSelected : AppColors.textPrimary;
    return Semantics(
      selected: on,
      child: Tap(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
              color: on ? AppColors.selected : AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(22)),
          child: Row(children: [
            Expanded(
              child: vstack(gap: 2, cross: CrossAxisAlignment.start, [
                Text(label, style: AppTypography.optionLabel.copyWith(color: fg)),
                Opacity(
                    opacity: 0.8,
                    child: Text(desc, style: AppTypography.captionSoft.copyWith(color: fg))),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.total, required this.filled});
  final int total;
  final int filled;
  @override
  Widget build(BuildContext context) => Row(children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Container(
                height: AppSize.stepBar,
                decoration: BoxDecoration(
                    color: i + 1 <= filled ? AppColors.selected : AppColors.divider,
                    borderRadius: BorderRadius.circular(3))),
          ),
        ],
      ]);
}

class _Dots extends StatelessWidget {
  const _Dots({required this.total, required this.cur, required this.reach, required this.onGo});
  final int total;
  final int cur;
  final int reach;
  final void Function(int) onGo;
  @override
  Widget build(BuildContext context) => Row(children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Tap(
              label: 'Langkah ${i + 1}',
              onTap: i > reach ? null : () => onGo(i),
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                child: Row(children: [
                  Container(
                    width: AppSize.stepDot,
                    height: AppSize.stepDot,
                    decoration: BoxDecoration(
                        color: i == cur
                            ? AppColors.accent
                            : i < cur
                                ? AppColors.selected
                                : AppColors.surfaceMuted,
                        shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Text('${i + 1}',
                        style: ts(11, 800,
                            color: i == cur
                                ? AppColors.textPrimary
                                : i < cur
                                    ? AppColors.onSelected
                                    : i > reach
                                        ? AppColors.textDisabled
                                        : AppColors.textPrimary)),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Container(
                        height: AppSize.stepBar,
                        decoration: BoxDecoration(
                            color: i <= cur ? AppColors.selected : AppColors.divider,
                            borderRadius: BorderRadius.circular(3))),
                  ),
                ]),
              ),
            ),
          ),
        ],
      ]);
}

class _Saved extends StatelessWidget {
  const _Saved({required this.title, required this.summary, required this.onAgain});
  final String title;
  final String summary;
  final VoidCallback? onAgain;
  @override
  Widget build(BuildContext context) => Positioned.fill(
        child: Container(
          color: AppColors.background,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: vstack(main: MainAxisAlignment.center, gap: 14, [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: AppSize.successIcon,
                height: AppSize.successIcon,
                decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: const AppIcon(Ic.check, size: 30, stroke: 3, color: AppColors.onAccent),
              ),
            ),
            Text.rich(TextSpan(children: [
              TextSpan(text: title, style: AppTypography.headline),
              TextSpan(
                  text: '\n$summary',
                  style: AppTypography.subheadline.copyWith(color: AppColors.textSecondary)),
            ])),
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: vstack(gap: 10, [
                PillButton('Kembali ke Beranda',
                    onTap: () => Navigator.of(context).popUntil((r) => r.isFirst)),
                if (onAgain != null)
                  PillButton('Tambah lagi',
                      bg: AppColors.surfaceMuted, fg: AppColors.textPrimary, onTap: onAgain),
              ]),
            ),
          ]),
        ),
      );
}
