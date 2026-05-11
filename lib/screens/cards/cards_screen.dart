import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/credit_card_widget.dart';
import 'card_detail_screen.dart';
import 'card_form_screen.dart';

class CardsScreen extends StatefulWidget {
  const CardsScreen({super.key});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final cards = provider.cards;

    final totalAllCards = cards.fold(0.0, (sum, c) =>
      sum + provider.getTotalForCardAndMonth(c.id, _selectedMonth.year, _selectedMonth.month));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus Cartões'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const CardFormScreen())),
          ),
        ],
      ),
      body: cards.isEmpty
        ? EmptyState(
            emoji: '💳',
            title: 'Nenhum cartão cadastrado',
            subtitle: 'Adicione seu primeiro cartão para começar a gerenciar suas dívidas.',
            actionLabel: 'Adicionar cartão',
            onAction: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const CardFormScreen())),
          )
        : ListView(
            children: [
              MonthNavigator(
                currentMonth: _selectedMonth,
                onChanged: (m) => setState(() => _selectedMonth = m),
              ),

              // Total geral
              GlassCard(
                child: Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        color: AppTheme.accent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.account_balance_wallet_outlined,
                        color: AppTheme.accent, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total geral do mês',
                            style: Theme.of(context).textTheme.bodyMedium),
                          AmountText(totalAllCards, fontSize: 24),
                        ],
                      ),
                    ),
                    Text('${cards.length} cart${cards.length != 1 ? 'ões' : 'ão'}',
                      style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),

              SectionHeader(title: 'CARTÕES'),

              ...cards.map((card) {
                final monthTotal = provider.getTotalForCardAndMonth(
                  card.id, _selectedMonth.year, _selectedMonth.month);
                return GestureDetector(
                  onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => CardDetailScreen(card: card))),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: CreditCardWidget(card: card, monthTotal: monthTotal),
                  ),
                );
              }),

              const SizedBox(height: 32),
            ],
          ),
    );
  }
}
