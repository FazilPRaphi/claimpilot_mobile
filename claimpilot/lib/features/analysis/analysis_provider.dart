import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/api_client.dart';
import '../claims/claims_provider.dart';
import '../../shared/models/api_response.dart';
import '../../shared/models/analysis_result_model.dart';

/// Provider for managing AI analysis operations.
final analysisProvider = Provider<AnalysisService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AnalysisService(ref, apiClient);
});

class AnalysisService {
  final Ref _ref;
  final ApiClient _apiClient;

  AnalysisService(this._ref, this._apiClient);

  /// Trigger AI Analysis for a claim.
  Future<AIAnalysisResponsePayload?> analyzeClaim(String claimId) async {
    try {
      final response = await _apiClient.post('/claims/$claimId/analyze');
      final apiResponse = ApiResponse<AIAnalysisResponsePayload>.fromJson(
        response.data as Map<String, dynamic>,
        (json) => AIAnalysisResponsePayload.fromJson(json as Map<String, dynamic>),
      );

      if (apiResponse.success && apiResponse.data != null) {
        final payload = apiResponse.data!;

        // Invalidate providers so they reload with fresh AI data
        _ref.invalidate(claimDetailProvider(claimId));
        _ref.invalidate(claimsProvider);

        return payload;
      }
      return null;
    } catch (e) {
      debugPrint('Failed to run AI analysis: $e');
      return null;
    }
  }
}
