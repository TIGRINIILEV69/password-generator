#include "generator.h"

#include <array>
#include <cmath>
#include <random>
#include <stdexcept>
#include <vector>

#ifdef Q_OS_WIN
#include <qt_windows.h>
#include <bcrypt.h>
#else
#include <unistd.h>
#endif

namespace {

// A short-lived buffer per generation request, with no deterministic fallback.
class SystemRandom {
public:
    using result_type = uint32_t;
    static constexpr result_type min() { return 0; }
    static constexpr result_type max() { return UINT32_MAX; }

    result_type operator()() {
        if (!remaining) {
#ifdef Q_OS_WIN
            const auto status = BCryptGenRandom(nullptr, reinterpret_cast<PUCHAR>(buffer.data()),
                                                sizeof(buffer), BCRYPT_USE_SYSTEM_PREFERRED_RNG);
#else
            const auto status = getentropy(buffer.data(), sizeof(buffer));
#endif
            if (status != 0)
                throw std::runtime_error("System randomness is unavailable. Try again.");
            remaining = buffer.size();
        }
        return buffer[--remaining];
    }

    int index(int size) {
        return std::uniform_int_distribution<int>(0, size - 1)(*this);
    }

private:
    std::array<result_type, 64> buffer;
    size_t remaining = 0;
};

Result passwords(int length, int enabled, int count, SystemRandom &rng) {
    if (count < 1 || count > 50)
        return {{}, 0, "Choose 1 to 50 passwords."};
    if (length < 4 || length > 128)
        return {{}, 0, "Choose a length from 4 to 128."};

    const QStringList alphabets = {
        "ABCDEFGHIJKLMNOPQRSTUVWXYZ", "abcdefghijklmnopqrstuvwxyz",
        "0123456789", R"(!"#$%&'()*+,-./:;<=>?@[\]^_`{|}~)"
    };
    QStringList groups;
    for (int i = 0; i < alphabets.size(); ++i)
        if (enabled & (1 << i))
            groups << alphabets[i];
    if (groups.isEmpty())
        return {{}, 0, "Allow at least one group of characters."};

    // ways[n][mask] counts valid suffixes of length n that still need
    // every group in mask. Weighting each choice by its completions avoids
    // bias from assigning mandatory characters to particular positions.
    using Row = std::array<double, 16>;
    std::vector<Row> ways(length + 1, Row{});
    ways[0][0] = 1;
    const int required = (1 << groups.size()) - 1;
    for (int n = 1; n <= length; ++n)
        for (int mask = 0; mask <= required; ++mask)
            for (int g = 0; g < groups.size(); ++g)
                ways[n][mask] += groups[g].size() * ways[n - 1][mask & ~(1 << g)];

    Result result;
    result.combinations = ways[length][required];
    result.bits = std::log2(result.combinations);
    for (int i = 0; i < count; ++i) {
        int mask = required;
        QString value;
        for (int n = length; n > 0; --n) {
            std::array<double, 4> weights{};
            std::array<int, 4> eligible{};
            int choices = 0;
            for (int g = 0; g < groups.size(); ++g) {
                double completions = ways[n - 1][mask & ~(1 << g)];
                if (completions > 0) {
                    eligible[choices] = g;
                    weights[choices++] = groups[g].size() * completions;
                }
            }
            std::discrete_distribution<int> pick(weights.begin(), weights.begin() + choices);
            const int g = eligible[pick(rng)];
            mask &= ~(1 << g);
            value += groups[g].at(rng.index(groups[g].size()));
        }
        result.values << value;
    }
    return result;
}

} // namespace

Result generate(int length, int groups, int count) {
    SystemRandom rng;
    try {
        return passwords(length, groups, count, rng);
    } catch (const std::runtime_error &error) {
        return {{}, 0, QString::fromUtf8(error.what())};
    }
}
