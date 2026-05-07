import 'package:hive/hive.dart';

part 'purchase_model.g.dart';

@HiveType(typeId: 3)
class PurchaseModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String cardId;

  @HiveField(2)
  late String description;

  @HiveField(3)
  late double totalAmount;

  @HiveField(4)
  late int totalInstallments; // 1 = à vista

  @HiveField(5)
  late DateTime purchaseDate;

  @HiveField(6)
  late String? dependentId; // null = titular

  @HiveField(7)
  late String? categoryId;

  @HiveField(8)
  late DateTime createdAt;

  // Computed: em qual mês/ano a primeira parcela cai
  // baseado na data de compra vs fechamento do cartão
  @HiveField(9)
  late int firstBillingYear;

  @HiveField(10)
  late int firstBillingMonth;

  PurchaseModel({
    required this.id,
    required this.cardId,
    required this.description,
    required this.totalAmount,
    required this.totalInstallments,
    required this.purchaseDate,
    this.dependentId,
    this.categoryId,
    required this.createdAt,
    required this.firstBillingYear,
    required this.firstBillingMonth,
  });

  double get installmentAmount => totalAmount / totalInstallments;

  /// Retorna o valor da parcela para um dado mês/ano (0 se não houver)
  double installmentForMonth(int year, int month) {
    final billingStart = DateTime(firstBillingYear, firstBillingMonth);
    final target = DateTime(year, month);
    final diff = (target.year - billingStart.year) * 12 +
        (target.month - billingStart.month);
    if (diff < 0 || diff >= totalInstallments) return 0;
    return installmentAmount;
  }

  /// Retorna o número da parcela para um dado mês (null se não houver)
  int? installmentNumberForMonth(int year, int month) {
    final billingStart = DateTime(firstBillingYear, firstBillingMonth);
    final target = DateTime(year, month);
    final diff = (target.year - billingStart.year) * 12 +
        (target.month - billingStart.month);
    if (diff < 0 || diff >= totalInstallments) return null;
    return diff + 1;
  }
}
