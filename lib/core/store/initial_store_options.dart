/// Bootstrap only, called inside createFirstManager's guarded transaction.
/// Starts accounts at zero: no fictional financial or stock movements.
class InitialStoreOptions {
  final String unitName, dimension, walletName;
  const InitialStoreOptions({this.unitName = '', this.dimension = 'count', this.walletName = ''});
  static const dimensions = ['count', 'mass', 'volume', 'length'];

  void validate() {
    if (unitName.trim().length > 60 || walletName.trim().length > 100 ||
        !dimensions.contains(dimension)) {
      throw ArgumentError('تحقق من اسم الوحدة والمحفظة ونوع الوحدة');
    }
  }

}
