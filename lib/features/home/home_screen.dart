import 'dart:async';

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../../core/performance/list_memo.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/geo_utils.dart';
import '../../models/app_category.dart';
import '../../models/artisan.dart';
import '../../models/artisan_search_filters.dart';
import '../../models/search_suggestion.dart';
import '../../models/user_location.dart';
import '../../services/deep_link_service.dart';
import '../../services/location_service.dart';
import '../../state/app_state.dart';
import '../../widgets/favorite_artisan_card.dart';
import '../../widgets/shared_ui.dart';
import '../../widgets/ux_helpers.dart';
import 'artisan_detail_screen.dart';
import 'widgets/artisan_cta_banner.dart';
import 'widgets/category_selector.dart';
import 'widgets/home_top_section.dart';
import 'widgets/map_section.dart';
import 'widgets/search_filters_sheet.dart';
import 'widgets/search_suggestions_panel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.onOpenVoice,
    this.onOpenProfile,
    this.onBecomeArtisan,
  });

  final VoidCallback? onOpenVoice;
  final VoidCallback? onOpenProfile;
  final VoidCallback? onBecomeArtisan;

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  bool _aroundMeActive = false;
  UserLocationData? _userLocation;
  String? _selectedCategorySlug;
  String _selectedCategoryLabel = 'Tous';
  String _searchQuery = '';
  List<Artisan>? _remoteSearchResults;
  List<SearchSuggestion> _suggestions = const [];
  Timer? _searchDebounce;
  Timer? _suggestDebounce;
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _filteredMemo = ListMemo<List<Artisan>>();

  ArtisanSearchFilters _filters = ArtisanSearchFilters.none;
  int? _highlightArtisanId;

  double? get _apiRadiusKm =>
      _filters.proximityEnabled ? _filters.radiusKm : null;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _searchFocusNode.addListener(_onSearchFocusChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pending = DeepLinkService.instance.pendingMetierId;
      if (pending != null) openCommerceFromLink(pending);
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _suggestDebounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchFocusNode.removeListener(_onSearchFocusChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchFocusChanged() {
    if (!_searchFocusNode.hasFocus && mounted) {
      setState(() => _suggestions = const []);
    }
  }

  void _onSearchChanged() {
    _searchDebounce?.cancel();
    _suggestDebounce?.cancel();

    final trimmed = _searchController.text.trim();
    if (trimmed.length < 2) {
      if (_searchQuery.isNotEmpty ||
          _remoteSearchResults != null ||
          _suggestions.isNotEmpty) {
        setState(() {
          _searchQuery = '';
          _remoteSearchResults = null;
          _suggestions = const [];
          _filteredMemo.invalidate();
        });
        if (_selectedCategorySlug != null) {
          _fetchCategoryResults();
        }
      }
      return;
    }

    _suggestDebounce = Timer(const Duration(milliseconds: 300), () async {
      if (!mounted) return;
      final current = _searchController.text.trim();
      if (current.length < 2) return;
      final suggestions =
          await context.read<AppState>().fetchSearchSuggestions(current);
      if (!mounted || _searchController.text.trim() != current) return;
      setState(() => _suggestions = suggestions);
    });

    _searchDebounce = Timer(const Duration(milliseconds: 450), () async {
      if (!mounted) return;
      final current = _searchController.text.trim();
      if (current.length < 2) return;
      final results = await context.read<AppState>().searchArtisansRemote(
            query: current,
            categorySlug: _selectedCategorySlug,
            radiusKm: _apiRadiusKm,
          );
      if (!mounted || _searchController.text.trim() != current) return;
      setState(() {
        _searchQuery = current;
        _remoteSearchResults = results;
        _filteredMemo.invalidate();
      });
    });
  }

  Future<void> _refreshRemoteResults({String? query}) async {
    final results = await context.read<AppState>().searchArtisansRemote(
          query: query ?? _searchQuery,
          categorySlug: _selectedCategorySlug,
          radiusKm: _apiRadiusKm,
        );
    if (!mounted) return;
    setState(() {
      _remoteSearchResults = results;
      _filteredMemo.invalidate();
    });
  }

  Future<void> _fetchCategoryResults() => _refreshRemoteResults();

  Future<void> _openFilters() async {
    final applied = await showSearchFiltersSheet(context, initial: _filters);
    if (!mounted || applied == null) return;
    setState(() {
      _filters = applied;
      _filteredMemo.invalidate();
    });
    if (applied.proximityEnabled) {
      final result = await LocationService.getCurrentLocation();
      if (mounted && result.location != null) {
        setState(() {
          _aroundMeActive = true;
          _userLocation = result.location;
        });
      }
    }
    await _refreshRemoteResults();
  }

  /// Ouverture depuis un lien partagé (WhatsApp) : carte + résultat mis en avant.
  Future<void> openCommerceFromLink(int id) async {
    DeepLinkService.instance.pendingMetierId = null;
    final state = context.read<AppState>();
    var artisan = state.artisanById(id);
    artisan ??= await state.getArtisanById(id);
    if (!mounted || artisan == null) {
      AppSnackBar.error(context, 'Commerce introuvable.');
      return;
    }

    setState(() {
      _highlightArtisanId = id;
      _aroundMeActive = true;
      _userLocation = UserLocationData(
        position: artisan!.position,
        locality: artisan.location,
      );
      _remoteSearchResults = null;
      _filteredMemo.invalidate();
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryGreen,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
          content: Text(
            '${artisan.name} — ouvrir la fiche ?',
            style: const TextStyle(color: AppColors.white),
          ),
          action: SnackBarAction(
            label: 'Voir',
            textColor: AppColors.white,
            onPressed: () => _openDetail(artisan!),
          ),
        ),
      );
  }

  List<Artisan> _computeFiltered(List<Artisan> artisans) {
    final source = _remoteSearchResults ?? artisans;
    final usingRemote = _remoteSearchResults != null;
    final key = Object.hash(
      source,
      _selectedCategorySlug,
      _searchQuery,
      _aroundMeActive,
      _userLocation?.position.latitude,
      _userLocation?.position.longitude,
      usingRemote,
      _filters.minRating,
      _filters.proximityEnabled,
      _filters.radiusKm,
      _highlightArtisanId,
    );
    return _filteredMemo.get(key, () {
      final q = _searchQuery.trim().toLowerCase();
      var list = source.where((a) {
        final matchesQuery = usingRemote ||
            q.isEmpty ||
            a.name.toLowerCase().contains(q) ||
            a.category.toLowerCase().contains(q) ||
            a.location.toLowerCase().contains(q) ||
            a.description.toLowerCase().contains(q);
        if (!matchesQuery) return false;
        if (_filters.minRating > 0) {
          if (a.reviewCount == 0) return false;
          if (a.rating < _filters.minRating) return false;
        }
        return true;
      }).toList();
      if (_aroundMeActive && _userLocation != null) {
        list = sortArtisansByDistance(list, _userLocation!.position);
      }
      if (_highlightArtisanId != null) {
        final idx = list.indexWhere((a) => a.id == _highlightArtisanId);
        if (idx > 0) {
          final pinned = list.removeAt(idx);
          list.insert(0, pinned);
        }
      }
      return List<Artisan>.from(list);
    });
  }

  void _applySuggestion(SearchSuggestion suggestion) {
    AppHaptics.selection();
    _searchFocusNode.unfocus();
    setState(() => _suggestions = const []);

    if (suggestion.isCategory) {
      setState(() {
        _selectedCategorySlug =
            suggestion.value.isEmpty ? null : suggestion.value;
        _selectedCategoryLabel = suggestion.label;
        _searchController.clear();
        _searchQuery = '';
        _filteredMemo.invalidate();
      });
      _fetchCategoryResults();
      return;
    }

    _searchController.text = suggestion.value;
    _searchController.selection = TextSelection.collapsed(
      offset: suggestion.value.length,
    );
  }

  void _onAroundMeChanged(bool active, UserLocationData? userLocation) {
    setState(() {
      _aroundMeActive = active;
      _userLocation = userLocation;
      _filteredMemo.invalidate();
    });
  }

  void applyCategoryFilter(String category) {
    setState(() {
      _selectedCategoryLabel = category;
      _remoteSearchResults = null;
      _filteredMemo.invalidate();
    });
  }

  void _onCategorySelected(AppCategory category) {
    AppHaptics.selection();
    setState(() {
      _selectedCategorySlug = category.slug.isEmpty ? null : category.slug;
      _selectedCategoryLabel = category.label;
      _remoteSearchResults = null;
      _filteredMemo.invalidate();
    });
    _fetchCategoryResults();
  }

  void _openDetail(Artisan artisan) {
    if (artisan.id == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ArtisanDetailScreen(artisanId: artisan.id!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width * 0.041;
    final bottomNavSpace = width * 0.22 + MediaQuery.paddingOf(context).bottom;
    final whiteOverlap = width * 0.038;
    final topRadius = width * 0.075;
    final searchHeight = width * 0.115;
    final searchLift = searchHeight * 0.38;
    final showSuggestions =
        _searchFocusNode.hasFocus && _suggestions.isNotEmpty;
    final typedQuery = _searchController.text.trim();
    final searchPending = typedQuery.length >= 2 &&
        (_remoteSearchResults == null || typedQuery != _searchQuery);

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: -whiteOverlap,
              child: Container(
                height: whiteOverlap + topRadius,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(topRadius),
                    topRight: Radius.circular(topRadius),
                  ),
                ),
              ),
            ),
            HomeTopSection(
              searchController: _searchController,
              searchFocusNode: _searchFocusNode,
              onVoiceTap: widget.onOpenVoice,
              onProfileTap: widget.onOpenProfile,
            ),
            if (showSuggestions)
              Positioned(
                left: horizontalPadding,
                right: horizontalPadding,
                top: width * 0.28 - searchLift,
                child: SearchSuggestionsPanel(
                  suggestions: _suggestions,
                  onSelected: _applySuggestion,
                ),
              ),
          ],
        ),
        Expanded(
          child: ColoredBox(
            color: AppColors.white,
            child: Selector<AppState, List<Artisan>>(
              selector: (_, state) => state.artisans,
              builder: (context, artisans, _) {
                final filtered = _computeFiltered(artisans);
                final mapArtisans = searchPending ? artisans : filtered;

                return RefreshIndicator(
                  color: AppColors.primaryGreen,
                  onRefresh: () => context.read<AppState>().refresh(),
                  child: CustomScrollView(
                    key: const PageStorageKey<String>('home_scroll'),
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    slivers: [
                      SliverToBoxAdapter(
                        child: SizedBox(height: width * 0.04),
                      ),
                      SliverToBoxAdapter(
                        child: CategorySelector(
                          onCategorySelected: _onCategorySelected,
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: RepaintBoundary(
                          child: MapSection(
                            artisans: artisans,
                            mapArtisans: mapArtisans,
                            userLocation: _userLocation,
                            selectedArtisanId: _highlightArtisanId,
                            onAroundMeChanged: _onAroundMeChanged,
                            onArtisanTap: _openDetail,
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          16,
                          horizontalPadding,
                          0,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  searchPending
                                      ? 'Recherche en cours…'
                                      : _highlightArtisanId != null
                                          ? 'Commerce partagé'
                                          : _searchQuery.trim().isNotEmpty
                                              ? '${filtered.length} résultat${filtered.length > 1 ? 's' : ''}'
                                              : _aroundMeActive ||
                                                      _filters.proximityEnabled
                                                  ? 'Commerces à proximité'
                                                  : 'Artisans proches',
                                  style: TextStyle(
                                    fontSize: width * 0.042,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  IconButton(
                                    onPressed: _openFilters,
                                    icon: Icon(
                                      Iconsax.filter,
                                      color: AppColors.primaryGreen,
                                      size: width * 0.055,
                                    ),
                                    tooltip: 'Filtres',
                                  ),
                                  if (_filters.isActive)
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: AppColors.accentOrange,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text(
                                          '${_filters.activeCount}',
                                          style: const TextStyle(
                                            color: AppColors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (filtered.isEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: horizontalPadding,
                            ),
                            child: AppEmptyState(
                              icon: _searchQuery.trim().isNotEmpty
                                  ? Iconsax.search_normal_1
                                  : Iconsax.location,
                              title: _searchQuery.trim().isNotEmpty
                                  ? 'Aucun artisan trouvé'
                                  : 'Aucun artisan ici',
                              subtitle: _searchQuery.trim().isNotEmpty
                                  ? 'Essayez un autre mot-clé ou changez de catégorie.'
                                  : _selectedCategorySlug != null
                                      ? 'Aucun $_selectedCategoryLabel dans cette zone.'
                                      : 'Aucun artisan disponible pour le moment.',
                              actionLabel: _searchQuery.trim().isNotEmpty
                                  ? 'Effacer la recherche'
                                  : widget.onOpenVoice != null
                                      ? 'Parler pour trouver'
                                      : null,
                              onAction: _searchQuery.trim().isNotEmpty
                                  ? _searchController.clear
                                  : widget.onOpenVoice,
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            12,
                            horizontalPadding,
                            0,
                          ),
                          sliver: SliverList.builder(
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final artisan = filtered[index];
                              return FavoriteArtisanCard(
                                artisan: artisan,
                                distanceLabel: distanceLabelFor(
                                  artisan,
                                  _userLocation?.position,
                                ),
                                onTap: () => _openDetail(artisan),
                              );
                            },
                          ),
                        ),
                      SliverToBoxAdapter(
                        child: ArtisanCtaBanner(
                          onAddBusiness: widget.onBecomeArtisan,
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: SizedBox(height: bottomNavSpace),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
