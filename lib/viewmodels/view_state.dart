/// Status tampilan yang dikelola ViewModel dan dibaca oleh View.
enum ViewState {
  /// Sedang memuat data.
  loading,

  /// Data berhasil dimuat dan tidak kosong.
  success,

  /// Data berhasil dimuat tetapi tidak ada isinya.
  empty,

  /// Terjadi kesalahan, lihat `errorMessage` pada ViewModel.
  error,
}
