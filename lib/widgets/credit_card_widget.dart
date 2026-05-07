import 'package:flutter/material.dart';
import '../models/credit_card_model.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class CreditCardWidget extends StatelessWidget {
  final CreditCardModel card;
  final double? monthTotal;
  final VoidCallback? onTap;
  final bool selected;

  const CreditCardWidget({
    super.key,
    required this.card,
    this.monthTotal,
    this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorIndex = int.tryParse(card.color) ?? 0;
    final colors = AppTheme.cardColors[colorIndex % AppTheme.cardColors.length];

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        width: 300,
        height: 170,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: selected
              ? Border.all(color: Colors.white.withOpacity(0.8), width: 2.5)
              : null,
          boxShadow: [
            BoxShadow(
              color: colors[0].withOpacity(0.4),
              blurRadius: 20, offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Background circles
            Positioned(
              top: -30, right: -30,
              child: Container(
                width: 130, height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
            ),
            Positioned(
              bottom: -20, left: 60,
              child: Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(card.name,
                              style: const TextStyle(
                                color: Colors.white, fontSize: 16,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Poppins',
                              ),
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                            ),
                            if (card.bank != null)
                              Text(card.bank!,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                  fontSize: 12, fontFamily: 'Poppins',
                                ),
                              ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Fecha dia ${card.defaultClosingDay}',
                          style: const TextStyle(
                            color: Colors.white, fontSize: 11,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  if (card.lastDigits != null)
                    Text(
                      '•••• •••• •••• ${card.lastDigits}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14, letterSpacing: 2,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('VENCIMENTO',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 10, letterSpacing: 1,
                              fontFamily: 'Poppins',
                            ),
                          ),
                          Text('Dia ${card.dueDay}',
                            style: const TextStyle(
                              color: Colors.white, fontSize: 13,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      if (monthTotal != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('FATURA DO MÊS',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.6),
                                fontSize: 10, letterSpacing: 1,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            AmountText(monthTotal!,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
