import 'package:hive/hive.dart';

part 'credit_card_model.g.dart';

@HiveType(typeId: 2)
class CreditCardModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String? bank;

  @HiveField(3)
  late String color; // hex

  @HiveField(4)
  late String? lastDigits;

  @HiveField(5)
  late int dueDay; // dia de vencimento (fixo para todos os meses)

  @HiveField(6)
  late Map<String, int> closingDays;
  // key: "YYYY-MM" -> dia de fechamento daquele mês
  // ex: {"2024-01": 25, "2024-02": 25}

  @HiveField(7)
  late int defaultClosingDay; // padrão quando não especificado

  @HiveField(8)
  late DateTime createdAt;

  @HiveField(9)
  late double? creditLimit;

  CreditCardModel({
    required this.id,
    required this.name,
    this.bank,
    required this.color,
    this.lastDigits,
    required this.dueDay,
    required this.closingDays,
    required this.defaultClosingDay,
    required this.createdAt,
    this.creditLimit,
  });

  int getClosingDay(int year, int month) {
    final key = '$year-${month.toString().padLeft(2, '0')}';
    return closingDays[key] ?? defaultClosingDay;
  }

  void setClosingDay(int year, int month, int day) {
    final key = '$year-${month.toString().padLeft(2, '0')}';
    closingDays[key] = day;
  }
}
