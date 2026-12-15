import 'package:flutter/material.dart';
import '../../../core/widgets/basya_components.dart';
import '../../forms/presentation/form_widgets.dart';
import '../../auth/domain/auth_session.dart';
import '../data/delete_account_api.dart';

class DeleteAccountPage extends StatefulWidget {
  const DeleteAccountPage({
    super.key,
    required this.session,
    required this.onDeleted,
    this.api,
  });
  final AuthSession session;
  final Future<void> Function() onDeleted;
  final DeleteAccountApi? api;
  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  final _password = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _personalData = false,
      _hidden = true,
      _busy = false,
      _uncertain = false,
      _deleted = false;
  String? _error;
  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    try {
      await widget.onDeleted();
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'Akun sudah dihapus, tetapi pembersihan sesi belum selesai. Ketuk Kembali ke login untuk mencoba lagi.',
        );
      }
    }
  }

  Future<void> _submit() async {
    if (_busy || _uncertain || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus akun Anda?'),
        content: Text(
          _personalData
              ? 'Akun akan dinonaktifkan dan penghapusan data pribadi akan diajukan. Anda tidak dapat login kembali tanpa reaktivasi admin.'
              : 'Akun akan dinonaktifkan tanpa mengajukan penghapusan data pribadi. Anda tidak dapat login kembali tanpa reaktivasi admin.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Ya, hapus akun'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (confirmed != true) {
      setState(() => _busy = false);
      return;
    }
    setState(() => _error = null);
    try {
      await (widget.api ?? DeleteAccountApi()).delete(
        widget.session,
        _password.text,
        _personalData,
      );
      _password.clear();
      if (!mounted) return;
      setState(() => _deleted = true);
      await _finish();
    } on DeleteAccountFailure catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _uncertain = error.uncertain;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error =
              'Permintaan belum dapat diproses. Silakan periksa sesi Anda.';
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy && !_deleted,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Hapus akun'),
        automaticallyImplyLeading: !_deleted,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const FormNotice(
                  'Setelah akun dihapus, Anda tidak dapat menggunakan akun atau login kembali tanpa reaktivasi admin. Data transaksi tetap disimpan untuk histori finansial dan audit.',
                  warning: true,
                ),
                const SizedBox(height: 24),
                if (!_deleted) ...[
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Ajukan penghapusan data pribadi'),
                    subtitle: const Text(
                      'Data transaksi yang diperlukan untuk audit tetap disimpan.',
                    ),
                    value: _personalData,
                    onChanged: _busy || _uncertain
                        ? null
                        : (v) => setState(() => _personalData = v),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _password,
                    obscureText: _hidden,
                    autocorrect: false,
                    enableSuggestions: false,
                    enabled: !_busy && !_uncertain,
                    decoration: InputDecoration(
                      labelText: 'Kata sandi saat ini',
                      suffixIcon: IconButton(
                        tooltip: _hidden
                            ? 'Tampilkan kata sandi'
                            : 'Sembunyikan kata sandi',
                        onPressed: () => setState(() => _hidden = !_hidden),
                        icon: Icon(
                          _hidden
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: (v) => v == null || v.isEmpty
                        ? 'Masukkan kata sandi saat ini.'
                        : null,
                  ),
                  const SizedBox(height: 24),
                ],
                if (_error != null) ...[
                  FormNotice(_error!, warning: true),
                  const SizedBox(height: 16),
                ],
                BasyaActionButton(
                  label: _deleted ? 'Kembali ke login' : 'Hapus akun',
                  style: BasyaActionStyle.danger,
                  expand: true,
                  loading: _busy,
                  onPressed: _busy
                      ? null
                      : _deleted
                      ? _finish
                      : _uncertain
                      ? null
                      : _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
