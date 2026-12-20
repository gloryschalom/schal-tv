import 'package:flutter/material.dart';

void main() => runApp(const SchalTV());

const gold = Color(0xFFD7B66D);
const bg = Color(0xFF08090D);
const panel = Color(0xFF171920);

class SchalTV extends StatefulWidget {
  const SchalTV({super.key});
  @override
  State<SchalTV> createState() => _SchalTVState();
}

class _SchalTVState extends State<SchalTV> {
  ThemeMode mode = ThemeMode.dark;
  double brightness = 0.85;
  int tab = 0;
  String search = '';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SCHAL TV',
      themeMode: mode,
      theme: ThemeData(
        brightness: Brightness.light,
        colorSchemeSeed: gold,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          brightness: Brightness.dark,
          surface: bg,
        ),
        useMaterial3: true,
      ),
      home: Builder(builder: (context) {
        final wide = MediaQuery.sizeOf(context).width > 850;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: bg,
            title: const Row(children: [
              Text('SCHAL', style: TextStyle(
                color: gold, fontWeight: FontWeight.w900,
                letterSpacing: 2, fontSize: 24)),
              Text(' TV', style: TextStyle(
                fontWeight: FontWeight.w300, fontSize: 24)),
            ]),
            actions: [
              IconButton(
                tooltip: 'Assistance SCHAL',
                onPressed: () => assistance(context),
                icon: const Icon(Icons.support_agent, color: gold)),
              IconButton(
                tooltip: 'Paramètres',
                onPressed: () => settings(context),
                icon: const Icon(Icons.tune)),
              const SizedBox(width: 12),
            ],
          ),
          body: Row(children: [
            if (wide) NavigationRail(
              selectedIndex: tab,
              onDestinationSelected: (v) => setState(() => tab = v),
              backgroundColor: bg,
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home), label: Text('Accueil')),
                NavigationRailDestination(
                  icon: Icon(Icons.live_tv_outlined),
                  selectedIcon: Icon(Icons.live_tv), label: Text('Direct')),
                NavigationRailDestination(
                  icon: Icon(Icons.movie_outlined),
                  selectedIcon: Icon(Icons.movie), label: Text('Films')),
                NavigationRailDestination(
                  icon: Icon(Icons.music_note_outlined),
                  selectedIcon: Icon(Icons.music_note), label: Text('Musique')),
                NavigationRailDestination(
                  icon: Icon(Icons.favorite_outline),
                  selectedIcon: Icon(Icons.favorite), label: Text('Favoris')),
              ],
            ),
            Expanded(child: _page(context)),
          ]),
          bottomNavigationBar: wide ? null : NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (v) => setState(() => tab = v),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home), label: 'Accueil'),
              NavigationDestination(icon: Icon(Icons.live_tv),
                label: 'Direct'),
              NavigationDestination(icon: Icon(Icons.movie),
                label: 'Films'),
              NavigationDestination(icon: Icon(Icons.music_note),
                label: 'Musique'),
              NavigationDestination(icon: Icon(Icons.favorite),
                label: 'Favoris'),
            ],
          ),
        );
      }),
    );
  }

  Widget _page(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width > 1100 ? 5 : width > 700 ? 4 : 2;
    final sections = [
      'Continuer à regarder',
      'Les chaînes du monde',
      'À découvrir',
      'Sport et événements',
      'Cinéma',
      'Musique',
    ];
    final items = [
      ('Direct international', Icons.public, 'LIVE'),
      ('Sport mondial', Icons.sports_soccer, 'SPORT'),
      ('Cinéma', Icons.movie_creation, 'FILMS'),
      ('Musique', Icons.library_music, 'MUSIC'),
      ('Documentaires', Icons.explore, 'DOC'),
      ('Actualités', Icons.newspaper, 'NEWS'),
      ('Culture', Icons.theater_comedy, 'CULTURE'),
      ('Jeunesse', Icons.child_care, 'KIDS'),
    ];

    return CustomScrollView(slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
        sliver: SliverList(delegate: SliverChildListDelegate([
          TextField(
            onChanged: (v) => setState(() => search = v),
            decoration: InputDecoration(
              hintText: 'Rechercher chaînes, pays, films...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: panel,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 20),
          _hero(context),
          const SizedBox(height: 28),
          if (tab == 0) ...[
            const Text('VOTRE UNIVERS',
              style: TextStyle(color: gold, letterSpacing: 3,
                fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
          ],
          Text(
            tab == 1 ? 'Télévision en direct'
            : tab == 2 ? 'Films et cinéma'
            : tab == 3 ? 'Musique'
            : tab == 4 ? 'Vos favoris'
            : 'Explorer SCHAL TV',
            style: const TextStyle(fontSize: 23,
              fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
        ])),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        sliver: SliverGrid(
          delegate: SliverChildBuilderDelegate((context, i) {
            final item = items.where((e) =>
              search.isEmpty ||
              e.$1.toLowerCase().contains(search.toLowerCase())).toList();
            if (i >= item.length) return const SizedBox.shrink();
            return _tile(context, item[i]);
          }, childCount: items.where((e) =>
            search.isEmpty ||
            e.$1.toLowerCase().contains(search.toLowerCase())).length),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.12,
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.all(20),
        sliver: SliverToBoxAdapter(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 18),
            const Text('UNE EXPÉRIENCE SANS FRONTIÈRES',
              style: TextStyle(color: gold, letterSpacing: 2)),
            const SizedBox(height: 8),
            Text(sections.join('  •  '),
              style: const TextStyle(color: Colors.white54)),
            const SizedBox(height: 30),
            const Center(child: Text(
              'SCHAL TV  •  BY SCHALOM KINNINNON',
              style: TextStyle(color: gold, letterSpacing: 1))),
          ],
        )),
      ),
    ]);
  }

  Widget _hero(BuildContext context) {
    return Container(
      height: MediaQuery.sizeOf(context).width > 700 ? 340 : 260,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF37302A), Color(0xFF171820), bg],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: Border.all(color: gold.withOpacity(.35)),
      ),
      child: Stack(children: [
        Positioned(right: 20, top: 20,
          child: Icon(Icons.public, size: 150,
            color: gold.withOpacity(.12))),
        Positioned(left: 22, bottom: 22, right: 22,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('SCHAL TV ORIGINAL',
                style: TextStyle(color: gold, letterSpacing: 3)),
              const SizedBox(height: 10),
              const Text('LE MONDE\\nSUR VOTRE ÉCRAN',
                style: TextStyle(fontSize: 30,
                  fontWeight: FontWeight.w900, height: 1.05)),
              const SizedBox(height: 12),
              const Text('Télévision • Cinéma • Musique • Découverte',
                style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => setState(() => tab = 1),
                icon: const Icon(Icons.play_arrow),
                label: const Text('EXPLORER'),
                style: FilledButton.styleFrom(
                  backgroundColor: gold, foregroundColor: Colors.black)),
            ]),
        ),
      ]),
    );
  }

  Widget _tile(BuildContext context, (String, IconData, String) item) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => showDialog(context: context, builder: (_) =>
        AlertDialog(
          title: Text(item.$1),
          content: const Text(
            'Cette rubrique sera reliée au catalogue et aux sources autorisées.'),
          actions: [TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'))],
        )),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(item.$2, color: gold, size: 36),
            Column(crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.$1, maxLines: 2,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text(item.$3, style: const TextStyle(
                  color: gold, fontSize: 10, letterSpacing: 2)),
              ]),
          ],
        ),
      ),
    );
  }

  void settings(BuildContext context) {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(builder: (ctx, update) =>
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('PARAMÈTRES SCHAL TV',
                style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              const Text('Luminosité de l’interface'),
              Slider(
                value: brightness,
                onChanged: (v) {
                  setState(() => brightness = v);
                  update(() {});
                },
                activeColor: gold,
              ),
              SwitchListTile(
                title: const Text('Mode clair'),
                value: mode == ThemeMode.light,
                onChanged: (v) {
                  setState(() => mode =
                    v ? ThemeMode.light : ThemeMode.dark);
                  update(() {});
                },
              ),
              const Text(
                'La luminosité système du téléphone nécessite '
                'une permission spécifique.',
                style: TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 20),
            ],
          ),
        )),
    );
  }

  void assistance(BuildContext context) {
    final controller = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Row(children: [
        Icon(Icons.support_agent, color: gold),
        SizedBox(width: 10),
        Text('ASSISTANCE SCHAL'),
      ]),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text(
          'Décris ton problème. Le centre SCHAL pourra '
          'préparer un diagnostic et un rapport à transmettre '
          'au support.'),
        const SizedBox(height: 14),
        TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Ex. : une chaîne ne démarre pas...',
            border: OutlineInputBorder()),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx),
          child: const Text('Annuler')),
        FilledButton(
          onPressed: () {
            final message = controller.text.trim();
            Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(message.isEmpty
                ? 'Décris ton problème pour le diagnostic.'
                : 'Diagnostic local enregistré : $message')));
          },
          child: const Text('Diagnostiquer')),
      ],
    ));
  }
}
