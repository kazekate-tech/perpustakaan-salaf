import 'package:material_ui/material_ui.dart';

import '../../core/tema.dart';

/// Kotak kecil berisi catatan pribadi (di pembaca & di daftar tanda).
class KotakCatatan extends StatelessWidget {
  const KotakCatatan(this.isi, {super.key, this.onTap});
  final String isi;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: WarnaSalaf.emas.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.sticky_note_2_outlined,
                size: 18,
                color: warnaAksen(context),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(isi, style: const TextStyle(fontSize: 15))),
            ],
          ),
        ),
      ),
    );
  }
}
