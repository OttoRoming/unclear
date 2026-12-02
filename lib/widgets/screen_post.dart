import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:unclear/widgets/marker_map.dart';
import "../services/post_service.dart";
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class ScreenPost extends StatefulWidget {
  const ScreenPost({super.key, required this.goToExplore});

  final VoidCallback goToExplore;

  @override
  State<ScreenPost> createState() => _ScreenPostState();
}

class _ScreenPostState extends State<ScreenPost> {
  final _postService = PostService();

  final _postFormKey = GlobalKey<FormState>();

  LatLng? _position;

  final _messageController = TextEditingController();
  final _drinkController = TextEditingController();

  String? _validateMessage(String? value) {
    final message = value?.trim() ?? '';
    if (message.isEmpty) {
      return 'Enter a message.';
    }
    return null;
  }

  String? _validateDrink(String? value) {
    final drink = value?.trim() ?? '';
    if (drink.isEmpty) {
      return 'Enter a drink.';
    }
    return null;
  }

  // https://pub.dev/packages/geolocator
  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'Location permissions are permanently denied, we cannot request permissions.',
      );
    }

    return await Geolocator.getCurrentPosition();
  }

  void _changeSharePosition(bool value) async {
    if (!value) {
      setState(() {
        _position = null;
      });
      return;
    }

    try {
      final pos = await _determinePosition();
      setState(() {
        _position = LatLng(pos.latitude, pos.longitude);
      });
    } catch (e) {
      setState(() {
        _position = null;
      });

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _onPostPressed() async {
    if (!_postFormKey.currentState!.validate()) {
      return;
    }

    await _postService.createPost(
      message: _messageController.text.trim(),
      drink: _drinkController.text.trim(),
      location: _position,
    );

    if (!mounted) {
      return;
    }

    _messageController.clear();
    _drinkController.clear();
    widget.goToExplore();
    // await _loadPosts();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _postFormKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      labelText: 'Message',
                      alignLabelWithHint: true,
                    ),
                    minLines: 3,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    validator: _validateMessage,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _drinkController,
                    decoration: const InputDecoration(labelText: 'Drink'),
                    textInputAction: TextInputAction.done,
                    validator: _validateDrink,
                    onFieldSubmitted: (_) => _onPostPressed(),
                  ),
                  const SizedBox(height: 24),
                  SwitchListTile(
                    title: const Text("Share position"),
                    value: _position != null,
                    onChanged: _changeSharePosition,
                  ),
                  SizedBox(
                    height: 240,
                    child: _position == null
                        ? Icon(Icons.gps_off_outlined)
                        : MarkerMap(position: _position!),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _onPostPressed,
                    icon: const Icon(Icons.send),
                    label: const Text('Post'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
