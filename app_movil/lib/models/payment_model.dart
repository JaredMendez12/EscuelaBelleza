import 'user_model.dart';

class Payment {
  final int id;
  final int userId;
  final double amount;
  final String concept;
  final String paymentDate;
  final String status; // pendiente, validado, rechazado
  final String? proofPath;
  final UserModel? student;

  Payment({
    required this.id,
    this.userId = 0,
    required this.amount,
    required this.concept,
    required this.paymentDate,
    required this.status,
    this.proofPath,
    this.student,
  });

  /// Backward-compatible getter
  String get date => paymentDate;

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      amount: double.tryParse(json['amount'].toString()) ?? 0.0,
      concept: json['concept'] ?? '',
      paymentDate: json['payment_date'] ?? '',
      status: json['status'] ?? 'pendiente',
      proofPath: json['proof_path'],
      student: json['user'] != null
          ? UserModel.fromJson(json['user'])
          : (json['student'] != null ? UserModel.fromJson(json['student']) : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'amount': amount,
      'concept': concept,
      'payment_date': paymentDate,
      'status': status,
    };
  }
}
