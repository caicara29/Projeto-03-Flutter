import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pokémon Aleatório',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
        useMaterial3: true,
      ),
      home: const PokemonPage(),
    );
  }
}

class PokemonPage extends StatefulWidget {
  const PokemonPage({super.key});

  @override
  State<PokemonPage> createState() => _PokemonPageState();
}

class _PokemonPageState extends State<PokemonPage> {
  String? _nome;
  String? _imagemUrl;
  bool _carregando = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _buscarPokemonAleatorio();
  }

  Future<void> _buscarPokemonAleatorio() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      // sorteia ID de 1 a 151
      final id = Random().nextInt(151) + 1;

      final url = Uri.parse('https://pokeapi.co/api/v2/pokemon/$id');
      final resposta = await http.get(url);

      if (resposta.statusCode == 200) {
        final dados = jsonDecode(resposta.body);

        final nome = dados['name'] as String;
        final imagem = dados['sprites']['front_default'] as String?;

        if (!mounted) return;

        setState(() {
          _nome = nome;
          _imagemUrl = imagem;
          _carregando = false;
        });
      } else {
        if (!mounted) return;
        setState(() {
          _erro = 'Erro ao buscar Pokémon (código ${resposta.statusCode})';
          _carregando = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erro = 'Erro ao buscar Pokémon: $e';
        _carregando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokémon Aleatório'),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Trabalho 03 - Pesquisa Pokémon',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Estado de carregamento
              if (_carregando)
                const CircularProgressIndicator()
              // Estado de erro
              else if (_erro != null)
                Text(
                  _erro!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                )
              // Estado normal
              else ...[
                  if (_imagemUrl != null)
                    Image.network(
                      _imagemUrl!,
                      height: 160,
                      fit: BoxFit.contain,
                    ),
                  const SizedBox(height: 16),
                  if (_nome != null)
                    Text(
                      _nome!.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                ],

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _carregando ? null : _buscarPokemonAleatorio,
                  child: const Text(
                    'BUSCAR OUTRO POKÉMON',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
