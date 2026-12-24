enum UserRole {
  customer,
  driver,
  fleetOwner;

  String get label {
    switch (this) {
      case UserRole.customer:
        return 'customer';
      case UserRole.driver:
        return 'driver';
      case UserRole.fleetOwner:
        return 'fleet_owner';
    }
  }

  String get displayName {
    switch (this) {
      case UserRole.customer:
        return 'Customer';
      case UserRole.driver:
        return 'Driver';
      case UserRole.fleetOwner:
        return 'Fleet Owner';
    }
  }

  static UserRole fromString(String? value) {
    if (value == UserRole.driver.label || value == 'driver') {
      return UserRole.driver;
    }
    if (value == UserRole.fleetOwner.label ||
        value == 'fleetOwner' ||
        value == 'fleet_owner' ||
        value == 'owner') {
      return UserRole.fleetOwner;
    }
    return UserRole.customer;
  }
}
