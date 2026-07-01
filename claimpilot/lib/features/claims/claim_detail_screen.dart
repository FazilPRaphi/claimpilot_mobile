import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';

import 'claims_provider.dart';
import '../documents/documents_provider.dart';
import '../analysis/analysis_provider.dart';
import '../../shared/models/claim_model.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/loading_indicator.dart';
import '../../shared/widgets/status_chip.dart';

class ClaimDetailScreen extends ConsumerStatefulWidget {
  final String claimId;

  const ClaimDetailScreen({
    super.key,
    required this.claimId,
  });

  @override
  ConsumerState<ClaimDetailScreen> createState() => _ClaimDetailScreenState();
}

class _ClaimDetailScreenState extends ConsumerState<ClaimDetailScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  bool _isUploading = false;
  bool _isAnalyzing = false;

  Future<void> _handleUpload(String filePath, String fileName, String type) async {
    setState(() {
      _isUploading = true;
    });

    final doc = await ref.read(documentsProvider(widget.claimId).notifier).uploadDocument(
          filePath,
          fileName,
          type,
        );

    setState(() {
      _isUploading = false;
    });

    if (mounted) {
      if (doc != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Uploaded "$fileName" successfully.'),
            backgroundColor: Colors.green,
          ),
        );
        ref.read(claimDetailProvider(widget.claimId).notifier).refresh();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to upload file.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final image = await _imagePicker.pickImage(source: source);
      if (image != null) {
        final fileName = image.name;
        final docType = _inferDocumentType(fileName);
        await _handleUpload(image.path, fileName, docType);
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  Future<void> _pickPDF() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      if (result != null && result.files.single.path != null) {
        final file = result.files.single;
        final docType = _inferDocumentType(file.name);
        await _handleUpload(file.path!, file.name, docType);
      }
    } catch (e) {
      debugPrint('Error picking PDF: $e');
    }
  }

  String _inferDocumentType(String filename) {
    final norm = filename.toLowerCase();
    if (norm.contains('receipt') || norm.contains('bill') || norm.contains('invoice')) {
      return 'receipt';
    }
    if (norm.contains('identity') || norm.contains('passport') || norm.contains('card') || norm.contains('id')) {
      return 'identity';
    }
    if (norm.contains('policy') || norm.contains('insurance')) {
      return 'policy';
    }
    return 'other';
  }

  void _showUploadPickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Capture with Camera'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Select from Gallery'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.picture_as_pdf_outlined),
                title: const Text('Select PDF Document'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickPDF();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _triggerOCR(String documentId) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Starting OCR text extraction...'), duration: Duration(seconds: 2)),
    );

    final doc = await ref.read(documentsProvider(widget.claimId).notifier).extractText(documentId);

    if (mounted) {
      if (doc != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OCR completed successfully!'), backgroundColor: Colors.green),
        );
        ref.read(claimDetailProvider(widget.claimId).notifier).refresh();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OCR extraction failed.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _triggerAIAnalysis() async {
    setState(() {
      _isAnalyzing = true;
    });

    final payload = await ref.read(analysisProvider).analyzeClaim(widget.claimId);

    setState(() {
      _isAnalyzing = false;
    });

    if (mounted) {
      if (payload != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Analysis complete! Readiness score: ${payload.analysis.readinessScore}%'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('AI Analysis failed. Check if documents have OCR text extracted.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _downloadDocument(String documentId, String fileName) async {
    final url = await ref.read(documentsProvider(widget.claimId).notifier).generateDownloadUrl(documentId);
    if (mounted && url != null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Download Link Generated'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Temporary download link for "$fileName" is ready (valid for 5 minutes).'),
              const SizedBox(height: 12),
              SelectableText(
                url,
                style: const TextStyle(fontSize: 12, color: Colors.blueGrey, fontFamily: 'monospace'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: url));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Copied link to clipboard.')),
                );
                Navigator.of(context).pop();
              },
              child: const Text('Copy Link'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final claimDetailState = ref.watch(claimDetailProvider(widget.claimId));
    final documentsState = ref.watch(documentsProvider(widget.claimId));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Claim Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/claims'),
        ),
      ),
      body: claimDetailState.when(
        loading: () => const LoadingIndicator(message: 'Retrieving claim details...'),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error loading details', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(err.toString(), style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 16),
              AppButton(
                label: 'Retry',
                width: 120,
                onPressed: () => ref.read(claimDetailProvider(widget.claimId).notifier).refresh(),
              ),
            ],
          ),
        ),
        data: (claim) {
          final formattedDate = DateFormat('MMMM dd, yyyy').format(claim.createdAt);
          final hasDocs = documentsState.value?.isNotEmpty ?? false;

          return RefreshIndicator(
            onRefresh: () async {
              await ref.read(claimDetailProvider(widget.claimId).notifier).refresh();
              await ref.read(documentsProvider(widget.claimId).notifier).refresh();
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Claim Header Info Card
                  AppCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            StatusChip(status: claim.status),
                            Text(
                              formattedDate,
                              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.black38),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          claim.title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          claim.claimNumber,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontFamily: 'monospace',
                            color: Colors.black45,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Divider(),
                        const SizedBox(height: 8),
                        Text(
                          claim.description,
                          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Claim Lifecycle Stage Indicator
                  Text(
                    'Processing Stage',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildStageIndicator(claim.currentStage, theme),
                  const SizedBox(height: 24),

                  // AI Analysis Preview Block
                  if (claim.readinessScore > 0 || claim.aiSummary != null) ...[
                    _buildAIAnalysisPreview(claim, theme),
                    const SizedBox(height: 24),
                  ],

                  // Documents section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Supporting Documents',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline_rounded, color: Colors.blue),
                        onPressed: _isUploading ? null : _showUploadPickerOptions,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  documentsState.when(
                    loading: () => const LoadingIndicator(message: 'Loading claim documents...'),
                    error: (docErr, docStack) => Text('Failed to load documents: $docErr'),
                    data: (docs) {
                      if (docs.isEmpty) {
                        return AppCard(
                          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
                          child: Column(
                            children: [
                              Icon(Icons.upload_file_rounded, size: 36, color: Colors.grey.shade400),
                              const SizedBox(height: 12),
                              const Text(
                                'No documents attached',
                                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black54),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Upload insurance policy, receipts, or medical bills to trigger OCR checks.',
                                style: TextStyle(fontSize: 12, color: Colors.black38),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: docs.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final doc = docs[index];
                          return AppCard(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      doc.fileName.toLowerCase().endsWith('.pdf')
                                          ? Icons.picture_as_pdf_outlined
                                          : Icons.insert_photo_outlined,
                                      color: theme.colorScheme.primary,
                                      size: 28,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            doc.fileName,
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            'Type: ${doc.documentType.toUpperCase()}',
                                            style: const TextStyle(fontSize: 11, color: Colors.black45),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    StatusChip(status: doc.uploadStatus, isStage: true),
                                  ],
                                ),
                                if (doc.ocrConfidence != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'OCR Confidence: ${(doc.ocrConfidence! * 100).toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: doc.ocrConfidence! >= 0.7 ? Colors.green.shade800 : Colors.orange.shade800,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    // Text view button if OCR text is extracted
                                    if (doc.extractedText != null && doc.extractedText!.isNotEmpty)
                                      IconButton(
                                        icon: const Icon(Icons.text_snippet_outlined, size: 20, color: Colors.blueGrey),
                                        tooltip: 'View OCR Text',
                                        onPressed: () => context.push('/ocr/${doc.id}'),
                                      ),
                                    // OCR Trigger
                                    if (doc.uploadStatus == 'uploaded' || doc.extractedText == null)
                                      IconButton(
                                        icon: const Icon(Icons.analytics_outlined, size: 20, color: Colors.purple),
                                        tooltip: 'Extract OCR Text',
                                        onPressed: () => _triggerOCR(doc.id),
                                      ),
                                    // Download signed URL
                                    IconButton(
                                      icon: const Icon(Icons.download_rounded, size: 20, color: Colors.black54),
                                      tooltip: 'Download file',
                                      onPressed: () => _downloadDocument(doc.id, doc.fileName),
                                    ),
                                    // Delete
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.red),
                                      tooltip: 'Delete document',
                                      onPressed: () async {
                                        final success = await ref
                                            .read(documentsProvider(widget.claimId).notifier)
                                            .deleteDocument(doc.id);
                                        if (success) {
                                          if (!context.mounted) return;
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Document removed.')),
                                          );
                                          ref.read(claimDetailProvider(widget.claimId).notifier).refresh();
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 32),

                  // Run AI Analysis Button
                  AppButton(
                    label: claim.readinessScore > 0 ? 'Run Re-Analysis' : 'Analyze Claim with AI',
                    isLoading: _isAnalyzing,
                    icon: const Icon(Icons.auto_awesome, size: 20),
                    onPressed: !hasDocs || _isAnalyzing ? null : _triggerAIAnalysis,
                  ),
                  if (!hasDocs) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Attach at least one document to enable AI claims analysis.',
                      style: TextStyle(color: Colors.black45, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStageIndicator(String currentStage, ThemeData theme) {
    final stages = ['upload', 'ocr', 'analysis', 'readiness'];
    final currentIndex = stages.indexOf(currentStage.toLowerCase());

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(stages.length, (index) {
          final stage = stages[index];
          final isActive = index <= currentIndex;
          final isCurrent = index == currentIndex;

          return Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isCurrent
                      ? theme.colorScheme.primary
                      : isActive
                          ? theme.colorScheme.primary.withAlpha(40)
                          : Colors.grey.shade100,
                  shape: BoxShape.circle,
                  border: isCurrent
                      ? Border.all(color: theme.colorScheme.primary, width: 2)
                      : null,
                ),
                child: Center(
                  child: Icon(
                    _getStageIcon(stage),
                    color: isCurrent
                        ? Colors.white
                        : isActive
                            ? theme.colorScheme.primary
                            : Colors.black38,
                    size: 16,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                stage.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                  color: isCurrent
                      ? theme.colorScheme.primary
                      : isActive
                          ? Colors.black87
                          : Colors.black38,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  IconData _getStageIcon(String stage) {
    switch (stage) {
      case 'upload':
        return Icons.upload_file_rounded;
      case 'ocr':
        return Icons.document_scanner_outlined;
      case 'analysis':
        return Icons.auto_awesome;
      case 'readiness':
        return Icons.done_all_rounded;
      default:
        return Icons.help_outline;
    }
  }

  Widget _buildAIAnalysisPreview(ClaimModel claim, ThemeData theme) {
    return AppCard(
      color: theme.colorScheme.primary.withAlpha(8),
      borderSide: BorderSide(color: theme.colorScheme.primary.withAlpha(40), width: 1.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome, color: theme.colorScheme.primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'AI Claims Analysis',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              TextButton.icon(
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text('Full Report'),
                onPressed: () => context.push('/analysis/${claim.id}'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: claim.readinessScore >= 80 ? Colors.green.shade50 : Colors.orange.shade50,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${claim.readinessScore}%',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: claim.readinessScore >= 80 ? Colors.green.shade700 : Colors.orange.shade700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Readiness Score',
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      claim.readinessScore >= 80
                          ? 'Claim package meets compliance criteria and is ready for submission.'
                          : 'Some supporting information or fields are missing.',
                      style: const TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (claim.aiSummary != null) ...[
            const SizedBox(height: 16),
            const Text(
              'Summary:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              claim.aiSummary!,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
