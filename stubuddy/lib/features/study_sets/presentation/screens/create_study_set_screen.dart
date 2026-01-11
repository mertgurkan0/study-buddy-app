import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/stu_button.dart';
import '../../../../shared/widgets/stu_text_field.dart';
import '../providers/study_set_providers.dart';

/// Screen for creating a new study set.
///
/// Displays a form with a title input field and save button.
/// Validates that the title is not empty and within 100 characters.
class CreateStudySetScreen extends ConsumerStatefulWidget {
  const CreateStudySetScreen({super.key});

  @override
  ConsumerState<CreateStudySetScreen> createState() =>
      _CreateStudySetScreenState();
}

class _CreateStudySetScreenState extends ConsumerState<CreateStudySetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  bool _isLoading = false;
  String? _errorText;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _createStudySet() async {
    // Clear any previous error
    setState(() {
      _errorText = null;
    });

    // Validate form (includes trim check via _validateTitle)
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final title = _titleController.text.trim();

    setState(() {
      _isLoading = true;
    });

    try {
      await ref.read(studySetListProvider.notifier).create(title);

      // Navigate back to home on success
      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorText = 'Failed to create study set. Please try again.';
        });
      }
    }
  }

  String? _validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a title for your study set';
    }
    if (value.length > 100) {
      return 'Title must be 100 characters or less';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Study Set'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, semanticLabel: 'Close'),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StuTextField(
                  controller: _titleController,
                  label: 'Title',
                  hint: 'Enter a name for your study set',
                  errorText: _errorText,
                  maxLength: 100,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  validator: _validateTitle,
                  onSubmitted: (_) => _createStudySet(),
                  enabled: !_isLoading,
                ),
                const SizedBox(height: 24),
                StuButton(
                  label: 'Create Study Set',
                  onPressed: _isLoading ? null : _createStudySet,
                  isLoading: _isLoading,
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
