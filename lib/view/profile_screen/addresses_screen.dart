import 'package:ecomace_app/models/profile_model.dart';
import 'package:ecomace_app/providers/auth/profile_provider.dart';
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:flutter/widgets.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ProfileProvider>().fetchAddresses();
    });
  }

  Future<void> _openForm({AddressModel? existing}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AuthTheme.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AddressFormSheet(existing: existing),
    );
  }

  Future<void> _confirmDelete(AddressModel address) async {
    final provider = context.read<ProfileProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Delete address?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        content: Text(
          '${address.street}, ${address.city}',
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete', style: TextStyle(color: Colors.red.shade600)),
          ),
        ],
      ),
    );

    if (ok != true) return;

    final deleted = await provider.deleteAddress(address.id);
    if (!deleted) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Could not delete address'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red.shade600,
        ),
      );
      provider.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    AuthTheme.bindTo(context);
    final provider = context.watch<ProfileProvider>();
    final addresses = provider.addresses;

    Widget body;
    if (provider.isLoadingAddresses && addresses.isEmpty) {
      body = Center(child: CircularProgressIndicator(color: AuthTheme.accent));
    } else if (addresses.isEmpty) {
      body = _empty(provider.errorMessage);
    } else {
      body = RefreshIndicator(
        color: AuthTheme.accent,
        onRefresh: () => context.read<ProfileProvider>().fetchAddresses(),
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          itemCount: addresses.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) => _addressCard(addresses[i]),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AuthTheme.scaffoldTint,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AuthTheme.textPrimary,
        title: Text(
          'My addresses',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AuthTheme.textPrimary,
          ),
        ),
      ),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: AuthTheme.accent,
        foregroundColor: Colors.white,
        elevation: 0,
        icon: const Icon(Iconsax.add, size: 20),
        label: Text(
          'Add address',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _empty(String? error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: AuthTheme.accent.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Iconsax.location, size: 32, color: AuthTheme.accent),
            ),
            const SizedBox(height: 16),
            Text(
              error ?? 'No addresses yet',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AuthTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              error == null
                  ? 'Add one so we know where to deliver.'
                  : 'Pull down or tap below to try again.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AuthTheme.textMuted,
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: () =>
                    context.read<ProfileProvider>().fetchAddresses(),
                child: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _addressCard(AddressModel a) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
      decoration: BoxDecoration(
        color: AuthTheme.cardWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AuthTheme.borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AuthTheme.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Iconsax.location, size: 20, color: AuthTheme.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a.street,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AuthTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  a.city,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AuthTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert_rounded, color: AuthTheme.textMuted),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            onSelected: (v) {
              if (v == 'edit') _openForm(existing: a);
              if (v == 'delete') _confirmDelete(a);
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'edit',
                child: Text('Edit', style: GoogleFonts.poppins(fontSize: 13)),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text(
                  'Delete',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.red.shade600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ───────────── Add / edit form (own State so it owns its controllers) ─────────────

class _AddressFormSheet extends StatefulWidget {
  const _AddressFormSheet({this.existing});

  final AddressModel? existing;

  @override
  State<_AddressFormSheet> createState() => _AddressFormSheetState();
}

class _AddressFormSheetState extends State<_AddressFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _streetCtrl;
  late final TextEditingController _cityCtrl;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _streetCtrl = TextEditingController(text: widget.existing?.street ?? '');
    _cityCtrl = TextEditingController(text: widget.existing?.city ?? '');
  }

  @override
  void dispose() {
    _streetCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.poppins(fontSize: 13, color: AuthTheme.textMuted),
      prefixIcon: Icon(icon, size: 20, color: AuthTheme.accent),
      filled: true,
      fillColor: AuthTheme.fieldFill,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AuthTheme.accent, width: 1.2),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final provider = context.read<ProfileProvider>();
    setState(() {
      _busy = true;
      _error = null;
    });

    final street = _streetCtrl.text.trim();
    final city = _cityCtrl.text.trim();

    final ok = widget.existing == null
        ? await provider.addAddress(street: street, city: city)
        : await provider.updateAddress(
            widget.existing!.id,
            street: street,
            city: city,
          );

    if (!mounted) return;

    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() {
        _busy = false;
        _error = provider.errorMessage ?? 'Something went wrong';
      });
      provider.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEdit ? 'Edit address' : 'Add address',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AuthTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _streetCtrl,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              decoration: _decoration('Street', Iconsax.location),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Please enter a street'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _cityCtrl,
              textInputAction: TextInputAction.done,
              textCapitalization: TextCapitalization.words,
              decoration: _decoration('City', Iconsax.buildings),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Please enter a city'
                  : null,
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.red.shade600,
                ),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: _busy ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AuthTheme.accent,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AuthTheme.accent.withValues(
                    alpha: 0.6,
                  ),
                  disabledForegroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        isEdit ? 'Save changes' : 'Save address',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
