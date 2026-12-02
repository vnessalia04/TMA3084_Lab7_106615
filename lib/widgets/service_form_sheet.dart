import 'package:material_ui/material_ui.dart';
import '../models/service_item.dart';
import '../theme/app_theme.dart';

// What the form gives back when the user taps Save
class ServiceFormResult {
  final String title;
  final String description;
  final String iconName;

  ServiceFormResult({
    required this.title,
    required this.description,
    required this.iconName,
  });
}

class ServiceFormSheet extends StatefulWidget {
  final ServiceItem? existing; // null = adding a new service

  const ServiceFormSheet({super.key, this.existing});

  @override
  State<ServiceFormSheet> createState() => _ServiceFormSheetState();
}

class _ServiceFormSheetState extends State<ServiceFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late String _selectedIcon;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    // If editing, fill the form with the old values
    _titleController =
        TextEditingController(text: widget.existing?.title ?? '');
    _descController =
        TextEditingController(text: widget.existing?.description ?? '');
    _selectedIcon = widget.existing?.iconName ?? 'hair';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    // Close the sheet and send the values back to the Service page
    Navigator.pop(
      context,
      ServiceFormResult(
        title: _titleController.text,
        description: _descController.text,
        iconName: _selectedIcon,
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.charcoal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Lift the sheet above the keyboard
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Grey handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Title row + close button
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isEditing ? 'EDIT TREATMENT' : 'NEW TREATMENT',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.4,
                            color: AppColors.plum.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _isEditing ? 'Edit Service' : 'Add New Service',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.plum,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.peach.withValues(alpha: 0.25),
                      foregroundColor: AppColors.plum,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Title
              _fieldLabel('Service Title'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'e.g. Signature Glow Facial',
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Please enter a title'
                    : null,
              ),
              const SizedBox(height: 16),

              // Description
              _fieldLabel('Description'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descController,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Brief treatment details & benefits...',
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Please enter a description'
                    : null,
              ),
              const SizedBox(height: 20),

              // Icon picker header
              Row(
                children: [
                  _fieldLabel('Service Icon'),
                  const Spacer(),
                  Text(
                    serviceCategoryLabels[_selectedIcon] ?? '',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.plum,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Icon tiles with names (4 per row)
              LayoutBuilder(
                builder: (context, constraints) {
                  const spacing = 10.0;
                  final tileWidth = (constraints.maxWidth - spacing * 3) / 4;

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: serviceIcons.entries.map((entry) {
                      final isSelected = entry.key == _selectedIcon;
                      final label =
                          serviceCategoryLabels[entry.key] ?? entry.key;

                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedIcon = entry.key),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: tileWidth,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color:
                                isSelected ? AppColors.plum : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.plum
                                  : AppColors.peach.withValues(alpha: 0.6),
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: AppColors.plum
                                          .withValues(alpha: 0.25),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : [],
                          ),
                          child: Column(
                            children: [
                              Icon(
                                entry.value,
                                size: 24,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.plum,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.charcoal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Save button
              ElevatedButton.icon(
                onPressed: _save,
                icon: Icon(_isEditing ? Icons.save : Icons.check),
                label: Text(_isEditing ? 'Save Changes' : 'Save Service'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}