import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../storage/notes_storage.dart';

class NoteEditor extends StatefulWidget {
  final NoteModel? note;

  const NoteEditor({super.key, this.note});

  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> {
  late TextEditingController titleController;
  late TextEditingController contentController;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.note?.title ?? "");
    contentController = TextEditingController(text: widget.note?.content ?? "");
  }

  Future<void> save() async {
    final notes = await NotesStorage.loadNotes();
    final now = DateFormat("yyyy-MM-dd").format(DateTime.now());

    if (widget.note == null) {
      notes.add(
        NoteModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: titleController.text.isEmpty
              ? "بدون عنوان"
              : titleController.text,
          content: contentController.text,
          date: now,
        ),
      );
    } else {
      final index = notes.indexWhere((n) => n.id == widget.note!.id);
      notes[index] = NoteModel(
        id: widget.note!.id,
        title:
            titleController.text.isEmpty ? "بدون عنوان" : titleController.text,
        content: contentController.text,
        date: now,
      );
    }

    await NotesStorage.saveNotes(notes);
    Navigator.pop(context);
  }

  Future<void> deleteNote() async {
    if (widget.note == null) return;

    final notes = await NotesStorage.loadNotes();

    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1D),
        title: const Text("تأكيد الحذف", style: TextStyle(color: Colors.white)),
        content: const Text(
          "عايز تحذف المذكرة دي؟",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            child: const Text("إلغاء", style: TextStyle(color: Colors.white)),
            onPressed: () => Navigator.pop(context, false),
          ),
          TextButton(
            child: const Text("حذف", style: TextStyle(color: Colors.redAccent)),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    notes.removeWhere((n) => n.id == widget.note!.id);
    await NotesStorage.saveNotes(notes);

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.note != null;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF0D0D0F),
            Color(0xFF1A1A2E),
            Color(0xFF16213E),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(isEditing ? "تعديل مذكرة" : "مذكرة جديدة"),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            if (isEditing)
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: deleteNote,
              ),
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: save,
            )
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              TextField(
                controller: titleController,
                style: const TextStyle(color: Colors.white, fontSize: 20),
                decoration: InputDecoration(
                  hintText: "عنوان المذكرة…",
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: Colors.white10,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: TextField(
                  controller: contentController,
                  maxLines: null,
                  expands: true,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                  decoration: InputDecoration(
                    hintText: "اكتب مذكرتك هنا…",
                    hintStyle: const TextStyle(color: Colors.white38),
                    filled: true,
                    fillColor: Colors.white10,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
