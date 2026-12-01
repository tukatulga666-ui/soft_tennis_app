import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../services/api_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.register});

  final Future<Map<String, dynamic>> Function({
    required String email,
    required String password,
    required String name,
    required String gender,
    required String role,
    String? surname,
    DateTime? birthDate,
    String? phone,
    String? clubName,
  })?
  register;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _surname = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _phone = TextEditingController();
  final _club = TextEditingController();
  String _gender = 'MALE';
  String _role = 'USER';
  DateTime? _birthDate;
  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _surname.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _phone.dispose();
    _club.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_submitting || !(_formKey.currentState?.validate() ?? false)) return;
    if (_birthDate == null) {
      setState(() => _error = 'Төрсөн огноог сонгоно уу.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      if (widget.register case final register?) {
        await register(
          email: _email.text,
          password: _password.text,
          name: _name.text,
          surname: _surname.text,
          gender: _gender,
          role: _role,
          birthDate: _birthDate,
          phone: _phone.text,
          clubName: _club.text,
        );
      } else {
        await ApiService.instance.register(
          email: _email.text,
          password: _password.text,
          name: _name.text,
          surname: _surname.text,
          gender: _gender,
          role: _role,
          birthDate: _birthDate,
          phone: _phone.text,
          clubName: _club.text,
        );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _role == 'REFEREE'
                  ? 'Шүүгчийн бүртгэлийн хүсэлт илгээгдлээ. Админ батлахыг хүлээнэ үү.'
                  : 'Бүртгэл амжилттай үүслээ. Нэвтэрнэ үү.',
            ),
          ),
        );
        Navigator.pop(context);
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Шинэ бүртгэл')),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _role,
                    decoration: const InputDecoration(
                      labelText: 'Бүртгүүлэх төрөл',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'USER', child: Text('Тамирчин')),
                      DropdownMenuItem(value: 'REFEREE', child: Text('Шүүгч')),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _role = value);
                    },
                  ),
                  if (_role == 'REFEREE') ...[
                    const SizedBox(height: 8),
                    Text(
                      'Шүүгчийн эрхийг шууд олгохгүй. Админ баталгаажуулсны дараа нэвтрэх боломжтой.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _surname,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Овог'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Овгоо оруулна уу.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _name,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Нэр'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Нэрээ оруулна уу.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final now = DateTime.now();
                      final selected = await showDatePicker(
                        context: context,
                        initialDate:
                            _birthDate ??
                            DateTime(now.year - 18, now.month, now.day),
                        firstDate: DateTime(1900),
                        lastDate: now,
                      );
                      if (selected != null) {
                        setState(() => _birthDate = selected);
                      }
                    },
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text(
                      _birthDate == null
                          ? 'Төрсөн он сар өдөр сонгох'
                          : 'Төрсөн огноо: ${DateFormat('yyyy.MM.dd').format(_birthDate!)}',
                    ),
                  ),
                  if (_birthDate == null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'Төрсөн огноог сонгоно уу.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Утасны дугаар',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (value) {
                      final phone = value?.trim() ?? '';
                      if (phone.isEmpty) return 'Утасны дугаараа оруулна уу.';
                      if (!RegExp(r'^[0-9+ ()-]{7,20}$').hasMatch(phone)) {
                        return 'Зөв утасны дугаар оруулна уу.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _club,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Клуб',
                      prefixIcon: Icon(Icons.groups_outlined),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Клубын нэрээ оруулна уу.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'И-мэйл'),
                    validator: (value) {
                      final email = value?.trim() ?? '';
                      return email.contains('@')
                          ? null
                          : 'Зөв и-мэйл хаяг оруулна уу.';
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _gender,
                    decoration: const InputDecoration(labelText: 'Хүйс'),
                    items: const [
                      DropdownMenuItem(value: 'MALE', child: Text('Эрэгтэй')),
                      DropdownMenuItem(value: 'FEMALE', child: Text('Эмэгтэй')),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _gender = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _password,
                    obscureText: !_showPassword,
                    decoration: InputDecoration(
                      labelText: 'Нууц үг',
                      suffixIcon: IconButton(
                        tooltip: _showPassword
                            ? 'Нууц үг нуух'
                            : 'Нууц үг харах',
                        onPressed: () =>
                            setState(() => _showPassword = !_showPassword),
                        icon: Icon(
                          _showPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                    validator: (value) =>
                        (value?.length ?? 0) < 8 ? '8-аас дээш тэмдэгт.' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _confirmPassword,
                    obscureText: !_showConfirmPassword,
                    decoration: InputDecoration(
                      labelText: 'Нууц үг давтах',
                      suffixIcon: IconButton(
                        tooltip: _showConfirmPassword
                            ? 'Нууц үг нуух'
                            : 'Нууц үг харах',
                        onPressed: () => setState(
                          () => _showConfirmPassword = !_showConfirmPassword,
                        ),
                        icon: Icon(
                          _showConfirmPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                    validator: (value) => value != _password.text
                        ? 'Нууц үг таарахгүй байна.'
                        : null,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _submitting ? null : _register,
                    child: _submitting
                        ? const CircularProgressIndicator()
                        : const Text('Бүртгүүлэх'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
