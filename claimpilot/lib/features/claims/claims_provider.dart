import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/api_client.dart';
import '../../shared/models/api_response.dart';
import '../../shared/models/claim_model.dart';

// ---------------------------------------------------------------------------
// Claims list provider
// ---------------------------------------------------------------------------

/// Provider for managing the list of claims.
final claimsProvider =
    AsyncNotifierProvider<ClaimsNotifier, List<ClaimModel>>(
  ClaimsNotifier.new,
);

/// Notifier to fetch and edit claims.
class ClaimsNotifier extends AsyncNotifier<List<ClaimModel>> {
  late final ApiClient _apiClient;

  @override
  Future<List<ClaimModel>> build() async {
    _apiClient = ref.watch(apiClientProvider);
    return _fetchClaims();
  }

  Future<List<ClaimModel>> _fetchClaims() async {
    final response = await _apiClient.get('/claims');
    final apiResponse = ApiResponse<List<ClaimModel>>.fromJson(
      response.data as Map<String, dynamic>,
      (json) => (json as List)
          .map((item) => ClaimModel.fromJson(item as Map<String, dynamic>))
          .toList(),
    );

    if (apiResponse.success && apiResponse.data != null) {
      return apiResponse.data!;
    } else {
      throw ApiException(message: apiResponse.message);
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchClaims());
  }

  Future<ClaimModel?> createClaim(
      String title, String description, String claimType) async {
    try {
      final response = await _apiClient.post(
        '/claims',
        data: {
          'title': title,
          'description': description,
          'claim_type': claimType,
        },
      );

      final apiResponse = ApiResponse<ClaimModel>.fromJson(
        response.data as Map<String, dynamic>,
        (json) => ClaimModel.fromJson(json as Map<String, dynamic>),
      );

      if (apiResponse.success && apiResponse.data != null) {
        final newClaim = apiResponse.data!;
        state = AsyncValue.data([newClaim, ...?state.value]);
        return newClaim;
      }
      return null;
    } catch (e) {
      debugPrint('Failed to create claim: $e');
      return null;
    }
  }

  Future<bool> deleteClaim(String claimId) async {
    try {
      final response = await _apiClient.delete('/claims/$claimId');
      final apiResponse = ApiResponse<ClaimModel>.fromJson(
        response.data as Map<String, dynamic>,
        (json) => ClaimModel.fromJson(json as Map<String, dynamic>),
      );

      if (apiResponse.success) {
        state = AsyncValue.data(
          state.value?.where((c) => c.id != claimId).toList() ?? [],
        );
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Failed to delete claim: $e');
      return false;
    }
  }

  Future<ClaimModel?> updateClaim(
      String claimId, String title, String description, String claimType) async {
    try {
      final response = await _apiClient.patch(
        '/claims/$claimId',
        data: {
          'title': title,
          'description': description,
          'claim_type': claimType,
        },
      );

      final apiResponse = ApiResponse<ClaimModel>.fromJson(
        response.data as Map<String, dynamic>,
        (json) => ClaimModel.fromJson(json as Map<String, dynamic>),
      );

      if (apiResponse.success && apiResponse.data != null) {
        final updatedClaim = apiResponse.data!;
        state = AsyncValue.data(
          state.value
                  ?.map((c) => c.id == claimId ? updatedClaim : c)
                  .toList() ??
              [],
        );
        return updatedClaim;
      }
      return null;
    } catch (e) {
      debugPrint('Failed to update claim: $e');
      return null;
    }
  }
}

// ---------------------------------------------------------------------------
// Single claim detail provider — family keyed by claimId
// ---------------------------------------------------------------------------

/// Provider for managing a single claim's detail state.
final claimDetailProvider =
    AsyncNotifierProvider.family<ClaimDetailNotifier, ClaimModel, String>(
  (claimId) => ClaimDetailNotifier(claimId),
);

class ClaimDetailNotifier extends AsyncNotifier<ClaimModel> {
  ClaimDetailNotifier(this.claimId);

  final String claimId;
  late final ApiClient _apiClient;

  @override
  Future<ClaimModel> build() async {
    _apiClient = ref.watch(apiClientProvider);
    return _fetchClaimDetail();
  }

  Future<ClaimModel> _fetchClaimDetail() async {
    final response = await _apiClient.get('/claims/$claimId');
    final apiResponse = ApiResponse<ClaimModel>.fromJson(
      response.data as Map<String, dynamic>,
      (json) => ClaimModel.fromJson(json as Map<String, dynamic>),
    );

    if (apiResponse.success && apiResponse.data != null) {
      return apiResponse.data!;
    } else {
      throw ApiException(message: apiResponse.message);
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchClaimDetail());
  }
}
