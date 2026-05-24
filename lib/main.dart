import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MapaPage(),
    );
  }
}

class MapaPage extends StatefulWidget {
  const MapaPage({super.key});

  @override
  State<MapaPage> createState() => _MapaPageState();
}

class _MapaPageState extends State<MapaPage> {
  GoogleMapController? mapController;

  LatLng _posicaoInicial = const LatLng(0, 0);

  bool carregando = true;

  @override
  void initState() {
    super.initState();
    _obterLocalizacao();
  }

  Future<void> _obterLocalizacao() async {

    bool servicoHabilitado;
    LocationPermission permissao;

    // Verifica se GPS está ligado
    servicoHabilitado = await Geolocator.isLocationServiceEnabled();

    if (!servicoHabilitado) {
      return;
    }

    // Verifica permissões
    permissao = await Geolocator.checkPermission();

    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();

      if (permissao == LocationPermission.denied) {
        return;
      }
    }

    if (permissao == LocationPermission.deniedForever) {
      return;
    }

    // Obtém posição atual
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      _posicaoInicial = LatLng(
        position.latitude,
        position.longitude,
      );

      carregando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minha Localização'),
      ),
      body: carregando
          ? const Center(child: CircularProgressIndicator())
          : GoogleMap(
        initialCameraPosition: CameraPosition(
          target: _posicaoInicial,
          zoom: 15,
        ),

        myLocationEnabled: true,

        onMapCreated: (GoogleMapController controller) {
          mapController = controller;
        },

        markers: {
          Marker(
            markerId: const MarkerId('minhaPosicao'),
            position: _posicaoInicial,
            infoWindow: const InfoWindow(
              title: 'Estou aqui',
            ),
          ),
        },
      ),
    );
  }
}
