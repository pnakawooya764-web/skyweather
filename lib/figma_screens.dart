import 'package:flutter/material.dart';

const Color skyBackground = Color(0xFF1710A0);
const Color skyBlue = Color(0xFF173E9C);
const Color skyCard = Color(0xFF3437B0);
const Color skyPurple = Color(0xFF6429B7);
const Color skyWhite = Colors.white;
const Color skyMuted = Color(0xFFB9C5F4);
const Color skyYellow = Color(0xFFFFD54F);

void openSkyScreen(BuildContext context, Widget screen) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
}

Widget skyTitle(String text, {double size = 20}) {
  return Text(
    text,
    style: TextStyle(
      color: skyWhite,
      fontSize: size,
      fontWeight: FontWeight.bold,
    ),
  );
}

Widget skyPanel({
  required Widget child,
  Color color = skyCard,
  EdgeInsets padding = const EdgeInsets.all(14),
}) {
  return Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
    ),
    child: child,
  );
}

Widget skyBottomNav(BuildContext context, int selected) {
  final screens = <Widget>[
    const SkyHomeLinkScreen(),
    const SearchCityScreen(),
    const WeatherMapScreen(),
    const WeatherAlertsScreen(),
    const UserProfileScreen(),
  ];

  final icons = [
    Icons.home_outlined,
    Icons.search,
    Icons.map_outlined,
    Icons.notifications_none,
    Icons.person_outline,
  ];

  final labels = ['Home', 'Search', 'Map', 'Alerts', 'Profile'];

  return Container(
    padding: const EdgeInsets.symmetric(vertical: 8),
    decoration: const BoxDecoration(
      color: Color(0xFF3039A4),
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(5, (index) {
        final active = index == selected;
        return InkWell(
          onTap: () {
            if (index == selected) return;
            openSkyScreen(context, screens[index]);
          },
          child: SizedBox(
            width: 60,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icons[index],
                  color: active ? skyYellow : skyMuted,
                  size: 21,
                ),
                const SizedBox(height: 3),
                Text(
                  labels[index],
                  style: TextStyle(
                    fontSize: 9,
                    color: active ? skyYellow : skyMuted,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    ),
  );
}

class SkyPage extends StatelessWidget {
  final String title;
  final Widget body;
  final int selectedNav;
  final Color background;
  final Widget? action;

  const SkyPage({
    super.key,
    required this.title,
    required this.body,
    this.selectedNav = 1,
    this.background = skyBackground,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: skyWhite,
        elevation: 0,
        title: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: action == null ? null : [action!],
      ),
      body: SafeArea(child: body),
      bottomNavigationBar: skyBottomNav(context, selectedNav),
    );
  }
}

// 1. SEARCH CITY
class SearchCityScreen extends StatefulWidget {
  const SearchCityScreen({super.key});

  @override
  State<SearchCityScreen> createState() => _SearchCityScreenState();
}

class _SearchCityScreenState extends State<SearchCityScreen> {
  final TextEditingController searchController = TextEditingController();

  final List<Map<String, String>> cities = [
    {'name': 'Ahmedabad', 'temp': '12°', 'weather': 'Cloudy'},
    {'name': 'New Delhi', 'temp': '18°', 'weather': 'Sunny'},
    {'name': 'Mumbai', 'temp': '10°', 'weather': 'Rainy'},
    {'name': 'Bengaluru', 'temp': '28°', 'weather': 'Sunny'},
    {'name': 'Hyderabad', 'temp': '14°', 'weather': 'Cloudy'},
    {'name': 'Kolkata', 'temp': '31°', 'weather': 'Sunny'},
  ];

  @override
  Widget build(BuildContext context) {
    final query = searchController.text.toLowerCase();
    final filtered = cities
        .where((city) => city['name']!.toLowerCase().contains(query))
        .toList();

    return SkyPage(
      title: 'Search City',
      selectedNav: 1,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: searchController,
            style: const TextStyle(color: skyWhite),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search city...',
              hintStyle: const TextStyle(color: Colors.grey),
              prefixIcon: const Icon(Icons.search, color: skyMuted),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'Search over 10,000 cities worldwide',
            style: TextStyle(color: skyWhite, fontSize: 12),
          ),
          const SizedBox(height: 22),
          const Text(
            'RECENT SEARCHES',
            style: TextStyle(color: skyMuted, fontSize: 11),
          ),
          const SizedBox(height: 8),
          ...filtered
              .take(2)
              .map(
                (city) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _CityRow(city: city),
                ),
              ),
          const SizedBox(height: 12),
          const Text(
            'POPULAR CITIES',
            style: TextStyle(color: skyMuted, fontSize: 11),
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.5,
            children: filtered.map((city) {
              return InkWell(
                onTap: () => openSkyScreen(
                  context,
                  WeatherDetailsScreen(city: city['name']!),
                ),
                child: skyPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        city['name']!,
                        style: const TextStyle(
                          color: skyWhite,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        city['temp']!,
                        style: const TextStyle(color: skyWhite, fontSize: 22),
                      ),
                      Text(
                        city['weather']!,
                        style: const TextStyle(color: skyMuted, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _CityRow extends StatelessWidget {
  final Map<String, String> city;
  const _CityRow({required this.city});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () =>
          openSkyScreen(context, WeatherDetailsScreen(city: city['name']!)),
      child: skyPanel(
        padding: const EdgeInsets.all(11),
        child: Row(
          children: [
            const Icon(Icons.location_on_outlined, color: skyWhite, size: 17),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                city['name']!,
                style: const TextStyle(color: skyWhite),
              ),
            ),
            Text(city['temp']!, style: const TextStyle(color: skyWhite)),
            const Icon(Icons.chevron_right, color: skyMuted),
          ],
        ),
      ),
    );
  }
}

// 2. WEATHER DETAILS
class WeatherDetailsScreen extends StatelessWidget {
  final String city;
  const WeatherDetailsScreen({super.key, this.city = 'Kolkata'});

  @override
  Widget build(BuildContext context) {
    return SkyPage(
      title: city,
      selectedNav: 0,
      background: const Color(0xFF2020B5),
      action: TextButton(
        onPressed: () => openSkyScreen(context, const SavedCitiesScreen()),
        child: const Text('Save', style: TextStyle(color: skyWhite)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'UPDATED 2 MINS AGO',
            style: TextStyle(color: skyMuted, fontSize: 10),
          ),
          const SizedBox(height: 15),
          skyPanel(
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "TODAY'S STATE",
                    style: TextStyle(color: skyMuted, fontSize: 10),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.wb_sunny, color: skyYellow, size: 42),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Partly Cloudy',
                        style: TextStyle(
                          color: skyWhite,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    skyTitle('24°', size: 36),
                  ],
                ),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Feels like 26° • Wind direction NNE',
                    style: TextStyle(color: skyMuted, fontSize: 10),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.5,
            children: const [
              _WeatherTile('HUMIDITY', '64%', 'The dew point is 18°'),
              _WeatherTile('UV INDEX', '3 Moderate', 'Sun protection'),
              _WeatherTile('WIND SPEED', '12 km/h', 'Gusting up to 18'),
              _WeatherTile('PRESSURE', '1016 hPa', 'Steady conditions'),
              _WeatherTile('VISIBILITY', '10 km', 'Good visibility'),
              _WeatherTile('SUN ARC', '06:12 / 18:24', 'Sunrise and sunset'),
            ],
          ),
          const SizedBox(height: 16),
          skyPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                skyTitle('Hourly Forecast', size: 15),
                const SizedBox(height: 14),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _HourWeather('Now', '☀', '24°'),
                    _HourWeather('10 AM', '☁', '25°'),
                    _HourWeather('11 AM', '☀', '26°'),
                    _HourWeather('12 PM', '☀', '27°'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => openSkyScreen(context, const AirQualityScreen()),
            icon: const Icon(Icons.air),
            label: const Text('View Air Quality'),
          ),
        ],
      ),
    );
  }
}

class _WeatherTile extends StatelessWidget {
  final String title;
  final String value;
  final String detail;
  const _WeatherTile(this.title, this.value, this.detail);

  @override
  Widget build(BuildContext context) {
    return skyPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: skyMuted, fontSize: 10)),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: skyWhite,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 4),
          Text(detail, style: const TextStyle(color: skyMuted, fontSize: 9)),
        ],
      ),
    );
  }
}

class _HourWeather extends StatelessWidget {
  final String time;
  final String iconText;
  final String temp;
  const _HourWeather(this.time, this.iconText, this.temp);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(time, style: const TextStyle(color: skyMuted, fontSize: 10)),
        const SizedBox(height: 8),
        Text(iconText, style: const TextStyle(fontSize: 22)),
        Text(temp, style: const TextStyle(color: skyWhite)),
      ],
    );
  }
}

// 3. WEATHER MAP
class WeatherMapScreen extends StatelessWidget {
  const WeatherMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SkyPage(
      title: 'Weather Map',
      selectedNav: 2,
      background: const Color(0xFF080B27),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              style: const TextStyle(color: skyWhite),
              decoration: InputDecoration(
                hintText: 'Search radar or city location...',
                hintStyle: const TextStyle(color: skyMuted, fontSize: 12),
                prefixIcon: const Icon(Icons.search, color: skyMuted),
                filled: true,
                fillColor: const Color(0xFF242943),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                _MapChip('Temperature', true),
                _MapChip('Precipitation', false),
                _MapChip('Wind', false),
                _MapChip('Clouds', false),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF163C57),
                    Color(0xFF172B54),
                    Color(0xFF261B61),
                    Color(0xFF123E53),
                  ],
                ),
              ),
              child: Stack(
                children: [
                  const Positioned(
                    top: 35,
                    left: 20,
                    child: Icon(
                      Icons.cloud,
                      color: Color(0xFF49C9F0),
                      size: 65,
                    ),
                  ),
                  const Positioned(
                    top: 125,
                    right: 25,
                    child: Icon(
                      Icons.water_drop,
                      color: Color(0xFFFF62CF),
                      size: 58,
                    ),
                  ),
                  const Positioned(
                    bottom: 110,
                    left: 65,
                    child: Icon(
                      Icons.cloud,
                      color: Color(0xFF43A8FF),
                      size: 70,
                    ),
                  ),
                  const Positioned(
                    bottom: 35,
                    right: 30,
                    child: Icon(Icons.location_on, color: skyYellow, size: 35),
                  ),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Weather radar preview\nRajkot • 24°',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: skyWhite),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapChip extends StatelessWidget {
  final String text;
  final bool active;
  const _MapChip(this.text, this.active);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 7),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF27C8D7) : skyCard,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        style: TextStyle(color: active ? Colors.black : skyWhite, fontSize: 11),
      ),
    );
  }
}

// 4. AIR QUALITY INDEX
class AirQualityScreen extends StatelessWidget {
  const AirQualityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SkyPage(
      title: 'Air Quality Index',
      selectedNav: 0,
      background: const Color(0xFF2410A0),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          skyPanel(
            child: Column(
              children: [
                const Text(
                  'AIR QUALITY INDEX',
                  style: TextStyle(color: skyMuted, fontSize: 11),
                ),
                const SizedBox(height: 18),
                Container(
                  width: 115,
                  height: 115,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF67F5A4),
                      width: 5,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      skyTitle('42', size: 34),
                      const Text(
                        'Good',
                        style: TextStyle(color: skyMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  'The air quality is ideal for outdoor activities. No health risk is predicted.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: skyWhite, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          skyPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                skyTitle('AQI SCALE', size: 13),
                const SizedBox(height: 12),
                Row(
                  children: List.generate(
                    5,
                    (i) => Expanded(
                      child: Container(
                        height: 7,
                        margin: const EdgeInsets.only(right: 4),
                        decoration: BoxDecoration(
                          color: [
                            Colors.green,
                            Colors.yellow,
                            Colors.orange,
                            Colors.red,
                            Colors.purple,
                          ][i],
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Good',
                      style: TextStyle(color: skyWhite, fontSize: 9),
                    ),
                    Text(
                      'Moderate',
                      style: TextStyle(color: skyWhite, fontSize: 9),
                    ),
                    Text(
                      'Poor',
                      style: TextStyle(color: skyWhite, fontSize: 9),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          skyTitle('POLLUTANT BREAKDOWN', size: 14),
          const SizedBox(height: 10),
          const _PollutantRow('PM2.5', '8.3 µg/m³'),
          const _PollutantRow('PM10', '18.1 µg/m³'),
          const _PollutantRow('O₃ (Ozone)', '32.4 ppb'),
          const _PollutantRow('NO2', '4.1 ppb'),
        ],
      ),
    );
  }
}

class _PollutantRow extends StatelessWidget {
  final String name;
  final String value;
  const _PollutantRow(this.name, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: skyPanel(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Text(name, style: const TextStyle(color: skyWhite)),
            ),
            Text(value, style: const TextStyle(color: skyMuted)),
          ],
        ),
      ),
    );
  }
}

// 5. WEATHER ALERTS
class WeatherAlertsScreen extends StatelessWidget {
  const WeatherAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SkyPage(
      title: 'Active Alerts',
      selectedNav: 3,
      background: const Color(0xFF173E9C),
      action: const Padding(
        padding: EdgeInsets.only(right: 12),
        child: Icon(Icons.notifications_active_outlined, color: skyMuted),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          _AlertCard(
            label: 'SEVERE ALERT',
            title: 'Severe Thunderstorm Warning',
            time: '1 hr ago',
            description:
                'Until Today, 9:00 PM IST • Rajkot Area. Damaging winds, lightning, and large hail are expected. Stay indoors and secure loose outdoor equipment.',
            color: const Color(0xFFDB555D),
          ),
          const SizedBox(height: 12),
          _AlertCard(
            label: 'MODERATE',
            title: 'Coastal Flood Advisory',
            time: '4 hrs ago',
            description:
                'Until Tomorrow, 10:00 AM IST • Low-lying areas. Monitor local updates and avoid flooded roads.',
            color: const Color(0xFFFF9F43),
          ),
          const SizedBox(height: 20),
          skyTitle('PAST ALERTS', size: 13),
          const SizedBox(height: 10),
          _AlertCard(
            label: 'PAST ALERT',
            title: 'Dense Fog Advisory',
            time: 'Yesterday',
            description: 'Reduced visibility was reported in some areas.',
            color: skyCard,
          ),
        ],
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final String label;
  final String title;
  final String time;
  final String description;
  final Color color;

  const _AlertCard({
    required this.label,
    required this.title,
    required this.time,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return skyPanel(
      color: const Color(0xFF2449A0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  label,
                  style: const TextStyle(
                    color: skyWhite,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Text(time, style: const TextStyle(color: skyMuted, fontSize: 9)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              color: skyWhite,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            description,
            style: const TextStyle(color: skyMuted, fontSize: 11, height: 1.4),
          ),
        ],
      ),
    );
  }
}

// 6. SAVED CITIES
class SavedCitiesScreen extends StatelessWidget {
  const SavedCitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cities = [
      ['Ahmedabad', '24°', 'Partly Cloudy', 'H: 27°  L: 19°'],
      ['Mumbai', '12°', 'Cloudy', 'H: 15°  L: 9°'],
      ['New Delhi', '18°', 'Sunny', 'H: 21°  L: 14°'],
    ];

    return SkyPage(
      title: 'Favorite Cities',
      selectedNav: 1,
      background: const Color(0xFF1710A0),
      action: IconButton(
        icon: const Icon(Icons.add_circle, color: Color(0xFF62E5F0), size: 28),
        onPressed: () => openSkyScreen(context, const SearchCityScreen()),
      ),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: cities.map((city) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () =>
                  openSkyScreen(context, WeatherDetailsScreen(city: city[0])),
              child: skyPanel(
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: skyWhite,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            city[0],
                            style: const TextStyle(
                              color: skyWhite,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'INDIA',
                            style: TextStyle(color: skyMuted, fontSize: 9),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          city[1],
                          style: const TextStyle(color: skyWhite, fontSize: 24),
                        ),
                        Text(
                          city[2],
                          style: const TextStyle(color: skyMuted, fontSize: 10),
                        ),
                        Text(
                          city[3],
                          style: const TextStyle(color: skyMuted, fontSize: 9),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// 7. SETTINGS
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String temperature = '°C';
  String windSpeed = 'km/h';
  bool alerts = true;
  bool digest = false;

  @override
  Widget build(BuildContext context) {
    return SkyPage(
      title: 'Settings',
      selectedNav: 4,
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          skyPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'UNIT PREFERENCES',
                  style: TextStyle(
                    color: skyMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Temperature Unit',
                        style: TextStyle(color: skyWhite, fontSize: 12),
                      ),
                    ),
                    _UnitButton(
                      label: '°C',
                      selected: temperature == '°C',
                      onTap: () => setState(() => temperature = '°C'),
                    ),
                    _UnitButton(
                      label: '°F',
                      selected: temperature == '°F',
                      onTap: () => setState(() => temperature = '°F'),
                    ),
                  ],
                ),
                const Divider(color: Colors.white24, height: 25),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Wind Speed',
                        style: TextStyle(color: skyWhite, fontSize: 12),
                      ),
                    ),
                    DropdownButton<String>(
                      value: windSpeed,
                      dropdownColor: skyCard,
                      style: const TextStyle(color: skyWhite, fontSize: 11),
                      underline: const SizedBox(),
                      items: ['km/h', 'mph', 'm/s']
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => windSpeed = v ?? 'km/h'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          skyPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'NOTIFICATIONS',
                  style: TextStyle(
                    color: skyMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Weather Alerts',
                    style: TextStyle(color: skyWhite, fontSize: 12),
                  ),
                  value: alerts,
                  activeThumbColor: const Color(0xFF65E8ED),
                  onChanged: (v) => setState(() => alerts = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Daily Forecast Digest',
                    style: TextStyle(color: skyWhite, fontSize: 12),
                  ),
                  value: digest,
                  activeThumbColor: const Color(0xFF65E8ED),
                  onChanged: (v) => setState(() => digest = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          skyPanel(
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Meteorological Data Source',
                  style: TextStyle(color: skyWhite, fontSize: 12),
                ),
                SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'SKY WEATHER',
                    style: TextStyle(color: skyMuted, fontSize: 10),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Center(
            child: Text(
              'Version 1.0.4 (Build 38)',
              style: TextStyle(color: skyMuted, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }
}

class _UnitButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _UnitButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(left: 5),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? skyWhite : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? skyBackground : skyWhite,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}

// 8. USER PROFILE
class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SkyPage(
      title: 'My Profile',
      selectedNav: 4,
      action: IconButton(
        icon: const Icon(Icons.settings, color: skyWhite),
        onPressed: () => openSkyScreen(context, const SettingsScreen()),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 10),
          const CircleAvatar(
            radius: 48,
            backgroundColor: Color(0xFF444CB8),
            child: Icon(Icons.person, size: 58, color: skyWhite),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Nakawooya Patricia',
              style: TextStyle(
                color: skyWhite,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text(
              'patricia@example.com',
              style: TextStyle(color: skyMuted, fontSize: 10),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: skyPanel(
                  child: const Column(
                    children: [
                      Text(
                        '8',
                        style: TextStyle(
                          color: skyWhite,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Cities Saved',
                        style: TextStyle(color: skyMuted, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: skyPanel(
                  child: const Column(
                    children: [
                      Text(
                        '124',
                        style: TextStyle(
                          color: skyWhite,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Days Active',
                        style: TextStyle(color: skyMuted, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _ProfileAction(
            icon: Icons.person_outline,
            text: 'Edit Profile',
            onTap: () => _showProfileMessage(context, 'Edit Profile'),
          ),
          _ProfileAction(
            icon: Icons.lock_outline,
            text: 'Change Password',
            onTap: () => _showProfileMessage(context, 'Change Password'),
          ),
          const SizedBox(height: 22),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: skyWhite,
              side: const BorderSide(color: Color(0xFF28D9EA)),
              padding: const EdgeInsets.symmetric(vertical: 13),
            ),
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}

void _showProfileMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text('$text screen is not connected yet.')));
}

class _ProfileAction extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const _ProfileAction({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        child: skyPanel(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Icon(icon, color: skyWhite, size: 19),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(color: skyWhite, fontSize: 12),
                ),
              ),
              const Icon(Icons.chevron_right, color: skyMuted),
            ],
          ),
        ),
      ),
    );
  }
}

// 9. ABOUT APP
class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SkyPage(
      title: 'About App',
      selectedNav: 0,
      background: const Color(0xFF397FE8),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 10),
          const Icon(Icons.wb_cloudy, color: skyWhite, size: 65),
          const SizedBox(height: 10),
          const Center(
            child: Text(
              'SKY WEATHER',
              style: TextStyle(color: skyWhite, fontSize: 18),
            ),
          ),
          const SizedBox(height: 5),
          const Center(
            child: Text(
              'V1.0.4 • Atmospheric Precision',
              style: TextStyle(color: skyWhite, fontSize: 11),
            ),
          ),
          const SizedBox(height: 25),
          skyPanel(
            color: const Color(0xFF5590EA),
            child: const Text(
              'Sky Weather combines high-resolution satellite data with near-real-time weather patterns to offer global, hyper-accurate atmospheric forecasts directly to your pocket.',
              style: TextStyle(color: skyWhite, fontSize: 12, height: 1.6),
            ),
          ),
          const SizedBox(height: 15),
          skyPanel(
            color: const Color(0xFF5590EA),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DEVELOPED BY',
                  style: TextStyle(color: skyWhite, fontSize: 10),
                ),
                SizedBox(height: 8),
                Text(
                  'Meteorological Computing Lab\nBecks International University',
                  style: TextStyle(
                    color: skyWhite,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          skyPanel(
            color: const Color(0xFF5590EA),
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Privacy Policy',
                    style: TextStyle(color: skyWhite, fontSize: 12),
                  ),
                  trailing: const Icon(
                    Icons.open_in_new,
                    color: skyMuted,
                    size: 15,
                  ),
                  onTap: () => _showProfileMessage(context, 'Privacy Policy'),
                ),
                const Divider(color: Colors.white24),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Terms of Service',
                    style: TextStyle(color: skyWhite, fontSize: 12),
                  ),
                  trailing: const Icon(
                    Icons.open_in_new,
                    color: skyMuted,
                    size: 15,
                  ),
                  onTap: () => _showProfileMessage(context, 'Terms of Service'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          const Center(
            child: Text(
              'Crafted for weather enthusiasts',
              style: TextStyle(color: skyWhite, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }
}

// A simple destination for the Home navigation button.
// Replace this with your existing HomeScreen when connecting your project.
class SkyHomeLinkScreen extends StatelessWidget {
  const SkyHomeLinkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SkyPage(
      title: 'Sky Weather',
      selectedNav: 0,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          skyPanel(
            child: const Column(
              children: [
                Text(
                  'Rajkot, India',
                  style: TextStyle(color: skyWhite, fontSize: 16),
                ),
                SizedBox(height: 10),
                Icon(Icons.wb_sunny, color: skyYellow, size: 55),
                Text('24°', style: TextStyle(color: skyWhite, fontSize: 48)),
                Text('Sunny', style: TextStyle(color: skyMuted, fontSize: 15)),
              ],
            ),
          ),
          const SizedBox(height: 15),
          skyPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                skyTitle('Explore Weather', size: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.search, color: skyWhite),
                  title: const Text(
                    'Search City',
                    style: TextStyle(color: skyWhite),
                  ),
                  onTap: () => openSkyScreen(context, const SearchCityScreen()),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.air, color: skyWhite),
                  title: const Text(
                    'Air Quality Index',
                    style: TextStyle(color: skyWhite),
                  ),
                  onTap: () => openSkyScreen(context, const AirQualityScreen()),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.bookmark_border, color: skyWhite),
                  title: const Text(
                    'Saved Cities',
                    style: TextStyle(color: skyWhite),
                  ),
                  onTap: () =>
                      openSkyScreen(context, const SavedCitiesScreen()),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.info_outline, color: skyWhite),
                  title: const Text(
                    'About App',
                    style: TextStyle(color: skyWhite),
                  ),
                  onTap: () => openSkyScreen(context, const AboutAppScreen()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
