import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/detect_service.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  String? _selectedFruit;
  final List<String> _fruits = ["Mangga", "Pepaya", "Pisang"];

  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;
  Map<String, dynamic>? _result;

  Future<void> _openCamera() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
        _result = null; // reset hasil lama
      });
    }
  }

  Future<void> _detectDisease() async {
    if (_imageFile == null || _selectedFruit == null) return;

    setState(() {
      _isLoading = true;
    });

    final detectService = DetectService();
    final userId = "dummyUser123"; // TODO: ambil dari auth

    final data = await detectService.detectDisease(
      fruit: _selectedFruit!,
      imageFile: _imageFile!,
      userId: userId,
    );

    setState(() {
      _isLoading = false;
      _result = data;
    });
  }

  Widget _buildResultCard() {
    if (_result == null) return const SizedBox();

    final result = _result!['result'] ?? {};
    final isSehat =
        result['Deteksi'] == null; // kalau tidak ada "Deteksi" berarti sehat

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: isSehat
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.check_circle, color: Colors.green, size: 28),
                      SizedBox(width: 8),
                      Text(
                        "Buah Sehat 🍃",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (result['Vitamin'] != null)
                    Text(
                      result['Vitamin'],
                      style: const TextStyle(fontSize: 16),
                    ),
                  const SizedBox(height: 8),
                  if (result['Manfaat'] != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Manfaat:",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ...(result['Manfaat'] as List)
                            .map(
                              (m) => Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 2,
                                ),
                                child: Text("• $m"),
                              ),
                            )
                            .toList(),
                      ],
                    ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.red,
                        size: 28,
                      ),
                      SizedBox(width: 8),
                      Text(
                        "Buah Terinfeksi ❗",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (result['Deteksi'] != null)
                    Text(
                      "Penyakit: ${result['Deteksi']}",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  if (result['Penyebab'] != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text("Penyebab: ${result['Penyebab']}"),
                    ),
                  if (result['Solusi'] != null)
                    Text("Solusi: ${result['Solusi']}"),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          children: [
            const Text(
              "Pilih jenis buah terlebih dahulu:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),

            // Dropdown Pilih Buah
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              value: _selectedFruit,
              hint: const Text("Pilih Buah"),
              items: _fruits.map((fruit) {
                return DropdownMenuItem(value: fruit, child: Text(fruit));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedFruit = value;
                });
              },
            ),

            const SizedBox(height: 30),

            // Tombol Kamera
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _selectedFruit == null ? null : _openCamera,
              icon: const Icon(Icons.camera_alt),
              label: const Text("Buka Kamera"),
            ),

            const SizedBox(height: 20),

            // Preview Gambar
            if (_imageFile != null) ...[
              const Text(
                "Preview Foto:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  _imageFile!,
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 20),

              // Tombol Deteksi
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange[700],
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _isLoading ? null : _detectDisease,
                icon: const Icon(Icons.science),
                label: _isLoading
                    ? const Text("Mendeteksi...")
                    : const Text("Deteksi Penyakit"),
              ),
            ],

            // Hasil Deteksi
            if (_result != null) _buildResultCard(),
          ],
        ),
      ),
    );
  }
}
