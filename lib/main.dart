import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  _setupAndroidAutoChannel();
  runApp(const CocheApp());
}

class CocheApp extends StatelessWidget {
  const CocheApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mantenimiento de Coche',
      theme: ThemeData(
        primarySwatch: const MaterialColor(
          0xFF504848, // Valor de Color.fromARGB(255, 80, 72, 72)
          <int, Color>{
            50: Color(0xFF504848),
            100: Color(0xFF504848),
            200: Color(0xFF504848),
            300: Color(0xFF504848),
            400: Color(0xFF504848),
            500: Color(0xFF504848),
            600: Color(0xFF504848),
            700: Color(0xFF504848),
            800: Color(0xFF504848),
            900: Color(0xFF504848),
          },
        ),
        scaffoldBackgroundColor: const Color(0xFFF3F4F6),
      ),
      home: const MaintenanceScreen(),
    );
  }
}

void _setupAndroidAutoChannel() {
  const channel = MethodChannel('com.example.coche/maintenance');

  channel.setMethodCallHandler((call) async {
    if (call.method == 'getMaintenanceHistory') {
      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) {
          // Es importante manejar el caso donde el usuario no está autenticado.
          // Android Auto podría iniciarse antes que la UI de Flutter.
          await FirebaseAuth.instance.signInAnonymously();
        }

        final snapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(FirebaseAuth.instance.currentUser!.uid)
            .collection('car_maintenance')
            .orderBy('createdAt', descending: true)
            .get();

        final records = snapshot.docs.map((doc) => doc.data()).toList();
        return records; // Devuelve la lista de registros
      } catch (e) {
        // Devuelve un error que puede ser manejado en el lado nativo.
        throw PlatformException(code: 'FIRESTORE_ERROR', message: e.toString());
      }
    }
  });
}

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController();
  final _mileageController = TextEditingController();
  final _costController = TextEditingController();
  final _notesController = TextEditingController();
  String _selectedType = 'Cambio de Aceite';
  bool _isLoading = false;

  final List<String> _serviceTypes = [
    'Cambio de Aceite',
    'Revisión General',
    'Frenos',
    'Neumáticos',
    'ITV',
    'Otros'
  ];

  @override
  void initState() {
    super.initState();
    _dateController.text = DateTime.now().toIso8601String().split('T')[0];
  }

  Future<void> _addMaintenance() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        await FirebaseAuth.instance.signInAnonymously();
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .collection('car_maintenance')
          .add({
        'date': _dateController.text,
        'mileage': double.parse(_mileageController.text),
        'type': _selectedType,
        'cost': double.parse(_costController.text),
        'notes': _notesController.text,
        'createdAt': FieldValue.serverTimestamp(),
      });

      _formKey.currentState!.reset();
      _dateController.text = DateTime.now().toIso8601String().split('T')[0];
      _mileageController.clear();
      _costController.clear();
      _notesController.clear();
      _selectedType = 'Cambio de Aceite';

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registro guardado correctamente')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🚗 Mantenimiento de Coche'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Formulario
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Añadir Nuevo Registro',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Fecha
                      TextFormField(
                        controller: _dateController,
                        decoration: const InputDecoration(
                          labelText: 'Fecha',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor ingresa la fecha';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Kilometraje
                      TextFormField(
                        controller: _mileageController,
                        decoration: const InputDecoration(
                          labelText: 'Kilometraje (km)',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor ingresa el kilometraje';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Tipo de servicio
                      DropdownButtonFormField<String>(
                        value: _selectedType,
                        decoration: const InputDecoration(
                          labelText: 'Tipo de Servicio',
                          border: OutlineInputBorder(),
                        ),
                        items: _serviceTypes.map((String type) {
                          return DropdownMenuItem<String>(
                            value: type,
                            child: Text(type),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedType = newValue!;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Costo
                      TextFormField(
                        controller: _costController,
                        decoration: const InputDecoration(
                          labelText: 'Costo (€)',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor ingresa el costo';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Notas
                      TextFormField(
                        controller: _notesController,
                        decoration: const InputDecoration(
                          labelText: 'Notas',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),
                      
                      // Botón guardar
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _addMaintenance,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text('Guardar Registro'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Lista de registros
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Historial de Mantenimiento',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseAuth.instance.currentUser != null
                          ? FirebaseFirestore.instance
                              .collection('users')
                              .doc(FirebaseAuth.instance.currentUser!.uid)
                              .collection('car_maintenance')
                              .orderBy('createdAt', descending: true)
                              .snapshots()
                          : null,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Text('Error al cargar registros');
                        }
                        
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Center(
                            child: Text(
                              'No hay registros aún.',
                              style: TextStyle(
                                fontStyle: FontStyle.italic,
                                color: Colors.grey,
                              ),
                            ),
                          );
                        }
                        
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: snapshot.data!.docs.length,
                          itemBuilder: (context, index) {
                            final doc = snapshot.data!.docs[index];
                            final data = doc.data() as Map<String, dynamic>;
                            
                            return ListTile(
                              title: Text(data['type'] ?? ''),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Fecha: ${data['date'] ?? ''}'),
                                  Text('Kilometraje: ${data['mileage']?.toString() ?? ''} km'),
                                  Text('Costo: €${data['cost']?.toString() ?? ''}'),
                                  if (data['notes']?.isNotEmpty == true)
                                    Text('Notas: ${data['notes']}'),
                                ],
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteRecord(doc.id),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteRecord(String recordId) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .collection('car_maintenance')
          .doc(recordId)
          .delete();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registro eliminado')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al eliminar: $e')),
      );
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _mileageController.dispose();
    _costController.dispose();
    _notesController.dispose();
    super.dispose();
  }
} 