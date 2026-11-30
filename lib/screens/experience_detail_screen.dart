import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/experience.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({required this.experience, super.key});

  final Experience experience;

  @override
  Widget build(BuildContext context) {
    final dates = MaterialLocalizations.of(context);
    final end = experience.endedAt;
    final ongoing = experience.isOngoing ?? (end == null);
    final fields = {
      'Organisasi': experience.organization,
      'Lokasi': experience.location,
      'Deskripsi': experience.description,
      'Tanggal mulai': dates.formatMediumDate(experience.startedAt),
      'Tanggal selesai': end == null ? null : dates.formatMediumDate(end),
      'Status': ongoing ? 'Masih berlangsung' : 'Selesai',
      'Logo organisasi': experience.orgLogo,
      'Skills': experience.skills,
      'Daftar skills': experience.skillsList.join(', '),
      'Jumlah suka': experience.likeCounts.toString(),
      'Disukai oleh': experience.likedByName,
      'ID pengguna yang menyukai': experience.likedBy.join(', '),
      'Disukai oleh peminta data': experience.isLiked ? 'Ya' : 'Tidak',
      'ID pengalaman': experience.id,
    };

    return Scaffold(
      appBar: AppBar(title: Text(experience.title)),
      body: ListView(
        children: [
          for (final field in fields.entries)
            ListTile(
              title: Text(field.key),
              subtitle: SelectableText(
                (field.value ?? '').isEmpty ? '—' : field.value!,
              ),
            ),
        ],
      ),
    );
  }
}
