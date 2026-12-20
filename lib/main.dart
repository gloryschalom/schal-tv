import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const gold = Color(0xFFD8B46A);
const bg = Color(0xFF08090B);
const panel = Color(0xFF15171B);

void main() => runApp(const SchalTV());

class SchalTV extends StatelessWidget {
  const SchalTV({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SCHAL TV',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}

const films = [
  {
    'title': 'The Dark Knight',
    'genre': 'ACTION • CRIME',
    'year': '2008',
    'image': 'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=700'
  },
  {
    'title': 'Cinematic World',
    'genre': 'DÉCOUVERTE',
    'year': '2026',
    'image': 'https://images.unsplash.com/photo-1478720568477-152d9b164e26?w=700'
  },
  {
    'title': 'Into the Wild',
    'genre': 'AVENTURE',
    'year': '2025',
    'image': 'https://images.unsplash.com/photo-1518837695005-2083093ee35b?w=700'
  },
  {
    'title': 'The Universe',
    'genre': 'SCIENCE',
    'year': '2026',
    'image': 'https://images.unsplash.com/photo-1462331940025-496dfbfc7564?w=700'
  },
];

const channels = [
  ('MONDE', Icons.public),
  ('AFRIQUE', Icons.language),
  ('EUROPE', Icons.travel_explore),
  ('SPORT', Icons.sports_soccer),
  ('ACTUALITÉS', Icons.newspaper),
  ('MUSIQUE', Icons.music_note),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  int selectedCategory = 0;
  bool searchOpen = false;
  bool isFavorite = false;
  final searchController = TextEditingController();

  final sections = ['Accueil', 'Direct', 'Films', 'Musique', 'Favoris'];

  void openDetails(Map<String, String> item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: panel,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.network(
                item['image']!,
                height: 190,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    Container(height: 190, color: panel),
              ),
            ),
            const SizedBox(height: 18),
            Text(item['title']!,
                style: const TextStyle(
                    fontSize: 25, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text('${item['genre']}  •  ${item['year']}',
                style: const TextStyle(color: gold, letterSpacing: 1)),
            const SizedBox(height: 18),
            const Text(
              'Découvrez cette sélection sur SCHAL TV. '
              'La disponibilité dépendra des sources de diffusion autorisées.',
              style: TextStyle(color: Colors.white70, height: 1.5),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.play_arrow),
                label: const Text('DÉCOUVRIR'),
                style: FilledButton.styleFrom(
                    backgroundColor: gold, foregroundColor: Colors.black),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final desktop = width >= 850;

    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (desktop) _sideNavigation(),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _topBar(desktop)),
                  if (tab == 0) ...[
                    SliverToBoxAdapter(child: _hero()),
                    SliverToBoxAdapter(child: _categoryStrip()),
                    SliverToBoxAdapter(
                      child: _posterSection('À LA UNE', 'Sélection SCHAL TV'),
                    ),
                    SliverToBoxAdapter(
                      child: _posterSection('À DÉCOUVRIR', 'Vos prochaines découvertes'),
                    ),
                    SliverToBoxAdapter(child: _worldSection()),
                    SliverToBoxAdapter(child: _footer()),
                  ] else ...[
                    SliverToBoxAdapter(child: _pageHeading()),
                    if (tab == 1)
                      const SliverToBoxAdapter(child: CatalogScreen()),
                    if (tab == 2 || tab == 3 || tab == 4)
                      SliverToBoxAdapter(
                        child: _posterSection(
                          sections[tab].toUpperCase(),
                          'Votre espace ${sections[tab].toLowerCase()}',
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: desktop
          ? null
          : NavigationBar(
              backgroundColor: const Color(0xFF101114),
              indicatorColor: gold.withOpacity(.18),
              selectedIndex: tab,
              onDestinationSelected: (v) => setState(() => tab = v),
              destinations: const [
                NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home, color: gold),
                    label: 'Accueil'),
                NavigationDestination(
                    icon: Icon(Icons.live_tv_outlined), label: 'Direct'),
                NavigationDestination(
                    icon: Icon(Icons.movie_outlined), label: 'Films'),
                NavigationDestination(
                    icon: Icon(Icons.music_note_outlined), label: 'Musique'),
                NavigationDestination(
                    icon: Icon(Icons.favorite_border), label: 'Favoris'),
              ],
            ),
    );
  }

  Widget _sideNavigation() {
    return Container(
      width: 225,
      decoration: const BoxDecoration(
        color: Color(0xFF101114),
        border: Border(right: BorderSide(color: Colors.white10)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _brand(),
          const SizedBox(height: 45),
          for (int i = 0; i < sections.length; i++)
            ListTile(
              selected: tab == i,
              selectedTileColor: gold.withOpacity(.13),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13)),
              leading: Icon(
                [Icons.home, Icons.live_tv, Icons.movie,
                  Icons.music_note, Icons.favorite][i],
                color: tab == i ? gold : Colors.white60,
              ),
              title: Text(sections[i],
                  style: TextStyle(
                      color: tab == i ? gold : Colors.white70,
                      fontWeight: tab == i ? FontWeight.bold : FontWeight.normal)),
              onTap: () => setState(() => tab = i),
            ),
          const Spacer(),
          const Text('BY SCHALOM KINNINNON',
              style: TextStyle(
                  color: Colors.white38, fontSize: 9, letterSpacing: 1.2)),
        ],
      ),
    );
  }

  Widget _brand() => Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              gradient: const LinearGradient(colors: [gold, Color(0xFF8E682C)]),
            ),
            child: const Icon(Icons.play_arrow, color: Colors.black, size: 28),
          ),
          const SizedBox(width: 10),
          const Text('SCHAL TV',
              style: TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  fontSize: 19)),
        ],
      );

  Widget _topBar(bool desktop) {
    return Padding(
      padding: EdgeInsets.fromLTRB(desktop ? 35 : 19, 17, 19, 15),
      child: Row(
        children: [
          if (!desktop) _brand(),
          const Spacer(),
          if (searchOpen)
            SizedBox(
              width: 190,
              child: TextField(
                controller: searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Rechercher...',
                  isDense: true,
                  filled: true,
                  fillColor: panel,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none),
                ),
              ),
            ),
          IconButton(
            onPressed: () => setState(() => searchOpen = !searchOpen),
            icon: const Icon(Icons.search),
          ),
          IconButton(
            onPressed: () => showDialog(
              context: context,
              builder: (_) => AlertDialog(
                backgroundColor: panel,
                title: const Text('SCHAL TV'),
                content: const Text(
                  'Une expérience mondiale de télévision, cinéma et musique.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('FERMER'),
                  )
                ],
              ),
            ),
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
    );
  }

  Widget _hero() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 5, 18, 22),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).width > 700 ? 390 : 340,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=1600',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF30251A), Color(0xFF090A0D)],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                  ),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xF5000000),
                      Color(0x99000000),
                      Colors.transparent,
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.auto_awesome, color: gold, size: 17),
                        SizedBox(width: 7),
                        Text('L’EXPÉRIENCE SCHAL TV',
                            style: TextStyle(
                                color: gold,
                                letterSpacing: 2,
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'LE MONDE\nSUR VOTRE ÉCRAN',
                      style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          height: 1.04,
                          letterSpacing: -.7),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Télévision • Cinéma • Musique • Découverte',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 10,
                      children: [
                        FilledButton.icon(
                          onPressed: () => setState(() => tab = 1),
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('EXPLORER'),
                          style: FilledButton.styleFrom(
                              backgroundColor: gold,
                              foregroundColor: Colors.black),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => setState(() => isFavorite = !isFavorite),
                          icon: Icon(isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border),
                          label: const Text('MA LISTE'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _categoryStrip() {
    return SizedBox(
      height: 65,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        children: [
          for (int i = 0; i < channels.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 9),
              child: ChoiceChip(
                selected: selectedCategory == i,
                onSelected: (_) => setState(() => selectedCategory = i),
                avatar: Icon(channels[i].$2, size: 17,
                    color: selectedCategory == i ? gold : Colors.white70),
                label: Text(channels[i].$1),
                selectedColor: gold.withOpacity(.16),
                backgroundColor: panel,
                side: BorderSide(
                    color: selectedCategory == i ? gold : Colors.white10),
                labelStyle: TextStyle(
                    color: selectedCategory == i ? gold : Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }

  Widget _posterSection(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 19),
            child: Row(
              children: [
                Container(width: 3, height: 25, color: gold),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5)),
                      Text(subtitle,
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 10)),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => tab = 2),
                  child: const Text('TOUT VOIR',
                      style: TextStyle(color: gold, fontSize: 10)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 13),
          SizedBox(
            height: 235,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              scrollDirection: Axis.horizontal,
              itemCount: films.length,
              itemBuilder: (context, index) {
                final item = films[index];
                return GestureDetector(
                  onTap: () => openDetails(item),
                  child: Container(
                    width: 145,
                    margin: const EdgeInsets.only(right: 13),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: Image.network(
                                  item['image']!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    color: panel,
                                    child: const Icon(Icons.movie,
                                        color: gold, size: 40),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 8,
                                top: 8,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: const Icon(Icons.play_arrow,
                                      color: gold, size: 17),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 9),
                        Text(item['title']!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 12)),
                        const SizedBox(height: 3),
                        Text('${item['genre']} • ${item['year']}',
                            maxLines: 1,
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 8)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _worldSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(19, 25, 19, 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('EXPLOREZ LE MONDE',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.3)),
            const SizedBox(height: 6),
            const Text('Des chaînes et des cultures du monde entier.',
                style: TextStyle(color: Colors.white60, fontSize: 11)),
            const SizedBox(height: 18),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: channels.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 1.15,
                crossAxisSpacing: 9,
                mainAxisSpacing: 9,
              ),
              itemBuilder: (_, i) => InkWell(
                borderRadius: BorderRadius.circular(15),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${channels[i].$1} : catalogue à connecter')),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF202228),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(channels[i].$2, color: gold, size: 25),
                      const SizedBox(height: 8),
                      Text(channels[i].$1,
                          style: const TextStyle(
                              fontSize: 9, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pageHeading() => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
        child: Text(
          sections[tab].toUpperCase(),
          style: const TextStyle(
              fontSize: 27, fontWeight: FontWeight.w900, letterSpacing: 2),
        ),
      );

  Widget _footer() => const Padding(
        padding: EdgeInsets.all(25),
        child: Center(
          child: Text(
            'SCHAL TV  •  BY SCHALOM KINNINNON',
            style: TextStyle(
                color: Colors.white30, fontSize: 9, letterSpacing: 2),
          ),
        ),
      );
}


class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late Future<List<Map<String, dynamic>>> catalog;
  final search = TextEditingController();

  @override
  void initState() {
    super.initState();
    catalog = loadCatalog();
  }

  Future<List<Map<String, dynamic>>> loadCatalog() async {
    final raw = await rootBundle.loadString('assets/schalom_catalog.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final categories = decoded['categories'] as Map<String, dynamic>;
    final tv = categories['tv'] as List<dynamic>;
    return tv.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: catalog,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(color: gold),
            ),
          );
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(25),
            child: Text('Erreur de chargement du catalogue : ${snapshot.error}'),
          );
        }

        final all = snapshot.data ?? [];
        final query = search.text.trim().toLowerCase();
        final items = all.where((c) {
          final name = (c['name'] ?? '').toString().toLowerCase();
          final country = (c['country'] ?? '').toString().toLowerCase();
          return name.contains(query) || country.contains(query);
        }).toList();

        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('TÉLÉVISION EN DIRECT',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 5),
              Text('${all.length} chaînes dans le catalogue',
                style: const TextStyle(color: gold, fontSize: 12)),
              const SizedBox(height: 17),
              TextField(
                controller: search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Rechercher une chaîne ou un pays...',
                  prefixIcon: const Icon(Icons.search, color: gold),
                  filled: true,
                  fillColor: panel,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text('${items.length} résultat(s)',
                style: const TextStyle(color: Colors.white54)),
              const SizedBox(height: 10),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(25),
                  child: Text('Aucune chaîne trouvée.'),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length > 300 ? 300 : items.length,
                  separatorBuilder: (_, __) =>
                      const Divider(color: Colors.white10),
                  itemBuilder: (context, index) {
                    final channel = items[index];
                    final logo = (channel['logo'] ?? '').toString();
                    final name = (channel['name'] ?? 'Chaîne').toString();
                    final country = (channel['country'] ?? '—').toString();
                    final language = (channel['language'] ?? '—').toString();

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 5),
                      leading: Container(
                        width: 52,
                        height: 52,
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: panel,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: logo.startsWith('http')
                          ? Image.network(
                              logo,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) =>
                                const Icon(Icons.live_tv, color: gold),
                            )
                          : const Icon(Icons.live_tv, color: gold),
                      ),
                      title: Text(name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('$country • $language',
                        style: const TextStyle(
                          color: Colors.white54, fontSize: 11)),
                      trailing: const Icon(Icons.play_circle_outline,
                        color: gold),
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            backgroundColor: panel,
                            title: Text(name),
                            content: Text(
                              'Pays : $country\nLangue : $language\n\n'
                              'Chaîne trouvée dans le catalogue. '
                              'Le lecteur vidéo sera connecté à cette étape suivante.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('FERMER'),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              if (items.length > 300)
                const Padding(
                  padding: EdgeInsets.all(15),
                  child: Text(
                    'Affichage limité aux 300 premiers résultats. '
                    'Affinez votre recherche pour trouver les autres chaînes.',
                    style: TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
