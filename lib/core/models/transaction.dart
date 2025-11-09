enum TransactionType {
  transfer,
  payment,
  recharge,
  withdrawal,
}

enum TransactionStatus {
  pending,
  completed,
  failed,
  cancelled,
}

class Transaction {
  final String id;
  final String userId;
  final TransactionType type;
  final double amount;
  final String description;
  final String? recipientPhone;
  final String? recipientName;
  final TransactionStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? reference;
  final Map<String, dynamic>? metadata;

  Transaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.description,
    this.recipientPhone,
    this.recipientName,
    required this.status,
    required this.createdAt,
    this.completedAt,
    this.reference,
    this.metadata,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      userId: json['userId'] as String,
      type: TransactionType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => TransactionType.transfer,
      ),
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String,
      recipientPhone: json['recipientPhone'] as String?,
      recipientName: json['recipientName'] as String?,
      status: TransactionStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => TransactionStatus.pending,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      reference: json['reference'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'type': type.toString().split('.').last,
      'amount': amount,
      'description': description,
      'recipientPhone': recipientPhone,
      'recipientName': recipientName,
      'status': status.toString().split('.').last,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'reference': reference,
      'metadata': metadata,
    };
  }

  Transaction copyWith({
    String? id,
    String? userId,
    TransactionType? type,
    double? amount,
    String? description,
    String? recipientPhone,
    String? recipientName,
    TransactionStatus? status,
    DateTime? createdAt,
    DateTime? completedAt,
    String? reference,
    Map<String, dynamic>? metadata,
  }) {
    return Transaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      recipientPhone: recipientPhone ?? this.recipientPhone,
      recipientName: recipientName ?? this.recipientName,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      reference: reference ?? this.reference,
      metadata: metadata ?? this.metadata,
    );
  }

  bool get isCompleted => status == TransactionStatus.completed;
  bool get isPending => status == TransactionStatus.pending;
  bool get isFailed => status == TransactionStatus.failed;

  String get typeDisplayName {
    switch (type) {
      case TransactionType.transfer:
        return 'Transfert';
      case TransactionType.payment:
        return 'Paiement';
      case TransactionType.recharge:
        return 'Recharge';
      case TransactionType.withdrawal:
        return 'Retrait';
    }
  }

  String get statusDisplayName {
    switch (status) {
      case TransactionStatus.pending:
        return 'En attente';
      case TransactionStatus.completed:
        return 'Terminé';
      case TransactionStatus.failed:
        return 'Échec';
      case TransactionStatus.cancelled:
        return 'Annulé';
    }
  }
}