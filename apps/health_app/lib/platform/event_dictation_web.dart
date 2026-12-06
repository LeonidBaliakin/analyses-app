import 'dart:js_interop';
import 'dart:js_interop_unsafe';

final class EventDictation {
  JSObject? _recognition;
  JSFunction? get _constructor =>
      globalContext.getProperty<JSFunction?>('SpeechRecognition'.toJS) ??
      globalContext.getProperty<JSFunction?>('webkitSpeechRecognition'.toJS);

  bool get supported => _constructor != null;

  bool start({
    required String language,
    required void Function(String) onText,
    required void Function() onEnd,
    required void Function() onError,
  }) {
    final constructor = _constructor;
    if (constructor == null || _recognition != null) return false;
    try {
      final recognition = constructor.callAsConstructor<JSObject>();
      _recognition = recognition;
      recognition
        ..setProperty('lang'.toJS, language.toJS)
        ..setProperty('continuous'.toJS, true.toJS)
        ..setProperty(
          'onresult'.toJS,
          ((JSObject event) {
            final index = event
                .getProperty<JSNumber>('resultIndex'.toJS)
                .toDartInt;
            final results = event.getProperty<JSObject>('results'.toJS);
            final length = results
                .getProperty<JSNumber>('length'.toJS)
                .toDartInt;
            for (var i = index; i < length; i++) {
              final result = results.getProperty<JSObject>(i.toJS);
              if (!result.getProperty<JSBoolean>('isFinal'.toJS).toDart) {
                continue;
              }
              final alternative = result.getProperty<JSObject>(0.toJS);
              onText(
                alternative.getProperty<JSString>('transcript'.toJS).toDart,
              );
            }
          }).toJS,
        )
        ..setProperty(
          'onerror'.toJS,
          (() {
            if (_recognition == recognition) onError();
            _release(recognition);
            _abort(recognition);
          }).toJS,
        )
        ..setProperty(
          'onend'.toJS,
          (() {
            if (_recognition != recognition) return;
            _release(recognition);
            onEnd();
          }).toJS,
        )
        ..callMethod<JSAny?>('start'.toJS);
      return true;
    } on Object {
      dispose();
      return false;
    }
  }

  void stop() {
    final recognition = _recognition;
    if (recognition == null) return;
    try {
      recognition.callMethod<JSAny?>('stop'.toJS);
    } on Object {
      dispose();
    }
  }

  void _release(JSObject recognition) {
    if (_recognition != recognition) return;
    _recognition = null;
    recognition
      ..setProperty('onresult'.toJS, null)
      ..setProperty('onerror'.toJS, null)
      ..setProperty('onend'.toJS, null);
  }

  void _abort(JSObject recognition) {
    try {
      recognition.callMethod<JSAny?>('abort'.toJS);
    } on Object {
      // The browser may have already ended the session.
    }
  }

  void dispose() {
    final recognition = _recognition;
    if (recognition == null) return;
    _release(recognition);
    _abort(recognition);
  }
}
