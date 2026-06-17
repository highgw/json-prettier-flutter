import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:json_prettier/app_info.dart';
import 'package:json_prettier/utils/json_utils.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.onToggleTheme,
    required this.themeMode,
  });

  final VoidCallback onToggleTheme;

  final ThemeMode themeMode;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _inputController = TextEditingController();

  String? _validationError;
  String _resultText = '';
  bool _copied = false;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _onInputChanged(String value) {
    setState(() {
      _validationError = JsonUtils.validate(value);
    });
  }

  void _format() {
    final (:output, :error) = JsonUtils.format(_inputController.text);
    setState(() {
      _resultText = output;
      _validationError = error;
    });
  }

  void _minify() {
    final (:output, :error) = JsonUtils.minify(_inputController.text);
    setState(() {
      _resultText = output;
      _validationError = error;
    });
  }

  Future<void> _copy() async {
    if (_resultText.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _resultText));
    setState(() => _copied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  int _lineCount(String text) =>
      text.isEmpty ? 0 : '\n'.allMatches(text).length + 1;

  // 앱 정보
  void _showAboutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final scheme = Theme.of(ctx).colorScheme;
        return AlertDialog(
          contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 8),
          content: SizedBox(
            width: 300,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.data_object,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  AppInfo.appName,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  '버전 ${AppInfo.version}',
                  style:
                      TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => launchUrl(Uri.parse(AppInfo.repositoryUrl)),
                    child: Text(
                      AppInfo.repositoryUrl,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.primary,
                        decoration: TextDecoration.underline,
                        decorationColor: scheme.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '© ${AppInfo.dev}',
                  style:
                      TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('확인'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = widget.themeMode == ThemeMode.dark;
    final hasInput = _inputController.text.trim().isNotEmpty;
    final hasResult = _resultText.isNotEmpty;

    return PlatformMenuBar(
      menus: [
        PlatformMenu(
          label: AppInfo.appName,
          menus: [
            PlatformMenuItem(
              label: '${AppInfo.appName} 정보...',
              onSelected: () => _showAboutDialog(context),
            ),
            PlatformMenuItemGroup(members: [
              const PlatformProvidedMenuItem(
                type: PlatformProvidedMenuItemType.servicesSubmenu,
              ),
            ]),
            PlatformMenuItemGroup(members: [
              const PlatformProvidedMenuItem(
                  type: PlatformProvidedMenuItemType.hide),
              const PlatformProvidedMenuItem(
                type: PlatformProvidedMenuItemType.hideOtherApplications,
              ),
              const PlatformProvidedMenuItem(
                type: PlatformProvidedMenuItemType.showAllApplications,
              ),
            ]),
            PlatformMenuItemGroup(members: [
              const PlatformProvidedMenuItem(
                  type: PlatformProvidedMenuItemType.quit),
            ]),
          ],
        ),
      ],
      child: Scaffold(
        backgroundColor: scheme.surface,
        body: Column(
          children: [
            _titleBar(scheme, isDark),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _inputPanel(scheme, hasInput)),
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: scheme.outlineVariant,
                  ),
                  Expanded(child: _resultPanel(scheme)),
                ],
              ),
            ),
            _toolbar(scheme, hasInput, hasResult),
          ],
        ),
      ),
    );
  }

  Widget _titleBar(ColorScheme scheme, bool isDark) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          Text(
            AppInfo.appName,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: scheme.onSurface,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              size: 18,
            ),
            onPressed: widget.onToggleTheme,
            tooltip: isDark ? '라이트 모드' : '다크 모드',
            color: scheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }

  Widget _inputPanel(ColorScheme scheme, bool hasInput) {
    final isInvalid = _validationError != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _panelHeader(
          '입력',
          scheme,
          lineCount: _lineCount(_inputController.text),
        ),
        Expanded(
          child: TextField(
            controller: _inputController,
            onChanged: _onInputChanged,
            maxLines: null,
            expands: true,
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.all(16),
              border: InputBorder.none,
              hintText: 'JSON 붙여넣기',
              hintStyle: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ),
        ),
        if (hasInput) _validationBar(scheme, isInvalid),
      ],
    );
  }

  Widget _resultPanel(ColorScheme scheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _panelHeader(
          '결과',
          scheme,
          lineCount: _lineCount(_resultText),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: SelectableText(
                _resultText,
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _panelHeader(String label, ColorScheme scheme, {int lineCount = 0}) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: scheme.surfaceContainerLow,
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (lineCount > 0) ...[
            const Spacer(),
            Text(
              '$lineCount줄',
              style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }

  Widget _validationBar(ColorScheme scheme, bool isInvalid) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: isInvalid
          ? scheme.errorContainer.withValues(alpha: 0.4)
          : Colors.green.withValues(alpha: 0.1),
      child: Row(
        children: [
          Icon(
            isInvalid ? Icons.error_outline : Icons.check_circle_outline,
            size: 13,
            color: isInvalid ? scheme.error : Colors.green.shade600,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              isInvalid ? _validationError! : '유효한 JSON입니다',
              style: TextStyle(
                fontSize: 12,
                color: isInvalid ? scheme.error : Colors.green.shade600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _toolbar(ColorScheme scheme, bool hasInput, bool hasResult) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FilledButton(
            onPressed: hasInput ? _format : null,
            child: const Text('Prettier'),
          ),
          const SizedBox(width: 12),
          FilledButton.tonal(
            onPressed: hasInput ? _minify : null,
            child: const Text('Minify'),
          ),
          const SizedBox(width: 12),
          OutlinedButton.icon(
            onPressed: hasResult ? _copy : null,
            icon: Icon(
              _copied ? Icons.check : Icons.copy,
              size: 15,
            ),
            label: Text(_copied ? '복사됨!' : '복사'),
          ),
        ],
      ),
    );
  }
}
