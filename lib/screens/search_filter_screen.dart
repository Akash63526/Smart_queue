import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/appointment_provider.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/appointment_card.dart';

class SearchFilterScreen extends StatefulWidget {
  const SearchFilterScreen({super.key});

  @override
  State<SearchFilterScreen> createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends State<SearchFilterScreen> {
  final _searchController = TextEditingController();
  String? _selectedStatus;
  String? _selectedService;
  DateTime? _selectedDate;
  List _results = [];
  bool _hasSearched = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch(AppointmentProvider provider) {
    setState(() {
      _hasSearched = true;
      if (_searchController.text.isNotEmpty) {
        _results = provider.searchAppointments(_searchController.text);
      } else {
        _results = provider.filterAppointments(
          date: _selectedDate,
          status: _selectedStatus,
          serviceType: _selectedService,
        );
      }
    });
  }

  void _clearFilters(AppointmentProvider provider) {
    setState(() {
      _searchController.clear();
      _selectedStatus = null;
      _selectedService = null;
      _selectedDate = null;
      _hasSearched = false;
      _results = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppointmentProvider>(
      builder: (context, provider, _) {
        return Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Search & Filter',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Find appointments quickly',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Search Input
                  TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Search by name or appointment ID...',
                      hintStyle: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5)),
                      prefixIcon: Icon(Icons.search_rounded,
                          color: Colors.white.withValues(alpha: 0.7)),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.15),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded,
                                  color: Colors.white70),
                              onPressed: () {
                                _searchController.clear();
                                _performSearch(provider);
                              },
                            )
                          : null,
                    ),
                    onSubmitted: (_) => _performSearch(provider),
                  ),
                ],
              ),
            ),

            // Filters
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filters',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      // Status Filter
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedStatus,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            hintText: 'Status',
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                          ),
                          items: [
                            const DropdownMenuItem(
                                value: null, child: Text('All Status')),
                            ...AppConstants.statusLabels.entries.map((e) =>
                                DropdownMenuItem(
                                    value: e.key, child: Text(e.value))),
                          ],
                          onChanged: (v) =>
                              setState(() => _selectedStatus = v),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Service Filter
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedService,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            hintText: 'Service',
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                          ),
                          items: [
                            const DropdownMenuItem(
                                value: null, child: Text('All Services')),
                            ...AppConstants.serviceTypes.map((s) =>
                                DropdownMenuItem(value: s, child: Text(s))),
                          ],
                          onChanged: (v) =>
                              setState(() => _selectedService = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      // Date Filter
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2024),
                              lastDate: DateTime.now()
                                  .add(const Duration(days: 365)),
                            );
                            setState(() => _selectedDate = date);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today_rounded,
                                    size: 16, color: AppTheme.textSecondary),
                                const SizedBox(width: 8),
                                Text(
                                  _selectedDate != null
                                      ? DateFormat('MMM dd, yyyy')
                                          .format(_selectedDate!)
                                      : 'Pick Date',
                                  style: TextStyle(
                                    color: _selectedDate != null
                                        ? AppTheme.textPrimary
                                        : AppTheme.textLight,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Action Buttons
                      ElevatedButton(
                        onPressed: () => _performSearch(provider),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                        ),
                        child: const Text('Search'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () => _clearFilters(provider),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          side: const BorderSide(color: AppTheme.primaryColor),
                        ),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Results
            if (_hasSearched)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text(
                      '${_results.length} result(s) found',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Expanded(
              child: !_hasSearched
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.manage_search_rounded,
                              size: 64,
                              color:
                                  AppTheme.primaryColor.withValues(alpha: 0.3)),
                          const SizedBox(height: 12),
                          const Text(
                            'Use filters above to find appointments',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    )
                  : _results.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.search_off_rounded,
                                  size: 60,
                                  color: AppTheme.textLight
                                      .withValues(alpha: 0.5)),
                              const SizedBox(height: 12),
                              const Text(
                                'No results found',
                                style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _results.length,
                          itemBuilder: (context, index) {
                            return AppointmentCard(
                                appointment: _results[index]);
                          },
                        ),
            ),
          ],
        );
      },
    );
  }
}
