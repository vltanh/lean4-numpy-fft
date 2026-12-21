// Only check numerical differences and counts. Never time the instrumented build.
#include <cstdio>
#include <cmath>
#include <algorithm>
#include <random>
#include <vector>
#include <stdexcept>
#include <cstdint>
#define POCKETFFT_NO_MULTITHREADING
#include "base_fft.h"
#undef POCKETFFT_HDRONLY_H
#include "fixed_fft.h"
using std::size_t;
namespace B = base_fft::detail;
namespace F = fixed_fft::detail;
using U = unsigned long long;

U predicted(size_t n, bool real, bool blue) {
  if (blue)
    return 0;
  U a = 0;
  size_t m = n;
  for (size_t p = 2; p <= m; ++p)
    while (m % p == 0) {
      if (p > (real ? 5u : 11u))
        a += U(n / p) * (p - 1) * (p - 1) / (real ? 2 : 1);
      m /= p;
    }
  return a;
}
double maxerr = 0;
size_t tests = 0, changed = 0;
void finish(size_t n, bool real, bool forward, double err, double norm) {
  auto x = base_fft::products, y = fixed_fft::products;
  bool b = base_fft::blue, f = fixed_fft::blue;
  if (x != predicted(n, real, b) || y != predicted(n, real, f))
    throw std::runtime_error("count");
  double e = std::sqrt(err / norm);
  if (!(e < 1e-10))
    throw std::runtime_error("disagreement");
  maxerr = std::max(maxerr, e);
  ++tests;
  changed += (b != f);
  if (n > 1024 && forward)
    std::printf("%zu,%s,%s,%s,%llu,%llu,%.5g\n", n, real ? "real" : "complex", b ? "blue" : "pack",
                f ? "blue" : "pack", x, y, e);
}
void test(size_t n, bool forward) {
  std::mt19937_64 g(n);
  std::uniform_real_distribution<double> pick(-1, 1);
  {
    std::vector<B::cmplx<double>> a(n);
    std::vector<F::cmplx<double>> b(n);
    for (size_t i = 0; i < n; ++i) {
      a[i].r = b[i].r = pick(g);
      a[i].i = b[i].i = pick(g);
    }
    B::pocketfft_c<double> base(n);
    F::pocketfft_c<double> fixed(n);
    base_fft::products = fixed_fft::products = 0;
    base.exec(a.data(), 1., forward);
    fixed.exec(b.data(), 1., forward);
    double e = 0, d = 0;
    for (size_t i = 0; i < n; ++i) {
      double u = a[i].r - b[i].r, v = a[i].i - b[i].i;
      e += u * u + v * v;
      d += a[i].r * a[i].r + a[i].i * a[i].i;
    }
    finish(n, false, forward, e, d);
  }
  {
    std::vector<double> a(n), b(n);
    for (size_t i = 0; i < n; ++i)
      a[i] = b[i] = pick(g);
    B::pocketfft_r<double> base(n);
    F::pocketfft_r<double> fixed(n);
    base_fft::products = fixed_fft::products = 0;
    base.exec(a.data(), 1., forward);
    fixed.exec(b.data(), 1., forward);
    double e = 0, d = 0;
    for (size_t i = 0; i < n; ++i) {
      double u = a[i] - b[i];
      e += u * u;
      d += a[i] * a[i];
    }
    finish(n, true, forward, e, d);
  }
}
int main() {
  std::puts("n,type,original,repaired,original_core_products,repaired_core_products,relative_l2");
  for (size_t n = 1; n <= 1024; ++n)
    for (bool fwd : {true, false})
      test(n, fwd);
  for (size_t n : {2197, 10201, 16129, 65536, 66049, 99999, 100000, 259081, 1018081, 2073599})
    for (bool fwd : {true, false})
      test(n, fwd);
  std::printf("# %zu comparisons, %zu changed plans, max relative L2 %.6g\n", tests, changed,
              maxerr);
}
