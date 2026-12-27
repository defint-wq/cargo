part of '../add_screen.dart';

class _RegisterParcelTabState extends State<_RegisterParcelTab> {
  final _formKey = GlobalKey<FormState>();
  final _trackingController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _store = 'Taobao';
  bool _saving = false;

  @override
  void dispose() {
    _trackingController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveParcel() async {
    if (!_formKey.currentState!.validate()) return;

    final account = context.read<AuthProvider>().account;
    if (account == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Нэвтэрсэн хэрэглэгчийн мэдээлэл олдсонгүй.'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    final now = DateTime.now();
    final trackingId = _trackingController.text.trim().toUpperCase();
    final parcel = Parcel(
      trackingId: trackingId,
      userId: account.uid,
      title: _descriptionController.text.trim(),
      store: _store,
      status: ParcelStatus.registered,
      createdAt: now,
      updatedAt: now,
      timeline: [ParcelTimelineEntry(title: 'Захиалга бүртгэгдлээ', time: now)],
      ownerName: account.name,
      ownerPhone: account.phone,
      ownerStudentId: account.studentId,
    );

    try {
      await context.read<ParcelProvider>().addParcel(
        parcel,
        isAdmin: account.isAdmin,
      );
      if (mounted) context.go('/parcels');
    } on FirebaseException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ачаа хадгалж чадсангүй: ${error.message}')),
        );
      }
    } on StateError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ачаа хадгалж чадсангүй: ${error.message}')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 132),
        children: [
          Text(
            'Захиалгын мэдээлэл',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Трак код болон барааны мэдээллээ оруулна уу.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 22),
          _FieldLabel(label: 'Трак код'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _trackingController,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [
              TextInputFormatter.withFunction(
                (oldValue, newValue) =>
                    newValue.copyWith(text: newValue.text.toUpperCase()),
              ),
            ],
            decoration: _inputDecoration(
              hintText: 'Жишээ: UBC202612001',
              prefixIcon: Icons.qr_code_2_rounded,
            ),
            validator: (value) {
              final code = (value ?? '').trim().toUpperCase();
              return RegExp(r'^[A-Z0-9]{8,20}$').hasMatch(code)
                  ? null
                  : 'Трак код 8-20 латин үсэг, цифр байна.';
            },
          ),
          const SizedBox(height: 18),
          _FieldLabel(label: 'Барааны тайлбар'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _descriptionController,
            textCapitalization: TextCapitalization.sentences,
            decoration: _inputDecoration(
              hintText: 'Жишээ: Өвлийн хүрэм',
              prefixIcon: Icons.inventory_2_outlined,
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Барааны тайлбараа оруулна уу.'
                : null,
          ),
          const SizedBox(height: 20),
          const _FieldLabel(label: 'Дэлгүүр'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 9,
            runSpacing: 8,
            children: [
              for (final store in ['Taobao', '1688', 'Pinduoduo'])
                ChoiceChip(
                  label: Text(store),
                  selected: _store == store,
                  onSelected: (_) => setState(() => _store = store),
                  selectedColor: AppColors.cobalt,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: _store == store
                        ? AppColors.cobalt
                        : AppColors.border,
                  ),
                  labelStyle: TextStyle(
                    color: _store == store ? Colors.white : AppColors.obsidian,
                    fontWeight: FontWeight.w600,
                  ),
                  showCheckmark: false,
                ),
            ],
          ),
          const SizedBox(height: 26),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _saving ? null : _saveParcel,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.add_rounded),
              label: const Text('Ачаа бүртгэх'),
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
