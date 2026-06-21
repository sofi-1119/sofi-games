import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

void main() {
  runApp(const SofiApp());
}

class SofiApp extends StatelessWidget {
  const SofiApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sofi Games',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D0D0D),
        primaryColor: Colors.blueAccent,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: Colors.blueAccent),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final String apiKey = '46119d6cd0a54d2fa676c0c8cef5cfbc'; // ⚠️ ضع مفتاح RAWG الخاص بك
  List<dynamic> gamesList = [];
  List<dynamic> genres = [];
  int selectedGenreId = 0; // 0 تعني (الكل)
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchGenres();
    fetchGames();
  }

  // جلب الفلاتر (الأنواع)
  Future<void> fetchGenres() async {
    final response = await http.get(Uri.parse('https://api.rawg.io/api/genres?key=$apiKey'));
    if (response.statusCode == 200) {
      setState(() {
        genres = json.decode(response.body)['results'];
      });
    }
  }

  // جلب الألعاب (شائعة أو حسب الفلتر)
  Future<void> fetchGames() async {
    setState(() => isLoading = true);
    String url = 'https://api.rawg.io/api/games?key=$apiKey&page_size=20';
    if (selectedGenreId != 0) {
      url += '&genres=$selectedGenreId';
    }
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      setState(() {
        gamesList = json.decode(response.body)['results'];
        isLoading = false;
      });
    }
  }

  Future<List<dynamic>> searchGames(String query) async {
    if (query.isEmpty) return [];
    final response = await http.get(Uri.parse('https://api.rawg.io/api/games?key=$apiKey&search=$query&page_size=5'));
    if (response.statusCode == 200) {
      return json.decode(response.body)['results'];
    }
    return [];
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Sofi',
          style: TextStyle(
            color: Colors.blueAccent, fontSize: 32, fontWeight: FontWeight.w900,
            letterSpacing: 2, shadows: [Shadow(color: Colors.blueAccent, blurRadius: 15)],
          ),
        ).animate().fadeIn(duration: 800.ms).slideY(begin: -0.5, end: 0),
      ),
      drawer: _buildDrawer(),
      body: Column(
        children: [
          _buildSearchBar().animate().fadeIn(delay: 200.ms).scale(),
          const SizedBox(height: 15),
          _buildGenreFilter().animate().fadeIn(delay: 400.ms).slideX(),
          const SizedBox(height: 15),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
                : _buildGamesGrid(),
          ),
        ],
      ),
    );
  }

  // شريط فلتر الأنواع (Genres)
  Widget _buildGenreFilter() {
    return SizedBox(
      height: 45,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: genres.length + 1,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemBuilder: (context, index) {
          bool isAll = index == 0;
          final genre = isAll ? null : genres[index - 1];
          final genreId = isAll ? 0 : genre['id'];
          final genreName = isAll ? 'All' : genre['name'];
          final isSelected = selectedGenreId == genreId;

          return GestureDetector(
            onTap: () {
              setState(() => selectedGenreId = genreId);
              fetchGames();
            },
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? Colors.blueAccent : const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isSelected ? Colors.blueAccent : Colors.white24),
              ),
              child: Center(
                child: Text(
                  genreName,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white54,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF141414),
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Colors.blueAccent, Color(0xFF0D0D0D)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.white,
                  backgroundImage: AssetImage('assets/images/Mustafaph.jpg'), // صورتك
                ),
                const SizedBox(width: 15),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Mustafa Alhabeeb', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('Computer Engineer', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person, color: Colors.blueAccent),
            title: const Text('About Developer', style: TextStyle(color: Colors.white)),
            onTap: () { Navigator.pop(context); _showAboutDialog(); },
          ).animate().fadeIn(delay: 100.ms).slideX(),
          const Divider(color: Colors.white10),
          ExpansionTile(
            leading: const Icon(Icons.contact_mail, color: Colors.blueAccent),
            title: const Text('Contact Me', style: TextStyle(color: Colors.white)),
            children: [
              ListTile(leading: const Icon(Icons.phone, color: Colors.greenAccent, size: 20), title: const Text('07703395575', style: TextStyle(fontSize: 14)), onTap: () => _launchURL('tel:07703395575')),
              ListTile(leading: const Icon(Icons.email, color: Colors.amberAccent, size: 20), title: const Text('tr1g27w29@gmail.com', style: TextStyle(fontSize: 14)), onTap: () => _launchURL('mailto:tr1g27w29@gmail.com?subject=Sofi%20Web%20App')),
              ListTile(leading: const Icon(Icons.camera_alt, color: Colors.pinkAccent, size: 20), title: const Text('Instagram Profile', style: TextStyle(fontSize: 14)), onTap: () => _launchURL('https://www.instagram.com/eng.sofi19?igsh=MXRnNXB5ejBvd203Mw==')),
            ],
          ).animate().fadeIn(delay: 200.ms).slideX(),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Biography', style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 50, backgroundColor: Colors.blueAccent,
                backgroundImage: AssetImage('assets/images/Mustafaph.jpg'),
              ).animate().scale(duration: 400.ms),
              const SizedBox(height: 20),
              const Text(
                "A passionate Iraqi Computer Engineer based in Baghdad, currently finalizing a Bachelor's degree at MTU. Highly inspired by the software development life cycle, striving to build innovative and impactful digital solutions.",
                textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.5),
              ),
            ],
          ),
        ),
        actions: [ TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close', style: TextStyle(color: Colors.blueAccent))) ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TypeAheadField(
        builder: (context, controller, focusNode) {
          return TextField(
            controller: controller, focusNode: focusNode, style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search for a game...', hintStyle: const TextStyle(color: Colors.white38),
              prefixIcon: const Icon(Icons.search, color: Colors.blueAccent), filled: true, fillColor: const Color(0xFF1E1E1E),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: Colors.blueAccent, width: 2)),
            ),
          );
        },
        suggestionsCallback: (pattern) async => await searchGames(pattern),
        itemBuilder: (context, suggestion) {
          final game = suggestion as Map<String, dynamic>;
          return ListTile(
            tileColor: const Color(0xFF1E1E1E),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: game['background_image'] != null
                  ? CachedNetworkImage(imageUrl: game['background_image'], width: 50, height: 50, fit: BoxFit.cover)
                  : const Icon(Icons.gamepad, color: Colors.blueAccent),
            ),
            title: Text(game['name'], style: const TextStyle(color: Colors.white)),
          );
        },
        onSelected: (suggestion) {
          final game = suggestion as Map<String, dynamic>;
          Navigator.push(context, MaterialPageRoute(builder: (context) => GameDetailsPage(gameId: game['id'], gameName: game['name'], apiKey: apiKey)));
        },
      ),
    );
  }

Widget _buildGamesGrid() {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      // بدلاً من تحديد عدد ثابت، نحدد أقصى عرض للكارت (مثلاً 200 بكسل) 
      // وبذلك إذا عملت زوم أوت، سيتسع السطر لألعاب أكثر وتصغر الألعاب تلقائياً!
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220, // حجم الكارت أصبح أصغر ومناسباً جداً
        childAspectRatio: 0.75,  // نسبة الطول إلى العرض للكارت
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
      ),
      itemCount: gamesList.length,
      itemBuilder: (context, index) {
        final game = gamesList[index];
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GameDetailsPage(gameId: game['id'], gameName: game['name'], apiKey: apiKey),
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12), 
              color: const Color(0xFF1A1A1A),
              border: Border.all(color: Colors.white),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
                    child: Hero(
                      tag: 'game_image_${game['id']}',
                      child: game['background_image'] != null
                          ? CachedNetworkImage(imageUrl: game['background_image'], fit: BoxFit.cover)
                          : const Icon(Icons.image_not_supported, color: Colors.white54, size: 40),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    game['name'],
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: Duration(milliseconds: 30 * (index % 6))).slideY(begin: 0.05, end: 0),
        );
      },
    );
  }
}


class GameDetailsPage extends StatefulWidget {
  final int gameId;
  final String gameName;
  final String apiKey;

  const GameDetailsPage({Key? key, required this.gameId, required this.gameName, required this.apiKey}) : super(key: key);

  @override
  State<GameDetailsPage> createState() => _GameDetailsPageState();
}

class _GameDetailsPageState extends State<GameDetailsPage> {
  Map<String, dynamic>? gameDetails;
  bool isLoading = true;
  YoutubePlayerController? _ytController;

  @override
  void initState() {
    super.initState();
    fetchGameData();
    fetchYoutubeTrailer();
  }

  Future<void> fetchGameData() async {
    try {
      final detailsResponse = await http.get(Uri.parse('https://api.rawg.io/api/games/${widget.gameId}?key=${widget.apiKey}'));
      if (detailsResponse.statusCode == 200) {
        setState(() {
          gameDetails = json.decode(detailsResponse.body);
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> fetchYoutubeTrailer() async {
    final ytApiKey = 'AIzaSyCsoArvqBLvkA3yoyWPvXVb8fggl5EF5uo'; // ⚠️ ضع مفتاح يوتيوب الخاص بك هنا

    if (ytApiKey == 'YOUR_YOUTUBE_API_KEY') {
      _initYoutubePlayer('QdBZY2fkU-0'); // فيديو تجريبي لحين وضع مفتاحك
      return;
    }

    try {
      final url = 'https://www.googleapis.com/youtube/v3/search?part=snippet&maxResults=1&q=${Uri.encodeComponent(widget.gameName + " official trailer")}&type=video&key=$ytApiKey';
      final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        if (data['items'].isNotEmpty) {
          final videoId = data['items'][0]['id']['videoId'];
          _initYoutubePlayer(videoId);
        }
      }
    } catch (e) {
      // التعامل مع الخطأ
    }
  }

  void _initYoutubePlayer(String videoId) {
    _ytController = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: false,
      params: const YoutubePlayerParams(
        showFullscreenButton: true,
        showControls: true,
        color: 'white',
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    String cleanDescription = gameDetails?['description_raw'] ?? 
        (gameDetails?['description'] ?? '').replaceAll(RegExp(r'<[^>]*>'), '');

    // حساب العرض المتاح للشاشة لجعل العناصر لا تتمدد بشكل مفرط في الشاشات الكبيرة
    double screenWidth = MediaQuery.of(context).size.width;
    double contentWidth = screenWidth > 900 ? 800 : screenWidth;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.black54),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // جعل غلاف اللعبة العلوي بارتفاع مرن يعتمد على عرض الشاشة والزوم
                  Hero(
                    tag: 'game_image_${widget.gameId}',
                    child: gameDetails?['background_image'] != null
                        ? CachedNetworkImage(
                            imageUrl: gameDetails!['background_image'], 
                            height: screenWidth > 800 ? 400 : 250, // يتكيف مع الشاشات الكبيرة
                            width: double.infinity, 
                            fit: BoxFit.cover,
                          )
                        : Container(height: 250, color: Colors.grey[900]),
                  ),
                  
                  // مركز محتوى الصفحة لتنسيقها في منتصف الشاشة عند عمل Zoom Out
                  Center(
                    child: Container(
                      width: contentWidth,
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.gameName,
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                          ).animate().fadeIn().slideX(),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 20),
                              const SizedBox(width: 5),
                              Text('${gameDetails?['rating'] ?? 'N/A'} / 5', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 25),
                          
                          const Text('Official Trailer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                          const SizedBox(height: 12),
                          
                          // المشغل المدمج المعدل هندسياً ليناسب الشاشة دائماً وبحجم مثالي
                          if (_ytController != null)
                            Center(
                              child: Container(
                                // جعل أقصى عرض للفيديو 650 بكسل حتى لا يصبح ضخماً في الشاشات الكبيرة والزوم أوت
                                constraints: const BoxConstraints(maxWidth: 650), 
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.blueAccent.withOpacity(0.3), width: 1.5),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10.5),
                                  // استخدام AspectRatio بنسبة 16:9 لحل مشكلة الحجم تماماً
                                  child: AspectRatio(
                                    aspectRatio: 16 / 9,
                                    child: YoutubePlayer(controller: _ytController!),
                                  ),
                                ),
                              ),
                            ).animate().scale(duration: 350.ms)
                          else
                            Container(
                              height: 180,
                              constraints: const BoxConstraints(maxWidth: 650),
                              decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(12)),
                              child: const Center(child: CircularProgressIndicator(color: Colors.redAccent)),
                            ),
                          
                          const SizedBox(height: 30),
                          
                          const Text('Game Story', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                          const SizedBox(height: 10),
                          Text(
                            cleanDescription.isNotEmpty ? cleanDescription : "No story details available for this game.",
                            style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.6),
                          ).animate().fadeIn(delay: 150.ms),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}