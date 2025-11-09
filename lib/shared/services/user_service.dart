import 'dart:convert';
import '../../../core/models/user.dart';
import 'storage_service.dart';

class UserService {
  static const String _currentUserKey = 'current_user';
  static const String _usersKey = 'users_list';

  // Sauvegarder l'utilisateur actuel (connecté)
  static Future<void> saveCurrentUser(User user) async {
    final userJson = jsonEncode(user.toJson());
    await StorageService.setString(_currentUserKey, userJson);
  }

  // Récupérer l'utilisateur actuel
  static User? getCurrentUser() {
    final userJson = StorageService.getString(_currentUserKey);
    if (userJson != null) {
      try {
        final userMap = jsonDecode(userJson) as Map<String, dynamic>;
        return User.fromJson(userMap);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  // Vérifier si un utilisateur est connecté
  static bool isUserLoggedIn() {
    return getCurrentUser() != null;
  }

  // Déconnecter l'utilisateur
  static Future<void> logout() async {
    await StorageService.remove(_currentUserKey);
  }

  // Créer un nouvel utilisateur (inscription)
  static Future<User> createUser({
    required String name,
    required String phoneNumber,
    required String password,
  }) async {
    final userId = DateTime.now().millisecondsSinceEpoch.toString();
    final newUser = User(
      id: userId,
      name: name,
      phoneNumber: phoneNumber,
      email: '', // Peut être ajouté plus tard
      role: 'user',
      balance: 0.0,
      isVerified: false,
      createdAt: DateTime.now(),
    );

    // Sauvegarder l'utilisateur comme utilisateur actuel
    await saveCurrentUser(newUser);

    // Sauvegarder dans la liste des utilisateurs (pour simulation)
    await _saveUserToList(newUser);

    return newUser;
  }

  // Sauvegarder un utilisateur dans la liste (pour simulation)
  static Future<void> _saveUserToList(User user) async {
    final usersList = StorageService.getStringList(_usersKey) ?? [];
    final userJson = jsonEncode(user.toJson());

    // Vérifier si l'utilisateur existe déjà
    final existingIndex = usersList.indexWhere((u) {
      try {
        final userMap = jsonDecode(u) as Map<String, dynamic>;
        return userMap['phoneNumber'] == user.phoneNumber;
      } catch (e) {
        return false;
      }
    });

    if (existingIndex >= 0) {
      usersList[existingIndex] = userJson;
    } else {
      usersList.add(userJson);
    }

    await StorageService.setStringList(_usersKey, usersList);
  }

  // Vérifier si un numéro de téléphone existe déjà
  static bool phoneNumberExists(String phoneNumber) {
    final usersList = StorageService.getStringList(_usersKey) ?? [];
    return usersList.any((userJson) {
      try {
        final userMap = jsonDecode(userJson) as Map<String, dynamic>;
        return userMap['phoneNumber'] == phoneNumber;
      } catch (e) {
        return false;
      }
    });
  }

  // Mettre à jour le solde de l'utilisateur
  static Future<void> updateUserBalance(double newBalance) async {
    final currentUser = getCurrentUser();
    if (currentUser != null) {
      final updatedUser = currentUser.copyWith(balance: newBalance);
      await saveCurrentUser(updatedUser);
    }
  }

  // Marquer l'utilisateur comme vérifié
  static Future<void> markUserAsVerified() async {
    final currentUser = getCurrentUser();
    if (currentUser != null) {
      final updatedUser = currentUser.copyWith(
        isVerified: true,
        lastLoginAt: DateTime.now(),
      );
      await saveCurrentUser(updatedUser);
    }
  }

  // Obtenir tous les utilisateurs (pour debug/admin)
  static List<User> getAllUsers() {
    final usersList = StorageService.getStringList(_usersKey) ?? [];
    return usersList.map((userJson) {
      try {
        final userMap = jsonDecode(userJson) as Map<String, dynamic>;
        return User.fromJson(userMap);
      } catch (e) {
        return null;
      }
    }).whereType<User>().toList();
  }
}