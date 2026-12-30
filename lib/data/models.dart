class Master {
  final int? id;
  final String kode;
  final String profil;
  final String t;
  final String l;

  Master({this.id, this.kode = '', this.profil = '', this.t = '', this.l = ''});

  factory Master.fromMap(Map<String, dynamic> m) => Master(
        id: m['id'] as int?,
        kode: m['kode'] as String? ?? '',
        profil: m['profil'] as String? ?? '',
        t: m['t'] as String? ?? '',
        l: m['l'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'kode': kode,
        'profil': profil,
        't': t,
        'l': l,
      };

  Master copyWith({int? id, String? kode, String? profil, String? t, String? l}) =>
      Master(
        id: id ?? this.id,
        kode: kode ?? this.kode,
        profil: profil ?? this.profil,
        t: t ?? this.t,
        l: l ?? this.l,
      );
}

class Jadwal {
  final int? id;
  final String tgl;
  final int urut;
  final String kode;
  final String profil;
  final String ket;
  final int jumlah;
  final int cek;

  Jadwal({
    this.id,
    this.tgl = '',
    this.urut = 0,
    this.kode = '',
    this.profil = '',
    this.ket = '',
    this.jumlah = 0,
    this.cek = 0,
  });

  factory Jadwal.fromMap(Map<String, dynamic> m) => Jadwal(
        id: m['id'] as int?,
        tgl: m['tgl'] as String? ?? '',
        urut: m['urut'] as int? ?? 0,
        kode: m['kode'] as String? ?? '',
        profil: m['profil'] as String? ?? '',
        ket: m['ket'] as String? ?? '',
        jumlah: m['jumlah'] as int? ?? 0,
        cek: m['cek'] as int? ?? 0,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'tgl': tgl,
        'urut': urut,
        'kode': kode,
        'profil': profil,
        'ket': ket,
        'jumlah': jumlah,
        'cek': cek,
      };

  Jadwal copyWith({
    int? id,
    String? tgl,
    int? urut,
    String? kode,
    String? profil,
    String? ket,
    int? jumlah,
    int? cek,
  }) =>
      Jadwal(
        id: id ?? this.id,
        tgl: tgl ?? this.tgl,
        urut: urut ?? this.urut,
        kode: kode ?? this.kode,
        profil: profil ?? this.profil,
        ket: ket ?? this.ket,
        jumlah: jumlah ?? this.jumlah,
        cek: cek ?? this.cek,
      );
}

class BelumCekRow {
  final String tgl;
  final String kode;
  final String profil;
  final int jumlah;

  BelumCekRow({
    required this.tgl,
    required this.kode,
    required this.profil,
    required this.jumlah,
  });

  factory BelumCekRow.fromMap(Map<String, dynamic> m) => BelumCekRow(
        tgl: m['tgl'] as String? ?? '',
        kode: m['kode'] as String? ?? '',
        profil: m['profil'] as String? ?? '',
        jumlah: m['jumlah'] as int? ?? 0,
      );
}

class PeriodeInfo {
  final String awal;
  final String mulai;
  final String tutup;
  final int hari;
  final int total;
  final int sudahCek;
  final int belumCek;
  final List<List<String>> master;

  PeriodeInfo({
    required this.awal,
    required this.mulai,
    required this.tutup,
    required this.hari,
    required this.total,
    required this.sudahCek,
    required this.belumCek,
    required this.master,
  });
}
