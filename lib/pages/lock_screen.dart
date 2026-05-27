import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';

const _paperBg = Color(0xFFFDF5E6);
const _inkBlack = Color(0xFF2C1810);
const _inkDark = Color(0xFF3E2723);
const _vermilion = Color(0xFFC41E3A);

class LockScreen extends StatefulWidget {
  final Widget child;

  const LockScreen({super.key, required this.child});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  bool _locked = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final has = await AuthService.hasPassword();
    if (mounted) {
      setState(() {
        _locked = has;
        _loading = false;
      });
    }
  }

  void _unlock() {
    setState(() => _locked = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: _paperBg,
        body: Center(
          child: CircularProgressIndicator(color: _vermilion),
        ),
      );
    }
    if (!_locked) return widget.child;
    return _LockPage(onUnlock: _unlock);
  }
}

class _LockPage extends StatefulWidget {
  final VoidCallback onUnlock;

  const _LockPage({required this.onUnlock});

  @override
  State<_LockPage> createState() => _LockPageState();
}

class _LockPageState extends State<_LockPage> {
  final _ctrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final ok = await AuthService.verify(_ctrl.text);
    if (!mounted) return;
    if (ok) {
      widget.onUnlock();
    } else {
      setState(() => _error = "密码错误");
      _ctrl.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _paperBg,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wb_twilight, color: _vermilion, size: 48),
              const SizedBox(height: 20),
              Text(
                "月华账本",
                style: GoogleFonts.zcoolXiaoWei(
                  fontSize: 28,
                  color: _inkBlack,
                  letterSpacing: 6,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "输入密码解锁",
                style: GoogleFonts.notoSerifSc(
                  fontSize: 14,
                  color: _inkDark.withValues(alpha: 0.6),
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _ctrl,
                obscureText: true,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: "密码",
                  prefixIcon: const Icon(Icons.lock_outline),
                  errorText: _error,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: const Text("解 锁"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
