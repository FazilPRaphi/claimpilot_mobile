import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../claims/claims_provider.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/loading_indicator.dart';

class AIAnalysisScreen extends ConsumerWidget {
  final String claimId;

  const AIAnalysisScreen({
    super.key,
    required this.claimId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final claimState = ref.watch(claimDetailProvider(claimId));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Analysis Report'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: claimState.when(
        loading: () => const LoadingIndicator(message: 'Retrieving analysis report...'),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error loading analysis report', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(err.toString(), style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 16),
              AppButton(
                label: 'Retry',
                width: 120,
                onPressed: () => ref.read(claimDetailProvider(claimId).notifier).refresh(),
              ),
            ],
          ),
        ),
        data: (claim) {
          final readiness = claim.readinessScore;
          final summary = claim.aiSummary ?? 'No summary generated yet.';
          final data = claim.structuredData;

          // Reconstruct missing information dynamically based on null or empty fields
          final missingInfo = <String>[];
          if (data == null) {
            missingInfo.add('All structured details (Invoice, Claimant, Amount, Policy, etc.)');
          } else {
            if (data.claimantName == null || data.claimantName!.trim().isEmpty) {
              missingInfo.add('Claimant Name');
            }
            if (data.policyNumber == null || data.policyNumber!.trim().isEmpty) {
              missingInfo.add('Insurance Policy Number');
            }
            if (data.hospitalName == null || data.hospitalName!.trim().isEmpty) {
              missingInfo.add('Hospital / Facility Name');
            }
            if (data.invoiceNumber == null || data.invoiceNumber!.trim().isEmpty) {
              missingInfo.add('Invoice / Bill Reference Number');
            }
            if (data.date == null || data.date!.trim().isEmpty) {
              missingInfo.add('Service / Treatment Date');
            }
            if (data.amount == null || data.amount! <= 0) {
              missingInfo.add('Billed Amount / Cost');
            }
          }

          final isReady = readiness >= 80;

          return RefreshIndicator(
            onRefresh: () => ref.read(claimDetailProvider(claimId).notifier).refresh(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Circular readiness Gauge card
                  AppCard(
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                    child: Column(
                      children: [
                        Text(
                          'CLAIM READINESS SCORE',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                            color: Colors.black45,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 128,
                              height: 128,
                              child: CircularProgressIndicator(
                                value: readiness / 100.0,
                                strokeWidth: 10,
                                backgroundColor: Colors.grey.shade100,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  isReady ? theme.colorScheme.primary : Colors.orange,
                                ),
                              ),
                            ),
                            Column(
                              children: [
                                Text(
                                  '$readiness%',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontSize: 36,
                                    fontWeight: FontWeight.w900,
                                    color: isReady ? theme.colorScheme.primary : Colors.orange,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isReady ? 'READY' : 'INCOMPLETE',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: isReady ? Colors.green : Colors.orange.shade700,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text(
                          isReady
                              ? 'This claim has all major documents, policy references, and invoice data matched for submission.'
                              : 'AI indicates some required claim attributes are missing. Upload more evidence or policy documentation.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Missing Information Section
                  Text(
                    'Missing Details Checklist',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        if (missingInfo.isEmpty)
                          Row(
                            children: [
                              const Icon(Icons.check_circle_rounded, color: Colors.green, size: 28),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'All requirements met! No missing items detected.',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade800,
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          ...List.generate(missingInfo.length, (index) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6.0),
                              child: Row(
                                children: [
                                  const Icon(Icons.cancel_rounded, color: Colors.orange, size: 20),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      missingInfo[index],
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // AI Summary
                  Text(
                    'AI Case Summary',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      summary,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Extracted Fields Table
                  Text(
                    'Extracted Structured Data',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    child: Column(
                      children: [
                        _buildDataRow('Claimant Name', data?.claimantName, theme),
                        _buildDataRow('Policy Number', data?.policyNumber, theme),
                        _buildDataRow('Claim Type', data?.claimType, theme),
                        _buildDataRow('Hospital / Clinic', data?.hospitalName, theme),
                        _buildDataRow('Invoice Number', data?.invoiceNumber, theme),
                        _buildDataRow('Date of Treatment', data?.date, theme),
                        _buildDataRow(
                          'Amount',
                          data?.amount != null
                              ? '${data!.amount!.toStringAsFixed(2)} ${data.currency ?? 'USD'}'
                              : null,
                          theme,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDataRow(String label, String? value, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.black54,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value == null || value.trim().isEmpty ? 'Not Extracted' : value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: value == null || value.trim().isEmpty
                    ? Colors.black38
                    : theme.colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
