# regex crate-style API on top of Nix's POSIX extended regexes.
#
# `capturesIter "mul\\(([0-9]+),([0-9]+)\\)" s`  ->  [ [ "mul(2,4)" "2" "4" ] ... ]
self:
let
    B = builtins;
    inherit (self.option) Some None;
    wrap = re: "(${re})";
    caps = re: s: B.filter B.isList (B.split (wrap re) s);
in
{
    # every match; each item is [ whole group1 group2 ... ]
    capturesIter = re: s: caps re s;
    captures =
        re: s:
        let
            c = caps re s;
        in
        if c == [ ] then None else Some (B.head c);
    findIter = re: s: B.map B.head (caps re s);
    find =
        re: s:
        let
            c = caps re s;
        in
        if c == [ ] then None else Some (B.head (B.head c));
    isMatch = re: s: caps re s != [ ];
    # whole-string match (Nix's builtins.match semantics)
    fullMatch =
        re: s:
        let
            m = B.match re s;
        in
        if m == null then None else Some m;
    split = re: s: B.filter B.isString (B.split re s);
    replaceAll =
        re: f: s:
        B.concatStringsSep "" (
            B.map (p: if B.isString p then p else (if B.isFunction f then f p else f)) (B.split (wrap re) s)
        );
}
