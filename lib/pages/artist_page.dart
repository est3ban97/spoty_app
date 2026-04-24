import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../services/spotify_service.dart';
import '../widgets/loading_widget.dart';
import '../widgets/safe_image.dart';

class ArtistPage extends StatefulWidget {
  final String artistId;
  final String artistName;

  const ArtistPage({
    super.key,
    required this.artistId,
    required this.artistName,
  });

  @override
  State<ArtistPage> createState() => _ArtistPageState();
}

class _ArtistPageState extends State<ArtistPage> {
  final SpotifyService _service = SpotifyService();
  final AudioPlayer _audioPlayer = AudioPlayer();
  List<Map<String, dynamic>> _tracks = [];
  bool _isLoading = true;
  String? _error;
  String? _currentlyPlaying;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _loadTopTracks();
    _audioPlayer.onPlayerComplete.listen((_) {
      setState(() {
        _currentlyPlaying = null;
        _isPlaying = false;
      });
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadTopTracks() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });
      final tracks = await _service.getTopTracks(widget.artistId);
      setState(() {
        _tracks = tracks;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _playPreview(String? previewUrl, String trackId) async {
    if (previewUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preview no disponible para esta canción'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_currentlyPlaying == trackId && _isPlaying) {
      await _audioPlayer.pause();
      setState(() => _isPlaying = false);
    } else if (_currentlyPlaying == trackId && !_isPlaying) {
      await _audioPlayer.resume();
      setState(() => _isPlaying = true);
    } else {
      await _audioPlayer.stop();
      await _audioPlayer.play(UrlSource(previewUrl));
      setState(() {
        _currentlyPlaying = trackId;
        _isPlaying = true;
      });
    }
  }

  String _formatDuration(int ms) {
    final duration = Duration(milliseconds: ms);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        title: Text(
          widget.artistName,
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const LoadingWidget()
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Error: $_error',
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadTopTracks,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : _tracks.isEmpty
                  ? const Center(
                      child: Text(
                        'No hay canciones disponibles',
                        style: TextStyle(color: Colors.white70),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _tracks.length,
                      itemBuilder: (context, index) {
                        final track = _tracks[index];
                        final isCurrentTrack = _currentlyPlaying == track['id'];
                        final hasPreview = track['previewUrl'] != null;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey[900],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(12),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: SafeImage(
                                imageUrl: track['albumImage'],
                                width: 56,
                                height: 56,
                              ),
                            ),
                            title: Text(
                              track['name'],
                              style: TextStyle(
                                color: isCurrentTrack
                                    ? Colors.green
                                    : Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              _formatDuration(track['durationMs']),
                              style: TextStyle(color: Colors.grey[500]),
                            ),
                            trailing: IconButton(
                              icon: Icon(
                                isCurrentTrack && _isPlaying
                                    ? Icons.pause_circle_filled
                                    : Icons.play_circle_filled,
                                color: hasPreview
                                    ? Colors.green
                                    : Colors.grey[700],
                                size: 40,
                              ),
                              onPressed: () => _playPreview(
                                  track['previewUrl'], track['id']),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}
