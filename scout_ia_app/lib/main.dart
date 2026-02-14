// ============================================================
//  Scout IA - Chat completo y corregido
//  Copia TODO este archivo en tu lib/main.dart
// ============================================================

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const ScoutIAApp());
}

// ── CONFIGURACIÓN DE IP (REVISA ESTO SI NO CONECTA) ──────────
// Si usas EMULADOR Android: usa 'http://10.0.2.2:5000'
// Si usas CELULAR real: usa la IP de tu PC (ej: 'http://192.168.1.5:5000')
// Asegúrate de que el puerto sea el mismo que en Python (5000)
const String URL_SERVIDOR = 'http://192.168.2.20:5000';
// ─────────────────────────────────────────────────────────────

class ScoutIAApp extends StatelessWidget {
  const ScoutIAApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Scout IA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6C63FF)),
        useMaterial3: true,
      ),
      home: const PantallaChat(),
    );
  }
}

// ── Modelo de mensaje ─────────────────────────────────────────
class Mensaje {
  final String texto;
  final bool esUsuario;
  Mensaje({required this.texto, required this.esUsuario});
}

// ── Pantalla principal del chat ───────────────────────────────
class PantallaChat extends StatefulWidget {
  const PantallaChat({super.key});

  @override
  State<PantallaChat> createState() => _PantallaChatState();
}

class _PantallaChatState extends State<PantallaChat> {
  final TextEditingController _texto = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final List<Mensaje> _mensajes = [];
  bool _cargando = false;

  @override
  void initState() {
    super.initState();
    // Mensaje de bienvenida
    _mensajes.add(
      Mensaje(
        texto: '¡Hola! Soy Scout 🗺️ ¿En qué te puedo ayudar hoy?',
        esUsuario: false,
      ),
    );
  }

  // ── FUNCIÓN CORREGIDA PARA ENVIAR AL SERVIDOR ──
  Future<void> _enviar() async {
    final textoUsuario = _texto.text.trim();
    if (textoUsuario.isEmpty || _cargando) return;

    _texto.clear();

    setState(() {
      _mensajes.add(Mensaje(texto: textoUsuario, esUsuario: true));
      _cargando = true;
    });

    _irAbajo();

    try {
      // 1. Enviamos la petición POST
      final respuesta = await http
          .post(
            Uri.parse('$URL_SERVIDOR/analizar-texto'),
            headers: {'Content-Type': 'application/json'},
            // AQUI ESTABA EL ERROR: Python espera "texto", no "mensaje"
            body: jsonEncode({'texto': textoUsuario}),
          )
          .timeout(const Duration(seconds: 30));

      // 2. Decodificamos la respuesta (para aceptar tildes y ñ)
      final datos = jsonDecode(utf8.decode(respuesta.bodyBytes));

      setState(() {
        _cargando = false;

        if (respuesta.statusCode == 200) {
          // ÉXITO: Python respondió {"respuesta": "..."}
          final textoIA = datos['respuesta'] ?? 'Sin respuesta';
          _mensajes.add(Mensaje(texto: textoIA, esUsuario: false));
        } else {
          // ERROR DEL SERVIDOR (ej: 400, 500)
          final errorMsg = datos['detail'] ?? 'Error desconocido';
          _mensajes.add(
            Mensaje(
              texto: '⚠️ Error del servidor: $errorMsg',
              esUsuario: false,
            ),
          );
        }
      });
    } catch (e) {
      // ERROR DE CONEXIÓN (Servidor apagado o IP incorrecta)
      setState(() {
        _cargando = false;
        _mensajes.add(
          Mensaje(
            texto:
                '❌ No pude conectar con el servidor.\n'
                'Verifica que la IP ($URL_SERVIDOR) sea correcta y el servidor Python esté corriendo.',
            esUsuario: false,
          ),
        );
      });
    }

    _irAbajo();
  }

  void _irAbajo() {
    Future.delayed(const Duration(milliseconds: 150), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ── Barra superior ──────────────────────────────────────
      appBar: AppBar(
        backgroundColor: const Color(0xFF6C63FF),
        title: const Row(
          children: [
            Text('🗺️', style: TextStyle(fontSize: 22)),
            SizedBox(width: 8),
            Text(
              'Scout IA',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),

      // ── Cuerpo: lista de mensajes + campo de texto ──────────
      body: Column(
        children: [
          // Lista de mensajes
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: _mensajes.length + (_cargando ? 1 : 0),
              itemBuilder: (context, index) {
                // Burbuja de "escribiendo..."
                if (_cargando && index == _mensajes.length) {
                  return _burbujaEscribiendo();
                }
                return _burbuja(_mensajes[index]);
              },
            ),
          ),

          // Campo para escribir
          _campoTexto(),
        ],
      ),
    );
  }

  // ── Burbuja de mensaje ────────────────────────────────────
  Widget _burbuja(Mensaje msg) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: msg.esUsuario
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Ícono de Scout (solo en mensajes de la IA)
          if (!msg.esUsuario) ...[
            const CircleAvatar(
              backgroundColor: Color(0xFF6C63FF),
              radius: 14,
              child: Text('🤖', style: TextStyle(fontSize: 14)),
            ),
            const SizedBox(width: 6),
          ],

          // La burbuja
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: msg.esUsuario ? const Color(0xFF6C63FF) : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(msg.esUsuario ? 16 : 4),
                  bottomRight: Radius.circular(msg.esUsuario ? 4 : 16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.07),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                msg.texto,
                style: TextStyle(
                  color: msg.esUsuario ? Colors.white : Colors.black87,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── "Scout está escribiendo..." ───────────────────────────
  Widget _burbujaEscribiendo() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xFF6C63FF),
            radius: 14,
            child: Text('🤖', style: TextStyle(fontSize: 14)),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.07),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Scout está pensando '),
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: const Color(0xFF6C63FF),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Campo de texto para escribir ──────────────────────────
  Widget _campoTexto() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      color: Colors.grey.shade100,
      child: Row(
        children: [
          // Campo de texto
          Expanded(
            child: TextField(
              controller: _texto,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Escríbele a Scout...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
              ),
              onSubmitted: (_) => _enviar(),
            ),
          ),
          const SizedBox(width: 8),

          // Botón enviar
          FloatingActionButton(
            onPressed: _cargando ? null : _enviar,
            mini: true,
            backgroundColor: _cargando ? Colors.grey : const Color(0xFF6C63FF),
            elevation: 2,
            child: Icon(
              _cargando ? Icons.hourglass_top : Icons.send,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
