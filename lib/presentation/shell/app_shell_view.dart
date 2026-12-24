import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/utils/base_view.dart';
import '../bookings/booking_list_view.dart';
import '../customer/customer_home_view.dart';
import '../customer/post_load_view.dart';
import '../driver/driver_home_view.dart';
import '../driver/driver_vehicles_view.dart';
import '../fleet_owner/fleet_hub_view.dart';
import '../fleet_owner/fleet_owner_home_view.dart';
import '../shared/profile_tab_view.dart';
import '../shared/wallet_tab_view.dart';
import '../widgets/app/shell_chrome.dart';
import 'app_shell_view_model.dart';

class AppShellView extends StatelessWidget {
  const AppShellView({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseView.reactive(
      viewModelBuilder: () => injector<AppShellViewModel>(),
      onViewModelReady: (vm) => vm.init(),
      builder: (context, viewModel, _) {
        late final List<Widget> pages;
        late final List<({IconData icon, String label})> navItems;
        int? centerIndex;

        switch (viewModel.role) {
          case UserRole.driver:
            pages = [
              DriverHomeView(
                userName: viewModel.userName,
                baseLocation: viewModel.baseLocation,
              ),
              BookingListView(
                role: UserRole.driver,
                title: StringConstants.trips,
              ),
              DriverVehiclesView(userName: viewModel.userName),
              WalletTabView(role: viewModel.role),
              ProfileTabView(
                userName: viewModel.userName,
                role: viewModel.role,
                baseLocation: viewModel.baseLocation,
                phone: viewModel.phone,
              ),
            ];
            navItems = [
              (icon: Icons.home_outlined, label: StringConstants.home),
              (icon: Icons.local_shipping_outlined, label: StringConstants.trips),
              (icon: Icons.add, label: 'Vehicles'),
              (
                icon: Icons.account_balance_wallet_outlined,
                label: StringConstants.wallet
              ),
              (icon: Icons.person_outline, label: StringConstants.profile),
            ];
            centerIndex = 2;
            break;
          case UserRole.fleetOwner:
            pages = [
              FleetOwnerHomeView(userName: viewModel.userName),
              const FleetBookingsView(),
              FleetHubView(userName: viewModel.userName),
              WalletTabView(role: viewModel.role),
              ProfileTabView(
                userName: viewModel.userName,
                role: viewModel.role,
                baseLocation: viewModel.baseLocation,
                phone: viewModel.phone,
              ),
            ];
            navItems = [
              (icon: Icons.home_outlined, label: StringConstants.home),
              (icon: Icons.event_note_outlined, label: StringConstants.bookings),
              (icon: Icons.add, label: 'Fleet'),
              (
                icon: Icons.account_balance_wallet_outlined,
                label: StringConstants.wallet
              ),
              (icon: Icons.person_outline, label: StringConstants.profile),
            ];
            centerIndex = 2;
            break;
          case UserRole.customer:
            pages = [
              CustomerHomeView(
                userName: viewModel.userName,
                onPostLoad: viewModel.openPostLoad,
                onOpenBookings: () => viewModel.onTabChanged(1),
              ),
              BookingListView(
                role: UserRole.customer,
                title: StringConstants.bookings,
              ),
              PostLoadView(userName: viewModel.userName),
              WalletTabView(role: viewModel.role),
              ProfileTabView(
                userName: viewModel.userName,
                role: viewModel.role,
                baseLocation: viewModel.baseLocation,
                phone: viewModel.phone,
              ),
            ];
            navItems = [
              (icon: Icons.home_outlined, label: StringConstants.home),
              (icon: Icons.local_shipping_outlined, label: StringConstants.bookings),
              (icon: Icons.add, label: StringConstants.postLoad),
              (
                icon: Icons.account_balance_wallet_outlined,
                label: StringConstants.wallet
              ),
              (icon: Icons.person_outline, label: StringConstants.profile),
            ];
            centerIndex = 2;
            break;
        }

        return Scaffold(
          backgroundColor: ColorConstants.alabaster,
          body: SafeArea(
            child: IndexedStack(
              index: viewModel.tabIndex,
              children: pages,
            ),
          ),
          bottomNavigationBar: AppBottomNav(
            index: viewModel.tabIndex,
            onChanged: viewModel.onTabChanged,
            items: navItems,
            centerIndex: centerIndex,
          ),
        );
      },
    );
  }
}
