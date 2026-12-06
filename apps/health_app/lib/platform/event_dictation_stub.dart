final class EventDictation {
  bool get supported => false;

  bool start({
    required String language,
    required void Function(String) onText,
    required void Function() onEnd,
    required void Function() onError,
  }) => false;

  void stop() {}
  void dispose() {}
}
