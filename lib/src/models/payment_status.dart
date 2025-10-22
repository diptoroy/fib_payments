class PaymentStatus {
  final String paymentId;
  final String status;

  PaymentStatus({required this.paymentId, required this.status});

  factory PaymentStatus.fromJson(Map<String, dynamic> json) => PaymentStatus(
    paymentId: json['paymentId'],
    status: json['status'],
  );

  Map<String, dynamic> toJson() => {
    'paymentId': paymentId,
    'status': status,
  };
}
