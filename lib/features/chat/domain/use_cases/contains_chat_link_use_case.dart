class ContainsChatLinkUseCase {
  const ContainsChatLinkUseCase();

  static final RegExp _linkPattern = RegExp(
    r'(?<![@\w])(?:https?://[^\s<>]+|www\.[a-z0-9][a-z0-9.-]*\.[a-z]{2,63}(?:/[^\s<>]*)?|(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}(?::\d{2,5})?(?:/[^\s<>]*)?)',
    caseSensitive: false,
  );

  bool call(String body) => _linkPattern.hasMatch(body);
}
