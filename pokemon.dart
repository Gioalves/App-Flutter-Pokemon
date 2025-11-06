import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

Future<List<Album>> fetchAlbum() async {
  
  final response = await http
      .get(Uri.parse('https://pokeapi.co/api/v2/pokemon/?offset=0&limit=100.json'));

  if (response.statusCode == 200) {
    Map<String, dynamic> data = json.decode(response.body);
    List<dynamic> results = data['results'];
    return results.map((i) => Album.fromJson(i)).toList();
  } else {
    throw Exception('Failed to load album');
  }
}


class Album {
  final int id;
  final String name;
  final String url;

  Album({
    required this.id,
    required this.name,
    required this.url,
  });

  
  factory Album.fromJson(Map<String, dynamic> json) {
    final String url = json['url'];
    final List<String> parts = url.split('/');
    final int id = int.parse(parts[parts.length - 2]);

    return Album(
      id: id,
      name: json['name'],
      url: url,
    );
  }
}

void main() => runApp(MyApp());

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Future<List<Album>> futureAlbum;

  @override
  void initState() {
    super.initState();
    futureAlbum = fetchAlbum();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Exemplo API',
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Pokemon'),
        ),
        body: Center(
          child: FutureBuilder<List<Album>>(
            future: futureAlbum,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const CircularProgressIndicator();
              } else if (snapshot.hasError) {
                return Text('Erro: ${snapshot.error}');
              } else if (snapshot.hasData) {
                return ListView.builder(
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final item = snapshot.data![index];
                    return ListTile(
                      title: Text("ID ${item.id}"),
                      subtitle: Text(item.name),
                    );
                  },
                );
              } else {
                return const Text('Nenhum dado encontrado');
              }
            },
          ),
        ),
      ),
    );
  }
}
