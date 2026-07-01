import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/api_client.dart';
import '../../shared/models/api_response.dart';
import '../../shared/models/document_model.dart';

// ---------------------------------------------------------------------------
// Documents list provider — family keyed by claimId
// ---------------------------------------------------------------------------

final documentsProvider =
    AsyncNotifierProvider.family<DocumentsNotifier, List<DocumentModel>, String>(
  (claimId) => DocumentsNotifier(claimId),
);

class DocumentsNotifier extends AsyncNotifier<List<DocumentModel>> {
  DocumentsNotifier(this.claimId);

  final String claimId;
  late final ApiClient _apiClient;

  @override
  Future<List<DocumentModel>> build() async {
    _apiClient = ref.watch(apiClientProvider);
    return _fetchDocuments();
  }

  Future<List<DocumentModel>> _fetchDocuments() async {
    final response = await _apiClient.get('/documents/claims/$claimId');
    final apiResponse = ApiResponse<List<DocumentModel>>.fromJson(
      response.data as Map<String, dynamic>,
      (json) => (json as List)
          .map((item) => DocumentModel.fromJson(item as Map<String, dynamic>))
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
    state = await AsyncValue.guard(() => _fetchDocuments());
  }

  Future<DocumentModel?> uploadDocument(
      String filePath, String fileName, String documentType) async {
    try {
      final multipartFile = await MultipartFile.fromFile(
        filePath,
        filename: fileName,
      );

      final formData = FormData.fromMap({
        'file': multipartFile,
        'document_type': documentType,
      });

      final response = await _apiClient.post(
        '/documents/claims/$claimId',
        data: formData,
      );

      final apiResponse = ApiResponse<DocumentModel>.fromJson(
        response.data as Map<String, dynamic>,
        (json) => DocumentModel.fromJson(json as Map<String, dynamic>),
      );

      if (apiResponse.success && apiResponse.data != null) {
        final newDoc = apiResponse.data!;
        state = AsyncValue.data([...?state.value, newDoc]);
        return newDoc;
      }
      return null;
    } catch (e) {
      debugPrint('Failed to upload document: $e');
      return null;
    }
  }

  Future<bool> deleteDocument(String documentId) async {
    try {
      final response = await _apiClient.delete('/documents/$documentId');
      final apiResponse = ApiResponse<dynamic>.fromJson(
        response.data as Map<String, dynamic>,
        (json) => json,
      );

      if (apiResponse.success) {
        state = AsyncValue.data(
          state.value?.where((d) => d.id != documentId).toList() ?? [],
        );
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Failed to delete document: $e');
      return false;
    }
  }

  Future<String?> generateDownloadUrl(String documentId) async {
    try {
      final response =
          await _apiClient.get('/documents/$documentId/download');
      final apiResponse = ApiResponse<Map<String, dynamic>>.fromJson(
        response.data as Map<String, dynamic>,
        (json) => json as Map<String, dynamic>,
      );

      if (apiResponse.success && apiResponse.data != null) {
        return apiResponse.data!['download_url'] as String?;
      }
      return null;
    } catch (e) {
      debugPrint('Failed to generate download URL: $e');
      return null;
    }
  }

  Future<DocumentModel?> extractText(String documentId) async {
    try {
      final response =
          await _apiClient.post('/documents/$documentId/extract');
      final apiResponse = ApiResponse<DocumentModel>.fromJson(
        response.data as Map<String, dynamic>,
        (json) => DocumentModel.fromJson(json as Map<String, dynamic>),
      );

      if (apiResponse.success && apiResponse.data != null) {
        final updatedDoc = apiResponse.data!;
        state = AsyncValue.data(
          state.value
                  ?.map((d) => d.id == documentId ? updatedDoc : d)
                  .toList() ??
              [],
        );
        return updatedDoc;
      }
      return null;
    } catch (e) {
      debugPrint('Failed to run OCR extraction: $e');
      return null;
    }
  }
}

// ---------------------------------------------------------------------------
// Single document detail provider — family keyed by documentId
// ---------------------------------------------------------------------------

final documentDetailProvider =
    AsyncNotifierProvider.family<DocumentDetailNotifier, DocumentModel, String>(
  (docId) => DocumentDetailNotifier(docId),
);

class DocumentDetailNotifier extends AsyncNotifier<DocumentModel> {
  DocumentDetailNotifier(this.docId);

  final String docId;
  late final ApiClient _apiClient;

  @override
  Future<DocumentModel> build() async {
    _apiClient = ref.watch(apiClientProvider);
    return _fetchDocument();
  }

  Future<DocumentModel> _fetchDocument() async {
    final response = await _apiClient.get('/documents/$docId');
    final apiResponse = ApiResponse<DocumentModel>.fromJson(
      response.data as Map<String, dynamic>,
      (json) => DocumentModel.fromJson(json as Map<String, dynamic>),
    );

    if (apiResponse.success && apiResponse.data != null) {
      return apiResponse.data!;
    } else {
      throw ApiException(message: apiResponse.message);
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchDocument());
  }
}
