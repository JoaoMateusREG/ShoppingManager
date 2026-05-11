import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/credit_card_model.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/credit_card_widget.dart';
import '../purchases/purchase_form_screen.dart';
import 'card_form_screen.dart';

enum PurchaseSortOption {
  date,
  description,
  value,
  dependent,
}

class CardDetailScreen extends StatefulWidget {
  final CreditCardModel card;
  const CardDetailScreen({super.key, required this.card});

  @override
  State<CardDetailScreen> createState() => _CardDetailScreenState();
}

class _CardDetailScreenState extends State<CardDetailScreen> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  PurchaseSortOption _sortOption = PurchaseSortOption.date;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final card = provider.getCardById(widget.card.id) ?? widget.card;
    final purchases = provider.getPurchasesForCardAndMonth(
      card.id, _selectedMonth.year, _selectedMonth.month);
    final total = provider.getTotalForCardAndMonth(
      card.id, _selectedMonth.year, _selectedMonth.month);

    purchases.sort((a, b) {
      if (_sortOption == PurchaseSortOption.description) {
        return a.description.toLowerCase().compareTo(b.description.toLowerCase());
      } else if (_sortOption == PurchaseSortOption.value) {
        final valA = a.installmentForMonth(_selectedMonth.year, _selectedMonth.month);
        final valB = b.installmentForMonth(_selectedMonth.year, _selectedMonth.month);
        return valB.compareTo(valA);
      } else if (_sortOption == PurchaseSortOption.dependent) {
        if (a.dependentId == null && b.dependentId != null) return -1;
        if (a.dependentId != null && b.dependentId == null) return 1;
        final depA = provider.getDependentById(a.dependentId)?.name.toLowerCase() ?? '';
        final depB = provider.getDependentById(b.dependentId)?.name.toLowerCase() ?? '';
        return depA.compareTo(depB);
      } else {
        return b.purchaseDate.compareTo(a.purchaseDate);
      }
    });

    final closingDay = card.getClosingDay(_selectedMonth.year, _selectedMonth.month);

    return Scaffold(
      appBar: AppBar(
        title: Text(card.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => CardFormScreen(card: card))),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => PurchaseFormScreen(card: card))),
        icon: const Icon(Icons.add),
        label: const Text('Nova compra'),
      ),
      body: ListView(
        children: [
          // Card widget
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: CreditCardWidget(card: card, monthTotal: total),
          ),

          // Month navigator
          MonthNavigator(
            currentMonth: _selectedMonth,
            onChanged: (m) => setState(() => _selectedMonth = m),
          ),

          // Closing day info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 14, color: AppTheme.textSecondary),
                const SizedBox(width: 6),
                Text('Fechamento: dia $closingDay · Vencimento: dia ${card.dueDay}',
                  style: Theme.of(context).textTheme.bodyMedium),
                const Spacer(),
                GestureDetector(
                  onTap: () => _editClosingDay(context, card, _selectedMonth),
                  child: const Text('Alterar',
                    style: TextStyle(color: AppTheme.accent, fontSize: 13,
                      fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),

          // Total
          GlassCard(
            child: Row(
              children: [
                const Icon(Icons.receipt_long, color: AppTheme.accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total da fatura',
                        style: Theme.of(context).textTheme.bodyMedium),
                      AmountText(total, fontSize: 22),
                    ],
                  ),
                ),
                Text('${purchases.length} compra${purchases.length != 1 ? 's' : ''}',
                  style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),

          // Purchases list
          SectionHeader(
            title: 'COMPRAS',
            trailing: PopupMenuButton<PurchaseSortOption>(
              icon: const Icon(Icons.sort, color: AppTheme.textSecondary, size: 20),
              initialValue: _sortOption,
              onSelected: (option) => setState(() => _sortOption = option),
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: PurchaseSortOption.dependent,
                  child: Text('Agrupar por titular'),
                ),
                PopupMenuItem(
                  value: PurchaseSortOption.date,
                  child: Text('Ordenar por data'),
                ),
                PopupMenuItem(
                  value: PurchaseSortOption.description,
                  child: Text('Ordenar por descrição'),
                ),
                PopupMenuItem(
                  value: PurchaseSortOption.value,
                  child: Text('Ordenar por valor'),
                ),
              ],
            ),
          ),
          if (purchases.isEmpty)
            EmptyState(
              emoji: '🛍️',
              title: 'Nenhuma compra neste mês',
              subtitle: 'Toque no botão abaixo para registrar uma compra neste cartão.',
            )
          else
            ...purchases.map((purchase) {
              final dep = provider.getDependentById(purchase.dependentId);
              final cat = provider.getCategoryById(purchase.categoryId);
              final installNum = purchase.installmentNumberForMonth(
                _selectedMonth.year, _selectedMonth.month);
              final amount = purchase.installmentForMonth(
                _selectedMonth.year, _selectedMonth.month);

              return Slidable(
                key: ValueKey(purchase.id),
                endActionPane: ActionPane(
                  motion: const DrawerMotion(),
                  children: [
                    SlidableAction(
                      onPressed: (_) => Navigator.push(context,
                        MaterialPageRoute(builder: (_) =>
                          PurchaseFormScreen(card: card, purchase: purchase))),
                      backgroundColor: AppTheme.accent,
                      foregroundColor: Colors.white,
                      icon: Icons.edit,
                      label: 'Editar',
                    ),
                    SlidableAction(
                      onPressed: (_) async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: AppTheme.surface,
                            title: const Text('Excluir compra?'),
                            content: Text('"${purchase.description}"'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Cancelar')),
                              TextButton(onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Excluir',
                                  style: TextStyle(color: AppTheme.error))),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          await context.read<AppProvider>().deletePurchase(purchase.id);
                        }
                      },
                      backgroundColor: AppTheme.error,
                      foregroundColor: Colors.white,
                      icon: Icons.delete,
                      label: 'Excluir',
                    ),
                  ],
                ),
                child: GlassCard(
                  onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) =>
                      PurchaseFormScreen(card: card, purchase: purchase))),
                  child: Row(
                    children: [
                      // Category icon
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          color: cat != null
                            ? AppTheme.hexToColor(cat.color).withOpacity(0.2)
                            : AppTheme.surfaceLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(cat?.icon ?? '📦',
                            style: const TextStyle(fontSize: 22)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(purchase.description,
                              style: Theme.of(context).textTheme.titleMedium,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                            Row(
                              children: [
                                if (dep != null) ...[
                                  Text('${dep.emoji ?? '👤'} ${dep.name}',
                                    style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(fontSize: 12)),
                                  const Text(' · ',
                                    style: TextStyle(color: AppTheme.textSecondary)),
                                ],
                                Text(
                                  DateFormat('dd/MM/yy').format(purchase.purchaseDate),
                                  style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          AmountText(amount, fontSize: 15),
                          if (purchase.totalInstallments > 1)
                            Text(
                              '${installNum}x de ${currencyFormat.format(purchase.installmentAmount)}',
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Future<void> _editClosingDay(BuildContext context, CreditCardModel card, DateTime month) async {
    final controller = TextEditingController(
      text: card.getClosingDay(month.year, month.month).toString());
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: Text('Fechamento de ${DateFormat('MMMM/yyyy', 'pt_BR').format(month)}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Dia de fechamento'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, int.tryParse(controller.text)),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (result != null && result >= 1 && result <= 31) {
      card.setClosingDay(month.year, month.month, result);
      await context.read<AppProvider>().updateCard(card);
    }
  }
}
