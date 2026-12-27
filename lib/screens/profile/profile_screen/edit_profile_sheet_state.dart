part of '../profile_screen.dart';

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _studentId;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.auth.account?.name ?? '');
    _phone = TextEditingController(text: widget.auth.account?.phone ?? '');
    _studentId = TextEditingController(
      text: widget.auth.account?.studentId ?? '',
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _studentId.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await widget.auth.completeProfile(
      name: _name.text,
      phone: _phone.text,
      studentId: _studentId.text,
    );
    if (!mounted || widget.auth.error != null) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: AppRadii.pill,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Өөрийн мэдээлэл',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Нэр'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Нэрээ оруулна уу.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Утас',
                hintText: '8 оронтой, 6-9-өөр эхэлсэн',
              ),
              validator: (value) {
                final phone = value?.trim() ?? '';
                return RegExp(r'^[6-9][0-9]{7}$').hasMatch(phone)
                    ? null
                    : 'Утас 6-9 цифрээр эхэлсэн 8 оронтой байна.';
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _studentId,
              decoration: const InputDecoration(labelText: 'Оюутны ID'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Оюутны ID оруулна уу.'
                  : null,
            ),
            if (widget.auth.error != null) ...[
              const SizedBox(height: 12),
              Text(
                widget.auth.error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: widget.auth.isLoading ? null : _save,
              child: const Text('Хадгалах'),
            ),
          ],
        ),
      ),
    );
  }
}
