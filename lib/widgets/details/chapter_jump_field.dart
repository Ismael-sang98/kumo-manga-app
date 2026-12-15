import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Champ de saut rapide par numéro de chapitre (`1050`, `12.5`).
class ChapterJumpField extends StatefulWidget {
  const ChapterJumpField({super.key, required this.onJump});

  final ValueChanged<String> onJump;

  @override
  State<ChapterJumpField> createState() => _ChapterJumpFieldState();
}

class _ChapterJumpFieldState extends State<ChapterJumpField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    FocusScope.of(context).unfocus();
    widget.onJump(text);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return TextField(
      controller: _controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.go,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
      onSubmitted: (_) => _submit(),
      decoration: InputDecoration(
        isDense: true,
        hintText: 'Aller au chapitre n°…',
        prefixIcon: const Icon(Icons.numbers_rounded, size: 20),
        suffixIcon: IconButton(
          tooltip: 'Aller au chapitre',
          onPressed: _submit,
          icon: const Icon(Icons.arrow_forward_rounded),
        ),
        filled: true,
        fillColor: colorScheme.surfaceContainer,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
