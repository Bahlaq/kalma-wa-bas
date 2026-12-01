import 'package:flutter/material.dart';

import '../theme/usa94_theme.dart';

class MemberListEditor extends StatefulWidget {
  const MemberListEditor({
    super.key,
    required this.members,
    required this.labelFor,
    required this.onChanged,
    required this.onRemove,
    this.removeLabel = '',
  });

  final List<String> members;
  final String Function(int index) labelFor;
  final void Function(int index, String value) onChanged;
  final void Function(int index) onRemove;
  final String removeLabel;

  @override
  State<MemberListEditor> createState() => _MemberListEditorState();
}

class _MemberListEditorState extends State<MemberListEditor> {
  late List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = [for (final name in widget.members) TextEditingController(text: name)];
  }

  @override
  void didUpdateWidget(MemberListEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.members.length == _controllers.length) return;
    final old = _controllers;
    _controllers = [for (final name in widget.members) TextEditingController(text: name)];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final controller in old) {
        controller.dispose();
      }
    });
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < _controllers.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controllers[i],
                  style: const TextStyle(fontWeight: FontWeight.w700),
                  decoration: InputDecoration(labelText: widget.labelFor(i)),
                  onChanged: (value) => widget.onChanged(i, value),
                ),
              ),
              if (_controllers.length > 1) ...[
                const SizedBox(width: 8),
                IconButton(
                  tooltip: widget.removeLabel,
                  onPressed: () => widget.onRemove(i),
                  icon: const Icon(Icons.close, color: Usa94Colors.red),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
