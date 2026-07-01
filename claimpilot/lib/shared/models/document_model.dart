/// DTO representing metadata for a document uploaded for a claim.
class DocumentModel {
  final String id;
  final String claimId;
  final String fileName;
  final String storagePath;
  final String documentType; // document_type enum
  final String uploadStatus; // document_status enum
  final String? extractedText;
  final double? ocrConfidence;
  final DateTime createdAt;
  final DateTime updatedAt;

  DocumentModel({
    required this.id,
    required this.claimId,
    required this.fileName,
    required this.storagePath,
    required this.documentType,
    required this.uploadStatus,
    this.extractedText,
    this.ocrConfidence,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    final rawConfidence = json['ocr_confidence'];
    double? parsedConfidence;
    if (rawConfidence is num) {
      parsedConfidence = rawConfidence.toDouble();
    }

    return DocumentModel(
      id: json['id'] as String? ?? '',
      claimId: json['claim_id'] as String? ?? '',
      fileName: json['file_name'] as String? ?? '',
      storagePath: json['storage_path'] as String? ?? '',
      documentType: json['document_type'] as String? ?? 'other',
      uploadStatus: json['upload_status'] as String? ?? 'uploaded',
      extractedText: json['extracted_text'] as String?,
      ocrConfidence: parsedConfidence,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'claim_id': claimId,
      'file_name': fileName,
      'storage_path': storagePath,
      'document_type': documentType,
      'upload_status': uploadStatus,
      'extracted_text': extractedText,
      'ocr_confidence': ocrConfidence,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
