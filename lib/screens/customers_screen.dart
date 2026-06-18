import 'dart:async';
import 'package:flutter/material.dart';
import '../core/theme/theme.dart';
import '../core/state/app_state_provider.dart';
import '../widgets/widgets.dart';
import 'add_customer_screen.dart';
import 'customer_details_screen.dart';

/// Customers tab screen showing tiffin subscribers.
class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  String _searchQuery = '';
  String _selectedFilter = 'Active'; // 'Active', 'Paused', 'Stopped'
  bool _isLoading = true;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    // Simulate initial load
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() {
        _searchQuery = query;
        _isLoading = true;
      });
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      });
    });
  }

  void _onFilterChanged(String filter) {
    if (_selectedFilter == filter) return;
    setState(() {
      _selectedFilter = filter;
      _isLoading = true;
    });
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);

    // Filter customers
    final filteredCustomers = appState.customers.where((customer) {
      // 1. Search Query Filter
      final matchesSearch = customer.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          customer.phone.contains(_searchQuery);

      // 2. Status Filter
      bool matchesFilter = false;
      if (_selectedFilter == 'Active' && customer.status == StatusType.active) {
        matchesFilter = true;
      } else if (_selectedFilter == 'Paused' && customer.status == StatusType.paused) {
        matchesFilter = true;
      } else if (_selectedFilter == 'Stopped' && customer.status == StatusType.stopped) {
        matchesFilter = true;
      }

      return matchesSearch && matchesFilter;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Customers', style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: () {},
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // ─── Search Bar ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xs,
            ),
            child: AppSearchBar(
              hint: 'Search Customer',
              onChanged: _onSearchChanged,
            ),
          ),

          // ─── Filter Chips ───────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
            child: Row(
              children: ['Active', 'Paused', 'Stopped'].map((filter) {
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: ChoiceChip(
                    label: Text(
                      filter,
                      style: AppTypography.caption.copyWith(
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppColors.secondary,
                    backgroundColor: AppColors.card,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppSpacing.borderRadiusFull,
                      side: BorderSide(
                        color: isSelected ? Colors.transparent : AppColors.border,
                        width: 1,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                    onSelected: (selected) {
                      if (selected) {
                        _onFilterChanged(filter);
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          AppSpacing.vXs,

          // ─── Content States ─────────────────────────────────────
          Expanded(
            child: _isLoading
                ? const LoadingState(itemCount: 4, variant: LoadingVariant.list)
                : filteredCustomers.isEmpty
                    ? Center(
                        child: EmptyState(
                          icon: Icons.people_outline_rounded,
                          title: 'No Customers Found',
                          subtitle: _searchQuery.isEmpty
                              ? 'No customers are currently listed as $_selectedFilter.'
                              : 'No customers match the search "$_searchQuery".',
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                        itemCount: filteredCustomers.length,
                        itemBuilder: (context, index) {
                          final customer = filteredCustomers[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                            child: CustomerCard(
                              name: customer.name,
                              phone: customer.phone,
                              numberOfTiffins: customer.numberOfTiffins,
                              monthlyAmount: customer.monthlyRate,
                              subscriptionType: customer.subscriptionType,
                              statusLabel: _getStatusLabel(customer.status),
                              statusType: customer.status,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => CustomerDetailsScreen(customerId: customer.id),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const AddCustomerScreen(),
            ),
          );
        },
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('Add Customer'),
      ),
    );
  }

  String _getStatusLabel(StatusType type) {
    switch (type) {
      case StatusType.active:
        return 'Active';
      case StatusType.paused:
        return 'Paused';
      case StatusType.stopped:
        return 'Stopped';
      default:
        return 'Inactive';
    }
  }

}
