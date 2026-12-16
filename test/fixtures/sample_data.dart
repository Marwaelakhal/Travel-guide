
import "package:travel_guide/services/auth_service.dart";

/// Creates an independent authentication service for tests.
LocalAuthService demoAuth() {
  return LocalAuthService(
    accounts: {
      "admin@rafiq.app": (
        user: const AppUser(
          id: "u-admin",
          name: "Demo Admin",
          email: "admin@rafiq.app",
          role: UserRole.admin,
        ),
        password: "admin123",
      ),
      "demo@rafiq.app": (
        user: const AppUser(
          id: "u-demo",
          name: "Demo Tourist",
          email: "demo@rafiq.app",
          role: UserRole.tourist,
        ),
        password: "rafiq123",
      ),
    },
  );
}
