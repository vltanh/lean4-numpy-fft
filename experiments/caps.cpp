// Compares score decisions at the certified cutoffs, at every eligible length.
#include <cstdint>
#define POCKETFFT_NO_MULTITHREADING
#include "vendor/pocketfft_hdronly.h"
#include <cstdio>
#include <stdexcept>
#include <vector>
using util = pocketfft::detail::util;

int main() {
  constexpr size_t maxn = 10000000;
  std::vector<uint32_t> P(maxn + 1);
  for (size_t p = 2; p <= maxn; ++p)
    if (!P[p])
      for (size_t j = p; j <= maxn; j += p)
        P[j] = p;
  size_t m = 0, base = 0, c = 0, r = 0;
  double blue = 0;
  puts("max_n,skipped_11,skipped_61,skipped_149,disagreements");
  for (size_t n = 1, mark = 1000; n <= maxn; ++n) {
    if (P[n] <= 149) {
      if (m < 2 * n - 1) {
        m = util::good_size_cmplx(2 * n - 1);
        blue = 2 * util::cost_guess(m);
        blue *= 1.5;
      }
      double pack = util::cost_guess(n);
      // For each cutoff, a skipped decision has to be mixed radix.
      base += (n < 50 || P[n] <= 11);
      c += (P[n] <= 61);
      ++r;
      if ((P[n] <= 61 && pack > blue) || 0.5 * pack > blue)
        throw std::runtime_error("cap changes a score comparison");
    }
    if (n == mark) {
      printf("%zu,%zu,%zu,%zu,0\n", n, base, c, r);
      mark *= 10;
    }
  }
}
