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
    // NOTE: userId sebaiknya diambil dari login (shared preferences / provider)
    final userId = "dummyUser123";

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

            const SizedBox(height: 20),

            // Hasil Deteksi
            if (_result != null) ...[
              const Divider(thickness: 1),
              Text(
                "Hasil Deteksi: ${_result!['status']}",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              if (_result!['result'] != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_result!['result']['Deteksi'] != null)
                      Text("Penyakit: ${_result!['result']['Deteksi']}"),
                    if (_result!['result']['Penyebab'] != null)
                      Text("Penyebab: ${_result!['result']['Penyebab']}"),
                    if (_result!['result']['Solusi'] != null)
                      Text("Solusi: ${_result!['result']['Solusi']}"),
                    if (_result!['result']['Vitamin'] != null)
                      Text("Vitamin: ${_result!['result']['Vitamin']}"),
                    if (_result!['result']['Manfaat'] != null)
                      ...(_result!['result']['Manfaat'] as List)
                          .map((m) => Text("• $m"))
                          .toList(),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}
