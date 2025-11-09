import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction.dart';
import '../models/user.dart';

class OfflineService {
  static const String _transactionsKey = 'offline_transactions';
  static const String _userDataKey = 'offline_user_data';
  static const String _pendingActionsKey = 'pending_actions';

  static Future<void> saveTransactionForSync(Transaction transaction) async {
    final prefs = await SharedPreferences.getInstance();
    final transactions = await getOfflineTransactions();
    transactions.add(transaction);

    final transactionsJson = transactions.map((t) => t.toJson()).toList();
    await prefs.setString(_transactionsKey, jsonEncode(transactionsJson));
  }

  static Future<List<Transaction>> getOfflineTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = prefs.getString(_transactionsKey);

    if (transactionsJson == null) return [];

    final transactionsData = jsonDecode(transactionsJson) as List;
    return transactionsData.map((data) => Transaction.fromJson(data)).toList();
  }

  static Future<void> saveUserDataForSync(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userDataKey, jsonEncode(user.toJson()));
  }

  static Future<User?> getOfflineUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userDataKey);

    if (userJson == null) return null;

    final userData = jsonDecode(userJson);
    return User.fromJson(userData);
  }

  static Future<void> addPendingAction(String action, Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final actions = await getPendingActions();
    actions.add({
      'action': action,
      'data': data,
      'timestamp': DateTime.now().toIso8601String(),
    });

    await prefs.setString(_pendingActionsKey, jsonEncode(actions));
  }

  static Future<List<Map<String, dynamic>>> getPendingActions() async {
    final prefs = await SharedPreferences.getInstance();
    final actionsJson = prefs.getString(_pendingActionsKey);

    if (actionsJson == null) return [];

    return List<Map<String, dynamic>>.from(jsonDecode(actionsJson));
  }

  static Future<void> clearOfflineData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_transactionsKey);
    await prefs.remove(_userDataKey);
    await prefs.remove(_pendingActionsKey);
  }

  static Future<void> removeCompletedTransaction(String transactionId) async {
    final transactions = await getOfflineTransactions();
    transactions.removeWhere((t) => t.id == transactionId);

    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = transactions.map((t) => t.toJson()).toList();
    await prefs.setString(_transactionsKey, jsonEncode(transactionsJson));
  }

  static Future<void> removeCompletedAction(int index) async {
    final actions = await getPendingActions();
    if (index < actions.length) {
      actions.removeAt(index);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pendingActionsKey, jsonEncode(actions));
  }

  static Future<bool> hasOfflineData() async {
    final transactions = await getOfflineTransactions();
    final actions = await getPendingActions();
    return transactions.isNotEmpty || actions.isNotEmpty;
  }

  static Future<Map<String, dynamic>> getSyncSummary() async {
    final transactions = await getOfflineTransactions();
    final actions = await getPendingActions();

    return {
      'pendingTransactions': transactions.length,
      'pendingActions': actions.length,
      'totalItems': transactions.length + actions.length,
    };
  }
}