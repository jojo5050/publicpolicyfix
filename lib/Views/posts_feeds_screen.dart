import 'package:flutter/material.dart';

import '../AuthManagers/auth_repo.dart';
import '../Models/post_model.dart';
import '../l10n/app_localizations.dart';

class _Palette {
  static const navyDark = Color(0xFF091524);
  static const navyCard = Color(0xFF0F2137);
  static const navyBorder = Color(0xFF1E3A5F);
  static const gold = Color(0xFFF39C12);
  static const goldLight = Color(0xFFF5B041);
  static const white = Color(0xFFFFFFFF);
  static const textMuted = Color(0xFFCBD5E1);
}

class PostsFeedScreen extends StatefulWidget {
  final String? initialCategorySlug;
  final List<PostCategory> categories;

  const PostsFeedScreen({
    super.key,
    this.initialCategorySlug,
    this.categories = const [],
  });

  @override
  State<PostsFeedScreen> createState() => _PostsFeedScreenState();
}

class _PostsFeedScreenState extends State<PostsFeedScreen> {
  final AuthRepo _authRepo = AuthRepo();
  final TextEditingController _searchController = TextEditingController();

  late List<PostCategory> _categories;
  String? _selectedCategory;
  final List<PostItem> _posts = [];

  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _categories = List.of(widget.categories);
    _selectedCategory = widget.initialCategorySlug;
    _initLoad();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initLoad() async {
    if (_categories.isEmpty) {
      final res = await _authRepo.getPostCategories();
      if (res != null && res.statusCode == 200 && res.data is Map) {
        final List rawList = (res.data['categories'] as List?) ?? [];
        _categories = rawList
            .map((item) => PostCategory.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
    }
    await _loadPosts(reset: true);
  }

  Future<void> _loadPosts({bool reset = false}) async {
    if (reset) {
      setState(() {
        _isLoading = true;
        _error = null;
        _currentPage = 1;
        _hasMore = true;
      });
    } else {
      if (_isLoadingMore || !_hasMore) return;
      setState(() => _isLoadingMore = true);
    }

    final response = await _authRepo.getPosts(
      category: _selectedCategory,
      search: _searchController.text,
      page: reset ? 1 : _currentPage + 1,
    );

    if (!mounted) return;

    if (response != null && response.statusCode == 200 && response.data is Map) {
      final List rawPosts = (response.data['data'] as List?) ?? [];
      final fetched = rawPosts
          .map((item) => PostItem.fromJson(Map<String, dynamic>.from(item)))
          .toList();
      final meta = Map<String, dynamic>.from((response.data['meta'] as Map?) ?? {});

      setState(() {
        if (reset) _posts.clear();
        _posts.addAll(fetched);
        _currentPage = (meta['current_page'] as num?)?.toInt() ?? 1;
        _hasMore = meta['has_more'] == true;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } else {
      setState(() {
        _error = 'Unable to load posts. Please try again.';
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _Palette.navyDark,
      appBar: AppBar(
        backgroundColor: _Palette.navyCard,
        foregroundColor: _Palette.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: _Palette.gold),
        title: Text(
          AppLocalizations.of(context)!.post_publications,
          style: TextStyle(
            color: _Palette.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        children: [
          // Search Input
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: _Palette.white),
              cursorColor: _Palette.gold,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _loadPosts(reset: true),
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.search_articles_projects,
                hintStyle: const TextStyle(color: _Palette.textMuted, fontSize: 14),
                filled: true,
                fillColor: _Palette.navyCard,
                prefixIcon: const Icon(Icons.search, color: _Palette.gold),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear, color: _Palette.textMuted),
                  onPressed: () {
                    _searchController.clear();
                    _loadPosts(reset: true);
                  },
                )
                    : null,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _Palette.navyBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _Palette.gold, width: 1.5),
                ),
              ),
            ),
          ),

          // Category Chips
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: const Text('All'),
                    selected: _selectedCategory == null,
                    backgroundColor: _Palette.navyCard,
                    selectedColor: _Palette.gold,
                    side: BorderSide(
                      color: _selectedCategory == null ? _Palette.gold : _Palette.navyBorder,
                    ),
                    labelStyle: TextStyle(
                      color: _selectedCategory == null ? _Palette.navyDark : _Palette.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    onSelected: (_) {
                      setState(() => _selectedCategory = null);
                      _loadPosts(reset: true);
                    },
                  ),
                ),
                ..._categories.map((cat) {
                  final isSelected = _selectedCategory == cat.slug;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(cat.label),
                      selected: isSelected,
                      backgroundColor: _Palette.navyCard,
                      selectedColor: _Palette.gold,
                      side: BorderSide(
                        color: isSelected ? _Palette.gold : _Palette.navyBorder,
                      ),
                      labelStyle: TextStyle(
                        color: isSelected ? _Palette.navyDark : _Palette.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedCategory = cat.slug);
                        _loadPosts(reset: true);
                      },
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Feed Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: _Palette.gold))
                : _error != null
                ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: _Palette.white),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _Palette.gold,
                        foregroundColor: _Palette.navyDark,
                      ),
                      onPressed: () => _loadPosts(reset: true),
                      child: const Text('Retry', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            )
                : _posts.isEmpty
                ? Center(
              child: Text(
                 AppLocalizations.of(context)!.no_published_post_found,
                style: TextStyle(color: _Palette.textMuted, fontSize: 14),
              ),
            )
                : RefreshIndicator(
              color: _Palette.gold,
              backgroundColor: _Palette.navyCard,
              onRefresh: () => _loadPosts(reset: true),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _posts.length + (_hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _posts.length) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Center(
                        child: TextButton(
                          onPressed: () => _loadPosts(reset: false),
                          child: _isLoadingMore
                              ? const CircularProgressIndicator(color: _Palette.gold)
                              : Text(
                             AppLocalizations.of(context)!.load_more,
                            style: TextStyle(color: _Palette.gold, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    );
                  }

                  final post = _posts[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: _Palette.navyCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _Palette.navyBorder),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PostDetailScreen(
                            slug: post.slug,
                            initialPost: post,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (post.coverImage != null)
                            Image.network(
                              post.coverImage!,
                              height: 170,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: _Palette.gold.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        post.categoryLabel,
                                        style: const TextStyle(
                                          color: _Palette.goldLight,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      post.formattedDate,
                                      style: const TextStyle(color: _Palette.textMuted, fontSize: 12),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  post.title,
                                  style: const TextStyle(
                                    color: _Palette.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  post.excerpt,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: _Palette.textMuted, fontSize: 13, height: 1.4),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${post.country} • ${post.authorName}',
                                      style: const TextStyle(color: _Palette.textMuted, fontSize: 12),
                                    ),
                                    const Text(
                                      'Read →',
                                      style: TextStyle(
                                        color: _Palette.gold,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PostDetailScreen extends StatefulWidget {
  final String slug;
  final PostItem? initialPost;

  const PostDetailScreen({super.key, required this.slug, this.initialPost});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final AuthRepo _authRepo = AuthRepo();
  PostItem? _post;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _post = widget.initialPost;
    _fetchFullPost();
  }

  Future<void> _fetchFullPost() async {
    final response = await _authRepo.getPostDetail(widget.slug);
    if (!mounted) return;

    if (response != null && response.statusCode == 200 && response.data is Map) {
      final rawPost = Map<String, dynamic>.from((response.data['post'] as Map?) ?? {});
      setState(() {
        _post = PostItem.fromJson(rawPost);
        _loading = false;
      });
    } else {
      setState(() {
        _error = 'Unable to load article.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = _post;
    return Scaffold(
      backgroundColor: _Palette.navyDark,
      appBar: AppBar(
        backgroundColor: _Palette.navyCard,
        foregroundColor: _Palette.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: _Palette.gold),
        title: Text(
          post?.categoryLabel ?? 'Article',
          style: const TextStyle(color: _Palette.white, fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
      body: _loading && post == null
          ? const Center(child: CircularProgressIndicator(color: _Palette.gold))
          : _error != null && post == null
          ? Center(child: Text(_error!, style: const TextStyle(color: _Palette.white)))
          : post == null
          ? const Center(child: Text('Post not found.', style: TextStyle(color: _Palette.textMuted)))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _Palette.navyCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _Palette.navyBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (post.coverImage != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    post.coverImage!,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                post.title,
                style: const TextStyle(
                  color: _Palette.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${post.authorName} • ${post.country} • ${post.formattedDate}',
                style: const TextStyle(color: _Palette.goldLight, fontSize: 12, fontWeight: FontWeight.w500),
              ),
              const Divider(height: 24, color: _Palette.navyBorder),
              if (_loading)
                const LinearProgressIndicator(color: _Palette.gold, backgroundColor: _Palette.navyDark)
              else
                Text(
                  post.bodyText ?? post.excerpt,
                  style: const TextStyle(color: _Palette.white, fontSize: 15, height: 1.65),
                ),
            ],
          ),
        ),
      ),
    );
  }
}