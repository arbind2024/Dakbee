import '../../core/enums/user_role_enum.dart';
import '../../core/helper/auth_session_helper.dart';
import '../../core/models/base_view_model.dart';

class AppShellViewModel extends BaseViewModel {
  UserRole role = UserRole.customer;
  String userName = 'User';
  String baseLocation = '';
  String phone = '';
  int tabIndex = 0;

  Future<void> init() async {
    role = UserRole.fromString(await AuthSessionHelper.getUserRole());
    userName = await AuthSessionHelper.getUserName();
    if (userName.isEmpty) userName = 'User';
    phone = await AuthSessionHelper.getMobileNumber();
    if (role == UserRole.driver || role == UserRole.fleetOwner) {
      final vehicle = await AuthSessionHelper.getVehicleBaseLocation();
      baseLocation = vehicle.isNotEmpty
          ? vehicle
          : await AuthSessionHelper.getDriverBaseLocation();
    } else {
      baseLocation = await AuthSessionHelper.getCustomerBaseLocation();
    }
    notifyListeners();
  }

  void onTabChanged(int index) {
    tabIndex = index;
    notifyListeners();
  }

  void openPostLoad() {
    tabIndex = 2;
    notifyListeners();
  }
}
