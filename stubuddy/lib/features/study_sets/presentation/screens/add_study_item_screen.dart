import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/stu_button.dart';
import '../../../../shared/widgets/stu_text_field.dart';
import '../providers/study_set_providers.dart';

/// Screen for adding a new term/definition pair to a study set.
///
/// Displays a form with term and definition input fields.
/// Supports both "Save" (returns to detail) and "Save & Add Another" (stays).
class AddStudyItemScreen extends ConsumerStatefulWidget {
  const AddStudyItemScreen({
    super.key,
    required this.studySetId,
  });

  final int studySetId;

  @override
  ConsumerState<AddStudyItemScreen> createState() => _AddStudyItemScreenState();
}

class _AddStudyItemScreenState extends ConsumerState<AddStudyItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _termController = TextEditingController();
  final _definitionController = TextEditingController();
  bool _isLoading = false;
  String? _errorText;
  bool _showSuccessMessage = false;
  Timer? _successMessageTimer;

  @override
  void dispose() {
    _successMessageTimer?.cancel();
    _termController.dispose();
    _definitionController.dispose();
    super.dispose();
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

  Future<void> _save({bool addAnother = false}) async {
    // Clear any previous error
    setState(() {
      _errorText = null;
      _showSuccessMessage = false;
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
      await ref.read(studyItemsProvider(widget.studySetId).notifier).add(
            term,
            definition,
          );

      if (mounted) {
        if (addAnother) {
          // Clear form and show success message
          _termController.clear();
          _definitionController.clear();
          setState(() {
            _isLoading = false;
            _showSuccessMessage = true;
          });
          // Hide success message after 2 seconds
          _successMessageTimer?.cancel();
          _successMessageTimer = Timer(const Duration(seconds: 2), () {
            if (mounted) {
              setState(() {
                _showSuccessMessage = false;
              });
            }
          });
        } else {
          // Navigate back to detail screen
          context.pop();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorText = 'Failed to save item. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Item'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, semanticLabel: 'Close'),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Success message
                if (_showSuccessMessage)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: theme.colorScheme.primary,
                          semanticLabel: 'Success',
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Item saved successfully!',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),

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
                  autofocus: true,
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
                  label: 'Save',
                  onPressed: _isLoading ? null : () => _save(),
                  isLoading: _isLoading,
                  isExpanded: true,
                ),
                const SizedBox(height: 12),

                // Save & Add Another button
                StuButton(
                  label: 'Save & Add Another',
                  variant: StuButtonVariant.secondary,
                  onPressed: _isLoading ? null : () => _save(addAnother: true),
                  isExpanded: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
