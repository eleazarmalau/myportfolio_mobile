import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_detail_screen.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class EducationListScreen extends StatefulWidget {
  const EducationListScreen({super.key});

  @override
  State<EducationListScreen> createState() => _EducationListScreenState();
}

class _EducationListScreenState extends State<EducationListScreen> {
  late Future<List<Education>> _educationsFuture;

  @override
  void initState() {
    super.initState();
    _educationsFuture = context.read<ApiClient>().getEducations();
  }

  Future<void> _reload() async {
    final request = context.read<ApiClient>().getEducations();

    setState(() {
      _educationsFuture = request;
    });

    try {
      await request;
    } catch (_) {
      // FutureBuilder menampilkan error dan tombol Retry.
    }
  }

  Future<void> _openForm() async {
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(builder: (_) => const EducationFormPage()),
    );

    if (!mounted) return;

    if (created == true) {
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Education')),
      drawer: const LeftDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: _openForm,
        tooltip: 'Add Education',
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Education>>(
        future: _educationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final educations = snapshot.data ?? const <Education>[];

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                if (snapshot.hasError) ...[
                  const Text(
                    'Failed to load education.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: ElevatedButton(
                      onPressed: _reload,
                      child: const Text('Retry'),
                    ),
                  ),
                ] else if (educations.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Text(
                      'No education found.',
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  for (final education in educations)
                    Card(
                      child: ListTile(
                        title: Text(education.title),
                        subtitle: Text(
                          '${education.institution}\n'
                          '${education.startYear} – '
                          '${education.endYear ?? 'Ongoing'}',
                        ),
                        isThreeLine: true,
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                EducationDetailScreen(education: education),
                          ),
                        ),
                      ),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}
