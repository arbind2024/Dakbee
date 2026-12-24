import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/helper/auth_session_helper.dart';

class DashboardPlaceholderView extends StatefulWidget {
  const DashboardPlaceholderView({super.key});

  @override
  State<DashboardPlaceholderView> createState() =>
      _DashboardPlaceholderViewState();
}

class _DashboardPlaceholderViewState extends State<DashboardPlaceholderView> {
  UserRole _role = UserRole.customer;
  String _location = '';
  String _name = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final role = UserRole.fromString(await AuthSessionHelper.getUserRole());
    final name = await AuthSessionHelper.getUserName();
    final String location;
    if (role == UserRole.driver || role == UserRole.fleetOwner) {
      final vehicle = await AuthSessionHelper.getVehicleBaseLocation();
      location = vehicle.isNotEmpty
          ? vehicle
          : await AuthSessionHelper.getDriverBaseLocation();
    } else {
      location = await AuthSessionHelper.getCustomerBaseLocation();
    }
    if (!mounted) return;
    setState(() {
      _role = role;
      _name = name;
      _location = location;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.px24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: Dimensions.px80,
                  height: Dimensions.px80,
                  decoration: BoxDecoration(
                    color: ColorConstants.dootxOrange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(Dimensions.px20),
                  ),
                  child: Icon(
                    _role == UserRole.customer
                        ? Icons.inventory_2_outlined
                        : Icons.local_shipping_outlined,
                    size: Dimensions.px40,
                    color: ColorConstants.dootxOrange,
                  ),
                ),
                const SizedBox(height: Dimensions.px20),
                Text(
                  StringConstants.appTitle,
                  style: AppTextStyles.boldText(
                    fontSize: Dimensions.px24,
                    color: ColorConstants.dootxDarkText,
                  ),
                ),
                const SizedBox(height: Dimensions.px8),
                Text(
                  _name.isEmpty
                      ? '${_role.displayName} dashboard'
                      : 'Hello $_name — ${_role.displayName}',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.regularText(
                    fontSize: Dimensions.px14,
                    color: ColorConstants.dootxTextGray,
                  ),
                ),
                if (_location.isNotEmpty) ...[
                  const SizedBox(height: Dimensions.px12),
                  Text(
                    _role == UserRole.customer
                        ? 'Pickup location: $_location'
                        : 'Base location: $_location',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.mediumText(
                      fontSize: Dimensions.px13,
                      color: ColorConstants.dootxDarkText,
                    ),
                  ),
                ],
                const SizedBox(height: Dimensions.px8),
                Text(
                  StringConstants.dashboardComingSoon,
                  style: AppTextStyles.regularText(
                    fontSize: Dimensions.px14,
                    color: ColorConstants.dootxTextGray,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
