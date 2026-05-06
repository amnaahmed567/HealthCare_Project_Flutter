import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../providers/doctor_provider.dart';
import '../providers/auth_provider.dart';
import '../models/doctor.dart';
import 'doctor_detail_page.dart';

class TopDoctorsPage extends ConsumerStatefulWidget {
  final String? initialSpecialty;
  final bool savedOnly; // when true: show only bookmarked doctors
  const TopDoctorsPage({super.key, this.initialSpecialty, this.savedOnly = false});

  @override
  ConsumerState<TopDoctorsPage> createState() => _TopDoctorsPageState();
}

class _TopDoctorsPageState extends ConsumerState<TopDoctorsPage>
    with SingleTickerProviderStateMixin {
  static const Color _primaryBlue = Color(0xFF3D7BF7);

  static const Duration _animDuration = Duration(milliseconds: 900);

  final TextEditingController _searchCtrl = TextEditingController();

  late final AnimationController _controller;
  late final Animation<double> _pageFade;
  late final Animation<Offset> _pageSlide;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: _animDuration,
    );

    _pageFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.45)),
    );

    _pageSlide = Tween<Offset>(
      begin: const Offset(0.0, 0.04),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.55)),
    );

    _controller.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(doctorProvider.notifier).loadDoctors();
      if (widget.initialSpecialty != null) {
        ref.read(doctorProvider.notifier).setSpecialty(widget.initialSpecialty!);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await ref.read(doctorProvider.notifier).loadDoctors();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(doctorProvider);
    final savedIds = widget.savedOnly
        ? ref.watch(authProvider.select((s) => s.user?.savedDoctorIds ?? const <String>{}))
        : null;

    final displayDoctors = savedIds != null
        ? state.filteredDoctors.where((d) => savedIds.contains(d.id)).toList()
        : state.filteredDoctors;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
        title: Text(
          widget.savedOnly ? 'Saved Doctors' : 'Top Doctors',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: FadeTransition(
        opacity: _pageFade,
        child: SlideTransition(
          position: _pageSlide,
          child: Column(
            children: [
              if (!widget.savedOnly) _buildSearchBar(state),
              if (!widget.savedOnly) _buildSpecialtyChips(state),
              Expanded(
                child: state.isLoading
                    ? _buildShimmer()
                    : RefreshIndicator(
                        onRefresh: _refresh,
                        child: displayDoctors.isEmpty
                            ? _buildEmpty(savedOnly: widget.savedOnly)
                            : ListView.builder(
                                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                                itemCount: displayDoctors.length,
                                itemBuilder: (ctx, i) {
                                  final doctor = displayDoctors[i];
                                  return _AnimatedDoctorTile(
                                    controller: _controller,
                                    index: i,
                                    itemCount: displayDoctors.length,
                                    child: Padding(
                                      padding: const EdgeInsets.only(bottom: 14),
                                      child: _doctorCard(doctor),
                                    ),
                                  );
                                },
                              ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(DoctorState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (q) => ref.read(doctorProvider.notifier).setSearchQuery(q),
        decoration: InputDecoration(
          hintText: 'Search name, specialty, location…',
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          suffixIcon: state.searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () {
                    _searchCtrl.clear();
                    ref.read(doctorProvider.notifier).setSearchQuery('');
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildSpecialtyChips(DoctorState state) {
    final specialties = ref.watch(specialtiesProvider);
    return SizedBox(
      height: 52,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        itemCount: specialties.length,
        itemBuilder: (ctx, i) {
          final spec = specialties[i];
          final selected = state.selectedSpecialty == spec;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => ref.read(doctorProvider.notifier).setSpecialty(spec),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: selected ? _primaryBlue : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected ? _primaryBlue : Colors.grey.shade200,
                  ),
                ),
                child: Text(
                  spec,
                  style: TextStyle(
                    color: selected ? Colors.white : Colors.black87,
                    fontWeight:
                        selected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade50,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        itemCount: 4,
        itemBuilder: (_, i) => Container(
          margin: const EdgeInsets.only(bottom: 14),
          height: 120,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty({bool savedOnly = false}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            savedOnly ? Icons.bookmark_border : Icons.search_off_outlined,
            size: 64,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            savedOnly ? 'No saved doctors yet' : 'No doctors found',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 15),
          ),
          if (savedOnly) ...[
            const SizedBox(height: 8),
            Text(
              'Tap the bookmark icon on any doctor\nto save them here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }

  Widget _doctorCard(Doctor doctor) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DoctorDetailPage(doctor: doctor),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAvatar(doctor),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            doctor.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (doctor.isVerified)
                          const Icon(Icons.verified,
                              color: _primaryBlue, size: 16),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${doctor.specialty} • ${doctor.hospital}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.black54, fontSize: 12),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      doctor.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: Colors.grey.shade400, fontSize: 11),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _ratingChip(doctor.rating, doctor.reviews),
                        const SizedBox(width: 8),
                        _pill('${doctor.experienceYears}+ yrs'),
                        const SizedBox(width: 8),
                        _feePill(doctor.fee),
                        if (doctor.isOnline) ...[
                          const SizedBox(width: 6),
                          _onlineDot(),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 36,
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  DoctorDetailPage(doctor: doctor),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text('Book Appointment',
                            style: TextStyle(fontSize: 12)),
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
  }

  Widget _buildAvatar(Doctor doctor) {
    return Container(
      height: 62,
      width: 62,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _primaryBlue.withAlpha(22),
      ),
      child: doctor.imageAsset != null
          ? ClipOval(
              child: Image.asset(
                doctor.imageAsset!,
                fit: BoxFit.cover,
              ),
            )
          : Center(
              child: Text(
                _initials(doctor.name),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: _primaryBlue,
                  fontSize: 16,
                ),
              ),
            ),
    );
  }

  Widget _feePill(double fee) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'PKR ${fee.toInt()}',
        style: const TextStyle(
          color: Color(0xFF4CAF50),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _onlineDot() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: Color(0xFF4CAF50),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 3),
        const Text(
          'Online',
          style: TextStyle(
            color: Color(0xFF4CAF50),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _ratingChip(double rating, int reviews) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color.fromARGB(18, 61, 123, 247),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star, size: 12, color: _primaryBlue),
          const SizedBox(width: 3),
          Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: _primaryBlue,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color.fromARGB(14, 0, 0, 0),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Colors.black54,
          fontSize: 11,
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name
        .replaceAll('.', '')
        .split(' ')
        .where((p) => p.trim().isNotEmpty)
        .toList();

    if (parts.isEmpty) return 'DR';
    if (parts.length == 1) return parts.first.substring(0, 2).toUpperCase();

    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}

class _AnimatedDoctorTile extends StatelessWidget {
  const _AnimatedDoctorTile({
    required this.controller,
    required this.index,
    required this.itemCount,
    required this.child,
  });

  final AnimationController controller;
  final int index;
  final int itemCount;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final total = itemCount.clamp(1, 10);

    final start = 0.12 + (index * 0.42 / total);
    final end = (start + 0.46).clamp(0.0, 1.0);

    final curved = CurvedAnimation(
      parent: controller,
      curve: Interval(start.clamp(0.0, 0.9), end, curve: Curves.easeOutCubic),
    );

    final fade = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    final slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(curved);

    return FadeTransition(
      opacity: fade,
      child: SlideTransition(position: slide, child: child),
    );
  }
}
