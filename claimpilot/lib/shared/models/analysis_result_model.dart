import 'claim_model.dart';

/// Represents the details of the AI claims analysis report.
class AIAnalysisModel {
  final String summary;
  final StructuredClaimData? structuredData;
  final List<String> importantEntities;
  final List<String> missingInformation;
  final int readinessScore;

  AIAnalysisModel({
    required this.summary,
    this.structuredData,
    required this.importantEntities,
    required this.missingInformation,
    required this.readinessScore,
  });

  factory AIAnalysisModel.fromJson(Map<String, dynamic> json) {
    return AIAnalysisModel(
      summary: json['summary'] as String? ?? '',
      structuredData: json['structured_data'] != null
          ? StructuredClaimData.fromJson(json['structured_data'] as Map<String, dynamic>)
          : null,
      importantEntities: List<String>.from(json['important_entities'] as List? ?? []),
      missingInformation: List<String>.from(json['missing_information'] as List? ?? []),
      readinessScore: json['readiness_score'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'summary': summary,
      'structured_data': structuredData?.toJson(),
      'important_entities': importantEntities,
      'missing_information': missingInformation,
      'readiness_score': readinessScore,
    };
  }
}

/// Represents the payload returned from the `/claims/{claim_id}/analyze` endpoint.
class AIAnalysisResponsePayload {
  final ClaimModel claim;
  final AIAnalysisModel analysis;

  AIAnalysisResponsePayload({
    required this.claim,
    required this.analysis,
  });

  factory AIAnalysisResponsePayload.fromJson(Map<String, dynamic> json) {
    return AIAnalysisResponsePayload(
      claim: ClaimModel.fromJson(json['claim'] as Map<String, dynamic>),
      analysis: AIAnalysisModel.fromJson(json['analysis'] as Map<String, dynamic>),
    );
  }
}
