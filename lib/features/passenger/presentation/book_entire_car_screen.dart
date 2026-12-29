import 'request_received_screen.dart';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/network/api_service.dart';
import '../../../core/services/storage_service.dart';
import 'package:latlong2/latlong.dart';
import 'map_selection_screen.dart';
import 'book_entire_car_success_screen.dart';

import '../../../core/providers/locale_provider.dart';

class BookEntireCarScreen extends StatefulWidget {
  const BookEntireCarScreen({super.key});

  @override
  State<BookEntireCarScreen> createState() => _BookEntireCarScreenState();
}

class _BookEntireCarScreenState extends State<BookEntireCarScreen> {
  String selectedOrigin = 'Kirkuk';
  String selectedDestination = 'Baghdad';
  String selectedCarType = 'Dodge Charger';
  String selectedDate = '14/2/2026';
  String selectedTime = '2:00 PM';
  String? _pickupPointName;
  double? _pickupLat;
  double? _pickupLng;
  String? _dropPointName;
  double? _dropLat;
  double? _dropLng;
  num _dynamicPrice = 75000;
  bool _isRouteActive = true;
  bool _isLoadingPrice = false;
  final TextEditingController _discountCtrl = TextEditingController();
  bool _hasDiscountCode = false;

  @override
  
  Future<void> _fetchRoutePrice() async {
    if (selectedOrigin.isEmpty || selectedDestination.isEmpty) return;
    setState(() => _isLoadingPrice = true);
    try {
      final api = Provider.of<ApiService>(context, listen: false);
      final res = await api.getRoutePricing('ENTIRE_CAR', origin: selectedOrigin, destination: selectedDestination);
      if (res.statusCode == 200 && res.data != null && res.data['routes'] != null) {
        final List routes = res.data['routes'];
        if (routes.isNotEmpty) {
          final matched = routes.first;
          if (mounted && matched['totalPrice'] != null) {
            setState(() {
              _dynamicPrice = matched['totalPrice'] as num;
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching entire car route price: ' + e.toString());
    } finally {
      if (mounted) setState(() => _isLoadingPrice = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchRoutePrice();
    _discountCtrl.addListener(() {
      setState(() => _hasDiscountCode = _discountCtrl.text.trim().isNotEmpty);
    });
  }

  @override
  void dispose() {
    _discountCtrl.dispose();
    super.dispose();
  }

  
  static const Map<String, String> _cityArabicMap = {
    'Kirkuk': 'كركوك',
    'Baghdad': 'بغداد',
    'Erbil': 'أربيل',
    'Basra': 'البصرة',
    'Najaf': 'النجف',
    'Karbala': 'كربلاء',
    'Mosul': 'الموصل',
    'Sulaymaniyah': 'السليمانية',
    'Duhok': 'دهوك',
    'Nasiriyah': 'الناصرية',
    'Amarah': 'العمارة',
    'Samawah': 'السماوة',
    'Hillah': 'الحلة',
    'Kut': 'الكوت',
    'Diwaniyah': 'الديوانية',
    'Ramadi': 'الرمادي',
    'Baqubah': 'بعقوبة',
    'Anbar': 'الأنبار',
    'Babel': 'بابل',
    'Babylon': 'بابل',
    'Wasit': 'واسط',
    'Saladin': 'صلاح الدين',
    'Diyala': 'ديالى',
    'Maysan': 'ميسان',
    'Muthanna': 'المثنى',
    'Qadisiyyah': 'القادسية',
    'Dhi Qar': 'ذي قار',
  };

  final List<String> cities = [
    'Kirkuk',
    'Baghdad',
    'Erbil',
    'Basra',
    'Najaf',
    'Karbala',
    'Mosul',
    'Sulaymaniyah',
    'Duhok',
    'Nasiriyah',
    'Amarah',
    'Samawah',
    'Hillah',
    'Kut',
    'Diwaniyah',
    'Ramadi',
    'Baqubah'
  ];
  final List<String> carTypes = ['Dodge Charger', 'Toyota Camry', 'Hyundai Sonata', 'Ford Taurus'];

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primaryOrange),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => selectedDate = "${picked.day}/${picked.month}/${picked.year}");
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primaryOrange),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => selectedTime = picked.format(context));
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = Provider.of<LocaleProvider>(context);
    final isArabic = locale.isArabic;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 10),
              // Header
              FadeInDown(
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black12),
                      ),
                      child: IconButton(
                        icon: Icon(isArabic ? Icons.arrow_forward : Icons.arrow_back, color: Colors.black),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          isArabic ? 'حجز سيارة كاملة' : 'Book the entire car',
                          style: TextStyle(
                            fontSize: 22, 
                            fontWeight: FontWeight.bold,
                            fontFamily: isArabic ? 'NotoKufiArabic' : null,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Date & Time
              FadeInUp(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.black.withOpacity(0.08)),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                  ),
                  child: Row(
                    children: [
                      Expanded(child: _buildDateTimeCard(isArabic ? 'اختر التاريخ' : 'Choose date', selectedDate, () => _selectDate(context), isArabic)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildDateTimeCard(isArabic ? 'اختر الوقت' : 'Choose time', selectedTime, () => _selectTime(context), isArabic)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Booking Details Container
              FadeInUp(
                delay: const Duration(milliseconds: 200),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: Colors.black.withOpacity(0.08)),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                  ),
                  child: Column(
                    children: [
                      // Stacked From / To Governorate Selector (RTL-safe)
                      Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.black.withOpacity(0.08)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.location_on, color: Color(0xFFFF6B00), size: 24),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            isArabic ? 'من (محافظة الانطلاق)' : 'From (Departure Governorate)',
                                            style: const TextStyle(fontSize: 12, color: Colors.black54),
                                          ),
                                          const SizedBox(height: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: Colors.black.withOpacity(0.08)),
                                            ),
                                            child: DropdownButtonHideUnderline(
                                              child: DropdownButton<String>(
                                                value: selectedOrigin,
                                                isExpanded: true,
                                                icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black87, size: 20),
                                                style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 15),
                                                onChanged: (val) {
                                                  if (val == null) return;
                                                  setState(() => selectedOrigin = val);
                                                  _fetchRoutePrice();
                                                },
                                                items: cities.map<DropdownMenuItem<String>>((String item) {
                                                  return DropdownMenuItem<String>(
                                                    value: item,
                                                    child: Text(
                                                      isArabic ? (_cityArabicMap[item] ?? item) : item,
                                                      style: TextStyle(fontSize: 15, color: Colors.black87, fontFamily: isArabic ? 'NotoKufiArabic' : null),
                                                    ),
                                                  );
                                                }).toList(),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.black.withOpacity(0.08)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.location_on, color: Color(0xFFE53935), size: 24),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            isArabic ? 'إلى (محافظة الوصول)' : 'To (Arrival Governorate)',
                                            style: const TextStyle(fontSize: 12, color: Colors.black54),
                                          ),
                                          const SizedBox(height: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: Colors.black.withOpacity(0.08)),
                                            ),
                                            child: DropdownButtonHideUnderline(
                                              child: DropdownButton<String>(
                                                value: selectedDestination,
                                                isExpanded: true,
                                                icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black87, size: 20),
                                                style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 15),
                                                onChanged: (val) {
                                                  if (val == null) return;
                                                  setState(() => selectedDestination = val);
                                                  _fetchRoutePrice();
                                                },
                                                items: cities.map<DropdownMenuItem<String>>((String item) {
                                                  return DropdownMenuItem<String>(
                                                    value: item,
                                                    child: Text(
                                                      isArabic ? (_cityArabicMap[item] ?? item) : item,
                                                      style: TextStyle(fontSize: 15, color: Colors.black87, fontFamily: isArabic ? 'NotoKufiArabic' : null),
                                                    ),
                                                  );
                                                }).toList(),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Positioned(
                            right: isArabic ? null : 14,
                            left: isArabic ? 14 : null,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  final tmp = selectedOrigin;
                                  selectedOrigin = selectedDestination;
                                  selectedDestination = tmp;
                                });
                                _fetchRoutePrice();
                              },
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: const Color(0xFFFF6B00).withOpacity(0.35)),
                                  boxShadow: [
                                    BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8),
                                  ],
                                ),
                                child: const Icon(Icons.swap_vert_rounded, color: Color(0xFFFF6B00), size: 22),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      // Info Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildInfoItem(Icons.airline_seat_recline_normal_rounded, '4', isArabic ? 'مقاعد' : 'Seats'),
                          _buildInfoItem(Icons.access_time, selectedTime, isArabic ? 'الوقت' : 'Time'),
                          _buildInfoItem(Icons.calendar_month, selectedDate, isArabic ? 'التاريخ' : 'Date'),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Price
                      Align(
                        alignment: isArabic ? Alignment.centerRight : Alignment.centerLeft,
                        child: _buildDetailItem(
                          isArabic ? 'السعر' : 'Price',
                          _isLoadingPrice
                              ? (isArabic ? '...' : '...')
                              : (isArabic ? '${_formatIqd(_dynamicPrice)} د.ع' : '${_formatIqd(_dynamicPrice)} IQD'),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Location Buttons
                      Row(
                        children: [
                          Expanded(
                            child: _buildSmallActionButton(
                              _pickupPointName != null
                                  ? '✓ $_pickupPointName'
                                  : (isArabic ? 'نقطة الانطلاق' : 'Choose starting point'),
                              () => _openMap(isPickup: true),
                              isArabic,
                              isSelected: _pickupPointName != null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildSmallActionButton(
                              _dropPointName != null
                                  ? '✓ $_dropPointName'
                                  : (isArabic ? 'نقطة الوصول' : 'Choose destination'),
                              () => _openMap(isPickup: false),
                              isArabic,
                              isSelected: _dropPointName != null,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),



              // Discount Code
              FadeInUp(
                delay: const Duration(milliseconds: 400),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 55,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: TextField(
                          controller: _discountCtrl,
                          decoration: InputDecoration(
                            hintText: isArabic ? 'كود الخصم' : 'Discount code',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _hasDiscountCode
                              ? AppColors.primaryDark
                              : AppColors.primaryOrange.withOpacity(0.7),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          elevation: 0,
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isArabic ? 'كود الخصم غير صالح' : 'Invalid discount code')));
                        },
                        child: Text(isArabic ? 'تطبيق' : 'Apply'),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Submit Button
              FadeInUp(
                delay: const Duration(milliseconds: 500),
                child: SizedBox(
                  width: double.infinity,
                  height: 65,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      elevation: 8,
                      shadowColor: Colors.black26,
                      side: const BorderSide(color: Colors.black12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                    ),
                    onPressed: _isSubmitting
                        ? null
                        : () => _submitBooking(),
                    child: _isSubmitting
                        ? const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.primaryOrange)))
                        : Text(
                            isArabic ? 'إرسال' : 'Submit',
                            style: TextStyle(
                              fontSize: 20, 
                              fontWeight: FontWeight.w900,
                              fontFamily: isArabic ? 'NotoKufiArabic' : null,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  static const Map<String, LatLng> _cityCoords = {
    'Kirkuk': LatLng(35.4681, 44.3922),
    'Baghdad': LatLng(33.3152, 44.3661),
    'Erbil': LatLng(36.1911, 44.0092),
    'Basra': LatLng(30.5085, 47.7804),
    'Najaf': LatLng(31.9985, 44.3398),
    'Karbala': LatLng(32.6160, 44.0249),
    'Mosul': LatLng(36.3489, 43.1577),
    'Sulaymaniyah': LatLng(35.5613, 45.4309),
    'Duhok': LatLng(36.8669, 42.9503),
    'Nasiriyah': LatLng(31.0439, 46.2573),
    'Amarah': LatLng(31.8356, 47.1448),
    'Samawah': LatLng(31.3320, 45.2944),
    'Hillah': LatLng(32.4637, 44.4196),
    'Kut': LatLng(32.5128, 45.8182),
    'Diwaniyah': LatLng(31.9879, 44.9255),
    'Ramadi': LatLng(33.4258, 43.2992),
    'Baqubah': LatLng(33.7481, 44.6056),
  };

  Future<void> _openMap({required bool isPickup}) async {
    final LatLng initialPos = isPickup
        ? ((_pickupLat != null && _pickupLng != null)
            ? LatLng(_pickupLat!, _pickupLng!)
            : (_cityCoords[selectedOrigin] ?? const LatLng(35.4681, 44.3922)))
        : ((_dropLat != null && _dropLng != null)
            ? LatLng(_dropLat!, _dropLng!)
            : (_cityCoords[selectedDestination] ?? const LatLng(33.3152, 44.3661)));

    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => MapSelectionScreen(
          initialPosition: initialPos,
          title: isPickup ? 'Choose starting point' : 'Choose destination',
        ),
      ),
    );

    if (result != null && mounted) {
      final name = (result['name'] ?? result['address'] ?? '').toString().trim();
      final lat = (result['lat'] as num?)?.toDouble();
      final lng = (result['lng'] as num?)?.toDouble();
      setState(() {
        if (isPickup) {
          _pickupPointName = name.isNotEmpty ? name : selectedOrigin;
          _pickupLat = lat;
          _pickupLng = lng;
        } else {
          _dropPointName = name.isNotEmpty ? name : selectedDestination;
          _dropLat = lat;
          _dropLng = lng;
        }
      });
    }
  }

  bool _isSubmitting = false;

  Future<void> _submitBooking() async {
    setState(() => _isSubmitting = true);
    final locale = Provider.of<LocaleProvider>(context, listen: false);
    final isArabic = locale.isArabic;

    try {
      final storage = Provider.of<StorageService>(context, listen: false);
      final api = Provider.of<ApiService>(context, listen: false);
      final token = await storage.getToken();

      final String resolvedPickup = (_pickupPointName != null && _pickupPointName!.isNotEmpty)
          ? '$selectedOrigin — $_pickupPointName'
          : selectedOrigin;
      final String resolvedDrop = (_dropPointName != null && _dropPointName!.isNotEmpty)
          ? '$selectedDestination — $_dropPointName'
          : selectedDestination;

      final res = await api.dio.post(
        '/bookings/create',
        data: {
          'type': 'PRIVATE_CAR',
          'pickupName': resolvedPickup,
          'dropName': resolvedDrop,
          if (_pickupLat != null) 'pickupLat': _pickupLat,
          if (_pickupLng != null) 'pickupLng': _pickupLng,
          if (_dropLat != null) 'dropLat': _dropLat,
          if (_dropLng != null) 'dropLng': _dropLng,
          'totalPrice': _dynamicPrice,
          'carType': selectedCarType,
          'date': selectedDate,
          'time': selectedTime,
        },
        options: token != null && token.isNotEmpty ? Options(headers: {'Authorization': 'Bearer $token'}) : null,
      );

      if (mounted) {
        setState(() => _isSubmitting = false);
        if (res.statusCode == 200 || res.statusCode == 201) {
          _showSuccess();
        } else {
          final msg = res.data?['error'] ?? (isArabic ? 'حدث خطأ أثناء إتمام الحجز' : 'Failed to create booking');
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg.toString())));
        }
      }
    } catch (e) {
      debugPrint('Book entire car dispatch note: $e');
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic ? 'تعذر إرسال الحجز، يرجى التحقق من الاتصال والمحاولة ثانية' : 'Could not complete booking, please try again.',
            ),
          ),
        );
      }
    }
  }

  void _showSuccess() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RequestReceivedScreen(
          bookingType: ManualBookingType.entireCar,
        ),
      ),
    );
  }

  String _formatIqd(num amount) {
    return amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  Widget _buildDateTimeCard(String label, String value, VoidCallback onTap, [bool isArabic = false]) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.primaryOrange,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: AppColors.primaryOrange.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Column(
          children: [
            Text(
              label, 
              style: TextStyle(
                color: Colors.white, 
                fontWeight: FontWeight.bold, 
                fontSize: 16,
                fontFamily: isArabic ? 'NotoKufiArabic' : null,
              ),
            ),
            const SizedBox(height: 2),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildCityBadge(String value, List<String> items, ValueChanged<String?> onChanged, [bool isArabic = false]) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryOrange,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: AppColors.primaryOrange.withOpacity(0.25), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 18),
          dropdownColor: AppColors.primaryOrange,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
          onChanged: onChanged,
          items: items.map<DropdownMenuItem<String>>((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(isArabic ? (_cityArabicMap[item] ?? item) : item, style: TextStyle(fontSize: 16, color: Colors.white, fontFamily: isArabic ? 'NotoKufiArabic' : null)),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSmallActionButton(String label, VoidCallback onTap, bool isArabic, {bool isSelected = false}) {
    final bgColor = isSelected ? const Color(0xFF16A34A) : AppColors.primaryOrange;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: bgColor.withOpacity(0.25), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              fontFamily: isArabic ? 'NotoKufiArabic' : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: 28, color: Colors.black87),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87)),
      ],
    );
  }

  Widget _buildDetailItem(String label, String value, {bool isRight = false, IconData? icon}) {
    return Column(
      crossAxisAlignment: isRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 22, color: Colors.black87),
          const SizedBox(height: 2),
        ],
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black54)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87)),
      ],
    );
  }

  Widget _buildDropdown(String value, List<String> items, ValueChanged<String?> onChanged) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.black12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black),
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: Colors.black),
          onChanged: onChanged,
          items: items.map<DropdownMenuItem<String>>((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(_cityArabicMap[item] ?? item),
            );
          }).toList(),
        ),
      ),
    );
  }
}
