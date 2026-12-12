import 'package:bible_side/ui/views/reader/widgets/top_reader_appbar/top_reader_appbar_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TopReaderAppbarModel getSection -', () {
    final model = TopReaderAppbarModel();

    test('shows the book name before the first section heading', () {
      expect(model.getSection('ROM', 1, 1), 'Romans');
      expect(model.getSection('ROM', 1, 7), 'Romans');
    });

    test('shows the heading from the first section on', () {
      expect(model.getSection('ROM', 1, 8), isNot('Romans'));
      expect(model.getSection('ROM', 1, 8), model.getSection('ROM', 1, 9));
    });
  });
}
