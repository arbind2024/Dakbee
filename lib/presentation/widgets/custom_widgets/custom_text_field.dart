import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../core/constants/color_constants.dart';
import '../../../core/constants/dimension_constants.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? label;
  final bool isObscureText;
  final bool? readOnly;
  final TextInputType textInputType;
  final String? hintText;
  final TextStyle? hintTextStyle;
  final OutlineInputBorder? enabledBorder;
  final Widget? suffixIcon;
  final int? maxlines;
  final Widget? prefixIcon;
  final Color? fillColor;

  final List<TextInputFormatter>? inputFormatters;

  final String? Function(String?)? validator;
  final Function(String)? onChanged;
  final VoidCallback? onTap;
  const CustomTextField({
    super.key,
    this.controller,
    this.maxlines,
    this.label,
    this.readOnly,
    this.textInputType = TextInputType.text,
    this.isObscureText = false,
    this.hintText,
    this.inputFormatters,
    this.hintTextStyle,
    this.enabledBorder,
    this.suffixIcon,
    this.prefixIcon,
    this.validator,
    this.onChanged,
    this.fillColor,
    this.onTap,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _isShowPassword = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      setState(() {
        _isShowPassword = widget.isObscureText;
      });
    });
  }

  void _showHidePasswordIconTapped() {
    setState(() {
      _isShowPassword = !_isShowPassword;
    });
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      onTap: widget.onTap,
      readOnly: widget.readOnly ?? false,
      obscureText: _isShowPassword,
      onChanged: widget.onChanged,
      validator: widget.validator,
      inputFormatters: widget.inputFormatters,
      controller: widget.controller,
      keyboardType: widget.textInputType,
      maxLines: widget.maxlines ?? 1,
      decoration: InputDecoration(
        fillColor: widget.fillColor,
        prefixIcon: widget.prefixIcon,
        suffixIcon: _getSuffixWidget(),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelText: widget.label,
        hintText: widget.hintText,
        hintStyle:
            widget.hintTextStyle ??
            AppTextStyles.regularText(fontSize: Dimensions.px12),
        labelStyle: AppTextStyles.regularText(fontSize: Dimensions.px12),
        focusedBorder:
            widget.enabledBorder ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(Dimensions.px10),
              borderSide: const BorderSide(
                width: .5,
                color: ColorConstants.grey,
              ),
            ),
        enabledBorder:
            widget.enabledBorder ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(Dimensions.px10),
              borderSide: const BorderSide(
                width: .5,
                color: ColorConstants.grey,
              ),
            ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimensions.px10),
          borderSide: const BorderSide(width: .5, color: ColorConstants.grey),
        ),
      ),
    );
  }

  Widget? _getSuffixWidget() {
    if (widget.isObscureText) {
      return GestureDetector(
        onTap: _showHidePasswordIconTapped,
        child: _isShowPassword
            ? const Icon(Icons.visibility_outlined)
            : const Icon(
                Icons.visibility_off_outlined,
                color: ColorConstants.ebony,
              ),
      );
    }
    return widget.suffixIcon;
  }
}
