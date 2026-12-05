import 'package:flutter/material.dart';

import '../../../app/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';

/// PRF-04 Reminders: toggle, hari, jam.
///
/// Pengaturan disimpan di perangkat. Notifikasi sistem belum dijadwalkan
/// (butuh plugin notifikasi lokal), jadi layar ini menyimpan preferensi saja.
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  static const List<String> _days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  Future<void> _pickDays(BuildContext context) async {
    final activity = AppScope.of(context).activity;
    final selected = Set<int>.from(activity.reminders.days);
    final result = await showModalBottomSheet<Set<int>>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Days', style: AppText.m(16, weight: FontWeight.w700)),
                const SizedBox(height: 8),
                for (var i = 0; i < 7; i++)
                  CheckboxListTile(
                    value: selected.contains(i),
                    activeColor: AppColors.button,
                    checkColor: Colors.black,
                    title: Text(_days[i], style: AppText.i(15)),
                    onChanged: (v) => setLocal(() {
                      if (v == true) {
                        selected.add(i);
                      } else {
                        selected.remove(i);
                      }
                    }),
                  ),
                const SizedBox(height: 8),
                PrimaryButton(label: 'Simpan', onPressed: () => Navigator.pop(ctx, selected)),
              ],
            ),
          ),
        ),
      ),
    );
    if (result == null) return;
    await activity.updateReminders((r) => r.days = result.toList()..sort());
  }

  Future<void> _pickTime(BuildContext context) async {
    final activity = AppScope.of(context).activity;
    final r = activity.reminders;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: r.hour, minute: r.minute),
    );
    if (picked == null) return;
    await activity.updateReminders((r) {
      r.hour = picked.hour;
      r.minute = picked.minute;
    });
  }

  @override
  Widget build(BuildContext context) {
    final activity = AppScope.of(context).activity;
    return WmScaffold(
      streak: false,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: activity,
          builder: (context, _) {
            final r = activity.reminders;
            final days = r.days.isEmpty ? '-' : r.days.map((d) => _days[d]).join(', ');
            return ListView(
              children: [
                const ScreenHeader(title: 'Reminders'),
                const SizedBox(height: 30),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 34),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1A),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        _SettingRow(
                          label: 'WorkOut Notifications',
                          trailing: WmSwitch(
                            value: r.enabled,
                            label: 'WorkOut Notifications',
                            onChanged: (v) => activity.updateReminders((s) => s.enabled = v),
                          ),
                        ),
                        _SettingRow(
                          label: 'Days',
                          enabled: r.enabled,
                          onTap: r.enabled ? () => _pickDays(context) : null,
                          trailing: Text(days, style: AppText.m(11, color: AppColors.textMuted)),
                        ),
                        _SettingRow(
                          label: 'Time',
                          enabled: r.enabled,
                          last: true,
                          onTap: r.enabled ? () => _pickTime(context) : null,
                          trailing: Text(
                            '${twoDigits(r.hour)}.${twoDigits(r.minute)}',
                            style: AppText.m(11, color: AppColors.textMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.label,
    required this.trailing,
    this.onTap,
    this.last = false,
    this.enabled = true,
  });

  final String label;
  final Widget trailing;
  final VoidCallback? onTap;
  final bool last;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Container(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            border: last ? null : const Border(bottom: BorderSide(color: Color(0xFF262626))),
          ),
          child: Row(
            children: [
              Text(label, style: AppText.m(13, weight: FontWeight.w600)),
              const Spacer(),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// Dipakai juga oleh layar Sound.
class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key, required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(children: rows),
    );
  }
}

class SettingToggleRow extends StatelessWidget {
  const SettingToggleRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.last = false,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return _SettingRow(
      label: label,
      last: last,
      trailing: WmSwitch(value: value, label: label, onChanged: onChanged),
    );
  }
}
