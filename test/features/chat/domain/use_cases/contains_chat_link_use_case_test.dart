import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/features/chat/domain/use_cases/contains_chat_link_use_case.dart';

void main() {
  const useCase = ContainsChatLinkUseCase();

  group('ContainsChatLinkUseCase', () {
    test('identifies explicit, www, and bare-domain links', () {
      expect(useCase.call('افتح https://malabak.app/register'), isTrue);
      expect(useCase.call('افتح www.malabak.app/register'), isTrue);
      expect(useCase.call('الموقع malabak.app'), isTrue);
    });

    test('ignores email addresses and ordinary chat text', () {
      expect(useCase.call('راسلني osama@example.com'), isFalse);
      expect(useCase.call('محتاج ملعب قريب من سموحة'), isFalse);
    });
  });
}
