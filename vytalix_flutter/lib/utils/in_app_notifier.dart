import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:google_fonts/google_fonts.dart';

class InAppNotifier {
  static final AudioPlayer _player = AudioPlayer();
  static bool _isAlerting = false;

  static bool get isAlerting => _isAlerting;

  static Future<void> showNotificationAlert(BuildContext context, {required String title, required String message, VoidCallback? onTaken, List<Map<String, String>>? upcomingItems}) async {
    if (_isAlerting) return; // Prevent multiple alerts stacking dialogs
    _isAlerting = true;

    try {
      // Play a standard online alarm beep sound
      await _player.play(UrlSource('https://assets.mixkit.co/active_storage/sfx/2869/2869-preview.mp3'));
    } catch (e) {
      debugPrint('Failed to play audio: $e');
    }

    if (context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) {
          bool isTook = false;
          return StatefulBuilder(
            builder: (context, setStateDialog) {
              return AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                title: Row(
                  children: [
                    const Icon(Icons.alarm, color: Colors.redAccent),
                    const SizedBox(width: 8),
                    Text('Medication Alert!', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.redAccent, fontSize: 16)),
                  ],
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 17)),
                    const SizedBox(height: 8),
                    Text(message, style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600])),
                    if (upcomingItems != null && upcomingItems.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 8),
                      Text('Upcoming Today', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.blueGrey[700])),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 80,
                        child: Scrollbar(
                          child: ListView.builder(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            itemCount: upcomingItems.length,
                            itemBuilder: (ctx, idx) {
                              final item = upcomingItems[idx];
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    const Icon(Icons.circle, size: 6, color: Colors.blueGrey),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(item['title'] ?? '', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500))),
                                    Text(item['time'] ?? '', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600])),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                actions: [

                  TextButton(
                    onPressed: () {
                      _player.stop();
                      _isAlerting = false;
                      Navigator.pop(ctx);
                    },
                    child: Text('Dismiss', style: GoogleFonts.poppins(color: Colors.grey[600])),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      if (isTook) return; // Prevent double taps
                      setStateDialog(() {
                        isTook = true;
                      });
                      await Future.delayed(const Duration(milliseconds: 600)); // Brief feedback delay
                      _player.stop();
                      _isAlerting = false;
                      Navigator.pop(ctx);
                      if (onTaken != null) onTaken();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isTook ? Colors.grey[400] : Colors.green, 
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                    ),
                    child: Text(isTook ? 'Took' : 'Taken', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              );
            }
          );
        },
      );
    }
  }
}
