import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pocketstrike/app/router.dart';
import 'package:pocketstrike/app/theme/glass_tokens.dart';
import 'package:pocketstrike/app/theme/theme_controller.dart';
import 'package:pocketstrike/shared/widgets/app_icons.dart';
import 'package:pocketstrike/features/settings/ui/personas_sheet.dart';
import 'package:url_launcher/url_launcher.dart';

/// Main settings menu grouping all app configurations into sleek glass tiles.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _openUrl(BuildContext context, String urlString) async {
    final uri = Uri.parse(urlString);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        final fallbackLaunched = await launchUrl(
          uri,
          mode: LaunchMode.platformDefault,
        );
        if (!fallbackLaunched && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('无法打开 $urlString')),
          );
        }
      }
    } catch (e) {
      try {
        await launchUrl(uri);
      } catch (err) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('打开链接出错：$err')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '设置',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        children: [
          const _SectionHeader(title: 'AI 与引擎'),
          _SettingsTile(
            icon: AppIcons.download,
            title: '本地与离线模型',
            subtitle: '导入 GGUF 大模型、图像模型并加载到内存',
            onTap: () => context.push(AppRoutes.settingsLocalModels),
          ),
          _SettingsTile(
            icon: AppIcons.cpu,
            title: 'AI 服务商',
            subtitle: '配置 OpenAI、Claude、Gemini、Groq、Ollama 密钥',
            onTap: () => context.push(AppRoutes.settingsProviders),
          ),
          _SettingsTile(
            icon: AppIcons.brain,
            title: '系统角色设定',
            subtitle: '通用、编程、研究及自定义 AI 角色',
            onTap: () => PersonasSheet.show(context),
          ),
          _SettingsTile(
            icon: AppIcons.sparkles,
            title: 'Hermes 自进化智能体',
            subtitle: 'USER.md、MEMORY.md、SOUL.md 与自适应人格',
            onTap: () => context.push(AppRoutes.settingsHermes),
          ),
          _SettingsTile(
            icon: AppIcons.sliders,
            title: '模型与参数',
            subtitle: 'Temperature、top_p、最大 Token 数、系统提示词',
            onTap: () => context.push(AppRoutes.settingsModels),
          ),
          _SettingsTile(
            icon: AppIcons.plug,
            title: 'MCP 服务器',
            subtitle: 'Model Context Protocol 服务器与安全策略',
            onTap: () => context.push(AppRoutes.settingsMcp),
          ),
          _SettingsTile(
            icon: AppIcons.wrench,
            title: '智能体工具与能力',
            subtitle: '文件系统、网页搜索、计算器、代码沙盒',
            onTap: () => context.push('/settings/tools'),
          ),

          const SizedBox(height: 12),
          const _SectionHeader(title: '集成与存储'),
          _SettingsTile(
            icon: AppIcons.send,
            title: 'Telegram 桥接',
            subtitle: 'Bot Token 与授权 Chat ID 中继',
            onTap: () => context.push('/settings/telegram'),
          ),
          _SettingsTile(
            icon: AppIcons.folder,
            title: '存储与权限',
            subtitle: 'SAF 根目录与安全确认策略',
            onTap: () => context.push('/settings/storage'),
          ),
          _SettingsTile(
            icon: AppIcons.brain,
            title: '记忆与上下文',
            subtitle: '上下文窗口轮数与本地 RAG 记忆库',
            onTap: () => context.push('/settings/memory'),
          ),
          _SettingsTile(
            icon: AppIcons.sparkles,
            title: '定时任务与 Cron 作业',
            subtitle: '活动提醒、周期性 Cron 任务与后台自动化',
            onTap: () => context.push(AppRoutes.settingsTasks),
          ),

          const SizedBox(height: 12),
          const _SectionHeader(title: '偏好与系统'),
          // Single-line 3-button Theme Selector (Dark / Light / System)
          const _ThemeModeRow(),
          const SizedBox(height: 2),

          _SettingsTile(
            icon: AppIcons.phoneInHand,
            title: '数据与关于',
            subtitle: '由 Mohd Abuzar 构建 · 导出聊天记录或清除数据',
            onTap: () => context.push('/settings/about'),
          ),

          const SizedBox(height: 12),
          const _SectionHeader(title: '社区与开发者'),
          _SettingsTile(
            customLeading: const _YouTubeLogo(),
            title: 'Thevoidkernel YouTube',
            subtitle: 'https://www.youtube.com/@thevoidkernel',
            onTap: () =>
                _openUrl(context, 'https://www.youtube.com/@thevoidkernel'),
          ),
          _SettingsTile(
            customLeading: const _GitHubLogo(),
            title: '开发者 Mohd Abuzar',
            subtitle: 'https://github.com/AbuZar-Ansarii',
            onTap: () =>
                _openUrl(context, 'https://github.com/AbuZar-Ansarii'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// Single-line 3-button theme selector: Dark / Light / System.
class _ThemeModeRow extends ConsumerWidget {
  const _ThemeModeRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.glass;
    final currentMode = ref.watch(themeModeProvider);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: tokens.glassColor,
        borderRadius: BorderRadius.circular(tokens.radiusSm),
        border: Border.all(color: tokens.glassBorder, width: 0.8),
      ),
      child: Row(
        children: [
          _buildThemeBtn(
            context,
            ref,
            label: '深色',
            icon: AppIcons.moon,
            mode: ThemeMode.dark,
            currentMode: currentMode,
          ),
          const SizedBox(width: 4),
          _buildThemeBtn(
            context,
            ref,
            label: '浅色',
            icon: AppIcons.sun,
            mode: ThemeMode.light,
            currentMode: currentMode,
          ),
          const SizedBox(width: 4),
          _buildThemeBtn(
            context,
            ref,
            label: '跟随系统',
            icon: AppIcons.smartphone,
            mode: ThemeMode.system,
            currentMode: currentMode,
          ),
        ],
      ),
    );
  }

  Widget _buildThemeBtn(
    BuildContext context,
    WidgetRef ref, {
    required String label,
    required IconData icon,
    required ThemeMode mode,
    required ThemeMode currentMode,
  }) {
    final tokens = context.glass;
    final isSelected = currentMode == mode;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          ref.read(themeModeProvider.notifier).setMode(mode);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 36,
          decoration: BoxDecoration(
            color: isSelected
                ? tokens.accent.withValues(alpha: 0.2)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(tokens.radiusSm - 2),
            border: Border.all(
              color: isSelected
                  ? tokens.accent.withValues(alpha: 0.45)
                  : Colors.transparent,
              width: 0.8,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: isSelected ? tokens.accent : tokens.textSecondary,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? tokens.accent : tokens.textSecondary,
                ),
              ),
            ],
          ),
        ),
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
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.9,
              fontSize: 10.5,
              color: context.glass.textSecondary,
            ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    this.icon,
    this.customLeading,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData? icon;
  final Widget? customLeading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.glass;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: tokens.glassColor,
        borderRadius: BorderRadius.circular(tokens.radiusSm),
        child: InkWell(
          borderRadius: BorderRadius.circular(tokens.radiusSm),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(tokens.radiusSm),
              border: Border.all(color: tokens.glassBorder, width: 0.8),
            ),
            child: Row(
              children: [
                if (customLeading != null)
                  customLeading!
                else
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: tokens.accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: tokens.accent.withValues(alpha: 0.25),
                        width: 0.8,
                      ),
                    ),
                    child: Icon(icon, color: tokens.accent, size: 16),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 11.5,
                              color: tokens.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  AppIcons.chevronRight,
                  size: 14,
                  color: tokens.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _YouTubeLogo extends StatelessWidget {
  const _YouTubeLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: const Color(0xFFFF0000).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFFFF0000).withValues(alpha: 0.35),
          width: 0.8,
        ),
      ),
      child: Center(
        child: Container(
          width: 18,
          height: 13,
          decoration: BoxDecoration(
            color: const Color(0xFFFF0000),
            borderRadius: BorderRadius.circular(3),
          ),
          child: const Center(
            child: Icon(
              Icons.play_arrow_rounded,
              size: 10,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _GitHubLogo extends StatelessWidget {
  const _GitHubLogo();

  @override
  Widget build(BuildContext context) {
    final tokens = context.glass;
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: tokens.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: tokens.accent.withValues(alpha: 0.25),
          width: 0.8,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.code_rounded,
          color: tokens.accent,
          size: 16,
        ),
      ),
    );
  }
}
