# std::collections::HashMap
#
# Keys: strings are used as-is, ints become "12", anything else (e.g. an [x y] position) becomes its JSON ("[1,2]"). So `m |> get [ 1 2 ]` just works, and the result is still an ordinary attrset you can use with `.`, `//`, `?`, mapAttrs...
#
# Perf note: attrsets are immutable, so each single `insert` copies (O(n)).
# Build in bulk when you can: `collectAttrs`, `counts`, `groupBy`.
self:
let
    B = builtins;
    inherit (self.option) Some None;

    toKey =
        k:
        if B.isString k then
            k
        else if B.isInt k then
            toString k
        else
            B.toJSON k;

    filterAttrs =
        p: a:
        B.listToAttrs (
            B.concatMap (
                n:
                if p n a.${n} then
                    [
                        {
                            name = n;
                            value = a.${n};
                        }
                    ]
                else
                    [ ]
            ) (B.attrNames a)
        );
in
rec {
    inherit toKey;

    new = { };
    # [ [k v] ... ] -> { k = v; ... }   (later duplicates win, like collect::<HashMap>)
    collectAttrs =
        pairs:
        B.listToAttrs (
            self.iter.rev (
                B.map (p: {
                    name = toKey (B.elemAt p 0);
                    value = B.elemAt p 1;
                }) pairs
            )
        );
    fromPairs = collectAttrs;

    get =
        k: a:
        let
            n = toKey k;
        in
        if a ? ${n} then Some a.${n} else None;
    index =
        k: a:
        let
            n = toKey k;
        in
        if a ? ${n} then a.${n} else self.core.panic "key not found: ${n}";
    containsKey = k: a: a ? ${toKey k};
    insert =
        k: v: a:
        a // { ${toKey k} = v; };
    remove = k: a: B.removeAttrs a [ (toKey k) ];
    len = a: B.length (B.attrNames a);
    isEmpty = a: a == { };

    keys = B.attrNames;
    values = B.attrValues;
    # [ [name value] ... ], sorted by name
    iter =
        a:
        B.map (n: [
            n
            a.${n}
        ]) (B.attrNames a);
    intoIter = iter;

    # extend with [k v] pairs or another attrset
    extend = other: a: a // (if B.isAttrs other then other else collectAttrs other);
    # retain (k: v: bool)
    retain = filterAttrs;
    # m.entry(k).andModify(f).orInsert(default)
    andModifyOrInsert =
        k: f: default: a:
        let
            n = toKey k;
        in
        a // { ${n} = if a ? ${n} then f a.${n} else default; };
    # m.entry(k).orInsert(default)
    orInsert =
        k: default: a:
        let
            n = toKey k;
        in
        if a ? ${n} then a else a // { ${n} = default; };
    mapValues = f: B.mapAttrs (_: f);

    # [ "a" "b" "a" ] -> { a = 2; b = 1; }
    counts = xs: B.mapAttrs (_: B.length) (B.groupBy toKey xs);
    countsBy = f: xs: B.mapAttrs (_: B.length) (B.groupBy (x: toKey (f x)) xs);
    # like builtins.groupBy, but f may return any key type
    groupBy = f: xs: B.groupBy (x: toKey (f x)) xs;
}
