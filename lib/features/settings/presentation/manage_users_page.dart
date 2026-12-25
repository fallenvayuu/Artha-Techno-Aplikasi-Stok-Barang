import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/services/cloud_sync_service.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../auth/providers/auth_provider.dart';

class ManageUsersPage extends ConsumerWidget {
  const ManageUsersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(allUsersProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Pengguna')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showUserDialog(context, ref),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Tambah'),
      ),
      body: usersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Gagal memuat pengguna: $err')),
        data: (users) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          itemCount: users.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, idx) {
            final u = users[idx];
            final role = UserRole.fromCode(u.role);
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: u.isActive
                      ? (role == UserRole.admin
                          ? cs.primaryContainer
                          : cs.secondaryContainer)
                      : cs.surfaceContainerHighest,
                  child: Icon(
                    role == UserRole.admin
                        ? Icons.admin_panel_settings_rounded
                        : Icons.person_rounded,
                    color: u.isActive ? cs.primary : cs.onSurfaceVariant,
                  ),
                ),
                title: Text(
                  u.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    decoration:
                        u.isActive ? null : TextDecoration.lineThrough,
                  ),
                ),
                subtitle: Text(
                  '${role.label} • ${u.isActive ? 'Aktif' : 'Nonaktif'}',
                ),
                trailing: IconButton(
                  tooltip: 'Ubah Pengguna',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _showUserDialog(context, ref, existing: u),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showUserDialog(
    BuildContext context,
    WidgetRef ref, {
    User? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final pinCtrl = TextEditingController();
    var role =
        existing != null ? UserRole.fromCode(existing.role) : UserRole.karyawan;
    var isActive = existing?.isActive ?? true;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'Tambah Pengguna' : 'Ubah Pengguna'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nama Pengguna *',
                    ),
                    validator: (v) =>
                        AppValidators.requiredText(v, label: 'Nama'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<UserRole>(
                    key: ValueKey('role_$role'),
                    initialValue: role,
                    decoration: const InputDecoration(labelText: 'Peran *'),
                    items: UserRole.values
                        .map(
                          (r) => DropdownMenuItem(
                            value: r,
                            child: Text(r.label),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => role = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: pinCtrl,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: InputDecoration(
                      labelText: existing == null
                          ? 'PIN (4–6 digit) *'
                          : 'PIN Baru (kosongkan jika tetap)',
                    ),
                    validator: (v) =>
                        AppValidators.pin(v, optional: existing != null),
                  ),
                  if (existing != null) ...[
                    const SizedBox(height: 10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Akun Aktif'),
                      value: isActive,
                      onChanged: (v) => setState(() => isActive = v),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                try {
                  final dao = ref.read(userDaoProvider);
                  if (existing == null) {
                    final newId = await dao.createUser(
                      name: nameCtrl.text,
                      role: role,
                      pin: pinCtrl.text.trim(),
                    );
                    final created = await dao.getUserById(newId);
                    if (created != null) {
                      await ref.read(cloudSyncServiceProvider).pushUser(created);
                    }
                  } else {
                    await dao.updateUser(
                      userId: existing.id,
                      name: nameCtrl.text,
                      role: role,
                      isActive: isActive,
                      newPin: pinCtrl.text.trim().isEmpty
                          ? null
                          : pinCtrl.text.trim(),
                    );
                    final updated = await dao.getUserById(existing.id);
                    if (updated != null) {
                      await ref.read(cloudSyncServiceProvider).pushUser(updated);
                    }
                    await ref
                        .read(currentUserProvider.notifier)
                        .refreshCurrentUser();
                  }
                  if (ctx.mounted) Navigator.of(ctx).pop(true);
                } catch (e) {
                  if (ctx.mounted) {
                    showAppSnackBar(
                      ctx,
                      e.toString().replaceFirst('Bad state: ', ''),
                      isError: true,
                    );
                  }
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    nameCtrl.dispose();
    pinCtrl.dispose();

    if (saved == true && context.mounted) {
      showAppSnackBar(
        context,
        existing == null
            ? 'Pengguna baru berhasil ditambahkan.'
            : 'Data pengguna berhasil diperbarui.',
      );
    }
  }
}
