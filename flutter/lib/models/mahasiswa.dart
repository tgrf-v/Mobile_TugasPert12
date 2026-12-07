/// Model data mahasiswa untuk integrasi REST API PHP + MySQL.
class Mahasiswa {
  final int id;
  final String nim;
  final String nama;
  final String prodi;
  final int angkatan;
  final String email;

  const Mahasiswa({
    required this.id,
    required this.nim,
    required this.nama,
    required this.prodi,
    required this.angkatan,
    required this.email,
  });

  factory Mahasiswa.fromJson(Map<String, dynamic> json) => Mahasiswa(
    id: (json['id'] as num).toInt(),
    nim: json['nim'] as String,
    nama: json['nama'] as String,
    prodi: json['prodi'] as String,
    angkatan: (json['angkatan'] as num).toInt(),
    email: json['email'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nim': nim,
    'nama': nama,
    'prodi': prodi,
    'angkatan': angkatan,
    'email': email,
  };
}
