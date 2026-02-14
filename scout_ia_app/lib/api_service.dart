import 'package:http/http.dart' as http;

class ApiService {
  Future<void> fetchExample() async {
    try {
      final response = await http.get(
        Uri.parse('https://jsonplaceholder.typicode.com/todos/1'),
      );

      if (response.statusCode == 200) {
        print('¡Éxito! Datos recibidos:');
        print(response.body);
      } else {
        print('Error en la petición: ${response.statusCode}');
      }
    } catch (e) {
      print('Excepción al hacer la petición: $e');
    }
  }
}
