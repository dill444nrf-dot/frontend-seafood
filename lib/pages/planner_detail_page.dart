import 'package:flutter/material.dart';
import '../models/seafood_model.dart';
import '../services/api_service.dart';

class PlannerDetailPage extends StatefulWidget {
  final SeafoodPlannerModel planner;
  const PlannerDetailPage({super.key, required this.planner});

  @override
  State<PlannerDetailPage> createState() => _PlannerDetailPageState();
}

class _PlannerDetailPageState extends State<PlannerDetailPage> {
  final Set<int> _checkedIngredients = {};
  final Set<int> _completedSteps = {};
  bool _savingFinish = false;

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

  Future<void> _finishCooking(int totalSteps) async {
    setState(() {
      _savingFinish = true;
      for (int i = 0; i < totalSteps; i++) {
        _completedSteps.add(i);
      }
    });

    final rawNote =
        (widget.planner.catatan ?? '').replaceFirst('[DONE]', '').trim();
    final updatedNote = rawNote.isEmpty ? '[DONE]' : '[DONE] $rawNote';
    await ApiService.updatePlanner(widget.planner.id, updatedNote);

    if (!mounted) return;
    setState(() => _savingFinish = false);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFDCFCE7),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                size: 48,
                color: Color(0xFF15803D),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Memasak Selesai!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF15803D),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Menu "${widget.planner.namaMenu}" telah ditandai selesai dimasak di Planner Saya.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: Colors.grey.shade700,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF196472),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context, true);
                },
                child: const Text(
                  'Kembali ke Planner Saya',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ingredientsList = widget.planner.bahanUtama
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final steps = _parseSteps(widget.planner.caraMemasak ?? '');
    final progress =
        steps.isEmpty ? 0.0 : (_completedSteps.length / steps.length);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;

        return Scaffold(
          backgroundColor: const Color(0xFFF6F8F7),
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            title: const Text(
              'Panduan Memasak',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF196472),
                fontSize: 17,
              ),
            ),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1060),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isWide ? 24 : 16),
                child: isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: _buildLeftCard(ingredientsList, true),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            flex: 6,
                            child: _buildStepsCard(steps, progress),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLeftCard(ingredientsList, false),
                          const SizedBox(height: 20),
                          _buildStepsCard(steps, progress),
                        ],
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLeftCard(List<String> ingredientsList, bool isWide) {
    final isAlreadyDone = (widget.planner.catatan ?? '').startsWith('[DONE]');
    final cleanNote =
        (widget.planner.catatan ?? '').replaceFirst('[DONE]', '').trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Image.network(
            widget.planner.foto ?? '',
            width: double.infinity,
            height: isWide ? 290 : 220,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              height: isWide ? 290 : 220,
              color: const Color(0xFFCBE2DF),
              child: const Center(
                child: Icon(Icons.set_meal, size: 56, color: Color(0xFF196472)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFCBE2DF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '📍 ${widget.planner.restaurant?.namaTempat ?? 'Lokasi'} (${widget.planner.restaurant?.kategori ?? '-'})',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  color: Color(0xFF196472),
                ),
              ),
            ),
            if (isAlreadyDone)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_rounded,
                        size: 14, color: Color(0xFF15803D)),
                    SizedBox(width: 4),
                    Text(
                      'Selesai Dimasak',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        color: Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          widget.planner.namaMenu,
          style: TextStyle(
            fontSize: isWide ? 25 : 21,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1E293B),
          ),
        ),
        if (cleanNote.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF3EFE0),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.sticky_note_2_outlined,
                    size: 18, color: Color(0xFF5A5647)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    cleanNote,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF5A5647),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Checklist Bahan Utama',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE4F1EF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${_checkedIngredients.length}/${ingredientsList.length} siap',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF196472),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...ingredientsList.asMap().entries.map((entry) {
                final idx = entry.key;
                final ing = entry.value;
                final checked = _checkedIngredients.contains(idx);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      setState(() {
                        checked
                            ? _checkedIngredients.remove(idx)
                            : _checkedIngredients.add(idx);
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: checked
                            ? const Color(0xFFE4F1EF).withOpacity(0.55)
                            : const Color(0xFFF6F8F7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            checked
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: checked
                                ? const Color(0xFF196472)
                                : Colors.grey.shade400,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              ing,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: checked
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: checked
                                    ? const Color(0xFF196472)
                                    : const Color(0xFF1E293B),
                              ),
                            ),
                          ),
                          if (checked)
                            const Text(
                              'Siap',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF196472),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepsCard(List<String> steps, double progress) {
    final allDone = steps.isNotEmpty && _completedSteps.length == steps.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Langkah Memasak',
                style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
              ),
              if (steps.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE4F1EF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${_completedSteps.length}/${steps.length} langkah',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF196472),
                    ),
                  ),
                ),
            ],
          ),
          if (steps.isNotEmpty) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor: const Color(0xFFE4F1EF),
                valueColor:
                    const AlwaysStoppedAnimation<Color>(Color(0xFF196472)),
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (steps.isEmpty)
            Text(
              'Belum ada langkah memasak tersimpan untuk menu ini. Simpan menu baru dari tab Eksplor untuk menyertakan panduan langkahnya.',
              style: TextStyle(
                fontSize: 13.5,
                color: Colors.grey.shade600,
                height: 1.5,
              ),
            )
          else ...[
            ...steps.asMap().entries.map((entry) {
              final idx = entry.key;
              final stepNumber = idx + 1;
              final stepText =
                  entry.value.replaceFirst(RegExp(r'^\d+[\.\)]\s*'), '');
              final isDone = _completedSteps.contains(idx);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    setState(() {
                      isDone
                          ? _completedSteps.remove(idx)
                          : _completedSteps.add(idx);
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDone
                          ? const Color(0xFFE4F1EF).withOpacity(0.55)
                          : const Color(0xFFF6F8F7),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDone
                            ? const Color(0xFF196472).withOpacity(0.45)
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isDone
                                ? const Color(0xFF196472)
                                : const Color(0xFFCBE2DF),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: isDone
                              ? const Icon(Icons.check_rounded,
                                  size: 16, color: Colors.white)
                              : Text(
                                  '$stepNumber',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF196472),
                                  ),
                                ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (isDone)
                                const Padding(
                                  padding: EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    'Selesai',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF196472),
                                    ),
                                  ),
                                ),
                              Text(
                                stepText,
                                style: const TextStyle(
                                  height: 1.6,
                                  fontSize: 13.5,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: allDone
                      ? const Color(0xFF15803D)
                      : const Color(0xFF196472),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed:
                    _savingFinish ? null : () => _finishCooking(steps.length),
                icon: const Icon(Icons.task_alt_rounded),
                label: Text(
                  _savingFinish
                      ? 'Menyimpan...'
                      : (allDone
                          ? 'Semua Selesai! Simpan & Kembali'
                          : 'Selesai Memasak'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}