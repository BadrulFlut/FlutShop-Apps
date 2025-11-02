import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/function.dart';
import '../widgets/active_filter_widget.dart';
import '../widgets/custom_appbar_widget.dart';
import '../widgets/filter_dropdown_category_widget.dart';
import '../widgets/search_widget.dart';
import '../widgets/switch_asc_desc_widget.dart';
import 'user_form_screen.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  static const String routeName = '/user-management';

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _searchDebouncer = Debouncer(milliseconds: 500);
  final ScrollController _scrollController = ScrollController();

  final List<String> _statusOptions = ['active', 'inactive', 'all'];
  final Map<String, String> _statusLabels = {
    'active': 'Aktif',
    'inactive': 'Nonaktif',
    'all': 'Semua',
  };

  final List<String> _sortFields = ['name', 'email', 'created_at'];
  final Map<String, String> _sortFieldLabels = {
    'name': 'Nama',
    'email': 'Email',
    'created_at': 'Tanggal',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      userProvider.getUsersWithFilters(page: 1, limit: 10);
    });

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchDebouncer.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (userProvider.shouldLoadMore(currentScroll, maxScroll)) {
      userProvider.loadMoreUsersWithFilters();
    }
  }

  void _onSearchChanged(String value) {
    _searchDebouncer.call(() {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      userProvider.setSearch(value);
    });
  }

  void _onStatusChanged(String? value) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final status = value == 'all' ? null : value;
    userProvider.setStatus(status);
  }

  void _onSortFieldChanged(String? value) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final currentOrder = userProvider.sortOrder ?? 'asc';
    userProvider.setSort(value, value != null ? currentOrder : null);
  }

  void _onSortOrderChanged(SortOrder order) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final sortOrder = order == SortOrder.ascending ? 'asc' : 'desc';
    userProvider.setSortOrder(sortOrder);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<UserProvider, AuthProvider>(
      builder: (context, userProvider, authProvider, child) {
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: CustomAppBarWidget(
            title: SearchWidget(
              controller: _searchController,
              hintText: 'Cari user',
              onChanged: _onSearchChanged,
            ),
            actions: [
              IconButton(
                icon: Icon(
                  PhosphorIconsRegular.magnifyingGlass,
                  color: AppColors.fontPrimary,
                ),
                onPressed: () {
                  // Handle search
                },
              ),
            ],
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            elevation: 0,
            centerTitle: true,
            titleSpacing: 0,
          ),
          body: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                alignment: Alignment.centerLeft,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FilterDropdownCategoryWidget(
                        label: 'Status',
                        items: _statusOptions
                            .map((status) => _statusLabels[status] ?? status)
                            .toList(),
                        selectedValue: userProvider.selectedStatus != null
                            ? (userProvider.selectedStatus == 'active'
                                  ? 'Aktif'
                                  : 'Nonaktif')
                            : 'Semua',
                        onChanged: (value) {
                          if (value != null) {
                            final statusKey = _statusLabels.entries
                                .firstWhere((e) => e.value == value)
                                .key;
                            _onStatusChanged(statusKey);
                          } else {
                            _onStatusChanged(null);
                          }
                        },
                      ),
                      const SizedBox(width: 8),
                      FilterDropdownCategoryWidget(
                        label: 'Urutkan',
                        items: _sortFields
                            .map((field) => _sortFieldLabels[field] ?? field)
                            .toList(),
                        selectedValue: userProvider.sortField != null
                            ? _sortFieldLabels[userProvider.sortField]
                            : null,
                        onChanged: (value) {
                          if (value != null) {
                            final fieldKey = _sortFieldLabels.entries
                                .firstWhere((e) => e.value == value)
                                .key;
                            _onSortFieldChanged(fieldKey);
                          } else {
                            _onSortFieldChanged(null);
                          }
                        },
                      ),
                      const SizedBox(width: 8),
                      ActiveFilterWidget(
                        activeFilterCount: userProvider.activeFilterCount,
                        onTap: () {
                          _searchController.clear();
                          userProvider.clearFilters();
                          userProvider.getUsersWithFilters(page: 1, limit: 10);
                        },
                      ),
                      const SizedBox(width: 8),
                      if (userProvider.sortField != null)
                        SwitchAscDescWidget(
                          initialOrder: userProvider.sortOrder == 'desc'
                              ? SortOrder.descending
                              : SortOrder.ascending,
                          onChanged: _onSortOrderChanged,
                        ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 4),
                color: AppColors.lightSecondary,
              ),
              Expanded(
                child: userProvider.isLoading && userProvider.users.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : userProvider.users.isEmpty
                    ? RefreshIndicator(
                        onRefresh: () async {
                          await userProvider.refreshUsersWithFilters();
                        },
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: SizedBox(
                            height: MediaQuery.of(context).size.height * 0.7,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    PhosphorIconsRegular.users,
                                    size: 64,
                                    color: AppColors.fontSecondary,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Tidak ada user',
                                    style: Theme.of(context).textTheme.bodyLarge
                                        ?.copyWith(
                                          color: AppColors.fontSecondary,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          await userProvider.refreshUsersWithFilters();
                        },
                        child: ListView.separated(
                          controller: _scrollController,
                          separatorBuilder: (context, index) => Container(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            color: AppColors.lightSecondary,
                          ),
                          itemBuilder: (context, index) {
                            if (index == userProvider.users.length) {
                              return userProvider.isLoadingMore
                                  ? const Padding(
                                      padding: EdgeInsets.all(16.0),
                                      child: Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    )
                                  : const SizedBox.shrink();
                            }
                            final user = userProvider.users[index];
                            return _buildUserItem(user, userProvider);
                          },
                          itemCount:
                              userProvider.users.length +
                              (userProvider.isLoadingMore ? 1 : 0),
                          physics: const AlwaysScrollableScrollPhysics(),
                        ),
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () async {
              final result = await context.push(UserFormScreen.routeName);
              if (result == true && context.mounted) {
                final userProvider = Provider.of<UserProvider>(
                  context,
                  listen: false,
                );
                await userProvider.getUsersWithFilters(page: 1, limit: 10);
              }
            },
            backgroundColor: AppColors.primaryBase,
            child: Icon(PhosphorIconsBold.plus, color: Colors.white),
          ),
        );
      },
    );
  }

  Widget _buildUserItem(UserModel user, UserProvider userProvider) {
    return InkWell(
      onTap: () async {
        final result = await context.push(
          '${UserFormScreen.routeName}?id=${user.id}',
        );
        if (result == true && context.mounted) {
          await userProvider.getUsersWithFilters(page: 1, limit: 10);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.borderPrimary,
              child: user.imageUrl != null && user.imageUrl!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.network(
                        user.imageUrl!,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Text(
                            user.name.isNotEmpty
                                ? user.name.substring(0, 1).toUpperCase()
                                : 'U',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.fontSecondary,
                                ),
                          );
                        },
                      ),
                    )
                  : Text(
                      user.name.isNotEmpty
                          ? user.name.substring(0, 1).toUpperCase()
                          : 'U',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.fontSecondary,
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          user.name,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.fontPrimary,
                              ),
                        ),
                      ),
                      Icon(
                        user.isActive
                            ? PhosphorIconsFill.checkCircle
                            : PhosphorIconsFill.xCircle,
                        size: 16,
                        color: user.isActive
                            ? Colors.green
                            : AppColors.fontSecondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '+${user.phone}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.fontSecondary,
                    ),
                  ),
                  Text(
                    user.email,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.fontSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              PhosphorIconsRegular.dotsThreeVertical,
              size: 20,
              color: AppColors.fontSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
