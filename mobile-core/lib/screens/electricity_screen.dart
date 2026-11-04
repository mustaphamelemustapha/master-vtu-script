import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/services_service.dart';
import '../state/session.dart';
import 'electricity_meter_screen.dart';
import '../widgets/dynamic_brand_loader.dart';


class ElectricityProvider {
  final String discoId;
  final String name;
  final String type; // prepaid or postpaid
  final String imagePath;

  ElectricityProvider({
    required this.discoId,
    required this.name,
    this.type = 'prepaid',
    required this.imagePath,
  });

  ElectricityProvider copyWith({
    String? discoId,
    String? name,
    String? type,
    String? imagePath,
  }) {
    return ElectricityProvider(
      discoId: discoId ?? this.discoId,
      name: name ?? this.name,
      type: type ?? this.type,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}

class ElectricityScreen extends StatefulWidget {
  const ElectricityScreen({super.key});

  @override
  State<ElectricityScreen> createState() => _ElectricityScreenState();
}

class _ElectricityScreenState extends State<ElectricityScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<ElectricityProvider> _allProviders = [];
  List<ElectricityProvider> _filteredProviders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(_onSearch);
    _loadCatalog();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _getDiscoImage(String disco) {
    switch (disco.toLowerCase()) {
      case 'ikeja': return 'assets/images/discos/ikeja.jpeg';
      case 'eko': return 'assets/images/discos/eco.png';
      case 'abuja': return 'assets/images/discos/abuja.png';
      case 'kano': return 'assets/images/discos/kano.jpeg';
      case 'ibadan': return 'assets/images/discos/ibadan.jpeg';
      case 'enugu': return 'assets/images/discos/enugu.jpeg';
      case 'portharcourt': return 'assets/images/discos/portharcout.jpeg';
      case 'kaduna': return 'assets/images/discos/kaduna.jpeg';
      case 'jos': return 'assets/images/discos/jos.jpg';
      case 'aba': return 'assets/images/discos/aba.jpeg';
      case 'benin': return 'assets/images/discos/benin.webp';
      case 'yola': return 'assets/images/discos/yedc.jpeg';
      default: return '';
    }
  }

  String _formatDiscoName(String disco) {
    final mapping = {
      'ikeja': 'Ikeja Electric',
      'eko': 'Eko Electric',
      'abuja': 'Abuja Electric',
      'kano': 'Kano Electric',
      'ibadan': 'Ibadan Electric',
      'enugu': 'Enugu Electric',
      'portharcourt': 'Port Harcourt Electric',
      'kaduna': 'Kaduna Electric',
      'jos': 'Jos Electric',
      'aba': 'Aba Electric',
      'benin': 'Benin Electric',
      'yola': 'Yola Electric',
    };
    final key = disco.toLowerCase();
    if (mapping.containsKey(key)) return mapping[key]!;
    if (disco.isNotEmpty) {
      return '${disco[0].toUpperCase()}${disco.substring(1)} Electric';
    }
    return 'Electricity';
  }

  Future<void> _loadCatalog() async {
    final token = (context.read<SessionController>().token ?? '').trim();
    if (token.isEmpty) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    
    try {
      final data = await ServicesService(token: token).getCatalog();
      final raw = data['electricity_discos'];
      
      List<ElectricityProvider> providers = [];
      if (raw is List && raw.isNotEmpty) {
        for (var e in raw) {
          final disco = e.toString().trim().toLowerCase();
          if (disco.isNotEmpty) {
            providers.add(ElectricityProvider(
              discoId: disco,
              name: _formatDiscoName(disco),
              type: 'prepaid',
              imagePath: _getDiscoImage(disco),
            ));
          }
        }
      }
      
      // If backend failed to return discos, provide fallbacks
      if (providers.isEmpty) {
        final fallbacks = ['aba', 'abuja', 'benin', 'eko', 'enugu', 'ibadan', 'ikeja', 'jos', 'kaduna', 'kano', 'portharcourt', 'yola'];
        for (var disco in fallbacks) {
          providers.add(ElectricityProvider(
            discoId: disco,
            name: _formatDiscoName(disco),
            type: 'prepaid',
            imagePath: _getDiscoImage(disco),
          ));
        }
      }

      // Sort alphabetically like screenshot
      providers.sort((a, b) => a.name.compareTo(b.name));

      if (mounted) {
        setState(() {
          _allProviders = providers;
          _filteredProviders = providers;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _onSearch() {
    final query = _searchCtrl.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredProviders = _allProviders;
      } else {
        _filteredProviders = _allProviders.where((p) {
          return p.name.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  void _selectProvider(ElectricityProvider provider) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ElectricityMeterScreen(provider: provider),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F141E) : const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: isDark ? Colors.white : Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Electricity',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.receipt_long, color: Theme.of(context).primaryColor),
            onPressed: () {}, // Optional: history
          )
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E2638) : const Color(0xFFEBEFF4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: _searchCtrl,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black,
                    fontSize: 15,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search all billers',
                    hintStyle: TextStyle(
                      color: isDark ? Colors.white54 : Colors.black45,
                      fontSize: 15,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: isDark ? Colors.white54 : Colors.black45,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
              ),
            ),
            
            Expanded(
              child: _loading 
                ? const Center(child: DynamicBrandLoader(size: 80.0))
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    itemCount: _filteredProviders.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final p = _filteredProviders[index];
                      return Container(
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E2638) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.04),
                          ),
                          boxShadow: isDark
                              ? []
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.02),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => _selectProvider(p),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      color: isDark ? const Color(0xFF141923) : const Color(0xFFF3F4F6),
                                      border: Border.all(
                                        color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.04),
                                      ),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: p.imagePath.isNotEmpty
                                          ? Image.asset(
                                              p.imagePath,
                                              fit: BoxFit.cover,
                                              errorBuilder: (c, e, s) => Center(
                                                child: Icon(Icons.bolt_rounded, color: Theme.of(context).primaryColor, size: 26),
                                              ),
                                            )
                                          : Center(
                                              child: Icon(Icons.bolt_rounded, color: Theme.of(context).primaryColor, size: 26),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          p.name,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: isDark ? Colors.white : Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Prepaid & Postpaid Available',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w400,
                                            color: isDark ? Colors.white38 : Colors.black38,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF3F4F6),
                                    ),
                                    child: Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      color: isDark ? Colors.white54 : Colors.black45,
                                      size: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    ),);
  }
}
