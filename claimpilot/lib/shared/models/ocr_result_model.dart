/// DTO representing the details of an OCR text extraction.
class OCRResultModel {
  final String text;
  final double confidence;
  final int pageCount;
  final int processingTimeMs;

  OCRResultModel({
    required this.text,
    required this.confidence,
    required this.pageCount,
    required this.processingTimeMs,
  });

  factory OCRResultModel.fromJson(Map<String, dynamic> json) {
    final rawConfidence = json['confidence'];
    double parsedConfidence = 0.0;
    if (rawConfidence is num) {
      parsedConfidence = rawConfidence.toDouble();
    }

    return OCRResultModel(
      text: json['text'] as String? ?? '',
      confidence: parsedConfidence,
      pageCount: json['page_count'] as int? ?? 1,
      processingTimeMs: json['processing_time_ms'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'confidence': confidence,
      'page_count': pageCount,
      'processing_time_ms': processingTimeMs,
    };
  }
}
