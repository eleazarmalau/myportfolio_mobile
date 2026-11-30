import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';

class EducationDetailScreen extends StatelessWidget {
  const EducationDetailScreen({required this.education, super.key});

  final Education education;

  @override
  Widget build(BuildContext context) {
    final fields = <String, String>{
      'ID': education.id ?? '-',
      'Title': education.title,
      'Institution': education.institution,
      'Major': education.major,
      'Description': education.description,
      'Thumbnail URL': education.thumbnail.isEmpty
          ? 'Not provided'
          : education.thumbnail,
      'Start Year': '${education.startYear}',
      'End Year': education.endYear?.toString() ?? 'Ongoing',
      'Created At': education.createdAt?.toLocal().toString() ?? '-',
      'Updated At': education.updatedAt?.toLocal().toString() ?? '-',
      'Star Count': '${education.starCount}',
      'Is Starred': education.isStarred ? 'Yes' : 'No',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Education Details')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (education.thumbnail.isNotEmpty) ...[
              Image.network(
                education.thumbnail,
                height: 180,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const SizedBox(
                  height: 100,
                  child: Center(child: Text('Image could not be loaded.')),
                ),
              ),
              const SizedBox(height: 24),
            ],
            for (final field in fields.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      field.key,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    SelectableText(field.value),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
