import 'package:material_ui/material_ui.dart';
import '../models/service_item.dart';
import '../services/auth_service.dart';
import '../services/service_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/service_form_sheet.dart';
import 'home_page.dart';

class ServicePage extends StatefulWidget {
  const ServicePage({super.key});

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  final _repo = ServiceRepository();
  final _authService = AuthService();
  final _searchController = TextEditingController();
  late final Stream<List<ServiceItem>> _servicesStream;
  String _query = '';
  String _selectedCategory = 'all';

  @override
  void initState() {
    super.initState();
    _servicesStream = _repo.watchServices(); // start listening once
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Helpers
  String get _email => _authService.currentUser?.email ?? '';

  // Use the saved display name; if none, use the start of the email
  String get _displayName {
    final savedName = _authService.currentUser?.displayName?.trim() ?? '';
    if (savedName.isNotEmpty) return savedName;

    final name = _email.split('@').first;
    if (name.isEmpty) return 'there';
    return name[0].toUpperCase() + name.substring(1);
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  // e.g. "Thu, 3 Dec"
  String get _todayLabel {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final now = DateTime.now();
    return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}';
  }

  void _showMessage(String text, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: isError ? AppColors.error : Colors.green,
      ),
    );
  }

  // CREATE + UPDATE
  Future<void> _openServiceForm({ServiceItem? existing}) async {
    final result = await showModalBottomSheet<ServiceFormResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ServiceFormSheet(existing: existing),
    );

    if (result == null) return; // user closed the form without saving

    try {
      if (existing == null) {
        // CREATE
        await _repo.addService(
          title: result.title,
          description: result.description,
          iconName: result.iconName,
        );
        if (!mounted) return;
        _showMessage('Service added');
      } else {
        // UPDATE
        await _repo.updateService(
          id: existing.id,
          title: result.title,
          description: result.description,
          iconName: result.iconName,
        );
        if (!mounted) return;
        _showMessage('Service updated');
      }
    } catch (e) {
      if (!mounted) return;
      _showMessage('Could not save. Please try again.', isError: true);
    }
  }

  // DELETE
  Future<void> _confirmDelete(ServiceItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.delete_outline,
            color: AppColors.error, size: 36),
        title: const Text('Delete service?'),
        content: Text(
          '"${item.title}" will be permanently removed. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return; // Cancel, or tapped outside the dialog

    try {
      await _repo.deleteService(item.id);
      if (!mounted) return;
      _showMessage('Service deleted');
    } catch (e) {
      if (!mounted) return;
      _showMessage('Could not delete. Please try again.', isError: true);
    }
  }

  // EDIT DISPLAY NAME 
  Future<void> _editDisplayName() async {
    final controller = TextEditingController(
      text: _authService.currentUser?.displayName ?? '',
    );

    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit display name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Display Name',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (newName == null || newName.isEmpty) return; // cancelled or empty

    try {
      await _authService.updateDisplayName(newName);
      if (!mounted) return;
      setState(() {}); // redraw the header with the new name
      _showMessage('Display name updated');
    } catch (e) {
      if (!mounted) return;
      _showMessage('Could not update name. Please try again.', isError: true);
    }
  }

  // LOGOUT 
  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
      (route) => false,
    );
  }

  // READ
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openServiceForm(),
        backgroundColor: AppColors.plum,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Service'),
      ),
      body: StreamBuilder<List<ServiceItem>>(
        stream: _servicesStream,
        builder: (context, snapshot) {
          // Error
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load services.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          // Still loading
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.plum),
            );
          }

          // Loaded → work out categories, filter and search
          final services = snapshot.data!;

          // Only show chips for categories that are actually used
          final usedCategories = serviceIcons.keys
              .where((key) => services.any((s) => s.iconName == key))
              .toList();
          final activeCategory = usedCategories.contains(_selectedCategory)
              ? _selectedCategory
              : 'all';

          final query = _query.trim().toLowerCase();
          final filtered = services.where((s) {
            final matchesCategory =
                activeCategory == 'all' || s.iconName == activeCategory;
            final matchesQuery = query.isEmpty ||
                s.title.toLowerCase().contains(query) ||
                s.description.toLowerCase().contains(query) ||
                s.categoryLabel.toLowerCase().contains(query);
            return matchesCategory && matchesQuery;
          }).toList();

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(child: _buildMenuBanner(services.length)),
              SliverToBoxAdapter(child: _buildSearchBar()),
              if (services.isNotEmpty)
                SliverToBoxAdapter(
                  child: _buildCategoryChips(usedCategories, activeCategory),
                ),
              SliverToBoxAdapter(child: _buildSectionTitle(filtered.length)),
              if (services.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(),
                )
              else if (filtered.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _NoResults(query: _query),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  sliver: SliverList.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return _ServiceCard(
                        item: item,
                        onEdit: () => _openServiceForm(existing: item),
                        onDelete: () => _confirmDelete(item),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  //  Header ----------
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.plum, AppColors.plumDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Avatar + name (tap to edit)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _editDisplayName,
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: AppColors.peach,
                          child: Text(
                            _displayName[0].toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.plumDark,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$_greeting,',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      _displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.edit,
                                    size: 14,
                                    color: Colors.white70,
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
                // Logout button
                IconButton(
                  tooltip: 'Logout',
                  onPressed: _logout,
                  icon: const Icon(Icons.logout, color: Colors.white),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.15),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // Title + date pill
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Service Dashboard',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.calendar_today,
                          size: 12, color: AppColors.peach),
                      const SizedBox(width: 6),
                      Text(
                        _todayLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              "Manage your salon's treatment menu",
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuBanner(int total) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.plumDark, AppColors.plum],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: AppColors.plum.withValues(alpha: 0.25),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Big faded spa icon as decoration (bottom right)
            Positioned(
              right: -18,
              bottom: -24,
              child: Icon(
                Icons.spa,
                size: 130,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            // Text
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'YOUR TREATMENT MENU',
                    style: TextStyle(
                      color: AppColors.peach,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    total == 1 ? '1 service live' : '$total services live',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Keep your menu fresh & up to date',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Search bar 
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _query = value),
        decoration: InputDecoration(
          hintText: 'Search services...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                ),
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  // Category filter chips 
  Widget _buildCategoryChips(List<String> categories, String active) {
    final options = ['all', ...categories];

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: options.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final key = options[index];
          final selected = key == active;
          final label =
              key == 'all' ? 'All' : (serviceCategoryLabels[key] ?? key);

          return ChoiceChip(
            label: Text(label),
            avatar: key == 'all'
                ? null
                : Icon(
                    serviceIcons[key],
                    size: 16,
                    color: selected ? Colors.white : AppColors.plum,
                  ),
            selected: selected,
            showCheckmark: false,
            onSelected: (_) => setState(() => _selectedCategory = key),
            selectedColor: AppColors.plum,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: selected ? Colors.white : AppColors.charcoal,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
            side: BorderSide(
              color: selected
                  ? AppColors.plum
                  : AppColors.peach.withValues(alpha: 0.6),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          const Text(
            'Your Services',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.charcoal,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.plum.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count ${count == 1 ? 'item' : 'items'}',
              style: const TextStyle(
                color: AppColors.plum,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// One service card 
class _ServiceCard extends StatelessWidget {
  final ServiceItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ServiceCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final accent = item.color;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.plum.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Coloured stripe on the left
              Container(width: 5, color: accent),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Icon box
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(item.icon, color: accent, size: 26),
                      ),
                      const SizedBox(width: 14),

                      // Category, title, description
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              item.categoryLabel.toUpperCase(),
                              style: TextStyle(
                                color: accent,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.charcoal,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.3,
                                color:
                                    AppColors.charcoal.withValues(alpha: 0.65),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Edit + Delete icons
                      IconButton(
                        tooltip: 'Edit',
                        onPressed: onEdit,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.edit_note,
                          color: AppColors.charcoal.withValues(alpha: 0.6),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Delete',
                        onPressed: onDelete,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.delete_outline,
                          color: AppColors.charcoal.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Shown when there are no services 
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 8, 32, 100),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.peach.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.spa_outlined,
                size: 44, color: AppColors.plum),
          ),
          const SizedBox(height: 16),
          const Text(
            'No services yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.plum,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tap "Add Service" to create your first one.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.charcoal),
          ),
        ],
      ),
    );
  }
}

// Shown when search finds nothing 
class _NoResults extends StatelessWidget {
  final String query;

  const _NoResults({required this.query});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 8, 32, 100),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off, size: 56, color: AppColors.peach),
          const SizedBox(height: 12),
          Text(
            'No services match "$query"',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.charcoal,
            ),
          ),
        ],
      ),
    );
  }
}