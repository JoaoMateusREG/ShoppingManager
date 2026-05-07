import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../models/category_model.dart';
import '../models/credit_card_model.dart';
import '../models/dependent_model.dart';
import '../models/purchase_model.dart';

const _uuid = Uuid();

class AppProvider extends ChangeNotifier {
  late Box<CategoryModel> _categoryBox;
  late Box<DependentModel> _dependentBox;
  late Box<CreditCardModel> _cardBox;
  late Box<PurchaseModel> _purchaseBox;

  bool _initialized = false;
  bool get initialized => _initialized;

  List<CategoryModel> get categories => _categoryBox.values.toList();
  List<DependentModel> get dependents => _dependentBox.values.toList();
  List<CreditCardModel> get cards => _cardBox.values.toList();
  List<PurchaseModel> get purchases => _purchaseBox.values.toList();

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(CategoryModelAdapter());
    Hive.registerAdapter(DependentModelAdapter());
    Hive.registerAdapter(CreditCardModelAdapter());
    Hive.registerAdapter(PurchaseModelAdapter());

    _categoryBox = await Hive.openBox<CategoryModel>('categories');
    _dependentBox = await Hive.openBox<DependentModel>('dependents');
    _cardBox = await Hive.openBox<CreditCardModel>('cards');
    _purchaseBox = await Hive.openBox<PurchaseModel>('purchases');

    // Seed default categories if empty
    if (_categoryBox.isEmpty) {
      await _seedCategories();
    }

    _initialized = true;
    notifyListeners();
  }

  Future<void> _seedCategories() async {
    final defaults = [
      CategoryModel(id: _uuid.v4(), name: 'Alimentação', icon: '🍽️', color: '#FF6B35', createdAt: DateTime.now()),
      CategoryModel(id: _uuid.v4(), name: 'Transporte', icon: '🚗', color: '#4ECDC4', createdAt: DateTime.now()),
      CategoryModel(id: _uuid.v4(), name: 'Moradia', icon: '🏠', color: '#45B7D1', createdAt: DateTime.now()),
      CategoryModel(id: _uuid.v4(), name: 'Saúde', icon: '💊', color: '#96CEB4', createdAt: DateTime.now()),
      CategoryModel(id: _uuid.v4(), name: 'Educação', icon: '📚', color: '#FFEAA7', createdAt: DateTime.now()),
      CategoryModel(id: _uuid.v4(), name: 'Lazer', icon: '🎮', color: '#DDA0DD', createdAt: DateTime.now()),
      CategoryModel(id: _uuid.v4(), name: 'Vestuário', icon: '👗', color: '#F0A500', createdAt: DateTime.now()),
      CategoryModel(id: _uuid.v4(), name: 'Outros', icon: '📦', color: '#95A5A6', createdAt: DateTime.now()),
    ];
    for (final c in defaults) {
      await _categoryBox.put(c.id, c);
    }
  }

  // ─── CATEGORIES ───────────────────────────────────────────────
  Future<void> addCategory(CategoryModel cat) async {
    await _categoryBox.put(cat.id, cat);
    notifyListeners();
  }

  Future<void> updateCategory(CategoryModel cat) async {
    await cat.save();
    notifyListeners();
  }

  Future<void> deleteCategory(String id) async {
    await _categoryBox.delete(id);
    notifyListeners();
  }

  CategoryModel? getCategoryById(String? id) {
    if (id == null) return null;
    return _categoryBox.get(id);
  }

  // ─── DEPENDENTS ───────────────────────────────────────────────
  Future<void> addDependent(DependentModel dep) async {
    await _dependentBox.put(dep.id, dep);
    notifyListeners();
  }

  Future<void> updateDependent(DependentModel dep) async {
    await dep.save();
    notifyListeners();
  }

  Future<void> deleteDependent(String id) async {
    await _dependentBox.delete(id);
    notifyListeners();
  }

  DependentModel? getDependentById(String? id) {
    if (id == null) return null;
    return _dependentBox.get(id);
  }

  // ─── CREDIT CARDS ─────────────────────────────────────────────
  Future<void> addCard(CreditCardModel card) async {
    await _cardBox.put(card.id, card);
    notifyListeners();
  }

  Future<void> updateCard(CreditCardModel card) async {
    await card.save();
    notifyListeners();
  }

  Future<void> deleteCard(String id) async {
    // Delete related purchases
    final toDelete = _purchaseBox.values.where((p) => p.cardId == id).map((p) => p.id).toList();
    for (final pid in toDelete) {
      await _purchaseBox.delete(pid);
    }
    await _cardBox.delete(id);
    notifyListeners();
  }

  CreditCardModel? getCardById(String? id) {
    if (id == null) return null;
    return _cardBox.get(id);
  }

  // ─── PURCHASES ────────────────────────────────────────────────
  Future<void> addPurchase(PurchaseModel purchase) async {
    await _purchaseBox.put(purchase.id, purchase);
    notifyListeners();
  }

  Future<void> updatePurchase(PurchaseModel purchase) async {
    await purchase.save();
    notifyListeners();
  }

  Future<void> deletePurchase(String id) async {
    await _purchaseBox.delete(id);
    notifyListeners();
  }

  List<PurchaseModel> getPurchasesForCard(String cardId) {
    return _purchaseBox.values.where((p) => p.cardId == cardId).toList();
  }

  List<PurchaseModel> getPurchasesForCardAndMonth(String cardId, int year, int month) {
    return _purchaseBox.values.where((p) {
      if (p.cardId != cardId) return false;
      return p.installmentForMonth(year, month) > 0;
    }).toList();
  }

  double getTotalForCardAndMonth(String cardId, int year, int month) {
    return getPurchasesForCardAndMonth(cardId, year, month)
        .fold(0.0, (sum, p) => sum + p.installmentForMonth(year, month));
  }

  double getTotalForDependentAndMonth(String? dependentId, int year, int month) {
    return _purchaseBox.values
        .where((p) => p.dependentId == dependentId)
        .fold(0.0, (sum, p) => sum + p.installmentForMonth(year, month));
  }

  double getTotalForDependentAllCards(String? dependentId, int year, int month) {
    return getTotalForDependentAndMonth(dependentId, year, month);
  }

  /// Retorna o total por dependente num mês, agrupado por cartão
  Map<String, double> getBreakdownByCardForDependent(String? dependentId, int year, int month) {
    final result = <String, double>{};
    for (final card in cards) {
      final total = _purchaseBox.values
          .where((p) => p.cardId == card.id && p.dependentId == dependentId)
          .fold(0.0, (sum, p) => sum + p.installmentForMonth(year, month));
      if (total > 0) result[card.id] = total;
    }
    return result;
  }

  // ─── HELPER: compute first billing month ─────────────────────
  /// Dada a data da compra e o cartão, calcula o mês de início da cobrança
  static ({int year, int month}) computeFirstBillingMonth({
    required DateTime purchaseDate,
    required CreditCardModel card,
  }) {
    final closingDay = card.getClosingDay(purchaseDate.year, purchaseDate.month);

    // Se a compra foi ANTES ou NO dia de fechamento, vai na fatura do mês atual
    // Se foi DEPOIS do fechamento, vai na fatura do próximo mês
    if (purchaseDate.day <= closingDay) {
      return (year: purchaseDate.year, month: purchaseDate.month);
    } else {
      final next = DateTime(purchaseDate.year, purchaseDate.month + 1);
      return (year: next.year, month: next.month);
    }
  }

  // ─── EXPORT / IMPORT ─────────────────────────────────────────
  Future<void> exportData() async {
    final data = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'categories': categories.map((c) => {
        'id': c.id, 'name': c.name, 'icon': c.icon,
        'color': c.color, 'createdAt': c.createdAt.toIso8601String(),
      }).toList(),
      'dependents': dependents.map((d) => {
        'id': d.id, 'name': d.name, 'emoji': d.emoji,
        'color': d.color, 'createdAt': d.createdAt.toIso8601String(),
      }).toList(),
      'cards': cards.map((c) => {
        'id': c.id, 'name': c.name, 'bank': c.bank, 'color': c.color,
        'lastDigits': c.lastDigits, 'dueDay': c.dueDay,
        'closingDays': c.closingDays, 'defaultClosingDay': c.defaultClosingDay,
        'createdAt': c.createdAt.toIso8601String(), 'creditLimit': c.creditLimit,
      }).toList(),
      'purchases': purchases.map((p) => {
        'id': p.id, 'cardId': p.cardId, 'description': p.description,
        'totalAmount': p.totalAmount, 'totalInstallments': p.totalInstallments,
        'purchaseDate': p.purchaseDate.toIso8601String(),
        'dependentId': p.dependentId, 'categoryId': p.categoryId,
        'createdAt': p.createdAt.toIso8601String(),
        'firstBillingYear': p.firstBillingYear,
        'firstBillingMonth': p.firstBillingMonth,
      }).toList(),
    };

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/dividas_backup_${DateTime.now().millisecondsSinceEpoch}.json');
    await file.writeAsString(jsonEncode(data));
    await Share.shareXFiles([XFile(file.path)], text: 'Backup - Gerenciador de Dívidas');
  }

  Future<bool> importData(String jsonContent) async {
    try {
      final data = jsonDecode(jsonContent) as Map<String, dynamic>;

      // Clear all
      await _categoryBox.clear();
      await _dependentBox.clear();
      await _cardBox.clear();
      await _purchaseBox.clear();

      // Categories
      for (final c in (data['categories'] as List)) {
        final cat = CategoryModel(
          id: c['id'], name: c['name'], icon: c['icon'],
          color: c['color'], createdAt: DateTime.parse(c['createdAt']),
        );
        await _categoryBox.put(cat.id, cat);
      }

      // Dependents
      for (final d in (data['dependents'] as List)) {
        final dep = DependentModel(
          id: d['id'], name: d['name'], emoji: d['emoji'],
          color: d['color'], createdAt: DateTime.parse(d['createdAt']),
        );
        await _dependentBox.put(dep.id, dep);
      }

      // Cards
      for (final c in (data['cards'] as List)) {
        final card = CreditCardModel(
          id: c['id'], name: c['name'], bank: c['bank'], color: c['color'],
          lastDigits: c['lastDigits'], dueDay: c['dueDay'],
          closingDays: (c['closingDays'] as Map).cast<String, int>(),
          defaultClosingDay: c['defaultClosingDay'],
          createdAt: DateTime.parse(c['createdAt']),
          creditLimit: c['creditLimit']?.toDouble(),
        );
        await _cardBox.put(card.id, card);
      }

      // Purchases
      for (final p in (data['purchases'] as List)) {
        final purchase = PurchaseModel(
          id: p['id'], cardId: p['cardId'], description: p['description'],
          totalAmount: (p['totalAmount'] as num).toDouble(),
          totalInstallments: p['totalInstallments'],
          purchaseDate: DateTime.parse(p['purchaseDate']),
          dependentId: p['dependentId'], categoryId: p['categoryId'],
          createdAt: DateTime.parse(p['createdAt']),
          firstBillingYear: p['firstBillingYear'],
          firstBillingMonth: p['firstBillingMonth'],
        );
        await _purchaseBox.put(purchase.id, purchase);
      }

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Import error: $e');
      return false;
    }
  }
}
