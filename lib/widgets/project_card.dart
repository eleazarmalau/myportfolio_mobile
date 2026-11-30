import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/projects_list_screen.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';

class ItemCard extends StatelessWidget {
  final ItemHomepage item;

  const ItemCard(this.item, {super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: item.color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () async {
          if (item.name == "Logout") {
            final authState = context.read<AuthState>();
            final wasLoggedIn = authState.isLoggedIn;
            if (wasLoggedIn) {
              await authState.logout();
            }
            if (!context.mounted) return;

            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    wasLoggedIn
                        ? 'Logged out successfully.'
                        : 'You are not logged in.',
                  ),
                ),
              );
            return;
          }

          if (item.name == "Add Project" || item.name == "Add Education") {
            if (!await ensureLoggedIn(context)) return;
            if (!context.mounted) return;
          }

          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text("You pressed the ${item.name} button!")),
            );
          // Navigate to the appropriate screen
          if (item.name == "View Projects") {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ProjectListScreen(),
              ),
            );
          } else if (item.name == 'View Education') {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const EducationListScreen(),
              ),
            );
          } else if (item.name == "Add Project") {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProjectFormPage()),
            );
          } else if (item.name == "Add Education") {
            final created = await Navigator.push<bool>(
              context,
              MaterialPageRoute<bool>(
                builder: (_) => const EducationFormPage(),
              ),
            );

            if (!context.mounted) return;

            if (created == true) {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const EducationListScreen(),
                ),
              );
            }
          }
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item.icon, color: Colors.white, size: 30.0),
                const Padding(padding: EdgeInsets.all(3)),
                Text(
                  item.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
