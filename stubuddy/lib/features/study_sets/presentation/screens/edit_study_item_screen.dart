import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/stu_button.dart';
import '../../../../shared/widgets/stu_loading.dart';
import '../../../../shared/widgets/stu_text_field.dart';
import '../../domain/models/study_item.dart';
import '../providers/study_set_providers.dart';

/// Screen for editing an existing term/definition pair.
///
/// Displays a form pre-filled with the current term and definition values.
/// Uses the existing studyItemsProvider.updateItem() method to persist changes.
class EditStudyItemScreen extends ConsumerStatefulWidget {
  const EditStudyItemScreen({
    super.key,
    required this.studySetId,
    required this.itemId,
  });

  final int studySetId;
  final int itemId;

  @override
  ConsumerState<EditStudyItemScreen> createState() =>
      _EditStudyItemScreenState();
}

class _EditStudyItemScreenState extends ConsumerState<EditStudyItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _termController = TextEditingController();
  final _definitionController = TextEditingController();
  bool _isLoading = false;
  String? _errorText;
  bool _isInitialized = false;

  @override
  void dispose() {
    _termController.dispose();
    _definitionController.dispose();
    super.dispose();
  }

  void _initializeControllers(StudyItem item) {
    if (!_isInitialized) {
      _termController.text = item.term;
      _definitionController.text = item.definition;
      _isInitialized = true;
    }
  }

  String? _validateTerm(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a term';
    }
    if (value.length > 200) {
      return 'Term must be 200 characters or less';
    }
    return null;
  }

  String? _validateDefinition(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a definition';
    }
    if (value.length > 500) {
      return 'Definition must be 500 characters or less';
    }
    return null;
  }

  Future<void> _save() async {
    // Clear any previous error
    setState(() {
      _errorText = null;
    });

    // Validate form
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) {
      return;
    }

    final term = _termController.text.trim();
    final definition = _definitionController.text.trim();

    setState(() {
      _isLoading = true;
    });

    try {
      await ref.read(studyItemsProvider(widget.studySetId).notifier).updateItem(
            widget.itemId,
            term: term,
            definition: definition,
          );

      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorText = 'Failed to save changes. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(studyItemsProvider(widget.studySetId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Item'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, semanticLabel: 'Close'),
          onPressed: () => context.pop(),
        ),
      ),
      body: itemsAsync.when(
        loading: () => const StuLoading(message: 'Loading item...'),
        error: (error, stack) => _buildErrorState(context),
        data: (items) {
          final item = items.where((i) => i.id == widget.itemId).firstOrNull;
          if (item == null) {
            return _buildNotFoundState(context);
          }
          _initializeControllers(item);
          return _buildForm(context);
        },
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Error message
              if (_errorText != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: theme.colorScheme.error,
                        semanticLabel: 'Error',
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorText!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Term input
              StuTextField(
                controller: _termController,
                label: 'Term',
                hint: 'Enter the term to study',
                maxLength: 200,
                autofocus: false,
                textInputAction: TextInputAction.next,
                validator: _validateTerm,
                enabled: !_isLoading,
              ),
              const SizedBox(height: 16),

              // Definition input
              StuTextField(
                controller: _definitionController,
                label: 'Definition',
                hint: 'Enter the definition',
                maxLength: 500,
                maxLines: 4,
                minLines: 2,
                textInputAction: TextInputAction.done,
                validator: _validateDefinition,
                enabled: !_isLoading,
                onSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 24),

              // Save button
              StuButton(
                label: 'Save Changes',
                onPressed: _isLoading ? null : _save,
                isLoading: _isLoading,
                isExpanded: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: theme.colorScheme.error,
              semanticLabel: 'Error',
            ),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Unable to load study item. Please try again.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextButton.icon(
              onPressed: () =>
                  ref.invalidate(studyItemsProvider(widget.studySetId)),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotFoundState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant,
              semanticLabel: 'Not found',
            ),
            const SizedBox(height: 16),
            Text(
              'Item not found',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'This study item may have been deleted.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
