import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../data/repositories/book_repository.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../features/catalog/presentation/providers/catalog_provider.dart';

class AddBookScreen extends ConsumerStatefulWidget {
  final String? bookId;

  const AddBookScreen({super.key, this.bookId});

  @override
  ConsumerState<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends ConsumerState<AddBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _isbnController = TextEditingController();
  final _yearController = TextEditingController();

  final _coverUrlController = TextEditingController();
  String? _selectedCategoryId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.bookId != null) {
      _loadBook();
    }
  }

  Future<void> _loadBook() async {
    try {
      final book = await ref.read(bookRepositoryProvider).getBook(widget.bookId!);
      setState(() {
        _titleController.text = book.title;
        _authorController.text = book.author;
        _descriptionController.text = book.description ?? '';
        _coverUrlController.text = book.coverUrl ?? '';
        _isbnController.text = book.isbn ?? '';
        _yearController.text = book.publishYear?.toString() ?? '';
        _selectedCategoryId = book.categoryId;
      });
    } catch (e) {
      if (mounted) context.showSnackBar('Error loading book: $e', isError: true);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      context.showSnackBar('Please select a category', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final categories = await ref.read(categoriesProvider.future);
      final category = categories.firstWhere((c) => c.id == _selectedCategoryId);
      final user = ref.read(currentUserProvider).valueOrNull;

      if (widget.bookId != null) {
        await ref.read(bookRepositoryProvider).updateBook(
          bookId: widget.bookId!,
          title: _titleController.text.trim(),
          author: _authorController.text.trim(),
          categoryId: category.id,
          categoryName: category.name,
          description: _descriptionController.text.trim(),
          coverUrl: _coverUrlController.text.trim().isNotEmpty ? _coverUrlController.text.trim() : null,
          isbn: _isbnController.text.trim(),
          publishYear: _yearController.text.isNotEmpty
              ? int.parse(_yearController.text)
              : null,
        );
      } else {
        await ref.read(bookRepositoryProvider).addBook(
          title: _titleController.text.trim(),
          author: _authorController.text.trim(),
          categoryId: category.id,
          categoryName: category.name,
          description: _descriptionController.text.trim(),
          coverUrl: _coverUrlController.text.trim().isNotEmpty ? _coverUrlController.text.trim() : null,
          isbn: _isbnController.text.trim(),
          publishYear: _yearController.text.isNotEmpty
              ? int.parse(_yearController.text)
              : null,
          createdBy: user?.uid ?? '',
        );
      }

      if (mounted) {
        context.showSnackBar(
          widget.bookId != null ? 'Book updated!' : 'Book added!',
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) context.showSnackBar('Error: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final categoriesAsync = ref.watch(categoriesProvider);
    final isEditing = widget.bookId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Book' : 'Add Book'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                label: 'Cover URL',
                controller: _coverUrlController,
                prefixIcon: const Icon(Icons.link),
              ),
              const SizedBox(height: 16),

              AppTextField(
                label: 'Title *',
                controller: _titleController,
                validator: (v) => Validators.required(v, 'Title'),
                prefixIcon: const Icon(Icons.title),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Author *',
                controller: _authorController,
                validator: (v) => Validators.required(v, 'Author'),
                prefixIcon: const Icon(Icons.person_outline),
              ),
              const SizedBox(height: 16),

              // Category Dropdown
              Text('Category *', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              categoriesAsync.when(
                data: (categories) => DropdownButtonFormField<String>(
                  initialValue: _selectedCategoryId,
                  hint: const Text('Select category'),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: theme.colorScheme.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: theme.dividerTheme.color ?? Colors.transparent,
                      ),
                    ),
                  ),
                  items: categories.map((cat) {
                    return DropdownMenuItem(
                      value: cat.id,
                      child: Text(cat.name),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedCategoryId = val),
                  validator: (v) => v == null ? 'Please select a category' : null,
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => const Text('Failed to load categories'),
              ),
              const SizedBox(height: 16),

              AppTextField(
                label: 'Description',
                controller: _descriptionController,
                maxLines: 4,
                prefixIcon: const Icon(Icons.description_outlined),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'ISBN',
                      controller: _isbnController,
                      validator: Validators.isbn,
                      prefixIcon: const Icon(Icons.qr_code_outlined),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: 'Year',
                      controller: _yearController,
                      keyboardType: TextInputType.number,
                      prefixIcon: const Icon(Icons.calendar_today_outlined),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              AppButton(
                text: isEditing ? 'Update Book' : 'Add Book',
                onPressed: _save,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}