
import 'package:flutter/material.dart';
import 'package:pixie_build_round/services/local_storage_service.dart';

class CustomSearchBar extends StatelessWidget {
  final TextEditingController controller;
  const CustomSearchBar({Key? key, required this.controller}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onTap: () async {
    await LocalStorageService.markFeatureAsUsed();
  },
  onChanged: (value) async {
    await LocalStorageService.markFeatureAsUsed();
  },
      decoration: InputDecoration(
        hintText: 'Search characters...',
        prefixIcon: const Icon(Icons.search, color: Colors.deepPurple),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
