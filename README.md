# Apron Design for Flutter

Flutter widgets based on the visual language and interaction details of [Apron Design](https://apron.design). The package is under active development; the theme foundation, core action/layout components, and runnable showcase are available now.

## Features

- Apron light and dark theme tokens
- Primary, secondary, standard, text, and link buttons
- Small and medium button sizes, loading and disabled states
- Danger, dashed, block, leading-icon, and trailing-icon options
- `ApronLink` inline links with color, underline, and danger variants
- `ApronDivider` horizontal, dashed, and labeled dividers
- `ApronGridRow` and `ApronGridCol` six-column responsive layout
- `ApronSpace` horizontal/vertical spacing, presets, alignment, and wrapping
- `ApronAvatar` circular/square avatars in four sizes, plus overlapping groups
- Data display: Badge, Card, Collapse, Empty, Image preview, Popover, Tabs, Tag, Timeline, Tooltip, Rate, and basic Barcode previews
- Forms: Form, Cascader, Checkbox, Calendar, DatePicker, Input/OTP, Radio, Select, Switch, and Textarea
- Feedback/navigation: Alert, Drawer, Message, Modal, Popconfirm, responsive modal, Spin, Skeleton, and Steps
- Media: network Video and Audio players (requires an internet connection for the demo streams)


## Getting started

Add `apron_design` to your Flutter app, then add the theme extensions to your `ThemeData`:

```dart
import 'package:apron_design/apron_design.dart';

MaterialApp(
  theme: ThemeData(extensions: const [ApronDesignTheme.light]),
  darkTheme: ThemeData(extensions: const [ApronDesignTheme.dark]),
  home: const MyHomePage(),
);
```

## Usage

```dart
ApronButton(
  variant: ApronButtonVariant.primary,
  onPressed: () {},
  leadingIcon: const Icon(Icons.add),
  child: const Text('Create item'),
)
```

Set `loading: true` to show progress and prevent activation. Set `onPressed: null` to disable the button. `ApronDesignTheme.of(context)` provides the resolved Apron tokens inside custom widgets.

Layout components are composed from children:

```dart
ApronGridRow(
  gutter: 12,
  children: const [
    ApronGridCol(span: 3, child: Text('Half width')),
    ApronGridCol(span: 3, child: Text('Half width')),
  ],
)

ApronSpace(
  size: ApronSpaceSize.middle,
  children: const [Text('First'), Text('Second')],
)
```

See [`example/`](example) for a runnable showcase and [`CHANGELOG.md`](CHANGELOG.md) for release notes.

## Development

```sh
dart format lib test example/lib
flutter analyze
flutter test
dart pub publish --dry-run
```

## License

MIT
