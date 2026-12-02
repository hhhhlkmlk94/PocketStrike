import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pocketstrike/app/router.dart';
import 'package:pocketstrike/app/theme/glass_tokens.dart';
import 'package:pocketstrike/core/storage/prefs_provider.dart';
import 'package:pocketstrike/shared/widgets/app_icons.dart';
import 'package:pocketstrike/shared/widgets/app_logo.dart';
import 'package:pocketstrike/shared/widgets/glass_button.dart';

/// First-run onboarding carousel.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = [
    (
      icon: AppIcons.messageSquare,
      title: '畅聊任意 AI 模型',
      body: '支持 OpenAI、Claude、Gemini、Groq、OpenRouter、Ollama 或自定义接口，'
          '提供流式输出、Markdown 排版与代码高亮。',
    ),
    (
      icon: AppIcons.bot,
      title: '智能体模式',
      body: '让模型自主规划并逐步调用工具执行任务，'
          '您可实时查看执行时间线，并在高风险操作前进行确认。',
    ),
    (
      icon: AppIcons.plug,
      title: '连接 MCP 服务器',
      body: '接入 Model Context Protocol 服务器，将外部工具能力直接融合至智能体。',
    ),
    (
      icon: AppIcons.shieldCheck,
      title: '隐私优先设计',
      body: 'API 密钥安全存储于设备密钥库中，聊天记录仅保存在本地，'
          '危险操作始终需要您先行授权。',
    ),
  ];

  Future<void> _finish() async {
    await ref.read(sharedPreferencesProvider).setBool('onboarding_done', true);
    if (mounted) context.go(AppRoutes.chat);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.glass;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _finish,
                child: Text(
                  '跳过',
                  style: TextStyle(color: tokens.textSecondary),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) {
                  final slide = _slides[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: tokens.glassColor,
                            borderRadius:
                                BorderRadius.circular(tokens.radiusLg),
                            border: Border.all(color: tokens.glassBorder),
                            boxShadow: tokens.softShadow,
                          ),
                          child: slide.icon == AppIcons.bot
                              ? Center(
                                  child: AppLogo(
                                    size: 58,
                                    color: tokens.accent,
                                    eyeColor: Theme.of(context).brightness == Brightness.dark
                                        ? Colors.black
                                        : Colors.white,
                                    showGlow: true,
                                  ),
                                )
                              : Icon(slide.icon,
                                  size: 44, color: tokens.accent),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          slide.title,
                          style: Theme.of(context).textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          slide.body,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: tokens.textSecondary),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _slides.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _page ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _page
                          ? tokens.accent
                          : tokens.textSecondary.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: GlassButton(
                label: _page == _slides.length - 1 ? '开始使用' : '下一步',
                expanded: true,
                onPressed: () {
                  if (_page == _slides.length - 1) {
                    _finish();
                  } else {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
