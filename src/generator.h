#pragma once

#include <QStringList>

struct Result {
    QStringList values;
    double bits = 0;
    QString error;
    double combinations = 0;
};

Result generate(int length, int groups, int count = 1);
