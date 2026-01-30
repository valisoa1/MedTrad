import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:med/pages/detail/detailsPage.dart';

class ActusPage extends StatefulWidget {
  const ActusPage({super.key});

  @override
  State<ActusPage> createState() => _ActusPageState();
}

class _ActusPageState extends State<ActusPage>
    with SingleTickerProviderStateMixin {
  int _currentCarouselIndex = 0;

  final List<String> carouselImages = [
    "assets/images/consult.jfif",
    "assets/images/artemesia.jfif",
    "assets/images/girofle.jfif",
    "assets/images/vetiver.jpg",
    "assets/images/katrafay-he-rhumatismes.jpg",
    "assets/images/ravintsara.jpg",
    "assets/images/passiflore.jpg",
    "assets/images/ramy.webp",
    "assets/images/ricin.jpg",
    "assets/images/tsiperifery.jpg",
    "assets/images/voanjo.jpg"
  ];


  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> medicines = [
    {
      'name': 'Artemisia',
      'image': 'assets/images/artemesia.jfif',
      'description': 'Antipaludique (contre le paludisme).',
    },
    {
      'name': 'Girofle',
      'image': 'assets/images/girofle.jfif',
      'description': 'Antiseptique puissant, Antidouleur (notamment dentaire).',
    },
    {
      'name': 'Consultation',
      'image': 'assets/images/consult.jfif',
      'description': 'Fanamarinana ara-pahasalamana sy torohevitra.',
    },
    {
      'name': 'Vetiver',
      'image': 'assets/images/vetiver.jpg',
      'description': 'Douleurs articulaires.',
    },
    {
      'name': 'Katrafay',
      'image': 'assets/images/katrafay-he-rhumatismes.jpg',
      'description': 'Abrasion.',
    },
    {
      'name': 'Ravintsara  (citronnelle)',
      'image': 'assets/images/ravintsara.jpg',
      'description': 'Fièvre et maux de tête.',
    },
    {
      'name': 'Passiflore',
      'image': 'assets/images/passiflore.jpg',
      'description': 'Stress et insomnie.',
    },
    {
      'name': 'Ramy',
      'image': 'assets/images/ramy.webp',
      'description': 'Cough et rhume.',
    },
    {
      'name': 'Tsiperifery (poivre de Madagascar)',
      'image': 'assets/images/tsiperifery.jpg',
      'description': 'Problèmes digestifs',
    },
    {
      'name': 'Voanjo',
      'image': 'assets/images/voanjo.jpg',
      'description': 'Diabète.',
    },
  ];


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        title: const Text(
          "Accueil",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),
      body: Stack(
        children: [
          // 🌿 Fond dégradé
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.fromARGB(255, 237, 240, 237),
                  Color(0xFF087F23)
                ],
              ),
            ),
          ),

          // 🌿 Contenu principal
          SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 100),
                // Barre de recherche
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: "Rechercher...",
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.9),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // 🌿 Carousel
                CarouselSlider(
                  options: CarouselOptions(
                    height: 320,
                    autoPlay: true,
                    enlargeCenterPage: true,
                    viewportFraction: 0.75,
                    onPageChanged: (index, reason) {
                      setState(() {
                        _currentCarouselIndex = index;
                      });
                    },
                  ),
                  items: carouselImages.map((item) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        image: DecorationImage(
                          image: AssetImage(item),
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  }).toList(),
                ),

                // Indicateurs de carousel
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: carouselImages.asMap().entries.map((entry) {
                    return Container(
                      width: 10,
                      height: 10,
                      margin: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 10),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _currentCarouselIndex == entry.key
                            ? Colors.white
                            : Colors.white38,
                      ),
                    );
                  }).toList(),
                ),

                // 🌿 Liste des plantes
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: medicines.map((med) {
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.horizontal(
                                  left: Radius.circular(16)),
                              child: Image.asset(
                                med['image']!,
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Text(
                                      med['name']!,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          med['description']!,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        GestureDetector(
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => DetailsPage(
                                                  name: med['name']!,
                                                  image: med['image']!,
                                                  description: med['description']!,
                                                ),
                                              ),
                                            );
                                          },
                                          child: const Text(
                                            "Voir plus →",
                                            style: TextStyle(
                                              color: Colors.blue,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
