import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:multi_currency_finance/view/category/category_management_screen.dart';
import 'package:multi_currency_finance/view/settings/backup_screen.dart';
import 'package:multi_currency_finance/view/settings/restore_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            'Data Management',
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: ListTile(
              leading: Icon(
                Icons.backup_rounded,
                color: colorScheme.primary,
              ),
              title: const Text('Backup Data'),
              subtitle: const Text(
                  'Export application data as JSON'),
              trailing: const Icon(Icons.chevron_right_rounded),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BackupScreen(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: ListTile(
              leading: Icon(
                Icons.restore_rounded,
                color: colorScheme.error,
              ),
              title: const Text('Restore From Backup'),
              subtitle: const Text(
                  'Import application data from JSON files'),
              trailing: const Icon(Icons.chevron_right_rounded),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RestoreScreen(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          Text(
            'Category Management',
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: ListTile(
              leading: Icon(
                Icons.category_rounded,
                color: colorScheme.primary,
              ),
              title: const Text('Manage Categories'),
              subtitle: const Text(
                'Edit or delete income and expense categories',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CategoryManagementScreen(),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: QuasoJumpscare(),
    );
  }
}

class QuasoJumpscare extends StatefulWidget {
  const QuasoJumpscare({super.key});

  @override
  State<StatefulWidget> createState() => _QuasoJumpscareState();
}

class _QuasoJumpscareState extends State<QuasoJumpscare> {
  bool _isVisible = false;
  bool _isReset = true;

  final audioPlayer = AudioPlayer();
  late Uri audioUri;
  @override
  Widget build(BuildContext context) {
    
    audioPlayer.setSource(AssetSource('audio/click.mp3'));

    return FloatingActionButton(
      foregroundColor: Colors.transparent,
      backgroundColor: Colors.transparent,
      focusColor: Colors.transparent,
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      elevation: 0.0,
      hoverElevation: 0.0,
      focusElevation: 0.0,
      highlightElevation: 0.0,
      disabledElevation: 0.0,
      tooltip: '?',
      onPressed: _activateQuaso,
      child: AnimatedOpacity(
        opacity: _isVisible ? 0.0 : 1.0,
        duration: const Duration(milliseconds: 1000),
        onEnd: _onQuasoEnd,
        child: Visibility(
          visible: _isVisible,
          child: const Image(image: AssetImage('assets/images/quaso.gif'))
        ),
      ),
    );
  }

  void _activateQuaso() {
    if (_isReset) {
      setState(() {
        _isVisible = true;
        _isReset = false;
      });

      audioPlayer.resume();
    }
  }

  void _onQuasoEnd() {
    if (_isVisible) {
      setState(() {
        _isVisible = false;
      });
    } else {
      setState(() {
        _isReset = true;
        audioPlayer.stop();
        audioPlayer.seek(Duration(milliseconds: 0));
      });
    }
    
  }
}
