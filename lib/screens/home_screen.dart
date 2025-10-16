import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Importa los modelos desde su ubicación correcta.
import 'package:app_apipract01/models/pokemon.dart';
// Importa la pantalla de detalles desde su ubicación correcta.
import 'package:app_apipract01/screens/pokemon_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<PokemonListItem> _pokemons = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchPokemons();
  }

  Future<void> _fetchPokemons() async {
    try {
      final response = await http.get(Uri.parse('https://pokeapi.co/api/v2/pokemon?limit=100'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final PokemonResponse pokemonResponse = PokemonResponse.fromJson(data);

        setState(() {
          _pokemons = pokemonResponse.results;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Fallo al cargar Pokémon: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error de red: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokédex'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Text(_error!));
    }
    return ListView.builder(
      itemCount: _pokemons.length,
      itemBuilder: (BuildContext context, int index) {
        final pokemon = _pokemons[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          elevation: 3,
          child: ListTile(
            leading: CircleAvatar(
              child: Text(pokemon.name.substring(0, 1).toUpperCase()),
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
            title: Text(
              pokemon.name[0].toUpperCase() + pokemon.name.substring(1),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              // --- CAMBIO CLAVE AQUÍ ---
              // Ahora pasamos la lista completa y el índice actual.
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PokemonDetailScreen(
                    pokemonList: _pokemons,
                    initialIndex: index,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

