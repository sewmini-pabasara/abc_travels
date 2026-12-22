import '../models/destination.dart';

/// Starter data for Sri Lankan destinations.
///
/// It is uploaded to Firestore the first time the app runs (when the
/// `destinations` collection is empty) and is also used as an offline fallback
/// on a brand-new install with no connection.
///
/// OPENING HOURS: checked against official sources in [hoursCheckedOn].
/// `hoursSource` names the official body that publishes the hours. It is
/// left empty ('') when no official hours are published (beaches, public
/// viewpoints, active temples and kovils); the app then says so clearly
/// instead of showing invented times.
///
/// `openMin` / `closeMin` (minutes since midnight) drive the live
/// "Open now / Closed" badge. They are only set where the official hours are
/// a simple daily range; seasonal places and temples without published hours
/// have none, so the app shows no badge instead of a guess.
///
/// NOTE: entry fees are approximate foreigner prices in LKR - verify before
/// submission.
///
/// IMAGES: `imageUrl` points to a bundled asset in assets/images/places/
/// named `<id>.jpg` (works offline). An https URL also works. If the file is
/// missing or the value is empty, a themed placeholder is shown instead.
class SeedData {
  /// When the opening hours were last checked against the official sources.
  static const String hoursCheckedOn = 'December 2026';

  static final List<Destination> destinations = [
    const Destination(
      id: 'sigiriya',
      name: 'Sigiriya Rock Fortress',
      district: 'Matale',
      category: 'Heritage',
      description:
      'Ancient rock fortress and palace ruins rising 200 m above the jungle, famous for its frescoes, mirror wall and water gardens.',
      entryFeeLkr: 9000,
      openingHours: 'Ticket counter 7:00 AM - 5:00 PM daily',
      hoursSource: 'Central Cultural Fund (ccf.gov.lk)',
      openMin: 420, // 7:00 AM
      closeMin: 1020, // 5:00 PM
      imageUrl: 'assets/images/places/sigiriya.jpg',
      lat: 7.9570,
      lng: 80.7603,
    ),
    const Destination(
      id: 'ella',
      name: 'Ella & Nine Arches Bridge',
      district: 'Badulla',
      category: 'Nature',
      description:
      'Misty hill-country village with tea estates, Little Adam\'s Peak, Ella Rock and the iconic Nine Arches railway bridge.',
      entryFeeLkr: 0,
      openingHours: 'Public area - open all day (no tickets)',
      hoursSource: '',
      openAllDay: true,
      imageUrl: 'assets/images/places/ella.jpg',
      lat: 6.8667,
      lng: 81.0466,
    ),
    const Destination(
      id: 'galle-fort',
      name: 'Galle Fort',
      district: 'Galle',
      category: 'Heritage',
      description:
      'A UNESCO World Heritage Dutch fort with cobbled streets, boutique cafes, a lighthouse and sunset ramparts over the Indian Ocean.',
      entryFeeLkr: 0,
      openingHours: 'Fort area open all day; CCF counter 7:00 AM - 5:00 PM',
      hoursSource: 'Central Cultural Fund (ccf.gov.lk)',
      openAllDay: true,
      imageUrl: 'assets/images/places/galle-fort.jpg',
      lat: 6.0268,
      lng: 80.2170,
    ),
    const Destination(
      id: 'temple-of-tooth',
      name: 'Temple of the Sacred Tooth Relic',
      district: 'Kandy',
      category: 'Culture',
      description:
      'Sri Lanka\'s most sacred Buddhist temple in Kandy, housing the relic of the tooth of the Buddha beside Kandy Lake.',
      entryFeeLkr: 3000, // official foreigner price
      openingHours: '5:30 AM - 8:00 PM daily (poojas 5:30-7:00 AM, 9:30-11:00 AM, 6:30-8:00 PM)',
      hoursSource: 'Sri Dalada Maligawa (sridaladamaligawa.lk)',
      openMin: 330, // 5:30 AM
      closeMin: 1200, // 8:00 PM
      imageUrl: 'assets/images/places/temple-of-tooth.jpg',
      lat: 7.2936,
      lng: 80.6413,
    ),
    const Destination(
      id: 'mirissa',
      name: 'Mirissa Beach',
      district: 'Matara',
      category: 'Beach',
      description:
      'Golden crescent beach known for surfing, relaxed beach bars and seasonal whale-watching trips.',
      entryFeeLkr: 0,
      openingHours: 'Public area - open all day (no tickets)',
      hoursSource: '',
      openAllDay: true,
      imageUrl: 'assets/images/places/mirissa.jpg',
      lat: 5.9483,
      lng: 80.4716,
    ),
    const Destination(
      id: 'yala',
      name: 'Yala National Park',
      district: 'Hambantota',
      category: 'Wildlife',
      description:
      'Sri Lanka\'s best known safari park with one of the world\'s highest leopard densities, plus elephants, sloth bears and crocodiles.',
      entryFeeLkr: 10000,
      openingHours: '6:00 AM - 6:00 PM daily',
      hoursSource: 'Dept. of Wildlife Conservation - Gazette 2292/11 (2022)',
      openMin: 360, // 6:00 AM
      closeMin: 1080, // 6:00 PM
      imageUrl: 'assets/images/places/yala.jpg',
      lat: 6.3725,
      lng: 81.5185,
    ),
    const Destination(
      id: 'nuwara-eliya',
      name: 'Nuwara Eliya & Gregory Lake',
      district: 'Nuwara Eliya',
      category: 'Nature',
      description:
      '"Little England" - cool climate, colonial architecture, tea plantations, waterfalls and boating on Gregory Lake.',
      entryFeeLkr: 500,
      openingHours: 'Town open all day; Gregory Lake park in daytime',
      hoursSource: '',
      imageUrl: 'assets/images/places/nuwara-eliya.jpg',
      lat: 6.9497,
      lng: 80.7891,
    ),
    const Destination(
      id: 'anuradhapura',
      name: 'Anuradhapura Sacred City',
      district: 'Anuradhapura',
      category: 'Heritage',
      description:
      'Ruins of the first ancient capital: giant dagobas, monasteries and the sacred Sri Maha Bodhi tree.',
      entryFeeLkr: 8000,
      openingHours: 'Ticket counter 7:00 AM - 5:00 PM daily',
      hoursSource: 'Central Cultural Fund (ccf.gov.lk)',
      openMin: 420, // 7:00 AM
      closeMin: 1020, // 5:00 PM
      imageUrl: 'assets/images/places/anuradhapura.jpg',
      lat: 8.3114,
      lng: 80.4037,
    ),
    const Destination(
      id: 'adams-peak',
      name: 'Adam\'s Peak (Sri Pada)',
      district: 'Ratnapura',
      category: 'Adventure',
      description:
      'A pilgrimage mountain reached by about 5,500 steps; most hikers climb at night to see sunrise from the summit.',
      entryFeeLkr: 0,
      openingHours: 'Pilgrim season Dec (Unduvap Poya) - May (Vesak Poya); climbs run through the night',
      hoursSource: '',
      imageUrl: 'assets/images/places/adams-peak.jpg',
      lat: 6.8096,
      lng: 80.4993,
    ),
    const Destination(
      id: 'horton-plains',
      name: 'Horton Plains & World\'s End',
      district: 'Nuwara Eliya',
      category: 'Nature',
      description:
      'High-altitude grassland plateau with cloud forest, Baker\'s Falls and the dramatic World\'s End cliff.',
      entryFeeLkr: 8000,
      openingHours: '6:00 AM - 6:00 PM daily (start the walk early)',
      hoursSource: 'Dept. of Wildlife Conservation - Gazette 2292/11 (2022)',
      openMin: 360, // 6:00 AM
      closeMin: 1080, // 6:00 PM
      imageUrl: 'assets/images/places/horton-plains.jpg',
      lat: 6.8020,
      lng: 80.8010,
    ),
    const Destination(
      id: 'polonnaruwa',
      name: 'Polonnaruwa Ancient City',
      district: 'Polonnaruwa',
      category: 'Heritage',
      description:
      'Medieval capital with well-preserved temples, palaces and the Gal Vihara rock-carved Buddha statues.',
      entryFeeLkr: 9000,
      openingHours: 'Ticket counter 7:00 AM - 5:00 PM daily',
      hoursSource: 'Central Cultural Fund (ccf.gov.lk)',
      openMin: 420, // 7:00 AM
      closeMin: 1020, // 5:00 PM
      imageUrl: 'assets/images/places/polonnaruwa.jpg',
      lat: 7.9403,
      lng: 81.0188,
    ),
    const Destination(
      id: 'dambulla',
      name: 'Dambulla Cave Temple',
      district: 'Matale',
      category: 'Culture',
      description:
      'Five cave shrines filled with Buddha statues and ancient ceiling murals, high above the town of Dambulla.',
      entryFeeLkr: 2000,
      openingHours: 'Ticket counter 7:00 AM - 5:00 PM daily',
      hoursSource: 'Central Cultural Fund (ccf.gov.lk)',
      openMin: 420, // 7:00 AM
      closeMin: 1020, // 5:00 PM
      imageUrl: 'assets/images/places/dambulla.jpg',
      lat: 7.8567,
      lng: 80.6490,
    ),
    const Destination(
      id: 'nilaveli',
      name: 'Nilaveli Beach & Pigeon Island',
      district: 'Trincomalee',
      category: 'Beach',
      description:
      'Calm white-sand beach on the east coast with snorkelling and boat trips to Pigeon Island marine park.',
      entryFeeLkr: 0,
      openingHours: 'Public area - open all day (no tickets)',
      hoursSource: '',
      openAllDay: true,
      imageUrl: 'assets/images/places/nilaveli.jpg',
      lat: 8.6950,
      lng: 81.1870,
    ),

    // ---------------------------------------------------------------------
    // Additional destinations (added in v1.1). The repository uploads any of
    // these that are missing from Firestore, so existing installs get them too.
    // ---------------------------------------------------------------------

    // ----- Wildlife -----
    const Destination(
      id: 'udawalawe',
      name: 'Udawalawe National Park',
      district: 'Ratnapura',
      category: 'Wildlife',
      description:
      'Open grassland park famous for large herds of wild elephants, plus water buffalo, crocodiles and many bird species. Visit the nearby Elephant Transit Home at feeding time.',
      entryFeeLkr: 8000,
      openingHours: '6:00 AM - 6:00 PM daily',
      hoursSource: 'Dept. of Wildlife Conservation - Gazette 2292/11 (2022)',
      openMin: 360, // 6:00 AM
      closeMin: 1080, // 6:00 PM
      imageUrl: 'assets/images/places/udawalawe.jpg',
      lat: 6.4740,
      lng: 80.8987,
    ),
    const Destination(
      id: 'minneriya',
      name: 'Minneriya National Park',
      district: 'Polonnaruwa',
      category: 'Wildlife',
      description:
      'Home of "The Gathering" - from July to October hundreds of elephants gather on the grassy shores of the ancient Minneriya reservoir.',
      entryFeeLkr: 8000,
      openingHours: '6:00 AM - 6:00 PM daily',
      hoursSource: 'Dept. of Wildlife Conservation - Gazette 2292/11 (2022)',
      openMin: 360, // 6:00 AM
      closeMin: 1080, // 6:00 PM
      imageUrl: 'assets/images/places/minneriya.jpg',
      lat: 8.0333,
      lng: 80.8500,
    ),
    const Destination(
      id: 'wilpattu',
      name: 'Wilpattu National Park',
      district: 'Puttalam',
      category: 'Wildlife',
      description:
      'Sri Lanka\'s largest national park, known for its natural lakes ("villus"), quiet jungle tracks, leopards and sloth bears with far fewer jeeps than Yala.',
      entryFeeLkr: 8000,
      openingHours: '6:00 AM - 6:00 PM daily',
      hoursSource: 'Dept. of Wildlife Conservation - Gazette 2292/11 (2022)',
      openMin: 360, // 6:00 AM
      closeMin: 1080, // 6:00 PM
      imageUrl: 'assets/images/places/wilpattu.jpg',
      lat: 8.4500,
      lng: 80.0000,
    ),
    const Destination(
      id: 'pinnawala',
      name: 'Pinnawala Elephant Orphanage',
      district: 'Kegalle',
      category: 'Wildlife',
      description:
      'Care centre for orphaned and injured elephants. Watch bottle feeding and the herd bathing in the Maha Oya river twice a day.',
      entryFeeLkr: 3000,
      openingHours: '8:30 AM - 6:00 PM daily (arrive before 5:00 PM)',
      hoursSource: 'Dept. of National Zoological Gardens (nationalzoo.gov.lk)',
      openMin: 510, // 8:30 AM
      closeMin: 1080, // 6:00 PM
      imageUrl: 'assets/images/places/pinnawala.jpg',
      lat: 7.3008,
      lng: 80.3866,
    ),

    // ----- Beach -----
    const Destination(
      id: 'unawatuna',
      name: 'Unawatuna Beach',
      district: 'Galle',
      category: 'Beach',
      description:
      'Sheltered bay just south of Galle with calm water for swimming, snorkelling near the reef and the Japanese Peace Pagoda on the headland.',
      entryFeeLkr: 0,
      openingHours: 'Public area - open all day (no tickets)',
      hoursSource: '',
      openAllDay: true,
      imageUrl: 'assets/images/places/unawatuna.jpg',
      lat: 6.0097,
      lng: 80.2496,
    ),
    const Destination(
      id: 'hikkaduwa',
      name: 'Hikkaduwa Beach',
      district: 'Galle',
      category: 'Beach',
      description:
      'Lively beach town with a coral reef sanctuary, glass-bottom boat rides, sea turtles in the shallows and good beginner surf.',
      entryFeeLkr: 0,
      openingHours: 'Public area - open all day (no tickets)',
      hoursSource: '',
      openAllDay: true,
      imageUrl: 'assets/images/places/hikkaduwa.jpg',
      lat: 6.1395,
      lng: 80.1063,
    ),
    const Destination(
      id: 'bentota',
      name: 'Bentota Beach',
      district: 'Galle',
      category: 'Beach',
      description:
      'Long golden beach and river estuary popular for water sports, river safaris, turtle hatcheries and resort stays.',
      entryFeeLkr: 0,
      openingHours: 'Public area - open all day (no tickets)',
      hoursSource: '',
      openAllDay: true,
      imageUrl: 'assets/images/places/bentota.jpg',
      lat: 6.4210,
      lng: 79.9951,
    ),
    const Destination(
      id: 'arugam-bay',
      name: 'Arugam Bay',
      district: 'Ampara',
      category: 'Beach',
      description:
      'World-famous surf point on the east coast (best April - October) with a laid-back village, lagoons and nearby Kumana wildlife.',
      entryFeeLkr: 0,
      openingHours: 'Public area - open all day (no tickets)',
      hoursSource: '',
      openAllDay: true,
      imageUrl: 'assets/images/places/arugam-bay.jpg',
      lat: 6.8406,
      lng: 81.8368,
    ),
    const Destination(
      id: 'pasikudah',
      name: 'Pasikudah Beach',
      district: 'Batticaloa',
      category: 'Beach',
      description:
      'Very shallow, calm bay where you can wade far out to sea - ideal for families and swimming during the east-coast season.',
      entryFeeLkr: 0,
      openingHours: 'Public area - open all day (no tickets)',
      hoursSource: '',
      openAllDay: true,
      imageUrl: 'assets/images/places/pasikudah.jpg',
      lat: 7.9286,
      lng: 81.5617,
    ),

    // ----- Nature -----
    const Destination(
      id: 'peradeniya-gardens',
      name: 'Royal Botanical Gardens, Peradeniya',
      district: 'Kandy',
      category: 'Nature',
      description:
      'Sri Lanka\'s largest botanical garden near Kandy, with an orchid house, giant Javan fig tree, palm avenues and a suspension bridge over the Mahaweli river.',
      entryFeeLkr: 3000,
      openingHours: '7:30 AM - 6:00 PM, all 365 days',
      hoursSource: 'Dept. of National Botanic Gardens (botanicgardens.gov.lk)',
      openMin: 450, // 7:30 AM
      closeMin: 1080, // 6:00 PM
      imageUrl: 'assets/images/places/peradeniya-gardens.jpg',
      lat: 7.2690,
      lng: 80.5966,
    ),
    const Destination(
      id: 'sinharaja',
      name: 'Sinharaja Forest Reserve',
      district: 'Ratnapura',
      category: 'Nature',
      description:
      'UNESCO-listed lowland rainforest, rich in endemic birds, frogs and plants. Guided treks start from the Kudawa entrance.',
      entryFeeLkr: 5000,
      openingHours: 'Daytime only - Forest Dept. office at Kudawa sells tickets',
      hoursSource: '',
      imageUrl: 'assets/images/places/sinharaja.jpg',
      lat: 6.4317,
      lng: 80.4206,
    ),
    const Destination(
      id: 'ravana-falls',
      name: 'Ravana Falls',
      district: 'Badulla',
      category: 'Nature',
      description:
      'Popular roadside waterfall a few kilometres from Ella, linked to the Ramayana legend. Most impressive after the rains.',
      entryFeeLkr: 0,
      openingHours: 'Public area - open all day (no tickets)',
      hoursSource: '',
      openAllDay: true,
      imageUrl: 'assets/images/places/ravana-falls.jpg',
      lat: 6.8406,
      lng: 81.0533,
    ),
    const Destination(
      id: 'diyaluma-falls',
      name: 'Diyaluma Falls',
      district: 'Badulla',
      category: 'Nature',
      description:
      'Sri Lanka\'s second-highest waterfall (220 m). Hike to the upper falls for natural rock pools and views over the lowlands.',
      entryFeeLkr: 0,
      openingHours: 'Public area - open all day (no tickets)',
      hoursSource: '',
      openAllDay: true,
      imageUrl: 'assets/images/places/diyaluma-falls.jpg',
      lat: 6.7319,
      lng: 81.0306,
    ),
    const Destination(
      id: 'liptons-seat',
      name: 'Lipton\'s Seat, Haputale',
      district: 'Badulla',
      category: 'Nature',
      description:
      'Viewpoint where Sir Thomas Lipton surveyed his tea empire. Walk up through the Dambatenne tea estate early morning for a clear, panoramic view.',
      entryFeeLkr: 100,
      openingHours: 'Public area - open all day (no tickets)',
      hoursSource: '',
      openAllDay: true,
      imageUrl: 'assets/images/places/liptons-seat.jpg',
      lat: 6.7880,
      lng: 80.9600,
    ),

    // ----- Adventure -----
    const Destination(
      id: 'kitulgala',
      name: 'Kitulgala',
      district: 'Kegalle',
      category: 'Adventure',
      description:
      'Sri Lanka\'s white-water rafting capital on the Kelani river, also offering canyoning, jungle treks and waterfall abseiling. Activity prices are charged separately.',
      entryFeeLkr: 0,
      openingHours: 'Rafting runs in daylight; times set by each operator',
      hoursSource: '',
      imageUrl: 'assets/images/places/kitulgala.jpg',
      lat: 6.9894,
      lng: 80.4178,
    ),
    const Destination(
      id: 'knuckles',
      name: 'Knuckles Mountain Range',
      district: 'Matale',
      category: 'Adventure',
      description:
      'UNESCO-listed misty peaks, cloud forest, remote villages and multi-day hiking trails such as the Pitawala Pathana and Mini World\'s End.',
      entryFeeLkr: 2500,
      openingHours: 'Daytime only - hike with a registered guide',
      hoursSource: '',
      imageUrl: 'assets/images/places/knuckles.jpg',
      lat: 7.4500,
      lng: 80.7833,
    ),
    const Destination(
      id: 'ritigala',
      name: 'Ritigala Forest Monastery',
      district: 'Anuradhapura',
      category: 'Adventure',
      description:
      'Mysterious monastery ruins hidden in a strict nature reserve on Sri Lanka\'s isolated mountain, reached by a jungle trail and ancient stone paths.',
      entryFeeLkr: 2000,
      openingHours: 'Ticket counter 7:00 AM - 5:00 PM daily',
      hoursSource: 'Central Cultural Fund (ccf.gov.lk)',
      openMin: 420, // 7:00 AM
      closeMin: 1020, // 5:00 PM
      imageUrl: 'assets/images/places/ritigala.jpg',
      lat: 8.1167,
      lng: 80.6500,
    ),

    // ----- Heritage -----
    const Destination(
      id: 'mihintale',
      name: 'Mihintale',
      district: 'Anuradhapura',
      category: 'Heritage',
      description:
      'The birthplace of Buddhism in Sri Lanka. Climb about 1,800 granite steps to dagobas, ancient ruins and the Aradhana Gala viewpoint.',
      entryFeeLkr: 1000,
      openingHours: 'Active temple, open daily from early morning',
      hoursSource: '',
      imageUrl: 'assets/images/places/mihintale.jpg',
      lat: 8.3500,
      lng: 80.5167,
    ),
    const Destination(
      id: 'yapahuwa',
      name: 'Yapahuwa Rock Fortress',
      district: 'Kurunegala',
      category: 'Heritage',
      description:
      '13th-century rock capital with a steep ornamental stairway and the famous stone lion carving, a quieter alternative to Sigiriya.',
      entryFeeLkr: 1500,
      openingHours: 'Ticket counter 7:00 AM - 5:00 PM daily',
      hoursSource: 'Central Cultural Fund (ccf.gov.lk)',
      openMin: 420, // 7:00 AM
      closeMin: 1020, // 5:00 PM
      imageUrl: 'assets/images/places/yapahuwa.jpg',
      lat: 7.8203,
      lng: 80.3089,
    ),

    // ----- Culture -----
    const Destination(
      id: 'nallur-kovil',
      name: 'Nallur Kandaswamy Kovil',
      district: 'Jaffna',
      category: 'Culture',
      description:
      'The most important Hindu temple in Jaffna with a golden gopuram. Men remove their shirts before entering; the annual festival runs in July - August.',
      entryFeeLkr: 0,
      openingHours: 'Open daily with a midday break; follow pooja times',
      hoursSource: '',
      imageUrl: 'assets/images/places/nallur-kovil.jpg',
      lat: 9.6747,
      lng: 80.0294,
    ),
    const Destination(
      id: 'koneswaram',
      name: 'Koneswaram Temple',
      district: 'Trincomalee',
      category: 'Culture',
      description:
      'Clifftop Hindu temple on Swami Rock inside Fort Frederick, with sweeping views over Trincomalee harbour and the ocean.',
      entryFeeLkr: 0,
      openingHours: 'Open daily; follow pooja times',
      hoursSource: '',
      imageUrl: 'assets/images/places/koneswaram.jpg',
      lat: 8.5833,
      lng: 81.2453,
    ),
    const Destination(
      id: 'kelaniya',
      name: 'Kelaniya Raja Maha Vihara',
      district: 'Gampaha',
      category: 'Culture',
      description:
      'Historic Buddhist temple near Colombo with beautiful wall paintings; it hosts the colourful Duruthu Perahera every January.',
      entryFeeLkr: 0,
      openingHours: 'Active temple, open daily from early morning',
      hoursSource: '',
      imageUrl: 'assets/images/places/kelaniya.jpg',
      lat: 6.9534,
      lng: 79.9187,
    ),
    const Destination(
      id: 'gangaramaya',
      name: 'Gangaramaya Temple',
      district: 'Colombo',
      category: 'Culture',
      description:
      'Eclectic Colombo temple and museum mixing Sri Lankan, Thai, Indian and Chinese styles, next to the Seema Malaka on Beira Lake.',
      entryFeeLkr: 500,
      openingHours: '6:00 AM - 10:00 PM daily',
      hoursSource: 'Gangaramaya Temple (gangaramaya.com)',
      openMin: 360, // 6:00 AM
      closeMin: 1320, // 10:00 PM
      imageUrl: 'assets/images/places/gangaramaya.jpg',
      lat: 6.9166,
      lng: 79.8563,
    ),

    // ----- City -----
    const Destination(
      id: 'galle-face',
      name: 'Galle Face Green',
      district: 'Colombo',
      category: 'City',
      description:
      'Oceanfront promenade in central Colombo - best at sunset for kite flying, street food stalls and isso wade (prawn fritters).',
      entryFeeLkr: 0,
      openingHours: 'Public area - open all day (no tickets)',
      hoursSource: '',
      openAllDay: true,
      imageUrl: 'assets/images/places/galle-face.jpg',
      lat: 6.9271,
      lng: 79.8457,
    ),
    const Destination(
      id: 'lotus-tower',
      name: 'Colombo Lotus Tower',
      district: 'Colombo',
      category: 'City',
      description:
      'South Asia\'s tallest tower (350 m) with an observation deck, revolving restaurant and night-time light shows over Colombo.',
      entryFeeLkr: 6000,
      openingHours: 'Mon-Fri 9:00 AM - 10:00 PM, Sat-Sun 9:00 AM - 11:00 PM',
      hoursSource: 'Colombo Lotus Tower (colombolotustower.lk)',
      openMin: 540, // 9:00 AM
      closeMin: 1320, // 10:00 PM
      closeMinWeekend: 1380, // 11:00 PM on Sat & Sun
      imageUrl: 'assets/images/places/lotus-tower.jpg',
      lat: 6.9270,
      lng: 79.8584,
    ),
  ];
}