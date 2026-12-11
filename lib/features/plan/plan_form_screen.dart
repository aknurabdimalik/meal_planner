import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/error_view.dart';
import '../../core/ui/short_date.dart';
import 'meal_plan.dart';
import 'meal_type.dart';
import 'plan_notifier.dart';

class PlanFormScreen extends StatefulWidget {
  const PlanFormScreen({super.key, required this.initial});

  final MealPlan initial;

  @override
  State<PlanFormScreen> createState() => _PlanFormScreenState();
}

class _PlanFormScreenState extends State<PlanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _servings = TextEditingController(
    text: '${widget.initial.servings}',
  );
  late final _notes = TextEditingController(text: widget.initial.notes);
  late final _dateText = TextEditingController(
    text: shortDate(widget.initial.date),
  );
  late DateTime _date = widget.initial.date;
  late MealType _type = widget.initial.mealType;
  bool _saving = false;

  bool get _isNew => widget.initial.id.isEmpty;

  bool get _isDirty =>
      _date != widget.initial.date ||
      _type != widget.initial.mealType ||
      _servings.text != '${widget.initial.servings}' ||
      _notes.text != widget.initial.notes;

  @override
  void dispose() {
    _servings.dispose();
    _notes.dispose();
    _dateText.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, _) => _confirmLeave(didPop),
      child: Scaffold(
        appBar: AppBar(title: Text(_isNew ? 'Добавить в план' : 'Изменить')),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: () => setState(() {}),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                widget.initial.mealName,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              _dateField(),
              const SizedBox(height: 12),
              _typeField(),
              const SizedBox(height: 12),
              _servingsField(),
              const SizedBox(height: 12),
              _notesField(),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Сохранить'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dateField() => TextFormField(
    controller: _dateText,
    readOnly: true,
    onTap: _pickDate,
    decoration: const InputDecoration(
      labelText: 'День',
      prefixIcon: Icon(Icons.event),
      border: OutlineInputBorder(),
    ),
  );

  Widget _typeField() => DropdownButtonFormField<MealType>(
    initialValue: _type,
    decoration: const InputDecoration(
      labelText: 'Приём пищи',
      border: OutlineInputBorder(),
    ),
    items: [
      for (final type in MealType.values)
        DropdownMenuItem(value: type, child: Text(type.label)),
    ],
    onChanged: (type) {
      if (type != null) setState(() => _type = type);
    },
  );

  Widget _servingsField() => TextFormField(
    controller: _servings,
    keyboardType: TextInputType.number,
    textInputAction: TextInputAction.next,
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
    decoration: const InputDecoration(
      labelText: 'Порции',
      border: OutlineInputBorder(),
    ),
    validator: (text) {
      final value = int.tryParse(text ?? '');
      if (value == null) return 'Введите число';
      if (value < 1 || value > 20) return 'От 1 до 20';
      return null;
    },
  );

  Widget _notesField() => TextFormField(
    controller: _notes,
    maxLines: 3,
    maxLength: 200,
    textInputAction: TextInputAction.done,
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
    decoration: const InputDecoration(
      labelText: 'Заметка',
      border: OutlineInputBorder(),
    ),
  );

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_date.year, _date.month, _date.day),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _date = DateTime.utc(picked.year, picked.month, picked.day);
      _dateText.text = shortDate(_date);
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final plan = widget.initial.copyWith(
      date: _date,
      mealType: _type,
      servings: int.parse(_servings.text),
      notes: _notes.text.trim(),
    );
    final result = await context.read<PlanNotifier>().save(plan);
    if (!mounted) return;
    setState(() => _saving = false);

    final error = result.error;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorText(error))));
      return;
    }
    Navigator.pop(context, result.saved);
  }

  Future<void> _confirmLeave(bool didPop) async {
    if (didPop) return;
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Выйти без сохранения?'),
        content: const Text('Изменения пропадут.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Остаться'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Выйти'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.pop(context);
  }
}
