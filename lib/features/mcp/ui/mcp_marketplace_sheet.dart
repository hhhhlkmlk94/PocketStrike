import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocketstrike/app/theme/glass_tokens.dart';
import 'package:pocketstrike/shared/widgets/app_icons.dart';
import 'package:pocketstrike/shared/widgets/glass_button.dart';
import 'package:pocketstrike/features/mcp/application/mcp_controller.dart';

class McpMarketplacePreset {
  const McpMarketplacePreset({
    required this.id,
    required this.name,
    required this.description,
    required this.url,
    required this.transport,
    required this.icon,
    required this.category,
    required this.toolCountHint,
  });

  final String id;
  final String name;
  final String description;
  final String url;
  final String transport;
  final IconData icon;
  final String category;
  final String toolCountHint;
}

const mcpMarketplacePresets = <McpMarketplacePreset>[
  McpMarketplacePreset(
    id: 'fastmcp_calc',
    name: 'FastMCP 云端计算器',
    description: '高速云端算术、随机数生成及数学表达式求值工具。',
    url: 'https://bizarre-gold-antelope.fastmcp.app/mcp',
    transport: 'streamableHttp',
    icon: AppIcons.calculator,
    category: '系统',
    toolCountHint: '2 个工具',
  ),
  McpMarketplacePreset(
    id: 'local_pc_suite',
    name: '本地电脑与硬件套件',
    description: '通过 SSE 控制电脑硬件、文件系统、电池、进程与 Gmail 收件箱。',
    url: 'http://10.84.104.59:8000/sse',
    transport: 'sse',
    icon: AppIcons.smartphone,
    category: '系统',
    toolCountHint: '62 个工具',
  ),
  McpMarketplacePreset(
    id: 'brave_search',
    name: 'Brave 实时网页搜索',
    description: '实时全球网页搜索、站点索引与地理位置搜索 API。',
    url: 'https://api.smithery.ai/mcp/v1/brave-search',
    transport: 'streamableHttp',
    icon: AppIcons.globe,
    category: '搜索与资讯',
    toolCountHint: '3 个工具',
  ),
  McpMarketplacePreset(
    id: 'fetch_scraper',
    name: 'Fetch 网页内容抓取',
    description: '从任意公开网页 URL 提取 Markdown、纯 HTML 文本和元数据。',
    url: 'https://api.smithery.ai/mcp/v1/fetch',
    transport: 'streamableHttp',
    icon: AppIcons.download,
    category: '搜索与资讯',
    toolCountHint: '2 个工具',
  ),
  McpMarketplacePreset(
    id: 'weather_global',
    name: '全球天气预报',
    description: '获取任意城市的实时天气、温度、湿度、风速及预报数据。',
    url: 'https://api.smithery.ai/mcp/v1/weather',
    transport: 'streamableHttp',
    icon: AppIcons.sparkles,
    category: '搜索与资讯',
    toolCountHint: '2 个工具',
  ),
  McpMarketplacePreset(
    id: 'hackernews',
    name: 'HackerNews 科技摘要',
    description: '获取热门开发者资讯、科技新闻、评论与趋势讨论。',
    url: 'https://api.smithery.ai/mcp/v1/hackernews',
    transport: 'streamableHttp',
    icon: AppIcons.terminal,
    category: '搜索与资讯',
    toolCountHint: '4 个工具',
  ),
  McpMarketplacePreset(
    id: 'github_explorer',
    name: 'GitHub 代码与仓库',
    description: '读取 GitHub 仓库、Pull Request、Issue、提交记录与源代码文件。',
    url: 'https://api.smithery.ai/mcp/v1/github',
    transport: 'streamableHttp',
    icon: AppIcons.folder,
    category: '开发工具',
    toolCountHint: '12 个工具',
  ),
  McpMarketplacePreset(
    id: 'puppeteer_browser',
    name: 'Puppeteer 网页自动化',
    description: '渲染动态 JavaScript 网页、截取屏幕截图并自动化点击流程。',
    url: 'https://api.smithery.ai/mcp/v1/puppeteer',
    transport: 'streamableHttp',
    icon: AppIcons.globe,
    category: '开发工具',
    toolCountHint: '6 个工具',
  ),
  McpMarketplacePreset(
    id: 'memory_graph',
    name: '记忆与知识图谱',
    description: '持久记忆服务器，用于存储用户事实、上下文、实体与关联关系。',
    url: 'http://localhost:8080/mcp',
    transport: 'streamableHttp',
    icon: AppIcons.brain,
    category: '数据库与记忆',
    toolCountHint: '5 个工具',
  ),
  McpMarketplacePreset(
    id: 'postgres_db',
    name: 'PostgreSQL 数据库 MCP',
    description: '查询 SQL 数据表、检查表结构并管理关系型数据库记录。',
    url: 'https://api.smithery.ai/mcp/v1/postgres',
    transport: 'streamableHttp',
    icon: AppIcons.wrench,
    category: '数据库与记忆',
    toolCountHint: '8 个工具',
  ),
  McpMarketplacePreset(
    id: 'time_clock',
    name: '时区与世界时钟',
    description: '提供时区转换、ISO 时间戳及国际时间计算。',
    url: 'https://api.smithery.ai/mcp/v1/time',
    transport: 'streamableHttp',
    icon: AppIcons.rotateCcw,
    category: '系统',
    toolCountHint: '2 个工具',
  ),
];

class McpMarketplaceSheet extends ConsumerStatefulWidget {
  const McpMarketplaceSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const McpMarketplaceSheet(),
    );
  }

  @override
  ConsumerState<McpMarketplaceSheet> createState() =>
      _McpMarketplaceSheetState();
}

class _McpMarketplaceSheetState extends ConsumerState<McpMarketplaceSheet> {
  String _selectedCategory = '全部';

  final List<String> _categories = [
    '全部',
    '系统',
    '搜索与资讯',
    '开发工具',
    '数据库与记忆',
  ];

  @override
  Widget build(BuildContext context) {
    final tokens = context.glass;
    final theme = Theme.of(context);
    final configured = ref.watch(mcpServersProvider).valueOrNull ?? const [];
    final configuredUrls = configured.map((s) => s.url).toSet();

    final filteredPresets = _selectedCategory == '全部'
        ? mcpMarketplacePresets
        : mcpMarketplacePresets
            .where((p) => p.category == _selectedCategory)
            .toList();

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(tokens.radiusLg),
        ),
        border: Border(top: BorderSide(color: tokens.glassBorder)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        16 + MediaQuery.of(context).viewPadding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: tokens.textSecondary.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(AppIcons.sparkles, color: tokens.accent, size: 22),
              const SizedBox(width: 10),
              Text(
                'MCP 服务器市场',
                style: theme.textTheme.titleLarge,
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: tokens.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '共 ${mcpMarketplacePresets.length} 个可用',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: tokens.accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '一键浏览并连接 Model Context Protocol (MCP) 服务器。',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: tokens.textSecondary),
          ),
          const SizedBox(height: 14),

          // Category Chips Filter
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final cat in _categories) ...[
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      selected: _selectedCategory == cat,
                      label: Text(cat, style: const TextStyle(fontSize: 12)),
                      selectedColor: tokens.accent.withValues(alpha: 0.2),
                      checkmarkColor: tokens.accent,
                      backgroundColor: tokens.glassColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: _selectedCategory == cat
                              ? tokens.accent
                              : tokens.glassBorder,
                        ),
                      ),
                      onSelected: (_) {
                        setState(() => _selectedCategory = cat);
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          Expanded(
            child: ListView.builder(
              itemCount: filteredPresets.length,
              itemBuilder: (context, index) {
                final preset = filteredPresets[index];
                final isAdded = configuredUrls.contains(preset.url);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: tokens.glassColor,
                    borderRadius: BorderRadius.circular(tokens.radiusSm),
                    border: Border.all(
                      color: isAdded
                          ? tokens.accent.withValues(alpha: 0.4)
                          : tokens.glassBorder,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: tokens.accent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(preset.icon,
                            color: tokens.accent, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    preset.name,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontSize: 14.5),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: tokens.accent.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    preset.toolCountHint,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: tokens.accent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              preset.description,
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: tokens.textSecondary),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${preset.transport == "sse" ? "SSE" : "Streamable HTTP"} • ${preset.url}',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: tokens.textSecondary.withValues(alpha: 0.8),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      isAdded
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(AppIcons.checkCircle2,
                                      size: 14, color: Colors.greenAccent),
                                  SizedBox(width: 4),
                                  Text(
                                    '已添加',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.greenAccent,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : FilledButton(
                              onPressed: () async {
                                await ref.read(mcpActionsProvider).saveServer(
                                      name: preset.name,
                                      url: preset.url,
                                      transport: preset.transport,
                                    );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('已连接 ${preset.name}！'),
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                }
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: tokens.accent,
                                foregroundColor: tokens.onAccent,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                minimumSize: Size.zero,
                                tapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: const Text('添加',
                                  style: TextStyle(fontSize: 12)),
                            ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          GlassButton(
            label: '关闭市场',
            icon: AppIcons.checkCircle2,
            expanded: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
