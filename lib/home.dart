import 'package:flutter/material.dart';
import 'package:previsao_tempo/models/city_model.dart';
import 'package:previsao_tempo/services/city_service.dart';
 
class Home extends StatefulWidget {
  const Home({super.key});
 
  @override
  State<Home> createState() => _HomeState();
}
 
class _HomeState extends State<Home> {
  final _formKey = GlobalKey<FormState>();
  List<CityModel> _cities = [];
  CityModel? _selectedCity;
  String _uf = "";
  bool _isLoading = false;
 
  final List<String> estados = [
    'AC',
    'AL',
    'AP',
    'AM',
    'BA',
    'CE',
    'DF',
    'ES',
    'GO',
    'MA',
    'MT',
    'MS',
    'MG',
    'PA',
    'PB',
    'PR',
    'PE',
    'PI',
    'RJ',
    'RN',
    'RS',
    'RO',
    'RR',
    'SC',
    'SP',
    'SE',
    'TO',
  ];
 
  Future<void> _fetchCities(String uf) async {
    setState(() {
      _isLoading = true;
      _cities = [];
      _selectedCity = null;
    });
 
    try {
      final cities = await CityService.fetchCityByState(uf);
      setState(() {
        _cities = cities;
      });
    } catch (e) {
      debugPrint('Erro ao buscar cidades: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erro ao buscar cidades. Tente novamente.'),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ListView(
            children: [
              
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: "UF",
                  border: OutlineInputBorder(),
                ),
                items: estados
                    .map((uf) => DropdownMenuItem(value: uf, child: Text(uf)))
                    .toList(),
                onChanged: (uf) {
                  if (uf == null) return;
                  setState(() => _uf = uf);
                  _fetchCities(uf);
                },
              ),
              const SizedBox(height: 12),
 
              Autocomplete<CityModel>(
                displayStringForOption: (city) => city.nome ?? '',
                optionsBuilder: (TextEditingValue textEditingValue) {
                  if (textEditingValue.text.isEmpty) return _cities;
                  return _cities.where(
                    (city) => (city.nome ?? '').toLowerCase().contains(
                      textEditingValue.text.toLowerCase(),
                    ),
                  );
                },
                onSelected: (city) => setState(() => _selectedCity = city),
 
                
                fieldViewBuilder:
                    (context, controller, focusNode, onSubmitted) {
                      return TextFormField(
                        controller: controller,
                        focusNode: focusNode,
                        decoration: InputDecoration(
                          labelText: "Cidade",
                          border: const OutlineInputBorder(), 
                          hintText: _uf.isEmpty
                              ? "Selecione um estado primeiro"
                              : "Selecione uma cidade",
                        ),
                        enabled: _cities
                            .isNotEmpty, 
                        validator: (_) {
                          if (_selectedCity == null)
                            return "Selecione uma cidade";
                          return null;
                        },
                      );
                    },
 
                
                optionsViewBuilder: (context, onSelected, options) {
                  return Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      elevation: 4,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 200),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: options.length,
                          itemBuilder: (context, index) {
                            final city = options.elementAt(index);
                            return ListTile(
                              title: Text(city.nome ?? ''),
                              onTap: () => onSelected(city),
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _buscar,
                child: const Text("Buscar"),
              ),
            ],
          ),
        ),
      ),
    );
  }
 
  void _buscar() {
    if (_formKey.currentState!.validate()) {
      debugPrint('UF: $_uf | Cidade: ${_selectedCity?.nome}');
    }
  }
}
 