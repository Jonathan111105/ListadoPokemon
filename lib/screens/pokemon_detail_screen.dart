import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:app_apipract01/models/pokemon.dart';

class PokemonDetailScreen extends StatefulWidget {
  // Ahora recibe la lista completa y el índice inicial.
  final List<PokemonListItem> pokemonList;
  final int initialIndex;

  const PokemonDetailScreen({
    super.key,
    required this.pokemonList,
    required this.initialIndex,
  });

  @override
  State<PokemonDetailScreen> createState() => _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends State<PokemonDetailScreen> {
  Pokemon? _pokemon;
  bool _isLoading = true;
  String? _error;
  late int _currentIndex; // Para rastrear el pokémon actual.

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex; // Inicializa el índice.
    _fetchPokemonDetails();
  }

  Future<void> _fetchPokemonDetails() async {
    // Resetea el estado para mostrar el spinner de carga.
    setState(() {
      _isLoading = true;
      _pokemon = null;
      _error = null;
    });

    try {
      // Obtiene la URL del pokémon actual usando el índice.
      final url = widget.pokemonList[_currentIndex].url;
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _pokemon = Pokemon.fromJson(data);
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Fallo al cargar los detalles del Pokémon';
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
  
  // --- NUEVAS FUNCIONES DE NAVEGACIÓN ---
  void _goToNextPokemon() {
    if (_currentIndex < widget.pokemonList.length - 1) {
      setState(() {
        _currentIndex++;
      });
      _fetchPokemonDetails();
    }
  }

  void _goToPreviousPokemon() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
      _fetchPokemonDetails();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_pokemon?.name.toUpperCase() ?? 'Cargando...'),
      ),
      body: _buildBody(),
      // --- NUEVOS BOTONES DE NAVEGACIÓN ---
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Botón para ir al Pokémon anterior.
          if (_currentIndex > 0) // Solo se muestra si no es el primero.
            FloatingActionButton(
              onPressed: _goToPreviousPokemon,
              heroTag: 'prev', // heroTag es necesario para múltiples FABs.
              child: const Icon(Icons.arrow_back),
            ),
          const SizedBox(width: 10),
          // Botón para ir al Pokémon siguiente.
          if (_currentIndex < widget.pokemonList.length - 1) // Solo se muestra si no es el último.
            FloatingActionButton(
              onPressed: _goToNextPokemon,
              heroTag: 'next',
              child: const Icon(Icons.arrow_forward),
            ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Text(_error!));
    }
    if (_pokemon == null) {
      return const Center(child: Text('No se encontró el Pokémon.'));
    }

    final pokemon = _pokemon!;
    final imageUrl = pokemon.sprites.other?.officialArtwork.frontDefault ?? 
                     pokemon.sprites.frontDefault;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (imageUrl != null)
              Image.network(
                imageUrl,
                height: 250,
                width: 250,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const SizedBox(
                    height: 250,
                    width: 250,
                    child: Center(child: CircularProgressIndicator()),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.error, size: 100, color: Colors.red);
                },
              ),
            const SizedBox(height: 20),
            Text(
              pokemon.name[0].toUpperCase() + pokemon.name.substring(1),
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            Text(
              '#${pokemon.id.toString().padLeft(3, '0')}',
              style: TextStyle(fontSize: 20, color: Colors.grey[600]),
            ),
             const SizedBox(height: 20),
            Text(
              'Altura: ${pokemon.height / 10} m',
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              'Peso: ${pokemon.weight / 10} kg',
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}

