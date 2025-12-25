import 'package:flutter/material.dart';
import 'db_helper.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: HalamanUtama()
  ));
}

class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key});

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  List<Map<String, dynamic>> _catatan = [];
  bool _sedangLoading = true;

  final TextEditingController _judulController = TextEditingController();
  final TextEditingController _isiController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() async {
    final data = await SQLHelper.ambilSemuaCatatan();
    setState(() {
      _catatan = data;
      _sedangLoading = false;
    });
  }

  // --- FUNGSI CRUD ---

  Future<void> _tambahData() async {
    await SQLHelper.tambahCatatan(_judulController.text, _isiController.text);
    _refreshData();
  }

  Future<void> _ubahData(int id) async {
    await SQLHelper.ubahCatatan(id, _judulController.text, _isiController.text);
    _refreshData();
  }

  void _hapusData(int id) async {
    await SQLHelper.hapusCatatan(id);
    
    // PERBAIKAN 1: Cek mounted sebelum pakai context
    if (!mounted) return; 
    
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Berhasil dihapus!'),
      backgroundColor: Colors.redAccent,
    ));
    _refreshData();
  }

  void _tampilkanForm(int? id) async {
    if (id != null) {
      final dataLama = _catatan.firstWhere((element) => element['id'] == id);
      _judulController.text = dataLama['judul'];
      _isiController.text = dataLama['isi'];
    } else {
      _judulController.text = '';
      _isiController.text = '';
    }

    showModalBottomSheet(
      context: context,
      elevation: 5,
      isScrollControlled: true,
      builder: (_) => Container(
        padding: EdgeInsets.only(
          top: 15, left: 15, right: 15,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            TextField(
              controller: _judulController,
              decoration: const InputDecoration(hintText: 'Judul Catatan'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _isiController,
              decoration: const InputDecoration(hintText: 'Isi Catatan'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                if (id == null) {
                  await _tambahData(); 
                } else {
                  await _ubahData(id); 
                }
                
                _judulController.clear();
                _isiController.clear();

                if (!mounted) return;
                
                Navigator.of(context).pop();
              },
              child: Text(id == null ? 'Buat Baru' : 'Update Data'),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catatan Saku (CRUD)')),
      body: _sedangLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _catatan.length,
              itemBuilder: (context, index) => Card(
                color: Colors.orange[50],
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text(_catatan[index]['judul'],
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(_catatan[index]['isi']),
                  trailing: SizedBox(
                    width: 100,
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _tampilkanForm(_catatan[index]['id']),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _hapusData(_catatan[index]['id']),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _tampilkanForm(null), 
      ),
    );
  }
}