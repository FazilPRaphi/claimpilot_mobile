/// DTO representing Structured Claim Data extracted by the AI pipeline.
class StructuredClaimData {
  final String? claimType;
  final String? claimantName;
  final String? hospitalName;
  final String? invoiceNumber;
  final String? policyNumber;
  final String? date;
  final double? amount;
  final String? currency;

  StructuredClaimData({
    this.claimType,
    this.claimantName,
    this.hospitalName,
    this.invoiceNumber,
    this.policyNumber,
    this.date,
    this.amount,
    this.currency,
  });

  factory StructuredClaimData.fromJson(Map<String, dynamic> json) {
    // Safely parse double amount
    final rawAmount = json['amount'];
    double? parsedAmount;
    if (rawAmount is num) {
      parsedAmount = rawAmount.toDouble();
    } else if (rawAmount is String) {
      parsedAmount = double.tryParse(rawAmount);
    }

    return StructuredClaimData(
      claimType: json['claim_type'] as String?,
      claimantName: json['claimant_name'] as String?,
      hospitalName: json['hospital_name'] as String?,
      invoiceNumber: json['invoice_number'] as String?,
      policyNumber: json['policy_number'] as String?,
      date: json['date'] as String?,
      amount: parsedAmount,
      currency: json['currency'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'claim_type': claimType,
      'claimant_name': claimantName,
      'hospital_name': hospitalName,
      'invoice_number': invoiceNumber,
      'policy_number': policyNumber,
      'date': date,
      'amount': amount,
      'currency': currency,
    };
  }
}

/// DTO representing an insurance/warranty claim.
class ClaimModel {
  final String id;
  final String claimNumber;
  final String userId;
  final String title;
  final String description;
  final String claimType;
  final String status; // claim_status enum
  final String currentStage; // claim_stage enum
  final int readinessScore;
  final int confidenceScore;
  final String? aiSummary;
  final StructuredClaimData? structuredData;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  ClaimModel({
    required this.id,
    required this.claimNumber,
    required this.userId,
    required this.title,
    required this.description,
    required this.claimType,
    required this.status,
    required this.currentStage,
    required this.readinessScore,
    required this.confidenceScore,
    this.aiSummary,
    this.structuredData,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory ClaimModel.fromJson(Map<String, dynamic> json) {
    return ClaimModel(
      id: json['id'] as String? ?? '',
      claimNumber: json['claim_number'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      claimType: json['claim_type'] as String? ?? '',
      status: json['status'] as String? ?? 'draft',
      currentStage: json['current_stage'] as String? ?? 'upload',
      readinessScore: json['readiness_score'] as int? ?? 0,
      confidenceScore: json['confidence_score'] as int? ?? 0,
      aiSummary: json['ai_summary'] as String?,
      structuredData: json['structured_data'] != null
          ? StructuredClaimData.fromJson(json['structured_data'] as Map<String, dynamic>)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      deletedAt: json['deleted_at'] != null ? DateTime.parse(json['deleted_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'claim_number': claimNumber,
      'user_id': userId,
      'title': title,
      'description': description,
      'claim_type': claimType,
      'status': status,
      'current_stage': currentStage,
      'readiness_score': readinessScore,
      'confidence_score': confidenceScore,
      'ai_summary': aiSummary,
      'structured_data': structuredData?.toJson(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'deleted_at': deletedAt?.toIso8601String(),
    };
  }
}
