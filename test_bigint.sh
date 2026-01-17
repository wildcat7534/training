#!/usr/bin/env bash
# Test script for bigint class
# This script runs tests and outputs results in [OK] / [KO] format.

set -u  # Keep undefined variable checks

STD="-std=gnu++98"
CXX="${CXX:-g++}"

# Test C++98 and C++11 compatibility
echo "=== Testing C++98 and C++11 Compatibility ==="
for standard in "-std=gnu++98" "-std=gnu++11"; do
    echo "Compiling with $standard..."
    if $CXX $standard -c bigint.cpp -o /tmp/test_bigint_c98c11.o 2>/dev/null; then
        echo -e "\033[0;32m[OK]\033[0m Compiles with $standard"
    else
        echo -e "\033[0;31m[KO]\033[0m Does NOT compile with $standard"
    fi
done
rm -f /tmp/test_bigint_c98c11.o
echo ""

TMP_DIR="$(mktemp -d)"
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

OUT="$TMP_DIR/bigint_test"
TMP_MAIN="$TMP_DIR/__temp_main_bigint.cpp"
EXPECTED_OUT="$TMP_DIR/__expected_out.txt"
ACTUAL_OUT="$TMP_DIR/__actual_out.txt"

# Add color codes for output
RED="\033[0;31m"
GREEN="\033[0;32m"
NC="\033[0m" # No Color

# Ensure required files exist
if [[ ! -f "bigint.hpp" || ! -f "bigint.cpp" ]]; then
  echo "Error: bigint.hpp or bigint.cpp not found in current directory."
  exit 1
fi

# Get current directory for compilation message
PWD_DIR="${PWD}"

# Write the test main program
cat > "$TMP_MAIN" <<'MAIN'
#include <iostream>
#include "bigint.hpp"

int main() {
    // Constructor tests
    std::cout << "=== Constructor tests ===\n";
    bigint a;
    bigint b(42);
    bigint c(1337);
    bigint d("999999999999999999999");
    std::cout << "a = " << a << "\n";
    std::cout << "b = " << b << "\n";
    std::cout << "c = " << c << "\n";
    std::cout << "d = " << d << "\n";

    // Copy constructor
    bigint e(b);
    std::cout << "e (copy of b) = " << e << "\n";

    // Addition tests
    std::cout << "=== Addition tests ===\n";
    bigint sum1 = bigint(10) + bigint(5);
    std::cout << "10 + 5 = " << sum1 << "\n";
    
    bigint sum2 = bigint(999) + bigint(1);
    std::cout << "999 + 1 = " << sum2 << "\n";
    
    bigint sum3 = bigint("999999999999") + bigint("1");
    std::cout << "999999999999 + 1 = " << sum3 << "\n";
    
    bigint sum4 = bigint("12345") + bigint("67890");
    std::cout << "12345 + 67890 = " << sum4 << "\n";
    
    // Carry tests - critical for catching carry bugs
    bigint sum5 = bigint(9) + bigint(9);
    std::cout << "9 + 9 = " << sum5 << "\n";
    
    bigint sum6 = bigint(99) + bigint(99);
    std::cout << "99 + 99 = " << sum6 << "\n";
    
    bigint sum7 = bigint("999999999") + bigint("999999999");
    std::cout << "999999999 + 999999999 = " << sum7 << "\n";
    
    bigint sum8 = bigint("555") + bigint("555");
    std::cout << "555 + 555 = " << sum8 << "\n";

    // Compound addition
    std::cout << "=== Compound addition ===\n";
    bigint x(100);
    x += bigint(50);
    std::cout << "100 += 50 -> " << x << "\n";
    x += bigint(25);
    std::cout << "150 += 25 -> " << x << "\n";

    // Increment tests
    std::cout << "=== Increment tests ===\n";
    bigint inc(42);
    std::cout << "Original: " << inc << "\n";
    bigint inc_post = inc++;
    std::cout << "After post-increment (inc++): " << inc << " and returned: " << inc_post << "\n";
    bigint inc_pre = ++inc;
    std::cout << "After pre-increment (++inc): " << inc << " and returned: " << inc_pre << "\n";

    // Digit shift left (multiplication by 10^n)
    std::cout << "=== Digit shift left (<<) ===\n";
    bigint shift1 = bigint(42) << 1;
    std::cout << "42 << 1 = " << shift1 << "\n";
    
    bigint shift2 = bigint(42) << 3;
    std::cout << "42 << 3 = " << shift2 << "\n";
    
    bigint shift3 = bigint(1337) << 2;
    std::cout << "1337 << 2 = " << shift3 << "\n";
    
    bigint shift4 = bigint(1) << 10;
    std::cout << "1 << 10 = " << shift4 << "\n";

    // Digit shift left compound
    std::cout << "=== Digit shift left compound (<<=) ===\n";
    bigint y(7);
    y <<= 2;
    std::cout << "7 <<= 2 -> " << y << "\n";
    y <<= 1;
    std::cout << "700 <<= 1 -> " << y << "\n";

    // Digit shift right (integer division by 10^n)
    std::cout << "=== Digit shift right (>>) ===\n";
    bigint shift5 = bigint(1337) >> 2;
    std::cout << "1337 >> 2 = " << shift5 << "\n";
    
    bigint shift6 = bigint(42000) >> 3;
    std::cout << "42000 >> 3 = " << shift6 << "\n";
    
    bigint shift7 = bigint(123456) >> 2;
    std::cout << "123456 >> 2 = " << shift7 << "\n";
    
    bigint shift8 = bigint(9) >> 1;
    std::cout << "9 >> 1 = " << shift8 << "\n";

    // Digit shift right compound
    std::cout << "=== Digit shift right compound (>>=) ===\n";
    bigint z(5000);
    z >>= 1;
    std::cout << "5000 >>= 1 -> " << z << "\n";
    z >>= 2;
    std::cout << "500 >>= 2 -> " << z << "\n";

    // Comparison tests
    std::cout << "=== Comparison tests ===\n";
    bigint cmp1(42);
    bigint cmp2(100);
    bigint cmp3(42);
    
    std::cout << "42 < 100: " << (cmp1 < cmp2 ? "true" : "false") << "\n";
    std::cout << "100 > 42: " << (cmp2 > cmp1 ? "true" : "false") << "\n";
    std::cout << "42 == 42: " << (cmp1 == cmp3 ? "true" : "false") << "\n";
    std::cout << "42 != 100: " << (cmp1 != cmp2 ? "true" : "false") << "\n";
    std::cout << "42 <= 42: " << (cmp1 <= cmp3 ? "true" : "false") << "\n";
    std::cout << "100 >= 42: " << (cmp2 >= cmp1 ? "true" : "false") << "\n";
    
    // Additional comparison tests - critical for catching comparison bugs
    bigint cmp4(123);
    bigint cmp5(456);
    std::cout << "123 < 456: " << (cmp4 < cmp5 ? "true" : "false") << "\n";
    std::cout << "456 > 123: " << (cmp5 > cmp4 ? "true" : "false") << "\n";
    std::cout << "456 >= 456: " << (cmp5 >= cmp5 ? "true" : "false") << "\n";
    
    bigint cmp6(100);
    bigint cmp7(200);
    bigint cmp8(300);
    std::cout << "100 < 200: " << (cmp6 < cmp7 ? "true" : "false") << "\n";
    std::cout << "200 < 300: " << (cmp7 < cmp8 ? "true" : "false") << "\n";
    std::cout << "100 < 300: " << (cmp6 < cmp8 ? "true" : "false") << "\n";
    std::cout << "300 > 200: " << (cmp8 > cmp7 ? "true" : "false") << "\n";
    std::cout << "300 > 100: " << (cmp8 > cmp6 ? "true" : "false") << "\n";

    // Comparison with large numbers
    std::cout << "=== Comparison with large numbers ===\n";
    bigint large1("999999999999");
    bigint large2("1000000000000");
    std::cout << "999999999999 < 1000000000000: " << (large1 < large2 ? "true" : "false") << "\n";
    std::cout << "1000000000000 > 999999999999: " << (large2 > large1 ? "true" : "false") << "\n";

    // No leading zeros test
    std::cout << "=== No leading zeros test ===\n";
    bigint nolead = bigint("00042");
    std::cout << "00042 printed as: " << nolead << "\n";

    // Edge cases
    std::cout << "=== Edge cases ===\n";
    bigint zero(0);
    bigint zero2(0);
    std::cout << "0 == 0: " << (zero == zero2 ? "true" : "false") << "\n";
    std::cout << "0 + 42 = " << (zero + bigint(42)) << "\n";
    std::cout << "0 << 5 = " << (zero << 5) << "\n";

    return 0;
}
MAIN

# Copy necessary files to temp directory
cp bigint.hpp bigint.cpp "$TMP_DIR/"

# Compile the test program
cd "$TMP_DIR"
if ! $CXX $STD -o "$OUT" "$TMP_MAIN" bigint.cpp 2>&1; then
  echo -e "${RED}[KO]${NC} Compilation failed"
  exit 1
fi

echo -e "${GREEN}[OK]${NC} Compilation"

# Generate expected output
cat > "$EXPECTED_OUT" <<'EXP'
=== Constructor tests ===
a = 0
b = 42
c = 1337
d = 999999999999999999999
e (copy of b) = 42

=== Addition tests ===
10 + 5 = 15
999 + 1 = 1000
999999999999 + 1 = 1000000000000
12345 + 67890 = 80235
9 + 9 = 18
99 + 99 = 198
999999999 + 999999999 = 1999999998
555 + 555 = 1110

=== Compound addition ===
100 += 50 -> 150
150 += 25 -> 175

=== Increment tests ===
Original: 42
After post-increment (inc++): 43 and returned: 42
After pre-increment (++inc): 44 and returned: 44

=== Digit shift left (<<) ===
42 << 1 = 420
42 << 3 = 42000
1337 << 2 = 133700
1 << 10 = 10000000000

=== Digit shift left compound (<<=) ===
7 <<= 2 -> 700
700 <<= 1 -> 7000

=== Digit shift right (>>) ===
1337 >> 2 = 13
42000 >> 3 = 42
123456 >> 2 = 1234
9 >> 1 = 0

=== Digit shift right compound (>>=) ===
5000 >>= 1 -> 500
500 >>= 2 -> 5

=== Comparison tests ===
42 < 100: true
100 > 42: true
42 == 42: true
42 != 100: true
42 <= 42: true
100 >= 42: true
123 < 456: true
456 > 123: true
456 >= 456: true
100 < 200: true
200 < 300: true
100 < 300: true
300 > 200: true
300 > 100: true

=== Comparison with large numbers ===
999999999999 < 1000000000000: true
1000000000000 > 999999999999: true

=== No leading zeros test ===
00042 printed as: 42

=== Edge cases ===
0 == 0: true
0 + 42 = 42
0 << 5 = 0
EXP

# Run the program
"$OUT" > "$ACTUAL_OUT"

# Compare sections
check_section() {
  local header="$1"
  local expected="$2"
  local actual="$3"

  # Extract the relevant section from the expected and actual outputs
  local expected_section=$(awk -v h="$header" '$0 == h {print; in_section=1; next} /^=== .* ===$/ && in_section {exit} in_section {print}' "$expected")
  local actual_section=$(awk -v h="$header" '$0 == h {print; in_section=1; next} /^=== .* ===$/ && in_section {exit} in_section {print}' "$actual")

  # Compare the extracted sections
  if [[ "$expected_section" == "$actual_section" ]]; then
    echo -e "${GREEN}[OK]${NC} ${header#=== }"
    return 0
  else
    echo -e "${RED}[KO]${NC} ${header#=== }"
    echo "Expected:" >&2
    echo "$expected_section" >&2
    echo "Actual:" >&2
    echo "$actual_section" >&2
    return 1
  fi
}

# Headers to check
headers=(
  "=== Constructor tests ==="
  "=== Addition tests ==="
  "=== Compound addition ==="
  "=== Increment tests ==="
  "=== Digit shift left (<<) ==="
  "=== Digit shift left compound (<<=) ==="
  "=== Digit shift right (>>) ==="
  "=== Digit shift right compound (>>=) ==="
  "=== Comparison tests ==="
  "=== Comparison with large numbers ==="
  "=== No leading zeros test ==="
  "=== Edge cases ==="
)

# Initialize counters
total=${#headers[@]}
passed=0

for header in "${headers[@]}"; do
  if check_section "$header" "$EXPECTED_OUT" "$ACTUAL_OUT"; then
    ((passed++))
  fi
done

echo ""

# Final summary
if [[ $passed -eq $total ]]; then
  echo -e "${GREEN}DONE! All tests passed! ✅${NC}"
else
  echo -e "${RED}DONE! $passed/$total tests passed.${NC}"
fi