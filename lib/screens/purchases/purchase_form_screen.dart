import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../models/credit_card_model.dart';
import '../../models/purchase_model.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';

const _uuid = Uuid();

class PurchaseFormScreen extends StatefulWidget {
  final CreditCardModel card;
  final PurchaseModel? purchase; // null = create

  const PurchaseFormScreen({super.key, required this.card, this.purchase});

  @override
  State<PurchaseFormScreen> createState() => _PurchaseFormScreenState();
}

class _PurchaseFormScreenState extends State<PurchaseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _descController;
  late TextEditingController _amountController;
  late TextEditingController _installmentsController;
  DateTime _purchaseDate = DateTime.now();
  String? _selectedDependentId;
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    final p = widget.purchase;
    _descController = TextEditingController(text: p?.description ?? '');
    _amountController = TextEditingController(
      text: p != null ? p.totalAmount.toStringAsFixed(2) : '');
    _installmentsController = TextEditingController(
      text: p != null ? p.totalInstallments.toString() : '1');
    _purchaseDate = p?.purchaseDate ?? DateTime.now();
    _selectedDependentId = p?.dependentId;
    _selectedCategoryId = p?.categoryId;
  }

  @override
  void dispose() {
    _descController.dispose();
    _amountController.dispose();
    _installmentsController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (ctx, child) => Theme(
        data: AppTheme.darkTheme,
        child: child!,
      ),
    );
    if (picked != null) setState(() => _purchaseDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<AppProvider>();
    final amount = double.parse(_amountController.text.replaceAll(',', '.'));
    final installments = int.parse(_installmentsController.text);

    final billing = AppProvider.computeFirstBillingMonth(
      purchaseDate: _purchaseDate,
      card: widget.card,
    );

    if (widget.purchase == null) {
      final purchase = PurchaseModel(
        id: _uuid.v4(),
        cardId: widget.card.id,
        description: _descController.text.trim(),
        totalAmount: amount,
        totalInstallments: installments,
        purchaseDate: _purchaseDate,
        dependentId: _selectedDependentId,
        categoryId: _selectedCategoryId,
        createdAt: DateTime.now(),
        firstBillingYear: billing.year,
        firstBillingMonth: billing.month,
      );
      await provider.addPurchase(purchase);
    } else {
      final p = widget.purchase!;
      p.description = _descController.text.trim();
      p.totalAmount = amount;
      p.totalInstallments = installments;
      p.purchaseDate = _purchaseDate;
      p.dependentId = _selectedDependentId;
      p.categoryId = _selectedCategoryId;
      p.firstBillingYear = billing.year;
      p.firstBillingMonth = billing.month;
      await provider.updatePurchase(p);
    }

    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isEditing = widget.purchase != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Compra' : 'Nova Compra'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppTheme.error),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: AppTheme.surface,
                    title: const Text('Excluir compra?'),
                    content: const Text('Esta ação não pode ser desfeita.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancelar')),
                      TextButton(onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Excluir',
                          style: TextStyle(color: AppTheme.error))),
                    ],
                  ),
                );
                if (confirm == true && mounted) {
                  await provider.deletePurchase(widget.purchase!.id);
                  Navigator.pop(context, true);
                }
              },
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Card info
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.divider),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: AppTheme.cardColors[
                          int.tryParse(widget.card.color) ?? 0 %
                          AppTheme.cardColors.length],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.credit_card, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.card.name,
                        style: Theme.of(context).textTheme.titleMedium),
                      Text('Fecha dia ${widget.card.defaultClosingDay} · Vence dia ${widget.card.dueDay}',
                        style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Description
            TextFormField(
              controller: _descController,
              decoration: const InputDecoration(
                labelText: 'Descrição da compra',
                hintText: 'Ex: Supermercado Extra, Netflix...',
                prefixIcon: Icon(Icons.description_outlined, color: AppTheme.textSecondary),
              ),
              validator: (v) => v == null || v.trim().isEmpty ? 'Informe uma descrição' : null,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),

            // Amount
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Valor total (R\$)',
                hintText: '0,00',
                prefixIcon: Icon(Icons.attach_money, color: AppTheme.textSecondary),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              validator: (v) {
                if (v == null || v.isEmpty) return 'Informe o valor';
                final val = double.tryParse(v.replaceAll(',', '.'));
                if (val == null || val <= 0) return 'Valor inválido';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Installments
            TextFormField(
              controller: _installmentsController,
              decoration: const InputDecoration(
                labelText: 'Número de parcelas',
                hintText: '1 = à vista',
                prefixIcon: Icon(Icons.splitscreen, color: AppTheme.textSecondary),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) {
                final val = int.tryParse(v ?? '');
                if (val == null || val < 1) return 'Mínimo 1 parcela';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Purchase date
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.divider),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, color: AppTheme.textSecondary, size: 20),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Data da compra',
                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                        Text(
                          DateFormat('dd/MM/yyyy').format(_purchaseDate),
                          style: const TextStyle(color: AppTheme.textPrimary,
                            fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                  ],
                ),
              ),
            ),

            // Billing preview
            const SizedBox(height: 12),
            Builder(builder: (context) {
              final billing = AppProvider.computeFirstBillingMonth(
                purchaseDate: _purchaseDate,
                card: widget.card,
              );
              final installments = int.tryParse(_installmentsController.text) ?? 1;
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.accent.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppTheme.accent, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Entra na fatura de ${DateFormat('MMMM/yyyy', 'pt_BR').format(DateTime(billing.year, billing.month))}'
                        '${installments > 1 ? ' até ${DateFormat('MMMM/yyyy', 'pt_BR').format(DateTime(billing.year, billing.month + installments - 1))}' : ''}',
                        style: const TextStyle(color: AppTheme.accent, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 16),

            // Dependent
            DropdownButtonFormField<String?>(
              value: _selectedDependentId,
              decoration: const InputDecoration(
                labelText: 'Responsável',
                prefixIcon: Icon(Icons.person_outline, color: AppTheme.textSecondary),
              ),
              dropdownColor: AppTheme.surface,
              items: [
                const DropdownMenuItem(value: null, child: Text('Titular (Eu)')),
                ...provider.dependents.map((d) => DropdownMenuItem(
                  value: d.id,
                  child: Row(
                    children: [
                      Text(d.emoji ?? '👤'),
                      const SizedBox(width: 8),
                      Text(d.name),
                    ],
                  ),
                )),
              ],
              onChanged: (v) => setState(() => _selectedDependentId = v),
            ),
            const SizedBox(height: 16),

            // Category
            DropdownButtonFormField<String?>(
              value: _selectedCategoryId,
              decoration: const InputDecoration(
                labelText: 'Categoria',
                prefixIcon: Icon(Icons.category_outlined, color: AppTheme.textSecondary),
              ),
              dropdownColor: AppTheme.surface,
              items: [
                const DropdownMenuItem(value: null, child: Text('Sem categoria')),
                ...provider.categories.map((c) => DropdownMenuItem(
                  value: c.id,
                  child: Row(
                    children: [
                      Text(c.icon),
                      const SizedBox(width: 8),
                      Text(c.name),
                    ],
                  ),
                )),
              ],
              onChanged: (v) => setState(() => _selectedCategoryId = v),
            ),
            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: _save,
              child: Text(isEditing ? 'Salvar alterações' : 'Adicionar compra'),
            ),
          ],
        ),
      ),
    );
  }
}
