import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../game/cafe_game_controller.dart';
import '../models/game_models.dart';
import '../models/shop_catalog.dart';

/// 他プロジェクト共通の iOS Inset Grouped ペイン＆カラフル角丸アイコンバッジ形式の設定画面
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final CafeGameController controller;

  static const String appTitle = 'とれたて！いちごの王さまカフェ';
  static const String androidDeveloperUrl =
      'https://play.google.com/store/apps/dev?id=6874100708327409187';
  static const String iosDeveloperUrl =
      'https://apps.apple.com/jp/developer/kouji-kawai/id170448691';

  static String resolveDeveloperStoreUrl({required bool isIOS}) {
    return isIOS ? iosDeveloperUrl : androidDeveloperUrl;
  }

  static String get currentDeveloperStoreUrl {
    if (kIsWeb) return androidDeveloperUrl;
    return resolveDeveloperStoreUrl(
      isIOS: defaultTargetPlatform == TargetPlatform.iOS,
    );
  }

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _version = '1.0.0';
  String _buildNumber = '';

  CafeGameController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();
  }

  Future<void> _loadPackageInfo() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() {
        if (info.version.isNotEmpty) {
          _version = info.version;
        }
        _buildNumber = info.buildNumber;
      });
    } catch (_) {
      // テスト環境や未サポート環境ではデフォルトバージョンを表示
    }
  }

  String get _versionDisplay =>
      _buildNumber.isNotEmpty ? '$_version ($_buildNumber)' : _version;

  String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'システム設定';
      case ThemeMode.light:
        return 'ライト';
      case ThemeMode.dark:
        return 'ダーク';
    }
  }

  Future<void> _showThemeDialog() async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('テーマ設定'),
          content: RadioGroup<ThemeMode>(
            groupValue: _controller.storage.themeMode,
            onChanged: (ThemeMode? value) {
              if (value != null) {
                _controller.setThemeMode(value);
                Navigator.of(dialogContext).pop();
              }
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: ThemeMode.values.map((ThemeMode mode) {
                return RadioListTile<ThemeMode>(
                  title: Text(_themeLabel(mode)),
                  value: mode,
                );
              }).toList(growable: false),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('キャンセル'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmResetProgress() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('記録を初期化'),
          content: const Text(
            'ハイスコア・最高ステージ・所持コイン・ショップ強化・100種コレクションの所持記録をすべて初期化しますか？\nこの操作は取り消せません。',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('キャンセル'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('初期化する'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await _controller.resetAllProgress();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('記録を初期化しました')),
      );
    }
  }

  Future<void> _openOtherApps() async {
    final uri = Uri.parse(SettingsScreen.currentDeveloperStoreUrl);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('URLを開けませんでした')),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('URLを開けませんでした')),
      );
    }
  }

  void _openLicenseScreen() {
    showLicensePage(
      context: context,
      applicationName: SettingsScreen.appTitle,
      applicationVersion: _versionDisplay,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scaffoldBg =
        isDark ? const Color(0xFF000000) : const Color(0xFFF2F2F7);
    final cardBg = isDark ? const Color(0xFF1C1C1E) : Colors.white;
    final dividerColor = theme.colorScheme.outlineVariant.withValues(
      alpha: isDark ? 0.35 : 0.5,
    );
    final trailingColor = theme.colorScheme.onSurfaceVariant;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        title: const Text(
          '設定',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: scaffoldBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: _controller.settingsRevision,
        builder: (BuildContext context, int _, _) {
          final storage = _controller.storage;
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: <Widget>[
                const _SectionHeader(title: 'プレイ記録'),
                _SettingsPane(
                  backgroundColor: cardBg,
                  dividerColor: dividerColor,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: <Widget>[
                          _StatColumn(
                            label: 'ハイスコア',
                            value: _formatNumber(storage.highScore),
                            color: CafePalette.hudPink,
                          ),
                          _StatColumn(
                            label: '最高ステージ',
                            value: 'STAGE ${storage.bestStage}',
                            color: Colors.orange.shade700,
                          ),
                          _StatColumn(
                            label: 'コレクション',
                            value:
                                '${_controller.collectionCount} / ${ShopCatalog.allItems.length}',
                            color: Colors.green.shade600,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const _SectionHeader(title: 'ゲーム設定'),
                _SettingsPane(
                  backgroundColor: cardBg,
                  dividerColor: dividerColor,
                  children: <Widget>[
                    ListTile(
                      leading: const _ColoredIconBadge(
                        icon: Icons.palette_rounded,
                        color: Colors.indigo,
                      ),
                      title: const Text('テーマ設定'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            _themeLabel(storage.themeMode),
                            style: TextStyle(
                              color: trailingColor,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: trailingColor,
                          ),
                        ],
                      ),
                      onTap: _showThemeDialog,
                    ),
                    SwitchListTile(
                      secondary: const _ColoredIconBadge(
                        icon: Icons.volume_up_rounded,
                        color: CafePalette.hudPink,
                      ),
                      title: const Text('効果音（サウンド）'),
                      subtitle: const Text('タップ音・完成ベル・ファンファーレを再生します'),
                      value: storage.soundEnabled,
                      onChanged: _controller.setSoundEnabled,
                    ),
                    SwitchListTile(
                      secondary: const _ColoredIconBadge(
                        icon: Icons.vibration_rounded,
                        color: Colors.teal,
                      ),
                      title: const Text('触覚フィードバック'),
                      subtitle: const Text('タップ・提供・ミス時に振動で通知します'),
                      value: storage.hapticsEnabled,
                      onChanged: _controller.setHapticsEnabled,
                    ),
                    SwitchListTile(
                      secondary: const _ColoredIconBadge(
                        icon: Icons.flash_on_rounded,
                        color: Colors.orange,
                      ),
                      title: const Text('完成時の自動提供'),
                      subtitle: const Text('OFF時はトレイの上スワイプまたはタップで提供します'),
                      value: storage.autoServe,
                      onChanged: _controller.setAutoServe,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const _SectionHeader(title: 'データ管理'),
                _SettingsPane(
                  backgroundColor: cardBg,
                  dividerColor: dividerColor,
                  children: <Widget>[
                    ListTile(
                      leading: const _ColoredIconBadge(
                        icon: Icons.delete_forever_rounded,
                        color: Colors.red,
                      ),
                      title: const Text('記録を初期化'),
                      subtitle: const Text('ハイスコア・コイン・ショップ購入履歴をリセットします'),
                      trailing: Icon(
                        Icons.chevron_right_rounded,
                        color: trailingColor,
                      ),
                      onTap: _confirmResetProgress,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const _SectionHeader(title: 'アプリ情報'),
                _SettingsPane(
                  backgroundColor: cardBg,
                  dividerColor: dividerColor,
                  children: <Widget>[
                    ListTile(
                      leading: const _ColoredIconBadge(
                        icon: Icons.apps_rounded,
                        color: Colors.blue,
                      ),
                      title: const Text('他のアプリを見る'),
                      trailing: Icon(
                        Icons.open_in_new_rounded,
                        size: 20,
                        color: trailingColor,
                      ),
                      onTap: _openOtherApps,
                    ),
                    ListTile(
                      leading: const _ColoredIconBadge(
                        icon: Icons.description_rounded,
                        color: Colors.green,
                      ),
                      title: const Text('ライセンス'),
                      trailing: Icon(
                        Icons.chevron_right_rounded,
                        color: trailingColor,
                      ),
                      onTap: _openLicenseScreen,
                    ),
                    ListTile(
                      leading: const _ColoredIconBadge(
                        icon: Icons.info_outline_rounded,
                        color: Colors.blueGrey,
                      ),
                      title: const Text('バージョン'),
                      trailing: Text(
                        _versionDisplay,
                        style: TextStyle(
                          color: trailingColor,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _SettingsPane extends StatelessWidget {
  const _SettingsPane({
    required this.backgroundColor,
    required this.dividerColor,
    required this.children,
  });

  final Color backgroundColor;
  final Color dividerColor;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      items.add(children[i]);
      if (i < children.length - 1) {
        items.add(
          Divider(
            height: 1,
            thickness: 0.6,
            indent: 58,
            color: dividerColor,
          ),
        );
      }
    }

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: items,
      ),
    );
  }
}

class _ColoredIconBadge extends StatelessWidget {
  const _ColoredIconBadge({
    required this.icon,
    required this.color,
  });

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        color: Colors.white,
        size: 18,
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

String _formatNumber(int value) {
  final s = value.toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    final revIdx = s.length - i;
    buf.write(s[i]);
    if (revIdx > 1 && revIdx % 3 == 1) {
      buf.write(',');
    }
  }
  return buf.toString();
}
