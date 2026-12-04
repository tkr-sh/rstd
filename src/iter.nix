# std::iter
#
# Iterator / slice / Vec methods on Nix lists.
#
# Convention: the receiver is the LAST argument, so `v.windows(2)` == `v |> windows 2`.
# Tuples are 2-element lists: [a b].
self:
let
    B = builtins;
    inherit (self.option) Some None;
    inherit (self.result) Ok Err;
    inherit (self.cmp) Less Equal;
    inherit (self.core) panic kind;

    len = B.length;
    # O(1) membership: `keySet xs ? ${builtins.toJSON x}`
    keySet =
        xs:
        B.listToAttrs (
            B.map (x: {
                name = B.toJSON x;
                value = true;
            }) xs
        );
    at = B.elemAt;
    minInt = a: b: if b < a then b else a;
    maxInt = a: b: if b < a then a else b;

    # Anything iterable -> list (Option, Result, HashSet, HashMap, string chars)
    toList =
        x:
        let
            k = kind x;
        in
        if k == "list" then
            x
        else if k == "Option" || k == "Result" then
            (if (x.isSome or x.isOk) then [ x.value ] else [ ])
        else if k == "set" then
            self.attrs.iter x
        else if k == "string" then
            self.str.chars x
        else
            panic "`${k}` is not an iterator";

    range = a: b: if b <= a then [ ] else B.genList (i: a + i) (b - a);

    sublist =
        start: n: xs:
        let
            l = len xs;
            s = maxInt 0 (minInt start l);
            c = minInt n (l - s);
        in
        if c <= 0 then [ ] else B.genList (i: at xs (s + i)) c;

    take = n: xs: sublist 0 n xs;
    skip = n: xs: sublist n (len xs) xs;

    indicesWhere = p: xs: B.filter (i: p (at xs i)) (range 0 (len xs));

    position =
        p: xs:
        let
            l = len xs;
            # short-circuiting search without deep recursion
            found = B.genericClosure {
                startSet = [ { key = 0; } ];
                operator = s: if s.key < l && !(p (at xs s.key)) then [ { key = s.key + 1; } ] else [ ];
            };
            i = (B.elemAt found (len found - 1)).key;
        in
        if i < l then Some i else None;

    rposition =
        p: xs:
        let
            r = position p (rev xs);
        in
        if r.isSome then Some (len xs - 1 - r.value) else None;

    rev =
        xs:
        let
            l = len xs;
        in
        B.genList (i: at xs (l - 1 - i)) l;

    find =
        p: xs:
        let
            r = position p xs;
        in
        if r.isSome then Some (at xs r.value) else None;

    filterMap =
        f: xs:
        B.concatMap (
            x:
            let
                o = f x;
            in
            if o.isSome then [ o.value ] else [ ]
        ) xs;

    reduce = f: xs: if xs == [ ] then None else Some (B.foldl' f (B.head xs) (B.tail xs));

    # decorate-sort-undecorate (= sortByCachedKey)
    sortByKey =
        f: xs:
        B.map (p: p.v) (
            B.sort (a: b: a.k < b.k) (
                B.map (v: {
                    k = f v;
                    inherit v;
                }) xs
            )
        );

    sortBy = c: xs: B.sort (a: b: c a b == Less) xs;

    minBy = c: xs: reduce (a: b: if c b a == Less then b else a) xs;
    maxBy = c: xs: reduce (a: b: if c b a == Less then a else b) xs;
    minByKey =
        f: xs:
        let
            r = reduce (a: b: if b.k < a.k then b else a) (
                B.map (v: {
                    k = f v;
                    inherit v;
                }) xs
            );
        in
        if r.isSome then Some r.value.v else None;
    maxByKey =
        f: xs:
        let
            r = reduce (a: b: if b.k < a.k then a else b) (
                B.map (v: {
                    k = f v;
                    inherit v;
                }) xs
            );
        in
        if r.isSome then Some r.value.v else None;

    takeWhile =
        p: xs:
        let
            i = position (x: !p x) xs;
        in
        if i.isSome then take i.value xs else xs;
    skipWhile =
        p: xs:
        let
            i = position (x: !p x) xs;
        in
        if i.isSome then skip i.value xs else [ ];

    startsWith = prefix: xs: take (len prefix) xs == prefix;
    endsWith = suffix: xs: len suffix <= len xs && skip (len xs - len suffix) xs == suffix;

    chunkBy =
        f: xs:
        let
            l = len xs;
            starts = B.filter (i: i == 0 || !(f (at xs (i - 1)) (at xs i))) (range 0 l);
            ns = len starts;
        in
        B.genList (
            j:
            let
                s = at starts j;
                e = if j + 1 < ns then at starts (j + 1) else l;
            in
            sublist s (e - s) xs
        ) ns;

    splitBy =
        p: xs:
        let
            l = len xs;
            seps = indicesWhere p xs;
            bounds = [ (-1) ] ++ seps ++ [ l ];
        in
        B.genList (
            j:
            let
                s = at bounds j + 1;
                e = at bounds (j + 1);
            in
            sublist s (e - s) xs
        ) (len bounds - 1);

    binarySearchBy =
        c: xs:
        let
            go =
                lo: hi:
                if lo >= hi then
                    Err lo
                else
                    let
                        mid = (lo + hi) / 2;
                        o = c (at xs mid);
                    in
                    if o == Equal then
                        Ok mid
                    else if o == Less then
                        go (mid + 1) hi
                    else
                        go lo mid;
        in
        go 0 (len xs);
in
rec {
    inherit
        toList
        range
        sublist
        take
        skip
        position
        rposition
        rev
        find
        filterMap
        reduce
        sortBy
        sortByKey
        minBy
        maxBy
        minByKey
        maxByKey
        takeWhile
        skipWhile
        startsWith
        endsWith
        chunkBy
        binarySearchBy
        splitBy
        indicesWhere
        ;

    # --- constructors ---------------------------------------------------------
    new = [ ];
    from = toList;
    rangeInclusive = a: b: range a (b + 1);
    # (a..b).stepBy(n)
    rangeStep =
        a: b: n:
        if n <= 0 then
            panic "step must be positive"
        else
            B.genList (i: a + i * n) (maxInt 0 ((b - a + n - 1) / n));
    repeatN = x: n: B.genList (_: x) n;
    fromFn = n: f: B.genList f n;
    # Ruby's Integer#times: call f with 0..n-1 and collect the results.
    times = f: n: if n <= 0 then [ ] else B.genList f n;
    # iter::successors(first, f) where f returns Option; stops at None.
    successors =
        first: f:
        if !first.isSome then
            [ ]
        else
            B.map (s: s.v) (
                B.genericClosure {
                    startSet = [
                        {
                            key = 0;
                            v = first.value;
                        }
                    ];
                    operator =
                        s:
                        let
                            n = f s.v;
                        in
                        if n.isSome then
                            [
                                {
                                    key = s.key + 1;
                                    v = n.value;
                                }
                            ]
                        else
                            [ ];
                }
            );

    # --- slice basics ---------------------------------------------------------
    inherit len;
    isEmpty = xs: xs == [ ];
    firstOpt = xs: if xs == [ ] then None else Some (B.head xs);
    lastOpt = xs: if xs == [ ] then None else Some (at xs (len xs - 1));
    first = xs: if xs == [ ] then panic "first: empty list" else B.head xs;
    last = xs: if xs == [ ] then panic "last: empty list" else at xs (len xs - 1);
    get = i: xs: if i >= 0 && i < len xs then Some (at xs i) else None;
    nth = get;
    # &v[a..b]
    slice =
        a: b: xs:
        sublist a (b - a) xs;
    index =
        i: xs:
        if i >= 0 && i < len xs then
            at xs i
        else
            panic "index out of bounds: the len is ${toString (len xs)} but the index is ${toString i}";
    contains = x: xs: B.elem x xs;
    splitAt = i: xs: [
        (take i xs)
        (skip i xs)
    ];
    splitFirst =
        xs:
        if xs == [ ] then
            None
        else
            Some [
                (B.head xs)
                (B.tail xs)
            ];
    splitLast =
        xs:
        if xs == [ ] then
            None
        else
            Some [
                (at xs (len xs - 1))
                (take (len xs - 1) xs)
            ];
    split = splitBy;
    concat =
        xs: if xs != [ ] && B.isString (B.head xs) then B.concatStringsSep "" xs else B.concatLists xs;
    join =
        sep: xs:
        if xs == [ ] then
            (if B.isString sep then "" else [ ])
        else if B.isString (B.head xs) then
            B.concatStringsSep sep xs
        else
            B.concatLists (B.genList (i: if i == 0 then at xs 0 else sep ++ at xs i) (len xs));
    repeat = n: xs: B.concatLists (B.genList (_: xs) n);
    reverse = rev;
    windows = n: xs: B.genList (i: sublist i n xs) (maxInt 0 (len xs - n + 1));
    chunks = n: xs: B.genList (i: sublist (i * n) n xs) ((len xs + n - 1) / n);
    chunksExact = n: xs: B.genList (i: sublist (i * n) n xs) (len xs / n);
    rotateLeft =
        n: xs:
        let
            l = len xs;
            k = if l == 0 then 0 else self.num.int.remEuclid l n;
        in
        skip k xs ++ take k xs;
    rotateRight =
        n: xs:
        let
            l = len xs;
            k = if l == 0 then 0 else self.num.int.remEuclid l n;
        in
        skip (l - k) xs ++ take (l - k) xs;
    swap =
        i: j: xs:
        B.genList (
            k:
            if k == i then
                at xs j
            else if k == j then
                at xs i
            else
                at xs k
        ) (len xs);
    # v[i] = x  (returns a new list)
    set =
        i: x: xs:
        B.genList (k: if k == i then x else at xs k) (len xs);
    fill = x: xs: B.map (_: x) xs;
    binarySearch = x: binarySearchBy (y: self.cmp.cmp x y);
    isSorted = xs: B.all (i: !(at xs (i + 1) < at xs i)) (range 0 (len xs - 1));

    # --- Vec "mutation" (returns new lists) -----------------------------------
    push = x: xs: xs ++ [ x ];
    insert =
        i: x: xs:
        take i xs ++ [ x ] ++ skip i xs;
    remove = i: xs: take i xs ++ skip (i + 1) xs;
    truncate = take;
    extend = other: xs: xs ++ toList other;
    append = other: xs: xs ++ other;
    retain = B.filter;
    dedup =
        xs: B.map (i: at xs i) (B.filter (i: i == 0 || at xs i != at xs (i - 1)) (range 0 (len xs)));
    dedupByKey =
        f: xs:
        B.map (i: at xs i) (B.filter (i: i == 0 || f (at xs i) != f (at xs (i - 1))) (range 0 (len xs)));
    sort = B.sort B.lessThan;
    sortUnstable = sort;
    sortUnstableBy = sortBy;
    sortUnstableByKey = sortByKey;
    sortByCachedKey = sortByKey;

    # --- Iterator adapters ----------------------------------------------------
    map = B.map;
    filter = B.filter;
    flatMap = f: xs: B.concatMap (x: toList (f x)) xs;
    flatten = xs: B.concatMap toList xs;
    enumerate =
        xs:
        B.genList (i: [
            i
            (at xs i)
        ]) (len xs);
    zip =
        other: xs:
        let
            o = toList other;
        in
        B.genList (i: [
            (at xs i)
            (at o i)
        ]) (minInt (len xs) (len o));
    unzip = ps: [
        (B.map (p: at p 0) ps)
        (B.map (p: at p 1) ps)
    ];
    chain = other: xs: xs ++ toList other;
    stepBy = n: xs: B.genList (i: at xs (i * n)) ((len xs + n - 1) / n);
    # Simplified scan: running fold, returns every intermediate state.
    scan =
        init: f: xs:
        let
            l = len xs;
        in
        B.tail (
            B.map (s: s.v) (
                B.genericClosure {
                    startSet = [
                        {
                            key = 0;
                            v = init;
                        }
                    ];
                    operator =
                        s:
                        if s.key < l then
                            [
                                {
                                    key = s.key + 1;
                                    v = f s.v (at xs s.key);
                                }
                            ]
                        else
                            [ ];
                }
            )
        );
    mapWhile =
        f: xs:
        let
            ys = B.map f xs;
            i = position (o: !o.isSome) ys;
        in
        B.map (o: o.value) (if i.isSome then take i.value ys else ys);
    inspect = f: xs: B.map (x: B.seq (f x) x) xs;
    partition =
        p: xs:
        let
            r = B.partition p xs;
        in
        [
            r.right
            r.wrong
        ];

    # --- Iterator consumers ---------------------------------------------------
    fold =
        init: f: xs:
        B.foldl' f init xs;
    # Like fold, but the callback returns Option, Result, or ControlFlow and the
    # fold stops on None/Err/Break. An empty list returns Continue init.
    tryFold =
        init: f: xs:
        let
            l = len xs;
            wrapOf =
                r:
                let
                    k = kind r;
                in
                if k == "ControlFlow" then
                    self.controlFlow.Continue
                else if k == "Option" then
                    Some
                else if k == "Result" then
                    Ok
                else
                    panic "tryFold: callback must return an Option, Result, or ControlFlow";
            isDone =
                r:
                let
                    k = kind r;
                in
                (k == "ControlFlow" && r.isBreak)
                || (k == "Option" && !r.isSome)
                || (k == "Result" && !r.isOk);
            advance =
                s:
                let
                    r = f s.acc (at xs s.key);
                in
                if isDone r then
                    [
                        {
                            key = s.key + 1;
                            acc = s.acc;
                            done = r;
                            wrap = wrapOf r;
                        }
                    ]
                else
                    [
                        {
                            key = s.key + 1;
                            acc = r.value;
                            done = null;
                            wrap = wrapOf r;
                        }
                    ];
            states = B.genericClosure {
                startSet = [
                    {
                        key = 0;
                        acc = init;
                        done = null;
                        wrap = self.controlFlow.Continue;
                    }
                ];
                operator = s: if s.key < l && s.done == null then advance s else [ ];
            };
            last = at states (len states - 1);
        in
        if last.done != null then last.done else last.wrap last.acc;
    sum = B.foldl' B.add 0;
    product = B.foldl' B.mul 1;
    count = len;
    any = B.any;
    all = B.all;
    min = xs: reduce (a: b: if b < a then b else a) xs;
    max = xs: reduce (a: b: if b < a then a else b) xs;
    findMap = f: xs: firstOpt (filterMap f xs);
    forEach = f: xs: B.deepSeq (B.map f xs) null;
    eq = other: xs: xs == other;
    ne = other: xs: xs != other;

    # --- set operations on lists (order of `xs` is preserved) -----------------
    # order-preserving dedup of ALL duplicates (itertools `unique`)
    unique =
        xs:
        let
            firsts = B.listToAttrs (
                B.genList (i: {
                    name = B.toJSON (at xs i);
                    value = i;
                }) (len xs)
            );
        in
        B.map (i: at xs i) (B.filter (i: firsts.${B.toJSON (at xs i)} == i) (range 0 (len xs)));
    # itertools `allUnique`
    allUnique = xs: len (unique xs) == len xs;
    isUnique = allUnique;
    union = other: xs: unique (xs ++ other);
    intersection =
        other: xs:
        let
            o = keySet other;
        in
        unique (B.filter (x: o ? ${B.toJSON x}) xs);
    difference =
        other: xs:
        let
            o = keySet other;
        in
        unique (B.filter (x: !(o ? ${B.toJSON x})) xs);
    symmetricDifference = other: xs: difference other xs ++ difference xs other;
    isSubset =
        other: xs:
        let
            o = keySet other;
        in
        B.all (x: o ? ${B.toJSON x}) xs;
    isSuperset = other: xs: isSubset xs other;
    isDisjoint = other: xs: intersection other xs == [ ];

    # --- itertools-style combinators --------------------------------------------
    cartesianProduct =
        other: xs:
        B.concatMap (
            x:
            B.map (y: [
                x
                y
            ]) (toList other)
        ) xs;
    combinations =
        k: xs:
        if k == 0 then
            [ [ ] ]
        else
            B.concatLists (
                B.genList (i: B.map (rest: [ (at xs i) ] ++ rest) (combinations (k - 1) (skip (i + 1) xs))) (len xs)
            );
    permutations =
        k: xs:
        if k == 0 then
            [ [ ] ]
        else
            B.concatLists (
                B.genList (i: B.map (rest: [ (at xs i) ] ++ rest) (permutations (k - 1) (remove i xs))) (len xs)
            );
    tupleWindows = windows 2;
}
