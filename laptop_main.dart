import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'laptop_model.dart';

void main() {
  runApp(const LaptopCRUD());
}

class LaptopCRUD extends StatelessWidget {
  const LaptopCRUD({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Data Transaksi Laptop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.amber),
        useMaterial3: true,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontWeight: FontWeight.bold),
          bodyMedium: TextStyle(fontWeight: FontWeight.bold),
          bodySmall: TextStyle(fontWeight: FontWeight.bold),
          titleLarge: TextStyle(fontWeight: FontWeight.bold),
          titleMedium: TextStyle(fontWeight: FontWeight.bold),
          titleSmall: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      home: const DataLaptop(),
    );
  }
}

class DataLaptop extends StatefulWidget {
  const DataLaptop({super.key});

  @override
  State<DataLaptop> createState() => _DataLaptopState();
}

class _DataLaptopState extends State<DataLaptop> {
  final _formKey = GlobalKey<FormState>();
  final List<TransaksiLaptop> daftarTransaksi = [];

  final _ctrlNamaPembeli = TextEditingController();
  final _ctrlMerkLaptop = TextEditingController();
  final _ctrlTipeLaptop = TextEditingController();
  final _ctrlSpesifikasi = TextEditingController();
  final _ctrlHarga = TextEditingController();
  final _ctrlTanggal = TextEditingController();

  @override
  void dispose() {
    _ctrlNamaPembeli.dispose();
    _ctrlMerkLaptop.dispose();
    _ctrlTipeLaptop.dispose();
    _ctrlSpesifikasi.dispose();
    _ctrlHarga.dispose();
    _ctrlTanggal.dispose();
    super.dispose();
  }

  void _resetForm() {
    _ctrlNamaPembeli.clear();
    _ctrlMerkLaptop.clear();
    _ctrlTipeLaptop.clear();
    _ctrlSpesifikasi.clear();
    _ctrlHarga.clear();
    _ctrlTanggal.clear();
  }

  void _tampilForm(int? index) {
    _resetForm();

    if (index != null) {
      final transaksi = daftarTransaksi[index];
      _ctrlNamaPembeli.text = transaksi.namaPembeli;
      _ctrlMerkLaptop.text = transaksi.merkLaptop;
      _ctrlTipeLaptop.text = transaksi.tipeLaptop;
      _ctrlSpesifikasi.text = transaksi.spesifikasi;
      _ctrlHarga.text = transaksi.harga.toString();
      _ctrlTanggal.text = transaksi.tanggalTransaksi;
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(index == null ? 'Tambah Transaksi' : 'Edit Transaksi'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildField(
                    controller: _ctrlNamaPembeli,
                    label: 'Nama Pembeli',
                    icon: Icons.person,
                  ),
                  const SizedBox(height: 12),
                  _buildField(
                    controller: _ctrlMerkLaptop,
                    label: 'Merk Laptop',
                    icon: Icons.laptop,
                  ),
                  const SizedBox(height: 12),
                  _buildField(
                    controller: _ctrlTipeLaptop,
                    label: 'Tipe Laptop',
                    icon: Icons.computer,
                  ),
                  const SizedBox(height: 12),
                  _buildField(
                    controller: _ctrlSpesifikasi,
                    label: 'Spesifikasi',
                    icon: Icons.memory,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _ctrlHarga,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Harga',
                      prefixText: 'Rp ',
                      prefixIcon: Icon(Icons.payments),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Harga tidak boleh kosong';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Harga harus berupa angka';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _ctrlTanggal,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Tanggal Transaksi',
                      prefixIcon: Icon(Icons.calendar_today),
                      border: OutlineInputBorder(),
                    ),
                    onTap: () async {
                      final sekarang = DateTime.now();
                      final tanggal = await showDatePicker(
                        context: dialogContext,
                        initialDate: sekarang,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(sekarang.year + 5),
                      );
                      if (tanggal != null) {
                        _ctrlTanggal.text =
                            '${tanggal.day.toString().padLeft(2, '0')}-'
                            '${tanggal.month.toString().padLeft(2, '0')}-'
                            '${tanggal.year}';
                      }
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Tanggal transaksi tidak boleh kosong';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (!_formKey.currentState!.validate()) {
                  return;
                }

                setState(() {
                  final transaksi = TransaksiLaptop(
                    namaPembeli: _ctrlNamaPembeli.text.trim(),
                    merkLaptop: _ctrlMerkLaptop.text.trim(),
                    tipeLaptop: _ctrlTipeLaptop.text.trim(),
                    spesifikasi: _ctrlSpesifikasi.text.trim(),
                    harga: int.parse(_ctrlHarga.text),
                    tanggalTransaksi: _ctrlTanggal.text,
                  );

                  if (index == null) {
                    daftarTransaksi.add(transaksi);
                  } else {
                    daftarTransaksi[index] = transaksi;
                  }
                });

                Navigator.pop(dialogContext);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  void _hapusData(int index) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Data'),
          content: const Text(
            'Apakah Anda yakin ingin menghapus transaksi ini?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                setState(() => daftarTransaksi.removeAt(index));
                Navigator.pop(dialogContext);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label tidak boleh kosong';
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Transaksi Laptop'),
        centerTitle: true,
      ),
      body: daftarTransaksi.isEmpty
          ? const Center(child: Text('Belum ada transaksi laptop'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: daftarTransaksi.length,
              itemBuilder: (context, index) {
                final transaksi = daftarTransaksi[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(child: Icon(Icons.laptop)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${transaksi.merkLaptop} ${transaksi.tipeLaptop}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  Text(transaksi.namaPembeli),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Edit',
                              onPressed: () => _tampilForm(index),
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.orange,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Hapus',
                              onPressed: () => _hapusData(index),
                              icon: const Icon(Icons.delete, color: Colors.red),
                            ),
                          ],
                        ),
                        const Divider(),
                        _itemDetail('Spesifikasi', transaksi.spesifikasi),
                        _itemDetail('Harga', 'Rp ${transaksi.harga}'),
                        _itemDetail('Tanggal', transaksi.tanggalTransaksi),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _tampilForm(null),
        label: const Text('Tambah Transaksi'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}

Widget _itemDetail(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 100, child: Text('$label:')),
        Expanded(child: Text(value)),
      ],
    ),
  );
}
