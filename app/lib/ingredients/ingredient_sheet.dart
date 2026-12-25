import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import 'ingredient.dart';

/// What the user did in the sheet. A null [item] means "remove".
typedef IngredientEdit = ({Ingredient? item});

Future<IngredientEdit?> showIngredientSheet(
  BuildContext context, [
  Ingredient? initial,
]) => showModalBottomSheet<IngredientEdit>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _IngredientSheet(initial),
);

class _IngredientSheet extends StatefulWidget {
  const _IngredientSheet(this.initial);

  final Ingredient? initial;

  @override
  State<_IngredientSheet> createState() => _IngredientSheetState();
}

class _IngredientSheetState extends State<_IngredientSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _amount = TextEditingController(
    text: formatAmount(widget.initial?.amount ?? 1),
  );
  late String _unit = widget.initial?.unit ?? ingredientUnits.first;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, (
      item: Ingredient(
        name: _name.text.trim(),
        amount: parseAmount(_amount.text)!,
        unit: _unit,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    // Keeps the buttons above the keyboard and the system navigation bar.
    padding: EdgeInsets.fromLTRB(
      20,
      24,
      20,
      16 +
          MediaQuery.viewInsetsOf(context).bottom +
          MediaQuery.paddingOf(context).bottom,
    ),
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.initial == null
                ? 'Adicionar ingrediente'
                : 'Corrigir ingrediente',
            style: context.text.titleMedium,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _name,
            autofocus: widget.initial == null,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Nome'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Escreve o nome do ingrediente'
                : null,
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _amount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Quantidade'),
                  validator: (value) => parseAmount(value ?? '') == null
                      ? 'Usa um número maior que 0'
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _unit,
                  isExpanded: true,
                  dropdownColor: context.colors.surface,
                  decoration: const InputDecoration(labelText: 'Unidade'),
                  items: [
                    for (final unit in ingredientUnits)
                      DropdownMenuItem(value: unit, child: Text(unit)),
                  ],
                  onChanged: (value) => _unit = value ?? _unit,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _save, child: const Text('Guardar')),
          if (widget.initial != null)
            TextButton(
              onPressed: () => Navigator.pop(context, (item: null)),
              child: const Text('Remover'),
            ),
        ],
      ),
    ),
  );
}
