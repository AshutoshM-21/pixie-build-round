
import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/character_chip.dart';
import '../widgets/search_bar.dart';
import '../../data/dummy_characters.dart';
import '../../../../services/local_storage_service.dart';
import '../overlays/feature_highlight_overlay.dart';

class CastCharacterPage extends StatefulWidget {
  const CastCharacterPage({Key? key}) : super(key: key);

  @override
  State<CastCharacterPage> createState() => _CastCharacterPageState();
}

class _CastCharacterPageState extends State<CastCharacterPage> with SingleTickerProviderStateMixin{
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey _searchKey = GlobalKey();
  final GlobalKey _chipsKey = GlobalKey();

  bool _showOverlay = false;
  bool _visible = false;
  Rect _highlightRect = Rect.zero;
  String _message = "";
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(reverse: true);

  _pulseAnimation = Tween<double>(begin: 1.0, end: 1.015).animate(
  CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkIfShowHighlight());
    
  }

  ///  to show feature highlight
  Future<void> _checkIfShowHighlight() async {
    final used = await LocalStorageService.isFeatureUsed();
    final count = await LocalStorageService.getLaunchCount();

    // Only show overlay if user hasn't interacted and launch count < 2
    if (!used && count < 2) {
      _showSearchHighlight();
      await LocalStorageService.incrementLaunchCount();
    }
  }

  /// ✨ Highlight the search bar
  void _showSearchHighlight() {
    final renderBox = _searchKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final position = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    final topPadding = MediaQuery.of(context).padding.top;
    const double appBarHeight = kToolbarHeight;

    // Fine-tuning for spotlight position
    const double topOffset = -8;
    const double leftOffset = -18;
    const double extraWidth = 20;
    const double extraHeight = 10;

    final correctedTop = position.dy - topPadding - appBarHeight + topOffset;

    setState(() {
      _highlightRect = Rect.fromLTWH(
        position.dx + leftOffset,
        correctedTop,
        size.width + extraWidth,
        size.height + extraHeight,
      );
      _message = "👉 Search your favourite character!";
      _showOverlay = true;
      _visible = true;
    });

    Future.delayed(const Duration(seconds: 4), _fadeToNextHighlight);
  }

  ///  Move spotlight to the first chip
  void _fadeToNextHighlight() {
    setState(() => _visible = false);

    Timer(const Duration(milliseconds: 600), () {
      final chipsRenderBox = _chipsKey.currentContext?.findRenderObject() as RenderBox?;
      if (chipsRenderBox == null) return;

      final position = chipsRenderBox.localToGlobal(Offset.zero);
      final chipContainerSize = chipsRenderBox.size;

      // Fine-tuning spotlight for chip
      const double topOffset = 6;
      const double leftOffset = 4;
      const double extraWidth = 10;
      const double extraHeight = -1;

      final firstChipWidth = (chipContainerSize.width / 3) + extraWidth;
      const firstChipHeight = 50 + extraHeight;

      setState(() {
        _highlightRect = Rect.fromLTWH(
          position.dx + leftOffset,
          position.dy + topOffset,
          firstChipWidth,
          firstChipHeight,
        );
        _message = "👉 Long press any character to know more!";
        _visible = true;
      });

      Future.delayed(const Duration(seconds: 4), _closeOverlay);
    });
  }

  /// 🧩 Close overlay smoothly
  void _closeOverlay() {
    
    setState(() => _visible = false);
    Timer(const Duration(milliseconds: 600), () {
      setState(() => _showOverlay = false);
    });
  }

  /// ✅ When user interacts with new features, disable future highlights
  Future<void> _onFeatureUsed() async {
    await LocalStorageService.markFeatureAsUsed();
    if (mounted) setState(() => _showOverlay = false);
  }

  @override
void dispose() {
  _pulseController.dispose();
  super.dispose();
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF5FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const Icon(Icons.arrow_back, color: Colors.deepPurple),
        title: const Text(
          'Cast a character',
          style: TextStyle(
            color: Colors.deepPurple,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),

      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  key: _searchKey,
                  child: CustomSearchBar(
                    controller: _searchController,
                  
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Select one',
                  style: TextStyle(fontSize: 18, color: Colors.black54),
                ),
                const SizedBox(height: 10),
                Expanded(
                  key: _chipsKey,
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: characters
                          .map((c) => CharacterChip(
                                label: c['name']!,
                                emoji: c['emoji']!,
                                onPressed: () {},
                                onLongPress: _onFeatureUsed,
                              ))
                          .toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    await LocalStorageService.resetFeatureHighlight();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Feature highlight reset!'),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),

          // Overlay with spotlight
          if (_showOverlay)
  AnimatedOpacity(
    opacity: _visible ? 1.0 : 0.0,
    duration: const Duration(milliseconds: 400),
    child: ScaleTransition(
      scale: _pulseAnimation, // 👈 Added pulse animation here
      child: FeatureHighlightOverlay(
        message: _message,
        highlightRect: _highlightRect,
        onDismiss: _closeOverlay,
        visible: _visible,
      ),
    ),
  ),
        ],
      ),
    );
  }
}
