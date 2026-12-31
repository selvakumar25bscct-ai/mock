import 'package:material_ui/material_ui.dart';

import '../models/strayspark_models.dart';
import '../theme/app_tokens.dart';
import '../utils/app_validators.dart';
import 'app_buttons.dart';
import 'app_form_fields.dart';

/// Reusable dialog for registering a new volunteer or editing an existing profile.
class VolunteerFormDialog extends StatefulWidget {
  const VolunteerFormDialog({super.key, this.initial});

  final Volunteer? initial;

  static Future<Volunteer?> show(
    BuildContext context, {
    Volunteer? initial,
  }) {
    return showDialog<Volunteer>(
      context: context,
      builder: (_) => VolunteerFormDialog(initial: initial),
    );
  }

  @override
  State<VolunteerFormDialog> createState() => _VolunteerFormDialogState();
}

class _VolunteerFormDialogState extends State<VolunteerFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _areaController;
  late final TextEditingController _availabilityController;

  @override
  void initState() {
    super.initState();
    final v = widget.initial;
    _nameController = TextEditingController(text: v?.name ?? '');
    _phoneController = TextEditingController(text: v?.phone ?? '');
    _areaController = TextEditingController(text: v?.serviceArea ?? '');
    _availabilityController = TextEditingController(
      text: v?.availabilityNotes ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _areaController.dispose();
    _availabilityController.dispose();
    super.dispose();
  }

  String? _nullable(String raw) {
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final existing = widget.initial;
    Navigator.of(context).pop(
      Volunteer(
        id: existing?.id,
        name: _nameController.text.trim(),
        phone: _nullable(_phoneController.text),
        serviceArea: _nullable(_areaController.text),
        availabilityNotes: _nullable(_availabilityController.text),
        isActive: existing?.isActive ?? true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initial != null;
    return AlertDialog(
      title: Text(isEditing ? 'Edit volunteer' : 'Register volunteer'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: _nameController,
                label: 'Full name',
                prefixIcon: Icons.person_outline,
                maxLength: 100,
                validator: (v) =>
                    AppValidators.safeText(v, maxLength: 100, fieldName: 'Name'),
              ),
              const SizedBox(height: AppTokens.spaceMd),
              AppTextField(
                controller: _phoneController,
                label: 'Phone (optional)',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                maxLength: 20,
                validator: (v) =>
                    AppValidators.phone(v, required: false),
              ),
              const SizedBox(height: AppTokens.spaceMd),
              AppTextField(
                controller: _areaController,
                label: 'Service area',
                prefixIcon: Icons.place_outlined,
                maxLength: 100,
                validator: (v) =>
                    AppValidators.safeText(
                      v,
                      required: false,
                      maxLength: 100,
                      fieldName: 'Service area',
                    ),
              ),
              const SizedBox(height: AppTokens.spaceMd),
              AppTextField(
                controller: _availabilityController,
                label: 'Availability notes',
                prefixIcon: Icons.schedule_outlined,
                maxLength: 500,
                validator: (v) =>
                    AppValidators.safeText(
                      v,
                      required: false,
                      maxLength: 500,
                      fieldName: 'Availability notes',
                    ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        AppPrimaryButton(
          label: isEditing ? 'Save changes' : 'Register',
          onPressed: _submit,
        ),
      ],
    );
  }
}
