/// Selected on native platforms, where links use url_launcher instead.
void openBrowserPage(Uri uri) {
  throw UnsupportedError('Browser navigation is only available on web.');
}
