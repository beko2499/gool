import 'package:flutter/material.dart';
import '../../../models/app_info.dart';

class AppSelectorSheet extends StatefulWidget {
  final List<AppInfo> apps;
  final List<String> selectedApps;

  const AppSelectorSheet({
    super.key,
    required this.apps,
    required this.selectedApps,
  });

  @override
  State<AppSelectorSheet> createState() => _AppSelectorSheetState();
}

class _AppSelectorSheetState extends State<AppSelectorSheet> {
  late List<String> _selectedApps;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedApps = List.from(widget.selectedApps);
  }

  @override
  Widget build(BuildContext context) {
    final filteredApps = _getFilteredApps();

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          _buildHeader(),
          _buildSearchBar(),
          _buildQuickSelect(),
          Expanded(
            child: _buildAppList(filteredApps),
          ),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'اختر التطبيقات المحظورة',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  '${_selectedApps.length} تطبيق محدد',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'ابحث عن تطبيق',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
        ),
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
      ),
    );
  }

  Widget _buildQuickSelect() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _selectCommonApps,
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: const Text('التطبيقات الشائعة'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _clearSelection,
              icon: const Icon(Icons.clear_all, size: 18),
              label: const Text('مسح الكل'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppList(List<AppInfo> apps) {
    if (apps.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد تطبيقات',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: apps.length,
      itemBuilder: (context, index) {
        final app = apps[index];
        final isSelected = _selectedApps.contains(app.packageName);

        return CheckboxListTile(
          value: isSelected,
          onChanged: (value) {
            setState(() {
              if (value == true) {
                _selectedApps.add(app.packageName);
              } else {
                _selectedApps.remove(app.packageName);
              }
            });
          },
          title: Text(app.appName),
          subtitle: Text(
            app.packageName,
            style: const TextStyle(fontSize: 12),
          ),
          secondary: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.android),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        );
      },
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: ElevatedButton(
          onPressed: () => Navigator.pop(context, _selectedApps),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
          ),
          child: Text('تأكيد (${_selectedApps.length})'),
        ),
      ),
    );
  }

  List<AppInfo> _getFilteredApps() {
    if (_searchQuery.isEmpty) {
      return widget.apps;
    }

    return widget.apps.where((app) {
      return app.appName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          app.packageName.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  void _selectCommonApps() {
    setState(() {
      _selectedApps.addAll(
        DistractingApp.commonDistractions
            .where((app) => !_selectedApps.contains(app)),
      );
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedApps.clear();
    });
  }
}
