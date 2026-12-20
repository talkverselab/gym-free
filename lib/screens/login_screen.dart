import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/storage.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';

/// Sign in with an ID and password. Optional — the app works without it.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _id = TextEditingController();
  final _pw = TextEditingController();
  bool _busy = false;
  bool _hide = true;
  String? _error;

  @override
  void dispose() {
    _id.dispose();
    _pw.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_id.text.trim().isEmpty || _pw.text.isEmpty) {
      setState(() => _error = S.t('loginEmpty'));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await AuthService.signIn(_id.text, _pw.text);
      // bring this account's records onto the device
      await Storage.syncDown();
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.status == 401
          ? S.t('loginWrong')
          : '${S.t('loginFailed')} (${e.message})');
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '${S.t('loginFailed')} ($e)');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Apple / Google: one tap, no form.
  Future<void> _social(Future<bool> Function() signIn) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (!await signIn()) return; // sheet closed
      await Storage.syncDown();
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = '${S.t('loginFailed')} (${e.message})');
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '${S.t('loginFailed')} ($e)');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _socialButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color background,
    required Color foreground,
  }) =>
      SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton.icon(
          onPressed: _busy ? null : onTap,
          style: FilledButton.styleFrom(
            backgroundColor: background,
            foregroundColor: foreground,
          ),
          icon: Icon(icon, size: 22),
          label: Text(label,
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t('loginTitle'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(S.t('loginBody'),
              style: const TextStyle(
                  color: GfColors.textDim, fontSize: 13, height: 1.5)),
          const SizedBox(height: 24),
          if (AuthService.appleAvailable) ...[
            _socialButton(
              icon: Icons.apple,
              label: S.t('loginApple'),
              background: Colors.white,
              foreground: Colors.black,
              onTap: () => _social(AuthService.signInWithApple),
            ),
            const SizedBox(height: 12),
          ],
          if (AuthService.googleAvailable) ...[
            _socialButton(
              icon: Icons.g_mobiledata,
              label: S.t('loginGoogle'),
              background: GfColors.surfaceHi,
              foreground: Colors.white,
              onTap: () => _social(AuthService.signInWithGoogle),
            ),
            const SizedBox(height: 12),
          ],
          if (AuthService.appleAvailable || AuthService.googleAvailable) ...[
            const SizedBox(height: 12),
            Row(children: [
              const Expanded(child: Divider(color: GfColors.surfaceHi)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(S.t('loginOrId'),
                    style: const TextStyle(
                        color: GfColors.textDim, fontSize: 12)),
              ),
              const Expanded(child: Divider(color: GfColors.surfaceHi)),
            ]),
            const SizedBox(height: 16),
          ],
          TextField(
            controller: _id,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: S.t('loginId'),
              prefixIcon: const Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _pw,
            obscureText: _hide,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: S.t('loginPassword'),
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(_hide ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _hide = !_hide),
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            Text(_error!,
                style: const TextStyle(color: GfColors.danger, fontSize: 13)),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.4, color: Colors.black))
                  : Text(S.t('loginButton')),
            ),
          ),
        ],
      ),
    );
  }
}
