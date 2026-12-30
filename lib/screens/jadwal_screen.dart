import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../data/database.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';

const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
];

class JadwalScreen extends StatefulWidget {
  const JadwalScreen({super.key});

  @override
  State<JadwalScreen> createState() => _JadwalScreenState();
}

class _JadwalScreenState extends State<JadwalScreen> {
  DateTime _tgl = DateTime.now();
  List<Jadwal> _rows = [];
  String _catatan = '';
  String _batas = '';
  bool _locked = false;
  final _catatanCtrl = TextEditingController();

  String get _key => DateFormat('yyyy-MM-dd').format(_tgl);

  String get _tglPendek {
    final h = _hari[_tgl.weekday - 1];
    final b = _bulan[_tgl.month - 1].substring(0, 3);
    final y = (_tgl.year % 100).toString().padLeft(2, '0');
    return '$h, ${_tgl.day} $b $y';
  }

  String get _judul {
    final b = _bulan[_tgl.month - 1];
    return 'JADWAL PRODUKSI — ${_tgl.day} $b ${_tgl.year}';
  }

  int get _total => _rows.fold(0, (s, j) => s + j.jumlah);

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _catatanCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    _batas = await AppDatabase.lastTutup();
    _locked = _key.compareTo(_batas) <= 0;
    _rows = await AppDatabase.getJadwal(_key);
    _catatan = await AppDatabase.getCatatan(_key);
    _catatanCtrl.text = _catatan;
    if (mounted) setState(() {});
  }

  void _ganti(DateTime d) {
    _tgl = DateTime(d.year, d.month, d.day);
    _loadAll();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tgl,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) _ganti(picked);
  }

  Future<void> _tambah() async {
    if (_locked) return;
    final urut = await AppDatabase.maxUrut(_key) + 1;
    await AppDatabase.insertJadwal(Jadwal(tgl: _key, urut: urut));
    await _loadAll();
  }

  Future<void> _hapus(Jadwal j) async {
    if (_locked || j.id == null) return;
    final ok = await _confirm('Hapus baris terpilih?');
    if (ok) {
      await AppDatabase.deleteJadwal(j.id!);
      await _loadAll();
    }
  }

  Future<void> _update(Jadwal j) async {
    if (_locked || j.id == null) return;
    await AppDatabase.updateJadwal(j);
    await _loadAll();
  }

  Future<void> _toggleCek(Jadwal j) async {
    if (_locked) return;
    await AppDatabase.updateJadwal(j.copyWith(cek: j.cek == 1 ? 0 : 1));
    await _loadAll();
  }

  Future<void> _geser(Jadwal j, int arah) async {
    if (_locked) return;
    final idx = _rows.indexWhere((r) => r.id == j.id);
    final target = idx + arah;
    if (idx < 0 || target < 0 || target >= _rows.length) return;
    final a = _rows[idx];
    final b = _rows[target];
    await AppDatabase.setUrut(a.id!, b.urut);
    await AppDatabase.setUrut(b.id!, a.urut);
    await _loadAll();
  }

  Future<void> _salin() async {
    if (_locked) return;
    final prev = await AppDatabase.prevTgl(_key);
    if (prev == null) {
      _toast('Belum ada jadwal sebelumnya.');
      return;
    }
    final ok = await _confirm('Tambahkan salinan jadwal $prev ke tanggal ini?');
    if (!ok) return;
    final rows = await AppDatabase.getJadwal(prev);
    var urut = await AppDatabase.maxUrut(_key);
    for (final r in rows) {
      urut++;
      await AppDatabase.insertJadwal(Jadwal(
        tgl: _key,
        urut: urut,
        kode: r.kode,
        profil: r.profil,
        ket: r.ket,
        jumlah: r.jumlah,
      ));
    }
    await _loadAll();
  }

  Future<void> _belumCek() async {
    final list = await AppDatabase.belumCek(_batas);
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Belum Dicek', style: TextStyle(color: AppColors.header)),
        content: SizedBox(
          width: double.maxFinite,
          height: 320,
          child: list.isEmpty
              ? const Text('Tidak ada baris yang belum dicek.')
              : ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final r = list[i];
                    return ListTile(
                      dense: true,
                      title: Text(
                        '${r.tgl}  |  ${r.kode}  |  ${r.profil}  |  ${r.jumlah}',
                        style: const TextStyle(fontSize: 13),
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        _ganti(DateTime.parse(r.tgl));
                      },
                    );
                  },
                ),
        ),
        actions: [
          AppButton(text: 'Tutup', onPressed: () => Navigator.pop(ctx), compact: true),
        ],
      ),
    );
  }

  Future<void> _arsip() async {
    final list = await AppDatabase.loadArsip();
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Arsip Periode', style: TextStyle(color: AppColors.header)),
        content: SizedBox(
          width: double.maxFinite,
          height: 360,
          child: list.isEmpty
              ? const Text('Belum ada periode yang ditutup.')
              : ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final p = list[i];
                    return Card(
                      color: AppColors.altRow,
                      child: ListTile(
                        title: Text(
                          '${p.mulai} s/d ${p.tutup}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.header,
                          ),
                        ),
                        subtitle: Text(
                          '${p.hari} hari | Total ${_fmt(p.total)} | Cek ${p.sudahCek} / Belum ${p.belumCek}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                        onTap: () {
                          Navigator.pop(ctx);
                          _ganti(DateTime.parse(p.tutup));
                        },
                      ),
                    );
                  },
                ),
        ),
        actions: [
          AppButton(text: 'Tutup', onPressed: () => Navigator.pop(ctx), compact: true),
        ],
      ),
    );
  }

  Future<void> _tutupPeriode() async {
    if (_locked) return;
    final akhir = _key;
    if (akhir.compareTo(_batas) <= 0 ||
        !await AppDatabase.hasJadwalInRange(_batas, akhir)) {
      _toast('Buka tanggal terakhir periode berjalan yang akan ditutup.');
      return;
    }
    final n = await AppDatabase.countBelumCek(_batas, akhir);
    final ok = await _confirm(
      'Tutup periode sampai $_tglPendek?\n$n baris belum dicek.\n'
      'Jadwalnya jadi hanya baca dan Data Master dikosongkan.',
    );
    if (!ok) return;
    final master = await AppDatabase.getMaster();
    final snap = master.map((m) => [m.kode, m.profil, m.t, m.l]).toList();
    await AppDatabase.insertPeriode(akhir, jsonEncode(snap));

    await AppDatabase.clearMaster();
    _ganti(_tgl.add(const Duration(days: 1)));
  }

  Future<void> _share() async {
    final buf = StringBuffer()
      ..writeln(_judul)
      ..writeln(_tglPendek)
      ..writeln('Kode Mesin\tKode Profil\tUkuran/Ket.\tJumlah\tCek');
    for (final j in _rows) {
      buf.writeln(
        '${j.kode}\t${j.profil}\t${j.ket}\t${j.jumlah}\t${j.cek == 1 ? '✓' : ''}',
      );
    }
    buf.writeln('Total: $_total');
    await Share.share(buf.toString(), subject: _judul);
  }

  Future<bool> _confirm(String text) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi', style: TextStyle(color: AppColors.header)),
        content: Text(text),
        actions: [
          AppButton(
            text: 'Batal',
            onPressed: () => Navigator.pop(ctx, false),
            style: BtnStyle.gray,
            compact: true,
          ),
          const SizedBox(width: 8),
          AppButton(
            text: 'Ya',
            onPressed: () => Navigator.pop(ctx, true),
            style: BtnStyle.green,
            compact: true,
          ),
        ],
      ),
    );
    return r == true;
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.primaryDeep,
      ),
    );
  }

  String _fmt(int n) =>
      n.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]}.',
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Date + catatan
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: AppColors.header),
                onPressed: () => _ganti(_tgl.subtract(const Duration(days: 1))),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
              GestureDetector(
                onTap: _pickDate,
                child: Text(
                  _tglPendek,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.header,
                    fontSize: 14,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.calendar_month, color: AppColors.primary),
                onPressed: _pickDate,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: AppColors.header),
                onPressed: () => _ganti(_tgl.add(const Duration(days: 1))),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
              const Text('Catatan:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(width: 6),
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: TextField(
                    controller: _catatanCtrl,
                    enabled: !_locked,
                    style: const TextStyle(fontSize: 13),
                    decoration: const InputDecoration(
                      hintText: 'contoh: (Lem lembur 2 mesin)',
                      hintStyle: TextStyle(fontSize: 12),
                    ),
                    onChanged: (v) {
                      _catatan = v;
                      AppDatabase.saveCatatan(_key, v);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),

        // Action buttons
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            children: [
              AppButton(
                text: '+ Tambah Baris',
                onPressed: _locked ? null : _tambah,
                style: BtnStyle.green,
                compact: true,
              ),
              const SizedBox(width: 6),
              AppButton(
                text: 'Salin Hari Sebelumnya',
                onPressed: _locked ? null : _salin,
                compact: true,
              ),
              const SizedBox(width: 6),
              AppButton(text: 'Belum Dicek', onPressed: _belumCek, compact: true),
              const SizedBox(width: 6),
              AppButton(text: 'Arsip Periode', onPressed: _arsip, compact: true),
              const SizedBox(width: 6),
              AppButton(
                text: 'Tutup Periode',
                onPressed: _locked ? null : _tutupPeriode,
                style: BtnStyle.orange,
                compact: true,
              ),
            ],
          ),
        ),

        // Table header
        Container(
          color: AppColors.primaryDeep,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: const Row(
            children: [
              _H('Kode Mesin', 2),
              _H('Kode Profil', 2),
              _H('Ukuran / Ket.', 3),
              _H('Jumlah', 1.5),
              _H('Cek', 1),
              SizedBox(width: 36),
            ],
          ),
        ),

        // Rows
        Expanded(
          child: Container(
            color: AppColors.surface,
            child: ListView.builder(
              itemCount: _rows.length,
              itemBuilder: (_, i) => _JadwalRow(
                j: _rows[i],
                alt: i.isOdd,
                locked: _locked,
                onUpdate: _update,
                onToggleCek: () => _toggleCek(_rows[i]),
                onDelete: () => _hapus(_rows[i]),
                onNaik: () => _geser(_rows[i], -1),
                onTurun: () => _geser(_rows[i], 1),
              ),
            ),
          ),
        ),

        // Footer
        Container(
          color: const Color(0xFFF1F5F9),
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Text(
                'Total $_tglPendek: ${_fmt(_total)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              AppButton(
                text: 'Ekspor / Bagikan',
                onPressed: _share,
                style: BtnStyle.orange,
                compact: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _H extends StatelessWidget {
  final String text;
  final double flex;
  const _H(this.text, this.flex);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: (flex * 10).round(),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _JadwalRow extends StatefulWidget {
  final Jadwal j;
  final bool alt;
  final bool locked;
  final Future<void> Function(Jadwal) onUpdate;
  final VoidCallback onToggleCek;
  final VoidCallback onDelete;
  final VoidCallback onNaik;
  final VoidCallback onTurun;

  const _JadwalRow({
    required this.j,
    required this.alt,
    required this.locked,
    required this.onUpdate,
    required this.onToggleCek,
    required this.onDelete,
    required this.onNaik,
    required this.onTurun,
  });

  @override
  State<_JadwalRow> createState() => _JadwalRowState();
}

class _JadwalRowState extends State<_JadwalRow> {
  late TextEditingController _kode;
  late TextEditingController _profil;
  late TextEditingController _ket;
  late TextEditingController _jumlah;

  @override
  void initState() {
    super.initState();
    _initCtrl();
  }

  void _initCtrl() {
    _kode = TextEditingController(text: widget.j.kode);
    _profil = TextEditingController(text: widget.j.profil);
    _ket = TextEditingController(text: widget.j.ket);
    _jumlah = TextEditingController(
      text: widget.j.jumlah == 0 ? '' : widget.j.jumlah.toString(),
    );
  }

  @override
  void didUpdateWidget(covariant _JadwalRow old) {
    super.didUpdateWidget(old);
    if (old.j.id != widget.j.id ||
        old.j.kode != widget.j.kode ||
        old.j.profil != widget.j.profil ||
        old.j.ket != widget.j.ket ||
        old.j.jumlah != widget.j.jumlah) {
      _kode.text = widget.j.kode;
      _profil.text = widget.j.profil;
      _ket.text = widget.j.ket;
      _jumlah.text = widget.j.jumlah == 0 ? '' : widget.j.jumlah.toString();
    }
  }

  @override
  void dispose() {
    _kode.dispose();
    _profil.dispose();
    _ket.dispose();
    _jumlah.dispose();
    super.dispose();
  }

  void _commit() {
    widget.onUpdate(widget.j.copyWith(
      kode: _kode.text,
      profil: _profil.text,
      ket: _ket.text,
      jumlah: int.tryParse(_jumlah.text) ?? 0,
    ));
  }

  Widget _cell(TextEditingController c, {int flex = 2, bool number = false}) {
    return Expanded(
      flex: flex * 10,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: TextField(
          controller: c,
          enabled: !widget.locked,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: AppColors.header),
          keyboardType: number ? TextInputType.number : TextInputType.text,
          inputFormatters: number ? [FilteringTextInputFormatter.digitsOnly] : null,
          decoration: const InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
          ),
          onEditingComplete: _commit,
          onSubmitted: (_) => _commit(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: widget.alt ? AppColors.altRow : AppColors.surface,
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
      child: Row(
        children: [
          _cell(_kode, flex: 2),
          _cell(_profil, flex: 2),
          _cell(_ket, flex: 3),
          _cell(_jumlah, flex: 1, number: true),
          SizedBox(
            width: 36,
            child: GestureDetector(
              onTap: widget.locked ? null : widget.onToggleCek,
              child: widget.j.cek == 1
                  ? const Icon(Icons.check, color: AppColors.green, size: 20)
                  : Container(
                      width: 18,
                      height: 18,
                      margin: const EdgeInsets.symmetric(horizontal: 9),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.gray, width: 1.5),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
            ),
          ),
          if (!widget.locked)
            SizedBox(
              width: 28,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: widget.onNaik,
                    child: const Text('▲', style: TextStyle(fontSize: 10, color: AppColors.primary)),
                  ),
                  GestureDetector(
                    onTap: widget.onTurun,
                    child: const Text('▼', style: TextStyle(fontSize: 10, color: AppColors.primary)),
                  ),
                  GestureDetector(
                    onTap: widget.onDelete,
                    child: const Text('✕', style: TextStyle(fontSize: 10, color: AppColors.red)),
                  ),
                ],
              ),
            )
          else
            const SizedBox(width: 28),
        ],
      ),
    );
  }
}
