#include <bigint.cpp>
// --- Test du code ---
int main() {
    // 1. Création avec des chaînes pour dépasser SIZE_MAX (64 bits)
    bigint a("100000000000000000000"); // 10^20 (dépasse uint64)
    bigint b("50");

    // 2. Addition
    bigint sum = a + b;
    std::cout << "Addition: ";
    sum.print(); 
    // Attendu: 100000000000000000050

    // 3. Comparaison
    if (a > b) std::cout << "Comparaison: a est plus grand que b" << std::endl;

    // 4. Digitshift Left (<<)
    bigint shift_left = bigint(42) << 3;
    std::cout << "42 << 3: ";
    shift_left.print(); 
    // Attendu: 42000

    // 5. Digitshift Right (>>)
    bigint shift_right = bigint(1337) >> 2;
    std::cout << "1337 >> 2: ";
    shift_right.print(); 
    // Attendu: 13

    return 0;
}