import 'package:flutter/material.dart';

class AuthScreen extends StatefulWidget {
  final VoidCallback onAuthSuccess;

  const AuthScreen({super.key, required this.onAuthSuccess});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      _isLogin = !_isLogin;
      _formKey.currentState?.reset();
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _isLoading = false);

    widget.onAuthSuccess();
  }

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFF090D16);
    const cardBg = Color(0xFF131926);
    const borderCol = Color(0xFF1F293B);
    const inputBg = Color(0xFF0B0F19);
    const primary = Color(0xFF12B8FF);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. Garis Rute Bercahaya
                const SizedBox(
                  height: 70,
                  width: double.infinity,
                  child: _AnimatedRouteLine(),
                ),
                const SizedBox(height: 12),

                // 2. Judul & Subjudul (CrossFade halus tanpa geter)
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 220),
                  crossFadeState: _isLogin
                      ? CrossFadeState.showFirst
                      : CrossFadeState.showSecond,
                  firstChild: const _HeaderText(
                    title: 'MotoTrack',
                    subtitle: 'Lacak Rute, Bensin & Servis\nMotor Anda',
                  ),
                  secondChild: const _HeaderText(
                    title: 'Buat Akun',
                    subtitle: 'Mulai catat rute, bensin & servis\nmotor Anda',
                  ),
                ),
                const SizedBox(height: 28),

                // 3. Kartu Form Stabil (Field utama diam, hanya field tambahan yang expand halus)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: borderCol),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Field Nama Lengkap (expand/collapse mulus)
                        _ExpandableField(
                          visible: !_isLogin,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Nama Lengkap'),
                                _buildField(
                                  controller: _nameCtrl,
                                  hint: 'Rizky Pratama',
                                  fillColor: inputBg,
                                  validator: (v) {
                                    if (_isLogin) return null;
                                    return (v == null || v.trim().isEmpty)
                                        ? 'Nama wajib diisi'
                                        : null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),

                        _buildLabel('Email'),
                        _buildField(
                          controller: _emailCtrl,
                          hint: 'rider@mototrack.id',
                          fillColor: inputBg,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || !v.contains('@')) {
                              return 'Masukkan email yang valid';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        _buildLabel('Kata Sandi'),
                        _buildField(
                          controller: _passCtrl,
                          hint: _isLogin
                              ? 'Masukkan kata sandi'
                              : 'Minimal 8 karakter',
                          fillColor: inputBg,
                          obscureText: _obscurePassword,
                          suffix: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: const Color(0xFF94A3B8),
                              size: 20,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.length < (_isLogin ? 6 : 8)) {
                              return _isLogin
                                  ? 'Kata sandi minimal 6 karakter'
                                  : 'Kata sandi minimal 8 karakter';
                            }
                            return null;
                          },
                        ),

                        // Field Konfirmasi Kata Sandi (expand/collapse mulus)
                        _ExpandableField(
                          visible: !_isLogin,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Konfirmasi Kata Sandi'),
                                _buildField(
                                  controller: _confirmCtrl,
                                  hint: 'Ulangi kata sandi',
                                  fillColor: inputBg,
                                  obscureText: _obscureConfirm,
                                  suffix: IconButton(
                                    icon: Icon(
                                      _obscureConfirm
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: const Color(0xFF94A3B8),
                                      size: 20,
                                    ),
                                    onPressed: () => setState(
                                      () => _obscureConfirm = !_obscureConfirm,
                                    ),
                                  ),
                                  validator: (v) {
                                    if (_isLogin) return null;
                                    return v != _passCtrl.text
                                        ? 'Kata sandi tidak cocok'
                                        : null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 22),

                        _ScaleTapButton(
                          onTap: _isLoading ? null : _submit,
                          child: Container(
                            height: 50,
                            decoration: BoxDecoration(
                              color: primary,
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: [
                                BoxShadow(
                                  color: primary.withValues(alpha: 0.25),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: _isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Color(0xFF090D16),
                                    ),
                                  )
                                : Text(
                                    _isLogin ? 'Masuk' : 'Daftar Akun',
                                    style: const TextStyle(
                                      color: Color(0xFF090D16),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 18),
                        const Row(
                          children: [
                            Expanded(child: Divider(color: borderCol)),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                'atau',
                                style: TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            Expanded(child: Divider(color: borderCol)),
                          ],
                        ),
                        const SizedBox(height: 18),

                        _ScaleTapButton(
                          onTap: _isLoading ? null : widget.onAuthSuccess,
                          child: Container(
                            height: 50,
                            decoration: BoxDecoration(
                              color: inputBg,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: borderCol),
                            ),
                            child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text(
                                    'G',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Flexible(
                                    child: Text(
                                      _isLogin
                                          ? 'Lanjutkan dengan Google'
                                          : 'Daftar dengan Google',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                GestureDetector(
                  onTap: _toggleMode,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text.rich(
                      TextSpan(
                        text: _isLogin
                            ? 'Belum punya akun? '
                            : 'Sudah punya akun? ',
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 13.5,
                        ),
                        children: [
                          TextSpan(
                            text: _isLogin ? 'Daftar sekarang' : 'Masuk',
                            style: const TextStyle(
                              color: primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required Color fillColor,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffix,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
        filled: true,
        fillColor: fillColor,
        suffixIcon: suffix,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF1F293B)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF12B8FF), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFEF4444)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
        ),
      ),
    );
  }
}

class _HeaderText extends StatelessWidget {
  final String title;
  final String subtitle;

  const _HeaderText({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              color: Color(0xFF94A3B8),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

/// Membuka/menutup field tambahan dengan satu kurva stabil (tanpa geter/jump)
class _ExpandableField extends StatelessWidget {
  final bool visible;
  final Widget child;

  const _ExpandableField({required this.visible, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedCrossFade(
      duration: const Duration(milliseconds: 240),
      sizeCurve: Curves.easeOutCubic,
      firstCurve: Curves.easeOut,
      secondCurve: Curves.easeOut,
      crossFadeState:
          visible ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      firstChild: const SizedBox(width: double.infinity, height: 0),
      secondChild: child,
    );
  }
}

class _ScaleTapButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _ScaleTapButton({required this.child, this.onTap});

  @override
  State<_ScaleTapButton> createState() => _ScaleTapButtonState();
}

class _ScaleTapButtonState extends State<_ScaleTapButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown:
          widget.onTap == null ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

class _AnimatedRouteLine extends StatefulWidget {
  const _AnimatedRouteLine();

  @override
  State<_AnimatedRouteLine> createState() => _AnimatedRouteLineState();
}

class _AnimatedRouteLineState extends State<_AnimatedRouteLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) => CustomPaint(
        painter: _RouteLinePainter(progress: _controller.value),
      ),
    );
  }
}

class _RouteLinePainter extends CustomPainter {
  final double progress;

  _RouteLinePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * 0.75)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.15,
        size.width * 0.55,
        size.height * 0.95,
        size.width,
        size.height * 0.25,
      );

    final glowPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0x0012B8FF),
          Color(0xFF12B8FF),
          Color(0x0012B8FF),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final linePaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0x0012B8FF),
          Color(0xFF38BDF8),
          Color(0x0012B8FF),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, linePaint);

    final metrics = path.computeMetrics().toList();
    if (metrics.isNotEmpty) {
      final metric = metrics.first;
      final tangent = metric.getTangentForOffset(metric.length * progress);
      if (tangent != null) {
        final dotGlow = Paint()
          ..color = const Color(0xFF12B8FF).withValues(alpha: 0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
        final dotCore = Paint()..color = const Color(0xFF7DD3FC);

        canvas.drawCircle(tangent.position, 9, dotGlow);
        canvas.drawCircle(tangent.position, 3.8, dotCore);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RouteLinePainter oldDelegate) =>
      oldDelegate.progress != progress;
}