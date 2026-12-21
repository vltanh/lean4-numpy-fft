// Exhaustive length census. No signals are allocated and no durations inferred.
#include <cstdint>
#define POCKETFFT_NO_MULTITHREADING
#include "vendor/pocketfft_hdronly.h"
#include <cstdio>
using namespace std;
using util = pocketfft::detail::util;
int main() {
  constexpr size_t maxn = 10000000;
  vector<uint32_t> P(maxn + 2);
  for (size_t p = 2; p < P.size(); ++p)
    if (!P[p])
      for (size_t m = p; m < P.size(); m += p)
        P[m] = p;
  size_t gate = 0, changeC = 0, changeR = 0, above2 = 0, above5 = 0, near = 0, adj = 0;
  size_t q = 0;
  double blue = 0;
  puts("max_n,square_root_gate_n_ge_50,complex_reversals,real_reversals,complex_gt_2x,complex_gt_"
       "5x,upper_band,upper_band_fast_neighbor");
  for (size_t n = 1, mark = 1000; n <= maxn; ++n) {
    size_t p = P[n];
    if (n >= 50 && p * p <= n) {
      ++gate;
      if (4 * p * p >= n) {
        ++near;
        size_t t = P[n + 1];
        if (t * t > n + 1 &&
            util::cost_guess(n + 1) > 3 * util::cost_guess(util::good_size_cmplx(2 * n + 1)))
          ++adj;
      }
      // Reuse exactly the same smooth size until the next threshold.
      if (q < 2 * n - 1) {
        q = util::good_size_cmplx(2 * n - 1);
        blue = 2 * util::cost_guess(q);
        blue *= 1.5;
      }
      double pack = util::cost_guess(n);
      changeC += (pack > blue);
      changeR += (0.5 * pack > blue);
      above2 += (pack > 2 * blue);
      above5 += (pack > 5 * blue);
    }
    if (n == mark) {
      printf("%zu,%zu,%zu,%zu,%zu,%zu,%zu,%zu\n", n, gate, changeC, changeR, above2, above5, near,
             adj);
      mark *= 10;
    }
  }
}
