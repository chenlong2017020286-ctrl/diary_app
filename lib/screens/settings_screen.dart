import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../services/password_service.dart';
import '../services/reminder_service.dart';
import '../services/storage_service.dart';
import 'api_settings_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.onThemeChanged,
    required this.themeMode,
  });

  final void Function(ThemeMode) onThemeChanged;
  final ThemeMode themeMode;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _reminderEnabled = false;
  List<String> _reminderTimes = [];
  bool _hasPin = false;
  bool _useBiometric = false;
  bool _canUseBiometric = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final rem = ReminderService.instance;
    final pw = PasswordService.instance;
    final enabled = await rem.isEnabled;
    final times = await rem.reminderTimes;
    final hasPin = await pw.hasPin;
    final useBio = await pw.useBiometric;
    final canBio = await pw.canUseBiometric;

    setState(() {
      _reminderEnabled = enabled;
      _reminderTimes = times;
      _hasPin = hasPin;
      _useBiometric = useBio;
      _canUseBiometric = canBio;
    });
  }

  Future<void> _toggleReminder(bool v) async {
    await ReminderService.instance.setEnabled(v);
    setState(() => _reminderEnabled = v);
  }

  Future<void> _addReminderTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 21, minute: 0),
    );
    if (time != null) {
      final formatted =
          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
      await ReminderService.instance.addReminderTime(formatted);
      _loadSettings();
    }
  }

  Future<void> _removeReminderTime(String time) async {
    await ReminderService.instance.removeReminderTime(time);
    _loadSettings();
  }

  Future<void> _setupPin() async {
    final pin = await showDialog<String>(
      context: context,
      builder: (c) {
        final ctrl = TextEditingController();
        return AlertDialog(
          title: const Text('设置密码'),
          content: TextField(
            controller: ctrl,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(hintText: '输入4-6位数字密码'),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(c), child: const Text('取消')),
            TextButton(
              onPressed: () => Navigator.pop(c, ctrl.text),
              child: const Text('确定'),
            ),
          ],
        );
      },
    );
    if (pin != null && pin.length >= 4) {
      await PasswordService.instance.setPin(pin);
      _loadSettings();
    }
  }

  Future<void> _removePin() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('移除密码'),
        content:
            const Text('确定要移除密码锁吗？'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('取消')),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('移除'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await PasswordService.instance.removePin();
      _loadSettings();
    }
  }

  Future<void> _toggleBiometric(bool v) async {
    await PasswordService.instance.setUseBiometric(v);
    setState(() => _useBiometric = v);
  }

  Future<void> _exportData() async {
    try {
      final path = await StorageService.instance.exportToJson();
      await Share.shareXFiles([XFile(path)]);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('导出失败：$e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
        children: [
          // Reminder
          _section('每日提醒'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('启用提醒'),
                  subtitle: const Text('每天定时提醒写日记'),
                  value: _reminderEnabled,
                  onChanged: _toggleReminder,
                ),
                if (_reminderEnabled) ...[
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          children: _reminderTimes.map((t) {
                            return Chip(
                              label: Text(t, style: const TextStyle(fontSize: 13)),
                              deleteIcon: const Icon(Icons.close, size: 16),
                              onDeleted: () => _removeReminderTime(t),
                              visualDensity: VisualDensity.compact,
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: _addReminderTime,
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('添加时间'),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Security
          _section('安全'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('密码锁'),
                  subtitle: Text(_hasPin ? '已设置' : '未设置'),
                  value: _hasPin,
                  onChanged: (v) => v ? _setupPin() : _removePin(),
                ),
                if (_hasPin && _canUseBiometric) ...[
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('生物识别'),
                    subtitle: const Text('使用指纹或面容解锁'),
                    value: _useBiometric,
                    onChanged: _toggleBiometric,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Theme
          _section('外观'),
          Card(
            child: RadioGroup<ThemeMode>(
              groupValue: widget.themeMode,
              onChanged: (v) {
                if (v != null) widget.onThemeChanged(v);
              },
              child: Column(
                children: [
                  RadioListTile<ThemeMode>(
                    title: const Text('浅色'),
                    value: ThemeMode.light,
                    dense: true,
                  ),
                  const Divider(height: 1),
                  RadioListTile<ThemeMode>(
                    title: const Text('深色'),
                    value: ThemeMode.dark,
                    dense: true,
                  ),
                  const Divider(height: 1),
                  RadioListTile<ThemeMode>(
                    title: const Text('跟随系统'),
                    value: ThemeMode.system,
                    dense: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Data
          _section('数据'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.file_upload_outlined),
                  title: const Text('导出日记'),
                  subtitle: const Text('导出为 JSON 文件'),
                  onTap: _exportData,
                  trailing: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // API
          _section('AI'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.api),
              title: const Text('API 设置'),
              subtitle: const Text('配置 DeepSeek 或 OpenAI 兼容 API'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const ApiSettingsScreen()),
                );
              },
              trailing: const Icon(Icons.chevron_right),
            ),
          ),
          const SizedBox(height: 16),

          // About
          _section('关于'),
          Card(
            child: const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('情绪日记'),
              subtitle: Text('v1.0.0 · 情绪陪伴，AI 倾听'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFFFF8A65),
        ),
      ),
    );
  }
}
