import 'package:material_ui/material_ui.dart';

import '../../core/teks_arab.dart';

enum AksiParagraf { bookmark, catatan, salin }

/// Lembar pilihan saat paragraf ditekan lama.
Future<AksiParagraf?> pilihAksiParagraf(
  BuildContext context, {
  required String teks,
  required bool bertanda,
  required bool bercatatan,
}) {
  return showModalBottomSheet<AksiParagraf>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: TeksArabSorot(
                teks,
                rentang: const [],
                maxLines: 2,
                style: const TextStyle(fontSize: 18),
              ),
            ),
            const Divider(),
            ListTile(
              key: const Key('aksi-bookmark'),
              leading: Icon(
                bertanda ? Icons.bookmark_remove : Icons.bookmark_add_outlined,
              ),
              title: Text(bertanda ? 'Hapus tanda' : 'Tandai paragraf ini'),
              onTap: () => Navigator.pop(context, AksiParagraf.bookmark),
            ),
            ListTile(
              key: const Key('aksi-catatan'),
              leading: const Icon(Icons.edit_note),
              title: Text(bercatatan ? 'Ubah catatan' : 'Tulis catatan'),
              onTap: () => Navigator.pop(context, AksiParagraf.catatan),
            ),
            ListTile(
              key: const Key('aksi-salin'),
              leading: const Icon(Icons.copy),
              title: const Text('Salin teks'),
              onTap: () => Navigator.pop(context, AksiParagraf.salin),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Dialog menulis/mengubah catatan. Hasil: teks baru, '' = hapus,
/// null = batal.
Future<String?> dialogCatatan(BuildContext context, {String? awal}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _DialogCatatan(awal: awal),
    );

class _DialogCatatan extends StatefulWidget {
  const _DialogCatatan({this.awal});
  final String? awal;

  @override
  State<_DialogCatatan> createState() => _DialogCatatanState();
}

class _DialogCatatanState extends State<_DialogCatatan> {
  late final _kolom = TextEditingController(text: widget.awal ?? '');

  @override
  void dispose() {
    _kolom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.awal == null ? 'Tulis catatan' : 'Ubah catatan'),
      content: TextField(
        key: const Key('kolom-catatan'),
        controller: _kolom,
        autofocus: true,
        minLines: 3,
        maxLines: 8,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'Catatan pribadi untuk paragraf ini…',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        if (widget.awal != null)
          TextButton(
            key: const Key('hapus-catatan'),
            onPressed: () => Navigator.pop(context, ''),
            child: const Text('Hapus'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('simpan-catatan'),
          onPressed: () => Navigator.pop(context, _kolom.text),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
