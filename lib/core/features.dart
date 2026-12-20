/// Switches for parts of the app that are built but not shipped yet.
class Features {
  /// Trainer marketplace (find a trainer, work as a trainer). Hidden in the
  /// first store version: it has reviews and photos from users, which need
  /// report and block tools, and there is no payment yet.
  static bool trainers = false;
}
