import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/helper/app_helper.dart';
import '../../core/helper/routing_helper.dart';
import '../widgets/app/shell_chrome.dart';
import '../widgets/custom_widgets/custom_button.dart';
import '../widgets/location/location_input_field.dart';
import 'offers_view.dart';

class PostLoadView extends StatefulWidget {
  final String userName;

  const PostLoadView({super.key, required this.userName});

  @override
  State<PostLoadView> createState() => _PostLoadViewState();
}

class _PostLoadViewState extends State<PostLoadView> {
  final pickupController = TextEditingController();
  final dropController = TextEditingController();
  final dateController = TextEditingController();
  final weightController = TextEditingController();
  final priceController = TextEditingController();
  String material = '';
  String vehicle = '';

  @override
  void dispose() {
    pickupController.dispose();
    dropController.dispose();
    dateController.dispose();
    weightController.dispose();
    priceController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (picked == null) return;
    dateController.text =
        '${picked.month.toString().padLeft(2, '0')}/${picked.day.toString().padLeft(2, '0')}/${picked.year}';
    setState(() {});
  }

  void _findDrivers() {
    if (pickupController.text.trim().length < 2 ||
        dropController.text.trim().length < 2) {
      AppHelper.showSnackBar(
        message: StringConstants.pleaseSelectPickupAndDrop,
        isError: true,
      );
      return;
    }
    RoutingHelper.pushToScreen(
      screen: OffersView(
        pickup: pickupController.text.trim(),
        drop: dropController.text.trim(),
      ),
    );
  }

  InputDecoration _field(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: ColorConstants.dootxMutedGray),
      filled: true,
      fillColor: ColorConstants.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimensions.px12),
        borderSide: const BorderSide(color: ColorConstants.dootxBorderGray),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimensions.px12),
        borderSide: const BorderSide(color: ColorConstants.dootxOrange),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: Dimensions.px24),
      children: [
        ShellHeader(userName: widget.userName, subtitle: StringConstants.appTitle),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                StringConstants.postYourLoad,
                style: AppTextStyles.boldText(
                  fontSize: Dimensions.px24,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
              const SizedBox(height: Dimensions.px6),
              Text(
                StringConstants.postLoadSubtitle,
                style: AppTextStyles.regularText(
                  fontSize: Dimensions.px13,
                  color: ColorConstants.dootxTextGray,
                ),
              ),
              const SizedBox(height: Dimensions.px20),
              Text(
                'Route Details',
                style: AppTextStyles.boldText(
                  fontSize: Dimensions.px15,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
              const SizedBox(height: Dimensions.px10),
              LocationInputField(
                hint: 'Andheri East, Mumbai',
                icon: Icons.gps_fixed,
                controller: pickupController,
                pickerTitle: StringConstants.selectPickupLocation,
              ),
              const SizedBox(height: Dimensions.px10),
              LocationInputField(
                hint: StringConstants.enterDeliveryAddress,
                icon: Icons.location_on_outlined,
                iconColor: ColorConstants.dootxOrange,
                controller: dropController,
                pickerTitle: StringConstants.selectDropLocation,
              ),
              const SizedBox(height: Dimensions.px20),
              Text(
                'Load Specifics',
                style: AppTextStyles.boldText(
                  fontSize: Dimensions.px15,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
              const SizedBox(height: Dimensions.px10),
              GestureDetector(
                onTap: _pickDate,
                child: AbsorbPointer(
                  child: TextField(
                    controller: dateController,
                    decoration: _field(
                      StringConstants.dobHint,
                      Icons.calendar_today_outlined,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Dimensions.px10),
              TextField(
                controller: weightController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: _field('e.g., 2.5 Tons', Icons.shopping_bag_outlined),
              ),
              const SizedBox(height: Dimensions.px10),
              PopupMenuButton<String>(
                onSelected: (v) => setState(() => material = v),
                itemBuilder: (_) => ['FMCG', 'Steel', 'Electronics', 'Furniture']
                    .map((m) => PopupMenuItem(value: m, child: Text(m)))
                    .toList(),
                child: InputDecorator(
                  decoration: _field('Select Material', Icons.category_outlined),
                  child: Text(
                    material.isEmpty ? 'Select Material' : material,
                    style: AppTextStyles.regularText(
                      fontSize: Dimensions.px14,
                      color: material.isEmpty
                          ? ColorConstants.dootxMutedGray
                          : ColorConstants.dootxDarkText,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Dimensions.px10),
              PopupMenuButton<String>(
                onSelected: (v) => setState(() => vehicle = v),
                itemBuilder: (_) => ['Tata Ace', 'Pickup', 'Mini Truck', 'Canter']
                    .map((m) => PopupMenuItem(value: m, child: Text(m)))
                    .toList(),
                child: InputDecorator(
                  decoration: _field('Select Vehicle', Icons.local_shipping_outlined),
                  child: Text(
                    vehicle.isEmpty ? 'Select Vehicle' : vehicle,
                    style: AppTextStyles.regularText(
                      fontSize: Dimensions.px14,
                      color: vehicle.isEmpty
                          ? ColorConstants.dootxMutedGray
                          : ColorConstants.dootxDarkText,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Dimensions.px16),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: _field('e.g., 5000', Icons.currency_rupee),
              ),
              const SizedBox(height: Dimensions.px12),
              Container(
                padding: const EdgeInsets.all(Dimensions.px12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4FF),
                  borderRadius: BorderRadius.circular(Dimensions.px10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Color(0xFF3B82F6)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        StringConstants.postLoadHint,
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px12,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Dimensions.px20),
              CustomButton(
                label: StringConstants.findDrivers,
                btnColor: ColorConstants.dootxOrange,
                borderRadius: Dimensions.px12,
                height: Dimensions.px52,
                style: AppTextStyles.boldText(
                  fontSize: Dimensions.px16,
                  color: ColorConstants.white,
                ),
                onTap: _findDrivers,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
