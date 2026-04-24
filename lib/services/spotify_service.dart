import 'dart:convert';
import 'package:http/http.dart' as http;

class SpotifyService {
  //
  static const String _clientId = 'a818a5bd4a804ead97a49c7c0fdf86d6';
  static const String _clientSecret = '35c84d33605a49808a9421c9da61426f';

  static String? _accessToken;
  static DateTime? _tokenExpiry;

  static const bool _useMock = true;

  // ==================== AUTENTICACIÓN ====================

  Future<String> _getAccessToken() async {
    if (_accessToken != null && _tokenExpiry != null) {
      if (DateTime.now()
          .isBefore(_tokenExpiry!.subtract(const Duration(seconds: 60)))) {
        return _accessToken!;
      }
    }

    final response = await http.post(
      Uri.parse('https://accounts.spotify.com/api/token'),
      headers: {
        'Authorization':
            'Basic ${base64Encode(utf8.encode('$_clientId:$_clientSecret'))}',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {'grant_type': 'client_credentials'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _accessToken = data['access_token'];
      _tokenExpiry = DateTime.now().add(Duration(seconds: data['expires_in']));
      return _accessToken!;
    } else {
      throw Exception('Error al obtener Access Token: ${response.body}');
    }
  }

  // ==================== NUEVOS LANZAMIENTOS ====================

  Future<List<Map<String, dynamic>>> getNewReleases() async {
    if (_useMock) return _mockAlbums();

    final token = await _getAccessToken();
    final response = await http.get(
      Uri.parse('https://api.spotify.com/v1/browse/new-releases?limit=20'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final albums = data['albums']['items'] as List;
      return albums
          .map((album) => {
                'id': album['id'],
                'name': album['name'],
                'artist': album['artists'][0]['name'],
                'artistId': album['artists'][0]['id'],
                'imageUrl': album['images'].isNotEmpty
                    ? album['images'][0]['url']
                    : null,
              })
          .toList();
    } else {
      throw Exception('Error al obtener nuevos lanzamientos');
    }
  }

  // ==================== BÚSQUEDA DE ARTISTAS ====================

  Future<List<Map<String, dynamic>>> getArtistas(String termino) async {
    if (termino.isEmpty) return [];
    if (_useMock) return _mockArtists(termino);

    final token = await _getAccessToken();
    final response = await http.get(
      Uri.parse(
          'https://api.spotify.com/v1/search?q=$termino&type=artist&limit=20'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final artists = data['artists']['items'] as List;
      return artists
          .map((artist) => {
                'id': artist['id'],
                'name': artist['name'],
                'imageUrl': artist['images'].isNotEmpty
                    ? artist['images'][0]['url']
                    : null,
                'followers': artist['followers']['total'],
                'genres': artist['genres'],
              })
          .toList();
    } else {
      throw Exception('Error en la búsqueda');
    }
  }

  // ==================== TOP TRACKS ====================

  Future<List<Map<String, dynamic>>> getTopTracks(String artistId) async {
    if (_useMock) return _mockTracks(artistId);

    final token = await _getAccessToken();
    final response = await http.get(
      Uri.parse(
          'https://api.spotify.com/v1/artists/$artistId/top-tracks?market=US'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final tracks = data['tracks'] as List;
      return tracks
          .map((track) => {
                'id': track['id'],
                'name': track['name'],
                'previewUrl': track['preview_url'],
                'durationMs': track['duration_ms'],
                'albumImage': track['album']['images'].isNotEmpty
                    ? track['album']['images'][0]['url']
                    : null,
              })
          .toList();
    } else {
      throw Exception('Error al obtener top tracks');
    }
  }

  // ==================== DATOS MOCK ====================

  List<Map<String, dynamic>> _mockAlbums() {
    return [
      {
        'id': '1',
        'name': 'Midnights',
        'artist': 'Taylor Swift',
        'artistId': 'taylor',
        'imageUrl':
            'https://i.scdn.co/image/ab67616d0000b273bb54dde68cd23e2a268ae0f5',
      },
      {
        'id': '2',
        'name': 'Un Verano Sin Ti',
        'artist': 'Bad Bunny',
        'artistId': 'badbunny',
        'imageUrl':
            'https://i.scdn.co/image/ab67616d0000b27349d694203245f241a1bcaa72',
      },
      {
        'id': '3',
        'name': 'Harry\'s House',
        'artist': 'Harry Styles',
        'artistId': 'harry',
        'imageUrl':
            'https://i.scdn.co/image/ab67616d0000b273b46f74097655d7f353caab14',
      },
      {
        'id': '4',
        'name': 'Renaissance',
        'artist': 'Beyoncé',
        'artistId': 'beyonce',
        'imageUrl':
            'https://i.scdn.co/image/ab67616d0000b273e0b60c608586d88252b8fbc0',
      },
      {
        'id': '5',
        'name': 'Motomami',
        'artist': 'Rosalía',
        'artistId': 'rosalia',
        'imageUrl':
            'https://i.scdn.co/image/ab67616d0000b2730c179967a265de0fc76382fe',
      },
      {
        'id': '6',
        'name': 'SOUR',
        'artist': 'Olivia Rodrigo',
        'artistId': 'olivia',
        'imageUrl':
            'https://i.scdn.co/image/ab67616d0000b273a91c10fe9472d9bd89802e5a',
      },
    ];
  }

  List<Map<String, dynamic>> _mockArtists(String query) {
    final allArtists = [
      {
        'id': 'taylor',
        'name': 'Taylor Swift',
        'imageUrl':
            'https://i.scdn.co/image/ab6761610000e5eb859e4c14fa59296e0227f772',
        'followers': 85400000,
        'genres': ['pop', 'country'],
      },
      {
        'id': 'badbunny',
        'name': 'Bad Bunny',
        'imageUrl':
            'https://i.scdn.co/image/ab6761610000e5eb8ee9a6f54dcbd4bc95126b14',
        'followers': 62000000,
        'genres': ['reggaeton', 'latin trap'],
      },
      {
        'id': 'harry',
        'name': 'Harry Styles',
        'imageUrl':
            'https://i.scdn.co/image/ab6761610000e5ebf7db7c8ede90a019c54590bb',
        'followers': 32000000,
        'genres': ['pop', 'rock'],
      },
      {
        'id': 'beyonce',
        'name': 'Beyoncé',
        'imageUrl':
            'https://i.scdn.co/image/ab6761610000e5eb6763386f1b7b059e8cb6e0d6',
        'followers': 58000000,
        'genres': ['r&b', 'pop'],
      },
      {
        'id': 'rosalia',
        'name': 'Rosalía',
        'imageUrl':
            'https://i.scdn.co/image/ab6761610000e5eb4278c5f7c0c1d1b0e5e6b7b5',
        'followers': 18000000,
        'genres': ['flamenco', 'pop'],
      },
      {
        'id': 'olivia',
        'name': 'Olivia Rodrigo',
        'imageUrl':
            'https://i.scdn.co/image/ab6761610000e5ebe03a98785f3968d7f6da1f7a',
        'followers': 28000000,
        'genres': ['pop', 'pop rock'],
      },
      {
        'id': 'drake',
        'name': 'Drake',
        'imageUrl':
            'https://i.scdn.co/image/ab6761610000e5eb4293385d324db8558179afd9',
        'followers': 75000000,
        'genres': ['rap', 'hip hop'],
      },
      {
        'id': 'weeknd',
        'name': 'The Weeknd',
        'imageUrl':
            'https://i.scdn.co/image/ab6761610000e5ebc87f645f7b3e93c1f0c1b1b9',
        'followers': 52000000,
        'genres': ['r&b', 'pop'],
      },
    ];

    return allArtists
        .where((a) =>
            a['name'].toString().toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  List<Map<String, dynamic>> _mockTracks(String artistId) {
    final tracksMap = {
      'taylor': [
        {
          'id': 't1',
          'name': 'Anti-Hero',
          'previewUrl': null,
          'durationMs': 200000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b273bb54dde68cd23e2a268ae0f5'
        },
        {
          'id': 't2',
          'name': 'Lavender Haze',
          'previewUrl': null,
          'durationMs': 202000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b273bb54dde68cd23e2a268ae0f5'
        },
        {
          'id': 't3',
          'name': 'Karma',
          'previewUrl': null,
          'durationMs': 204000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b273bb54dde68cd23e2a268ae0f5'
        },
        {
          'id': 't4',
          'name': 'Midnight Rain',
          'previewUrl': null,
          'durationMs': 174000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b273bb54dde68cd23e2a268ae0f5'
        },
        {
          'id': 't5',
          'name': 'Bejeweled',
          'previewUrl': null,
          'durationMs': 194000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b273bb54dde68cd23e2a268ae0f5'
        },
      ],
      'badbunny': [
        {
          'id': 'b1',
          'name': 'Tití Me Preguntó',
          'previewUrl': null,
          'durationMs': 243000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b27349d694203245f241a1bcaa72'
        },
        {
          'id': 'b2',
          'name': 'Me Porto Bonito',
          'previewUrl': null,
          'durationMs': 178000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b27349d694203245f241a1bcaa72'
        },
        {
          'id': 'b3',
          'name': 'Moscow Mule',
          'previewUrl': null,
          'durationMs': 245000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b27349d694203245f241a1bcaa72'
        },
        {
          'id': 'b4',
          'name': 'Ojitos Lindos',
          'previewUrl': null,
          'durationMs': 258000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b27349d694203245f241a1bcaa72'
        },
        {
          'id': 'b5',
          'name': 'Neverita',
          'previewUrl': null,
          'durationMs': 173000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b27349d694203245f241a1bcaa72'
        },
      ],
      'harry': [
        {
          'id': 'h1',
          'name': 'As It Was',
          'previewUrl': null,
          'durationMs': 167000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b273b46f74097655d7f353caab14'
        },
        {
          'id': 'h2',
          'name': 'Late Night Talking',
          'previewUrl': null,
          'durationMs': 177000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b273b46f74097655d7f353caab14'
        },
        {
          'id': 'h3',
          'name': 'Music For a Sushi Restaurant',
          'previewUrl': null,
          'durationMs': 194000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b273b46f74097655d4b7f353caab14'
        },
        {
          'id': 'h4',
          'name': 'Matilda',
          'previewUrl': null,
          'durationMs': 245000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b273b46f74097655d7f353caab14'
        },
        {
          'id': 'h5',
          'name': 'Satellite',
          'previewUrl': null,
          'durationMs': 218000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b273b46f74097655d7f353caab14'
        },
      ],
      'beyonce': [
        {
          'id': 'be1',
          'name': 'BREAK MY SOUL',
          'previewUrl': null,
          'durationMs': 273000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b273e0b60c608586d88252b8fbc0'
        },
        {
          'id': 'be2',
          'name': 'CUFF IT',
          'previewUrl': null,
          'durationMs': 224000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b273e0b60c608586d88252b8fbc0'
        },
        {
          'id': 'be3',
          'name': 'ALIEN SUPERSTAR',
          'previewUrl': null,
          'durationMs': 215000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b273e0b60c608586d88252b8fbc0'
        },
        {
          'id': 'be4',
          'name': 'PLASTIC OFF THE SOFA',
          'previewUrl': null,
          'durationMs': 262000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b273e0b60c608586d88252b8fbc0'
        },
        {
          'id': 'be5',
          'name': 'VIRGO\'S GROOVE',
          'previewUrl': null,
          'durationMs': 372000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b273e0b60c608586d88252b8fbc0'
        },
      ],
      'rosalia': [
        {
          'id': 'r1',
          'name': 'DESPECHÁ',
          'previewUrl': null,
          'durationMs': 156000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b2730c179967a265de0fc76382fe'
        },
        {
          'id': 'r2',
          'name': 'SAOKO',
          'previewUrl': null,
          'durationMs': 140000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b2730c179967a265de0fc76382fe'
        },
        {
          'id': 'r3',
          'name': 'CHICKEN TERIYAKI',
          'previewUrl': null,
          'durationMs': 131000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b2730c179967a265de0fc76382fe'
        },
        {
          'id': 'r4',
          'name': 'HENTAI',
          'previewUrl': null,
          'durationMs': 161000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b2730c179967a265de0fc76382fe'
        },
        {
          'id': 'r5',
          'name': 'CANDY',
          'previewUrl': null,
          'durationMs': 174000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b2730c179967a265de0fc76382fe'
        },
      ],
      'olivia': [
        {
          'id': 'o1',
          'name': 'drivers license',
          'previewUrl': null,
          'durationMs': 242000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b273a91c10fe9472d9bd89802e5a'
        },
        {
          'id': 'o2',
          'name': 'good 4 u',
          'previewUrl': null,
          'durationMs': 178000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b273a91c10fe9472d9bd89802e5a'
        },
        {
          'id': 'o3',
          'name': 'deja vu',
          'previewUrl': null,
          'durationMs': 217000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b273a91c10fe9472d9bd89802e5a'
        },
        {
          'id': 'o4',
          'name': 'traitor',
          'previewUrl': null,
          'durationMs': 229000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b273a91c10fe9472d9bd89802e5a'
        },
        {
          'id': 'o5',
          'name': 'happier',
          'previewUrl': null,
          'durationMs': 175000,
          'albumImage':
              'https://i.scdn.co/image/ab67616d0000b273a91c10fe9472d9bd89802e5a'
        },
      ],
    };

    return tracksMap[artistId] ?? tracksMap['taylor']!;
  }
}
