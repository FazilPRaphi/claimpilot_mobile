import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'claims_provider.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_textfield.dart';
import '../../shared/widgets/loading_indicator.dart';
import '../../shared/widgets/status_chip.dart';

class ClaimsListScreen extends ConsumerStatefulWidget {
  const ClaimsListScreen({super.key});

  @override
  ConsumerState<ClaimsListScreen> createState() => _ClaimsListScreenState();
}

class _ClaimsListScreenState extends ConsumerState<ClaimsListScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final claimsState = ref.watch(claimsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Claims'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/dashboard'),
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: AppTextField(
              controller: _searchController,
              labelText: 'Search Claims',
              hintText: 'Search by title or claim number...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.read(claimsProvider.notifier).refresh(),
              child: claimsState.when(
                loading: () => const LoadingIndicator(message: 'Loading your claims list...'),
                error: (err, stack) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline_rounded, size: 48, color: Colors.red),
                      const SizedBox(height: 16),
                      Text('Error loading claims', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(err.toString(), style: const TextStyle(color: Colors.black54)),
                      const SizedBox(height: 16),
                      AppButton(
                        label: 'Retry',
                        width: 120,
                        onPressed: () => ref.read(claimsProvider.notifier).refresh(),
                      ),
                    ],
                  ),
                ),
                data: (claims) {
                  // Filter based on search query
                  final filteredClaims = claims.where((c) {
                    final titleMatch = c.title.toLowerCase().contains(_searchQuery);
                    final numberMatch = c.claimNumber.toLowerCase().contains(_searchQuery);
                    final typeMatch = c.claimType.toLowerCase().contains(_searchQuery);
                    return titleMatch || numberMatch || typeMatch;
                  }).toList();

                  if (filteredClaims.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.folder_off_outlined, size: 64, color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          Text(
                            _searchQuery.isEmpty ? 'No claims yet' : 'No matching claims found',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _searchQuery.isEmpty
                                ? 'Tap the floating button below to create your first claim.'
                                : 'Try searching for something else.',
                            style: const TextStyle(color: Colors.black54),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: filteredClaims.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final claim = filteredClaims[index];
                      final formattedDate = DateFormat('MMM dd, yyyy').format(claim.createdAt);

                      return Dismissible(
                        key: Key(claim.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20.0),
                          decoration: BoxDecoration(
                            color: Colors.red.shade600,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.delete_sweep_rounded, color: Colors.white, size: 28),
                        ),
                        confirmDismiss: (direction) async {
                          return await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Delete Claim'),
                              content: Text('Are you sure you want to delete claim "${claim.title}"? This soft-deletes the claim from your database.'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(true),
                                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          );
                        },
                        onDismissed: (direction) async {
                          final success = await ref.read(claimsProvider.notifier).deleteClaim(claim.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(success
                                    ? 'Claim deleted successfully'
                                    : 'Failed to delete claim'),
                                backgroundColor: success ? Colors.green : Colors.red,
                              ),
                            );
                          }
                        },
                        child: AppCard(
                          padding: const EdgeInsets.all(16),
                          onTap: () => context.push('/claims/${claim.id}'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      claim.title,
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  StatusChip(status: claim.status),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                claim.claimNumber,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.black45,
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                claim.description,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.black54,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.tag_rounded, size: 16, color: Colors.black38),
                                      const SizedBox(width: 4),
                                      Text(
                                        claim.claimType,
                                        style: TextStyle(
                                          color: theme.colorScheme.primary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Icon(
                                        Icons.linear_scale_rounded,
                                        size: 16,
                                        color: Colors.grey.shade400,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        claim.currentStage.toUpperCase(),
                                        style: const TextStyle(
                                          color: Colors.black54,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    formattedDate,
                                    style: const TextStyle(color: Colors.black38, fontSize: 12),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateClaimDialog(context, ref),
        label: const Text('New Claim'),
        icon: const Icon(Icons.add_rounded),
      ),
    );
  }

  void _showCreateClaimDialog(BuildContext context, WidgetRef ref) {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final descController = TextEditingController();
    String claimType = 'Medical';
    bool isLoading = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text(
                'Initiate New Claim',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        controller: titleController,
                        labelText: 'Claim Title',
                        hintText: 'e.g. Dental Surgery, Screen Damage',
                        enabled: !isLoading,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Title is required' : null,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: descController,
                        labelText: 'Description',
                        hintText: 'Provide details about the claim...',
                        maxLines: 3,
                        enabled: !isLoading,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Description is required' : null,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: claimType,
                        decoration: const InputDecoration(labelText: 'Claim Type'),
                        items: const [
                          DropdownMenuItem(value: 'Medical', child: Text('Medical')),
                          DropdownMenuItem(value: 'Warranty', child: Text('Warranty')),
                          DropdownMenuItem(value: 'Automobile', child: Text('Automobile')),
                          DropdownMenuItem(value: 'Other', child: Text('Other')),
                        ],
                        onChanged: isLoading
                            ? null
                            : (val) {
                                if (val != null) {
                                  setState(() {
                                    claimType = val;
                                  });
                                }
                              },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isLoading ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setState(() {
                            isLoading = true;
                          });
                          final claim = await ref.read(claimsProvider.notifier).createClaim(
                                titleController.text.trim(),
                                descController.text.trim(),
                                claimType,
                              );
                          if (context.mounted) {
                            Navigator.of(context).pop();
                            if (claim != null) {
                              context.push('/claims/${claim.id}');
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Failed to initiate claim draft.'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(100, 40),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                        )
                      : const Text('Initiate'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
