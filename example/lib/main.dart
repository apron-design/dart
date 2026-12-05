import 'dart:async';

import 'package:apron_design/apron_design.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const ApronExampleApp());

const _showcasePagePadding = EdgeInsets.symmetric(horizontal: 16, vertical: 24);

void _noopSwitch(bool value) {}
void _noopPressed() {}

class _ComponentEntry {
  const _ComponentEntry(this.title);

  final String title;
}

class _ComponentGroup {
  const _ComponentGroup(this.title, this.items);

  final String title;
  final List<_ComponentEntry> items;
}

const _componentChineseNames = <String, String>{
  'Button': '按钮',
  'Link': '链接',
  'Divider': '分割线',
  'Grid': '栅格',
  'Space': '间距',
  'Avatar': '头像',
  'Badge': '徽标',
  'Card': '卡片',
  'Cell': '单元格',
  'Collapse': '折叠面板',
  'Empty': '空状态',
  'Image': '图片',
  'Tabs': '标签页',
  'Tag': '标签',
  'Timeline': '时间轴',
  'Barcode': '条形码',
  '2D Barcode': '二维码',
  'Form': '表单',
  'Cascader': '级联选择',
  'Checkbox': '复选框',
  'Calendar': '日历',
  'DatePicker': '日期选择器',
  'Input': '输入框',
  'Input OTP': '验证码输入',
  'Radio': '单选框',
  'Rate': '评分',
  'Select': '选择器',
  'Switch': '开关',
  'Textarea': '多行输入',
  'Alert': '警告提示',
  'ActionSheet': '动作面板',
  'Drawer': '抽屉',
  'Popconfirm': '气泡确认框',
  'PullDownRefresh': '下拉刷新',
  'Spin': '加载中',
  'Skeleton': '骨架屏',
  'Steps': '步骤条',
  'Dock': '底部导航',
  'Video': '视频',
  'Audio': '音频',
};

const _componentDescriptions = <String, String>{
  'Button': '用于触发操作或提交任务。提供实心、描边、文字与链接等样式，并覆盖危险、禁用、加载和整行按钮场景。',
  'Link': '用于页面跳转或轻量操作。支持主色、次色、常显下划线和危险状态；触屏设备没有悬停操作，因此示例以点击反馈和明确的静态样式为主。',
  'Divider': '用于分隔连续内容、建立清晰的视觉层次。支持基础线条、虚线、带标题分割及标题对齐方式。',
  'Grid': '基于 6 栅格组织页面内容。可通过列跨度、间距、偏移和响应式断点组合不同布局。',
  'Space': '统一控制一组元素之间的留白。支持水平或垂直排列、自定义尺寸、自动换行与交叉轴对齐。',
  'Avatar': '用于识别用户、成员或团队。支持文字、图标和图片内容，并提供多种尺寸、形状及头像组展示。',
  'Badge': '在图标或内容上显示数量、状态或简短提示。支持数字、文本徽标和圆点提醒。',
  'Card': '将相关信息、操作与状态收纳在独立容器中。可组合标题、正文和底部操作区，适用于列表摘要与内容面板。',
  'Cell': '以设置页常见的行列表达标题、说明、图标、右侧内容和跳转入口，支持连续分组展示。',
  'Collapse': '按需展开或收起补充信息，减少页面初始内容密度。支持多项同时展开及一次只展开一项的手风琴模式。',
  'Empty': '在暂无数据或搜索无结果时提供清晰反馈。可自定义图标、说明文案和后续操作。',
  'Image': '统一处理图片加载、错误占位和填充方式。启用预览后可全屏查看、缩放并拖动图片。',
  'Tabs': '在同一内容区域内切换相关视图。提供基础下划线与胶囊样式，标签较多时支持横向滚动。',
  'Tag': '用于分类、筛选或标记对象属性。支持强调样式以及可关闭标签。',
  'Timeline': '按时间顺序呈现事件、进度或里程碑，适合展示有先后关系的记录。',
  'Barcode': '展示常见的一维条码格式及对应编码内容，可用于产品编号或机器识别示例。',
  '2D Barcode': '将文本内容编码为 QR Code。此示例会按秒更新二维码内容，便于观察动态刷新。',
  'Form': '将多个输入控件组织成完整表单，集中展示信息采集和提交操作。',
  'Cascader': '通过逐级选择表达有层级关系的数据，例如地区、分类或组织结构。',
  'Checkbox': '用于多项选择或表达独立的确认状态。可组合多个选项、呈现禁用项，也适合条款确认、偏好设置和批量操作。',
  'Calendar': '以月视图浏览日期，并演示日历中的日期状态和选择反馈。',
  'DatePicker': '通过日期选择面板快速选择日期，避免手动输入格式错误。',
  'Input': '用于收集单行文本信息，可组合标签、提示、前缀图标和密码等常见场景。',
  'Input OTP': '用于输入短信或验证器生成的一次性验证码，并实时反馈当前输入内容。',
  'Radio': '在互斥选项中选择一个结果。适合数量较少、需要同时展示并让用户明确比较的选项，例如配送方式或账户类型。',
  'Rate': '通过星级表达评分或满意度，支持半星和当前值展示。',
  'Select': '从预设选项中选择一个值，适用于节省空间的单项选择。',
  'Switch': '用于立即生效的开关设置，例如通知、权限或功能启停。',
  'Textarea': '用于收集较长文本内容，支持多行输入与备注场景。',
  'Alert': '在页面内展示需要关注的提示信息，可用于说明、成功、警告或错误反馈。',
  'ActionSheet': '从底部展开操作面板，集中呈现菜单项和链接，并将取消操作单独分隔在底部。',
  'Drawer': '从屏幕边缘展开的侧边面板，适合承载辅助导航、筛选或临时设置。',
  'PullDownRefresh': '通过下拉手势重新加载当前列表或页面内容，适合移动端刷新场景。',
  'Spin': '在异步任务处理中提供加载反馈，也可包裹内容区域表示局部加载。',
  'Skeleton': '在内容尚未加载完成时展示占位轮廓，减少布局跳动并提示加载进度。',
  'Steps': '分阶段呈现流程进度，帮助用户了解当前步骤及后续任务。',
  'Dock': '常驻页面底部的液态玻璃导航栏，适合承载应用中最重要的一级目的地。支持图标、文字、徽标和禁用状态。',
  'Popconfirm': '在执行删除等关键操作前进行轻量确认，降低误操作风险。',
  'Video': '用于播放视频内容，提供基础播放控制和媒体展示。',
  'Audio': '用于播放音频内容，并提供标题和基础播放控制。',
};

const _componentMenuDescriptions = <String, String>{
  'Button': '触发操作或提交任务，支持多种样式与状态。',
  'Link': '用于页面跳转或轻量操作。',
  'Divider': '分隔内容，建立清晰的视觉层次。',
  'Grid': '使用六栅格组合灵活布局。',
  'Space': '统一控制元素间距与排列方式。',
  'Avatar': '展示文字、图标、图片头像及头像组。',
  'Badge': '显示数量、状态或简短提示。',
  'Card': '收纳相关信息、内容与操作。',
  'Collapse': '展开或收起内容，支持手风琴模式。',
  'Empty': '展示暂无数据或无结果状态。',
  'Image': '处理图片加载、填充与预览。',
  'Tabs': '切换相关视图，支持横向滚动。',
  'Tag': '分类、筛选或标记内容。',
  'Timeline': '按顺序展示事件与进度。',
  'Barcode': '展示常见一维条码格式。',
  '2D Barcode': '生成并展示二维码内容。',
  'Form': '组织输入项并收集表单数据。',
  'Cascader': '逐级选择具有层级关系的数据。',
  'Checkbox': '用于多项选择或独立确认。',
  'Calendar': '浏览月份并选择日期。',
  'DatePicker': '选择日期或日期区间。',
  'Input': '收集单行文本，支持常用输入状态。',
  'Input OTP': '输入并校验一次性验证码。',
  'Radio': '从互斥选项中选择一项。',
  'Rate': '通过星级表达评分或满意度。',
  'Select': '从预设选项中选择内容。',
  'Switch': '切换即时生效的设置状态。',
  'Textarea': '收集较长文本或备注信息。',
  'ActionSheet': '从底部展开操作菜单。',
  'Alert': '在页面内展示重要提示。',
  'Drawer': '从屏幕边缘展开临时面板。',
  'Popconfirm': '在关键操作前进行确认。',
  'PullDownRefresh': '通过下拉手势刷新内容。',
  'Spin': '为异步任务或局部内容提供加载反馈。',
  'Skeleton': '内容加载前展示占位轮廓。',
  'Cell': '以列表行展示说明、设置和入口。',
  'Steps': '展示流程阶段与当前进度。',
  'Dock': '常驻底部的导航栏。',
  'Video': '播放视频并提供基础控制。',
  'Audio': '播放音频并提供基础控制。',
};

String _componentDisplayTitle(String englishName) {
  final chineseName = _componentChineseNames[englishName];
  return chineseName == null ? englishName : '$chineseName $englishName';
}

const _componentGroups = [
  _ComponentGroup('通用', [
    _ComponentEntry('Button'),
    _ComponentEntry('Link'),
  ]),
  _ComponentGroup('布局', [
    _ComponentEntry('Divider'),
    _ComponentEntry('Grid'),
    _ComponentEntry('Space'),
  ]),
  _ComponentGroup('数据展示', [
    _ComponentEntry('Avatar'),
    _ComponentEntry('Badge'),
    _ComponentEntry('Card'),
    _ComponentEntry('Collapse'),
    _ComponentEntry('Empty'),
    _ComponentEntry('Image'),
    _ComponentEntry('Tabs'),
    _ComponentEntry('Tag'),
    _ComponentEntry('Timeline'),
  ]),
  _ComponentGroup('机器码', [
    _ComponentEntry('Barcode'),
    _ComponentEntry('2D Barcode'),
  ]),
  _ComponentGroup('表单', [
    _ComponentEntry('Form'),
    _ComponentEntry('Cascader'),
    _ComponentEntry('Checkbox'),
    _ComponentEntry('Calendar'),
    _ComponentEntry('DatePicker'),
    _ComponentEntry('Input'),
    _ComponentEntry('Input OTP'),
    _ComponentEntry('Radio'),
    _ComponentEntry('Rate'),
    _ComponentEntry('Select'),
    _ComponentEntry('Switch'),
    _ComponentEntry('Textarea'),
  ]),
  _ComponentGroup('反馈', [
    _ComponentEntry('ActionSheet'),
    _ComponentEntry('Alert'),
    _ComponentEntry('Drawer'),
    _ComponentEntry('Popconfirm'),
    _ComponentEntry('PullDownRefresh'),
    _ComponentEntry('Spin'),
    _ComponentEntry('Skeleton'),
  ]),
  _ComponentGroup('导航', [
    _ComponentEntry('Cell'),
    _ComponentEntry('Steps'),
    _ComponentEntry('Dock'),
  ]),
  _ComponentGroup('媒体', [
    _ComponentEntry('Video'),
    _ComponentEntry('Audio'),
  ]),
];

class ApronExampleApp extends StatefulWidget {
  const ApronExampleApp({super.key});

  @override
  State<ApronExampleApp> createState() => _ApronExampleAppState();
}

class _ApronExampleAppState extends State<ApronExampleApp> {
  static const _themePreferenceKey = 'apron_design_theme_mode';
  ThemeMode _themeMode = ThemeMode.system;
  bool _showStartup = true;
  String _selectedComponent = '欢迎';
  final ScrollController _componentMenuController = ScrollController();
  bool _loading = false;
  int _refreshRevision = 0;
  String? _actionSheetResult;
  bool _buttonLoading = false;
  DateTime _qrTimestamp = DateTime.now();
  double _rating = 3;
  double _halfRating = 2.5;
  int _tabIndex = 0;
  int _capsuleTabIndex = 0;
  int _orderTabIndex = 0;
  bool _checked = true;
  bool _checkboxIndeterminate = true;
  bool _checkboxPartialValue = false;
  final Set<String> _checkboxPreferences = {'产品更新'};
  bool _rememberLogin = true;
  bool _switchValue = true;
  int _radioValue = 1;
  DateTime? _calendarSingleDate;
  ApronCalendarDateRange? _calendarRange;
  DateTime? _calendarDisplayMonth;
  ApronCalendarValue? _pickedDate;
  ApronCalendarValue _pickedDateRange;
  String? _selectedOption;
  String? _selectedPlan;
  bool _primaryClosableTagVisible = true;
  bool _defaultClosableTagVisible = true;
  int _currentStep = 2;
  int _dockIndex = 0;
  List<String> _cascaderValue = const [];
  List<String> _cascaderThreeValue = const [];
  int _startupCountdown = 3;
  Timer? _startupTimer;
  final _otpController = TextEditingController();
  final _textareaController = TextEditingController();
  final _inputController = TextEditingController();
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  final _cellFormEmailController = TextEditingController();
  final _cellFormPasswordController = TextEditingController();
  String? _loginEmailError;
  String? _loginPasswordError;
  Timer? _qrTimer;
  ApronInputOtpStatus _otpStatus = ApronInputOtpStatus.normal;
  String? _otpResult;

  @override
  void dispose() {
    _startupTimer?.cancel();
    _qrTimer?.cancel();
    _otpController.dispose();
    _textareaController.dispose();
    _inputController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _cellFormEmailController.dispose();
    _cellFormPasswordController.dispose();
    _componentMenuController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
    _startupTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_startupCountdown <= 1) {
        timer.cancel();
        setState(() {
          _showStartup = false;
          _selectedComponent = '欢迎';
        });
      } else {
        setState(() => _startupCountdown--);
      }
    });
  }

  Future<void> _loadThemeMode() async {
    final preferences = await SharedPreferences.getInstance();
    final storedMode = preferences.getString(_themePreferenceKey);
    final mode = switch (storedMode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    if (mounted) setState(() => _themeMode = mode);
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _themePreferenceKey,
      switch (mode) {
        ThemeMode.system => 'system',
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
      },
    );
  }

  void _skipStartup() {
    _startupTimer?.cancel();
    setState(() {
      _showStartup = false;
      _selectedComponent = '欢迎';
    });
  }

  Future<void> _refreshDemoList() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (mounted) setState(() => _refreshRevision++);
  }

  void _startUsing(BuildContext routeContext) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && routeContext.mounted) _openComponentMenu(routeContext);
    });
  }

  Future<void> _openComponentMenu(BuildContext routeContext) =>
      ApronDrawer.show<void>(
        context: routeContext,
        placement: ApronDrawerPlacement.left,
        title: '组件目录',
        width: 300,
        horizontalContentPadding: 0,
        keepScrollPlace: true,
        child: Builder(
          builder: (drawerContext) => KeyedSubtree(
            key: const ValueKey('component_drawer'),
            child: _buildComponentMenu(drawerContext),
          ),
        ),
      );

  Widget _buildComponentMenu(BuildContext drawerContext) => ListView(
        controller: _componentMenuController,
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          _buildComponentMenuItem(
            title: '欢迎',
            description: '返回 Apron Design 主页',
            selected: _selectedComponent == '欢迎',
            onTap: () {
              Navigator.of(drawerContext).pop();
              setState(() => _selectedComponent = '欢迎');
            },
          ),
          for (var groupIndex = 0;
              groupIndex < _componentGroups.length;
              groupIndex++) ...[
            Divider(
              height: 1,
              thickness: 1,
              color: ApronDesignTheme.of(context).border,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 4),
              child: Text(_componentGroups[groupIndex].title,
                  style: TextStyle(
                      color: ApronDesignTheme.of(context).textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ),
            for (final entry in _componentGroups[groupIndex].items)
              _buildComponentMenuItem(
                title: _componentDisplayTitle(entry.title),
                description: _componentMenuDescriptions[entry.title] ?? '',
                selected: _selectedComponent == entry.title,
                showArrow: true,
                onTap: () {
                  setState(() => _selectedComponent = entry.title);
                  if (entry.title == '2D Barcode') {
                    _startQrClock();
                  } else {
                    _qrTimer?.cancel();
                  }
                  Navigator.of(drawerContext).pop();
                },
              ),
          ],
        ],
      );

  Widget _buildComponentMenuItem({
    required String title,
    required String description,
    required bool selected,
    required VoidCallback onTap,
    bool showArrow = false,
  }) {
    final theme = ApronDesignTheme.of(context);
    final color = selected ? ApronColors.secondary500 : theme.text;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: selected
                            ? ApronColors.secondary500
                            : theme.textSecondary,
                        fontSize: 11,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (showArrow)
              Icon(
                Icons.chevron_right,
                size: 22,
                color:
                    selected ? ApronColors.secondary500 : theme.textSecondary,
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDrawerExample(
      BuildContext routeContext, ApronDrawerPlacement placement, String title,
      {bool barrierDismissible = true,
      bool keepScrollPlace = false,
      double? panelHeight = 420}) {
    final isVertical = placement == ApronDrawerPlacement.top ||
        placement == ApronDrawerPlacement.bottom;
    final content = panelHeight == null && isVertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$title：内容撑开面板，不传 height。'),
              const SizedBox(height: 12),
              const Text('适合内容较少、希望面板贴合实际内容高度的场景。'),
              const SizedBox(height: 12),
              const Text('点击遮罩或按返回键即可关闭。'),
            ],
          )
        : ListView(
            padding: const EdgeInsets.symmetric(vertical: 20),
            children: [
              Text('$title：从${switch (placement) {
                ApronDrawerPlacement.left => '左侧',
                ApronDrawerPlacement.right => '右侧',
                ApronDrawerPlacement.top => '上方',
                ApronDrawerPlacement.bottom => '下方',
              }}展开。'),
              const SizedBox(height: 12),
              Text(barrierDismissible
                  ? '点击遮罩或按返回键即可关闭。'
                  : '遮罩点击不会关闭，请使用返回键或标题按钮关闭。'),
              const SizedBox(height: 600),
              const Text('可滚动内容示例。'),
            ],
          );
    return ApronDrawer.show<void>(
      context: routeContext,
      placement: placement,
      title: title,
      leadingButtonText: placement == ApronDrawerPlacement.top ||
              placement == ApronDrawerPlacement.bottom
          ? '取消'
          : null,
      onLeadingPressed: (context) => Navigator.of(context).pop(),
      trailingButtonText: placement == ApronDrawerPlacement.top ||
              placement == ApronDrawerPlacement.bottom
          ? '完成'
          : null,
      onTrailingPressed: (context) => Navigator.of(context).pop(),
      barrierDismissible: barrierDismissible,
      keepScrollPlace: keepScrollPlace,
      height: panelHeight,
      child: content,
    );
  }

  Future<void> _simulateButtonSave() async {
    if (_buttonLoading) return;
    setState(() => _buttonLoading = true);
    await Future<void>.delayed(const Duration(seconds: 5));
    if (mounted) setState(() => _buttonLoading = false);
  }

  void _submitLogin() {
    final email = _loginEmailController.text.trim();
    final password = _loginPasswordController.text;
    final validEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    setState(() {
      _loginEmailError = email.isEmpty
          ? '请输入邮箱'
          : validEmail
              ? null
              : '请输入有效的邮箱地址';
      _loginPasswordError = password.isEmpty
          ? '请输入密码'
          : password.length < 6
              ? '密码至少需要 6 位'
              : null;
    });
    if (_loginEmailError == null && _loginPasswordError == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('表单校验通过，登录示例已提交')));
    }
  }

  void _startQrClock() {
    _qrTimer?.cancel();
    _qrTimestamp = DateTime.now();
    _qrTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _selectedComponent == '2D Barcode') {
        setState(() => _qrTimestamp = DateTime.now());
      }
    });
  }

  String get _qrContent {
    final date = _qrTimestamp.toLocal();
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${date.year}-${twoDigits(date.month)}-${twoDigits(date.day)} '
        '${twoDigits(date.hour)}:${twoDigits(date.minute)}:${twoDigits(date.second)}';
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: ApronColors.secondary600,
          brightness: Brightness.light,
        ).copyWith(
          primary: ApronColors.secondary600,
          secondary: ApronColors.secondary600,
          primaryContainer: ApronColors.secondary50,
          secondaryContainer: ApronColors.secondary50,
          surface: ApronDesignTheme.light.background,
          onSurface: ApronDesignTheme.light.text,
          onSurfaceVariant: ApronDesignTheme.light.textSecondary,
          outline: ApronDesignTheme.light.border,
        ),
        textTheme: ThemeData.light().textTheme.apply(
              bodyColor: ApronDesignTheme.light.text,
              displayColor: ApronDesignTheme.light.text,
            ),
        scaffoldBackgroundColor: ApronDesignTheme.light.background,
        listTileTheme: const ListTileThemeData(
          selectedColor: ApronColors.secondary600,
          selectedTileColor: ApronColors.secondary50,
        ),
        extensions: const [ApronDesignTheme.light],
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: ApronColors.secondary400,
          brightness: Brightness.dark,
        ).copyWith(
          primary: ApronColors.secondary400,
          secondary: ApronColors.secondary400,
          primaryContainer: ApronColors.secondary700,
          secondaryContainer: ApronColors.secondary700,
          surface: ApronDesignTheme.dark.background,
          onSurface: ApronDesignTheme.dark.text,
          onSurfaceVariant: ApronDesignTheme.dark.textSecondary,
          outline: ApronDesignTheme.dark.border,
        ),
        textTheme: ThemeData.dark().textTheme.apply(
              bodyColor: ApronDesignTheme.dark.text,
              displayColor: ApronDesignTheme.dark.text,
            ),
        scaffoldBackgroundColor: ApronDesignTheme.dark.background,
        listTileTheme: ListTileThemeData(
          selectedColor: ApronColors.secondary300,
          selectedTileColor: ApronColors.secondary700.withValues(alpha: 0.45),
        ),
        extensions: const [ApronDesignTheme.dark],
      ),
      home: _showStartup
          ? _StartupPage(
              countdown: _startupCountdown,
              onSkip: _skipStartup,
            )
          : _buildLibrary(),
    );
  }

  Widget _buildLibrary() {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Apron Design',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
        ),
        leading: Builder(
          builder: (menuContext) => IconButton(
            key: const ValueKey('component_menu_button'),
            tooltip: '打开组件菜单',
            icon: const Icon(Icons.menu),
            onPressed: () => _openComponentMenu(menuContext),
          ),
        ),
        actions: [
          PopupMenuButton<ThemeMode>(
            tooltip: '选择显示模式',
            initialValue: _themeMode,
            onSelected: _setThemeMode,
            icon: Icon(switch (_themeMode) {
              ThemeMode.system => Icons.brightness_auto,
              ThemeMode.light => Icons.light_mode,
              ThemeMode.dark => Icons.dark_mode,
            }),
            itemBuilder: (context) => [
              _themeModeMenuItem(
                  ThemeMode.system, '跟随系统', Icons.brightness_auto),
              _themeModeMenuItem(ThemeMode.light, '浅色模式', Icons.light_mode),
              _themeModeMenuItem(ThemeMode.dark, '深色模式', Icons.dark_mode),
            ],
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          final theme = ApronDesignTheme.of(context);
          return DefaultTextStyle.merge(
            style: TextStyle(color: theme.text),
            child: _buildComponentBody(context),
          );
        },
      ),
    );
  }

  Widget _buildComponentBody(BuildContext context) {
    final apron = ApronDesignTheme.of(context);
    if (_selectedComponent == '欢迎') {
      return _WelcomePage(onStart: _startUsing);
    }
    if (_selectedComponent == 'Button') {
      return _buildButtonShowcase(apron);
    }
    if (_selectedComponent == 'Link') {
      return _buildLinkShowcase(context, apron);
    }
    if (_selectedComponent == 'Divider') {
      return _buildDividerShowcase(apron);
    }
    if (_selectedComponent == 'Grid') {
      return _buildGridShowcase(apron);
    }
    if (_selectedComponent == 'Space') {
      return _buildSpaceShowcase(apron);
    }
    if (_selectedComponent == 'Avatar') {
      return _buildAvatarShowcase(apron);
    }
    if (const {'Badge', 'Card', 'Cell', 'Collapse', 'Empty', 'Tag', 'Rate'}
            .contains(_selectedComponent) ||
        const {'Image', 'Tabs', 'Timeline'}.contains(_selectedComponent)) {
      return _buildDataShowcase(apron);
    }
    if (const {
      'Checkbox',
      'Calendar',
      'DatePicker',
      'Input',
      'Input OTP',
      'Radio',
      'Select',
      'Switch',
      'Textarea'
    }.contains(_selectedComponent)) {
      return _buildFormShowcase(apron);
    }
    if (const {
      'Alert',
      'ActionSheet',
      'Drawer',
      'Popconfirm',
      'PullDownRefresh',
      'Spin',
      'Skeleton',
      'Steps',
      'Dock'
    }.contains(_selectedComponent)) {
      return _buildFeedbackShowcase(apron);
    }
    if (const {'Barcode', '2D Barcode'}.contains(_selectedComponent)) {
      return ListView(padding: _showcasePagePadding, children: [
        _sectionTitle(apron, _selectedComponent),
        const SizedBox(height: 12),
        if (_selectedComponent == 'Barcode') ...[
          Text('条形码适合商品识别、物流追踪和票据编号。组件支持 UPC、EAN 及 Code 系列格式，下面分别展示对应格式和示例数据。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 12),
          for (final sample in [
            (ApronBarcodeFormat.upca, 'UPC-A', '036000291452', '常用于北美零售商品编码。'),
            (
              ApronBarcodeFormat.upce,
              'UPC-E',
              '01234565',
              'UPC-A 的压缩格式，适合较短商品编码。'
            ),
            (
              ApronBarcodeFormat.ean13,
              'EAN-13',
              '5901234123457',
              '国际零售商品常用编码，包含 13 位数字。'
            ),
            (ApronBarcodeFormat.ean8, 'EAN-8', '96385074', '适用于包装空间有限的商品。'),
            (
              ApronBarcodeFormat.code128,
              'Code 128',
              'APRON-DESIGN-27',
              '支持较丰富的字符，常用于物流和资产管理。'
            ),
            (ApronBarcodeFormat.code39, 'Code 39', 'APRON27', '常用于库存、工单和设备标识。'),
          ]) ...[
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: ApronCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sample.$2,
                        style: TextStyle(
                            color: apron.text,
                            fontWeight: FontWeight.w600,
                            fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(sample.$4,
                        style: TextStyle(
                            color: apron.textSecondary, fontSize: 12)),
                    const SizedBox(height: 8),
                    ApronBarcode(
                      value: sample.$3,
                      format: sample.$1,
                      width: 280,
                      height: 76,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ] else ...[
          const SizedBox(height: 8),
          Text('二维码可编码文本、链接或其他字符串。此处仅展示一个动态示例：时间内容每秒更新一次，二维码也会同步重新生成。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          _sectionTitle(apron, '动态时间二维码', level: 18),
          const SizedBox(height: 6),
          Text('使用另一台设备扫描，可读取下方显示的同一条时间内容。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: apron.border),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ApronQrCode(value: _qrContent, size: 240),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: apron.backgroundSecondary,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('二维码内容',
                    style: TextStyle(
                        color: apron.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(_qrContent,
                    style: TextStyle(color: apron.text, fontSize: 14)),
              ],
            ),
          ),
        ],
      ]);
    }
    if (_selectedComponent == 'Cascader') {
      return ListView(padding: _showcasePagePadding, children: [
        _sectionTitle(apron, '级联选择 Cascader'),
        const SizedBox(height: 8),
        Text(
            '级联选择适合有父子层级的数据。点击选择框打开底部 Drawer，先滚动选择上级，再选择对应下级；三级模式会继续显示第三列。每列只展示当前层级的候选项。',
            style: TextStyle(
                color: apron.textSecondary, fontSize: 13, height: 1.5)),
        const SizedBox(height: 20),
        _sectionTitle(apron, '两级选择', level: 18),
        const SizedBox(height: 6),
        Text('示例：选择省份与城市。选项较多时可直接在对应滚轮中滑动定位。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const SizedBox(height: 10),
        ApronCascader(
            options: const {
              '浙江省': ['杭州市', '宁波市', '温州市', '嘉兴市', '金华市'],
              '江苏省': ['南京市', '苏州市', '无锡市', '常州市', '扬州市'],
              '广东省': ['广州市', '深圳市', '珠海市', '佛山市', '东莞市'],
              '四川省': ['成都市', '绵阳市', '德阳市', '乐山市'],
              '云南省': ['昆明市', '大理市', '丽江市', '玉溪市'],
            },
            value: _cascaderValue,
            onChanged: (value) => setState(() => _cascaderValue = value)),
        const SizedBox(height: 8),
        Text(
            '当前选择：${_cascaderValue.isEmpty ? '尚未选择' : _cascaderValue.join(' / ')}',
            style: TextStyle(color: apron.textSecondary, fontSize: 12)),
        const SizedBox(height: 24),
        _sectionTitle(apron, '三级选择', level: 18),
        const SizedBox(height: 6),
        Text('示例：选择省份、城市和区县；切换上一级后，下一级候选会随之更新。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const SizedBox(height: 10),
        ApronCascader(
          options: const {},
          threeLevelOptions: const {
            '浙江省': {
              '杭州市': ['西湖区', '拱墅区', '滨江区', '余杭区'],
              '宁波市': ['海曙区', '鄞州区', '江北区', '北仑区'],
              '温州市': ['鹿城区', '瓯海区', '龙湾区'],
            },
            '江苏省': {
              '南京市': ['鼓楼区', '玄武区', '建邺区', '秦淮区'],
              '苏州市': ['姑苏区', '吴中区', '相城区', '虎丘区'],
              '无锡市': ['梁溪区', '滨湖区', '锡山区'],
            },
            '广东省': {
              '广州市': ['天河区', '越秀区', '海珠区', '番禺区'],
              '深圳市': ['南山区', '福田区', '罗湖区', '宝安区'],
              '珠海市': ['香洲区', '斗门区', '金湾区'],
            },
          },
          value: _cascaderThreeValue,
          onChanged: (value) => setState(() => _cascaderThreeValue = value),
        ),
        const SizedBox(height: 8),
        Text(
            '当前选择：${_cascaderThreeValue.isEmpty ? '尚未选择' : _cascaderThreeValue.join(' / ')}',
            style: TextStyle(color: apron.textSecondary, fontSize: 12)),
      ]);
    }
    if (_selectedComponent == 'Form') {
      return ListView(padding: _showcasePagePadding, children: [
        _sectionTitle(apron, 'Form'),
        const SizedBox(height: 8),
        Text('表单用于收集、校验并提交一组相关信息。默认采用纵向布局：标签位于输入框上方，帮助或错误信息紧跟在对应控件下方。',
            style: TextStyle(
                color: apron.textSecondary, fontSize: 13, height: 1.5)),
        const SizedBox(height: 20),
        _sectionTitle(apron, '登录表单', level: 18),
        const SizedBox(height: 8),
        Text('点击登录可查看必填校验；邮箱格式和密码长度也会分别提示错误。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const SizedBox(height: 12),
        AutofillGroup(
          child: ApronForm(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('欢迎回来',
                    style: TextStyle(
                        color: apron.text,
                        fontSize: 18,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('使用邮箱和密码登录你的账户。',
                    style: TextStyle(color: apron.textSecondary, fontSize: 13)),
                const SizedBox(height: 18),
                ApronInput(
                  controller: _loginEmailController,
                  label: '邮箱',
                  required: true,
                  hintText: 'name@example.com',
                  errorText: _loginEmailError,
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (_) {
                    if (_loginEmailError != null) {
                      setState(() => _loginEmailError = null);
                    }
                  },
                ),
                const SizedBox(height: 16),
                ApronInput(
                  controller: _loginPasswordController,
                  label: '密码',
                  required: true,
                  hintText: '至少输入 6 位密码',
                  errorText: _loginPasswordError,
                  obscureText: true,
                  onChanged: (_) {
                    if (_loginPasswordError != null) {
                      setState(() => _loginPasswordError = null);
                    }
                  },
                ),
                const SizedBox(height: 8),
                ApronCheckbox(
                    value: _rememberLogin,
                    onChanged: (value) =>
                        setState(() => _rememberLogin = value),
                    label: Text('记住我',
                        style: TextStyle(color: apron.textSecondary))),
                const SizedBox(height: 12),
                ApronButton(
                    block: true,
                    onPressed: _submitLogin,
                    child: const Text('登录')),
                const SizedBox(height: 12),
                Center(
                  child: Text('忘记密码？联系管理员重置',
                      style:
                          TextStyle(color: apron.textSecondary, fontSize: 12)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        _sectionTitle(apron, '标签与校验信息', level: 18),
        const SizedBox(height: 8),
        Text(
            '普通 label 默认显示在输入框上方；也可以通过 floatingLabel 开启浮动标签。错误时输入框描红，错误提示对齐输入内容起始位置。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const SizedBox(height: 12),
        const ApronInput(
            label: '浮动标签', floatingLabel: true, hintText: '点击后标签浮动到输入框边框上'),
        const SizedBox(height: 16),
        ApronInput(
            label: '邮箱地址',
            required: true,
            hintText: '请输入邮箱',
            errorText: '邮箱格式不正确，请检查后重试'),
        const SizedBox(height: 16),
        const ApronInput(
            label: '账户名称',
            hintText: '输入后会显示帮助信息',
            helperText: '名称长度为 2–20 个字符。'),
      ]);
    }
    if (const {'Video', 'Audio'}.contains(_selectedComponent)) {
      if (_selectedComponent == 'Video') {
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, '视频 Video'),
          const SizedBox(height: 8),
          Text(
            '支持单视频和播放列表，可配置封面、SRT 字幕、倍速、音量与标准全屏。播放列表会在当前视频结束后继续播放；不提供剧场模式。',
            style: TextStyle(
                color: apron.textSecondary, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 20),
          _sectionTitle(apron, '单视频 · 封面与字幕', level: 18),
          const SizedBox(height: 8),
          Text('播放前展示封面图；启用字幕后，SRT 内容会随播放进度同步显示。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          const ApronVideo(
            url:
                'https://mitkimi-prod.oss-cn-beijing.aliyuncs.com/2025/12/29/%E4%B8%93%E8%AE%BF%EF%BC%9A%E4%B8%80%E4%B8%AA%E8%BD%AF%E4%BB%B6%E5%BC%80%E5%8F%91%E8%80%85%E5%AF%B9%E6%9A%B4%E8%B5%B0%E9%9E%8B%E7%9A%84%E7%83%AD%E7%88%B1%E2%80%94%E2%80%94%E5%85%A8%E6%B0%91%E6%9A%B4%E8%B5%B0%E7%BD%91%E7%AB%99%E5%88%B6%E4%BD%9C%E4%BA%BA%E7%94%B0%E6%98%8A%E5%A4%A9%E7%9A%84%E4%B8%93%E8%AE%BF.mp4',
            poster:
                'https://mitkimi-prod.oss-cn-beijing.aliyuncs.com/2025-12-29T16%3A44%3A45-otexlabd.jpg',
            cc: 'https://mitkimi-prod.oss-cn-beijing.aliyuncs.com/2025/12/29/2025-12-29T16%3A46%3A55-iaqgyogo.srt',
          ),
          const SizedBox(height: 24),
          _sectionTitle(apron, '完整播放列表', level: 18),
          const SizedBox(height: 8),
          Text('列表项可分别设置标题、简介、封面与字幕。点击条目切换，也支持顺序连续播放。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          const ApronVideo(
            primaryColor: Color(0xFF1890FF),
            source: [
              ApronVideoSource(
                title: '东拼西凑一台 NAS',
                summary: '系列节目【好甜开箱】第 3 集',
                poster:
                    'https://mitkimi-prod.oss-cn-beijing.aliyuncs.com/2025-12-29T16%3A44%3A45-otexlabd.jpg',
                url:
                    'https://mitkimi-prod.oss-cn-beijing.aliyuncs.com/2025/12/29/720P30fps%E3%80%90%E5%A5%BD%E7%94%9C%E5%BC%80%E7%AE%B1%E3%80%91%E4%B8%9C%E6%8B%BC%E8%A5%BF%E5%87%91%E4%B8%80%E5%8F%B0NAS.mp4',
                cc: 'https://mitkimi-prod.oss-cn-beijing.aliyuncs.com/2025/12/29/2025-12-29T16%3A46%3A55-iaqgyogo.srt',
              ),
              ApronVideoSource(
                title: '专访：一个软件开发者对暴走鞋的热爱',
                summary: '全民暴走节目创始人专访',
                url:
                    'https://mitkimi-prod.oss-cn-beijing.aliyuncs.com/2025/12/29/%E4%B8%93%E8%AE%BF%EF%BC%9A%E4%B8%80%E4%B8%AA%E8%BD%AF%E4%BB%B6%E5%BC%80%E5%8F%91%E8%80%85%E5%AF%B9%E6%9A%B4%E8%B5%B0%E9%9E%8B%E7%9A%84%E7%83%AD%E7%88%B1%E2%80%94%E2%80%94%E5%85%A8%E6%B0%91%E6%9A%B4%E8%B5%B0%E7%BD%91%E7%AB%99%E5%88%B6%E4%BD%9C%E4%BA%BA%E7%94%B0%E6%98%8A%E5%A4%A9%E7%9A%84%E4%B8%93%E8%AE%BF.mp4',
              ),
              ApronVideoSource(
                title: '竖屏视频 · 1 个阳光少年',
                summary: '竖屏比例视频示例',
                url:
                    'https://mitkimi-prod.oss-cn-beijing.aliyuncs.com/2025/12/29/2025-12-29T16%3A49%3A17-pysagitn.mp4',
              ),
              ApronVideoSource(
                title: 'Sunday chill in full rubber',
                summary: '播放列表中的普通视频项目',
                url:
                    'https://mitkimi-prod.oss-cn-beijing.aliyuncs.com/2025/12/29/Sunday%20chill%20in%20full%20rubber.mp4',
              ),
            ],
          ),
        ]);
      }
      return ListView(padding: _showcasePagePadding, children: [
        _sectionTitle(apron, '音频 Audio'),
        const SizedBox(height: 8),
        Text(
          '支持单曲与播放列表，可展示封面、标题、简介和 LRC 同步歌词。播放控制包括上一首、下一首、播放暂停、进度、音量与静音。整体沿用 media-apron 的深色媒体控制层和封面叠加布局。',
          style:
              TextStyle(color: apron.textSecondary, fontSize: 13, height: 1.5),
        ),
        const SizedBox(height: 20),
        _sectionTitle(apron, '基础音频', level: 18),
        const SizedBox(height: 8),
        Text('不配置封面时使用深色播放器底色与默认音乐图标。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const SizedBox(height: 12),
        const ApronAudio(
          url:
              'https://mitkimi-prod.oss-cn-beijing.aliyuncs.com/2025/12/29/music.mp3',
          title: '轻音乐示例',
          summary: '单曲播放 · 无封面',
        ),
        const SizedBox(height: 24),
        _sectionTitle(apron, '封面与同步歌词', level: 18),
        const SizedBox(height: 8),
        Text('LRC 歌词按时间戳自动定位并高亮当前行；也可传入歌词地址或内嵌 LRC 文本。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const SizedBox(height: 12),
        const ApronAudio(
          url:
              'https://cdn.offontime.com/mp3/Ambala%2CSantino%20Surfers%20-%20Morning%20Lights.mp3',
          title: 'Morning Lights',
          summary: '歌词同步与封面展示',
          poster: 'https://cdn.offontime.com/images/p03.jpg',
          primaryColor: Color(0xFF1890FF),
          lyrics: '[00:00.00]Morning Lights\n'
              '[00:03.50]这是一个美妙的开始\n'
              '[00:07.00]音符在空气中跳跃\n'
              '[00:10.50]旋律轻轻流淌',
        ),
        const SizedBox(height: 24),
        _sectionTitle(apron, '播放列表', level: 18),
        const SizedBox(height: 8),
        Text('列表项支持独立封面、简介和歌词。点击条目切换，也可以通过控制栏切换前后曲目。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const SizedBox(height: 12),
        const ApronAudio(
          primaryColor: Color(0xFF1890FF),
          source: [
            ApronAudioSource(
              title: '第一首歌曲',
              summary: '舒缓的器乐片段',
              poster: 'https://cdn.offontime.com/images/p03.jpg',
              url:
                  'https://mitkimi-prod.oss-cn-beijing.aliyuncs.com/2025/12/29/music.mp3',
              lyrics: '[00:00.00]第一首歌曲\n[00:04.00]舒缓的器乐片段',
            ),
            ApronAudioSource(
              title: '第二首歌曲',
              summary: 'Chaconne in F Minor',
              poster:
                  'https://cdn.offontime.com/images/pexels-photo-39771661.jpg',
              url:
                  'https://cdn.offontime.com/mp3/Simone%20Stella%20-%20Chaconne%20in%20F%20Minor%2C%20P.43.mp3',
            ),
          ],
        ),
      ]);
    }
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${_componentDisplayTitle(_selectedComponent)} 正在开发中',
            style: TextStyle(
              color: apron.text,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _componentDescriptions[_selectedComponent] ?? '',
            textAlign: TextAlign.center,
            style: TextStyle(color: apron.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildButtonShowcase(ApronDesignTheme apron) {
    return ListView(
      padding: _showcasePagePadding,
      children: [
        _sectionTitle(apron, 'Button'),
        const SizedBox(height: 16),
        _sectionTitle(apron, '常用按钮类型', level: 18),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ApronButton(onPressed: () {}, child: const Text('Primary')),
            const ApronButton(
              variant: ApronButtonVariant.secondary,
              onPressed: _noop,
              child: Text('Secondary'),
            ),
            const ApronButton(
              variant: ApronButtonVariant.standard,
              onPressed: _noop,
              child: Text('Default'),
            ),
            const ApronButton(
              danger: true,
              dashed: true,
              onPressed: _noop,
              child: Text('Danger + dashed'),
            ),
          ],
        ),
        const SizedBox(height: 28),
        _sectionTitle(apron, '内容宽度与间距', level: 18),
        const SizedBox(height: 8),
        Text(
          '按钮默认跟随文字和图标的实际宽度，不会强制占满一行，因此适合并排组合。点击按钮可体验限制在按钮形状内部的涟漪反馈。',
          style: TextStyle(color: apron.textSecondary, fontSize: 14),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const ApronButton(onPressed: _noop, child: Text('保存')),
            const ApronButton(
              variant: ApronButtonVariant.secondary,
              onPressed: _noop,
              child: Text('取消'),
            ),
            const ApronButton(
              variant: ApronButtonVariant.text,
              onPressed: _noop,
              child: Text('Text action'),
            ),
            const ApronButton(
              variant: ApronButtonVariant.link,
              onPressed: _noop,
              child: Text('Link action'),
            ),
          ],
        ),
        const SizedBox(height: 28),
        _sectionTitle(apron, '状态与尺寸', level: 18),
        const SizedBox(height: 8),
        Text(
          '按钮支持小尺寸、加载中和禁用状态，也可以在文案两侧添加图标。加载中或禁用时不会响应点击。',
          style: TextStyle(color: apron.textSecondary, fontSize: 14),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const ApronButton(
              size: ApronButtonSize.sm,
              onPressed: _noop,
              child: Text('Small'),
            ),
            ApronButton(
              loading: _buttonLoading,
              onPressed: _simulateButtonSave,
              leadingIcon: const Icon(Icons.save_outlined),
              child: Text(_buttonLoading ? '正在保存…' : '点击查看加载态'),
            ),
            const ApronButton(
              onPressed: null,
              leadingIcon: Icon(Icons.lock_outline),
              child: Text('Disabled'),
            ),
            const ApronButton(
              variant: ApronButtonVariant.secondary,
              onPressed: _noop,
              leadingIcon: Icon(Icons.add),
              trailingIcon: Icon(Icons.arrow_forward),
              child: Text('With icons'),
            ),
          ],
        ),
        const SizedBox(height: 28),
        _sectionTitle(apron, '整行按钮', level: 18),
        const SizedBox(height: 8),
        Text(
          '在提交或主要流程操作中，可以设置 block 让按钮填满父容器宽度。',
          style: TextStyle(color: apron.textSecondary, fontSize: 14),
        ),
        const SizedBox(height: 12),
        const ApronButton(
          block: true,
          onPressed: _noop,
          child: Text('占满容器宽度'),
        ),
      ],
    );
  }

  Widget _buildLinkShowcase(BuildContext context, ApronDesignTheme apron) {
    void showLinkFeedback(String label) {
      final messenger = ScaffoldMessenger.of(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('已点击「$label」链接'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }

    return ListView(
      padding: _showcasePagePadding,
      children: [
        _sectionTitle(apron, 'Link'),
        const SizedBox(height: 24),
        _sectionTitle(apron, '颜色与强调方式', level: 18),
        const SizedBox(height: 8),
        Text(
          '链接通常用于轻量跳转或辅助操作，不需要按钮的背景和边框。主色链接用于强调当前页面的主要关联，次色链接适合一般跳转；常显下划线可以进一步提示文字可点击。',
          style:
              TextStyle(color: apron.textSecondary, fontSize: 14, height: 1.5),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 18,
          runSpacing: 16,
          children: [
            ApronLink(
              onPressed: () => showLinkFeedback('次要'),
              child: const Text('次要链接'),
            ),
            ApronLink(
              variant: ApronLinkVariant.primary,
              onPressed: () => showLinkFeedback('主色下划线'),
              child: const Text('主色链接'),
            ),
            ApronLink(
              underline: ApronLinkUnderline.always,
              onPressed: () => showLinkFeedback('常显下划线'),
              child: const Text('常显下划线'),
            ),
            ApronLink(
              danger: true,
              onPressed: () => showLinkFeedback('危险'),
              child: const Text('危险链接'),
            ),
            const ApronLink(
              onPressed: null,
              child: Text('禁用链接'),
            ),
          ],
        ),
        const SizedBox(height: 28),
        _sectionTitle(apron, '文字中的链接', level: 18),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            style: TextStyle(color: apron.text, fontSize: 14, height: 1.6),
            children: [
              const TextSpan(text: '链接也可以放在一段说明文字中，例如查看 '),
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: ApronLink(
                  variant: ApronLinkVariant.primary,
                  underline: ApronLinkUnderline.always,
                  onPressed: () => showLinkFeedback('组件文档'),
                  child: const Text('组件文档'),
                ),
              ),
              const TextSpan(text: ' 了解更多组件用法。'),
            ],
          ),
        ),
        const SizedBox(height: 28),
        _sectionTitle(apron, '触屏点击反馈', level: 18),
        const SizedBox(height: 8),
        Text(
          '手机和平板没有鼠标悬停状态，因此这里不展示 hover 专属用法。点击任意可用链接，会出现操作提示，便于在演示中确认已触发。',
          style:
              TextStyle(color: apron.textSecondary, fontSize: 14, height: 1.5),
        ),
      ],
    );
  }

  Widget _buildDividerShowcase(ApronDesignTheme apron) {
    return ListView(
      padding: _showcasePagePadding,
      children: [
        _sectionTitle(apron, 'Divider'),
        const SizedBox(height: 24),
        _sectionTitle(apron, '基础分割与虚线', level: 18),
        const SizedBox(height: 4),
        const ApronDivider(margin: EdgeInsets.symmetric(vertical: 12)),
        Text('基础实线适合分隔相邻区块。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const ApronDivider(
            dashed: true, margin: EdgeInsets.symmetric(vertical: 12)),
        Text('虚线可以用于次级分组或非强制性的内容分隔。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const SizedBox(height: 24),
        _sectionTitle(apron, '带标题分割', level: 18),
        const SizedBox(height: 4),
        const ApronDivider(child: Text('左侧标题')),
        const ApronDivider(
          align: ApronDividerAlign.center,
          child: Text('居中标题'),
        ),
        const ApronDivider(
          align: ApronDividerAlign.right,
          child: Text('右侧标题'),
        ),
        Text('标题可以放在分割线左侧、中间或右侧，适合给长列表或表单分组命名。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
      ],
    );
  }

  Widget _buildGridShowcase(ApronDesignTheme apron) {
    return ListView(
      padding: _showcasePagePadding,
      children: [
        _sectionTitle(apron, 'Grid'),
        const SizedBox(height: 18),
        _sectionTitle(apron, '基础列宽', level: 18),
        const SizedBox(height: 10),
        ApronGridRow(
          children: [_gridTile(apron, 'col-6')],
        ),
        const SizedBox(height: 8),
        ApronGridRow(
          children: [
            _gridTile(apron, 'col-3', span: 3),
            _gridTile(apron, 'col-3', span: 3, light: true),
          ],
        ),
        const SizedBox(height: 8),
        ApronGridRow(
          children: [
            _gridTile(apron, 'col-2', span: 2),
            _gridTile(apron, 'col-2', span: 2, light: true),
            _gridTile(apron, 'col-2', span: 2),
          ],
        ),
        const SizedBox(height: 22),
        _sectionTitle(apron, '水平与垂直间距', level: 18),
        const SizedBox(height: 4),
        Text('gutter 控制列间距，verticalGutter 控制换行后的行间距。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const SizedBox(height: 10),
        ApronGridRow(
          gutter: 12,
          verticalGutter: 12,
          children: [
            for (var i = 0; i < 8; i++)
              _gridTile(apron, 'col-6', light: i.isOdd),
          ],
        ),
        const SizedBox(height: 22),
        const SizedBox(height: 20),
        _sectionTitle(apron, '列偏移', level: 18),
        const SizedBox(height: 4),
        Text('offset 以栅格列为单位向右留白，可用于不对称布局。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const SizedBox(height: 10),
        ApronGridRow(
          children: [
            _gridTile(apron, 'offset-2', span: 2, offset: 2),
          ],
        ),
        const SizedBox(height: 22),
        const SizedBox(height: 20),
        _sectionTitle(apron, '响应式列宽', level: 18),
        const SizedBox(height: 4),
        Text('根据容器宽度切换列跨度；示例在窄屏占满一行，在较宽布局中并排显示。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const SizedBox(height: 10),
        ApronGridRow(
          children: [
            ApronGridCol(
              span: 3,
              xs: 6,
              sm: 3,
              child: _gridBox(apron, 'xs-6 / sm-3'),
            ),
            ApronGridCol(
              span: 3,
              xs: 6,
              sm: 3,
              child: _gridBox(apron, 'xs-6 / sm-3', light: true),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSpaceShowcase(ApronDesignTheme apron) {
    Widget box(String label, {double height = 40}) => Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: apron.secondary,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(label, style: const TextStyle(color: Colors.white)),
        );

    return ListView(
      padding: _showcasePagePadding,
      children: [
        _sectionTitle(apron, 'Space'),
        const SizedBox(height: 24),
        _sectionTitle(apron, '水平方向（默认）', level: 18),
        const SizedBox(height: 6),
        Text('用于排列同一行中的按钮、标签或图标，并统一元素之间的留白。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const SizedBox(height: 12),
        ApronSpace(children: [box('Item 1'), box('Item 2'), box('Item 3')]),
        const SizedBox(height: 24),
        _sectionTitle(apron, '垂直方向', level: 18),
        const SizedBox(height: 6),
        Text('纵向组合字段、说明和操作时，可通过方向属性保持一致的间隔。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const SizedBox(height: 12),
        ApronSpace(
          orientation: ApronSpaceOrientation.vertical,
          size: ApronSpaceSize.small,
          children: [box('Small 1'), box('Small 2'), box('Small 3')],
        ),
        const SizedBox(height: 24),
        _sectionTitle(apron, '间距尺寸', level: 18),
        const SizedBox(height: 6),
        Text('小、中、大分别提供预设间距，也可以直接指定自定义像素值。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const SizedBox(height: 12),
        for (final (label, size) in [
          ('Small · 8', ApronSpaceSize.small),
          ('Middle · 16', ApronSpaceSize.middle),
          ('Large · 24', ApronSpaceSize.large),
        ]) ...[
          ApronSpace(size: size, children: [box(label), box('B'), box('C')]),
          const SizedBox(height: 12),
        ],
        ApronSpace(
          spacing: 32,
          children: [box('Custom · 32'), box('B'), box('C')],
        ),
        const SizedBox(height: 24),
        _sectionTitle(apron, '水平自动换行', level: 18),
        const SizedBox(height: 6),
        Text('空间不足时自动换到下一行，适合响应式标签组和操作区。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ApronSpace(
            wrap: true,
            spacing: 10,
            children: [for (var i = 1; i <= 8; i++) box('Item $i')],
          ),
        ),
        const SizedBox(height: 24),
        _sectionTitle(apron, '垂直对齐', level: 18),
        const SizedBox(height: 6),
        Text('横向排列不同高度的内容时，可以让它们沿交叉轴居中对齐。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const SizedBox(height: 12),
        ApronSpace(
          align: ApronSpaceAlign.center,
          children: [
            box('Short', height: 32),
            box('Medium', height: 52),
            box('Tall', height: 72),
          ],
        ),
      ],
    );
  }

  Widget _buildAvatarShowcase(ApronDesignTheme apron) {
    return ListView(
      padding: _showcasePagePadding,
      children: [
        _sectionTitle(apron, 'Avatar'),
        const SizedBox(height: 24),
        _sectionTitle(apron, '尺寸', level: 18),
        const SizedBox(height: 6),
        Text('根据页面密度选择尺寸：小头像适合紧凑列表，大头像适合个人资料或主视觉。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const SizedBox(height: 12),
        const ApronSpace(
          align: ApronSpaceAlign.center,
          children: [
            ApronAvatar(size: ApronAvatarSize.mini, child: Text('A')),
            ApronAvatar(size: ApronAvatarSize.small, child: Text('B')),
            ApronAvatar(size: ApronAvatarSize.middle, child: Text('C')),
            ApronAvatar(size: ApronAvatarSize.large, child: Text('D')),
          ],
        ),
        const SizedBox(height: 24),
        _sectionTitle(apron, '形状与内容', level: 18),
        const SizedBox(height: 6),
        Text('支持圆形或圆角方形，可用姓名缩写、字符或图标作为图片缺省内容。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const SizedBox(height: 12),
        const ApronSpace(
          align: ApronSpaceAlign.center,
          children: [
            ApronAvatar(child: Text('圆')),
            ApronAvatar(square: true, child: Text('方')),
            ApronAvatar(child: Icon(Icons.person)),
            ApronAvatar(square: true, child: Icon(Icons.face)),
          ],
        ),
        const SizedBox(height: 24),
        _sectionTitle(apron, '头像组', level: 18),
        const SizedBox(height: 6),
        Text('头像组会将多个成员头像重叠排列，常用于协作者或参与人列表。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const SizedBox(height: 12),
        ApronAvatarGroup(
          children: const [
            ApronAvatar(child: Text('A')),
            ApronAvatar(child: Text('B')),
            ApronAvatar(child: Text('C')),
            ApronAvatar(child: Text('D')),
          ],
        ),
        const SizedBox(height: 24),
        _sectionTitle(apron, '图片头像', level: 18),
        const SizedBox(height: 6),
        Text('图片自动裁切填充头像区域；网络图片不可用时会回退到默认人像图标。',
            style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        const SizedBox(height: 12),
        const ApronSpace(
          align: ApronSpaceAlign.center,
          children: [
            ApronAvatar(
              image: NetworkImage('https://i.pravatar.cc/128?img=12'),
              alt: '用户头像示例一',
            ),
            ApronAvatar(
              image: NetworkImage('https://i.pravatar.cc/128?img=32'),
              alt: '用户头像示例二',
              size: ApronAvatarSize.large,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDataShowcase(ApronDesignTheme apron) {
    switch (_selectedComponent) {
      case 'Badge':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, 'Badge'),
          const SizedBox(height: 8),
          Text('Badge 用于在图标或内容右上角显示数量、状态点或短文本。徽标会锚定在目标右上角，多位数内容会向右扩展。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          _sectionTitle(apron, '计数与状态提示', level: 18),
          const SizedBox(height: 6),
          Text('未读消息、待办数量、在线状态和新内容提示等常见用法。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 18),
          Wrap(
            spacing: 34,
            runSpacing: 28,
            children: const [
              _BadgeExample(
                  label: '少量计数',
                  badge: ApronBadge(
                      count: 5,
                      child: Icon(Icons.notifications_outlined, size: 26))),
              _BadgeExample(
                  label: '超出上限',
                  badge: ApronBadge(
                      count: 128, child: Icon(Icons.mail_outline, size: 26))),
              _BadgeExample(
                  label: '圆点提示',
                  badge: ApronBadge(
                      dot: true,
                      child: Icon(Icons.chat_bubble_outline, size: 26))),
              _BadgeExample(
                  label: '自定义文本',
                  badge: ApronBadge(
                      content: 'NEW',
                      child: Icon(Icons.local_offer_outlined, size: 26))),
            ],
          ),
          const SizedBox(height: 24),
          _sectionTitle(apron, '不同数字长度', level: 18),
          const SizedBox(height: 6),
          Text('徽标始终锚定右上角；数字变长时只增加徽标自身宽度，不挤压主体内容。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 18),
          Wrap(
            spacing: 34,
            runSpacing: 28,
            children: [
              for (final count in [1, 12, 99, 128])
                _BadgeExample(
                  label: '$count 条',
                  badge: ApronBadge(
                    count: count,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: apron.backgroundSecondary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(Icons.person_outline,
                          color: apron.textSecondary, size: 22),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          _sectionTitle(apron, '无徽标状态', level: 18),
          const SizedBox(height: 8),
          Text('计数为 0 时默认隐藏徽标，主体仍正常显示。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 14),
          const ApronBadge(
              count: 0, child: Icon(Icons.shopping_cart_outlined, size: 26)),
        ]);
      case 'Card':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, 'Card'),
          const SizedBox(height: 8),
          Text('Card 用于将相关信息和操作组织在独立区域中。可按内容需要组合标题、正文和底部操作区，也可以只使用一个内容区。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          _sectionTitle(apron, '标题、内容与操作', level: 18),
          const SizedBox(height: 10),
          ApronCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ApronCardHeader(
                  title: Text('项目概览',
                      style: TextStyle(color: apron.text, fontSize: 15)),
                  extra: Icon(Icons.more_horiz, color: apron.textSecondary),
                ),
                ApronCardBody(
                  child: Text('将标题、说明和相关操作放在同一张卡片中，适用于项目摘要、通知详情等内容。',
                      style:
                          TextStyle(color: apron.textSecondary, height: 1.5)),
                ),
                ApronCardFooter(
                  child: Row(
                    children: [
                      Text('更新时间：刚刚',
                          style: TextStyle(
                              color: apron.textSecondary, fontSize: 12)),
                      const Spacer(),
                      ApronButton(
                          size: ApronButtonSize.sm,
                          variant: ApronButtonVariant.secondary,
                          onPressed: _noop,
                          child: const Text('查看详情')),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle(apron, '纯内容卡片', level: 18),
          const SizedBox(height: 10),
          ApronCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('使用提示',
                    style: TextStyle(
                        color: apron.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text('不需要分区时，可以直接放置正文内容。卡片会提供统一的背景、边框与圆角。',
                    style: TextStyle(color: apron.textSecondary, height: 1.5)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle(apron, '图标与摘要', level: 18),
          const SizedBox(height: 10),
          ApronCard(
            child: Column(
              children: [
                ApronCardHeader(
                  title: Text('存储空间',
                      style: TextStyle(color: apron.text, fontSize: 15)),
                  extra: Icon(Icons.storage_outlined,
                      color: apron.textSecondary, size: 20),
                ),
                ApronCardBody(
                  child: Row(
                    children: [
                      Icon(Icons.cloud_done_outlined,
                          size: 32, color: apron.secondary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('已使用 6.4 GB',
                                style: TextStyle(
                                    color: apron.text,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text('总容量 20 GB · 剩余 13.6 GB',
                                style: TextStyle(
                                    color: apron.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle(apron, '数据摘要卡片', level: 18),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final item in [
                ('本月访问', '12,840', Icons.trending_up),
                ('待处理', '08', Icons.pending_actions_outlined),
              ]) ...[
                Expanded(
                  child: ApronCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(item.$3, color: apron.secondary, size: 20),
                        const SizedBox(height: 12),
                        Text(item.$2,
                            style: TextStyle(
                                color: apron.text,
                                fontSize: 20,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(item.$1,
                            style: TextStyle(
                                color: apron.textSecondary, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
                if (item != ('待处理', '08', Icons.pending_actions_outlined))
                  const SizedBox(width: 12),
              ],
            ],
          ),
          const SizedBox(height: 20),
          _sectionTitle(apron, '带有底部操作', level: 18),
          const SizedBox(height: 10),
          ApronCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ApronCardHeader(
                  title: Text('草稿已保存',
                      style: TextStyle(color: apron.text, fontSize: 15)),
                ),
                ApronCardBody(
                  child: Text('文档已于 10:42 自动保存。你可以继续编辑，或打开草稿预览。',
                      style:
                          TextStyle(color: apron.textSecondary, height: 1.5)),
                ),
                ApronCardFooter(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ApronButton(
                          size: ApronButtonSize.sm,
                          variant: ApronButtonVariant.text,
                          onPressed: _noop,
                          child: const Text('稍后处理')),
                      const SizedBox(width: 8),
                      ApronButton(
                          size: ApronButtonSize.sm,
                          onPressed: _noop,
                          child: const Text('继续编辑')),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ]);
      case 'Cell':
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            Padding(
              padding: _showcasePagePadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(apron, '单元格 Cell'),
                  const SizedBox(height: 8),
                  Text(
                      'Cell 常用于设置页或详情页，把标题、说明、图标、右侧内容和跳转入口排成紧凑的行。组内行与行之间连续排列，分组之间通过留白区分；边线延伸到屏幕边缘。',
                      style: TextStyle(
                          color: apron.textSecondary,
                          fontSize: 13,
                          height: 1.5)),
                ],
              ),
            ),
            ApronCellGroup(
              title: '账户设置',
              children: [
                ApronCellItem(
                  icon: Icon(Icons.person_outline),
                  title: '个人资料',
                  description: '头像、昵称与个人介绍',
                  link: true,
                  onTap: _noop,
                ),
                ApronCellItem(
                  icon: Icon(Icons.notifications_none),
                  title: '消息通知',
                  content: ApronSwitch(
                      value: true,
                      onChanged: _noopSwitch,
                      size: ApronSwitchSize.mini),
                ),
                ApronCellItem(
                  icon: Icon(Icons.language),
                  title: '语言',
                  content: Text('简体中文',
                      style:
                          TextStyle(color: apron.textSecondary, fontSize: 13)),
                  link: true,
                  onTap: _noop,
                ),
              ],
            ),
            const SizedBox(height: 20),
            ApronCellGroup(
              title: '帮助与支持',
              children: [
                ApronCellItem(
                    title: '常见问题',
                    description: '查看使用指南和常见解答',
                    link: true,
                    onTap: _noop),
                ApronCellItem(
                    icon: Icon(Icons.info_outline),
                    title: '关于 Apron Design',
                    content: Text('27.0.0',
                        style: TextStyle(
                            color: apron.textSecondary, fontSize: 13))),
              ],
            ),
            const SizedBox(height: 24),
            Padding(
              padding: _showcasePagePadding,
              child: Text('CellItem 高度为 56px，约为初版高度的 1.4 倍；图标可选，链接行会显示右侧箭头。',
                  style: TextStyle(
                      color: apron.textSecondary, fontSize: 12, height: 1.5)),
            ),
          ],
        );
      case 'Collapse':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, 'Collapse'),
          const SizedBox(height: 24),
          _sectionTitle(apron, '基础展开', level: 18),
          const SizedBox(height: 6),
          Text('每一项可以独立展开或收起，适合常见问题、设置说明和分组内容。点击标题即可切换，不会出现涟漪效果。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 12),
          ApronCollapse(items: [
            ApronCollapseItem(
                title: const Text('什么是 Apron Design？'),
                child: Text('Apron Design 是一套关注一致体验的组件库，提供常见界面元素和交互模式。',
                    style: TextStyle(color: apron.textSecondary, height: 1.5)),
                initiallyExpanded: true),
            ApronCollapseItem(
                title: const Text('如何使用组件？'),
                child: Text('从组件目录选择所需组件，参考演示中的样式与状态，再按项目需求组合。',
                    style: TextStyle(color: apron.textSecondary, height: 1.5))),
            ApronCollapseItem(
                title: const Text('目前覆盖哪些场景？'),
                child: Text('包含布局、数据展示、表单和反馈等常见界面场景。',
                    style: TextStyle(color: apron.textSecondary, height: 1.5))),
          ]),
          const SizedBox(height: 24),
          _sectionTitle(apron, '手风琴模式', level: 18),
          const SizedBox(height: 6),
          Text('手风琴模式下同一时间只展开一项，打开新项目时其他项目会自动收起。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 12),
          ApronCollapse(accordion: true, items: [
            ApronCollapseItem(
                title: const Text('账户安全'),
                child: const Text('管理密码、登录设备和账户保护选项。')),
            ApronCollapseItem(
                title: const Text('通知偏好'),
                child: const Text('选择希望接收的消息类型和提醒方式。')),
            ApronCollapseItem(
                title: const Text('隐私设置'),
                child: const Text('管理个人资料展示范围与数据使用偏好。')),
          ]),
          const SizedBox(height: 24),
          _sectionTitle(apron, '默认展开', level: 18),
          const SizedBox(height: 6),
          Text('适合让最重要的信息在进入页面时直接可见，其他内容仍可按需展开。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 12),
          ApronCollapse(items: [
            ApronCollapseItem(
              title: const Text('配送信息'),
              initiallyExpanded: true,
              child: Text('订单确认后通常会在 1–2 个工作日内发出，可在订单详情中查看物流状态。',
                  style: TextStyle(color: apron.textSecondary, height: 1.5)),
            ),
            ApronCollapseItem(
              title: const Text('退换说明'),
              child: Text('商品签收后请在规定期限内提交申请。',
                  style: TextStyle(color: apron.textSecondary, height: 1.5)),
            ),
          ]),
        ]);
      case 'Empty':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, 'Empty'),
          const SizedBox(height: 8),
          Text(
              '空状态用于反馈当前没有可展示的数据，并帮助用户理解原因或下一步操作。可结合图标、简短说明和轻量操作，覆盖首次使用、搜索无结果及内容已清空等情况。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 18),
          _sectionTitle(apron, '可操作空状态', level: 18),
          const SizedBox(height: 8),
          ApronEmpty(
              description: '暂无内容',
              action: ApronButton(
                  size: ApronButtonSize.sm,
                  onPressed: _noop,
                  child: const Text('刷新'))),
          const SizedBox(height: 16),
          _sectionTitle(apron, '常见场景', level: 18),
          const SizedBox(height: 8),
          const ApronEmpty(
              description: '暂无搜索结果，试试更换关键词', icon: Icon(Icons.search)),
          const SizedBox(height: 16),
          const ApronEmpty(
              description: '还没有图片，上传后会显示在这里', icon: Icon(Icons.image_outlined)),
          const SizedBox(height: 16),
          const ApronEmpty(
              description: '暂无文件记录',
              icon: Icon(Icons.insert_drive_file_outlined)),
          const SizedBox(height: 16),
          const ApronEmpty(
              description: '网络暂不可用，请检查连接后重试',
              icon: Icon(Icons.wifi_off_outlined)),
          const SizedBox(height: 16),
          const ApronEmpty(
              description: '列表已清空',
              icon: Icon(Icons.remove_shopping_cart_outlined)),
        ]);
      case 'Tag':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, 'Tag'),
          const SizedBox(height: 8),
          Text('Tag 用于标记分类、状态或属性。支持默认和主色两种胶囊样式，也可以设置为可关闭标签。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          _sectionTitle(apron, '样式变体', level: 18),
          const SizedBox(height: 6),
          Text('主色标签用于强调重点；默认标签适合普通分类信息。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          ApronSpace(wrap: true, spacing: 10, children: const [
            ApronTag(primary: true, child: Text('Primary 标签')),
            ApronTag(child: Text('Default 标签')),
            ApronTag(primary: true, child: Text('进行中')),
            ApronTag(child: Text('草稿')),
          ]),
          const SizedBox(height: 24),
          _sectionTitle(apron, '可关闭标签', level: 18),
          const SizedBox(height: 6),
          Text('点击标签右侧的关闭图标即可移除；可用于已选筛选条件或可编辑标签列表。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          ApronSpace(wrap: true, spacing: 10, children: [
            if (_primaryClosableTagVisible)
              ApronTag(
                  primary: true,
                  closable: true,
                  onClose: () =>
                      setState(() => _primaryClosableTagVisible = false),
                  child: const Text('Primary 可关闭')),
            if (_defaultClosableTagVisible)
              ApronTag(
                  closable: true,
                  onClose: () =>
                      setState(() => _defaultClosableTagVisible = false),
                  child: const Text('Default 可关闭')),
            if (!_primaryClosableTagVisible || !_defaultClosableTagVisible)
              ApronButton(
                  size: ApronButtonSize.sm,
                  variant: ApronButtonVariant.text,
                  onPressed: () => setState(() {
                        _primaryClosableTagVisible = true;
                        _defaultClosableTagVisible = true;
                      }),
                  child: const Text('重置示例')),
          ]),
          const SizedBox(height: 24),
          _sectionTitle(apron, '组合展示', level: 18),
          const SizedBox(height: 6),
          Text('多个标签可换行排列，常用于文章标签、商品属性和筛选条件。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          ApronSpace(wrap: true, spacing: 8, children: const [
            ApronTag(child: Text('设计系统')),
            ApronTag(child: Text('Flutter')),
            ApronTag(primary: true, child: Text('组件库')),
            ApronTag(child: Text('开源项目')),
            ApronTag(primary: true, child: Text('持续更新')),
          ]),
        ]);
      case 'Rate':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, '评分 Rate'),
          const SizedBox(height: 8),
          Text('Rate 用星级表达满意度、质量或服务评价。支持点击选择、拖动连续调整、半星评分和只读展示；count 可改变星星总数。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 22),
          _sectionTitle(apron, '交互评分', level: 18),
          const SizedBox(height: 8),
          Text('点击星星选择整数评分，也可以在星星区域横向拖动调整。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          ApronRate(
              value: _rating,
              onChanged: (value) => setState(() => _rating = value)),
          const SizedBox(height: 8),
          Text('当前评分：${_rating.toStringAsFixed(0)} / 5',
              style: TextStyle(color: apron.textSecondary)),
          const SizedBox(height: 24),
          _sectionTitle(apron, '半星评分', level: 18),
          const SizedBox(height: 8),
          Text('启用 allowHalf 后可通过拖动设置 0.5 的步进值。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          ApronRate(
            value: _halfRating,
            allowHalf: true,
            onChanged: (value) => setState(() => _halfRating = value),
          ),
          const SizedBox(height: 8),
          Text('当前评分：${_halfRating.toStringAsFixed(1)} / 5',
              style: TextStyle(color: apron.textSecondary)),
          const SizedBox(height: 24),
          _sectionTitle(apron, '只读与自定义数量', level: 18),
          const SizedBox(height: 8),
          Text('不提供 onChanged 即为只读展示；count 可以用于百分制之外的短量表或自定义评分档位。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 12),
          const ApronRate(value: 4.5, allowHalf: true),
          const SizedBox(height: 12),
          const ApronRate(value: 2, count: 3),
          const SizedBox(height: 12),
          const ApronRate(value: 0),
          const SizedBox(height: 12),
          const ApronRate(value: 3, onChanged: null),
        ]);
      case 'Image':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, 'Image'),
          const SizedBox(height: 8),
          Text(
              '用于展示网络或本地图片。加载期间会显示主题适配的占位底色与进度动画；加载失败时保留占位区域并提示状态。开启预览后可点击图片全屏查看。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 18),
          _sectionTitle(apron, '基础用法与预览', level: 18),
          const SizedBox(height: 6),
          Text('点击图片可放大预览，并进行缩放、拖动和查看缩放比例。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 10),
          ApronImage(
            image: const NetworkImage('https://picsum.photos/480/280'),
            width: double.infinity,
            height: 180,
            preview: true,
          ),
          const SizedBox(height: 22),
          _sectionTitle(apron, '不同填充方式', level: 18),
          const SizedBox(height: 6),
          Text('Contain 保留完整图片，Cover 填满区域，Fill 拉伸至容器尺寸。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 10),
          SizedBox(
            height: 132,
            child: Row(
              children: [
                for (final entry in [
                  (BoxFit.contain, 'Contain'),
                  (BoxFit.cover, 'Cover'),
                  (BoxFit.fill, 'Fill'),
                ])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(entry.$2,
                              style: TextStyle(
                                  color: apron.textSecondary, fontSize: 12)),
                          const SizedBox(height: 6),
                          Expanded(
                            child: ApronImage(
                              image: const NetworkImage(
                                  'https://picsum.photos/240/120'),
                              fit: entry.$1,
                              preview: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _sectionTitle(apron, '加载失败状态', level: 18),
          const SizedBox(height: 6),
          Text('图片地址无效或资源缺失时显示失败图标和说明，避免留下空白区域。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('无效地址',
                        style: TextStyle(
                            color: apron.textSecondary, fontSize: 12)),
                    const SizedBox(height: 6),
                    ApronImage(
                      image: const NetworkImage(
                          'https://invalid.example/image.png'),
                      height: 110,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('资源缺失',
                        style: TextStyle(
                            color: apron.textSecondary, fontSize: 12)),
                    const SizedBox(height: 6),
                    const ApronImage(
                      image: AssetImage('assets/missing-placeholder.png'),
                      height: 110,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ]);
      case 'Tabs':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, 'Tabs'),
          const SizedBox(height: 8),
          Text('Tabs 用于在同一层级的内容视图之间切换。当前选中项会以主题色标识；标签较多或文字较长时，可横向滑动浏览。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          _sectionTitle(apron, '基础标签与内容切换', level: 18),
          const SizedBox(height: 8),
          ApronTabs(
            tabs: const ['推荐', '关注', '最新', '热门', '附近', '更多内容'],
            index: _tabIndex,
            onChanged: (index) => setState(() => _tabIndex = index),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: apron.backgroundSecondary,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    [
                      '为你推荐',
                      '我的关注',
                      '最新发布',
                      '大家都在看',
                      '附近内容',
                      '更多内容'
                    ][_tabIndex.clamp(0, 5)],
                    style: TextStyle(
                        color: apron.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(
                    '已切换到「${[
                      '推荐',
                      '关注',
                      '最新',
                      '热门',
                      '附近',
                      '更多内容'
                    ][_tabIndex.clamp(0, 5)]}」标签内容。点击上方标签即可切换当前视图。',
                    style: TextStyle(
                        color: apron.textSecondary, fontSize: 13, height: 1.5)),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _sectionTitle(apron, '横向滚动', level: 18),
          const SizedBox(height: 6),
          Text('标签数量超过可用宽度时，左右滑动标签栏即可访问其余选项。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 8),
          ApronTabs(
            tabs: const [
              '全部订单',
              '待付款',
              '待发货',
              '待收货',
              '已完成',
              '退款/售后',
            ],
            index: _orderTabIndex,
            onChanged: (index) => setState(() => _orderTabIndex = index),
          ),
          const SizedBox(height: 8),
          Text(
              '当前分类：${[
                '全部订单',
                '待付款',
                '待发货',
                '待收货',
                '已完成',
                '退款/售后'
              ][_orderTabIndex.clamp(0, 5)]}',
              style: TextStyle(color: apron.textSecondary, fontSize: 12)),
          const SizedBox(height: 22),
          _sectionTitle(apron, '胶囊样式', level: 18),
          const SizedBox(height: 6),
          Text('适用于筛选条件或紧凑的视图切换。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 8),
          ApronTabs(
            capsule: true,
            tabs: const ['日', '周', '月'],
            index: _capsuleTabIndex,
            onChanged: (index) => setState(() => _capsuleTabIndex = index),
          ),
          const SizedBox(height: 12),
          Text('当前范围：${['日视图', '周视图', '月视图'][_capsuleTabIndex.clamp(0, 2)]}',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
        ]);
      case 'Timeline':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, 'Timeline'),
          const SizedBox(height: 8),
          Text('Timeline 用于按时间顺序展示事件、进度或状态变化。每个节点可单独设置颜色；圆点与连线对齐标题首行。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          _sectionTitle(apron, '基础时间线', level: 18),
          const SizedBox(height: 12),
          ApronTimeline(items: [
            ApronTimelineItem(
                title: '订单已提交',
                subtitle: '今天 09:30 · 等待商家确认',
                color: apron.secondary),
            ApronTimelineItem(
                title: '商家已接单',
                subtitle: '今天 09:42 · 正在准备商品',
                color: apron.secondary),
            ApronTimelineItem(
                title: '商品配送中',
                subtitle: '预计今天 18:00 前送达',
                color: apron.textDisabled),
            ApronTimelineItem(
                title: '确认收货', subtitle: '待完成', color: apron.border),
          ]),
          const SizedBox(height: 24),
          _sectionTitle(apron, '自定义节点颜色', level: 18),
          const SizedBox(height: 6),
          Text('可使用不同颜色表达成功、进行中、提醒和未开始等状态。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          ApronTimeline(items: [
            ApronTimelineItem(
                title: '申请已通过',
                subtitle: '审核完成，资料符合要求。',
                color: ApronColors.success),
            ApronTimelineItem(
                title: '正在安排后续流程',
                subtitle: '当前处理中，请稍候。',
                color: apron.secondary),
            ApronTimelineItem(
                title: '需要补充材料',
                subtitle: '请检查消息并提交所需文件。',
                color: ApronColors.warning),
            ApronTimelineItem(
                title: '流程已结束',
                subtitle: '该步骤尚未开始。',
                color: apron.textDisabled),
          ]),
          const SizedBox(height: 24),
          _sectionTitle(apron, '多行标题与简洁节点', level: 18),
          const SizedBox(height: 6),
          Text('标题可以换行；节点仍与标题第一行的中心对齐。没有副标题时也可保持列表简洁。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          ApronTimeline(items: [
            ApronTimelineItem(
                title: '为移动端首页完成布局与视觉规范评审',
                subtitle: '设计团队 · 11 月 28 日',
                color: apron.secondary),
            ApronTimelineItem(title: '开发验收', color: ApronColors.success),
            ApronTimelineItem(title: '发布到应用商店', color: apron.textDisabled),
          ]),
        ]);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildFormShowcase(ApronDesignTheme apron) {
    switch (_selectedComponent) {
      case 'Form':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, '表单 Form'),
          const SizedBox(height: 8),
          Text('表单示例展示两种标签组织方式：全浮动标签适合紧凑的独立表单；Cell 表单适合设置页与资料编辑页，行间无间隔并以组分隔。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 22),
          _sectionTitle(apron, '全浮动标签登录表单', level: 18),
          const SizedBox(height: 8),
          Text('标签默认收在输入框内，聚焦或已有值时浮动到边框；错误提示与输入框状态同步。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 14),
          AutofillGroup(
            child: ApronForm(
              child: Column(
                children: [
                  ApronInput(
                    controller: _loginEmailController,
                    label: '邮箱地址',
                    floatingLabel: true,
                    required: true,
                    hintText: 'name@example.com',
                    keyboardType: TextInputType.emailAddress,
                    errorText: _loginEmailError,
                    onChanged: (_) {
                      if (_loginEmailError != null) {
                        setState(() => _loginEmailError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  ApronInput(
                    controller: _loginPasswordController,
                    label: '密码',
                    floatingLabel: true,
                    required: true,
                    hintText: '至少输入 6 位密码',
                    obscureText: true,
                    errorText: _loginPasswordError,
                    onChanged: (_) {
                      if (_loginPasswordError != null) {
                        setState(() => _loginPasswordError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  ApronButton(
                    block: true,
                    onPressed: _submitLogin,
                    child: const Text('登录'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          _sectionTitle(apron, 'Cell 模式资料表单', level: 18),
          const SizedBox(height: 8),
          Text('每个 CellItem 的左侧作为表单标签，右侧放输入控件；分组内行之间紧密相连，组与组之间留出空间。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 14),
          ApronCellGroup(
            title: '账户信息',
            children: [
              ApronCellItem(
                title: '邮箱',
                content: SizedBox(
                  width: 190,
                  child: ApronInput(
                    controller: _cellFormEmailController,
                    hintText: '请输入邮箱',
                    keyboardType: TextInputType.emailAddress,
                  ),
                ),
              ),
              ApronCellItem(
                title: '密码',
                content: SizedBox(
                  width: 190,
                  child: ApronInput(
                    controller: _cellFormPasswordController,
                    hintText: '请输入密码',
                    obscureText: true,
                  ),
                ),
              ),
              ApronCellItem(
                title: '保持登录',
                content: ApronSwitch(
                  value: _rememberLogin,
                  size: ApronSwitchSize.mini,
                  onChanged: (value) => setState(() => _rememberLogin = value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ApronCellGroup(
            title: '偏好设置',
            children: [
              ApronCellItem(
                  title: '登录后打开',
                  content:
                      Text('首页', style: TextStyle(color: apron.textSecondary)),
                  link: true,
                  onTap: _noop),
              ApronCellItem(
                  title: '安全验证',
                  description: '为账户增加额外保护',
                  content: const Text('已开启'),
                  link: true,
                  onTap: _noop),
            ],
          ),
        ]);
      case 'Checkbox':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, '复选框'),
          const SizedBox(height: 8),
          Text(_componentDescriptions['Checkbox']!,
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          _sectionTitle(apron, '基础状态', level: 18),
          const SizedBox(height: 12),
          ApronCheckbox(
              value: false, onChanged: (_) {}, label: const Text('未选中状态')),
          const SizedBox(height: 8),
          ApronCheckbox(
              value: true, onChanged: (_) {}, label: const Text('已选中状态')),
          const SizedBox(height: 8),
          const SizedBox(height: 8),
          const ApronCheckbox(
              value: false, onChanged: null, label: Text('禁用状态')),
          const SizedBox(height: 8),
          const ApronCheckbox(
              value: true, onChanged: null, label: Text('选中且禁用状态')),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: apron.backgroundElevated,
              border: Border.all(color: apron.border),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('半选状态',
                    style: TextStyle(
                        color: apron.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                ApronCheckbox(
                  value: _checkboxPartialValue,
                  indeterminate: _checkboxIndeterminate,
                  onChanged: (value) => setState(() {
                    _checkboxPartialValue = value;
                    _checkboxIndeterminate = false;
                  }),
                  label: Text(
                    _checkboxIndeterminate
                        ? '已选择部分项目'
                        : _checkboxPartialValue
                            ? '已选择全部项目'
                            : '未选择项目',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                const SizedBox(height: 12),
                Text('半选状态用于树形数据或批量操作，点击后会进入完整选中状态。',
                    style: TextStyle(
                        color: apron.textSecondary, fontSize: 13, height: 1.5)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle(apron, '偏好设置', level: 18),
          const SizedBox(height: 8),
          Text('可以同时选择多个项目，适合订阅偏好、筛选条件等多选场景。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 12),
          for (final preference in ['产品更新', '活动通知', '每月摘要']) ...[
            ApronCheckbox(
                value: _checkboxPreferences.contains(preference),
                onChanged: (checked) => setState(() {
                      if (checked) {
                        _checkboxPreferences.add(preference);
                      } else {
                        _checkboxPreferences.remove(preference);
                      }
                    }),
                label: Text(preference)),
            const SizedBox(height: 8),
          ],
          Text(
              _checkboxPreferences.isEmpty
                  ? '当前未选择通知偏好'
                  : '已选择：${_checkboxPreferences.join('、')}',
              style: TextStyle(color: apron.textSecondary, fontSize: 12)),
          const SizedBox(height: 20),
          _sectionTitle(apron, '确认条款', level: 18),
          const SizedBox(height: 8),
          ApronCheckbox(
              value: _checked,
              onChanged: (value) => setState(() => _checked = value),
              label: Text.rich(TextSpan(children: [
                const TextSpan(text: '我已阅读并同意 '),
                TextSpan(
                    text: '服务条款',
                    style: TextStyle(
                        color: apron.primary, fontWeight: FontWeight.w600)),
              ]))),
        ]);
      case 'Radio':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, '单选框'),
          const SizedBox(height: 8),
          Text(_componentDescriptions['Radio']!,
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          _sectionTitle(apron, '配送方式', level: 18),
          const SizedBox(height: 8),
          Text('请选择一种配送方式，选择结果会立即更新。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          for (var index = 0; index < 3; index++) ...[
            ApronRadio<int>(
                value: index,
                groupValue: _radioValue,
                onChanged: (value) =>
                    setState(() => _radioValue = value ?? index),
                label: Text([
                  '标准配送 · 免运费',
                  '次日达 · ¥12',
                  '门店自提 · 免费',
                ][index])),
            const SizedBox(height: 8),
          ],
          Text(
              '当前选择：${[
                '标准配送',
                '次日达',
                '门店自提',
              ][_radioValue]}',
              style: TextStyle(color: apron.textSecondary, fontSize: 12)),
          const SizedBox(height: 20),
          _sectionTitle(apron, '账户类型', level: 18),
          const SizedBox(height: 8),
          Text('不可用的选项可以保留在列表中，并用禁用状态说明当前限制。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 12),
          ApronRadio<String>(
              value: 'personal',
              groupValue: 'personal',
              onChanged: (_) {},
              label: const Text('个人账户')),
          const SizedBox(height: 8),
          const ApronRadio<String>(
              value: 'business',
              groupValue: 'personal',
              onChanged: null,
              label: Text('企业账户（暂不可用）')),
        ]);
      case 'Switch':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, '开关 Switch'),
          const SizedBox(height: 8),
          Text('用于立即开启或关闭一项设置。支持三种尺寸、主色与次色状态，也可搭配标签或使用禁用状态。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          _sectionTitle(apron, '交互示例', level: 18),
          const SizedBox(height: 12),
          ApronSwitch(
              value: _switchValue,
              onChanged: (value) => setState(() => _switchValue = value),
              label: const Text('通知提醒')),
          const SizedBox(height: 24),
          _sectionTitle(apron, '尺寸', level: 18),
          const SizedBox(height: 12),
          const Wrap(
              spacing: 16,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ApronSwitch(value: true, onChanged: _noopSwitch),
                ApronSwitch(
                    value: true,
                    size: ApronSwitchSize.small,
                    onChanged: _noopSwitch),
                ApronSwitch(
                    value: true,
                    size: ApronSwitchSize.mini,
                    onChanged: _noopSwitch),
              ]),
          const SizedBox(height: 24),
          _sectionTitle(apron, '颜色与状态', level: 18),
          const SizedBox(height: 12),
          const Wrap(spacing: 16, runSpacing: 12, children: [
            ApronSwitch(value: true, onChanged: _noopSwitch),
            ApronSwitch(
                value: true,
                variant: ApronSwitchVariant.secondary,
                onChanged: _noopSwitch),
            ApronSwitch(value: false, onChanged: _noopSwitch),
            ApronSwitch(value: false, onChanged: null),
            ApronSwitch(value: true, onChanged: null),
          ]),
        ]);
      case 'Input':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, 'Input'),
          const SizedBox(height: 8),
          Text('输入框使用胶囊形状和 40px 高度。普通标签位于输入框上方；也可以选择浮动标签，并组合前缀图标、帮助文字或错误状态。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          _sectionTitle(apron, '基础输入', level: 18),
          const SizedBox(height: 10),
          ApronInput(
              controller: _inputController,
              label: '用户名',
              required: true,
              hintText: '请输入用户名',
              helperText: '可使用 2–20 个字符。',
              prefix: const Icon(Icons.person_outline)),
          const SizedBox(height: 16),
          const ApronInput(
              label: '密码（浮动标签）',
              hintText: '请输入密码',
              floatingLabel: true,
              obscureText: true,
              prefix: Icon(Icons.lock_outline)),
          const SizedBox(height: 16),
          const ApronInput(
              label: '邮箱校验失败',
              hintText: 'name@example.com',
              errorText: '请输入有效的邮箱地址',
              prefix: Icon(Icons.mail_outline)),
          const SizedBox(height: 16),
          const ApronInput(
              label: '禁用状态',
              hintText: '当前不可编辑',
              enabled: false,
              prefix: Icon(Icons.lock_outline)),
        ]);
      case 'Textarea':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, '多行输入 Textarea'),
          const SizedBox(height: 8),
          Text('用于收集多行文本，例如用户反馈、备注或描述信息。支持标签、字数限制、帮助与错误状态，也可设置最大行数。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          _sectionTitle(apron, '基础多行输入', level: 18),
          const SizedBox(height: 10),
          ApronInput(
              controller: _textareaController,
              label: '问题描述',
              required: true,
              hintText: '请描述你遇到的问题或建议',
              maxLines: 4,
              helperText: '尽量提供复现步骤，便于我们跟进。',
              onChanged: (_) => setState(() {})),
          const SizedBox(height: 20),
          _sectionTitle(apron, '错误状态', level: 18),
          const SizedBox(height: 10),
          const ApronInput(
              label: '反馈内容',
              required: true,
              hintText: '请输入至少 10 个字符',
              maxLines: 3,
              errorText: '内容不能少于 10 个字符'),
          const SizedBox(height: 20),
          _sectionTitle(apron, '禁用状态', level: 18),
          const SizedBox(height: 10),
          const ApronInput(
              label: '只读说明', hintText: '当前不可编辑', maxLines: 3, enabled: false),
          const SizedBox(height: 20),
          Text('当前输入 ${_textareaController.text.length} 个字符',
              style: TextStyle(color: apron.textSecondary, fontSize: 12)),
        ]);
      case 'Input OTP':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, '验证码输入 Input OTP'),
          const SizedBox(height: 8),
          Text(
              '点击任意输入格即可激活系统键盘。支持数字/文本、格式分隔符、尺寸、正方形、禁用和状态反馈；autoFocus 可在页面打开时自动聚焦。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 22),
          _sectionTitle(apron, '状态反馈', level: 18),
          const SizedBox(height: 12),
          _otpSample(apron, '空状态', const ApronInputOtp(length: 4)),
          _otpSample(
              apron, '部分填充', ApronInputOtp(length: 4, defaultValue: '12')),
          _otpSample(
              apron,
              '禁用',
              const ApronInputOtp(
                  length: 4, defaultValue: '12', disabled: true)),
          _otpSample(
              apron,
              '成功状态',
              const ApronInputOtp(
                  length: 4,
                  defaultValue: '1234',
                  status: ApronInputOtpStatus.success)),
          _otpSample(
              apron,
              '错误状态（退格键可清空）',
              const ApronInputOtp(
                  length: 4,
                  defaultValue: '1234',
                  status: ApronInputOtpStatus.error)),
          const SizedBox(height: 22),
          _sectionTitle(apron, '格式、尺寸与输入类型', level: 18),
          const SizedBox(height: 8),
          Text('format 中的 * 表示输入位，其余字符会作为固定分隔符显示；输入类型可限制为数字或允许文本。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 12),
          _otpSample(apron, '4 位验证码', const ApronInputOtp(length: 4)),
          _otpSample(apron, '小尺寸',
              const ApronInputOtp(length: 4, size: ApronInputOtpSize.small)),
          _otpSample(
              apron, '正方形', const ApronInputOtp(length: 4, square: true)),
          _otpSample(apron, '带分隔符', const ApronInputOtp(format: '***-***')),
          _otpSample(
              apron,
              '自定义格式',
              const ApronInputOtp(
                  format: '**-**-**', size: ApronInputOtpSize.small)),
          _otpSample(apron, '文本验证码',
              const ApronInputOtp(length: 4, type: ApronInputType.text)),
          const SizedBox(height: 24),
          _sectionTitle(apron, '验证码流程', level: 18),
          const SizedBox(height: 8),
          Text('输入满 6 位后会触发完成回调；错误状态下按退格会一次性清空并重置状态。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 14),
          Center(
            child: Column(children: [
              Text('提示：正确验证码是 123456',
                  style: TextStyle(color: apron.textSecondary, fontSize: 13)),
              const SizedBox(height: 14),
              ApronInputOtp(
                key: const ValueKey('otp-interactive'),
                controller: _otpController,
                format: '***-***',
                autoFocus: true,
                status: _otpStatus,
                onChanged: (_) => setState(() {}),
                onFinish: (value) => setState(() {
                  _otpResult = value == '123456' ? '验证码正确' : '验证码错误，请退格重试';
                  _otpStatus = value == '123456'
                      ? ApronInputOtpStatus.success
                      : ApronInputOtpStatus.error;
                }),
                onStatusReset: () => setState(() {
                  _otpStatus = ApronInputOtpStatus.normal;
                  _otpResult = null;
                }),
              ),
              const SizedBox(height: 12),
              if (_otpResult != null)
                Text(_otpResult!,
                    style: TextStyle(
                        color: _otpStatus == ApronInputOtpStatus.success
                            ? ApronColors.success
                            : ApronColors.error)),
              const SizedBox(height: 12),
              ApronButton(
                  size: ApronButtonSize.sm,
                  variant: ApronButtonVariant.secondary,
                  onPressed: () => setState(() {
                        _otpController.clear();
                        _otpStatus = ApronInputOtpStatus.normal;
                        _otpResult = null;
                      }),
                  child: const Text('重置')),
            ]),
          ),
        ]);
      case 'Select':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, '选择器 Select'),
          const SizedBox(height: 8),
          Text(
              'Select 将较长选项列表收纳在滚轮 Drawer 中，支持单项选择。滚动到目标选项后，当前项会保持高亮；点击“确定”才会将选择提交给页面。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          _sectionTitle(apron, '城市选择', level: 18),
          const SizedBox(height: 6),
          Text('选项较多时可在滚轮中连续浏览，适合城市、地区等单列数据。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 10),
          ApronSelect<String>(
              value: _selectedOption,
              hint: '请选择城市',
              onChanged: (value) => setState(() => _selectedOption = value),
              items: const [
                DropdownMenuItem(value: 'beijing', child: Text('北京')),
                DropdownMenuItem(value: 'shanghai', child: Text('上海')),
                DropdownMenuItem(value: 'shenzhen', child: Text('深圳')),
                DropdownMenuItem(value: 'hangzhou', child: Text('杭州')),
                DropdownMenuItem(value: 'nanjing', child: Text('南京')),
                DropdownMenuItem(value: 'chengdu', child: Text('成都')),
                DropdownMenuItem(value: 'wuhan', child: Text('武汉')),
                DropdownMenuItem(value: 'xian', child: Text('西安')),
                DropdownMenuItem(value: 'qingdao', child: Text('青岛')),
                DropdownMenuItem(value: 'xiamen', child: Text('厦门')),
              ]),
          const SizedBox(height: 8),
          Text('当前城市：${_selectedOption ?? '尚未选择'}',
              style: TextStyle(color: apron.textSecondary, fontSize: 12)),
          const SizedBox(height: 24),
          _sectionTitle(apron, '套餐选择', level: 18),
          const SizedBox(height: 6),
          Text('相同的选择器也可用于套餐、配送方式等固定选项；传入 null 的 onChanged 时可作为只读展示。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 10),
          ApronSelect<String>(
            value: _selectedPlan,
            hint: '选择服务套餐',
            onChanged: (value) => setState(() => _selectedPlan = value),
            items: const [
              DropdownMenuItem(value: 'basic', child: Text('基础版 · 免费')),
              DropdownMenuItem(value: 'plus', child: Text('进阶版 · ¥19/月')),
              DropdownMenuItem(value: 'pro', child: Text('专业版 · ¥49/月')),
              DropdownMenuItem(value: 'team', child: Text('团队版 · ¥99/月')),
              DropdownMenuItem(value: 'enterprise', child: Text('企业版 · 联系我们')),
            ],
          ),
          const SizedBox(height: 8),
          Text('当前套餐：${_selectedPlan ?? '尚未选择'}',
              style: TextStyle(color: apron.textSecondary, fontSize: 12)),
          const SizedBox(height: 24),
          _sectionTitle(apron, '只读选择器', level: 18),
          const SizedBox(height: 6),
          Text('禁用 onChanged 后不能打开面板，可用于已提交信息的回显。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 10),
          const ApronSelect<String>(
            value: 'weekly',
            hint: '周期',
            onChanged: null,
            items: [
              DropdownMenuItem(value: 'daily', child: Text('每天')),
              DropdownMenuItem(value: 'weekly', child: Text('每周')),
              DropdownMenuItem(value: 'monthly', child: Text('每月')),
            ],
          ),
        ]);
      case 'DatePicker':
        final now = DateTime.now();
        final monthStart = DateTime(now.year, now.month, 1);
        final monthEnd = DateTime(
            now.year, now.month, DateUtils.getDaysInMonth(now.year, now.month));
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, '日期选择器 DatePicker'),
          const SizedBox(height: 8),
          Text('点击按钮可以打开选择面板；按钮也支持键盘 Enter 或空格，以及辅助技术的激活操作。选择结果需按“确定”后才会提交。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          _sectionTitle(apron, '选择单日', level: 18),
          const SizedBox(height: 8),
          Text('未传入 value 或 defaultValue 时不会预选今天；点击按钮可打开日历选择，确认后日期会显示在按钮上。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 12),
          ApronDatePicker(
              value: _pickedDate,
              onChanged: (date) => setState(() => _pickedDate = date)),
          const SizedBox(height: 8),
          Text(
              '已确认：${switch (_pickedDate) {
                DateTime date =>
                  '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
                _ => '尚未选择',
              }}',
              style: TextStyle(color: apron.textSecondary, fontSize: 12)),
          const SizedBox(height: 24),
          _sectionTitle(apron, '带默认选中日期', level: 18),
          const SizedBox(height: 8),
          Text('仅在明确设置 defaultValue 时，面板打开后才会显示预先选中的日期。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          ApronDatePicker(
            defaultValue: DateTime(now.year, now.month, 15),
            onChanged: (_) {},
          ),
          const SizedBox(height: 24),
          _sectionTitle(apron, '选择日期区间', level: 18),
          const SizedBox(height: 8),
          ApronDatePicker(
            label: '选择日期区间',
            selectionMode: ApronCalendarSelectionMode.range,
            value: _pickedDateRange,
            availableDates: [
              ApronCalendarDateRange(start: monthStart, end: monthEnd),
            ],
            disabledDates: [
              ApronCalendarDateRange(
                  start: DateTime(now.year, now.month, 11),
                  end: DateTime(now.year, now.month, 13),
                  reason: '已约满'),
              ApronCalendarDateRange(
                  start: DateTime(now.year, now.month, 20),
                  end: DateTime(now.year, now.month, 20),
                  reason: '已预约',
                  active: true),
            ],
            onChanged: (dateRange) =>
                setState(() => _pickedDateRange = dateRange),
          ),
          const SizedBox(height: 8),
          Text('先后点击起止日期，再按面板右上方的“确定”回传区间。不可选日期会显示原因。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 12, height: 1.5)),
        ]);
      case 'Calendar':
        final now = DateTime.now();
        final month = DateTime(now.year, now.month);
        DateTime date(int day) => DateTime(now.year, now.month, day);
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, '日历 Calendar'),
          const SizedBox(height: 8),
          Text('支持仅展示、单日选择和区间选择。可通过日期白名单限制可选范围，也可标记不可选日期及原因。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          _sectionTitle(apron, '展示模式', level: 18),
          const SizedBox(height: 8),
          Text('默认只浏览月份，不响应日期点击；showToday 可强调今天。点击两侧箭头切换月份。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 12),
          ApronCalendar(
            month: _calendarDisplayMonth ?? month,
            selectionMode: ApronCalendarSelectionMode.none,
            showToday: true,
            onMonthChanged: (value) =>
                setState(() => _calendarDisplayMonth = value),
          ),
          const SizedBox(height: 24),
          _sectionTitle(apron, '单日选择', level: 18),
          const SizedBox(height: 8),
          Text('点击日期选中单日。value 可用于受控选择，defaultValue 可设置初始选中日期。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 12),
          ApronCalendar(
            month: month,
            selectionMode: ApronCalendarSelectionMode.single,
            value: _calendarSingleDate,
            showToday: true,
            onChanged: (value) => setState(
                () => _calendarSingleDate = value is DateTime ? value : null),
          ),
          const SizedBox(height: 8),
          Text(
              _calendarSingleDate == null
                  ? '尚未选择日期'
                  : '已选日期：${_calendarSingleDate!.year}-${_calendarSingleDate!.month.toString().padLeft(2, '0')}-${_calendarSingleDate!.day.toString().padLeft(2, '0')}',
              style: TextStyle(color: apron.textSecondary, fontSize: 12)),
          const SizedBox(height: 24),
          _sectionTitle(apron, '区间选择和日期限制', level: 18),
          const SizedBox(height: 8),
          Text('可选日期白名单之外的日期不可选；不可选日期可附带原因。active 状态以浅蓝色表示与当前用户相关的日期，例如已预约。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 12),
          ApronCalendar(
            month: month,
            selectionMode: ApronCalendarSelectionMode.range,
            value: _calendarRange,
            availableDates: [
              ApronCalendarDateRange(
                  start: date(5),
                  end: date(DateUtils.getDaysInMonth(now.year, now.month) - 2)),
            ],
            disabledDates: [
              ApronCalendarDateRange(
                  start: date(11), end: date(13), reason: '已约满'),
              ApronCalendarDateRange(
                  start: date(20), end: date(20), reason: '已预约', active: true),
            ],
            onChanged: (value) => setState(() => _calendarRange =
                value is ApronCalendarDateRange ? value : null),
          ),
          const SizedBox(height: 8),
          Text(
              _calendarRange == null
                  ? '点击两次日期选择起止区间；区间中间日期也会高亮。'
                  : '已选区间：${_calendarRange!.start.month}/${_calendarRange!.start.day} – ${_calendarRange!.end.month}/${_calendarRange!.end.day}',
              style: TextStyle(color: apron.textSecondary, fontSize: 12)),
          const SizedBox(height: 24),
          _sectionTitle(apron, '窄屏满宽布局', level: 18),
          const SizedBox(height: 8),
          Text('日历会自动铺满可用容器宽度，7 个日期列等分空间，字号保持不变，适合手机端使用。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 12),
          ApronCalendar(
            month: month,
            showToday: false,
          ),
        ]);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _otpSample(ApronDesignTheme apron, String title, Widget input) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: TextStyle(
                    color: apron.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            input,
          ],
        ),
      );

  Widget _buildFeedbackShowcase(ApronDesignTheme apron) {
    switch (_selectedComponent) {
      case 'ActionSheet':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, '动作面板 ActionSheet'),
          const SizedBox(height: 8),
          Text(
            '默认使用抽屉式面板，菜单项之间以分割线区分，取消操作与菜单分开。也可以通过 theme 参数切换为卡片样式。',
            style: TextStyle(
                color: apron.textSecondary, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 20),
          _sectionTitle(apron, '菜单与链接', level: 18),
          const SizedBox(height: 8),
          Text('链接项会显示跳转图标；每一项都可通过回调连接到页面路由或业务操作。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          Builder(
            builder: (sheetContext) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ApronButton(
                  block: true,
                  onPressed: () => ApronActionSheet.show<void>(
                    context: sheetContext,
                    items: [
                      ApronActionSheetItem(
                        title: '复制链接',
                        icon: Icons.copy_outlined,
                        onPressed: () =>
                            setState(() => _actionSheetResult = '已选择：复制链接'),
                      ),
                      ApronActionSheetItem(
                        title: '编辑内容',
                        icon: Icons.edit_outlined,
                        onPressed: () =>
                            setState(() => _actionSheetResult = '已选择：编辑内容'),
                      ),
                      ApronActionSheetItem(
                        title: '查看用户主页',
                        type: ApronActionSheetItemType.link,
                        onPressed: () =>
                            setState(() => _actionSheetResult = '已选择：用户主页链接'),
                      ),
                      ApronActionSheetItem(
                        title: '删除项目',
                        icon: Icons.delete_outline,
                        destructive: true,
                        onPressed: () =>
                            setState(() => _actionSheetResult = '已选择：删除项目'),
                      ),
                    ],
                    onCancel: () =>
                        setState(() => _actionSheetResult = '已取消操作'),
                  ),
                  child: const Text('打开动作面板'),
                ),
                if (_actionSheetResult != null) ...[
                  const SizedBox(height: 12),
                  Text(_actionSheetResult!,
                      style: TextStyle(color: apron.textSecondary)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          _sectionTitle(apron, '卡片式菜单', level: 18),
          const SizedBox(height: 8),
          Text('通过 ApronActionSheetTheme.card 参数切换为圆角分组卡片样式。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          Builder(
            builder: (sheetContext) => ApronButton(
              variant: ApronButtonVariant.standard,
              onPressed: () => ApronActionSheet.show<void>(
                context: sheetContext,
                theme: ApronActionSheetTheme.card,
                items: [
                  ApronActionSheetItem(
                    title: '复制链接',
                    icon: Icons.copy_outlined,
                    onPressed: () =>
                        setState(() => _actionSheetResult = '已选择：复制链接'),
                  ),
                  ApronActionSheetItem(
                    title: '查看用户主页',
                    type: ApronActionSheetItemType.link,
                    onPressed: () =>
                        setState(() => _actionSheetResult = '已选择：用户主页链接'),
                  ),
                ],
                onCancel: () => setState(() => _actionSheetResult = '已取消操作'),
              ),
              child: const Text('打开卡片式菜单'),
            ),
          ),
          const SizedBox(height: 24),
          _sectionTitle(apron, '链接操作点激活', level: 18),
          const SizedBox(height: 8),
          Text('ActionSheet 也可以由列表行、图标或其他交互点打开，不限定必须使用按钮。',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 8),
          Builder(
            builder: (sheetContext) => Material(
              color: apron.backgroundElevated,
              borderRadius: BorderRadius.circular(12),
              child: ListTile(
                leading: const Icon(Icons.more_horiz),
                title: const Text('更多操作'),
                subtitle: const Text('点击这一行打开动作面板'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => ApronActionSheet.show<void>(
                  context: sheetContext,
                  items: [
                    ApronActionSheetItem(
                      title: '分享',
                      icon: Icons.share_outlined,
                      onPressed: () =>
                          setState(() => _actionSheetResult = '已选择：分享'),
                    ),
                    ApronActionSheetItem(
                      title: '打开帮助链接',
                      type: ApronActionSheetItemType.link,
                      onPressed: () =>
                          setState(() => _actionSheetResult = '已选择：帮助链接'),
                    ),
                  ],
                  onCancel: () => setState(() => _actionSheetResult = '已取消操作'),
                ),
              ),
            ),
          ),
        ]);
      case 'PullDownRefresh':
        return ApronPullDownRefresh(
          onRefresh: _refreshDemoList,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: _showcasePagePadding,
            children: [
              _sectionTitle(apron, '下拉刷新 PullDownRefresh'),
              const SizedBox(height: 8),
              Text(
                '包裹纵向可滚动内容即可获得平台通用的下拉刷新交互。下拉列表顶部并释放，刷新完成后会自动收起指示器。',
                style: TextStyle(
                    color: apron.textSecondary, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 20),
              _sectionTitle(apron, '刷新列表', level: 18),
              const SizedBox(height: 4),
              Text('已刷新 $_refreshRevision 次 · 下拉试试',
                  style: TextStyle(color: apron.textSecondary, fontSize: 13)),
              const SizedBox(height: 12),
              for (var index = 0; index < 12; index++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: apron.backgroundElevated,
                      border: Border.all(color: apron.border),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: apron.backgroundSecondary,
                        child: Text('${index + 1}',
                            style: TextStyle(color: apron.text)),
                      ),
                      title: Text('列表内容 ${index + 1}'),
                      subtitle: Text('刷新后数据版本：$_refreshRevision'),
                      trailing:
                          Icon(Icons.chevron_right, color: apron.textSecondary),
                    ),
                  ),
                ),
            ],
          ),
        );
      case 'Alert':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, '警告提示 Alert'),
          const SizedBox(height: 8),
          Text('用于在页面内持续展示需要关注的状态。信息、成功、警告和错误使用不同图标与颜色，但不会打断当前任务。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          _sectionTitle(apron, '基础类型', level: 18),
          const SizedBox(height: 12),
          for (final type in ApronAlertType.values) ...[
            ApronAlert(
                message: '这是${switch (type) {
                  ApronAlertType.info => '信息',
                  ApronAlertType.success => '成功',
                  ApronAlertType.warning => '警告',
                  ApronAlertType.error => '错误'
                }}提示，可用于对应的业务状态。',
                type: type),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 14),
          _sectionTitle(apron, '可关闭提示', level: 18),
          const SizedBox(height: 8),
          Text('设置 closable 后会在右侧显示关闭按钮，关闭时平滑收起。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 12),
          const ApronAlert(
              message: '这条通知可以手动关闭。',
              type: ApronAlertType.info,
              closable: true),
        ]);
      case 'Drawer':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, '抽屉 Drawer'),
          const SizedBox(height: 8),
          Text(
              '支持从四个边缘展开，可配置标题、遮罩关闭行为和滚动位置保留。上方/下方抽屉可以指定面板高度，也可以不指定高度，让内容决定面板尺寸；标题栏还可放置 mini 操作按钮。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          _sectionTitle(apron, '展开方向', level: 18),
          const SizedBox(height: 12),
          Builder(
              builder: (exampleContext) => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final entry in [
                        (ApronDrawerPlacement.left, '从左侧展开'),
                        (ApronDrawerPlacement.right, '从右侧展开'),
                        (ApronDrawerPlacement.top, '从上方展开'),
                        (ApronDrawerPlacement.bottom, '从下方展开'),
                      ])
                        ApronButton(
                            size: ApronButtonSize.sm,
                            variant: ApronButtonVariant.secondary,
                            onPressed: () => _showDrawerExample(
                                exampleContext, entry.$1, entry.$2),
                            child: Text(entry.$2)),
                    ],
                  )),
          const SizedBox(height: 24),
          _sectionTitle(apron, '上下抽屉高度', level: 18),
          const SizedBox(height: 8),
          Text('尝试不同高度，观察内容区域如何随面板变化；“内容自适应”示例不传 height。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 12),
          Builder(
            builder: (exampleContext) => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ApronButton(
                  size: ApronButtonSize.sm,
                  variant: ApronButtonVariant.secondary,
                  onPressed: () => _showDrawerExample(
                    exampleContext,
                    ApronDrawerPlacement.bottom,
                    '紧凑面板 · 280 px',
                    panelHeight: 280,
                  ),
                  child: const Text('紧凑高度 280'),
                ),
                ApronButton(
                  size: ApronButtonSize.sm,
                  variant: ApronButtonVariant.secondary,
                  onPressed: () => _showDrawerExample(
                    exampleContext,
                    ApronDrawerPlacement.bottom,
                    '宽松面板 · 520 px',
                    panelHeight: 520,
                  ),
                  child: const Text('宽松高度 520'),
                ),
                ApronButton(
                  size: ApronButtonSize.sm,
                  variant: ApronButtonVariant.secondary,
                  onPressed: () => _showDrawerExample(
                    exampleContext,
                    ApronDrawerPlacement.bottom,
                    '内容自适应',
                    panelHeight: null,
                  ),
                  child: const Text('内容自适应'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _sectionTitle(apron, '关闭与滚动行为', level: 18),
          const SizedBox(height: 12),
          Builder(
              builder: (exampleContext) => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ApronButton(
                          size: ApronButtonSize.sm,
                          variant: ApronButtonVariant.secondary,
                          onPressed: () => _showDrawerExample(exampleContext,
                              ApronDrawerPlacement.bottom, '点击遮罩不会关闭',
                              barrierDismissible: false),
                          child: const Text('禁用遮罩关闭')),
                      ApronButton(
                          size: ApronButtonSize.sm,
                          variant: ApronButtonVariant.secondary,
                          onPressed: () => _showDrawerExample(exampleContext,
                              ApronDrawerPlacement.left, '保留滚动位置',
                              keepScrollPlace: true),
                          child: const Text('保留滚动位置')),
                    ],
                  )),
        ]);
      case 'Popconfirm':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, '气泡确认框 Popconfirm'),
          const SizedBox(height: 8),
          Text('将确认面板锚定在触发点附近，适合删除、提交等需要二次确认的操作。按钮文字和回调可分别配置，同页多个面板会自动互斥。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          Wrap(spacing: 12, runSpacing: 12, children: [
            ApronPopconfirm(
              title: '确认删除这条记录？',
              content: '删除后无法恢复。',
              confirmText: '删除',
              cancelText: '保留',
              danger: true,
              onConfirm: _noopPressed,
              onCancel: _noopPressed,
              child: ApronButton(
                  danger: true, onPressed: _noopPressed, child: Text('删除记录')),
            ),
            ApronPopconfirm(
              title: '确认提交当前内容？',
              content: '提交后将进入审核流程。',
              placement: ApronPopconfirmPlacement.bottom,
              confirmText: '确认提交',
              onConfirm: _noopPressed,
              onCancel: _noopPressed,
              child: ApronButton(
                  variant: ApronButtonVariant.secondary,
                  onPressed: _noopPressed,
                  child: Text('提交确认')),
            ),
          ]),
        ]);
      case 'Spin':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, '加载中 Spin'),
          const SizedBox(height: 8),
          Text('用于表示数据或操作正在处理。可单独显示，也可覆盖局部内容；提示文字是可选的。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          _sectionTitle(apron, '独立加载', level: 18),
          const SizedBox(height: 12),
          const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SizedBox(width: 80, height: 80, child: ApronSpin()),
                SizedBox(width: 120, height: 80, child: ApronSpin(tip: '加载中…')),
              ]),
          const SizedBox(height: 24),
          _sectionTitle(apron, '内容区域加载', level: 18),
          const SizedBox(height: 12),
          ApronSpin(
              loading: _loading,
              tip: '正在加载内容',
              child: const ApronCard(
                  child: SizedBox(
                      height: 72,
                      child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text('被加载状态包裹的内容区域'))))),
          const SizedBox(height: 12),
          ApronButton(
              onPressed: () => setState(() => _loading = !_loading),
              child: Text(_loading ? '停止加载' : '切换加载')),
        ]);
      case 'Skeleton':
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, '骨架屏 Skeleton'),
          const SizedBox(height: 8),
          Text('在内容还未到达时预留布局，减少页面跳动。支持圆形头像、多行文本与大块内容占位。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          const Row(children: [
            ApronSkeleton(width: 48, height: 48, circle: true),
            SizedBox(width: 12),
            Expanded(child: ApronSkeleton(height: 14, lines: 3))
          ]),
          const SizedBox(height: 18),
          const ApronSkeleton(height: 120),
          const SizedBox(height: 18),
          const ApronSkeleton(width: 180, height: 16, lines: 2),
        ]);
      case 'Steps':
        const steps = [
          ApronStep(title: 'Step 1', subtitle: 'Step 2'),
          ApronStep(title: 'Step 2', subtitle: 'Step 2'),
          ApronStep(title: 'Current', subtitle: 'Not reach'),
          ApronStep(title: 'Not reach', subtitle: 'Not reach'),
        ];
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, '步骤条 Steps'),
          const SizedBox(height: 8),
          Text('步骤条展示流程进度，可将标题放在线条下方、上方或同时显示在两侧；步骤状态也能单独指定。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 24),
          _sectionTitle(apron, '所有标签位置对比', level: 18),
          const SizedBox(height: 12),
          Text('Label Bottom（默认）',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          ApronSteps(
              items: steps,
              current: 2,
              labelPlacement: ApronStepLabelPlacement.bottom),
          const SizedBox(height: 42),
          Text('Label Top',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          ApronSteps(
              items: steps,
              current: 2,
              labelPlacement: ApronStepLabelPlacement.top),
          const SizedBox(height: 42),
          Text('Label Both',
              style: TextStyle(color: apron.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          ApronSteps(
              items: steps,
              current: 1,
              labelPlacement: ApronStepLabelPlacement.both),
          const SizedBox(height: 40),
          _sectionTitle(apron, '可交互流程', level: 18),
          const SizedBox(height: 8),
          Text('通过上一步和下一步更新当前进度；已完成、进行中和待处理状态会同步改变。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 16),
          ApronSteps(items: const [
            ApronStep(title: '填写信息'),
            ApronStep(title: '确认订单'),
            ApronStep(title: '完成'),
          ], current: _currentStep),
          const SizedBox(height: 20),
          Wrap(spacing: 8, children: [
            ApronButton(
                variant: ApronButtonVariant.secondary,
                onPressed: _currentStep > 0
                    ? () => setState(() => _currentStep--)
                    : null,
                child: const Text('上一步')),
            ApronButton(
                onPressed: _currentStep < 3
                    ? () => setState(() => _currentStep++)
                    : null,
                child: const Text('下一步')),
          ]),
          const SizedBox(height: 32),
          _sectionTitle(apron, '单独指定步骤状态', level: 18),
          const SizedBox(height: 8),
          Text('status 可覆盖 current 推导出的状态；width 可为单个步骤指定固定宽度。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 16),
          const ApronSteps(items: [
            ApronStep(
                title: '已完成', status: ApronStepStatus.completed, width: 120),
            ApronStep(title: '当前步骤', status: ApronStepStatus.current),
            ApronStep(title: '等待中', status: ApronStepStatus.pending),
          ]),
        ]);
      case 'Dock':
        const dockItems = [
          ApronDockItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: '首页'),
          ApronDockItem(icon: Icon(Icons.explore_outlined), label: '发现'),
          ApronDockItem(
              icon: Icon(Icons.chat_bubble_outline),
              activeIcon: Icon(Icons.chat_bubble),
              label: '消息',
              badge: '3'),
          ApronDockItem(icon: Icon(Icons.person_outline), label: '我的'),
        ];
        return ListView(padding: _showcasePagePadding, children: [
          _sectionTitle(apron, '底部导航 Dock'),
          const SizedBox(height: 8),
          Text(
              'Dock 以多层半透明折射色、高光边缘和柔和投影呈现液态玻璃质感。选中胶囊会带弹性地滑向目标入口；fixedToBottom 默认是 true，可放入 Scaffold.bottomNavigationBar 常驻页面底部。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          _sectionTitle(apron, '页面内展示', level: 18),
          const SizedBox(height: 8),
          Text('当前文档示例设置 fixedToBottom: false，因此 Dock 只在本区域展示，不会固定或遮挡页面底部。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.fromLTRB(8, 70, 8, 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  apron.secondary.withValues(alpha: 0.18),
                  apron.backgroundSecondary,
                  ApronColors.success.withValues(alpha: 0.10),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: apron.border),
            ),
            child: ApronDock(
              items: dockItems,
              currentIndex: _dockIndex,
              fixedToBottom: false,
              onChanged: (index) => setState(() => _dockIndex = index),
            ),
          ),
          const SizedBox(height: 12),
          Text('当前入口：${dockItems[_dockIndex].label}',
              style: TextStyle(color: apron.textSecondary, fontSize: 12)),
          const SizedBox(height: 28),
          _sectionTitle(apron, '仅图标模式', level: 18),
          const SizedBox(height: 8),
          Text('空间受限时可以隐藏文字，但仍会保留语义标签，方便辅助技术识别。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 16),
          ApronDock(
            items: dockItems,
            currentIndex: _dockIndex,
            fixedToBottom: false,
            showLabels: false,
            onChanged: (index) => setState(() => _dockIndex = index),
          ),
          const SizedBox(height: 28),
          _sectionTitle(apron, '禁用入口', level: 18),
          const SizedBox(height: 8),
          Text('单个入口可以设为 disabled，保留信息结构但不响应点击。',
              style: TextStyle(
                  color: apron.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 16),
          ApronDock(
            items: const [
              ApronDockItem(icon: Icon(Icons.home_outlined), label: '首页'),
              ApronDockItem(icon: Icon(Icons.search), label: '搜索'),
              ApronDockItem(
                  icon: Icon(Icons.add_circle_outline),
                  label: '发布',
                  enabled: false),
              ApronDockItem(icon: Icon(Icons.person_outline), label: '我的'),
            ],
            currentIndex: 0,
            fixedToBottom: false,
            onChanged: (_) {},
          ),
          const SizedBox(height: 24),
          Text(
              '底部常驻用法：将 fixedToBottom 保持为默认 true，并把 Dock 放到 Scaffold.bottomNavigationBar。',
              style: TextStyle(
                  color: apron.textSecondary,
                  fontSize: 12,
                  height: 1.5,
                  fontWeight: FontWeight.w600)),
        ]);
      default:
        return const SizedBox.shrink();
    }
  }

  ApronGridCol _gridTile(
    ApronDesignTheme theme,
    String label, {
    int span = 6,
    int offset = 0,
    bool light = false,
  }) =>
      ApronGridCol(
        span: span,
        offset: offset,
        child: _gridBox(theme, label, light: light),
      );

  Widget _gridBox(ApronDesignTheme theme, String label, {bool light = false}) =>
      Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color:
              light ? theme.secondary.withValues(alpha: 0.72) : theme.secondary,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 12),
        ),
      );

  Widget _sectionTitle(ApronDesignTheme theme, String title,
      {double level = 24}) {
    final heading = Text(
      _componentDisplayTitle(title),
      style: TextStyle(
        color: theme.text,
        fontSize: level,
        fontWeight: FontWeight.w600,
      ),
    );
    final description = level >= 24 ? _componentDescriptions[title] : null;
    if (description == null) return heading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        heading,
        const SizedBox(height: 8),
        Text(
          description,
          style: TextStyle(
            color: theme.textSecondary,
            fontSize: 14,
            height: 1.55,
          ),
        ),
      ],
    );
  }

  PopupMenuItem<ThemeMode> _themeModeMenuItem(
    ThemeMode mode,
    String label,
    IconData icon,
  ) =>
      PopupMenuItem(
        value: mode,
        child: Row(
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 12),
            Text(label),
          ],
        ),
      );
}

class _StartupPage extends StatelessWidget {
  const _StartupPage({required this.countdown, required this.onSkip});

  final int countdown;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            key: const ValueKey('launch_brand_image'),
            theme.brightness == Brightness.dark
                ? 'assets/launch_dark.png'
                : 'assets/launch_light.png',
            fit: BoxFit.cover,
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: MediaQuery.paddingOf(context).bottom + 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.brightness == Brightness.dark
                        ? Colors.black.withValues(alpha: 0.72)
                        : Colors.white.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Text(
                      '$countdown 秒后进入',
                      style: TextStyle(color: theme.text, fontSize: 13),
                    ),
                  ),
                ),
                TextButton(
                  key: const ValueKey('skip_startup'),
                  onPressed: onSkip,
                  style: TextButton.styleFrom(
                    foregroundColor: theme.text,
                    backgroundColor: theme.brightness == Brightness.dark
                        ? Colors.black.withValues(alpha: 0.72)
                        : Colors.white.withValues(alpha: 0.88),
                  ),
                  child: const Text('跳过'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({required this.onStart});

  final ValueChanged<BuildContext> onStart;

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    final iconRadius = 76 * 0.24;
    final componentCount = _componentGroups.fold<int>(
      0,
      (count, group) => count + group.items.length,
    );

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 76,
                                height: 76,
                                decoration: BoxDecoration(
                                  color: theme.brightness == Brightness.dark
                                      ? Colors.white
                                      : ApronColors.primary500,
                                  borderRadius:
                                      BorderRadius.circular(iconRadius),
                                ),
                                alignment: Alignment.center,
                                child: ClipRRect(
                                  borderRadius:
                                      BorderRadius.circular(iconRadius),
                                  child: SizedBox(
                                    width: 76,
                                    height: 76,
                                    child: Transform.scale(
                                      scale: 1.19,
                                      child: Image.asset(
                                        theme.brightness == Brightness.dark
                                            ? 'assets/app_icon_light.png'
                                            : 'assets/app_icon_dark.png',
                                        width: 76,
                                        height: 76,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                '欢迎使用\nApron Design',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: theme.text,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'For Flutter',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: theme.textSecondary, fontSize: 14),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                '一套面向 Flutter 的组件库，提供统一的视觉语言与交互体验，帮助你快速构建精致、易用的应用界面。',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: theme.textSecondary,
                                  fontSize: 14,
                                  height: 1.7,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Row(
                                children: [
                                  Expanded(
                                    child: _WelcomeStatCard(
                                      value: '$componentCount',
                                      label: '组件目录条目',
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: _WelcomeStatCard(
                                      value: '27.0.0',
                                      label: '当前版本',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              ApronButton(
                                block: true,
                                onPressed: () => onStart(context),
                                child: const Text('开始使用'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Text(
                    'https://apron.design',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeStatCard extends StatelessWidget {
  const _WelcomeStatCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 66),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: theme.backgroundElevated,
        border: Border.all(color: theme.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              color: theme.text,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(color: theme.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }
}

class _BadgeExample extends StatelessWidget {
  const _BadgeExample({required this.label, required this.badge});

  final String label;
  final Widget badge;

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    return SizedBox(
      width: 72,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 46, child: Center(child: badge)),
          const SizedBox(height: 8),
          Text(label,
              style: TextStyle(color: theme.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}

void _noop() {}
