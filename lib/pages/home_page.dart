import 'package:flutter/material.dart';
import '../models/seafood_model.dart';
import '../routes/app_routing.dart';
import '../services/api_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  final _searchController = TextEditingController(text: 'ikan');
  String _selectedChip = 'Ikan';
  String _selectedArea = 'Semua Negara';
  String _userName = '';

 final Map<String, String> _categoryMap = {
  'Ikan': 'ikan',
  'Salmon': 'salmon',
  'Udang': 'udang',
  'Udang Besar': 'udang besar',
  'Kepiting': 'kepiting',
};

  List<MealItem> _meals = [];
  List<SeafoodPlannerModel> _planners = [];
  bool _loadingMeals = true;
  bool _loadingPlanners = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
   _loadMeals(keyword: 'ikan', chipLabel: 'Ikan');
    _loadPlanners();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final name = await ApiService.getUserName();
    if (!mounted) return;
    setState(() => _userName = name);
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return 'Selamat Pagi ☀️';
    } else if (hour >= 12 && hour < 15) {
      return 'Selamat Siang 🌤️';
    } else if (hour >= 15 && hour < 18) {
      return 'Selamat Sore 🌅';
    } else {
      return 'Selamat Malam 🌙';
    }
  }

  String _formatFirstName(String fullName) {
    if (fullName.trim().isEmpty) return 'Dila';
    final first = fullName.trim().split(' ').first;
    return first[0].toUpperCase() + first.substring(1);
  }

  Future<void> _loadMeals({String? keyword, String? chipLabel}) async {
    final query = keyword ?? _searchController.text.trim();
    setState(() {
      _loadingMeals = true;
      _selectedChip = chipLabel ?? '';
      _selectedArea = 'Semua Negara';
    });
    final data = await ApiService.fetchExternalMeals(
      keyword: query.isEmpty ? 'fish' : query,
    );
    if (!mounted) return;
    setState(() {
      _meals = data;
      _loadingMeals = false;
    });
  }

  List<String> get _availableAreas {
    final areas = _meals
        .map((m) => m.strArea.trim())
        .where((a) => a.isNotEmpty && a != '-')
        .toSet()
        .toList()
      ..sort();
    return ['Semua Negara', ...areas];
  }

  List<MealItem> get _filteredMeals {
    if (_selectedArea == 'Semua Negara') return _meals;
    return _meals.where((m) => m.strArea == _selectedArea).toList();
  }

  Future<void> _loadPlanners() async {
    setState(() => _loadingPlanners = true);
    final data = await ApiService.fetchPlanners();
    if (!mounted) return;
    setState(() {
      _planners = data;
      _loadingPlanners = false;
    });
  }

  Future<void> _editCatatan(SeafoodPlannerModel item) async {
    final isDone = (item.catatan ?? '').startsWith('[DONE]');
    final cleanNote = (item.catatan ?? '').replaceFirst('[DONE]', '').trim();
    final ctrl = TextEditingController(text: cleanNote);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Edit Catatan Menu',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: TextField(
            controller: ctrl,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Tulis catatan rencana...',
              filled: true,
              fillColor: const Color(0xFFF6F8F7),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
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
              final text = ctrl.text.trim();
              final finalNote = isDone
                  ? (text.isEmpty ? '[DONE]' : '[DONE] $text')
                  : text;
              await ApiService.updatePlanner(item.id, finalNote);
              if (ctx.mounted) Navigator.pop(ctx);
              _loadPlanners();
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRouting.login,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isMobile = width < 640;
        final isTablet = width >= 640 && width < 1024;
        final crossAxisCount = isMobile ? 1 : (isTablet ? 2 : 3);

        return Scaffold(
          backgroundColor: const Color(0xFFF6F8F7),
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            titleSpacing: isMobile ? 16 : 24,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBE2DF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.set_meal_rounded,
                    color: Color(0xFF196472),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Perencana Seafood',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF196472),
                        ),
                      ),
                      if (!isMobile)
                        const Text(
                          'Pengatur Resep & Rencana Masak Seafood',
                          style: TextStyle(fontSize: 11, color: Colors.black45),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: EdgeInsets.only(right: isMobile ? 12 : 24),
                child: isMobile
                    ? IconButton(
                        style: IconButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          backgroundColor: Colors.redAccent.withOpacity(0.08),
                        ),
                        onPressed: _logout,
                        icon: const Icon(Icons.logout_rounded, size: 20),
                        tooltip: 'Keluar',
                      )
                    : TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          backgroundColor: Colors.redAccent.withOpacity(0.08),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _logout,
                        icon: const Icon(Icons.logout_rounded, size: 18),
                        label: const Text(
                          'Keluar',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
              ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1140),
              child: _currentIndex == 0
                  ? _buildExploreTab(crossAxisCount, isMobile)
                  : _buildPlannerTab(isMobile),
            ),
          ),
          bottomNavigationBar: NavigationBar(
            height: 68,
            backgroundColor: Colors.white,
            indicatorColor: const Color(0xFFCBE2DF),
            selectedIndex: _currentIndex,
            onDestinationSelected: (idx) {
              setState(() => _currentIndex = idx);
              if (idx == 1) _loadPlanners();
            },
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore, color: Color(0xFF196472)),
                label: 'Eksplor Menu',
              ),
              NavigationDestination(
                icon: Badge(
                  label: Text('${_planners.length}'),
                  isLabelVisible: _planners.isNotEmpty,
                  backgroundColor: const Color(0xFF196472),
                  child: const Icon(Icons.bookmark_border),
                ),
                selectedIcon:
                    const Icon(Icons.bookmark, color: Color(0xFF196472)),
                label: 'Planner Saya',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildExploreTab(int crossAxisCount, bool isMobile) {
    final displayedMeals = _filteredMeals;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              isMobile ? 14 : 20,
              16,
              isMobile ? 14 : 20,
              8,
            ),
            child: Container(
              padding: EdgeInsets.all(isMobile ? 18 : 24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF196472), Color(0xFF288494)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF196472).withOpacity(0.20),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo ${_formatFirstName(_userName)}, ${_getGreeting()}',
                    style: const TextStyle(
                      color: Color(0xFFCBE2DF),
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Mau masak atau makan seafood apa?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isMobile ? 19 : 23,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Jelajahi resep seafood dan simpan ke rencana makanmu.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: isMobile ? 12.5 : 13.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onSubmitted: (v) => _loadMeals(keyword: v),
                          style: const TextStyle(fontSize: 14),
                          decoration: InputDecoration(
                            hintText: isMobile
                                ? 'Cari seafood...'
                                : 'Cari menu (contoh: salmon, udang, ikan)...',
                            prefixIcon: const Icon(
                              Icons.search,
                              color: Color(0xFF196472),
                              size: 20,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 14,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFCBE2DF),
                            foregroundColor: const Color(0xFF196472),
                            elevation: 0,
                            padding: EdgeInsets.symmetric(
                              horizontal: isMobile ? 16 : 22,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () => _loadMeals(),
                          child: const Text(
                            'Cari',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ..._categoryMap.entries.map((entry) {
                        final label = entry.key;
                        final apiKeyword = entry.value;
                        final active = _selectedChip == label;
                        return InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            _searchController.text = apiKeyword;
                            _loadMeals(keyword: apiKeyword, chipLabel: label);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? const Color(0xFFCBE2DF)
                                  : Colors.black.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: active
                                    ? const Color(0xFFCBE2DF)
                                    : Colors.white38,
                              ),
                            ),
                            child: Text(
                              label,
                              style: TextStyle(
                                color: active
                                    ? const Color(0xFF196472)
                                    : Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        );
                      }),
                      if (!_loadingMeals && _availableAreas.length > 1)
                        Container(
                          height: 36,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedArea,
                              icon: const Icon(
                                Icons.public_rounded,
                                size: 16,
                                color: Color(0xFF196472),
                              ),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF196472),
                              ),
                              items: _availableAreas
                                  .map(
                                    (area) => DropdownMenuItem(
                                      value: area,
                                      child: Text(area),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedArea = val);
                                }
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_loadingMeals)
          const SliverFillRemaining(
            child: Center(
              child: CircularProgressIndicator(color: Color(0xFF196472)),
            ),
          )
        else if (displayedMeals.isEmpty)
          const SliverFillRemaining(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Menu tidak ditemukan. Coba pilih kategori atau negara lain!',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.all(isMobile ? 14 : 20),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                mainAxisExtent: isMobile ? 285 : 300,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => _buildMealCard(displayedMeals[index]),
                childCount: displayedMeals.length,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMealCard(MealItem meal) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () async {
        final saved = await Navigator.pushNamed(
          context,
          AppRouting.mealDetail,
          arguments: meal,
        );
        if (saved == true) _loadPlanners();
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(22),
                  ),
                  child: Image.network(
                    meal.strMealThumb,
                    height: 155,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 155,
                      color: const Color(0xFFCBE2DF),
                      child: const Center(
                        child: Icon(
                          Icons.set_meal,
                          size: 42,
                          color: Color(0xFF196472),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.94),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '🌍 ${meal.strArea}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF196472),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          meal.strMeal,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          meal.bahanUtama,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE4F1EF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              meal.strCategory,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF196472),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Simpan',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF196472),
                              ),
                            ),
                            SizedBox(width: 2),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 15,
                              color: Color(0xFF196472),
                            ),
                          ],
                        ),
                      ],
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

  Widget _buildPlannerTab(bool isMobile) {
    if (_loadingPlanners) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF196472)),
      );
    }
    if (_planners.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Color(0xFFE4F1EF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.bookmark_add_outlined,
                  size: 42,
                  color: Color(0xFF196472),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Belum ada menu di Planner kamu',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Pilih menu favorit dari tab Eksplor untuk mulai merencanakan.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF196472),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => setState(() => _currentIndex = 0),
                child: const Text('Jelajahi Menu'),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 14 : 20),
      child: LayoutBuilder(
        builder: (context, box) {
          final columns = isMobile ? 1 : 2;
          final spacing = 14.0;
          final itemWidth =
              (box.maxWidth - (spacing * (columns - 1))) / columns;

          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: _planners.map((item) {
              final isDone = (item.catatan ?? '').startsWith('[DONE]');
              final cleanNote =
                  (item.catatan ?? '').replaceFirst('[DONE]', '').trim();

              return SizedBox(
                width: itemWidth,
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () async {
                    final refreshed = await Navigator.pushNamed(
                      context,
                      AppRouting.plannerDetail,
                      arguments: item,
                    );
                    if (refreshed == true) _loadPlanners();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: isDone
                          ? Border.all(
                              color: const Color(0xFF86EFAC), width: 1.5)
                          : null,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.network(
                            item.foto ?? '',
                            width: isMobile ? 84 : 100,
                            height: isMobile ? 96 : 110,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: isMobile ? 84 : 100,
                              height: isMobile ? 96 : 110,
                              color: const Color(0xFFCBE2DF),
                              child: const Icon(
                                Icons.set_meal,
                                color: Color(0xFF196472),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFCBE2DF),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '📍 ${item.restaurant?.namaTempat ?? 'Tempat'}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF196472),
                                      ),
                                    ),
                                  ),
                                  if (isDone)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDCFCE7),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.check_circle_rounded,
                                            size: 12,
                                            color: Color(0xFF15803D),
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'Selesai Dimasak',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xFF15803D),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.namaMenu,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14.5,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                cleanNote.isNotEmpty
                                    ? '"$cleanNote"'
                                    : 'Belum ada catatan',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isDone
                                            ? Icons.replay_rounded
                                            : Icons.menu_book_rounded,
                                        size: 14,
                                        color: const Color(0xFF196472),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        isDone ? 'Lihat Ulang' : 'Lihat Langkah',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF196472),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      InkWell(
                                        onTap: () => _editCatatan(item),
                                        borderRadius: BorderRadius.circular(8),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE4F1EF),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.edit_rounded,
                                                size: 14,
                                                color: Color(0xFF196472),
                                              ),
                                              SizedBox(width: 4),
                                              Text(
                                                'Ubah',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF196472),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      InkWell(
                                        onTap: () async {
                                          await ApiService.deletePlanner(
                                              item.id);
                                          _loadPlanners();
                                        },
                                        borderRadius: BorderRadius.circular(8),
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: Colors.redAccent
                                                .withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: const Icon(
                                            Icons.delete_outline_rounded,
                                            size: 16,
                                            color: Colors.redAccent,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}