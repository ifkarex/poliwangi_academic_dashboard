import 'dart:async';
import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_storage.dart';
import '../widgets/task_tile.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key, this.storage});

  final TaskStorage? storage;

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  late final TaskStorage _storage = widget.storage ?? const TaskStorage();

  List<Task>? _tugas;
  Object? _error;
  bool _sedangMenyimpan = false;

  @override
  void initState() {
    super.initState();
    unawaited(_muat());
  }

  Future<void> _muat() async {
    setState(() {
      _tugas = null;
      _error = null;
    });

    try {
      final List<Task> hasil = await _storage.muat();
      if (!mounted) return;
      setState(() => _tugas = hasil);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
    }
  }

  Future<void> _simpan(List<Task> tugasBaru) async {
    setState(() {
      _tugas = tugasBaru;
      _sedangMenyimpan = true;
    });

    try {
      await _storage.simpan(tugasBaru);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _sedangMenyimpan = false);
      }
    }
  }

  // Aksi untuk menambah tugas baru secara manual
  void _tambahTugasBaru() {
    if (_tugas == null) return;
    final List<Task> daftarBaru = List<Task>.of(_tugas!);
    daftarBaru.add(
      Task(
        id: 'tugas-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Tugas Baru Praktikum',
        course: 'Pemrograman Perangkat Bergerak',
        createdAt: DateTime.now().toIso8601String().substring(0, 10),
      ),
    );
    _simpan(daftarBaru);
  }

  // Aksi untuk mengubah status ceklis (done/undone)
  void _toggleTask(Task task) {
    if (_tugas == null) return;
    final List<Task> daftarBaru = List<Task>.of(_tugas!);
    final int index = daftarBaru.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      daftarBaru[index] = task.copyWith(done: !task.done);
      _simpan(daftarBaru);
    }
  }

  // Aksi untuk simulasi data rusak sesuai instruksi modul
  Future<void> _ujiRusakData() async {
    await _storage.rusakkanUntukDemo();
    await _muat();
  }

  // Aksi reset data
  Future<void> _resetData() async {
    await _storage.hapusSemua();
    await _muat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tugas (Fase A)'),
        actions: [
          if (_sedangMenyimpan)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'rusak') {
                _ujiRusakData();
              } else if (value == 'reset') {
                _resetData();
              } else if (value == 'muat') {
                _muat();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'muat', child: Text('Muat Ulang')),
              const PopupMenuItem(value: 'rusak', child: Text('Rusakkan Data (Demo)')),
              const PopupMenuItem(value: 'reset', child: Text('Reset Data')),
            ],
          ),
        ],
      ),
      body: _tampilansementara(),
      floatingActionButton: FloatingActionButton(
        onPressed: _tambahTugasBaru,
        tooltip: 'Tambah Tugas',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _tampilansementara() {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Terjadi Kesalahan:\n$_error',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red, fontSize: 16),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _resetData,
                child: const Text('Reset / Pulihkan Data'),
              ),
            ],
          ),
        ),
      );
    }

    if (_tugas == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_tugas!.isEmpty) {
      return const Center(child: Text('Belum ada tugas. Tekan tombol + untuk menambah.'));
    }

    return ListView.builder(
      itemCount: _tugas!.length,
      itemBuilder: (BuildContext context, int index) {
        final Task task = _tugas![index];
        return TaskTile(
          task: task,
          onToggle: _toggleTask,
        );
      },
    );
  }
}