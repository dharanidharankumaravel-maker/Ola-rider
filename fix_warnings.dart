import 'dart:io';

void main() {
  final dir = Directory('lib');
  for (final entity in dir.listSync(recursive: true)) {
    if (entity is File && entity.path.endsWith('.dart')) {
      String content = entity.readAsStringSync();
      bool changed = false;
      if (content.contains('withOpacity(')) {
        content = content.replaceAll('withOpacity(', 'withValues(alpha: ');
        changed = true;
      }
      if (content.contains('activeColor:')) {
        content = content.replaceAll('activeColor:', 'activeThumbColor:');
        changed = true;
      }
      if (changed) {
        entity.writeAsStringSync(content);
      }
    }
  }
}
