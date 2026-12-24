import 'package:get_it/get_it.dart';

import '../../presentation/auth/add_vehicle_view_model.dart';
import '../../presentation/auth/business_profile_view_model.dart';
import '../../presentation/auth/customer_registration_view_model.dart';
import '../../presentation/auth/driver_details_view_model.dart';
import '../../presentation/auth/fleet_setup_view_model.dart';
import '../../presentation/auth/login_view_model.dart';
import '../../presentation/auth/registration_view_model.dart';
import '../../presentation/auth/upload_document_view_model.dart';
import '../../presentation/auth/verification_checklist_view_model.dart';
import '../../presentation/auth/verify_otp_view_model.dart';
import '../../presentation/auth/welcome_view_model.dart';
import '../../presentation/shell/app_shell_view_model.dart';
import '../../presentation/onboarding/onboarding_view_model.dart';
import '../../presentation/splash/splash_view_model.dart';
import '../repository/app_repository.dart';
import '../services/app_booking_store.dart';
import '../services/remote/network/api_impl.dart';

final injector = GetIt.instance;

Future<void> initializeDependencies() async {
  injector.registerLazySingleton(() => ApiImpl());
  injector.registerLazySingleton(() => AppRepository());
  injector.registerLazySingleton(
    () => AppBookingStore(repository: injector<AppRepository>()),
  );

  injector.registerFactory(() => SplashViewModel());
  injector.registerFactory(() => OnboardingViewModel());
  injector.registerFactory(() => LoginViewModel());
  injector.registerFactory(() => VerifyOtpViewModel());
  injector.registerFactory(() => RegistrationViewModel());
  injector.registerFactory(() => BusinessProfileViewModel());
  injector.registerFactory(() => CustomerRegistrationViewModel());
  injector.registerFactory(() => FleetSetupViewModel());
  injector.registerFactory(() => AddVehicleViewModel());
  injector.registerFactory(() => DriverDetailsViewModel());
  injector.registerFactory(() => VerificationChecklistViewModel());
  injector.registerFactory(() => UploadDocumentViewModel());
  injector.registerFactory(() => WelcomeViewModel());
  injector.registerFactory(() => AppShellViewModel());
}
