import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

const _pink = Color(0xFFD41468);
const _rose = Color(0xFFB20B55);
const _pale = Color(0xFFFFEAF3);
const _ink = Color(0xFF392E38);
const _whatsappUrl = 'https://wa.me/593981742460';
const _tikTokUrl = 'https://www.tiktok.com/@chiqui_detalles';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const url = String.fromEnvironment('SUPABASE_URL');
  const publishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  const legacyAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  const key = publishableKey != '' ? publishableKey : legacyAnonKey;
  final configured = url.isNotEmpty && key.isNotEmpty;
  if (configured) await Supabase.initialize(url: url, anonKey: key);
  runApp(const ChiquiStoreApp());
}

class ChiquiStoreApp extends StatelessWidget {
  const ChiquiStoreApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Chiqui Detalles | Regala Amor, Regala Felicidad',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: _pink, primary: _pink),
          scaffoldBackgroundColor: _pale,
          textTheme: GoogleFonts.latoTextTheme(),
          useMaterial3: true,
        ),
        // Keep the storefront at `/` so the admin page can always return to it.
        // GitHub Pages uses Flutter's hash route for direct admin links.
        initialRoute: Uri.base.fragment.split('?').first == '/admin' ||
                Uri.base.queryParameters['recovery'] == '1'
            ? '/admin'
            : '/',
        home: const StoreHome(),
        routes: {'/admin': (_) => const AdminGate()},
      );
}

class GiftProduct {
  const GiftProduct(this.name, this.description, this.image);
  final String name;
  final String description;
  final String image;
}

const _products = <GiftProduct>[
  GiftProduct(
      'Cajas y fundas',
      'Presentaciones bonitas para convertir cada regalo en una sorpresa.',
      'assets/personalized_gift_boxes.png'),
  GiftProduct(
      'Globos',
      'Un toque festivo para cumpleaños y momentos especiales.',
      'assets/bubble_balloon_teddy.png'),
  GiftProduct(
      'Tazas personalizadas',
      'Un detalle personalizado para acompañar cada día.',
      'assets/personalized_sublimation_mugs.png'),
  GiftProduct(
      'Arreglos florales',
      'Ramos decorativos con mensajes especiales para celebrar y sorprender.',
      'assets/floral_arrangements_messages.png'),
  GiftProduct(
      'Regalos varios',
      'Arreglos especiales con flores, peluches y sorpresas para celebrar.',
      'assets/variety_gift_arrangement.png'),
  GiftProduct(
      'Canasta con dulces y peluches',
      'Chocolates, dulces y tiernos peluches en una canasta especial.',
      'assets/gift_basket.jpg'),
  GiftProduct(
      'Detalles para toda ocasión',
      'Cuéntanos qué celebras y buscamos una idea contigo.',
      'assets/pastel_hello_kitty_gift_bouquet.png'),
  GiftProduct(
      'Regalos para fiestas especiales',
      'Detalles y empaques temáticos para celebrar momentos especiales.',
      'assets/special_party_gifts.jpeg'),
];

class StoreHome extends StatefulWidget {
  const StoreHome({super.key});

  @override
  State<StoreHome> createState() => _StoreHomeState();
}

class _StoreHomeState extends State<StoreHome> {
  final _scroll = ScrollController();
  final _sections = <String, GlobalKey>{
    'inicio': GlobalKey(),
    'regalos': GlobalKey(),
    'pedido': GlobalKey(),
    'entregas': GlobalKey(),
    'ocasiones': GlobalKey(),
    'contacto': GlobalKey(),
  };
  late final Future<List<GiftProduct>> _catalog = _loadCatalog();

  Future<List<GiftProduct>> _loadCatalog() async {
    const hasPublicKey =
        String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY') != '' ||
            String.fromEnvironment('SUPABASE_ANON_KEY') != '';
    if (const String.fromEnvironment('SUPABASE_URL').isEmpty || !hasPublicKey)
      return _products;
    try {
      final rows = await Supabase.instance.client
          .from('products')
          .select('name, description')
          .eq('active', true)
          .order('name');
      if (rows.isEmpty) return _products;
      return (rows as List).map((raw) {
        final row = raw as Map<String, dynamic>;
        final name = row['name'] as String? ?? 'Detalle especial';
        return GiftProduct(
            name, row['description'] as String? ?? '', _productImage(name));
      }).toList();
    } catch (_) {
      return _products;
    }
  }

  String _productImage(String name) {
    final normalized = name.toLowerCase();
    if (normalized.contains('caja') || normalized.contains('funda'))
      return 'assets/personalized_gift_boxes.png';
    if (normalized.contains('globo')) return 'assets/bubble_balloon_teddy.png';
    if (normalized.contains('taza'))
      return 'assets/personalized_sublimation_mugs.png';
    if (normalized.contains('flor') || normalized.contains('rosa'))
      return 'assets/floral_arrangements_messages.png';
    if (normalized.contains('canasta') || normalized.contains('dulce'))
      return 'assets/gift_basket.jpg';
    if (normalized.contains('fiesta')) return 'assets/special_party_gifts.jpeg';
    if (normalized.contains('ocasión') || normalized.contains('ocasion'))
      return 'assets/pastel_hello_kitty_gift_bouquet.png';
    return 'assets/variety_gift_arrangement.png';
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _goTo(String section) {
    final target = _sections[section]?.currentContext;
    if (target != null)
      Scrollable.ensureVisible(target,
          duration: const Duration(milliseconds: 450), curve: Curves.easeInOut);
  }

  Future<void> _openLink(String link) async {
    final uri = Uri.parse(link);
    if (await canLaunchUrl(uri))
      await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _askAbout(GiftProduct product) async {
    final text =
        Uri.encodeComponent('Hola, quisiera consultar sobre: ${product.name}.');
    await _openLink('$_whatsappUrl?text=$text');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
            child: SingleChildScrollView(
          controller: _scroll,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _topbar(),
            _header(),
            _hero(),
            _trustRow(),
            _catalogSection(),
            _occasionsSection(),
            _orderSteps(),
            _deliverySection(),
            _contactSection(),
            _footer(),
          ]),
        )),
      );

  Widget _topbar() => Container(
        color: const Color(0xFFCC3B78),
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 18),
        child: const Text('🎁  Regalos que hablan con el corazón  ♥',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
      );

  Widget _header() => Container(
        key: _sections['inicio'],
        decoration: const BoxDecoration(
          gradient:
              LinearGradient(colors: [Color(0xFFFFF8FB), Color(0xFFFFEAF3)]),
          border: Border(bottom: BorderSide(color: Color(0xFFF0C3D5))),
        ),
        child: Center(
            child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
            child: LayoutBuilder(
                builder: (context, box) => Column(children: [
                      Row(children: [
                        Expanded(
                            child: InkWell(
                                onTap: () => _goTo('inicio'),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Chiqui Detalles ♡',
                                        style: GoogleFonts.greatVibes(
                                            color: _rose,
                                            fontSize:
                                                box.maxWidth < 600 ? 36 : 45,
                                            fontWeight: FontWeight.w700,
                                            height: 1)),
                                    Padding(
                                        padding: const EdgeInsets.only(
                                            left: 15, top: 2),
                                        child: Text(
                                            'Regala Amor, Regala Felicidad',
                                            style: GoogleFonts.playfairDisplay(
                                                fontStyle: FontStyle.italic,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 13,
                                                color: _ink))),
                                  ],
                                ))),
                        if (box.maxWidth > 440) ...[
                          OutlinedButton.icon(
                            onPressed: () => _openLink(_whatsappUrl),
                            icon: const CircleAvatar(
                                radius: 13,
                                backgroundColor: Color(0xFF16A765),
                                child: Icon(Icons.chat,
                                    color: Colors.white, size: 15)),
                            label: const Text('Escríbenos por\nWhatsApp',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    height: 1.1, fontWeight: FontWeight.w800)),
                            style: OutlinedButton.styleFrom(
                                foregroundColor: _rose,
                                side:
                                    const BorderSide(color: Color(0xFFED8FB3)),
                                backgroundColor: const Color(0xFFFFF8FB),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 13, vertical: 7)),
                          ),
                          const SizedBox(width: 9),
                          IconButton.filledTonal(
                              onPressed: () => _openLink(_tikTokUrl),
                              tooltip: 'TikTok Chiqui Detalles',
                              icon: const Icon(Icons.music_note)),
                        ] else
                          IconButton.filled(
                              onPressed: () => _openLink(_whatsappUrl),
                              tooltip: 'WhatsApp',
                              icon: const Icon(Icons.chat_bubble_outline)),
                      ]),
                      const SizedBox(height: 7),
                      SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(children: [
                            _nav('Inicio', 'inicio'),
                            _adminNav(),
                            _nav('Nuestros productos', 'regalos'),
                            _nav('Servicios', 'entregas'),
                            _nav('Sobre nosotros', 'ocasiones'),
                            _nav('Contacto', 'contacto'),
                          ])),
                    ])),
          ),
        )),
      );

  Widget _nav(String label, String section) => Padding(
        padding: const EdgeInsets.only(right: 7),
        child: TextButton(
            onPressed: () => _goTo(section),
            style: TextButton.styleFrom(
              foregroundColor: section == 'inicio' ? Colors.white : _ink,
              backgroundColor:
                  section == 'inicio' ? _pink : Colors.white.withOpacity(.82),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              visualDensity: VisualDensity.compact,
            ),
            child: Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 12))),
      );

  Widget _adminNav() => Padding(
        padding: const EdgeInsets.only(right: 7),
        child: TextButton.icon(
          onPressed: () => Navigator.pushNamed(context, '/admin'),
          icon: const Icon(Icons.admin_panel_settings_outlined, size: 16),
          label: const Text('Administración'),
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: _rose,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            visualDensity: VisualDensity.compact,
          ),
        ),
      );

  Widget _hero() => Container(
        color: _pale,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
        child: Center(
            child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: LayoutBuilder(builder: (context, box) {
            final compact = box.maxWidth < 700;
            final copy =
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 13, 20, 15),
                  decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFFF6C7D9), Color(0xFFFFE2EB)]),
                      borderRadius: BorderRadius.circular(21),
                      boxShadow: [
                        BoxShadow(
                            color: _pink.withOpacity(.1),
                            blurRadius: 22,
                            offset: const Offset(0, 8))
                      ]),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Detalles únicos',
                            style: GoogleFonts.playfairDisplay(
                                fontSize: compact ? 33 : 43,
                                fontWeight: FontWeight.w800,
                                height: 1.05,
                                color: const Color(0xFF171116))),
                        Text('para momentos especiales',
                            maxLines: 1,
                            overflow: TextOverflow.visible,
                            style: GoogleFonts.greatVibes(
                                fontSize: compact ? 33 : 43,
                                color: _rose,
                                fontWeight: FontWeight.w700,
                                height: 1.2)),
                      ])),
              const SizedBox(height: 13),
              Wrap(spacing: 12, runSpacing: 7, children: const [
                _Benefit('Cajas de regalos personalizadas'),
                _Benefit('Arreglos de flores eternas'),
                _Benefit('Tazas y fundas personalizadas'),
                _Benefit('Canastas con dulces y mucho más'),
              ]),
              const SizedBox(height: 15),
              Center(
                  child: FilledButton.icon(
                      onPressed: () => _goTo('regalos'),
                      icon: const Icon(Icons.arrow_forward, size: 17),
                      label: const Text('Descubre nuestros regalos'),
                      style: FilledButton.styleFrom(
                          backgroundColor: _pink,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 16),
                          textStyle: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w900)))),
            ]);
            final photo = ClipRRect(
                borderRadius: BorderRadius.circular(compact ? 5 : 21),
                child: Image.asset('assets/hero_products.jpg',
                    fit: BoxFit.contain,
                    width: double.infinity,
                    height: compact ? 250 : 330,
                    errorBuilder: (_, __, ___) => const Center(
                        child: Text('🎁 🌹', style: TextStyle(fontSize: 62)))));
            if (compact)
              return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [copy, const SizedBox(height: 5), photo]);
            return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 9, child: copy),
                  const SizedBox(width: 22),
                  Expanded(flex: 11, child: photo),
                ]);
          }),
        )),
      );

  Widget _trustRow() => Container(
        decoration: const BoxDecoration(
            color: Color(0xFFFFF9FC),
            border: Border.symmetric(
                horizontal: BorderSide(color: Color(0xFFF1DCE6)))),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
        child: const Wrap(
            alignment: WrapAlignment.spaceEvenly,
            spacing: 20,
            runSpacing: 9,
            children: [
              Text('♡  Personalizados para ti'),
              Text('✿  Para toda ocasión'),
              Text('⌂  Entregas a domicilio')
            ]),
      );

  Widget _catalogSection() => Container(
        key: _sections['regalos'],
        padding: const EdgeInsets.fromLTRB(20, 30, 20, 34),
        child: Column(children: [
          const _Eyebrow('Encuentra ese detalle especial'),
          Text('Regalos para hacer sonreír',
              textAlign: TextAlign.center,
              style: GoogleFonts.greatVibes(
                  fontSize: 48, color: _rose, height: 1.2)),
          const SizedBox(height: 4),
          const Text(
              'Elige una idea y conversemos sobre cómo hacerla especial para esa persona.',
              textAlign: TextAlign.center),
          const SizedBox(height: 18),
          FutureBuilder<List<GiftProduct>>(
              future: _catalog,
              builder: (context, snapshot) {
                final products = snapshot.data ?? _products;
                return LayoutBuilder(builder: (context, constraints) {
                  final count = constraints.maxWidth > 950
                      ? 4
                      : constraints.maxWidth > 640
                          ? 3
                          : 2;
                  return Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 13,
                      runSpacing: 13,
                      children: products
                          .map((product) => SizedBox(
                              width: (constraints.maxWidth - 13 * (count - 1)) /
                                  count,
                              child: _productCard(product)))
                          .toList());
                });
              }),
        ]),
      );

  Widget _productCard(GiftProduct product) => Container(
        decoration: BoxDecoration(
            color: const Color(0xFFFFFDFC),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF0E5E1)),
            boxShadow: const [
              BoxShadow(color: Color(0x085B3C32), blurRadius: 12)
            ]),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AspectRatio(
              aspectRatio: 1.65,
              child: Image.asset(product.image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                      color: Color(0xFFFBEAF1),
                      child: Center(
                          child: Text('🎁', style: TextStyle(fontSize: 52)))))),
          Padding(
              padding: const EdgeInsets.fromLTRB(13, 11, 13, 13),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.playfairDisplay(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: _ink)),
                    const SizedBox(height: 3),
                    Text(product.description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Color(0xFF776C76),
                            fontSize: 12,
                            height: 1.4)),
                    const SizedBox(height: 7),
                    InkWell(
                        onTap: () => _askAbout(product),
                        child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Consultar opciones',
                                  style: TextStyle(
                                      color: _rose,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12)),
                              SizedBox(width: 4),
                              Icon(Icons.arrow_forward, size: 14, color: _rose),
                            ])),
                  ])),
        ]),
      );

  Widget _occasionsSection() => Container(
        key: _sections['ocasiones'],
        color: const Color(0xFFF8E7EF),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 30),
        child: Center(
            child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: LayoutBuilder(
              builder: (context, box) => Wrap(
                    spacing: 30,
                    runSpacing: 22,
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                          width: box.maxWidth < 700
                              ? box.maxWidth
                              : box.maxWidth * .42,
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _Eyebrow(
                                    'Cada momento merece celebrarse'),
                                Text('¿Qué ocasión quieres hacer especial?',
                                    style: GoogleFonts.playfairDisplay(
                                        fontSize: 31,
                                        fontWeight: FontWeight.w700,
                                        height: 1.15)),
                                const SizedBox(height: 8),
                                const Text(
                                    'Te ayudamos a encontrar un detalle bonito para esa persona importante.'),
                                const SizedBox(height: 12),
                                OutlinedButton(
                                    onPressed: () => _goTo('contacto'),
                                    child: const Text('Tengo una idea →')),
                              ])),
                      SizedBox(
                          width: box.maxWidth < 700
                              ? box.maxWidth
                              : box.maxWidth * .5,
                          child:
                              Wrap(spacing: 9, runSpacing: 9, children: const [
                            _Occasion('🎂', 'Cumpleaños'),
                            _Occasion('💐', 'Aniversarios'),
                            _Occasion('🎓', 'Graduaciones'),
                            _Occasion('💌', 'Agradecimientos'),
                            _Occasion('🌼', 'Sorpresas'),
                            _Occasion('✨', 'Otras ocasiones'),
                          ])),
                    ],
                  )),
        )),
      );

  Widget _orderSteps() => Container(
        key: _sections['pedido'],
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 32),
        child: Column(children: [
          const _Eyebrow('Un proceso sencillo'),
          Text('¿Cómo hacer tu pedido?',
              style: GoogleFonts.playfairDisplay(
                  fontSize: 30, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          const Text(
              'Te acompañamos desde la idea hasta la entrega del regalo.'),
          const SizedBox(height: 18),
          LayoutBuilder(builder: (context, box) {
            final count = box.maxWidth > 850
                ? 4
                : box.maxWidth > 520
                    ? 2
                    : 1;
            const steps = [
              (
                'Elige tu detalle',
                'Explora el catálogo y encuentra el tipo de regalo para tu ocasión.'
              ),
              (
                'Cuéntanos tu idea',
                'Indica qué producto te interesa y qué personalización deseas consultar.'
              ),
              (
                'Confirma los detalles',
                'Consulta precio, disponibilidad y tiempo de preparación.'
              ),
              (
                'Coordina la entrega',
                'Pregunta por cobertura y costo a domicilio o acuerda la recogida.'
              ),
            ];
            return Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: List.generate(
                  steps.length,
                  (i) => SizedBox(
                      width: (box.maxWidth - 12 * (count - 1)) / count,
                      child: Card(
                          color: const Color(0xFFFFFDFC),
                          child: Padding(
                              padding: const EdgeInsets.all(17),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                        backgroundColor:
                                            const Color(0xFFF9DCE8),
                                        foregroundColor: _rose,
                                        child: Text('${i + 1}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w900))),
                                    const SizedBox(height: 10),
                                    Text(steps[i].$1,
                                        style: GoogleFonts.playfairDisplay(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700)),
                                    const SizedBox(height: 3),
                                    Text(steps[i].$2,
                                        style: const TextStyle(
                                            color: Color(0xFF776C76),
                                            fontSize: 13)),
                                  ]))))),
            );
          }),
        ]),
      );

  Widget _deliverySection() => Container(
        key: _sections['entregas'],
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
        child: Center(
            child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1050),
          child: LayoutBuilder(
              builder: (context, box) => Wrap(
                    spacing: 25,
                    runSpacing: 20,
                    children: [
                      SizedBox(
                          width: box.maxWidth < 650
                              ? box.maxWidth
                              : (box.maxWidth - 25) / 2,
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _Eyebrow(
                                    'Una sorpresa que llega a su puerta'),
                                Text('También coordinamos entregas',
                                    style: GoogleFonts.playfairDisplay(
                                        fontSize: 30,
                                        fontWeight: FontWeight.w800)),
                                const SizedBox(height: 7),
                                const Text(
                                    '¿Quieres enviar un regalo a alguien especial? Escríbenos para consultar cobertura, costo y disponibilidad.'),
                                const SizedBox(height: 12),
                                FilledButton(
                                    onPressed: () => _openLink(_whatsappUrl),
                                    child: const Text('Consultar una entrega')),
                              ])),
                      SizedBox(
                          width: box.maxWidth < 650
                              ? box.maxWidth
                              : (box.maxWidth - 25) / 2,
                          child: Card(
                              color: const Color(0xFFFFFDFC),
                              child: Padding(
                                  padding: const EdgeInsets.all(19),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const _Eyebrow(
                                            'Estamos para atenderte'),
                                        Text('Horario de atención',
                                            style: GoogleFonts.playfairDisplay(
                                                fontSize: 22,
                                                fontWeight: FontWeight.w700)),
                                        const Divider(),
                                        const _Hours('Lunes a sábado',
                                            '9:00 a. m. – 7:30 p. m.'),
                                        const _Hours('Domingo',
                                            '9:00 a. m. – 4:00 p. m.'),
                                        const SizedBox(height: 7),
                                        const Text(
                                            'Los horarios de entrega pueden coordinarse al realizar tu consulta.',
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF776C76))),
                                      ])))),
                    ],
                  )),
        )),
      );

  Widget _contactSection() => Container(
        key: _sections['contacto'],
        color: const Color(0xFFF8DFEA),
        padding: const EdgeInsets.symmetric(horizontal: 23, vertical: 28),
        child: Center(
            child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: LayoutBuilder(
              builder: (context, box) => Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 25,
                    runSpacing: 15,
                    children: [
                      SizedBox(
                          width: box.maxWidth < 650
                              ? box.maxWidth
                              : box.maxWidth * .66,
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _Eyebrow(
                                    'Tu próximo detalle empieza aquí'),
                                Text('¿A quién quieres sorprender?',
                                    style: GoogleFonts.playfairDisplay(
                                        fontSize: 31,
                                        fontWeight: FontWeight.w800)),
                                const SizedBox(height: 4),
                                const Text(
                                    'Cuéntanos la ocasión y te ayudamos a elegir un regalo.'),
                                const SizedBox(height: 8),
                                const Text('Teléfono: +593 98 174 2460',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                const Text('TikTok: @chiqui_detalles'),
                                const SizedBox(height: 4),
                                const Text(
                                    'Eugenio Espejo S2-35 y avenida Oswaldo Guayasamín · Tumbaco, Quito'),
                                const SizedBox(height: 11),
                                Wrap(spacing: 9, children: [
                                  OutlinedButton.icon(
                                      onPressed: () => _openLink(_whatsappUrl),
                                      icon: const Icon(Icons.chat),
                                      label: const Text('WhatsApp')),
                                  OutlinedButton.icon(
                                      onPressed: () => _openLink(_tikTokUrl),
                                      icon: const Icon(Icons.music_note),
                                      label: const Text('TikTok')),
                                ]),
                              ])),
                      FilledButton.icon(
                          onPressed: () => _goTo('regalos'),
                          icon: const Icon(Icons.arrow_upward),
                          label: const Text('Explorar los regalos')),
                    ],
                  )),
        )),
      );

  Widget _footer() => Container(
        color: const Color(0xFFFFDCE9),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
        child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 15,
            runSpacing: 6,
            children: [
              const Text('© ChiquiDetalles · Regalos con cariño'),
              const Text('Atención: lunes a domingo · Consulta disponibilidad'),
              TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/admin'),
                  child: const Text('Administración')),
            ]),
      );
}

class AdminGate extends StatefulWidget {
  const AdminGate({super.key});

  @override
  State<AdminGate> createState() => _AdminGateState();
}

class _AdminGateState extends State<AdminGate> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _newPassword = TextEditingController();
  bool _busy = false;
  bool _authorized = false;
  bool _recoveryMode = Uri.base.queryParameters['recovery'] == '1';
  String? _error;
  String? _notice;

  void _backToStore() {
    Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
  }

  bool get _configured =>
      const String.fromEnvironment('SUPABASE_URL').isNotEmpty &&
      (const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY') != '' ||
          const String.fromEnvironment('SUPABASE_ANON_KEY') != '');

  @override
  void initState() {
    super.initState();
    if (_configured && Supabase.instance.client.auth.currentSession != null) {
      _checkAdmin();
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _newPassword.dispose();
    super.dispose();
  }

  Future<void> _sendRecovery() async {
    if (_email.text.trim().isEmpty) {
      setState(() => _error = 'Escribe primero el correo de tu cuenta.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      final redirectTo =
          '${Uri.base.origin}${Uri.base.path}?recovery=1';
      await Supabase.instance.client.auth.resetPasswordForEmail(
        _email.text.trim(),
        redirectTo: redirectTo,
      );
      if (mounted) {
        setState(() => _notice =
            'Si el correo corresponde a una cuenta, recibirás un enlace para crear una contraseña nueva.');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error =
            'No se pudo enviar el enlace. Revisa la configuración de URL de Supabase e inténtalo de nuevo.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveNewPassword() async {
    if (_newPassword.text.length < 8) {
      setState(() => _error = 'La contraseña debe tener al menos 8 caracteres.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: _newPassword.text),
      );
      await Supabase.instance.client.auth.signOut();
      if (mounted) {
        setState(() {
          _recoveryMode = false;
          _newPassword.clear();
          _password.clear();
          _notice = 'Contraseña actualizada. Ya puedes iniciar sesión.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'No se pudo actualizar la contraseña. Pide un enlace nuevo e inténtalo otra vez.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _checkAdmin() async {
    try {
      final allowed =
          await Supabase.instance.client.rpc('is_admin') as bool? ?? false;
      if (mounted) setState(() => _authorized = allowed);
    } catch (_) {
      if (mounted)
        setState(() => _error = 'No se pudo validar el rol administrador.');
    }
  }

  Future<void> _signIn() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: _email.text.trim(),
        password: _password.text,
      );
      final allowed =
          await Supabase.instance.client.rpc('is_admin') as bool? ?? false;
      if (!allowed) {
        await Supabase.instance.client.auth.signOut();
        throw const AuthException('Esta cuenta no tiene el rol administrador.');
      }
      if (mounted) setState(() => _authorized = true);
    } catch (error) {
      if (mounted)
        setState(() => _error =
            'No se pudo iniciar sesión. Verifica el correo, la contraseña y el rol asignado.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_configured) {
      return _adminShell(Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off_outlined, color: _rose, size: 48),
        const SizedBox(height: 14),
        Text('Falta conectar la base de datos',
            textAlign: TextAlign.center,
            style: GoogleFonts.playfairDisplay(
                fontSize: 25, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        const Text(
            'Este proyecto necesita la URL y la clave pública de Supabase configuradas en GitHub Actions. La cuenta administradora se activa allí y se valida desde este panel.',
            textAlign: TextAlign.center),
        const SizedBox(height: 18),
        OutlinedButton(
            onPressed: _backToStore,
            child: const Text('Volver a la tienda')),
      ]));
    }
    if (_recoveryMode) {
      return _adminShell(ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Nueva contraseña',
                style: GoogleFonts.playfairDisplay(
                    color: _rose, fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            const Text('Escribe una contraseña nueva de al menos 8 caracteres.'),
            const SizedBox(height: 18),
            TextField(
                controller: _newPassword,
                obscureText: true,
                decoration: const InputDecoration(
                    labelText: 'Nueva contraseña', border: OutlineInputBorder())),
            if (_error != null)
              Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(_error!, style: const TextStyle(color: Colors.red))),
            const SizedBox(height: 16),
            FilledButton(
                onPressed: _busy ? null : _saveNewPassword,
                child: _busy
                    ? const SizedBox(width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Guardar contraseña')),
          ])));
    }
    if (_authorized)
      return _ProductAdmin(onSignOut: () async {
        await Supabase.instance.client.auth.signOut();
        if (mounted) setState(() => _authorized = false);
      });
    return _adminShell(ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Administración',
                textAlign: TextAlign.center,
                style: GoogleFonts.playfairDisplay(
                    color: _rose, fontSize: 31, fontWeight: FontWeight.w800)),
            const SizedBox(height: 7),
            const Text('Inicia sesión con tu cuenta administradora.',
                textAlign: TextAlign.center),
            const SizedBox(height: 20),
            TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.username],
                decoration: const InputDecoration(
                    labelText: 'Correo', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(
                controller: _password,
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => _busy ? null : _signIn(),
                decoration: const InputDecoration(
                    labelText: 'Contraseña', border: OutlineInputBorder())),
            if (_error != null)
              Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child:
                      Text(_error!, style: const TextStyle(color: Colors.red))),
            if (_notice != null)
              Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(_notice!,
                      style: const TextStyle(color: Colors.green))),
            const SizedBox(height: 16),
            FilledButton(
                onPressed: _busy ? null : _signIn,
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Ingresar')),
            TextButton(
                onPressed: _busy ? null : _sendRecovery,
                child: const Text('Olvidé mi contraseña')),
            TextButton(
                onPressed: _backToStore,
                child: const Text('Volver a la tienda')),
          ],
        )));
  }

  Widget _adminShell(Widget child) => Scaffold(
        backgroundColor: _pale,
        appBar: AppBar(
            title: const Text('Chiqui Detalles · Administración'),
            backgroundColor: _pale),
        body: Center(
            child: Padding(
                padding: const EdgeInsets.all(22),
                child: Card(
                    color: const Color(0xFFFFFDFC),
                    child: Padding(
                        padding: const EdgeInsets.all(24), child: child)))),
      );
}

class _ProductAdmin extends StatefulWidget {
  const _ProductAdmin({required this.onSignOut});
  final Future<void> Function() onSignOut;

  @override
  State<_ProductAdmin> createState() => _ProductAdminState();
}

class _ProductAdminState extends State<_ProductAdmin> {
  Future<List<Map<String, dynamic>>> _load() async =>
      List<Map<String, dynamic>>.from(await Supabase.instance.client
          .from('products')
          .select('id, name, description, base_price, currency, active')
          .order('name'));

  Future<void> _edit([Map<String, dynamic>? current]) async {
    final name = TextEditingController(text: current?['name'] as String? ?? '');
    final description =
        TextEditingController(text: current?['description'] as String? ?? '');
    final price =
        TextEditingController(text: current?['base_price']?.toString() ?? '');
    final formKey = GlobalKey<FormState>();
    final save = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
              title: Text(
                  current == null ? 'Agregar producto' : 'Editar producto'),
              content: SizedBox(
                  width: 420,
                  child: Form(
                      key: formKey,
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        TextFormField(
                            controller: name,
                            decoration:
                                const InputDecoration(labelText: 'Nombre'),
                            validator: (v) => v == null || v.trim().isEmpty
                                ? 'Escribe un nombre'
                                : null),
                        TextFormField(
                            controller: description,
                            decoration:
                                const InputDecoration(labelText: 'Descripción'),
                            maxLines: 2),
                        TextFormField(
                            controller: price,
                            decoration: const InputDecoration(
                                labelText: 'Precio (USD)'),
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            validator: (v) => num.tryParse(v ?? '') == null
                                ? 'Escribe un precio válido'
                                : null),
                      ]))),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancelar')),
                FilledButton(
                    onPressed: () {
                      if (formKey.currentState!.validate())
                        Navigator.pop(context, true);
                    },
                    child: const Text('Guardar'))
              ],
            ));
    if (save == true) {
      final data = {
        'name': name.text.trim(),
        'description': description.text.trim(),
        'base_price': num.parse(price.text),
        'currency': 'USD',
        'active': current?['active'] ?? true
      };
      if (current == null) {
        await Supabase.instance.client.from('products').insert(data);
      } else {
        await Supabase.instance.client
            .from('products')
            .update(data)
            .eq('id', current['id']);
      }
      if (mounted) setState(() {});
    }
    name.dispose();
    description.dispose();
    price.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _pale,
        appBar: AppBar(
            title: const Text('Catálogo · Administración'),
            backgroundColor: _pale,
            actions: [
              TextButton.icon(
                  onPressed: widget.onSignOut,
                  icon: const Icon(Icons.logout),
                  label: const Text('Cerrar sesión'))
            ]),
        floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _edit(),
            icon: const Icon(Icons.add),
            label: const Text('Agregar producto')),
        body: FutureBuilder<List<Map<String, dynamic>>>(
            future: _load(),
            builder: (context, snapshot) {
              if (snapshot.hasError)
                return const Center(
                    child: Text(
                        'No se pudieron cargar los productos. Revisa la conexión y los permisos de Supabase.'));
              if (!snapshot.hasData)
                return const Center(child: CircularProgressIndicator());
              if (snapshot.data!.isEmpty)
                return const Center(
                    child: Text(
                        'Todavía no hay productos. Usa “Agregar producto” para crear el primero.'));
              return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final item = snapshot.data![index];
                    final price =
                        (item['base_price'] as num).toStringAsFixed(2);
                    return Card(
                        color: const Color(0xFFFFFDFC),
                        child: ListTile(
                          title: Text(item['name'] as String,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                          subtitle: Text(
                              '$price ${item['currency']} · ${item['active'] == true ? 'Activo' : 'Oculto'}'),
                          trailing: IconButton(
                              onPressed: () => _edit(item),
                              tooltip: 'Editar producto',
                              icon: const Icon(Icons.edit_outlined)),
                        ));
                  });
            }),
      );
}

class _Benefit extends StatelessWidget {
  const _Benefit(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => SizedBox(
      width: 290,
      child: Row(children: [
        const Icon(Icons.favorite, color: _pink, size: 16),
        const SizedBox(width: 8),
        Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF37313B),
                    fontSize: 14))),
      ]));
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(text.toUpperCase(),
          style: const TextStyle(
              color: _rose,
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w900)));
}

class _Occasion extends StatelessWidget {
  const _Occasion(this.icon, this.label);
  final String icon, label;
  @override
  Widget build(BuildContext context) => Container(
      width: 155,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
          color: const Color(0xFFFFFAF7),
          borderRadius: BorderRadius.circular(13)),
      child: Row(children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 9),
        Flexible(
            child: Text(label,
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)))
      ]));
}

class _Hours extends StatelessWidget {
  const _Hours(this.day, this.time);
  final String day, time;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        Expanded(child: Text(day)),
        Text(time, style: const TextStyle(fontWeight: FontWeight.w700)),
      ]));
}
