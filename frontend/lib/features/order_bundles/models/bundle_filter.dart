/// What the bundles list can be narrowed to. The server answers each; the app only names them.
enum BundleFilter {
  /// An order still to deliver. Where the list starts: a finished bundle is history.
  open('open', 'المفتوحة'),
  notReady('not_ready', 'غير جاهزة'),
  ready('ready', 'جاهزة'),

  /// Everything, including empty, fully cancelled and completed bundles.
  all(null, 'الكل');

  const BundleFilter(this.wire, this.label);

  /// The `state` the endpoint reads; null leaves the parameter out.
  final String? wire;

  final String label;
}
