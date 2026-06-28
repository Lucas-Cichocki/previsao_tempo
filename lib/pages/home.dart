import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/weather_model.dart';
import '../repository/location_repository.dart';
import '../services/weather_service.dart';
import '../models/city_model.dart';
import '../services/city_service.dart';
import 'weather_page.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  WeatherModel? _weather;
  bool _loadingWeather = true;
  String? _errorWeather;

  
  final _formKey = GlobalKey<FormState>();
  List<CityModel> _cities = [];
  CityModel? _selectedCity;
  String _uf = '';
  bool _isLoadingCities = false;

  final List<String> estados = [
    'AC','AL','AP','AM','BA','CE','DF','ES','GO','MA',
    'MT','MS','MG','PA','PB','PR','PE','PI','RJ','RN',
    'RS','RO','RR','SC','SP','SE','TO',
  ];

  @override
  void initState() {
    super.initState();
    _loadCurrentWeather();
  }

  
  Future<void> _loadCurrentWeather() async {
    setState(() {
      _loadingWeather = true;
      _errorWeather = null;
    });

    try {
      
      Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );

      
      await LocationRepository.saveOrUpdate(pos.latitude, pos.longitude);

      
      final weather = await WeatherService.fetchByCoordinates(
        pos.latitude,
        pos.longitude,
        'Minha localização',
      );

      setState(() => _weather = weather);
    } catch (e) {
      
      debugPrint('Erro GPS: $e');
      try {
        final saved = await LocationRepository.getSavedLocation();
        if (saved != null) {
          final weather = await WeatherService.fetchByCoordinates(
            saved.latitude,
            saved.longitude,
            'Minha localização (cache)',
          );
          setState(() => _weather = weather);
        } else {
          setState(() => _errorWeather = 'Não foi possível obter a localização.');
        }
      } catch (e2) {
        setState(() => _errorWeather = 'Erro ao buscar clima: $e2');
      }
    } finally {
      setState(() => _loadingWeather = false);
    }
  }

  Future<void> _fetchCities(String uf) async {
    setState(() {
      _isLoadingCities = true;
      _cities = [];
      _selectedCity = null;
    });

    try {
      final cities = await CityService.fetchCityByState(uf);
      setState(() => _cities = cities);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro ao buscar cidades. Tente novamente.')),
        );
      }
    } finally {
      setState(() => _isLoadingCities = false);
    }
  }

  void _buscarCidade() {
    if (_formKey.currentState!.validate() && _selectedCity != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => WeatherPage(city: _selectedCity!),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A237E),
      appBar: AppBar(
        title: const Text('Previsão do Tempo', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF0D47A1),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadCurrentWeather,
            tooltip: 'Atualizar',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            
            _buildCurrentWeatherCard(),
            const SizedBox(height: 24),

            
            _buildSearchCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentWeatherCard() {
    return Card(
      color: const Color(0xFF1565C0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: _loadingWeather
            ? const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 12),
                    Text('Obtendo localização...', style: TextStyle(color: Colors.white70)),
                  ],
                ),
              )
            : _errorWeather != null
                ? Column(
                    children: [
                      const Icon(Icons.location_off, color: Colors.white54, size: 48),
                      const SizedBox(height: 8),
                      Text(_errorWeather!, style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center),
                      TextButton(
                        onPressed: _loadCurrentWeather,
                        child: const Text('Tentar novamente', style: TextStyle(color: Colors.lightBlueAccent)),
                      ),
                    ],
                  )
                : _weather != null
                    ? _buildWeatherInfo(_weather!)
                    : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildWeatherInfo(WeatherModel w) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          w.cityName,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        const SizedBox(height: 8),
        const Icon(Icons.wb_sunny, color: Colors.amber, size: 60),
        const SizedBox(height: 8),
        Text(
          '${w.temperature.toStringAsFixed(1)}°C',
          style: const TextStyle(color: Colors.white, fontSize: 52, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _infoTile(Icons.arrow_downward, '${w.tempMin.toStringAsFixed(1)}°C', 'Mínima'),
            _infoTile(Icons.arrow_upward, '${w.tempMax.toStringAsFixed(1)}°C', 'Máxima'),
            _infoTile(Icons.air, '${w.windSpeed.toStringAsFixed(1)} km/h', 'Vento'),
            _infoTile(Icons.water_drop, '${w.humidity}%', 'Umidade'),
          ],
        ),
      ],
    );
  }

  Widget _infoTile(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.lightBlueAccent, size: 22),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
      ],
    );
  }

  Widget _buildSearchCard() {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Buscar cidade',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1)),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Estado (UF)',
                  border: OutlineInputBorder(),
                ),
                items: estados.map((uf) => DropdownMenuItem(value: uf, child: Text(uf))).toList(),
                onChanged: (uf) {
                  if (uf == null) return;
                  setState(() => _uf = uf);
                  _fetchCities(uf);
                },
                validator: (v) => v == null ? 'Selecione um estado' : null,
              ),
              const SizedBox(height: 12),
              _isLoadingCities
                  ? const Center(child: CircularProgressIndicator())
                  : Autocomplete<CityModel>(
                      displayStringForOption: (city) => city.nome ?? '',
                      optionsBuilder: (tv) {
                        if (tv.text.isEmpty) return _cities;
                        return _cities.where(
                          (c) => (c.nome ?? '').toLowerCase().contains(tv.text.toLowerCase()),
                        );
                      },
                      onSelected: (city) => setState(() => _selectedCity = city),
                      fieldViewBuilder: (ctx, ctrl, focus, onSubmit) => TextFormField(
                        controller: ctrl,
                        focusNode: focus,
                        decoration: InputDecoration(
                          labelText: 'Cidade',
                          border: const OutlineInputBorder(),
                          hintText: _uf.isEmpty ? 'Selecione um estado primeiro' : 'Digite o nome da cidade',
                        ),
                        enabled: _cities.isNotEmpty,
                        validator: (_) => _selectedCity == null ? 'Selecione uma cidade' : null,
                      ),
                      optionsViewBuilder: (ctx, onSel, options) => Align(
                        alignment: Alignment.topLeft,
                        child: Material(
                          elevation: 4,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 200),
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: options.length,
                              itemBuilder: (_, i) {
                                final city = options.elementAt(i);
                                return ListTile(
                                  title: Text(city.nome ?? ''),
                                  onTap: () => onSel(city),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _isLoadingCities ? null : _buscarCidade,
                icon: const Icon(Icons.search),
                label: const Text('Ver previsão'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D47A1),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
