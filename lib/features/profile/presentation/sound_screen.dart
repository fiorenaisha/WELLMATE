import 'package:flutter/material.dart';

import '../../../app/app_scope.dart';
import '../../../core/widgets/wm_widgets.dart';
import 'reminders_screen.dart';

/// PRF-05 Sound Settings.
/// "Exercise" mengaktifkan bunyi hitung mundur 3 detik terakhir di player.
class SoundScreen extends StatelessWidget {
  const SoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final activity = AppScope.of(context).activity;
    return WmScaffold(
      streak: false,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: activity,
          builder: (context, _) => ListView(
            children: [
              const ScreenHeader(title: 'Sound Settings'),
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 34),
                child: SettingsCard(
                  rows: [
                    SettingToggleRow(
                      label: 'Exercise',
                      value: activity.exerciseSound,
                      onChanged: activity.setExerciseSound,
                    ),
                    SettingToggleRow(
                      label: 'Welcome & Congrats',
                      value: activity.welcomeSound,
                      onChanged: activity.setWelcomeSound,
                      last: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
