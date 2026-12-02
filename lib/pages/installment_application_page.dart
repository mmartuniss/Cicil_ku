import 'package:flutter/material.dart';

class InstallmentApplicationPage extends StatefulWidget {
  const InstallmentApplicationPage({super.key});

  @override
  State<InstallmentApplicationPage> createState() =>
      _InstallmentApplicationPageState();
}

class _InstallmentApplicationPageState
    extends State<InstallmentApplicationPage> {
  static const double _monthlyInterestRate = 0.015;
  static const int _minItemPrice = 1000000;
  static const Color _validGreen = Color(0xFF16A34A);
  static const Color _errorRed = Color(0xFFDC2626);

  static final RegExp _nikRegex = RegExp(r'^[0-9]{16}$');
  static final RegExp _whatsappRegex = RegExp(r'^(\+62|0)8[1-9][0-9]{7,10}$');

  final _formKey = GlobalKey<FormState>();
  final _downPaymentFieldKey = GlobalKey<FormFieldState<String>>();

  late final TextEditingController _nikController;
  late final TextEditingController _whatsappController;
  late final TextEditingController _itemPriceController;
  late final TextEditingController _downPaymentController;

  late final FocusNode _nikFocusNode;
  late final FocusNode _whatsappFocusNode;
  late final FocusNode _itemPriceFocusNode;
  late final FocusNode _downPaymentFocusNode;

  final List<int> _tenorOptions = [3, 6, 12];
  int _selectedTenor = 3;

  int? _principal;
  int? _totalInterest;
  int? _monthlyInstallment;

  @override
  void initState() {
    super.initState();
    _nikController = TextEditingController();
    _whatsappController = TextEditingController();
    _itemPriceController = TextEditingController();
    _downPaymentController = TextEditingController();

    _nikFocusNode = FocusNode();
    _whatsappFocusNode = FocusNode();
    _itemPriceFocusNode = FocusNode();
    _downPaymentFocusNode = FocusNode();

    _itemPriceController.addListener(_onItemPriceChanged);
    _downPaymentController.addListener(_onDownPaymentChanged);
  }

  @override
  void dispose() {
    _itemPriceController.removeListener(_onItemPriceChanged);
    _downPaymentController.removeListener(_onDownPaymentChanged);

    _nikController.dispose();
    _whatsappController.dispose();
    _itemPriceController.dispose();
    _downPaymentController.dispose();

    _nikFocusNode.dispose();
    _whatsappFocusNode.dispose();
    _itemPriceFocusNode.dispose();
    _downPaymentFocusNode.dispose();
    super.dispose();
  }

  void _onItemPriceChanged() {
    if (_downPaymentController.text.trim().isNotEmpty) {
      _downPaymentFieldKey.currentState?.validate();
    }
    _recalculateInstallment();
  }

  void _onDownPaymentChanged() {
    _recalculateInstallment();
  }

  int? _parseAmount(String raw) {
    final cleaned = raw.trim().replaceAll('.', '').replaceAll(',', '');
    if (cleaned.isEmpty) return null;
    return int.tryParse(cleaned);
  }

  void _recalculateInstallment() {
    final itemPrice = _parseAmount(_itemPriceController.text);
    final downPayment = _parseAmount(_downPaymentController.text);

    final isPriceValid = itemPrice != null && itemPrice >= _minItemPrice;
    final isDpValid = isPriceValid &&
        downPayment != null &&
        downPayment >= itemPrice * 0.2 &&
        downPayment < itemPrice;

    setState(() {
      if (isPriceValid && isDpValid) {
        final principal = itemPrice - downPayment;
        final totalInterest =
            (principal * _monthlyInterestRate * _selectedTenor).round();
        final totalPayment = principal + totalInterest;
        final monthlyInstallment = (totalPayment / _selectedTenor).round();

        _principal = principal;
        _totalInterest = totalInterest;
        _monthlyInstallment = monthlyInstallment;
      } else {
        _principal = null;
        _totalInterest = null;
        _monthlyInstallment = null;
      }
    });
  }

  String _formatRupiah(int amount) {
    final isNegative = amount < 0;
    final digits = amount.abs().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final positionFromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (positionFromEnd > 1 && positionFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    return '${isNegative ? '-' : ''}Rp$buffer';
  }

  String? _validateNik(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'NIK tidak boleh kosong';
    }
    if (!_nikRegex.hasMatch(text)) {
      return 'NIK harus tepat 16 digit angka';
    }
    return null;
  }

  String? _validateWhatsapp(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Nomor WhatsApp tidak boleh kosong';
    }
    if (!_whatsappRegex.hasMatch(text)) {
      return 'Format WhatsApp tidak valid (contoh: 081234567890 atau +6281234567890)';
    }
    return null;
  }

  String? _validateItemPrice(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Harga barang tidak boleh kosong';
    }
    final price = _parseAmount(text);
    if (price == null) {
      return 'Harga barang harus berupa angka yang valid';
    }
    if (price < _minItemPrice) {
      return 'Harga barang minimal ${_formatRupiah(_minItemPrice)}';
    }
    return null;
  }

  String? _validateDownPayment(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Uang muka (DP) tidak boleh kosong';
    }
    final downPayment = _parseAmount(text);
    if (downPayment == null) {
      return 'Uang muka (DP) harus berupa angka yang valid';
    }
    if (downPayment < 0) {
      return 'Uang muka (DP) tidak boleh negatif';
    }
    final itemPrice = _parseAmount(_itemPriceController.text);
    if (itemPrice != null && itemPrice >= _minItemPrice) {
      final minDownPayment = (itemPrice * 0.2).round();
      if (downPayment < itemPrice * 0.2) {
        return 'DP minimal 20% dari harga barang (${_formatRupiah(minDownPayment)})';
      }
      if (downPayment >= itemPrice) {
        return 'DP tidak boleh lebih besar atau sama dengan harga barang';
      }
    }
    return null;
  }

  Widget? _buildStatusIcon(
    String text,
    String? Function(String?) validator,
  ) {
    if (text.trim().isEmpty) return null;
    final isValid = validator(text) == null;
    return Icon(
      isValid ? Icons.check_circle_rounded : Icons.error_rounded,
      color: isValid ? _validGreen : _errorRed,
      size: 20,
    );
  }

  void _submitApplication() {
    FocusScope.of(context).unfocus();
    final isValid = _formKey.currentState?.validate() ?? false;
    _recalculateInstallment();

    if (!isValid || _monthlyInstallment == null) {
      return;
    }

    final colorScheme = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        icon: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: _validGreen.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle_rounded,
            color: _validGreen,
            size: 36,
          ),
        ),
        title: const Text(
          'Pengajuan Berhasil!',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF4F7F8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colorScheme.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Ringkasan Pengajuan:',
                style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
              ),
              const SizedBox(height: 10),
              _DialogDetailRow(label: 'NIK', value: _nikController.text.trim()),
              const SizedBox(height: 6),
              _DialogDetailRow(
                label: 'WhatsApp',
                value: _whatsappController.text.trim(),
              ),
              const SizedBox(height: 6),
              _DialogDetailRow(label: 'Tenor', value: '$_selectedTenor Bulan'),
              const SizedBox(height: 6),
              _DialogDetailRow(
                label: 'Pokok',
                value: _formatRupiah(_principal!),
              ),
              const SizedBox(height: 6),
              _DialogDetailRow(
                label: 'Bunga',
                value: _formatRupiah(_totalInterest!),
              ),
              const Divider(height: 16),
              _DialogDetailRow(
                label: 'Cicilan',
                value: '${_formatRupiah(_monthlyInstallment!)}/bln',
                isHighlighted: true,
                highlightColor: colorScheme.primary,
              ),
            ],
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
        actions: [
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.pop(ctx),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Tutup',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required ColorScheme colorScheme,
    required String labelText,
    required String hintText,
    required IconData icon,
    Widget? suffixIcon,
    String? prefixText,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      prefixText: prefixText,
      prefixIcon: Icon(icon, color: colorScheme.primary),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFF9FBFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _errorRed),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _errorRed, width: 1.8),
      ),
      errorStyle: const TextStyle(color: _errorRed, fontSize: 12),
      errorMaxLines: 2,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        backgroundColor: const Color(0xFFF2F6F7),
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          title: const Text(
            'Pengajuan Cicilan Elektronik',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
          ),
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 1,
          backgroundColor: colorScheme.surface,
          foregroundColor: colorScheme.onSurface,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Divider(
              height: 1,
              thickness: 1,
              color: colorScheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header Identitas Cicilku
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              colorScheme.primary,
                              const Color(0xFF0F766E),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.primary.withValues(alpha: 0.22),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.credit_score_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          'Formulir Simulasi Cicilan',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.2),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: const Text(
                                          'Cicilku',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Lengkapi data berikut untuk simulasi cicilan elektronik.',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: Colors.white
                                              .withValues(alpha: 0.92),
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Card 1: Data Pemohon
                      _SectionCard(
                        title: 'Data Pemohon',
                        icon: Icons.person_outline_rounded,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _nikController,
                              focusNode: _nikFocusNode,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              scrollPadding: const EdgeInsets.only(bottom: 140),
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              validator: _validateNik,
                              onChanged: (_) => setState(() {}),
                              onFieldSubmitted: (_) {
                                FocusScope.of(context)
                                    .requestFocus(_whatsappFocusNode);
                              },
                              decoration: _buildInputDecoration(
                                colorScheme: colorScheme,
                                labelText: 'NIK',
                                hintText: 'Masukkan 16 digit NIK',
                                icon: Icons.badge_outlined,
                                suffixIcon: _buildStatusIcon(
                                  _nikController.text,
                                  _validateNik,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _whatsappController,
                              focusNode: _whatsappFocusNode,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              scrollPadding: const EdgeInsets.only(bottom: 140),
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              validator: _validateWhatsapp,
                              onChanged: (_) => setState(() {}),
                              onFieldSubmitted: (_) {
                                FocusScope.of(context)
                                    .requestFocus(_itemPriceFocusNode);
                              },
                              decoration: _buildInputDecoration(
                                colorScheme: colorScheme,
                                labelText: 'Nomor WhatsApp',
                                hintText: 'Contoh: 081234567890',
                                icon: Icons.phone_android_outlined,
                                suffixIcon: _buildStatusIcon(
                                  _whatsappController.text,
                                  _validateWhatsapp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Card 2: Rincian Pembiayaan & Pilihan Tenor
                      _SectionCard(
                        title: 'Rincian Pembiayaan',
                        icon: Icons.devices_other_rounded,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _itemPriceController,
                              focusNode: _itemPriceFocusNode,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              scrollPadding: const EdgeInsets.only(bottom: 140),
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              validator: _validateItemPrice,
                              onFieldSubmitted: (_) {
                                FocusScope.of(context)
                                    .requestFocus(_downPaymentFocusNode);
                              },
                              decoration: _buildInputDecoration(
                                colorScheme: colorScheme,
                                labelText: 'Harga Barang',
                                hintText: 'Minimal 1000000',
                                prefixText: 'Rp ',
                                icon: Icons.devices_outlined,
                                suffixIcon: _buildStatusIcon(
                                  _itemPriceController.text,
                                  _validateItemPrice,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              key: _downPaymentFieldKey,
                              controller: _downPaymentController,
                              focusNode: _downPaymentFocusNode,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.done,
                              scrollPadding: const EdgeInsets.only(bottom: 150),
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              validator: _validateDownPayment,
                              onFieldSubmitted: (_) {
                                FocusScope.of(context).unfocus();
                              },
                              decoration: _buildInputDecoration(
                                colorScheme: colorScheme,
                                labelText: 'Uang Muka (DP)',
                                hintText: 'Minimal 20% dari harga barang',
                                prefixText: 'Rp ',
                                icon: Icons.payments_outlined,
                                suffixIcon: _buildStatusIcon(
                                  _downPaymentController.text,
                                  _validateDownPayment,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Pilihan Tenor Cicilan',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colorScheme.primaryContainer
                                        .withValues(alpha: 0.5),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    'Bunga 1,5% / bln',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: colorScheme.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              children: _tenorOptions.map((tenor) {
                                final isSelected = _selectedTenor == tenor;
                                return ChoiceChip(
                                  label: Text(
                                    '$tenor Bulan',
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : colorScheme.onSurface,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                    ),
                                  ),
                                  selected: isSelected,
                                  selectedColor: colorScheme.primary,
                                  backgroundColor: colorScheme.surface,
                                  checkmarkColor: Colors.white,
                                  showCheckmark: true,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  side: BorderSide(
                                    color: isSelected
                                        ? colorScheme.primary
                                        : colorScheme.outlineVariant,
                                  ),
                                  onSelected: (selected) {
                                    if (selected) {
                                      _selectedTenor = tenor;
                                      _recalculateInstallment();
                                    }
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Card 3: Panel Ringkasan Simulasi
                      Container(
                        decoration: BoxDecoration(
                          color: colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: colorScheme.outlineVariant
                                .withValues(alpha: 0.7),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: colorScheme.primaryContainer
                                          .withValues(alpha: 0.6),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.calculate_outlined,
                                      color: colorScheme.primary,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Ringkasan Simulasi Cicilan',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 24),
                              _SummaryRow(
                                label: 'Tenor Dipilih',
                                value: '$_selectedTenor Bulan',
                              ),
                              const SizedBox(height: 10),
                              _SummaryRow(
                                label: 'Pokok Pinjaman',
                                value: _principal != null
                                    ? _formatRupiah(_principal!)
                                    : '-',
                              ),
                              const SizedBox(height: 10),
                              _SummaryRow(
                                label: 'Total Bunga',
                                value: _totalInterest != null
                                    ? _formatRupiah(_totalInterest!)
                                    : '-',
                              ),
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE6F4F1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: colorScheme.primary
                                        .withValues(alpha: 0.25),
                                  ),
                                ),
                                child: _SummaryRow(
                                  label: 'Cicilan per Bulan',
                                  value: _monthlyInstallment != null
                                      ? _formatRupiah(_monthlyInstallment!)
                                      : '-',
                                  isHighlighted: true,
                                  highlightColor: colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Tombol aksi pengajuan
                      FilledButton.icon(
                        onPressed: _submitApplication,
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: const Text(
                          'Hitung Simulasi & Ajukan',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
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
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 17, color: colorScheme.primary),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isHighlighted = false,
    this.highlightColor,
  });

  final String label;
  final String value;
  final bool isHighlighted;
  final Color? highlightColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final labelStyle = isHighlighted
        ? textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)
        : textTheme.bodyMedium;
    final valueStyle = isHighlighted
        ? textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: highlightColor,
          )
        : textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(label, style: labelStyle)),
        const SizedBox(width: 12),
        Text(value, style: valueStyle),
      ],
    );
  }
}

class _DialogDetailRow extends StatelessWidget {
  const _DialogDetailRow({
    required this.label,
    required this.value,
    this.isHighlighted = false,
    this.highlightColor,
  });

  final String label;
  final String value;
  final bool isHighlighted;
  final Color? highlightColor;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: isHighlighted ? 14 : 13,
      fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
      color: isHighlighted ? highlightColor : null,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            style: style.copyWith(
              fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w600,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
