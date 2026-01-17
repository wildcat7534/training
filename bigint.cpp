#include <iostream>
#include <vector>
#include <string>
#include <algorithm>
#include <iomanip>

class bigint {
private:
    // On stocke les chiffres à l'envers : 123 est stocké [3, 2, 1]
    // Cela facilite la gestion des retenues (carry) qui s'ajoutent à la fin.
    std::vector<int> digits;

    // Fonction utilitaire pour nettoyer les zéros inutiles (ex: 0042 -> 42)
    void remove_leading_zeros() {
        while (digits.size() > 1 && digits.back() == 0) {
            digits.pop_back();
        }
    }

public:
    // --- Constructeurs ---

    // Par défaut : 0
    bigint() {
        digits.push_back(0);
    }

    // Depuis un entier standard
    bigint(unsigned long long n) {
        if (n == 0) digits.push_back(0);
        while (n > 0) {
            digits.push_back(n % 10);
            n /= 10;
        }
    }

    // Depuis une chaîne (ex: "123456789123456789")
    bigint(std::string s) {
        if (s.empty()) { digits.push_back(0); return; }
        for (int i = s.length() - 1; i >= 0; i--) {
            if (isdigit(s[i])) {
                digits.push_back(s[i] - '0');
            }
        }
        remove_leading_zeros();
    }

    // --- Affichage ---
    
    // Pour afficher, on doit lire le vecteur à l'envers (de la fin vers le début)
    void print() const {
        if (digits.empty()) { std::cout << 0; return; }
        for (int i = digits.size() - 1; i >= 0; i--) {
            std::cout << digits[i];
        }
        std::cout << std::endl;
    }

    // --- Comparaisons ---

    bool operator==(const bigint& other) const {
        return digits == other.digits;
    }

    bool operator<(const bigint& other) const {
        if (digits.size() != other.digits.size())
            return digits.size() < other.digits.size();
        
        // Si tailles égales, on compare du plus significatif au moins significatif
        for (int i = digits.size() - 1; i >= 0; i--) {
            if (digits[i] != other.digits[i])
                return digits[i] < other.digits[i];
        }
        return false; // Égaux
    }

    bool operator>(const bigint& other) const {
        return other < *this;
    }

    // --- Addition ---

    bigint operator+(const bigint& other) const {
        bigint result;
        result.digits.clear();

        size_t n1 = digits.size();
        size_t n2 = other.digits.size();
        size_t max_n = std::max(n1, n2);

        int carry = 0; // La retenue
        for (size_t i = 0; i < max_n || carry; ++i) {
            int sum = carry;
            if (i < n1) sum += digits[i];
            if (i < n2) sum += other.digits[i];

            result.digits.push_back(sum % 10); // Le chiffre (ex: 13 -> 3)
            carry = sum / 10;                  // La retenue (ex: 13 -> 1)
        }
        return result;
    }

    // --- Digitshift (Décalage en base 10) ---

    // Décalage à gauche (<<) : Multiplier par 10^shift (ajouter des zéros)
    // Ex: 42 << 3 -> 42000
    bigint operator<<(int shift) const {
        if (shift <= 0) return *this;
        if (digits.size() == 1 && digits[0] == 0) return *this; // 0 << n reste 0

        bigint res = *this;
        // On insère 'shift' zéros au début du vecteur (position des unités)
        res.digits.insert(res.digits.begin(), shift, 0);
        return res;
    }

    // Décalage à droite (>>) : Diviser par 10^shift (enlever des chiffres)
    // Ex: 1337 >> 2 -> 13
    bigint operator>>(int shift) const {
        if (shift <= 0) return *this;
        if (shift >= digits.size()) return bigint(0); // Tout est effacé

        bigint res = *this;
        // On efface les 'shift' premiers éléments (unités, dizaines...)
        res.digits.erase(res.digits.begin(), res.digits.begin() + shift);
        return res;
    }
};

// int getValue() {
//     return(digits);
// }

// std::ostream &operator<<(std::ostream &out, const bigint &num) {
//     out = getValue(num);
//     return(out);
// }