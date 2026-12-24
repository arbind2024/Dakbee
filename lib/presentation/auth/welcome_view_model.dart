import '../../core/enums/user_role_enum.dart';
import '../../core/helper/auth_session_helper.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/models/base_view_model.dart';
import '../shell/app_shell_view.dart';

class WelcomeViewModel extends BaseViewModel {
  String userName = 'User';
  UserRole role = UserRole.customer;
  String baseLocation = '';

  Future<void> init({required String userName}) async {
    this.userName = userName.trim().isEmpty ? 'User' : userName.trim();
    role = UserRole.fromString(await AuthSessionHelper.getUserRole());
    if (role == UserRole.driver) {
      baseLocation = await AuthSessionHelper.getDriverBaseLocation();
    } else if (role == UserRole.fleetOwner) {
      final vehicle = await AuthSessionHelper.getVehicleBaseLocation();
      baseLocation = vehicle.isNotEmpty
          ? vehicle
          : await AuthSessionHelper.getDriverBaseLocation();
    } else {
      baseLocation = await AuthSessionHelper.getCustomerBaseLocation();
    }
    notifyListeners();
  }

  void goToDashboard() {
    RoutingHelper.pushAndRemoveUntilToScreen(
      screen: const AppShellView(),
    );
  }
}
