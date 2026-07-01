import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../documents/documents_provider.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/loading_indicator.dart';

class OCRResultScreen extends ConsumerWidget {
  final String documentId;

  const OCRResultScreen({
    super.key,
    required this.documentId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docState = ref.watch(documentDetailProvider(documentId));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('OCR Results'),
        actions: [
          docState.when(
            data: (doc) => IconButton(
              icon: const Icon(Icons.copy_rounded),
              tooltip: 'Copy extracted text',
              onPressed: doc.extractedText == null || doc.extractedText!.isEmpty
                  ? null
                  : () {
                      Clipboard.setData(ClipboardData(text: doc.extractedText!));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Extracted text copied to clipboard.'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
            ),
            loading: () => const SizedBox(),
            error: (err, stack) => const SizedBox(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: docState.when(
        loading: () => const LoadingIndicator(message: 'Loading OCR results...'),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error loading document details', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(err.toString(), style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 16),
              AppButton(
                label: 'Retry',
                width: 120,
                onPressed: () => ref.read(documentDetailProvider(documentId).notifier).refresh(),
              ),
            ],
          ),
        ),
        data: (doc) {
          final text = doc.extractedText ?? '';
          final confidence = doc.ocrConfidence ?? 0.0;

          return RefreshIndicator(
            onRefresh: () => ref.read(documentDetailProvider(documentId).notifier).refresh(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // File name and metadata
                  AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doc.fileName,
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Type: ${doc.documentType.toUpperCase()}',
                              style: const TextStyle(fontSize: 12, color: Colors.black54),
                            ),
                            Text(
                              'Status: ${doc.uploadStatus.toUpperCase()}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: doc.uploadStatus == 'processed' ? Colors.green : Colors.blue,
                              ),
                            ),
                          ],
                        ),
                        if (confidence > 0.0) ...[
                          const SizedBox(height: 12),
                          const Divider(),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Extraction Accuracy:',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                              ),
                              Text(
                                '${(confidence * 100).toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: confidence >= 0.7 ? Colors.green.shade700 : Colors.orange.shade700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Text Extracted Title
                  Text(
                    'Extracted Text Content',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  // Document body display
                  if (text.isEmpty)
                    AppCard(
                      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
                      child: Column(
                        children: [
                          Icon(Icons.text_snippet_outlined, size: 48, color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          const Text(
                            'No text extracted',
                            style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black54),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Trigger OCR text extraction from the claim details page to process this document.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12, color: Colors.black38),
                          ),
                        ],
                      ),
                    )
                  else
                    AppCard(
                      padding: const EdgeInsets.all(16),
                      child: SelectableText(
                        text,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                          fontFamily: 'monospace',
                          height: 1.5,
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
