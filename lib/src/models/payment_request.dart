class PaymentRequest {
  final String amount;
  final String description;
  final String statusCallbackUrl;
  final String? redirectUri;
  final String? expiresIn;
  final String? refundableFor;

  PaymentRequest({
    required this.amount,
    required this.description,
    required this.statusCallbackUrl,
    this.redirectUri,
    this.expiresIn,
    this.refundableFor,
  });

  Map<String, dynamic> toJson() => {
    'amount': amount,
    'description': description,
    'statusCallbackUrl': statusCallbackUrl,
    if (redirectUri != null) 'redirectUri': redirectUri,
    if (expiresIn != null) 'expiresIn': expiresIn,
    if (refundableFor != null) 'refundableFor': refundableFor,
  };

  factory PaymentRequest.fromJson(Map<String, dynamic> json) => PaymentRequest(
    amount: json['amount'],
    description: json['description'],
    statusCallbackUrl: json['statusCallbackUrl'],
    redirectUri: json['redirectUri'],
    expiresIn: json['expiresIn'],
    refundableFor: json['refundableFor'],
  );
}
