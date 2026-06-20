import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../application/cart_provider.dart';
import '../../application/cart_state.dart';

// Entry point

void showCheckoutBottomSheet(BuildContext context, WidgetRef ref) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    useSafeArea: true,
    builder: (_) => const _CheckoutSheet(),
  );
}

// Main checkout sheet

class _CheckoutSheet extends ConsumerStatefulWidget {
  const _CheckoutSheet();

  @override
  ConsumerState<_CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends ConsumerState<_CheckoutSheet>
    with TickerProviderStateMixin {
  int _currentStep = 0; // 0=Details  1=Address  2=Review
  bool _isPlacingOrder = false;
  bool _orderPlaced = false;

  // Details controllers
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  // Address controllers
  final _line1Ctrl = TextEditingController();
  final _line2Ctrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _zipCtrl = TextEditingController();

  // Form keys
  final _detailsKey = GlobalKey<FormState>();
  final _addressKey = GlobalKey<FormState>();

  // Payment method
  int _selectedPayment = 0;
  final List<Map<String, dynamic>> _paymentMethods = [
    {'icon': LucideIcons.creditCard, 'label': 'Credit / Debit Card'},
    {'icon': LucideIcons.smartphone, 'label': 'UPI / Wallet'},
    {'icon': LucideIcons.banknote, 'label': 'Cash on Delivery'},
  ];

  late final AnimationController _successController;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _successController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _scaleAnim = CurvedAnimation(
      parent: _successController,
      curve: Curves.elasticOut,
    );
    _fadeAnim = CurvedAnimation(
      parent: _successController,
      curve: Curves.easeIn,
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _line1Ctrl.dispose();
    _line2Ctrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _zipCtrl.dispose();
    _successController.dispose();
    super.dispose();
  }

  // Step navigation

  void _next() {
    if (_currentStep == 0) {
      if (!(_detailsKey.currentState?.validate() ?? false)) return;
    } else if (_currentStep == 1) {
      if (!(_addressKey.currentState?.validate() ?? false)) return;
    }
    if (_currentStep < 2) {
      setState(() => _currentStep++);
    }
  }

  void _back() {
    if (_currentStep > 0) setState(() => _currentStep--);
  }

  Future<void> _placeOrder() async {
    setState(() => _isPlacingOrder = true);
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 1500));
    ref.read(cartProvider.notifier).clearCart();
    setState(() {
      _isPlacingOrder = false;
      _orderPlaced = true;
    });
    _successController.forward();
    HapticFeedback.heavyImpact();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cartState = ref.watch(cartProvider);
    final bg = isDark ? AppColors.darkSurface : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkBorder
                    : const Color(0xFFD1D5DB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Content
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 4,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, anim) => SlideTransition(
                  position: Tween(
                    begin: const Offset(0.08, 0),
                    end: Offset.zero,
                  ).animate(anim),
                  child: FadeTransition(opacity: anim, child: child),
                ),
                child: _orderPlaced
                    ? _OrderSuccessView(
                        key: const ValueKey('success'),
                        fadeAnim: _fadeAnim,
                        scaleAnim: _scaleAnim,
                        onDone: () => Navigator.of(context).pop(),
                      )
                    : _buildStepContent(
                        key: ValueKey(_currentStep),
                        cartState: cartState,
                        isDark: isDark,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent({
    required Key key,
    required CartState cartState,
    required bool isDark,
  }) {
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        // Header
        _SheetHeader(
          currentStep: _currentStep,
          isDark: isDark,
        ),
        const SizedBox(height: 20),
        // Step indicator
        _StepIndicator(currentStep: _currentStep, isDark: isDark),
        const SizedBox(height: 24),

        // Step body
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: [
            _DetailsStep(
              key: const ValueKey(0),
              formKey: _detailsKey,
              nameCtrl: _nameCtrl,
              emailCtrl: _emailCtrl,
              phoneCtrl: _phoneCtrl,
              isDark: isDark,
            ),
            _AddressStep(
              key: const ValueKey(1),
              formKey: _addressKey,
              line1Ctrl: _line1Ctrl,
              line2Ctrl: _line2Ctrl,
              cityCtrl: _cityCtrl,
              stateCtrl: _stateCtrl,
              zipCtrl: _zipCtrl,
              isDark: isDark,
            ),
            _ReviewStep(
              key: const ValueKey(2),
              cartState: cartState,
              name: _nameCtrl.text,
              email: _emailCtrl.text,
              phone: _phoneCtrl.text,
              address: _buildAddressString(),
              selectedPayment: _selectedPayment,
              paymentMethods: _paymentMethods,
              onPaymentChanged: (v) => setState(() => _selectedPayment = v),
              isDark: isDark,
            ),
          ][_currentStep],
        ),

        const SizedBox(height: 24),
        // Action buttons
        _buildActions(isDark: isDark, cartState: cartState),
        const SizedBox(height: 8),
      ],
    );
  }

  String _buildAddressString() {
    final parts = [
      _line1Ctrl.text,
      if (_line2Ctrl.text.isNotEmpty) _line2Ctrl.text,
      _cityCtrl.text,
      _stateCtrl.text,
      _zipCtrl.text,
    ].where((p) => p.isNotEmpty).toList();
    return parts.join(', ');
  }

  Widget _buildActions({required bool isDark, required CartState cartState}) {
    return Row(
      children: [
        if (_currentStep > 0)
          Expanded(
            flex: 1,
            child: OutlinedButton.icon(
              onPressed: _back,
              icon: const Icon(LucideIcons.chevronLeft, size: 16),
              label: const Text('Back'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                side: BorderSide(
                  color: isDark ? AppColors.darkBorder : const Color(0xFFE5E7EB),
                ),
                foregroundColor: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
          ),
        if (_currentStep > 0) const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: _currentStep < 2
              ? ElevatedButton.icon(
                  onPressed: _next,
                  icon: const Icon(LucideIcons.chevronRight, size: 16),
                  label: Text(_currentStep == 0 ? 'Add Address' : 'Review Order'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                )
              : ElevatedButton.icon(
                  onPressed: _isPlacingOrder ? null : _placeOrder,
                  icon: _isPlacingOrder
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(LucideIcons.shoppingBag, size: 18),
                  label: Text(
                    _isPlacingOrder
                        ? 'Placing Order…'
                        : 'Place Order  ·  ${CurrencyFormatter.format(cartState.total)}',
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

// Sheet header

class _SheetHeader extends StatelessWidget {
  final int currentStep;
  final bool isDark;

  const _SheetHeader({required this.currentStep, required this.isDark});

  static const _titles = ['Your Details', 'Delivery Address', 'Review & Pay'];
  static const _subtitles = [
    'Tell us who you are',
    'Where should we deliver?',
    'Confirm and place your order',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Checkout',
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          _titles[currentStep],
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _subtitles[currentStep],
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          ),
        ),
      ],
    );
  }
}

// Step indicator

class _StepIndicator extends StatelessWidget {
  final int currentStep;
  final bool isDark;

  const _StepIndicator({required this.currentStep, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(3, (i) {
        final done = i < currentStep;
        final active = i == currentStep;
        return Expanded(
          child: Row(
            children: [
              _StepDot(index: i, done: done, active: active, isDark: isDark),
              if (i < 2)
                Expanded(
                  child: Container(
                    height: 2,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(1),
                      gradient: done
                          ? const LinearGradient(
                              colors: [AppColors.primary, AppColors.primaryLight],
                            )
                          : null,
                      color: done
                          ? null
                          : (isDark ? AppColors.darkBorder : const Color(0xFFE5E7EB)),
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}

class _StepDot extends StatelessWidget {
  final int index;
  final bool done;
  final bool active;
  final bool isDark;

  const _StepDot({
    required this.index,
    required this.done,
    required this.active,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final labels = ['Details', 'Address', 'Review'];
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: (active || done)
                ? const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: (active || done)
                ? null
                : (isDark ? AppColors.darkBorder : const Color(0xFFE5E7EB)),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    )
                  ]
                : [],
          ),
          child: Center(
            child: done
                ? const Icon(LucideIcons.check, size: 16, color: Colors.white)
                : Text(
                    '${index + 1}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: active
                          ? Colors.white
                          : (isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          labels[index],
          style: GoogleFonts.poppins(
            fontSize: 10,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active
                ? AppColors.primary
                : (isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary),
          ),
        ),
      ],
    );
  }
}

// Step 1: customer details

class _DetailsStep extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController phoneCtrl;
  final bool isDark;

  const _DetailsStep({
    super.key,
    required this.formKey,
    required this.nameCtrl,
    required this.emailCtrl,
    required this.phoneCtrl,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: [
          _InputField(
            controller: nameCtrl,
            label: 'Full Name',
            hint: 'Full name',
            icon: LucideIcons.user,
            isDark: isDark,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Please enter your name' : null,
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 14),
          _InputField(
            controller: emailCtrl,
            label: 'Email Address',
            hint: 'Email address',
            icon: LucideIcons.mail,
            isDark: isDark,
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Please enter your email';
              final reg = RegExp(r'^[\w.-]+@[\w-]+\.\w+$');
              if (!reg.hasMatch(v.trim())) return 'Enter a valid email';
              return null;
            },
          ),
          const SizedBox(height: 14),
          _InputField(
            controller: phoneCtrl,
            label: 'Phone Number',
            hint: '+91 98765 43210',
            icon: LucideIcons.phone,
            isDark: isDark,
            keyboardType: TextInputType.phone,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Please enter your phone';
              if (v.trim().replaceAll(RegExp(r'[\s\-+]'), '').length < 8) {
                return 'Enter a valid phone number';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
}

// Step 2: shipping address

class _AddressStep extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController line1Ctrl;
  final TextEditingController line2Ctrl;
  final TextEditingController cityCtrl;
  final TextEditingController stateCtrl;
  final TextEditingController zipCtrl;
  final bool isDark;

  const _AddressStep({
    super.key,
    required this.formKey,
    required this.line1Ctrl,
    required this.line2Ctrl,
    required this.cityCtrl,
    required this.stateCtrl,
    required this.zipCtrl,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: [
          _InputField(
            controller: line1Ctrl,
            label: 'Address Line 1',
            hint: 'House / Flat / Block No.',
            icon: LucideIcons.mapPin,
            isDark: isDark,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Please enter your address' : null,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 14),
          _InputField(
            controller: line2Ctrl,
            label: 'Address Line 2 (Optional)',
            hint: 'Street / Colony / Area',
            icon: LucideIcons.mapPin,
            isDark: isDark,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _InputField(
                  controller: cityCtrl,
                  label: 'City',
                  hint: 'Mumbai',
                  icon: LucideIcons.building2,
                  isDark: isDark,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                  textCapitalization: TextCapitalization.words,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _InputField(
                  controller: stateCtrl,
                  label: 'State',
                  hint: 'Maharashtra',
                  icon: LucideIcons.landmark,
                  isDark: isDark,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                  textCapitalization: TextCapitalization.words,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _InputField(
            controller: zipCtrl,
            label: 'PIN / ZIP Code',
            hint: '400001',
            icon: LucideIcons.hash,
            isDark: isDark,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Please enter PIN code';
              if (v.trim().length < 4) return 'Enter a valid PIN';
              return null;
            },
          ),
        ],
      ),
    );
  }
}

// Step 3: review and payment

class _ReviewStep extends StatelessWidget {
  final CartState cartState;
  final String name;
  final String email;
  final String phone;
  final String address;
  final int selectedPayment;
  final List<Map<String, dynamic>> paymentMethods;
  final ValueChanged<int> onPaymentChanged;
  final bool isDark;

  const _ReviewStep({
    super.key,
    required this.cartState,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.selectedPayment,
    required this.paymentMethods,
    required this.onPaymentChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Contact info card
        _ReviewCard(
          isDark: isDark,
          icon: LucideIcons.user,
          title: 'Contact Info',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ReviewRow(label: 'Name', value: name.isEmpty ? '—' : name),
              const SizedBox(height: 6),
              _ReviewRow(label: 'Email', value: email.isEmpty ? '—' : email),
              const SizedBox(height: 6),
              _ReviewRow(label: 'Phone', value: phone.isEmpty ? '—' : phone),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Delivery address card
        _ReviewCard(
          isDark: isDark,
          icon: LucideIcons.mapPin,
          title: 'Delivery Address',
          child: Text(
            address.isEmpty ? '—' : address,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Order summary
        _ReviewCard(
          isDark: isDark,
          icon: LucideIcons.shoppingBag,
          title: 'Order Summary (${cartState.cartCount} items)',
          child: Column(
            children: [
              ...cartState.items.take(3).map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '×${item.quantity}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          CurrencyFormatter.format(item.price * item.quantity),
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                      ],
                    ),
                  )),
              if (cartState.items.length > 3)
                Text(
                  '+${cartState.items.length - 3} more items',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              const SizedBox(height: 10),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                  Text(
                    CurrencyFormatter.format(cartState.total),
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Payment method
        _ReviewCard(
          isDark: isDark,
          icon: LucideIcons.creditCard,
          title: 'Payment Method',
          child: Column(
            children: List.generate(paymentMethods.length, (i) {
              final method = paymentMethods[i];
              final isSelected = i == selectedPayment;
              return GestureDetector(
                onTap: () => onPaymentChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withValues(alpha: 0.08)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.5)
                          : (isDark
                              ? AppColors.darkBorder
                              : const Color(0xFFE5E7EB)),
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        method['icon'] as IconData,
                        size: 18,
                        color: isSelected
                            ? AppColors.primary
                            : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          method['label'] as String,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w400,
                            color: isSelected
                                ? AppColors.primary
                                : (isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary),
                          ),
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : (isDark
                                    ? AppColors.darkBorder
                                    : const Color(0xFFD1D5DB)),
                            width: 2,
                          ),
                          color: isSelected ? AppColors.primary : Colors.transparent,
                        ),
                        child: isSelected
                            ? const Icon(Icons.circle, size: 8, color: Colors.white)
                            : null,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

// Review summary helpers

class _ReviewCard extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final String title;
  final Widget child;

  const _ReviewCard({
    required this.isDark,
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 14, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  final String label;
  final String value;

  const _ReviewRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 52,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: isDark ? AppColors.darkTextHint : AppColors.lightTextHint,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

// Shared text field

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool isDark;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;

  const _InputField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.isDark,
    this.keyboardType,
    this.validator,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      inputFormatters: inputFormatters,
      textCapitalization: textCapitalization,
      style: GoogleFonts.poppins(
        fontSize: 14,
        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 18, color: AppColors.primary),
        labelStyle: GoogleFonts.poppins(
          fontSize: 13,
          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
        ),
        hintStyle: GoogleFonts.poppins(
          fontSize: 13,
          color: isDark ? AppColors.darkTextHint : AppColors.lightTextHint,
        ),
        filled: true,
        fillColor: isDark ? AppColors.darkBackground : const Color(0xFFF9FAFB),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    );
  }
}

// Order success view

class _OrderSuccessView extends StatelessWidget {
  final Animation<double> scaleAnim;
  final Animation<double> fadeAnim;
  final VoidCallback onDone;

  const _OrderSuccessView({
    super.key,
    required this.scaleAnim,
    required this.fadeAnim,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return FadeTransition(
      opacity: fadeAnim,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          children: [
            ScaleTransition(
              scale: scaleAnim,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppColors.success, Color(0xFF34D399)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.success.withValues(alpha: 0.4),
                      blurRadius: 28,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  LucideIcons.checkCircle,
                  size: 48,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Order placed successfully',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Your order has been placed successfully.\nWe\'ll deliver it to you soon!',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                height: 1.6,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onDone,
                icon: const Icon(LucideIcons.shoppingBag, size: 18),
                label: const Text('Continue Shopping'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
