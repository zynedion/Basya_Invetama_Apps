import 'dart:js_interop';

@JS('window.open')
external JSObject? _openWindow(
  JSString url,
  JSString target,
  JSString features,
);

/// Request a new browser tab directly during the user's click.
void openBrowserPage(Uri uri) {
  // With noopener, a null return value does not mean navigation failed.
  _openWindow(uri.toString().toJS, '_blank'.toJS, 'noopener,noreferrer'.toJS);
}
