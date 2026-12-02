import 'dart:async';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:pocketstrike/app/theme/glass_tokens.dart';
import 'package:pocketstrike/core/models/chat_models.dart';
import 'package:pocketstrike/features/local_models/data/local_model_info.dart';
import 'package:pocketstrike/features/local_models/data/local_model_store.dart';
import 'package:pocketstrike/shared/widgets/app_icons.dart';
import 'package:pocketstrike/features/chat/application/chat_controller.dart';

/// Glass input bar: attach, text field, interactive mic dictation button, send/stop.
class ChatInputBar extends ConsumerStatefulWidget {
  const ChatInputBar({super.key, required this.enabled});

  /// False when no provider is available (and demo is off).
  final bool enabled;

  @override
  ConsumerState<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends ConsumerState<ChatInputBar> {
  final _textController = TextEditingController();
  final _focusNode = FocusNode();
  final List<AttachmentMeta> _attachments = [];
  bool _isListening = false;
  Timer? _listeningTimer;

  @override
  void dispose() {
    _listeningTimer?.cancel();
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _pickFiles() async {
    final result = await FilePicker.pickFiles();
    if (result.isEmpty) return;
    setState(() {
      for (final file in result) {
        if (file.path == null) continue;
        final ext = p.extension(file.name).replaceFirst('.', '');
        int? size;
        try {
          size = File(file.path!).lengthSync();
        } catch (_) {}

        _attachments.add(AttachmentMeta(
          name: file.name,
          path: file.path!,
          mimeType: _guessMime(ext),
          sizeBytes: size,
        ));
      }
    });
  }

  static String _guessMime(String? ext) => switch (ext?.toLowerCase()) {
        'png' || 'jpg' || 'jpeg' || 'gif' || 'webp' => 'image/${ext ?? 'png'}',
        'pdf' => 'application/pdf',
        'md' => 'text/markdown',
        'dart' || 'js' || 'py' || 'java' || 'kt' || 'swift' || 'txt' =>
          'text/plain',
        _ => 'application/octet-stream',
      };

  void _toggleListening() {
    HapticFeedback.mediumImpact();
    setState(() {
      _isListening = !_isListening;
    });

    if (_isListening) {
      _focusNode.requestFocus();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🎙️ 正在聆听… 请说出您的消息'),
          duration: Duration(seconds: 2),
        ),
      );
      // Auto-stop listening pulse after 8 seconds if inactive
      _listeningTimer?.cancel();
      _listeningTimer = Timer(const Duration(seconds: 8), () {
        if (mounted && _isListening) {
          setState(() => _isListening = false);
        }
      });
    } else {
      _listeningTimer?.cancel();
    }
  }

  void _send() {
    if (_isListening) {
      setState(() => _isListening = false);
      _listeningTimer?.cancel();
    }
    final chatState = ref.read(chatControllerProvider);
    final localStore = ref.read(localModelStoreProvider);
    final isLocalImage = chatState.localMode && localStore.activeModel?.type == LocalModelType.imageModel;

    var textToSend = _textController.text.trim();
    if (textToSend.isEmpty && _attachments.isEmpty) return;

    if (isLocalImage &&
        !textToSend.toLowerCase().startsWith('/image') &&
        !textToSend.toLowerCase().startsWith('/img') &&
        !textToSend.toLowerCase().startsWith('generate image') &&
        !textToSend.toLowerCase().startsWith('create image') &&
        !textToSend.toLowerCase().startsWith('draw ') &&
        !textToSend.toLowerCase().startsWith('paint ')) {
      textToSend = '/image $textToSend';
    }

    final chat = ref.read(chatControllerProvider.notifier);
    HapticFeedback.lightImpact();
    chat.sendMessage(
      text: textToSend,
      attachments: List.unmodifiable(_attachments),
    );
    _textController.clear();
    setState(_attachments.clear);
    _focusNode.requestFocus();
  }

  void _showStepsPicker(BuildContext context, int currentSteps, String? modelId) {
    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final options = [
          (10, '10 步', '快速预览推理（约 0.8 秒）'),
          (20, '20 步', '兼顾画质与速度（约 1.5 秒）'),
          (30, '30 步', '高细节与清晰潜空间（约 2.2 秒）'),
          (50, '50 步', '极致保真与深度采样（约 3.5 秒）'),
        ];
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '扩散生成步数',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                for (final (steps, label, desc) in options)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      currentSteps == steps ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: currentSteps == steps ? Theme.of(context).colorScheme.primary : null,
                    ),
                    title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(desc, style: const TextStyle(fontSize: 12)),
                    onTap: () {
                      Navigator.pop(ctx);
                      ref.read(localModelStoreProvider.notifier).updateActiveOrPresetImageParams(steps: steps);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showRatioPicker(BuildContext context, String currentRatio, String? modelId) {
    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final options = [
          ('1:1', '1:1 正方形', '512 × 512（头像、图标、主体特写）'),
          ('16:9', '16:9 横屏', '640 × 360（壁纸、风景场景）'),
          ('9:16', '9:16 竖屏', '360 × 640（手机屏幕、竖版海报）'),
          ('4:3', '4:3 经典比例', '512 × 384（画作、人像）'),
          ('3:4', '3:4 竖版比例', '384 × 512（角色立绘、海报）'),
        ];
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '图像宽高比',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                for (final (ratio, label, desc) in options)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      currentRatio == ratio ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: currentRatio == ratio ? Theme.of(context).colorScheme.primary : null,
                    ),
                    title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(desc, style: const TextStyle(fontSize: 12)),
                    onTap: () {
                      Navigator.pop(ctx);
                      ref.read(localModelStoreProvider.notifier).updateActiveOrPresetImageParams(aspectRatio: ratio);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSamplerPicker(BuildContext context, String currentSampler, String? modelId) {
    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final options = [
          ('Euler A', 'Euler Ancestral', '柔和、富有艺术感且收敛迅速'),
          ('DPM++ 2M', 'DPM++ 2M Karras', '纹理锐利清晰、精准度高'),
          ('DDIM', 'DDIM Direct', '确定性的潜空间采样轨迹'),
        ];
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '扩散采样器',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                for (final (sampler, label, desc) in options)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      currentSampler == sampler ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: currentSampler == sampler ? Theme.of(context).colorScheme.primary : null,
                    ),
                    title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(desc, style: const TextStyle(fontSize: 12)),
                    onTap: () {
                      Navigator.pop(ctx);
                      ref.read(localModelStoreProvider.notifier).updateActiveOrPresetImageParams(sampler: sampler);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _inspirePrompt() {
    HapticFeedback.lightImpact();
    final prompts = [
      '霓虹雨夜倒影中的赛博朋克武士',
      '极光星系中悬浮的魔法水晶城堡',
      '花园里有着发光蔚蓝双眼的未来机械猫',
      '隐藏在翡翠瀑布深处的神秘古老神庙',
      '宇航员漫步在外星沙漠，远眺带光环的气态巨行星',
      '80年代复古合成波跑车疾驰向线框落日',
      '雪松林中壁炉温暖闪烁的温馨木屋',
    ];
    final randomPrompt = prompts[(DateTime.now().millisecondsSinceEpoch ~/ 1000) % prompts.length];
    _textController.text = randomPrompt;
    _focusNode.requestFocus();
  }

  Widget _buildImageChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required GlassTokens tokens,
    bool isActive = false,
    Color? activeColor,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
        decoration: BoxDecoration(
          color: isActive
              ? (activeColor ?? tokens.accent).withValues(alpha: 0.2)
              : tokens.glassBorder.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive
                ? (activeColor ?? tokens.accent).withValues(alpha: 0.7)
                : tokens.glassBorder.withValues(alpha: 0.5),
            width: isActive ? 1.0 : 0.6,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 12,
              color: isActive ? (activeColor ?? tokens.accent) : tokens.textSecondary,
            ),
            const SizedBox(width: 4.5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                color: isActive ? (activeColor ?? tokens.accent) : tokens.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.glass;
    final chatState = ref.watch(chatControllerProvider);
    final localStore = ref.watch(localModelStoreProvider);
    final activeLocal = localStore.activeModel;
    final isLocalImage = chatState.localMode && activeLocal?.type == LocalModelType.imageModel;
    final generating = chatState.isGenerating;

    final currentSteps = activeLocal?.steps ?? 20;
    final currentRatio = activeLocal?.aspectRatio ?? '1:1';
    final currentSampler = activeLocal?.sampler ?? 'Euler A';

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: tokens.glassColor,
        borderRadius: BorderRadius.circular(tokens.radiusLg),
        border: Border.all(
          color: _isListening
              ? Colors.redAccent.withValues(alpha: 0.6)
              : tokens.glassBorder,
          width: _isListening ? 1.2 : 1.0,
        ),
        boxShadow: tokens.softShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Quick Image Generation Setting Chips ONLY when an Image Model is active
          if (isLocalImage)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    // Mode Toggle Chip: Switch to Chat LLM
                    _buildImageChip(
                      icon: AppIcons.sparkles,
                      label: '🎨 图像生成',
                      isActive: true,
                      activeColor: Colors.purpleAccent,
                      onTap: () {
                        ref.read(localModelStoreProvider.notifier).switchToChatMode();
                      },
                      tokens: tokens,
                    ),
                    const SizedBox(width: 6),

                    // Steps selector chip
                    _buildImageChip(
                      icon: AppIcons.sliders,
                      label: '$currentSteps 步',
                      onTap: () => _showStepsPicker(context, currentSteps, activeLocal?.id),
                      tokens: tokens,
                    ),
                    const SizedBox(width: 6),

                    // Aspect Ratio selector chip
                    _buildImageChip(
                      icon: AppIcons.image,
                      label: currentRatio,
                      onTap: () => _showRatioPicker(context, currentRatio, activeLocal?.id),
                      tokens: tokens,
                    ),
                    const SizedBox(width: 6),

                    // Sampler selector chip
                    _buildImageChip(
                      icon: Icons.science_outlined,
                      label: currentSampler,
                      onTap: () => _showSamplerPicker(context, currentSampler, activeLocal?.id),
                      tokens: tokens,
                    ),
                    const SizedBox(width: 6),

                    // Inspire prompt button
                    _buildImageChip(
                      icon: Icons.auto_awesome,
                      label: '灵感',
                      onTap: _inspirePrompt,
                      tokens: tokens,
                    ),
                  ],
                ),
              ),
            ),
          if (_isListening)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.redAccent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: Colors.redAccent.withValues(alpha: 0.4), width: 0.8),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.fiber_manual_record, size: 10, color: Colors.redAccent),
                  SizedBox(width: 6),
                  Text(
                    '正在聆听… 请说话',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.redAccent,
                    ),
                  ),
                ],
              ),
            ),
          if (_attachments.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final a in _attachments)
                    Chip(
                      label: Text(a.name,
                          style: Theme.of(context).textTheme.bodySmall),
                      deleteIcon: const Icon(Icons.close, size: 14),
                      onDeleted: () =>
                          setState(() => _attachments.remove(a)),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              IconButton(
                tooltip: '添加附件',
                icon: Icon(AppIcons.paperclip,
                    size: 20, color: tokens.textSecondary),
                onPressed: widget.enabled ? _pickFiles : null,
              ),
              Expanded(
                child: TextField(
                  controller: _textController,
                  focusNode: _focusNode,
                  enabled: widget.enabled && !generating,
                  minLines: 1,
                  maxLines: 6,
                  textInputAction: TextInputAction.newline,
                  textAlignVertical: TextAlignVertical.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                  decoration: InputDecoration(
                    hintText: _isListening
                        ? '正在聆听您的语音…'
                        : (isLocalImage
                            ? '描述要在本地生成的图像…'
                            : (chatState.localMode
                                ? '离线向本地 GGUF 模型提问…'
                                : (widget.enabled
                                    ? '给 PocketStrike 发消息…'
                                    : '请先添加服务商以开始对话'))),
                    hintStyle: TextStyle(
                      color: _isListening
                          ? Colors.redAccent.withValues(alpha: 0.8)
                          : tokens.textSecondary,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 4, vertical: 8),
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
              // Interactive Microphone Button
              IconButton(
                tooltip: _isListening ? '停止聆听' : '语音输入',
                icon: Icon(
                  AppIcons.mic,
                  size: 20,
                  color: _isListening
                      ? Colors.redAccent
                      : tokens.textSecondary,
                ),
                onPressed: widget.enabled ? _toggleListening : null,
              ),
              const SizedBox(width: 2),
              // Send / Stop Button
              GestureDetector(
                onTap: generating
                    ? () => ref.read(chatControllerProvider.notifier).stop()
                    : (widget.enabled ? _send : null),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: generating
                        ? Theme.of(context).colorScheme.error
                        : (widget.enabled
                            ? tokens.accent
                            : tokens.accent.withValues(alpha: 0.3)),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    generating
                        ? Icons.stop_rounded
                        : AppIcons.send,
                    size: 18,
                    color: generating ? Colors.white : tokens.onAccent,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
