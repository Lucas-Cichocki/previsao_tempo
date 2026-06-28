import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:previsao_tempo/pages/home.dart';
import 'package:previsao_tempo/repository/location_repository.dart';

class Splash extends StatefulWidget {
  const Splash({Key? key}) : super(key: key);

  @override
  _SplashState createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final pos = await _getPermissionForLocation();
      debugPrint('Lat: ${pos.latitude} | Lon: ${pos.longitude}');

      
      await LocationRepository.saveOrUpdate(pos.latitude, pos.longitude);
    } catch (e) {
      debugPrint('Erro ao obter localização no splash: $e');
    }

    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Home()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1A237E), Color(0xFF0D47A1)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/images/meteorologia.jpg', height: 75),
                SizedBox(height: 16),
                Text(
                  'App do Tempo',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<Position> _getPermissionForLocation() async {
    const msgErro = 'Serviço de localização desabilitado.';
    const msgFatal = 'Permissão de localização negada permanentemente.';

    final isEnabled = await Geolocator.isLocationServiceEnabled();
    if (!isEnabled) return Future.error(msgErro);

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return Future.error(msgErro);
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(msgFatal);
    }

    return await Geolocator.getCurrentPosition();
  }
}
