// Counts binary scalar operations by template instantiation.
// Unary signs, integer indices and planning are excluded.
#include <cstdint>
#define POCKETFFT_NO_MULTITHREADING
#include "vendor/pocketfft_hdronly.h"
#include <cstdio>
#include <stdexcept>
#include <vector>
namespace D = pocketfft::detail;
using U = std::uint64_t;
struct Slot {
  double unused;
  static inline U adds = 0, products = 0;
  Slot() = default;
  Slot(double x) : unused(x) {}
  friend Slot operator+(Slot, Slot) {
    ++adds;
    return 0.;
  }
  friend Slot operator-(Slot, Slot) {
    ++adds;
    return 0.;
  }
  friend Slot operator*(Slot, Slot) {
    ++products;
    return 0.;
  }
  Slot operator-() const { return 0.; }
  Slot &operator+=(Slot) {
    ++adds;
    return *this;
  }
  Slot &operator-=(Slot) {
    ++adds;
    return *this;
  }
  Slot &operator*=(Slot) {
    ++products;
    return *this;
  }
  static void clear() { adds = products = 0; }
  static U total() { return adds + products; }
};
bool prime(U n) {
  if (n < 2)
    return false;
  for (U i = 2; i * i <= n; ++i)
    if (n % i == 0)
      return false;
  return true;
}
int main() {
  puts("p,n,c_forward,c_backward,r_forward,r_backward");
  for (U p = 13; p <= 1009; ++p) {
    if (!prime(p) || (p > 199 && p != 257 && p != 509 && p != 1009))
      continue;
    U n = p * p;
    if (D::util::largest_prime_factor(n) != p)
      throw std::logic_error("factor");
    D::pocketfft_c<double> C(n);
    D::pocketfft_r<double> R(n);
    std::vector<D::cmplx<Slot>> a(n, D::cmplx<Slot>(1., 0.));
    std::vector<Slot> b(n, 1.);
    U results[4];
    int i = 0;
    for (bool f : {true, false}) {
      Slot::clear();
      C.exec(a.data(), 1., f);
      results[i++] = Slot::total();
    }
    for (bool f : {true, false}) {
      Slot::clear();
      R.exec(b.data(), 1., f);
      results[i++] = Slot::total();
    }
    U c = 4 * p * n + 6 * n - 16 * p + 6, r = 2 * p * n + 2 * n - 8 * p + 4;
    printf("%zu,%zu,%zu,%zu,%zu,%zu\n", size_t(p), size_t(n), size_t(results[0]),
           size_t(results[1]), size_t(results[2]), size_t(results[3]));
    if (results[0] != c || results[1] != c || results[2] != r || results[3] != r + n - 1)
      throw std::logic_error("unexpected count");
  }
}
