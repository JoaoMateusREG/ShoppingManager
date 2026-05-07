import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../models/credit_card_model.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';

const _uuid = Uuid();

class CardFormScreen extends StatefulWidget {
  final CreditCardModel? card;
  const CardFormScreen({super.key, this.card});

  @override
  State<CardFormScreen> createState() => _CardFormScreenState();
}

class _CardFormScreenState extends State<CardFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _bankController;
  late TextEditingController _lastDigitsController;
  late TextEditingController _dueDayController;
  late TextEditingController _closingDayController;
  late TextEditingController _limitController;
  int _selectedColorIndex = 0;

  @override
  void initState() {
    super.initState();
    final c = widget.card;
    _nameController = TextEditingController(text: c?.name ?? '');
    _bankController = TextEditingController(text: c?.bank ?? '');
    _lastDigitsController = TextEditingController(text: c?.lastDigits ?? '');
    _dueDayController = TextEditingController(text: c?.dueDay.toString() ?? '10');
    _closingDayController = TextEditingController(text: c?.defaultClosingDay.toString() ?? '25');
    _limitController = TextEditingController(
      text: c?.creditLimit != null ? c!.creditLimit!.toStringAsFixed(2) : '');
    _selectedColorIndex = int.tryParse(c?.color ?? '0') ?? 0;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bankController.dispose();
    _lastDigitsController.dispose();
    _dueDayController.dispose();
    _closingDayController.dispose();
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<AppProvider>();

    if (widget.card == null) {
      final card = CreditCardModel(
        id: _uuid.v4(),
        name: _nameController.text.trim(),
        bank: _bankController.text.trim().isEmpty ? null : _bankController.text.trim(),
        color: _selectedColorIndex.toString(),
        lastDigits: _lastDigitsController.text.trim().isEmpty
          ? null : _lastDigitsController.text.trim(),
        dueDay: int.parse(_dueDayController.text),
        closingDays: {},
        defaultClosingDay: int.parse(_closingDayController.text),
        createdAt: DateTime.now(),
        creditLimit: _limitController.text.isEmpty
          ? null : double.tryParse(_limitController.text.replaceAll(',', '.')),
      );
      await provider.addCard(card);
    } else {
      final c = widget.card!;
      c.name = _nameController.text.trim();
      c.bank = _bankController.text.trim().isEmpty ? null : _bankController.text.trim();
      c.color = _selectedColorIndex.toString();
      c.lastDigits = _lastDigitsController.text.trim().isEmpty
        ? null : _lastDigitsController.text.trim();
      c.dueDay = int.parse(_dueDayController.text);
      c.defaultClosingDay = int.parse(_closingDayController.text);
      c.creditLimit = _limitController.text.isEmpty
        ? null : double.tryParse(_limitController.text.replaceAll(',', '.'));
      await provider.updateCard(c);
    }

    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Excluir cartão?'),
        content: const Text('Todas as compras deste cartão também serão removidas.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir', style: TextStyle(color: AppTheme.error))),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await context.read<AppProvider>().deleteCard(widget.card!.id);
      Navigator.pop(context, 'deleted');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.card != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Cartão' : 'Novo Cartão'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppTheme.error),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Color selector
            const Text('Cor do cartão',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            const SizedBox(height: 10),
            SizedBox(
              height: 52,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: AppTheme.cardColors.length,
                itemBuilder: (_, i) {
                  final colors = AppTheme.cardColors[i];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColorIndex = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 10),
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: colors),
                        shape: BoxShape.circle,
                        border: _selectedColorIndex == i
                          ? Border.all(color: Colors.white, width: 3)
                          : null,
                      ),
                      child: _selectedColorIndex == i
                        ? const Icon(Icons.check, color: Colors.white, size: 20)
                        : null,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nome do cartão *',
                hintText: 'Ex: Nubank, Itaú Platinum...',
                prefixIcon: Icon(Icons.credit_card, color: AppTheme.textSecondary),
              ),
              validator: (v) => v == null || v.trim().isEmpty ? 'Obrigatório' : null,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _bankController,
              decoration: const InputDecoration(
                labelText: 'Banco (opcional)',
                prefixIcon: Icon(Icons.account_balance_outlined, color: AppTheme.textSecondary),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _lastDigitsController,
              decoration: const InputDecoration(
                labelText: 'Últimos 4 dígitos (opcional)',
                hintText: '0000',
                prefixIcon: Icon(Icons.numbers, color: AppTheme.textSecondary),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _closingDayController,
                    decoration: const InputDecoration(
                      labelText: 'Dia de fechamento padrão *',
                      prefixIcon: Icon(Icons.lock_clock, color: AppTheme.textSecondary),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (v) {
                      final val = int.tryParse(v ?? '');
                      if (val == null || val < 1 || val > 31) return 'Inválido';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _dueDayController,
                    decoration: const InputDecoration(
                      labelText: 'Dia de vencimento *',
                      prefixIcon: Icon(Icons.event, color: AppTheme.textSecondary),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (v) {
                      final val = int.tryParse(v ?? '');
                      if (val == null || val < 1 || val > 31) return 'Inválido';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _limitController,
              decoration: const InputDecoration(
                labelText: 'Limite do cartão (opcional)',
                prefixIcon: Icon(Icons.attach_money, color: AppTheme.textSecondary),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
            ),
            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: _save,
              child: Text(isEditing ? 'Salvar alterações' : 'Criar cartão'),
            ),
          ],
        ),
      ),
    );
  }
}
