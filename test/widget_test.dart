// File ini sengaja ada supaya `flutter create .` tidak membuat tes contoh
// bawaan (yang merujuk ke MyApp dan akan gagal di proyek ini).
import 'package:flutter_test/flutter_test.dart';
import 'package:hihu_lomba/domain/templates.dart';

void main() {
  test('setiap jenis lomba punya kategori Administrasi untuk persyaratan', () {
    for (final kind in cardKindLabels.keys) {
      expect(categoriesFor(kind), contains(adminCategory), reason: kind);
    }
  });

  test('setiap tugas template masuk ke kategori yang ada di template-nya', () {
    for (final entry in cardTemplates.entries) {
      for (final task in entry.value.tasks) {
        expect(entry.value.categories, contains(task.category), reason: '${entry.key}: ${task.title}');
      }
      expect(entry.value.stages, isNotEmpty, reason: entry.key);
    }
  });

  test('jenis lomba tak dikenal memakai template "lainnya"', () {
    expect(categoriesFor('tidak_ada'), cardTemplates['lainnya']!.categories);
  });
}
