
import 'package:flutter/material.dart';
import 'package:pixie_build_round/services/local_storage_service.dart';

class CharacterChip extends StatelessWidget {
  final String label;
  final String emoji;
  final VoidCallback onPressed;
  final VoidCallback onLongPress;

  const CharacterChip({
    Key? key,
    required this.label,
    required this.emoji,
    required this.onPressed,
    required this.onLongPress,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    
    return InkWell(
      onTap: onPressed,
      onLongPress: () async => await LocalStorageService.markFeatureAsUsed(),
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black12.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Text("$label $emoji",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      ),
    );
  }
}
