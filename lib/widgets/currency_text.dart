import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class CurrencyField extends StatefulWidget {
  final TextEditingController controller;
  final String? labelText;
  final String? hintText;
  final IconData? prefixIcon;
  final bool autofocus;
  final String? Function(String?)? validator;
  final VoidCallback? onChanged;

  const CurrencyField({
    super.key,
    required this.controller,
    this.labelText,
    this.hintText,
    this.prefixIcon,
    this.autofocus = false,
    this.validator,
    this.onChanged,
  });

  @override
  State<CurrencyField> createState() => _CurrencyFieldState();
}

class _CurrencyFieldState extends State<CurrencyField> {
  final _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() => _isFocused = _focusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return TextFormField(
      controller: widget.controller,
      focusNode: _focusNode,
      autofocus: widget.autofocus,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: widget.validator,
      onChanged: (_) => widget.onChanged?.call(),
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
      decoration: InputDecoration(
        labelText: widget.labelText,
        hintText: widget.hintText ?? '0',
        prefixIcon: widget.prefixIcon != null
            ? Padding(
                padding: const EdgeInsets.only(left: 14, right: 8),
                child: Icon(widget.prefixIcon, size: 22),
              )
            : null,
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        prefix: Padding(
          padding: const EdgeInsets.only(right: 4),
          child: Text(
            '\$',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _isFocused ? cs.primary : cs.onSurface.withOpacity(0.6),
            ),
          ),
        ),
      ),
    );
  }
}

class CurrencyText extends StatelessWidget {
  final double amount;
  final TextStyle? style;
  final bool showSign;

  const CurrencyText({
    super.key,
    required this.amount,
    this.style,
    this.showSign = true,
  });

  String get _formatted {
    final formatted = NumberFormat('#,###', 'es_CO').format(amount.round());
    return showSign ? '\$$formatted' : formatted;
  }

  @override
  Widget build(BuildContext context) {
    return Text(_formatted, style: style);
  }
}
