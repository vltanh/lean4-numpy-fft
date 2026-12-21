// Uninstrumented, single transform, including first-use plan construction.
#include <cstdint>
#define POCKETFFT_NO_MULTITHREADING
#include "vendor/pocketfft_hdronly.h"
#undef POCKETFFT_HDRONLY_H
#define pocketfft alternative
#include "repaired.h"
#undef pocketfft
#include <chrono>
#include <cstdio>
#include <random>
namespace B = pocketfft::detail;
namespace F = alternative::detail;
using namespace std;
volatile double bench_sink;
template <class Plan, class Value> double bench(const vector<Value> &x) {
  auto a = x;
  auto start = chrono::steady_clock::now();
  {
    Plan plan(a.size());
    plan.exec(a.data(), 1., true);
  }
  auto end = chrono::steady_clock::now();
  if constexpr (is_same_v<Value, double>)
    bench_sink = a[0];
  else
    bench_sink = a[0].r;
  return chrono::duration<double, milli>(end - start).count();
}
int main() {
  puts("n,rep,complex_original_ms,complex_patch_ms,real_original_ms,real_patch_ms");
  mt19937_64 g(20261220);
  uniform_real_distribution<double> pick(-1, 1);
  for (size_t n : {10201, 66049, 99999, 100000, 259081, 1018081, 2073599}) {
    vector<double> a(n);
    vector<B::cmplx<double>> b(n);
    vector<F::cmplx<double>> c(n);
    for (size_t i = 0; i < n; ++i) {
      a[i] = b[i].r = c[i].r = pick(g);
      b[i].i = c[i].i = pick(g);
    }
    for (int i = 0; i <= 5; ++i) {
      double t[4];
      int perm[] = {0, 1, 2, 3};
      shuffle(perm, perm + 4, g);
      for (int j : perm)
        switch (j) {
        case 0:
          t[0] = bench<B::pocketfft_c<double>>(b);
          break;
        case 1:
          t[1] = bench<F::pocketfft_c<double>>(c);
          break;
        case 2:
          t[2] = bench<B::pocketfft_r<double>>(a);
          break;
        default:
          t[3] = bench<F::pocketfft_r<double>>(a);
        }
      if (i)
        printf("%zu,%d,%.6f,%.6f,%.6f,%.6f\n", n, i, t[0], t[1], t[2], t[3]);
    }
    fflush(stdout);
  }
}
