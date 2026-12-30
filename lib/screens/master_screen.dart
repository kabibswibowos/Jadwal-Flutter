import 'package:flutter/material.dart';
import '../data/database.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';

class MasterScreen extends StatefulWidget {
  const MasterScreen({super.key});

  @override
  State<MasterScreen> createState() => _MasterScreenState();
}

class _MasterScreenState extends State<MasterScreen> {
  List<Master> _list = [];
  String _batas = '';
  int? _editId;
  final _kode = TextEditingController();
  final _profil = TextEditingController();
  final _t = TextEditingController();
  final _l = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _kode.dispose();
    _profil.dispose();
    _t.dispose();
    _l.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    _list = await AppDatabase.getMaster();
    _batas = await AppDatabase.lastTutup();
    if (mounted) setState(() {});
  }

  void _reset() {
    _editId = null;
    _kode.clear();
    _profil.clear();
    _t.clear();
    _l.clear();
    setState(() {});
  }

  void _loadItem(Master m) {
    _editId = m.id;
    _kode.text = m.kode;
    _profil.text = m.profil;
    _t.text = m.t;
    _l.text = m.l;
    setState(() {});
  }

  Future<void> _simpan() async {
    if (_kode.text.trim().isEmpty && _profil.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kode atau Profil harus diisi.'),
          backgroundColor: AppColors.primaryDeep,
        ),
      );
      return;
    }
    final m = Master(
      id: _editId,
      kode: _kode.text.trim(),
      profil: _profil.text.trim(),
      t: _t.text.trim(),
      l: _l.text.trim(),
    );
    if (_editId == null) {
      await AppDatabase.insertMaster(m);
    } else {
      await AppDatabase.updateMaster(m);
    }
    _reset();
    await _load();
  }

  Future<void> _hapus(Master m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi', style: TextStyle(color: AppColors.header)),
        content: Text('Hapus data master ${m.kode} / ${m.profil}?'),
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
    if (ok == true && m.id != null) {
      await AppDatabase.deleteMaster(m.id!);
      if (_editId == m.id) _reset();
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Form
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _editId == null ? 'Tambah Data Master' : 'Ubah Data Master',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.header,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _field('Kode Mesin', _kode)),
                    const SizedBox(width: 8),
                    Expanded(child: _field('Kode Profil', _profil)),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(child: _field('T (Tebal)', _t)),
                    const SizedBox(width: 8),
                    Expanded(child: _field('L (Lebar)', _l)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    AppButton(
                      text: _editId == null ? 'Simpan' : 'Update',
                      onPressed: _simpan,
                      style: BtnStyle.green,
                      compact: true,
                    ),
                    if (_editId != null) ...[
                      const SizedBox(width: 8),
                      AppButton(
                        text: 'Batal',
                        onPressed: _reset,
                        style: BtnStyle.gray,
                        compact: true,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              const Text(
                'Daftar Master',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.header,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              Text(
                'Total: ${_list.length} item',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (_batas.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                'Periode terakhir ditutup: $_batas',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ),

          const SizedBox(height: 6),

          // Header
          Container(
            color: AppColors.primaryDeep,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            child: const Row(
              children: [
                Expanded(flex: 25, child: Text('Kode', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))),
                Expanded(flex: 25, child: Text('Profil', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))),
                Expanded(flex: 15, child: Text('T', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))),
                Expanded(flex: 15, child: Text('L', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))),
                Expanded(flex: 20, child: SizedBox()),
              ],
            ),
          ),

          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.border),
              ),
              child: ListView.builder(
                itemCount: _list.length,
                itemBuilder: (_, i) {
                  final m = _list[i];
                  return InkWell(
                    onTap: () => _loadItem(m),
                    child: Container(
                      color: i.isOdd ? AppColors.altRow : AppColors.surface,
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 25,
                            child: Text(m.kode, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.header)),
                          ),
                          Expanded(
                            flex: 25,
                            child: Text(m.profil, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.header)),
                          ),
                          Expanded(
                            flex: 15,
                            child: Text(m.t, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.header)),
                          ),
                          Expanded(
                            flex: 15,
                            child: Text(m.l, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.header)),
                          ),
                          Expanded(
                            flex: 20,
                            child: Center(
                              child: AppButton(
                                text: 'Hapus',
                                onPressed: () => _hapus(m),
                                style: BtnStyle.red,
                                compact: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF334155),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 2),
        SizedBox(
          height: 40,
          child: TextField(
            controller: c,
            style: const TextStyle(fontSize: 13),
            decoration: const InputDecoration(),
          ),
        ),
      ],
    );
  }
}
