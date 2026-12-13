import 'dart:io';

// Run from the project root with librsvg's rsvg-convert installed.
void main() {
  const res = 'android/app/src/main/res';
  final svg = File('assets/mark.svg').readAsStringSync();
  final path = RegExp(r' d="([^"]+)"').firstMatch(svg)!.group(1)!;
  final color = RegExp(r'fill="([^"]+)"').firstMatch(svg)!.group(1)!;
  final temp = Directory.systemTemp.createTempSync('bloom-icons');
  void render(
    String output,
    int size, {
    int padding = 0,
    bool transparent = false,
    bool round = false,
  }) {
    final background = transparent
        ? ''
        : round
        ? '<circle cx="50" cy="50" r="50" fill="white"/>'
        : '<rect width="100" height="100" rx="${output.contains('mipmap') ? 22 : 0}" fill="white"/>';
    final input = File('${temp.path}/icon.svg')
      ..writeAsStringSync(
        svg.replaceFirst(
          '<path',
          '$background<path transform="translate($padding $padding) scale(${1 - padding / 50})"',
        ),
      );
    final result = Process.runSync('rsvg-convert', [
      '-w',
      '$size',
      '-o',
      output,
      input.path,
    ]);
    if (result.exitCode != 0) throw StateError(result.stderr.toString());
  }

  render('assets/mark.png', 512, transparent: true);
  render('assets/icon.png', 1024, padding: 14);
  render('web/favicon.png', 48, transparent: true);
  for (final size in [192, 512]) {
    render('web/icons/Icon-$size.png', size, padding: 14);
    render('web/icons/Icon-maskable-$size.png', size, padding: 16);
  }
  for (final file in Directory(
    'ios/Runner/Assets.xcassets/AppIcon.appiconset',
  ).listSync()) {
    final match = RegExp(r'App-([0-9.]+)x.*@(\d)x.png').firstMatch(file.path);
    if (match != null) {
      render(
        file.path,
        (double.parse(match[1]!) * int.parse(match[2]!)).round(),
        padding: 14,
      );
    }
  }
  for (final entry in {
    'mdpi': 48,
    'hdpi': 72,
    'xhdpi': 96,
    'xxhdpi': 144,
    'xxxhdpi': 192,
  }.entries) {
    for (final name in ['ic_launcher', 'ic_launcher_round', 'launcher_icon']) {
      render(
        '$res/mipmap-${entry.key}/$name.png',
        entry.value,
        padding: 14,
        round: name.endsWith('round'),
      );
    }
    render(
      '$res/drawable-${entry.key}/ic_launcher_foreground.png',
      entry.value * 9 ~/ 4,
      transparent: true,
      padding: 20,
    );
  }
  String vector(int size, int padding) =>
      '''<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="${size}dp" android:height="${size}dp"
    android:viewportWidth="${100 + 2 * padding}" android:viewportHeight="${100 + 2 * padding}">
    <group android:translateX="$padding" android:translateY="$padding">
        <path android:fillColor="$color" android:fillType="evenOdd" android:pathData="$path"/>
    </group>
</vector>''';
  File(
    '$res/drawable/ic_launcher_foreground.xml',
  ).writeAsStringSync('${vector(108, 33)}\n');
  File('$res/drawable/splash.xml').writeAsStringSync(
    '''<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:drawable="@android:color/white"/>
    <item android:gravity="center" android:width="72dp" android:height="72dp">
        ${vector(72, 0)}
    </item>
</layer-list>
''',
  );
  temp.deleteSync(recursive: true);
}
