import 'package:flutter/material.dart';
import '../models/seafood_model.dart';
import '../services/api_service.dart';

class MealDetailPage extends StatefulWidget {
  final MealItem meal;
  const MealDetailPage({super.key, required this.meal});

  @override
  State<MealDetailPage> createState() => _MealDetailPageState();
}

class _MealDetailPageState extends State<MealDetailPage> {
  List<RestaurantModel> _restaurants = [];
  int? _selectedRestaurantId;
  final _catatanController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadRestaurants();
  }

  List<String> _parseSteps(String raw) {
    if (raw.trim().isEmpty) return [];
    final lines = raw
        .replaceAll('\r\n', '\n')
        .split('\n')
        .map((e) => e.trim())
        .where((e) =>
            e.isNotEmpty &&
            !RegExp(r'^step\s*\d+:?$', caseSensitive: false).hasMatch(e))
        .toList();

    if (lines.length <= 1 && raw.contains('. ')) {
      return raw
          .split(RegExp(r'\.\s+'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .map((e) => e.endsWith('.') ? e : '$e.')
          .toList();
    }
    return lines;
  }

  Future<void> _loadRestaurants() async {
    final data = await ApiService.fetchRestaurants();
    if (!mounted) return;
    setState(() {
      _restaurants = data;
      if (data.isEmpty) {
        _selectedRestaurantId = null;
      } else if (_selectedRestaurantId == null ||
          !data.any((r) => r.id == _selectedRestaurantId)) {
        _selectedRestaurantId = data.first.id;
      }
    });
  }

  Future<void> _showAddRestaurantDialog() async {
    final namaCtrl = TextEditingController();
    final alamatCtrl = TextEditingController();
    String kategori = 'Masak Sendiri';

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Tambah Lokasi / Tempat',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF196472),
            fontSize: 18,
          ),
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Nama Tempat',
                    style:
                        TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                TextField(
                  controller: namaCtrl,
                  decoration: InputDecoration(
                    hintText: 'Contoh: Dapur Rumah / Resto Nelayan',
                    filled: true,
                    fillColor: const Color(0xFFF6F8F7),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Kategori',
                    style:
                        TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: kategori,
                  items: ['Masak Sendiri', 'Resto', 'Kafe']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => kategori = v ?? 'Masak Sendiri',
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFF6F8F7),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Alamat / Keterangan',
                    style:
                        TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                TextField(
                  controller: alamatCtrl,
                  decoration: InputDecoration(
                    hintText: 'Opsional',
                    filled: true,
                    fillColor: const Color(0xFFF6F8F7),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF196472),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              if (namaCtrl.text.trim().isEmpty) return;
              await ApiService.createRestaurant(
                namaCtrl.text.trim(),
                kategori,
                alamatCtrl.text.trim(),
              );
              if (ctx.mounted) Navigator.pop(ctx);
              _loadRestaurants();
            },
            child: const Text('Simpan Lokasi'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditRestaurantDialog(RestaurantModel resto) async {
    final namaCtrl = TextEditingController(text: resto.namaTempat);
    final alamatCtrl = TextEditingController(text: resto.alamat ?? '');
    String kategori = ['Masak Sendiri', 'Resto', 'Kafe'].contains(resto.kategori)
        ? resto.kategori
        : 'Masak Sendiri';

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Edit Lokasi / Tempat',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF196472),
            fontSize: 18,
          ),
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Nama Tempat',
                    style:
                        TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                TextField(
                  controller: namaCtrl,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFF6F8F7),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Kategori',
                    style:
                        TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: kategori,
                  items: ['Masak Sendiri', 'Resto', 'Kafe']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => kategori = v ?? 'Masak Sendiri',
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFF6F8F7),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Alamat / Keterangan',
                    style:
                        TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                TextField(
                  controller: alamatCtrl,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFF6F8F7),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF196472),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              if (namaCtrl.text.trim().isEmpty) return;
              final ok = await ApiService.updateRestaurant(
                resto.id,
                namaCtrl.text.trim(),
                kategori,
                alamatCtrl.text.trim(),
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (ok) _loadRestaurants();
            },
            child: const Text('Simpan Perubahan'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteRestaurant(RestaurantModel resto) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Lokasi?'),
        content: Text(
          'Lokasi "${resto.namaTempat}" dan semua planner di dalamnya akan ikut terhapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final ok = await ApiService.deleteRestaurant(resto.id);
      if (ok) {
        setState(() => _selectedRestaurantId = null);
        _loadRestaurants();
      }
    }
  }

  Future<void> _saveToPlanner() async {
    if (_selectedRestaurantId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih atau buat lokasi terlebih dahulu')),
      );
      return;
    }

    setState(() => _saving = true);
    final ok = await ApiService.addPlanner(
      restaurantId: _selectedRestaurantId!,
      namaMenu: widget.meal.strMeal,
      foto: widget.meal.strMealThumb,
      bahanUtama: widget.meal.bahanUtama,
      caraMemasak: widget.meal.strInstructions,
      catatan: _catatanController.text.trim(),
    );
    setState(() => _saving = false);

    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Color(0xFF196472),
          content: Text('Menu berhasil disimpan ke Planner!'),
        ),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ingredientsList = widget.meal.bahanUtama
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 860;

        return Scaffold(
          backgroundColor: const Color(0xFFF6F8F7),
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            title: const Text(
              'Detail Resep & Planner',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF196472),
                fontSize: 17,
              ),
            ),
          ),
          body: isWide
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Kolom Kiri (Full Scrollable)
                      Expanded(
                        flex: 7,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.only(right: 12, bottom: 24),
                          child: _buildRecipeInfo(ingredientsList, true),
                        ),
                      ),
                      const SizedBox(width: 20),
                      // Kolom Kanan (Sticky Form Simpan ke Planner)
                      Expanded(
                        flex: 4,
                        child: SingleChildScrollView(
                          child: _buildPlannerFormCard(),
                        ),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildRecipeInfo(ingredientsList, false),
                      const SizedBox(height: 20),
                      _buildPlannerFormCard(),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _buildRecipeInfo(List<String> ingredientsList, bool isWide) {
    final steps = _parseSteps(widget.meal.strInstructions);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Card Header Gambar + Judul + Bahan Utama
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isWide ? 22 : 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.network(
                  widget.meal.strMealThumb,
                  width: double.infinity,
                  height: isWide ? 320 : 220,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: isWide ? 320 : 220,
                    color: const Color(0xFFCBE2DF),
                    child: const Center(
                      child: Icon(Icons.set_meal,
                          size: 56, color: Color(0xFF196472)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBE2DF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      widget.meal.strCategory,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: Color(0xFF196472),
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3EFE0),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '🌍 ${widget.meal.strArea}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: Color(0xFF5A5647),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                widget.meal.strMeal,
                style: TextStyle(
                  fontSize: isWide ? 26 : 22,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1E293B),
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Bahan Utama',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF196472),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ingredientsList
                    .map(
                      (ing) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 13, vertical: 7),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF6F8F7),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFDCEAE8)),
                        ),
                        child: Text(
                          ing,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Card Cara Memasak Full Width dengan Step Card Terpisah
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isWide ? 24 : 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.restaurant_menu_rounded,
                          size: 20, color: Color(0xFF196472)),
                      SizedBox(width: 8),
                      Text(
                        'Cara Memasak',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE4F1EF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${steps.length} Langkah',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF196472),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...steps.asMap().entries.map((entry) {
                final stepNumber = entry.key + 1;
                final stepText = entry.value.replaceFirst(
                  RegExp(r'^\d+[\.\)]\s*'),
                  '',
                );
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F8F7),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2ECEA)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF196472),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$stepNumber',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Langkah $stepNumber',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF196472),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              stepText,
                              textAlign: TextAlign.justify,
                              style: const TextStyle(
                                height: 1.65,
                                fontSize: 14,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlannerFormCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFCBE2DF), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF196472).withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Simpan ke Planner',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF196472),
                  ),
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFFE4F1EF),
                  foregroundColor: const Color(0xFF196472),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _showAddRestaurantDialog,
                icon: const Icon(Icons.add_location_alt_rounded, size: 17),
                label: const Text(
                  'Lokasi Baru',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Pilih Tempat / Kategori',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  value: _restaurants.any((r) => r.id == _selectedRestaurantId)
                      ? _selectedRestaurantId
                      : null,
                  isExpanded: true,
                  hint: Text(
                    _restaurants.isEmpty
                        ? 'Klik "+ Lokasi Baru" dulu'
                        : 'Pilih tempat makan atau masak',
                    overflow: TextOverflow.ellipsis,
                    style:
                        TextStyle(fontSize: 13.5, color: Colors.grey.shade600),
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFF6F8F7),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: Color(0xFF196472),
                        width: 1.5,
                      ),
                    ),
                  ),
                  items: _restaurants
                      .map(
                        (r) => DropdownMenuItem<int>(
                          value: r.id,
                          child: Text(
                            '${r.namaTempat} (${r.kategori})',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13.5),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) =>
                      setState(() => _selectedRestaurantId = val),
                ),
              ),
              if (_selectedRestaurantId != null &&
                  _restaurants.any((r) => r.id == _selectedRestaurantId)) ...[
                const SizedBox(width: 6),
                IconButton(
                  tooltip: 'Edit Lokasi',
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFE4F1EF),
                  ),
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 19,
                    color: Color(0xFF196472),
                  ),
                  onPressed: () {
                    final selected = _restaurants.firstWhere(
                      (r) => r.id == _selectedRestaurantId,
                    );
                    _showEditRestaurantDialog(selected);
                  },
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Hapus Lokasi',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.red.shade50,
                  ),
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 19,
                    color: Colors.redAccent,
                  ),
                  onPressed: () {
                    final selected = _restaurants.firstWhere(
                      (r) => r.id == _selectedRestaurantId,
                    );
                    _confirmDeleteRestaurant(selected);
                  },
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Catatan Rencana',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _catatanController,
            maxLines: 3,
            style: const TextStyle(fontSize: 13.5),
            decoration: InputDecoration(
              hintText: 'Contoh: Beli ikan segar pagi hari...',
              hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade500),
              filled: true,
              fillColor: const Color(0xFFF6F8F7),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: Color(0xFF196472),
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF196472),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _saving ? null : _saveToPlanner,
              icon: const Icon(Icons.bookmark_add_rounded),
              label: Text(
                _saving ? 'Menyimpan...' : 'Simpan ke Daftar Planner',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}