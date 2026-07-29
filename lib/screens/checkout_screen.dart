import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../services/api_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  
  String _selectedCourier = 'JNE';
  String _selectedServiceType = 'Reguler';
  double? _latitude;
  double? _longitude;
  String _gpsText = 'Lokasi GPS belum didapatkan';
  bool _isLocating = false;
  
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isSubmitting = false;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    // Pre-populate name from active user session if exists
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    _nameController.text = authProvider.userName ?? '';
    _phoneController.text = '081234567890'; // default demo phone
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  /**
   * Request geolocation permission and read GPS coordinate sensors.
   */
  Future<void> _getCurrentLocation() async {
    setState(() => _isLocating = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showGpsDisabledDialog();
        throw 'Layanan lokasi dinonaktifkan di perangkat Anda.';
      }
      
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showPermissionDeniedDialog();
          throw 'Izin lokasi ditolak oleh pengguna.';
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        _showPermissionDeniedDialog();
        throw 'Izin lokasi ditolak secara permanen.';
      }
      
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _gpsText = 'Lat: ${position.latitude.toStringAsFixed(6)}, Lng: ${position.longitude.toStringAsFixed(6)}';
      });
      
      // Move map view to the newly acquired coordinates
      _mapController.move(LatLng(position.latitude, position.longitude), 15.0);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Koordinat GPS berhasil diambil!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      // Fallback coordinate: BNSP Center, Jakarta
      setState(() {
        _latitude = -6.244512;
        _longitude = 106.845511;
        _gpsText = 'Lat: -6.244512, Lng: 106.845511 (GPS Mockup)';
      });
      
      // Move map to mockup coordinates
      _mapController.move(LatLng(-6.244512, 106.845511), 15.0);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membaca GPS ($e). Menggunakan mockup koordinat.'),
          backgroundColor: Colors.amber,
        ),
      );
    } finally {
      setState(() => _isLocating = false);
    }
  }

  /**
   * Popup dialog when GPS (Location Service) is turned off.
   */
  void _showGpsDisabledDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Row(
          children: [
            Icon(Icons.location_off, color: Colors.amber),
            SizedBox(width: 8),
            Text('GPS Belum Aktif', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Text(
          'Layanan lokasi (GPS) di HP Anda belum aktif. Harap nyalakan GPS Anda terlebih dahulu untuk mendeteksi koordinat pengiriman.',
          style: TextStyle(color: Color(0xFF94A3B8)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.redAccent)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Geolocator.openLocationSettings(); // Opens device location settings
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1)),
            child: const Text('Nyalakan GPS', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  /**
   * Popup dialog when App Location Permission is denied.
   */
  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Row(
          children: [
            Icon(Icons.security, color: Colors.amber),
            SizedBox(width: 8),
            Text('Izin GPS Ditolak', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Text(
          'Aplikasi memerlukan izin akses lokasi untuk mendeteksi koordinat pengiriman Anda secara otomatis. Harap aktifkan izin lokasi di pengaturan aplikasi.',
          style: TextStyle(color: Color(0xFF94A3B8)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.redAccent)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Geolocator.openAppSettings(); // Opens App system settings
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1)),
            child: const Text('Buka Pengaturan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  /**
   * Pick image file from user gallery.
   */
  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1000,
        maxHeight: 1000,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil gambar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /**
   * Submit transaction order to server.
   */
  Future<void> _submitOrder() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap unggah bukti pembayaran terlebih dahulu!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    
    // Compile items list to JSON map structure
    final List<Map<String, dynamic>> itemsJson = cartProvider.items.values
        .map((item) => item.toJson())
        .toList();

    final response = await ApiService.submitTransaction(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      courier: '$_selectedCourier - $_selectedServiceType',
      latitude: _latitude,
      longitude: _longitude,
      totalPrice: cartProvider.totalAmount,
      userId: authProvider.userId,
      receiptFile: _imageFile!,
      items: itemsJson,
    );

    setState(() => _isSubmitting = false);

    if (mounted) {
      if (response['status'] == 'success') {
        // Clear cart
        cartProvider.clearCart();
        // Refresh orders lists
        authProvider.fetchTransactions();
        
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF1E293B),
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8),
                Text('Pesanan Berhasil', style: TextStyle(color: Colors.white)),
              ],
            ),
            content: const Text(
              'Pesanan Anda berhasil dibuat dan bukti transfer telah dikirim. Menunggu persetujuan dari admin.',
              style: TextStyle(color: Color(0xFF94A3B8)),
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx); // Close dialog
                  Navigator.pop(context); // Pop checkout screen
                  Navigator.pop(context); // Pop cart screen
                  Navigator.pushNamed(context, '/orders'); // Redirect to orders history
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1)),
                child: const Text('Lihat Riwayat Pesanan', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? 'Gagal membuat pesanan'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout Pembelian'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order Summary Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TOTAL PEMBAYARAN',
                      style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8), fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Rp ${cartProvider.totalAmount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
                      style: const TextStyle(fontSize: 24, color: Colors.green, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    const Divider(color: Color(0xFF334155)),
                    const SizedBox(height: 6),
                    const Text(
                      'Silakan transfer ke nomor rekening berikut:',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Bank BCA - 8021876251 a.n SoleSteps Indonesia',
                      style: TextStyle(color: Color(0xFF818CF8), fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              const Text(
                'Informasi Pengiriman',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 16),
              
              // Receiver Name Input
              TextFormField(
                controller: _nameController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Nama Penerima *',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                validator: (value) => value == null || value.isEmpty ? 'Nama penerima wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              // Receiver Phone Input
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Nomor Telepon *',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                validator: (value) => value == null || value.isEmpty ? 'Nomor telepon wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              // Shipping Address Input
              TextFormField(
                controller: _addressController,
                maxLines: 3,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Alamat Lengkap Rumah *',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                validator: (value) => value == null || value.isEmpty ? 'Alamat lengkap wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              // Courier Select Dropdown
              DropdownButtonFormField<String>(
                value: _selectedCourier,
                style: const TextStyle(color: Colors.white),
                dropdownColor: const Color(0xFF1E293B),
                decoration: InputDecoration(
                  labelText: 'Pilih Kurir Pengiriman',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                items: ['JNE', 'J&T', 'Pos Indonesia']
                    .map((courier) => DropdownMenuItem(
                          value: courier,
                          child: Text(courier),
                        ))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCourier = val);
                },
              ),
              const SizedBox(height: 16),

              // Service Type Select Dropdown
              DropdownButtonFormField<String>(
                value: _selectedServiceType,
                style: const TextStyle(color: Colors.white),
                dropdownColor: const Color(0xFF1E293B),
                decoration: InputDecoration(
                  labelText: 'Pilih Layanan Pengiriman',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                items: ['Reguler', 'Express', 'Same Day']
                    .map((service) => DropdownMenuItem(
                          value: service,
                          child: Text(service),
                        ))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedServiceType = val);
                },
              ),
              const SizedBox(height: 24),

              // GPS Locator Section
              const Text(
                'Sensor Lokasi (GPS)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _gpsText,
                      style: TextStyle(
                        color: _latitude != null ? Colors.green : const Color(0xFF94A3B8),
                        fontSize: 13,
                        fontWeight: _latitude != null ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _isLocating ? null : _getCurrentLocation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E293B),
                      foregroundColor: const Color(0xFF6366F1),
                      side: const BorderSide(color: Color(0xFF6366F1)),
                    ),
                    icon: _isLocating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Color(0xFF6366F1))),
                          )
                        : const Icon(Icons.gps_fixed),
                    label: Text(_isLocating ? 'Mencari...' : 'Ambil GPS'),
                  )
                ],
              ),
              const SizedBox(height: 12),
              
              // Interactive Map View Container
              if (_latitude != null && _longitude != null) ...[
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: LatLng(_latitude!, _longitude!),
                        initialZoom: 15.0,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.sepatu.neakers',
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: LatLng(_latitude!, _longitude!),
                              width: 50,
                              height: 50,
                              child: const Icon(
                                Icons.location_on,
                                color: Colors.redAccent,
                                size: 36,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 16),

              // Payment Uploader section
              const Text(
                'Bukti Pembayaran *',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 12),
              
              if (_imageFile != null) ...[
                // Image preview box
                Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF334155)),
                    image: DecorationImage(
                      image: FileImage(_imageFile!),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              
              OutlinedButton.icon(
                onPressed: _pickImage,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF334155)),
                  minimumSize: const Size(double.infinity, 48),
                ),
                icon: const Icon(Icons.cloud_upload_outlined),
                label: Text(_imageFile != null ? 'Ganti Bukti Pembayaran' : 'Unggah Bukti Pembayaran (Galeri)'),
              ),
              
              const SizedBox(height: 36),

              // Final Submit Order Button
              _isSubmitting
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _submitOrder,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Kirim Bukti & Buat Pesanan',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
