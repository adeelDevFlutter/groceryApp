class AppValidators {
  // ── NAME ───────────────────────────────────────────
  static String? name(String? v) {
    if (v == null || v.trim().isEmpty) return 'Full name is required';
    if (v.trim().length < 2) return 'Name must be at least 2 characters';
    if (v.trim().length > 50) return 'Name is too long';
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(v.trim())) {
      return 'Name can only contain letters and spaces';
    }
    return null;
  }

  // ── EMAIL ──────────────────────────────────────────
  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email address is required';
    if (!RegExp(r'^[\w.-]+@[\w.-]+\.[a-zA-Z]{2,}$').hasMatch(v.trim())) {
      return 'Enter a valid email (e.g. user@gmail.com)';
    }
    return null;
  }

  // ── PHONE ──────────────────────────────────────────
  static String? phone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Phone number is required';
    final digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) return 'Enter a valid phone number (min 10 digits)';
    if (digits.length > 15) return 'Phone number is too long';
    return null;
  }

  // ── PASSWORD ───────────────────────────────────────
  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Password must be at least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(v)) return 'Must contain at least one letter';
    if (!RegExp(r'[0-9]').hasMatch(v)) return 'Must contain at least one number';
    return null;
  }

  // ── CONFIRM PASSWORD ───────────────────────────────
  static String? Function(String?) confirmPassword(String original) {
    return (String? v) {
      if (v == null || v.isEmpty) return 'Please confirm your password';
      if (v != original) return 'Passwords do not match';
      return null;
    };
  }

  // ── LOGIN PASSWORD (less strict — just empty check) ──
  static String? loginPassword(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 6) return 'Password must be at least 6 characters';
    return null;
  }
}