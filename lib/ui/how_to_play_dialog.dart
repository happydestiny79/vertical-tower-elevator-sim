import 'package:flutter/material.dart';

/// A short, clear "how to play" explanation shared by the menu and the round.
class HowToPlayDialog extends StatelessWidget {
  const HowToPlayDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('How to play'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('You run the elevator in a 10-floor tower.'),
            const SizedBox(height: 10),
            const Text('• Tap any floor to send the car there.'),
            const SizedBox(height: 4),
            const Text('• The car picks up people waiting on that floor (up to 4 at a time).'),
            const SizedBox(height: 4),
            const Text('• It drops them at their destination — each delivery counts.'),
            const SizedBox(height: 4),
            const Text('• Deliver 12 people before the 60-second timer runs out.'),
            const SizedBox(height: 10),
            const Text(
              'Tip: the floor with waiting people nearest the car is highlighted. '
              'Tap it to send the car there.',
              style: TextStyle(color: Color(0xFFB3BDE0)),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Got it'),
        ),
      ],
    );
  }
}

Future<void> showHowToPlay(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const HowToPlayDialog(),
  );
}