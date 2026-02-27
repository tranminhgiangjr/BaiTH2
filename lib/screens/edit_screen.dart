import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/storage_service.dart';

class EditScreen extends StatefulWidget {
  final StorageService storage;
  final Note? note;

  const EditScreen({super.key, required this.storage, this.note});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  late TextEditingController _titleCtl;
  late TextEditingController _contentCtl;
  late Note _working;

  @override
  void initState() {
    super.initState();
    _working = widget.note != null ? widget.note! : Note.create();
    _titleCtl = TextEditingController(text: _working.title);
    _contentCtl = TextEditingController(text: _working.content);
  }

  Future<void> _save() async {
    final now = DateTime.now();
    final t = _titleCtl.text.trim();
    final c = _contentCtl.text.trim();
    if (t.isEmpty && c.isEmpty) return; // don't save empty notes
    final updated = Note(id: _working.id, title: t, content: c, updatedAt: now);
    await widget.storage.addOrUpdateNote(updated);
  }

  Future<bool> _onWillPop() async {
    await _save();
    return true;
  }

  @override
  void dispose() {
    _titleCtl.dispose();
    _contentCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(''),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: Theme.of(context).iconTheme,
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: [
              TextField(
                controller: _titleCtl,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Tiêu đề',
                ),
                maxLines: 1,
              ),
              Expanded(
                child: TextField(
                  controller: _contentCtl,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Viết ghi chú...',
                  ),
                  keyboardType: TextInputType.multiline,
                  maxLines: null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
