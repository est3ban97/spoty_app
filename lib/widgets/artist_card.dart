import 'package:flutter/material.dart';
import 'safe_image.dart';

class ArtistCard extends StatelessWidget {
  final Map<String, dynamic> artist;
  final VoidCallback onTap;

  const ArtistCard({
    super.key,
    required this.artist,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: ClipOval(
        child: SafeImage(
          imageUrl: artist['imageUrl'],
          width: 50,
          height: 50,
        ),
      ),
      title: Text(
        artist['name'],
        style:
            const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${artist['followers']} seguidores',
        style: TextStyle(color: Colors.grey[500], fontSize: 12),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.white54),
    );
  }
}
