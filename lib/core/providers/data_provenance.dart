/// Where the data behind a tile or chart came from.
///
/// Providers must report this explicitly: generated (mock) data must never
/// be indistinguishable from real measurements in the UI.
enum DataSourceKind {
  /// Measured data from Health Connect (including values derived from
  /// real measurements, e.g. resting HR computed from sleep sessions).
  real,

  /// Generated placeholder data shown because no real data was available.
  generated,

  /// No usable data (e.g. all values zero / permission denied without
  /// a generated fallback).
  unavailable,
}

/// A provider result together with the provenance of its [data].
class VitalDataResult<T> {
  final T data;
  final DataSourceKind source;

  const VitalDataResult(this.data, this.source);

  const VitalDataResult.real(T data) : this(data, DataSourceKind.real);

  const VitalDataResult.generated(T data)
    : this(data, DataSourceKind.generated);

  const VitalDataResult.unavailable(T data)
    : this(data, DataSourceKind.unavailable);

  bool get isGenerated => source == DataSourceKind.generated;
}
