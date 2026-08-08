import '../models/transaction.dart';

abstract class ApiService {
  Future<List<TransactionModel>> getTransactions();
  Future<void> addTransaction(TransactionModel transaction);
  Future<void> deleteTransaction(String id);
}

class MockApiService implements ApiService {
  // Local mock data
  final List<TransactionModel> _transactions = [
    TransactionModel(
      id: '1',
      title: 'เงินเดือน',
      amount: 35000,
      type: TransactionType.income,
      date: DateTime.now().subtract(const Duration(days: 2)),
      category: 'เงินเดือน',
    ),
    TransactionModel(
      id: '2',
      title: 'ค่าอาหาร',
      amount: 250,
      type: TransactionType.expense,
      date: DateTime.now().subtract(const Duration(days: 1)),
      category: 'อาหารและเครื่องดื่ม',
    ),
    TransactionModel(
      id: '3',
      title: 'ค่าเดินทาง',
      amount: 120,
      type: TransactionType.expense,
      date: DateTime.now(),
      category: 'การเดินทาง',
    ),
  ];

  @override
  Future<List<TransactionModel>> getTransactions() async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    return _transactions;
  }

  @override
  Future<void> addTransaction(TransactionModel transaction) async {
    await Future.delayed(const Duration(seconds: 1));
    _transactions.insert(0, transaction);
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _transactions.removeWhere((tx) => tx.id == id);
  }
}
