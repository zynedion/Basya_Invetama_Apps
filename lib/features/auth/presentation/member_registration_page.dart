import 'package:flutter/material.dart';
import '../data/registration_options_api.dart';
import '../data/member_registration_api.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/basya_components.dart';
import '../../forms/domain/form_preview.dart';
import '../../forms/presentation/form_widgets.dart';

class MemberRegistrationPage extends StatefulWidget {
  const MemberRegistrationPage({
    super.key,
    this.optionsApi,
    this.registrationApi,
  });
  final RegistrationOptionsApi? optionsApi;
  final MemberRegistrationApi? registrationApi;

  @override
  State<MemberRegistrationPage> createState() => _MemberRegistrationPageState();
}

class _MemberRegistrationPageState extends State<MemberRegistrationPage> {
  final _controllers = <String, TextEditingController>{};
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _hidePassword = true;
  bool _hideConfirmation = true;

  bool _jointIncome = false;
  final _form = GlobalKey<FormState>();
  late final _api = widget.optionsApi ?? RegistrationOptionsApi();
  Map<String, dynamic>? _options;
  String? _optionsError;
  final _selected = <String, int?>{};
  final _birthDates = <String, DateTime>{};
  final _attachments = <String, LocalAttachment?>{};
  String _person = 'member';
  bool _busy = false;
  bool _uncertain = false;
  String? _submitError;
  Map<String, dynamic>? _result;

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  Future<void> _loadOptions() async {
    setState(() => _optionsError = null);
    try {
      final options = await _api.load();
      if (mounted) setState(() => _options = options);
    } catch (_) {
      if (mounted) {
        setState(() => _optionsError = 'Pilihan pendaftaran gagal dimuat.');
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Widget _text(
    String label, {
    bool optional = false,
    int lines = 1,
    TextInputType? keyboard,
    bool currency = false,
  }) {
    return TextFormField(
      key: ValueKey('$_person:$label'),
      controller: _controllers.putIfAbsent(
        '$_person:$label',
        TextEditingController.new,
      ),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      keyboardType: keyboard,
      maxLines: lines,
      textInputAction: lines > 1
          ? TextInputAction.newline
          : TextInputAction.next,
      inputFormatters: currency ? [RupiahInputFormatter()] : null,
      decoration: InputDecoration(
        labelText: optional ? '$label (opsional)' : label,
        prefixText: currency ? 'Rp ' : null,
        errorMaxLines: 3,
      ),
      validator: (value) {
        final text = value?.trim() ?? '';
        if (text.isEmpty) return optional ? null : '$label wajib diisi.';
        if (label == 'Nomor KTP' && !RegExp(r'^\d{16}$').hasMatch(text)) {
          return 'Nomor KTP harus 16 digit.';
        }
        if (label == 'Email' &&
            !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)) {
          return 'Masukkan email yang valid.';
        }
        return null;
      },
    );
  }

  Widget _optionsDropdown(String label) {
    final source = {
      'Bank': 'banks',
      'Status perkawinan': 'marital_statuses',
      'Pekerjaan': 'professions',
      'Status karyawan': 'employee_statuses',
    }[label]!;
    final key = '$_person:$source';
    final items = (_options?[source] as List?) ?? [];
    return DropdownButtonFormField<int>(
      key: ValueKey(key),
      initialValue: _selected[key],
      isExpanded: true,
      decoration: InputDecoration(labelText: label, errorMaxLines: 3),
      items: [
        for (final item in items)
          DropdownMenuItem<int>(
            value: item['id'] as int,
            child: Text(
              item['name'].toString().trim(),
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: items.isEmpty
          ? null
          : (value) => setState(() => _selected[key] = value),
      validator: (value) =>
          value == null ? 'Pilih ${label.toLowerCase()}.' : null,
    );
  }

  Widget _date(String person) => FormField<DateTime>(
    key: ValueKey('$person:birth'),
    validator: (_) {
      final date = _birthDates[person];
      if (date == null) return 'Pilih tanggal lahir.';
      final now = DateTime.now();
      if (person == 'member' &&
          DateTime(date.year + 17, date.month, date.day).isAfter(now)) {
        return 'Usia minimal 17 tahun.';
      }
      return null;
    },
    builder: (field) => InkWell(
      onTap: () async {
        final now = DateTime.now();
        final date = await showDatePicker(
          context: context,
          initialDate: _birthDates[person] ?? DateTime(now.year - 20),
          firstDate: DateTime(1900),
          lastDate: now,
        );
        if (date != null && mounted) {
          field.didChange(date);
          setState(() => _birthDates[person] = date);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Tanggal lahir',
          errorText: field.errorText,
          suffixIcon: const Icon(Icons.calendar_today_outlined),
        ),
        child: Text(
          _birthDates[person] == null
              ? 'Pilih tanggal'
              : '${_birthDates[person]!.day}/${_birthDates[person]!.month}/${_birthDates[person]!.year}',
        ),
      ),
    ),
  );

  Widget _section(String title, List<Widget> fields) => Padding(
    key: ValueKey(title),
    padding: const EdgeInsets.only(bottom: 32),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormSection(title),
        const SizedBox(height: 16),
        for (var i = 0; i < fields.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          fields[i],
        ],
      ],
    ),
  );

  Widget _passwordField({bool confirm = false}) {
    final hidden = confirm ? _hideConfirmation : _hidePassword;
    return TextFormField(
      controller: confirm ? _confirmation : _password,
      obscureText: hidden,
      autocorrect: false,
      enableSuggestions: false,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      textInputAction: confirm ? TextInputAction.done : TextInputAction.next,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: confirm ? 'Konfirmasi kata sandi' : 'Kata sandi',
        errorMaxLines: 3,
        suffixIcon: IconButton(
          tooltip: hidden ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
          onPressed: () => setState(() {
            if (confirm) {
              _hideConfirmation = !hidden;
            } else {
              _hidePassword = !hidden;
            }
          }),
          icon: Icon(
            hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          ),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Kata sandi wajib diisi.';
        if (value.length < 8 || value.length > 72) {
          return 'Gunakan 8 sampai 72 karakter.';
        }
        if (confirm && value != _password.text) return 'Kata sandi belum sama.';
        return null;
      },
    );
  }

  List<Widget> _identity(String person, {bool partner = false}) {
    _person = person;
    final fields = <Widget>[
      _section(partner ? 'Data pribadi partner' : '01  Data pribadi', [
        _text('Nomor KTP', keyboard: TextInputType.number),
        _text('Nama lengkap'),
        _text('Alamat', lines: 3),
        _text('Nomor HP', keyboard: TextInputType.phone),
        _text('Tempat lahir'),
        _date(person),
        _text('Nama ibu kandung'),
        _text('Email', optional: partner, keyboard: TextInputType.emailAddress),
        if (!partner) _optionsDropdown('Status perkawinan'),
        BasyaAttachmentField(
          label: 'Foto KTP',
          required: true,
          imageOnly: true,
          key: ValueKey('$person:ktp'),
          onChanged: (file) => _attachments[person] = file,
        ),
      ]),
      if (!partner)
        _section('02  Rekening bank', [
          _optionsDropdown('Bank'),
          _text('Nomor rekening', keyboard: TextInputType.number),
          _text('Nama pemilik rekening'),
        ]),
      _section(
        partner ? 'Informasi pekerjaan partner' : '03  Informasi pekerjaan',
        [
          _optionsDropdown('Pekerjaan'),
          _text('Nama perusahaan'),
          _text('Alamat perusahaan', lines: 3),
          _text('Nomor telepon perusahaan', keyboard: TextInputType.phone),
          _text('Jabatan'),
          _text('Penghasilan', keyboard: TextInputType.number, currency: true),
          _text('Lama bekerja'),
          _optionsDropdown('Status karyawan'),
        ],
      ),
    ];
    _person = 'member';
    return fields;
  }

  Map<String, String> _payload() {
    String value(String person, String label) =>
        _controllers['$person:$label']?.text.trim() ?? '';
    String date(String person) =>
        _birthDates[person]!.toIso8601String().substring(0, 10);
    final fields = <String, String>{
      'is_join_come': _jointIncome ? 'Y' : 'N',
      'password': _password.text,
      'password_confirmation': _confirmation.text,
      'dob': date('member'),
      'bank_id': _selected['member:banks'].toString(),
      'marital_status': _selected['member:marital_statuses'].toString(),
    };
    const member = {
      'no_ktp': 'Nomor KTP',
      'full_name': 'Nama lengkap',
      'address': 'Alamat',
      'contact': 'Nomor HP',
      'pob': 'Tempat lahir',
      'mothers_name': 'Nama ibu kandung',
      'email': 'Email',
      'norek': 'Nomor rekening',
      'account_name': 'Nama pemilik rekening',
      'company_name': 'Nama perusahaan',
      'company_address': 'Alamat perusahaan',
      'company_tlp': 'Nomor telepon perusahaan',
      'job_position': 'Jabatan',
      'long_working': 'Lama bekerja',
      'family_name': 'Nama lengkap kerabat',
      'family_contact': 'Nomor HP kerabat',
      'family_address': 'Alamat kerabat',
      'family_relationship_status': 'Hubungan dengan kerabat',
    };
    for (final e in member.entries) {
      fields[e.key] = value('member', e.value);
    }
    fields['profession'] = _selected['member:professions'].toString();
    fields['employee_status'] = _selected['member:employee_statuses']
        .toString();
    fields['take_home_pay'] = value(
      'member',
      'Penghasilan',
    ).replaceAll(RegExp(r'[^0-9]'), '');
    if (_jointIncome) {
      const partner = {
        'partner_ktp': 'Nomor KTP',
        'partner_name': 'Nama lengkap',
        'partner_address': 'Alamat',
        'partner_contact': 'Nomor HP',
        'partner_pob': 'Tempat lahir',
        'partner_mothers_name': 'Nama ibu kandung',
        'partner_email': 'Email',
        'partner_comp_name': 'Nama perusahaan',
        'partner_comp_address': 'Alamat perusahaan',
        'partner_comp_contact': 'Nomor telepon perusahaan',
        'partner_position': 'Jabatan',
        'partner_long_working': 'Lama bekerja',
      };
      for (final e in partner.entries) {
        fields[e.key] = value('partner', e.value);
      }
      if (fields['partner_email']!.isEmpty) fields.remove('partner_email');
      fields['partner_dob'] = date('partner');
      fields['partner_profession'] = _selected['partner:professions']
          .toString();
      fields['partner_emp_status'] = _selected['partner:employee_statuses']
          .toString();
      fields['partner_income'] = value(
        'partner',
        'Penghasilan',
      ).replaceAll(RegExp(r'[^0-9]'), '');
    }
    return fields;
  }

  Future<void> _submit() async {
    if (_busy || _uncertain || _options == null) return;
    if (!_form.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Periksa kembali field yang belum lengkap atau tidak valid.',
          ),
        ),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kirim pendaftaran?'),
        content: const Text(
          'Pastikan data dan foto KTP sudah benar. Akun dapat digunakan setelah admin memverifikasi KYC dan mengaktifkannya.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Periksa kembali'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (confirmed != true) {
      setState(() => _busy = false);
      return;
    }
    setState(() => _submitError = null);
    try {
      final result = await (widget.registrationApi ?? MemberRegistrationApi())
          .submit(
            _payload(),
            _attachments['member']!,
            _jointIncome ? _attachments['partner'] : null,
          );
      if (!mounted) return;
      _password.clear();
      _confirmation.clear();
      setState(() => _result = result);
    } on RegistrationFailure catch (error) {
      if (mounted) {
        setState(() {
          _submitError = error.message;
          _uncertain = error.uncertain;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      appBar: AppBar(title: const Text('Daftar anggota')),
      body: _result != null
          ? SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 56,
                    color: AppTheme.teal,
                  ),
                  const SizedBox(height: 24),
                  const FormSection('Pendaftaran terkirim'),
                  const SizedBox(height: 16),
                  FormValue(
                    'Nomor pendaftaran',
                    _result!['registration_id'].toString(),
                  ),
                  const SizedBox(height: 16),
                  const FormNotice(
                    'Menunggu verifikasi KYC. Anda baru dapat login setelah admin menyelesaikan verifikasi dan mengaktifkan akun.',
                  ),
                  const SizedBox(height: 24),
                  BasyaActionButton(
                    label: 'Kembali ke login',
                    onPressed: () => Navigator.pop(context),
                    style: BasyaActionStyle.emphasis,
                    expand: true,
                  ),
                ],
              ),
            )
          : AbsorbPointer(
              absorbing: _busy,
              child: SafeArea(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: Form(
                        key: _form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Lengkapi data untuk menjadi anggota Basya.',
                              style: TextStyle(color: AppTheme.muted),
                            ),
                            const SizedBox(height: 16),
                            const FormNotice(
                              'Lengkapi data sesuai identitas Anda. Pendaftaran akan diverifikasi oleh admin.',
                            ),
                            const SizedBox(height: 24),
                            if (_options == null && _optionsError == null)
                              const LinearProgressIndicator(),
                            if (_optionsError != null) ...[
                              Text(_optionsError!),
                              TextButton(
                                onPressed: _loadOptions,
                                child: const Text('Coba lagi'),
                              ),
                            ],
                            ..._identity('member'),
                            _section('04  Kerabat yang dapat dihubungi', [
                              _text('Nama lengkap kerabat'),
                              _text(
                                'Nomor HP kerabat',
                                keyboard: TextInputType.phone,
                              ),
                              _text('Alamat kerabat', lines: 3),
                              _text('Hubungan dengan kerabat'),
                            ]),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Join income'),
                              value: _jointIncome,
                              onChanged: (value) =>
                                  setState(() => _jointIncome = value),
                            ),
                            const SizedBox(height: 24),
                            if (_jointIncome)
                              ..._identity('partner', partner: true),
                            _section('05  Keamanan akun', [
                              _passwordField(),
                              _passwordField(confirm: true),
                            ]),
                            if (_submitError != null) ...[
                              FormNotice(_submitError!, warning: true),
                              const SizedBox(height: 16),
                            ],
                            BasyaActionButton(
                              label: 'Kirim pendaftaran',
                              onPressed: _busy || _uncertain || _options == null
                                  ? null
                                  : _submit,
                              loading: _busy,
                              style: BasyaActionStyle.emphasis,
                              expand: true,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Akun aktif setelah verifikasi dan persetujuan admin.',
                              style: TextStyle(
                                color: AppTheme.muted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    ),
  );
}
