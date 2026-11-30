class MataKuliah {
  const new({
    required this.nama,
    this.id,
    this.dosen = '',
    this.hari = '',
    this.warna = 'orange',
    this.isArchived = false,
    this.archivedAt,
  }) : assert(nama.length > 0, 'nama wajib diisi'),
       assert(
         warna == 'orange' ||
             warna == 'blue' ||
             warna == 'green' ||
             warna == 'indigo',
         'warna tidak dikenal',
       );

  factory fromMap(Map<String, Object?> map) {
    final warna = map['warna'] as String? ?? 'orange';
    final archivedAtRaw = map['archived_at'] as String?;
    return MataKuliah(
      id: map['id'] as int?,
      nama: map['nama']! as String,
      dosen: map['dosen'] as String? ?? '',
      hari: map['hari'] as String? ?? '',
      warna: warnaChoices.contains(warna) ? warna : 'orange',
      isArchived: map['is_archived'] == 1,
      archivedAt: archivedAtRaw == null
          ? null
          : DateTime.tryParse(archivedAtRaw),
    );
  }

  static const Set<String> warnaChoices = <String>{
    'orange',
    'blue',
    'green',
    'indigo',
  };

  final int? id;
  final String nama;
  final String dosen;
  final String hari;
  final String warna;
  final bool isArchived;
  final DateTime? archivedAt;

  String get namaTrim => nama.trim();

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'nama': namaTrim,
      'dosen': dosen.trim(),
      'hari': hari.trim(),
      'warna': warna,
      'is_archived': isArchived ? 1 : 0,
      'archived_at': archivedAt?.toIso8601String(),
    };
  }
}
