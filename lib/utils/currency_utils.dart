/// The app is UK-only, so every amount is shown in pounds.
const String kGbp = '£';

final RegExp _usd = RegExp(r'USD\s?');

/// Server money text sometimes comes with "$" or "USD" (e.g. "$1,200").
/// Converts it to "£" so the UI always shows pounds.
String toGbp(String text) => text.replaceAll(_usd, kGbp).replaceAll(r'$', kGbp);

/// Nullable variant of [toGbp].
String? toGbpOrNull(String? text) => text == null ? null : toGbp(text);
