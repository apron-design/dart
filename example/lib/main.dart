import 'dart:async';

import 'package:apron_design/apron_design.dart';
import 'package:flutter/material.dart';

void main() => runApp(const ApronExampleApp());

class _ComponentEntry {
  const _ComponentEntry(this.title, this.icon, {this.ready = false});

  final String title;
  final IconData icon;
  final bool ready;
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
  'Checkbox': '多选框',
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
  'Drawer': '抽屉',
  'Message': '消息提示',
  'Modal': '对话框',
  'Popconfirm': '气泡确认框',
  'Responsive Modal': '响应式对话框',
  'Spin': '加载中',
  'Skeleton': '骨架屏',
  'Steps': '步骤条',
  'Video': '视频',
  'Audio': '音频',
};

const _componentDescriptions = <String, String>{
  'Button': '用于触发操作或提交任务。提供实心、描边、文字与链接等样式，并覆盖危险、禁用、加载和整行按钮场景。',
  'Link': '用于页面跳转或轻量操作。可选择主色、次色、下划线与危险状态，适合嵌入段落或辅助说明。',
  'Divider': '用于分隔连续内容、建立清晰的视觉层次。支持基础线条、虚线、带标题分割及标题对齐方式。',
  'Grid': '基于 6 栅格组织页面内容。可通过列跨度、间距、偏移和响应式断点组合不同布局。',
  'Space': '统一控制一组元素之间的留白。支持水平或垂直排列、自定义尺寸、自动换行与交叉轴对齐。',
  'Avatar': '用于识别用户、成员或团队。支持文字、图标和图片内容，并提供多种尺寸、形状及头像组展示。',
  'Badge': '在图标或内容上显示数量、状态或简短提示。支持数字、文本徽标和圆点提醒。',
  'Card': '将相关信息、操作与状态收纳在独立容器中。可组合标题、正文和底部操作区，适用于列表摘要与内容面板。',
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
  'Checkbox': '用于多项选择或表达独立的确认状态，同时展示选中与禁用状态。',
  'Calendar': '以月视图浏览日期，并演示日历中的日期状态和选择反馈。',
  'DatePicker': '通过日期选择面板快速选择日期，避免手动输入格式错误。',
  'Input': '用于收集单行文本信息，可组合标签、提示、前缀图标和密码等常见场景。',
  'Input OTP': '用于输入短信或验证器生成的一次性验证码，并实时反馈当前输入内容。',
  'Radio': '在互斥选项中选择一个结果，适合选项数量较少且需要同时可见的场景。',
  'Rate': '通过星级表达评分或满意度，支持半星和当前值展示。',
  'Select': '从预设选项中选择一个值，适用于节省空间的单项选择。',
  'Switch': '用于立即生效的开关设置，例如通知、权限或功能启停。',
  'Textarea': '用于收集较长文本内容，支持多行输入与备注场景。',
  'Alert': '在页面内展示需要关注的提示信息，可用于说明、成功、警告或错误反馈。',
  'Drawer': '从屏幕边缘展开的侧边面板，适合承载辅助导航、筛选或临时设置。',
  'Message': '以轻量浮层反馈操作结果，不打断当前页面流程。',
  'Modal': '在当前任务上方聚焦重要信息或操作，并通过遮罩保持用户注意力。',
  'Popconfirm': '在执行删除等关键操作前进行轻量确认，降低误操作风险。',
  'Responsive Modal': '根据屏幕空间调整呈现方式：窄屏使用底部面板，宽屏使用居中对话框。',
  'Spin': '在异步任务处理中提供加载反馈，也可包裹内容区域表示局部加载。',
  'Skeleton': '在内容尚未加载完成时展示占位轮廓，减少布局跳动并提示加载进度。',
  'Steps': '分阶段呈现流程进度，帮助用户了解当前步骤及后续任务。',
  'Video': '用于播放视频内容，提供基础播放控制和媒体展示。',
  'Audio': '用于播放音频内容，并提供标题和基础播放控制。',
};

String _componentDisplayTitle(String englishName) {
  final chineseName = _componentChineseNames[englishName];
  return chineseName == null ? englishName : '$chineseName $englishName';
}

const _componentGroups = [
  _ComponentGroup('通用', [
    _ComponentEntry('Button', Icons.smart_button_outlined, ready: true),
    _ComponentEntry('Link', Icons.link, ready: true),
  ]),
  _ComponentGroup('布局', [
    _ComponentEntry('Divider', Icons.horizontal_rule, ready: true),
    _ComponentEntry('Grid', Icons.grid_on_outlined, ready: true),
    _ComponentEntry('Space', Icons.space_bar, ready: true),
  ]),
  _ComponentGroup('数据展示', [
    _ComponentEntry('Avatar', Icons.account_circle_outlined, ready: true),
    _ComponentEntry('Badge', Icons.notifications_none, ready: true),
    _ComponentEntry('Card', Icons.credit_card, ready: true),
    _ComponentEntry('Collapse', Icons.expand_more, ready: true),
    _ComponentEntry('Empty', Icons.inbox_outlined, ready: true),
    _ComponentEntry('Image', Icons.image_outlined, ready: true),
    _ComponentEntry('Tabs', Icons.tab, ready: true),
    _ComponentEntry('Tag', Icons.sell_outlined, ready: true),
    _ComponentEntry('Timeline', Icons.timeline, ready: true),
  ]),
  _ComponentGroup('机器码', [
    _ComponentEntry('Barcode', Icons.view_week_outlined, ready: true),
    _ComponentEntry('2D Barcode', Icons.qr_code_2, ready: true),
  ]),
  _ComponentGroup('表单', [
    _ComponentEntry('Form', Icons.assignment_outlined, ready: true),
    _ComponentEntry('Cascader', Icons.account_tree_outlined, ready: true),
    _ComponentEntry('Checkbox', Icons.check_box_outlined, ready: true),
    _ComponentEntry('Calendar', Icons.calendar_month_outlined, ready: true),
    _ComponentEntry('DatePicker', Icons.event_outlined, ready: true),
    _ComponentEntry('Input', Icons.edit_outlined, ready: true),
    _ComponentEntry('Input OTP', Icons.password, ready: true),
    _ComponentEntry('Radio', Icons.radio_button_checked, ready: true),
    _ComponentEntry('Rate', Icons.star_border, ready: true),
    _ComponentEntry('Select', Icons.arrow_drop_down_circle_outlined,
        ready: true),
    _ComponentEntry('Switch', Icons.toggle_on_outlined, ready: true),
    _ComponentEntry('Textarea', Icons.notes, ready: true),
  ]),
  _ComponentGroup('反馈', [
    _ComponentEntry('Alert', Icons.warning_amber_outlined, ready: true),
    _ComponentEntry('Drawer', Icons.menu_open, ready: true),
    _ComponentEntry('Message', Icons.message_outlined, ready: true),
    _ComponentEntry('Modal', Icons.open_in_new, ready: true),
    _ComponentEntry('Popconfirm', Icons.help_outline, ready: true),
    _ComponentEntry('Responsive Modal', Icons.web_asset, ready: true),
    _ComponentEntry('Spin', Icons.refresh, ready: true),
    _ComponentEntry('Skeleton', Icons.view_agenda_outlined, ready: true),
  ]),
  _ComponentGroup(
      '导航', [_ComponentEntry('Steps', Icons.linear_scale, ready: true)]),
  _ComponentGroup('媒体', [
    _ComponentEntry('Video', Icons.play_circle_outline, ready: true),
    _ComponentEntry('Audio', Icons.audiotrack, ready: true),
  ]),
];

class ApronExampleApp extends StatefulWidget {
  const ApronExampleApp({super.key});

  @override
  State<ApronExampleApp> createState() => _ApronExampleAppState();
}

class _ApronExampleAppState extends State<ApronExampleApp> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  ThemeMode _themeMode = ThemeMode.light;
  bool _showStartup = true;
  String _selectedComponent = '欢迎';
  bool _loading = false;
  DateTime _qrTimestamp = DateTime.now();
  double _rating = 3;
  int _tabIndex = 0;
  int _capsuleTabIndex = 0;
  bool _checked = true;
  bool _switchValue = true;
  int _radioValue = 1;
  DateTime _calendarDate = DateTime.now();
  DateTime? _pickedDate;
  String? _selectedOption;
  int _tagCount = 0;
  int _currentStep = 1;
  List<String> _cascaderValue = const [];
  int _startupCountdown = 3;
  Timer? _startupTimer;
  final _otpController = TextEditingController();
  final _inputController = TextEditingController();
  Timer? _qrTimer;

  @override
  void dispose() {
    _startupTimer?.cancel();
    _qrTimer?.cancel();
    _otpController.dispose();
    _inputController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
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

  void _skipStartup() {
    _startupTimer?.cancel();
    setState(() {
      _showStartup = false;
      _selectedComponent = '欢迎';
    });
  }

  void _startUsing() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scaffoldKey.currentState?.openDrawer();
    });
  }

  void _showWelcome() {
    _scaffoldKey.currentState?.closeDrawer();
    setState(() => _selectedComponent = '欢迎');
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
      key: _scaffoldKey,
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 20),
            children: [
              ListTile(
                key: const ValueKey('welcome_menu_item'),
                dense: true,
                leading: const SizedBox(
                  width: 24,
                  child: Icon(Icons.home_outlined, size: 19),
                ),
                title: const Text('欢迎'),
                selected: _selectedComponent == '欢迎',
                onTap: _showWelcome,
              ),
              for (final group in _componentGroups) ...[
                if (group.title.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                    child: Text(
                      group.title,
                      style: TextStyle(
                        color: ApronDesignTheme.of(context).textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                for (final entry in group.items)
                  ListTile(
                    dense: true,
                    leading: SizedBox(
                      width: 24,
                      child: Icon(entry.icon, size: 19),
                    ),
                    title: Text(entry.title),
                    trailing: entry.ready
                        ? null
                        : Text(
                            '即将推出',
                            style: TextStyle(
                              fontSize: 10,
                              color: ApronDesignTheme.of(context).textDisabled,
                            ),
                          ),
                    selected: _selectedComponent == entry.title,
                    onTap: () {
                      setState(() => _selectedComponent = entry.title);
                      if (entry.title == '2D Barcode') {
                        _startQrClock();
                      } else {
                        _qrTimer?.cancel();
                      }
                      _scaffoldKey.currentState?.closeDrawer();
                    },
                  ),
              ],
            ],
          ),
        ),
      ),
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Apron Design',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
        ),
        leading: Builder(
          builder: (context) => IconButton(
            key: const ValueKey('component_menu_button'),
            tooltip: '打开组件菜单',
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          IconButton(
            tooltip: '切换深色模式',
            onPressed: () => setState(() {
              _themeMode = _themeMode == ThemeMode.dark
                  ? ThemeMode.light
                  : ThemeMode.dark;
            }),
            icon: Icon(
              _themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode,
            ),
          ),
        ],
      ),
      body: _buildComponentBody(),
    );
  }

  Widget _buildComponentBody() {
    final apron = ApronDesignTheme.of(context);
    if (_selectedComponent == '欢迎') {
      return _WelcomePage(onStart: _startUsing);
    }
    if (_selectedComponent == 'Button') {
      return _buildButtonShowcase(apron);
    }
    if (_selectedComponent == 'Link') {
      return _buildLinkShowcase(apron);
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
    if (const {'Badge', 'Card', 'Collapse', 'Empty', 'Tag', 'Rate'}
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
      'Drawer',
      'Modal',
      'Popconfirm',
      'Spin',
      'Skeleton',
      'Steps',
      'Message',
      'Responsive Modal'
    }.contains(_selectedComponent)) {
      return _buildFeedbackShowcase(apron);
    }
    if (const {'Barcode', '2D Barcode'}.contains(_selectedComponent)) {
      return ListView(padding: const EdgeInsets.all(24), children: [
        _sectionTitle(apron, _selectedComponent),
        const SizedBox(height: 12),
        if (_selectedComponent == 'Barcode') ...[
          for (final sample in [
            (ApronBarcodeFormat.upca, 'UPC-A', '036000291452'),
            (ApronBarcodeFormat.upce, 'UPC-E', '01234565'),
            (ApronBarcodeFormat.ean13, 'EAN-13', '5901234123457'),
            (ApronBarcodeFormat.ean8, 'EAN-8', '96385074'),
            (ApronBarcodeFormat.code128, 'Code 128', 'APRON-DESIGN-27'),
            (ApronBarcodeFormat.code39, 'Code 39', 'APRON27'),
          ]) ...[
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(sample.$2,
                  style: TextStyle(
                      color: apron.text, fontWeight: FontWeight.w600)),
            ),
            ApronBarcode(
              value: sample.$3,
              format: sample.$1,
              width: 280,
              height: 84,
            ),
          ],
        ] else ...[
          const SizedBox(height: 12),
          ApronQrCode(value: _qrTimestamp.toIso8601String(), size: 240),
          const SizedBox(height: 8),
          Text('内容：${_qrTimestamp.toLocal()}',
              style: TextStyle(color: apron.textSecondary)),
        ],
      ]);
    }
    if (_selectedComponent == 'Cascader') {
      return ListView(padding: const EdgeInsets.all(24), children: [
        _sectionTitle(apron, 'Cascader'),
        const SizedBox(height: 20),
        ApronCascader(
            options: const {
              '浙江省': ['杭州市', '宁波市'],
              '江苏省': ['南京市', '苏州市']
            },
            value: _cascaderValue,
            onChanged: (value) => setState(() => _cascaderValue = value)),
      ]);
    }
    if (_selectedComponent == 'Form') {
      return ListView(padding: const EdgeInsets.all(24), children: [
        _sectionTitle(apron, 'Form'),
        const SizedBox(height: 20),
        ApronForm(
            child: Column(children: [
          const ApronInput(label: '姓名', hintText: '请输入姓名'),
          const SizedBox(height: 12),
          ApronButton(onPressed: _noop, child: const Text('提交'))
        ])),
      ]);
    }
    if (const {'Video', 'Audio'}.contains(_selectedComponent)) {
      return ListView(padding: const EdgeInsets.all(24), children: [
        _sectionTitle(apron, _selectedComponent),
        const SizedBox(height: 18),
        if (_selectedComponent == 'Video')
          const ApronVideo(
              url:
                  'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
              looping: true)
        else
          const ApronAudio(
              url:
                  'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
              title: 'SoundHelix 示例音频'),
      ]);
    }
    final selected = _componentGroups
        .expand((group) => group.items)
        .firstWhere((entry) => entry.title == _selectedComponent);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(selected.icon, size: 44, color: apron.textSecondary),
          const SizedBox(height: 12),
          Text(
            '${_componentDisplayTitle(_selectedComponent)} 正在开发中',
            style: TextStyle(color: apron.textSecondary, fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget _buildButtonShowcase(ApronDesignTheme apron) {
    return ListView(
      padding: const EdgeInsets.all(24),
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
              loading: _loading,
              onPressed: () => setState(() => _loading = !_loading),
              leadingIcon: const Icon(Icons.save_outlined),
              child: Text(_loading ? 'Saving' : '点击查看加载态'),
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

  Widget _buildLinkShowcase(ApronDesignTheme apron) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _sectionTitle(apron, 'Link'),
        const SizedBox(height: 20),
        Wrap(
          spacing: 20,
          runSpacing: 14,
          children: [
            ApronLink(onPressed: _noop, child: const Text('次要链接')),
            ApronLink(
              variant: ApronLinkVariant.primary,
              underline: ApronLinkUnderline.always,
              onPressed: _noop,
              child: const Text('主色下划线'),
            ),
            ApronLink(
              underline: ApronLinkUnderline.hover,
              onPressed: _noop,
              child: const Text('悬停显示下划线'),
            ),
            ApronLink(
              danger: true,
              onPressed: _noop,
              child: const Text('危险链接'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDividerShowcase(ApronDesignTheme apron) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _sectionTitle(apron, 'Divider'),
        const SizedBox(height: 18),
        const ApronDivider(),
        const Text('基础分割线'),
        const ApronDivider(dashed: true),
        const ApronDivider(child: Text('左侧标题')),
        const ApronDivider(
            align: ApronDividerAlign.center, child: Text('居中标题')),
        const ApronDivider(align: ApronDividerAlign.right, child: Text('右侧标题')),
      ],
    );
  }

  Widget _buildGridShowcase(ApronDesignTheme apron) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _sectionTitle(apron, 'Grid'),
        const SizedBox(height: 18),
        const Text('基础栅格'),
        const SizedBox(height: 10),
        ApronGridRow(
          children: [_gridTile(apron, 'col-6')],
        ),
        const SizedBox(height: 8),
        ApronGridRow(
          children: [
            _gridTile(apron, 'col-3'),
            _gridTile(apron, 'col-3', light: true),
          ],
        ),
        const SizedBox(height: 8),
        ApronGridRow(
          children: [
            _gridTile(apron, 'col-2'),
            _gridTile(apron, 'col-2', light: true),
            _gridTile(apron, 'col-2'),
          ],
        ),
        const SizedBox(height: 22),
        const Text('区块间距 gutter: 12'),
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
        const Text('左右偏移 span: 2, offset: 2'),
        const SizedBox(height: 10),
        ApronGridRow(
          children: [
            _gridTile(apron, 'offset-2', span: 2, offset: 2),
          ],
        ),
        const SizedBox(height: 22),
        const Text('响应式列宽：小屏占满，宽屏占一半'),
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
      padding: const EdgeInsets.all(24),
      children: [
        _sectionTitle(apron, 'Space'),
        const SizedBox(height: 24),
        _sectionTitle(apron, '水平方向（默认）', level: 18),
        const SizedBox(height: 12),
        ApronSpace(children: [box('Item 1'), box('Item 2'), box('Item 3')]),
        const SizedBox(height: 24),
        _sectionTitle(apron, '垂直方向', level: 18),
        const SizedBox(height: 12),
        ApronSpace(
          orientation: ApronSpaceOrientation.vertical,
          size: ApronSpaceSize.small,
          children: [box('Small 1'), box('Small 2'), box('Small 3')],
        ),
        const SizedBox(height: 24),
        _sectionTitle(apron, '间距尺寸', level: 18),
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
      padding: const EdgeInsets.all(24),
      children: [
        _sectionTitle(apron, 'Avatar'),
        const SizedBox(height: 24),
        _sectionTitle(apron, '尺寸', level: 18),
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
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Badge'),
          const SizedBox(height: 24),
          const ApronSpace(spacing: 28, children: [
            ApronBadge(
                count: 5, child: Icon(Icons.notifications_outlined, size: 28)),
            ApronBadge(count: 128, child: Icon(Icons.mail_outline, size: 28)),
            ApronBadge(
                dot: true, child: Icon(Icons.chat_bubble_outline, size: 28)),
            ApronBadge(
                content: 'NEW',
                child: Icon(Icons.local_offer_outlined, size: 28)),
          ]),
          const SizedBox(height: 24),
          _sectionTitle(apron, '多位数徽标', level: 18),
          const SizedBox(height: 16),
          ApronBadge(
            content: '128',
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: apron.backgroundSecondary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.person_outline),
            ),
          ),
        ]);
      case 'Card':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Card'),
          const SizedBox(height: 18),
          ApronCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const ApronCardHeader(
                    title: Text('Card title'), extra: Icon(Icons.more_horiz)),
                const ApronCardBody(child: Text('卡片用于组织和展示相关内容。')),
                ApronCardFooter(
                  child: Row(
                    children: [
                      Text('更新时间：刚刚',
                          style: TextStyle(color: apron.textSecondary)),
                      const Spacer(),
                      ApronButton(
                          size: ApronButtonSize.sm,
                          variant: ApronButtonVariant.secondary,
                          onPressed: _noop,
                          child: const Text('查看详情')),
                    ],
                  ),
                ),
              ])),
          const SizedBox(height: 16),
          const ApronCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ApronCardHeader(title: Text('内容卡片')),
                ApronCardBody(child: Text('卡片默认提供完整边框、背景和圆角。')),
              ],
            ),
          ),
        ]);
      case 'Collapse':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Collapse'),
          const SizedBox(height: 18),
          ApronCollapse(items: [
            ApronCollapseItem(
                title: const Text('什么是 Apron Design？'),
                child: Text('一套跨端开源组件库。',
                    style: TextStyle(color: apron.textSecondary)),
                initiallyExpanded: true),
            ApronCollapseItem(
                title: const Text('支持哪些平台？'),
                child: Text('React、Vue、小程序和 Flutter。',
                    style: TextStyle(color: apron.textSecondary))),
          ]),
          const SizedBox(height: 20),
          _sectionTitle(apron, '手风琴模式', level: 18),
          const SizedBox(height: 10),
          ApronCollapse(accordion: true, items: [
            ApronCollapseItem(
                title: const Text('账户安全'), child: const Text('密码、设备与登录保护设置。')),
            ApronCollapseItem(
                title: const Text('通知偏好'), child: const Text('选择需要接收的消息类型。')),
            ApronCollapseItem(
                title: const Text('隐私设置'), child: const Text('管理个人资料的可见范围。')),
          ]),
        ]);
      case 'Empty':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Empty'),
          const SizedBox(height: 16),
          ApronEmpty(
              description: '暂无内容',
              action: ApronButton(onPressed: _noop, child: const Text('刷新'))),
          const SizedBox(height: 16),
          const ApronEmpty(description: '暂无搜索结果', icon: Icon(Icons.search)),
          const SizedBox(height: 16),
          const ApronEmpty(
              description: '暂无图片', icon: Icon(Icons.image_outlined)),
          const SizedBox(height: 16),
          const ApronEmpty(
              description: '暂无文件',
              icon: Icon(Icons.insert_drive_file_outlined)),
        ]);
      case 'Tag':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Tag'),
          const SizedBox(height: 18),
          ApronSpace(wrap: true, spacing: 10, children: [
            ApronTag(child: Text('Default')),
            ApronTag(primary: true, child: Text('Primary')),
            if (_tagCount == 0)
              ApronTag(
                  closable: true,
                  onClose: () => setState(() => _tagCount++),
                  child: const Text('Closable')),
          ]),
        ]);
      case 'Rate':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Rate'),
          const SizedBox(height: 18),
          ApronRate(
              value: _rating,
              onChanged: (value) => setState(() => _rating = value)),
          const SizedBox(height: 8),
          Text('当前评分：$_rating', style: TextStyle(color: apron.textSecondary)),
          const SizedBox(height: 18),
          const ApronRate(value: 3.5, allowHalf: true),
        ]);
      case 'Image':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Image'),
          const SizedBox(height: 18),
          ApronImage(
            image: const NetworkImage('https://picsum.photos/480/280'),
            width: double.infinity,
            height: 180,
            preview: true,
          ),
          const SizedBox(height: 14),
          _sectionTitle(apron, '不同填充方式', level: 18),
          const SizedBox(height: 10),
          SizedBox(
            height: 110,
            child: Row(
              children: [
                for (final fit in [BoxFit.contain, BoxFit.cover, BoxFit.fill])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Container(
                        color: apron.backgroundSecondary,
                        child: ApronImage(
                          image: const NetworkImage(
                              'https://picsum.photos/240/120'),
                          fit: fit,
                          preview: true,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _sectionTitle(apron, '失败与占位', level: 18),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ApronImage(
                  image:
                      const NetworkImage('https://invalid.example/image.png'),
                  height: 100,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: ApronImage(
                  image: AssetImage('assets/missing-placeholder.png'),
                  height: 100,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('点击图片可全屏预览、缩放和拖动。',
              style: TextStyle(color: apron.textSecondary)),
        ]);
      case 'Tabs':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Tabs'),
          const SizedBox(height: 18),
          ApronTabs(
            tabs: const ['选项一', '选项二', '选项三', '选项四', '选项五', '选项六'],
            index: _tabIndex,
            onChanged: (index) => setState(() => _tabIndex = index),
          ),
          const SizedBox(height: 8),
          Text('标签较多时可横向滑动。', style: TextStyle(color: apron.textSecondary)),
          const SizedBox(height: 12),
          ApronTabs(
            capsule: true,
            tabs: const ['概览', '详情', '设置'],
            index: _capsuleTabIndex,
            onChanged: (index) => setState(() => _capsuleTabIndex = index),
          ),
          const SizedBox(height: 18),
          Text('当前选中：选项${['一', '二', '三'][_tabIndex]}'),
        ]);
      case 'Timeline':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Timeline'),
          const SizedBox(height: 18),
          const ApronTimeline(items: [
            ApronTimelineItem(title: '项目已创建', subtitle: '今天 09:30'),
            ApronTimelineItem(title: '设计已完成', subtitle: '今天 11:20'),
            ApronTimelineItem(title: '开发进行中', subtitle: '预计明天完成'),
          ]),
        ]);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildFormShowcase(ApronDesignTheme apron) {
    switch (_selectedComponent) {
      case 'Checkbox':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Checkbox'),
          ApronCheckbox(
              value: _checked,
              onChanged: (value) => setState(() => _checked = value),
              label: const Text('同意使用条款')),
          const ApronCheckbox(
              value: true, onChanged: null, label: Text('已选且禁用')),
        ]);
      case 'Radio':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Radio'),
          for (var index = 0; index < 3; index++)
            ApronRadio<int>(
                value: index,
                groupValue: _radioValue,
                onChanged: (value) =>
                    setState(() => _radioValue = value ?? index),
                label: Text('选项 ${index + 1}')),
        ]);
      case 'Switch':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Switch'),
          ApronSwitch(
              value: _switchValue,
              onChanged: (value) => setState(() => _switchValue = value),
              label: const Text('通知提醒')),
          const ApronSwitch(value: false, onChanged: null, label: Text('禁用状态')),
        ]);
      case 'Input':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Input'),
          const SizedBox(height: 18),
          ApronInput(
              controller: _inputController,
              label: '用户名',
              hintText: '请输入用户名',
              prefix: const Icon(Icons.person_outline)),
          const SizedBox(height: 16),
          const ApronInput(
              label: '密码',
              hintText: '请输入密码',
              obscureText: true,
              prefix: Icon(Icons.lock_outline)),
          const SizedBox(height: 16),
          const ApronInput(label: '备注', hintText: '多行文本', maxLines: 3),
        ]);
      case 'Textarea':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Textarea'),
          const SizedBox(height: 18),
          const ApronInput(label: '留言', hintText: '请输入内容', maxLines: 5),
        ]);
      case 'Input OTP':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Input OTP'),
          const SizedBox(height: 18),
          ApronInputOtp(
              controller: _otpController, onChanged: (_) => setState(() {})),
          const SizedBox(height: 12),
          Text('输入值：${_otpController.text}',
              style: TextStyle(color: apron.textSecondary)),
        ]);
      case 'Select':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Select'),
          const SizedBox(height: 18),
          ApronSelect<String>(
              value: _selectedOption,
              hint: '请选择城市',
              onChanged: (value) => setState(() => _selectedOption = value),
              items: const [
                DropdownMenuItem(value: 'beijing', child: Text('北京')),
                DropdownMenuItem(value: 'shanghai', child: Text('上海')),
                DropdownMenuItem(value: 'shenzhen', child: Text('深圳')),
              ]),
        ]);
      case 'DatePicker':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'DatePicker'),
          const SizedBox(height: 18),
          ApronDatePicker(
              value: _pickedDate,
              onChanged: (date) => setState(() => _pickedDate = date)),
        ]);
      case 'Calendar':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Calendar'),
          const SizedBox(height: 12),
          ApronCalendar(
              initialDate: _calendarDate,
              onChanged: (date) => setState(() => _calendarDate = date)),
        ]);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildFeedbackShowcase(ApronDesignTheme apron) {
    switch (_selectedComponent) {
      case 'Alert':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Alert'),
          const SizedBox(height: 16),
          for (final type in ApronAlertType.values) ...[
            ApronAlert(
                message: '这是${switch (type) {
                  ApronAlertType.info => '信息',
                  ApronAlertType.success => '成功',
                  ApronAlertType.warning => '警告',
                  ApronAlertType.error => '错误'
                }}提示。',
                type: type,
                closable: true),
            const SizedBox(height: 10),
          ],
        ]);
      case 'Drawer':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Drawer'),
          const SizedBox(height: 16),
          ApronButton(
            onPressed: () => ApronDrawer.show<void>(
              context: context,
              child:
                  ListView(padding: const EdgeInsets.all(20), children: const [
                Text('抽屉标题',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                SizedBox(height: 16),
                Text('点击外部遮罩或返回键关闭。'),
                SizedBox(height: 900),
                Text('滚动后关闭，再次打开会保留当前位置。'),
              ]),
              keepScrollPlace: true,
            ),
            child: const Text('打开左侧抽屉'),
          ),
        ]);
      case 'Modal':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Modal'),
          const SizedBox(height: 16),
          ApronButton(
              onPressed: () => showApronModal<void>(
                      context: context,
                      title: const Text('示例弹窗'),
                      child: const Text('这是一个模态对话框。'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('关闭'))
                      ]),
              child: const Text('打开弹窗')),
        ]);
      case 'Responsive Modal':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Responsive Modal'),
          const SizedBox(height: 16),
          ApronButton(
              onPressed: () => ApronResponsiveModal.show<void>(
                  context: context,
                  title: '响应式弹窗',
                  child: const Text('窄屏下显示为底部抽屉，宽屏下显示为对话框。')),
              child: const Text('打开响应式弹窗')),
        ]);
      case 'Message':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Message'),
          const SizedBox(height: 16),
          Wrap(spacing: 10, runSpacing: 10, children: [
            for (final type in ApronAlertType.values)
              ApronButton(
                  onPressed: () =>
                      ApronMessage.show(context, '操作反馈消息', type: type),
                  child: Text(type.name)),
          ]),
        ]);
      case 'Popconfirm':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Popconfirm'),
          const SizedBox(height: 16),
          ApronButton(
              onPressed: () async {
                final confirmed = await showApronPopconfirm(
                    context: context, title: '确认删除这条记录？');
                if (mounted && confirmed) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(content: Text('已确认')));
                }
              },
              child: const Text('删除')),
        ]);
      case 'Spin':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Spin'),
          const SizedBox(height: 16),
          const SizedBox(height: 100, child: ApronSpin(tip: '加载中…')),
          const SizedBox(height: 16),
          ApronSpin(
              loading: _loading,
              tip: '正在加载内容',
              child: const ApronCard(child: Text('被加载状态包裹的内容区域'))),
          const SizedBox(height: 12),
          ApronButton(
              onPressed: () => setState(() => _loading = !_loading),
              child: Text(_loading ? '停止加载' : '切换加载')),
        ]);
      case 'Skeleton':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Skeleton'),
          const SizedBox(height: 18),
          const Row(children: [
            ApronSkeleton(width: 48, height: 48, circle: true),
            SizedBox(width: 12),
            Expanded(child: ApronSkeleton(height: 14, lines: 3))
          ]),
          const SizedBox(height: 18),
          const ApronSkeleton(height: 120),
        ]);
      case 'Steps':
        return ListView(padding: const EdgeInsets.all(24), children: [
          _sectionTitle(apron, 'Steps'),
          const SizedBox(height: 22),
          ApronSteps(steps: const [
            ApronStep(title: '填写信息'),
            ApronStep(title: '确认订单'),
            ApronStep(title: '完成')
          ], current: _currentStep),
          const SizedBox(height: 24),
          ApronButton(
              onPressed: () =>
                  setState(() => _currentStep = (_currentStep + 1) % 3),
              child: const Text('下一步')),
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
            'assets/launch_countdown.png',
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
                    color: Colors.white.withValues(alpha: 0.88),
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
                    backgroundColor: Colors.white.withValues(alpha: 0.88),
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

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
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
                  borderRadius: BorderRadius.circular(22),
                ),
                alignment: Alignment.center,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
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
              const SizedBox(height: 24),
              Text(
                '欢迎使用',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: theme.text,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    height: 1.4),
              ),
              Text(
                'Apron Design',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: theme.text,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    height: 1.4),
              ),
              const SizedBox(height: 10),
              Text(
                'For Flutter',
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 28),
              ApronButton(
                onPressed: onStart,
                child: const Text('开始使用'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _noop() {}
