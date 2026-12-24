import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/helper/auth_session_helper.dart';
import '../../core/helper/routing_helper.dart';
import '../auth/login_view.dart';
import '../driver/driver_vehicles_view.dart';
import '../widgets/app/shell_chrome.dart';
import 'kyc_verification_view.dart';
import 'notifications_view.dart';

class ProfileTabView extends StatefulWidget {
  final String userName;
  final UserRole role;
  final String baseLocation;
  final String phone;

  const ProfileTabView({
    super.key,
    required this.userName,
    required this.role,
    required this.baseLocation,
    this.phone = '',
  });

  @override
  State<ProfileTabView> createState() => _ProfileTabViewState();
}

class _ProfileTabViewState extends State<ProfileTabView> {
  bool notificationsOn = true;
  bool darkModeOn = false;

  String get _badge {
    switch (widget.role) {
      case UserRole.fleetOwner:
        return StringConstants.verifiedOwner;
      case UserRole.driver:
        return StringConstants.verifiedDriver;
      case UserRole.customer:
        return 'VERIFIED CUSTOMER';
    }
  }

  String get _phoneLabel {
    if (widget.phone.isEmpty) return '+91 98765 43210';
    return '+91 ${widget.phone}';
  }

  Future<void> _logout() async {
    await AuthSessionHelper.clearSession();
    RoutingHelper.pushAndRemoveUntilToScreen(screen: const LoginView());
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: Dimensions.px24),
      children: [
        BrandHeader(
          avatarLetter: widget.userName,
          onBellTap: () {
            final audience = switch (widget.role) {
              UserRole.customer => 'customer',
              UserRole.driver => 'driver',
              UserRole.fleetOwner => 'fleet',
            };
            RoutingHelper.pushToScreen(
              screen: NotificationsView(audience: audience, role: widget.role),
            );
          },
        ),
        const SizedBox(height: Dimensions.px8),
        Center(
          child: Column(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: Dimensions.px44,
                    backgroundColor: ColorConstants.dootxFieldBg,
                    child: Text(
                      widget.userName.isEmpty
                          ? 'U'
                          : widget.userName[0].toUpperCase(),
                      style: AppTextStyles.boldText(fontSize: Dimensions.px28),
                    ),
                  ),
                  Positioned(
                    right: 2,
                    bottom: 2,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: ColorConstants.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.verified,
                        color: ColorConstants.laPalma,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Dimensions.px10),
              Text(
                widget.userName,
                style: AppTextStyles.boldText(
                  fontSize: Dimensions.px22,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
              Text(
                _phoneLabel,
                style: AppTextStyles.regularText(
                  fontSize: Dimensions.px13,
                  color: ColorConstants.dootxTextGray,
                ),
              ),
              const SizedBox(height: Dimensions.px8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: ColorConstants.dootxSuccessSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '● $_badge',
                  style: AppTextStyles.boldText(
                    fontSize: Dimensions.px11,
                    color: ColorConstants.laPalma,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Dimensions.px20),
        _Section(
          title: StringConstants.account,
          children: [
            _MenuTile(
              icon: Icons.person_outline,
              label: StringConstants.personalInformation,
              onTap: () {
                RoutingHelper.pushToScreen(
                  screen: SettingsInfoView(
                    title: StringConstants.personalInformation,
                    lines: [
                      widget.userName,
                      _phoneLabel,
                      widget.role.displayName,
                      if (widget.baseLocation.isNotEmpty) widget.baseLocation,
                    ],
                  ),
                );
              },
            ),
            if (widget.role != UserRole.customer)
              _MenuTile(
                icon: Icons.local_shipping_outlined,
                label: StringConstants.myVehicles,
                onTap: () {
                  RoutingHelper.pushToScreen(
                    screen: DriverVehiclesView(
                      userName: widget.userName,
                      fleetMode: widget.role == UserRole.fleetOwner,
                    ),
                  );
                },
              ),
            _MenuTile(
              icon: Icons.location_on_outlined,
              label: StringConstants.savedLocations,
              onTap: () {
                RoutingHelper.pushToScreen(
                  screen: SettingsInfoView(
                    title: StringConstants.savedLocations,
                    lines: [
                      widget.baseLocation.isEmpty
                          ? 'No saved locations yet'
                          : widget.baseLocation,
                    ],
                  ),
                );
              },
            ),
            _MenuTile(
              icon: Icons.verified_user_outlined,
              label: StringConstants.kycVerification,
              onTap: () {
                RoutingHelper.pushToScreen(
                  screen: KycVerificationView(role: widget.role),
                );
              },
            ),
          ],
        ),
        _Section(
          title: StringConstants.preferences,
          children: [
            _ToggleTile(
              icon: Icons.notifications_none_rounded,
              label: StringConstants.notifications,
              value: notificationsOn,
              onChanged: (v) {
                setState(() => notificationsOn = v);
                if (v) {
                  final audience = switch (widget.role) {
                    UserRole.customer => 'customer',
                    UserRole.driver => 'driver',
                    UserRole.fleetOwner => 'fleet',
                  };
                  RoutingHelper.pushToScreen(
                    screen: NotificationsView(
                      audience: audience,
                      role: widget.role,
                    ),
                  );
                }
              },
            ),
            _MenuTile(
              icon: Icons.language,
              label: StringConstants.language,
              trailing: Text(
                'English',
                style: AppTextStyles.regularText(
                  fontSize: Dimensions.px12,
                  color: ColorConstants.dootxTextGray,
                ),
              ),
              onTap: () {
                RoutingHelper.pushToScreen(
                  screen: const SettingsInfoView(
                    title: StringConstants.language,
                    lines: ['English (selected)', 'Hindi', 'Marathi'],
                  ),
                );
              },
            ),
            _ToggleTile(
              icon: Icons.dark_mode_outlined,
              label: StringConstants.darkMode,
              value: darkModeOn,
              onChanged: (v) => setState(() => darkModeOn = v),
            ),
          ],
        ),
        _Section(
          title: StringConstants.support,
          children: [
            _MenuTile(
              icon: Icons.help_outline,
              label: StringConstants.helpAndSupport,
              onTap: () {
                RoutingHelper.pushToScreen(
                  screen: const SettingsInfoView(
                    title: StringConstants.helpAndSupport,
                    lines: [
                      'Call 1800-123-3225',
                      'support@daakbee.app',
                      'In-app chat coming soon',
                    ],
                  ),
                );
              },
            ),
            _MenuTile(
              icon: Icons.description_outlined,
              label: StringConstants.termsAndConditions,
              onTap: () {
                RoutingHelper.pushToScreen(
                  screen: const SettingsInfoView(
                    title: StringConstants.termsAndConditions,
                    lines: [
                      'DaakBee connects customers, drivers, and fleet owners for freight movement. Demo terms apply.',
                    ],
                  ),
                );
              },
            ),
            _MenuTile(
              icon: Icons.privacy_tip_outlined,
              label: StringConstants.privacyPolicyLabel,
              onTap: () {
                RoutingHelper.pushToScreen(
                  screen: const SettingsInfoView(
                    title: StringConstants.privacyPolicyLabel,
                    lines: [
                      'Your profile and booking data stay on this device for the demo.',
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
          child: OutlinedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            label: Text(StringConstants.logout),
            style: OutlinedButton.styleFrom(
              foregroundColor: ColorConstants.persianRed,
              side: const BorderSide(color: ColorConstants.persianRed),
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Dimensions.px12),
              ),
            ),
          ),
        ),
        const SizedBox(height: Dimensions.px10),
        Center(
          child: Text(
            StringConstants.appVersion,
            style: AppTextStyles.regularText(
              fontSize: Dimensions.px12,
              color: ColorConstants.dootxMutedGray,
            ),
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title,
              style: AppTextStyles.boldText(
                fontSize: Dimensions.px11,
                color: ColorConstants.dootxTextGray,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: ColorConstants.white,
              borderRadius: BorderRadius.circular(Dimensions.px14),
              border: Border.all(color: ColorConstants.dootxBorderGray),
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;

  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: ColorConstants.blue),
      title: Text(
        label,
        style: AppTextStyles.mediumText(
          fontSize: Dimensions.px14,
          color: ColorConstants.dootxDarkText,
        ),
      ),
      trailing: trailing ??
          const Icon(Icons.chevron_right, color: ColorConstants.dootxMutedGray),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: ColorConstants.blue),
      title: Text(
        label,
        style: AppTextStyles.mediumText(
          fontSize: Dimensions.px14,
          color: ColorConstants.dootxDarkText,
        ),
      ),
      trailing: Switch.adaptive(
        value: value,
        activeThumbColor: ColorConstants.dootxOrange,
        onChanged: onChanged,
      ),
    );
  }
}

class SettingsInfoView extends StatelessWidget {
  final String title;
  final List<String> lines;

  const SettingsInfoView({
    super.key,
    required this.title,
    required this.lines,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.alabaster,
      appBar: AppBar(
        backgroundColor: ColorConstants.white,
        foregroundColor: ColorConstants.dootxDarkText,
        title: Text(title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: lines
            .map(
              (line) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: ColorConstants.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  line,
                  style: AppTextStyles.mediumText(
                    fontSize: 14,
                    color: ColorConstants.dootxDarkText,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
