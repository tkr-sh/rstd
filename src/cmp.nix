# std::cmp
#
# Ordering is an int: Less = -1, Equal = 0, Greater = 1
self: rec {
    Less = -1;
    Equal = 0;
    Greater = 1;

    # `a |> cmp b`  ==  a.cmp(&b)
    cmp =
        other: x:
        if x < other then
            Less
        else if other < x then
            Greater
        else
            Equal;
    # cmp::min(a, b) / cmp::max(a, b)
    min = a: b: if b < a then b else a;
    max = a: b: if b < a then a else b;
    lt = other: x: x < other;
    le = other: x: x <= other;
    gt = other: x: x > other;
    ge = other: x: x >= other;
    minByKey =
        f: a: b:
        if f b < f a then b else a;
    maxByKey =
        f: a: b:
        if f b < f a then a else b;
    clamp =
        lo: hi: x:
        if x < lo then
            lo
        else if hi < x then
            hi
        else
            x;

    # Ordering methods
    reverse = ord: 0 - ord;
    then_ = other: ord: if ord == Equal then other else ord;
    thenWith = f: ord: if ord == Equal then f null else ord;
    isEq = ord: ord == 0;
    isNe = ord: ord != 0;
    isLt = ord: ord < 0;
    isGt = ord: ord > 0;
    isLe = ord: ord <= 0;
    isGe = ord: ord >= 0;

    # (a, b) natural comparator, handy for sortBy
    compare = a: b: cmp b a;
}
