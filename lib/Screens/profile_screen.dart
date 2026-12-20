// FRONTEND 1 – Profile tab (same style as the Figma screens).
import "package:material_ui/material_ui.dart";

import "../navigation.dart";
import "../services/auth_service.dart";
import "../theme.dart";
import "../Widgets/figma.dart";
import "admin/admin_screen.dart";
import "favorites_screen.dart";
import "stays/my_bookings_screen.dart";

class ProfileScreen extends StatelessWidget {
  final void Function(int tab) goTo;
  const ProfileScreen({super.key, required this.goTo});

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser.value;
    final guest = user == null || user.isGuest;
    return SingleChildScrollView(
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              SizedBox(
                height: 190,
                width: double.infinity,
                child: NetPhoto(Photos.nubian.url),
              ),
              Positioned(
                bottom: -46,
                child: Container(
                  width: 96,
                  height: 96,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 5),
                  ),
                  child: guest
                      ? const Icon(Icons.person, color: Colors.white, size: 44)
                      : Text(
                          user.initial,
                          style: serif(size: 38, color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 54),
          Text(user?.name ?? "Traveler", style: serif(size: 26)),
          Text(
            guest ? "Guest – create an account to save your trip" : user.email,
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                if (user?.isAdmin == true)
                  _Row(
                    Icons.admin_panel_settings_outlined,
                    "Admin dashboard",
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AdminScreen()),
                    ),
                  ),
                _Row(
                  Icons.favorite_border,
                  "Saved places",
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                  ),
                ),
                _Row(
                  Icons.event_note_outlined,
                  "My bookings",
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MyBookingsScreen()),
                  ),
                ),
                _Row(
                  Icons.description_outlined,
                  "My reports",
                  () => goTo(Tabs.sos),
                ),
                _Row(
                  Icons.privacy_tip_outlined,
                  "Privacy policy",
                  () => _showPrivacy(context),
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: auth.signOut,
                  icon: const Icon(Icons.logout),
                  label: Text(guest ? "Log in or sign up" : "Log out"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.red,
                    side: const BorderSide(color: AppColors.red, width: 1.5),
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                if (!guest)
                  TextButton(
                    onPressed: () => _deleteAccount(context),
                    style: TextButton.styleFrom(foregroundColor: AppColors.red),
                    child: const Text("Delete my account"),
                  ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Apple requires that people who sign up can delete their account in the app.
  Future<void> _deleteAccount(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text("Delete your account?"),
        content: const Text(
          "Your account, saved places and history will be removed. "
          "This can't be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(d, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.red,
              minimumSize: const Size(88, 44),
            ),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
    if (ok == true) await auth.deleteAccount();
  }

  void _showPrivacy(BuildContext context) => showDialog<void>(
    context: context,
    builder: (d) => AlertDialog(
      title: const Text("Privacy policy"),
      content: const SingleChildScrollView(
        child: Text(
          "Rihla keeps only what it needs to work:\n\n"
          "• Your name and email, to sign you in.\n"
          "• Places you save or open, to show them on Home.\n"
          "• Reports you send from the SOS screen, so the team can help.\n\n"
          "Weather and currency come from free public services; only a city "
          "name's coordinates are sent, never anything about you.\n\n"
          "We don't sell your data or show ads. You can delete your account "
          "at any time from this Profile page.",
          style: TextStyle(height: 1.5),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d), child: const Text("OK")),
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _Row(this.icon, this.label, this.onTap);

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    leading: Icon(icon, color: AppColors.ink),
    title: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
    trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
    shape: const Border(bottom: BorderSide(color: AppColors.border)),
    onTap: onTap,
  );
}
