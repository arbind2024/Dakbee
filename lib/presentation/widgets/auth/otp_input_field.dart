import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/constant_imports.dart';

class OtpInputField extends StatefulWidget {
  final int length;
  final bool hasError;
  final ValueChanged<String>? onCompleted;
  final ValueChanged<String>? onChanged;

  const OtpInputField({
    super.key,
    this.length = 6,
    this.hasError = false,
    this.onCompleted,
    this.onChanged,
  });

  @override
  State<OtpInputField> createState() => OtpInputFieldState();
}

class OtpInputFieldState extends State<OtpInputField> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get otp => _controllers.map((c) => c.text).join();

  void clear() {
    for (final c in _controllers) {
      c.clear();
    }
    _focusNodes.first.requestFocus();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = widget.hasError
        ? ColorConstants.b2cErrorRed
        : ColorConstants.dootxBorderGray;
    final focusedColor = widget.hasError
        ? ColorConstants.b2cErrorRed
        : ColorConstants.dootxOrange;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(widget.length, (index) {
        return SizedBox(
          width: Dimensions.px48,
          height: Dimensions.px52,
          child: TextField(
            controller: _controllers[index],
            focusNode: _focusNodes[index],
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            maxLength: 1,
            style: AppTextStyles.boldText(
              fontSize: Dimensions.px20,
              color: ColorConstants.dootxDarkText,
            ),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: ColorConstants.white,
              contentPadding: EdgeInsets.zero,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Dimensions.px10),
                borderSide: BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Dimensions.px10),
                borderSide: BorderSide(color: focusedColor, width: 1.5),
              ),
            ),
            onChanged: (value) {
              if (value.length > 1) {
                _handlePaste(value);
                return;
              }
              if (value.isNotEmpty && index < widget.length - 1) {
                _focusNodes[index + 1].requestFocus();
              } else if (value.isEmpty && index > 0) {
                _focusNodes[index - 1].requestFocus();
              }
              final code = otp;
              widget.onChanged?.call(code);
              if (code.length == widget.length) {
                widget.onCompleted?.call(code);
              }
            },
          ),
        );
      }),
    );
  }

  void _handlePaste(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    for (var i = 0; i < widget.length; i++) {
      _controllers[i].text = i < digits.length ? digits[i] : '';
    }
    final focusIndex = digits.length.clamp(0, widget.length - 1);
    _focusNodes[focusIndex].requestFocus();
    final code = otp;
    widget.onChanged?.call(code);
    if (code.length == widget.length) {
      widget.onCompleted?.call(code);
    }
  }
}
