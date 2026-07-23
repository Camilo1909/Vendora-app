class Sale {
  final int id;
  final int clientId;
  final String clientName;
  final String type;
  final double total;
  final double initialPayment;
  final int? installments;
  final double installmentAmount;
  final double pendingBalance;
  final String? paymentFrequency;
  final String? firstInstallmentDate;
  final DateTime createdAt;
  final List<Map<String, dynamic>> items;
  final List<Map<String, dynamic>> payments;
  final List<Map<String, dynamic>> installmentsDetail;

  Sale({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.type,
    required this.total,
    required this.initialPayment,
    required this.installments,
    required this.installmentAmount,
    required this.pendingBalance,
    this.paymentFrequency,
    this.firstInstallmentDate,
    required this.createdAt,
    required this.items,
    required this.payments,
    this.installmentsDetail = const [],
  });

  factory Sale.fromJson(Map<String, dynamic> json) {
    return Sale(
      id: json['id'],
      clientId: json['client_id'],
      clientName: json['client_name'],
      type: json['type'],
      total: double.parse(json['total'].toString()),
      initialPayment: double.parse(json['initial_payment'].toString()),
      installments: json['installments'],
      installmentAmount: double.parse(json['installment_amount'].toString()),
      pendingBalance: double.parse(json['pending_balance'].toString()),
      paymentFrequency: json['payment_frequency'],
      firstInstallmentDate: json['first_installment_date'],
      createdAt: DateTime.parse(json['created_at']),
      items: List<Map<String, dynamic>>.from(json['items'] ?? []),
      payments: List<Map<String, dynamic>>.from(json['payments'] ?? []),
      installmentsDetail:
          List<Map<String, dynamic>>.from(json['installments_detail'] ?? []),
    );
  }

  bool get isCredit => type == 'credit';
  String get typeLabel => isCredit ? 'Crédito' : 'Contado';
  String get frequencyLabel {
    switch (paymentFrequency) {
      case 'weekly':
        return 'Semanal';
      case 'biweekly':
        return 'Quincenal';
      case 'monthly':
        return 'Mensual';
      default:
        return '-';
    }
  }
}
