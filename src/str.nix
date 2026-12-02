# std::str, std::string::String and char
#
# Patterns are LITERAL strings (like Rust), or a predicate `c: bool` on chars.
self:
let
    B = builtins;
    inherit (self.option) Some None;
    inherit (self.result) Ok Err;
    inherit (self.core) panic;
    V = self.iter;

    len = B.stringLength;
    sub =
        start: n: s:
        B.substring start n s;

    chars = s: B.genList (i: B.substring i 1 s) (len s);

    regexSpecial = [
        "\\"
        "."
        "*"
        "+"
        "?"
        "("
        ")"
        "["
        "]"
        "{"
        "}"
        "|"
        "^"
        "$"
    ];
    # std::regex rejects `\{`, so escape via bracket expressions instead
    escapeRegex = B.replaceStrings regexSpecial (
        B.map (c: if c == "^" then "\\^" else "[${c}]") regexSpecial
    );

    isPred = p: B.isFunction p;

    # literal split; with a predicate, split on chars matching it
    split =
        pat: s:
        if isPred pat then
            B.map (cs: B.concatStringsSep "" cs) (V.splitBy pat (chars s))
        else if pat == "" then
            [ "" ] ++ chars s ++ [ "" ]
        else
            B.filter B.isString (B.split (escapeRegex pat) s);

    find =
        pat: s:
        if isPred pat then
            V.position pat (chars s)
        else
            let
                parts = B.split (escapeRegex pat) s;
            in
            if pat == "" then
                Some 0
            else if B.length parts == 1 then
                None
            else
                Some (len (B.head parts));

    rfind =
        pat: s:
        if isPred pat then
            V.rposition pat (chars s)
        else
            let
                parts = B.filter B.isString (B.split (escapeRegex pat) s);
            in
            if B.length parts == 1 then
                None
            else
                Some (len s - len (V.index (B.length parts - 1) parts) - len pat);

    isWs = c: B.match "[[:space:]]" c != null;

    trimStart =
        s:
        let
            i = V.position (c: !isWs c) (chars s);
        in
        if i.isSome then sub i.value (len s) s else "";
    trimEnd =
        s:
        let
            i = V.rposition (c: !isWs c) (chars s);
        in
        if i.isSome then sub 0 (i.value + 1) s else "";

    startsWith = p: s: if isPred p then (s != "" && p (sub 0 1 s)) else sub 0 (len p) s == p;
    endsWith =
        p: s:
        if isPred p then
            (s != "" && p (sub (len s - 1) 1 s))
        else
            len p <= len s && sub (len s - len p) (len p) s == p;

    stripPrefix = p: s: if startsWith p s then Some (sub (len p) (len s) s) else None;
    stripSuffix = p: s: if endsWith p s then Some (sub 0 (len s - len p) s) else None;

    lower = "abcdefghijklmnopqrstuvwxyz";
    upper = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
    toUppercase = B.replaceStrings (chars lower) (chars upper);
    toLowercase = B.replaceStrings (chars upper) (chars lower);

    # --- char --------------------------------------------------------------
    printable = " !\"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_`abcdefghijklmnopqrstuvwxyz{|}~";
    codeOf = B.listToAttrs (
        (B.genList (i: {
            name = B.substring i 1 printable;
            value = 32 + i;
        }) (len printable))
        ++ [
            {
                name = "\t";
                value = 9;
            }
            {
                name = "\n";
                value = 10;
            }
            {
                name = "\r";
                value = 13;
            }
        ]
    );
    charOf = B.listToAttrs (
        B.map (c: {
            name = toString codeOf.${c};
            value = c;
        }) (B.attrNames codeOf)
    );

    m = re: c: B.match re c != null;

    char = rec {
        isAsciiDigit = m "[0-9]";
        isDigit = radix: c: (toDigit radix c).isSome;
        isNumeric = isAsciiDigit;
        isAlphabetic = m "[a-zA-Z]";
        isAsciiAlphabetic = isAlphabetic;
        isAlphanumeric = m "[a-zA-Z0-9]";
        isAsciiAlphanumeric = isAlphanumeric;
        isWhitespace = isWs;
        isAsciiWhitespace = isWs;
        isUppercase = m "[A-Z]";
        isAsciiUppercase = isUppercase;
        isLowercase = m "[a-z]";
        isAsciiLowercase = isLowercase;
        isAsciiPunctuation = m "[][!\"#$%&'()*+,./:;<=>?@\\^_`{|}~-]";
        isAsciiHexdigit = m "[0-9a-fA-F]";
        isAscii = c: codeOf ? ${c};
        toAsciiUppercase = toUppercase;
        toAsciiLowercase = toLowercase;
        inherit toUppercase toLowercase;
        # `c as u32`
        asU32 = c: codeOf.${c} or (panic "char ${B.toJSON c} is not ASCII (or not a single char)");
        fromU32 = n: if charOf ? ${toString n} then Some charOf.${toString n} else None;
        toDigit =
            radix: c:
            let
                l = toLowercase c;
                v =
                    if m "[0-9]" c then
                        codeOf.${c} - 48
                    else if m "[a-z]" l then
                        codeOf.${l} - 87
                    else
                        99;
            in
            if v < radix then Some v else None;
        fromDigit =
            d: radix:
            if d < 0 || d >= radix then None else Some (B.substring d 1 "0123456789abcdefghijklmnopqrstuvwxyz");
        eqIgnoreAsciiCase = other: c: toLowercase c == toLowercase other;
    };
in
{
    inherit char;

    str = rec {
        inherit
            len
            chars
            split
            find
            rfind
            trimStart
            trimEnd
            startsWith
            endsWith
            stripPrefix
            stripSuffix
            toUppercase
            toLowercase
            escapeRegex
            ;
        toAsciiUppercase = toUppercase;
        toAsciiLowercase = toLowercase;

        new = "";
        isEmpty = s: s == "";
        bytes = s: B.map char.asU32 (chars s);
        charIndices = s: V.enumerate (chars s);
        get = i: s: if i >= 0 && i < len s then Some (sub i 1 s) else None;
        nth = get;
        # &s[a..b]
        slice =
            a: b: s:
            sub a (b - a) s;
        take =
            n: s:
            let
                c = if n < 0 then 0 else n;
            in
            sub 0 c s;
        skip =
            n: s:
            let
                l = len s;
                i = if n < 0 then 0 else if n > l then l else n;
            in
            sub i (l - i) s;
        contains = pat: s: (find pat s).isSome;

        lines =
            s:
            let
                parts = B.filter B.isString (B.split "\n" s);
                trimmed =
                    if parts != [ ] && V.index (B.length parts - 1) parts == "" then
                        V.take (B.length parts - 1) parts
                    else
                        parts;
            in
            B.map (l: if endsWith "\r" l then sub 0 (len l - 1) l else l) trimmed;

        splitWhitespace = s: B.filter (x: x != "") (B.filter B.isString (B.split "[[:space:]]+" s));
        splitAsciiWhitespace = splitWhitespace;
        splitTerminator =
            pat: s:
            let
                p = split pat s;
            in
            if p != [ ] && V.index (B.length p - 1) p == "" then V.take (B.length p - 1) p else p;
        splitn =
            n: pat: s:
            let
                p = split pat s;
            in
            if B.length p <= n then p else V.take (n - 1) p ++ [ (B.concatStringsSep pat (V.skip (n - 1) p)) ];
        rsplit = pat: s: V.rev (split pat s);
        splitOnce =
            pat: s:
            let
                i = find pat s;
            in
            if i.isSome then
                Some [
                    (sub 0 i.value s)
                    (sub (i.value + (if isPred pat then 1 else len pat)) (len s) s)
                ]
            else
                None;
        rsplitOnce =
            pat: s:
            let
                i = rfind pat s;
            in
            if i.isSome then
                Some [
                    (sub 0 i.value s)
                    (sub (i.value + (if isPred pat then 1 else len pat)) (len s) s)
                ]
            else
                None;

        trim = s: trimEnd (trimStart s);
        trimMatches = pat: s: trimEndMatches pat (trimStartMatches pat s);
        trimStartMatches =
            pat: s:
            if isPred pat then
                (
                    let
                        i = V.position (c: !pat c) (chars s);
                    in
                    if i.isSome then sub i.value (len s) s else ""
                )
            else if pat != "" && startsWith pat s then
                trimStartMatches pat (sub (len pat) (len s) s)
            else
                s;
        trimEndMatches =
            pat: s:
            if isPred pat then
                (
                    let
                        i = V.rposition (c: !pat c) (chars s);
                    in
                    if i.isSome then sub 0 (i.value + 1) s else ""
                )
            else if pat != "" && endsWith pat s then
                trimEndMatches pat (sub 0 (len s - len pat) s)
            else
                s;

        replace =
            from: to: s:
            B.replaceStrings [ from ] [ to ] s;
        replacen =
            from: to: n: s:
            let
                p = split from s;
            in
            if B.length p <= n + 1 then
                B.concatStringsSep to p
            else
                B.concatStringsSep to (V.take n p) + to + B.concatStringsSep from (V.skip n p);
        repeat = n: s: B.concatStringsSep "" (B.genList (_: s) n);
        rev = s: B.concatStringsSep "" (V.rev (chars s));
        matches =
            pat: s:
            if isPred pat then B.filter pat (chars s) else B.genList (_: pat) (B.length (split pat s) - 1);
        matchIndices =
            pat: s:
            let
                p = split pat s;
                offs = V.scan 0 (acc: piece: acc + len piece + len pat) (V.take (B.length p - 1) p);
            in
            B.map (o: [
                (o - len pat)
                pat
            ]) offs;
        eqIgnoreAsciiCase = other: s: toLowercase s == toLowercase other;
        concat = B.concatStringsSep "";
        join = B.concatStringsSep;
        pushStr = extra: s: s + extra;
        push = c: s: s + c;
        insertStr =
            i: extra: s:
            sub 0 i s + extra + sub i (len s) s;

        # "42".parseInt()  -> Result
        parseInt =
            s:
            let
                mm = B.match "([+-]?)0*([0-9]+)" s;
            in
            if mm == null then
                Err (if s == "" then "cannot parse integer from empty string" else "invalid digit found in string")
            else
                let
                    v = B.fromJSON (B.elemAt mm 1);
                in
                Ok (if B.elemAt mm 0 == "-" then 0 - v else v);

        parseFloat =
            s:
            let
                mm = B.match "([+-]?)([0-9]*)(\\.([0-9]*))?([eE]([+-]?[0-9]+))?" s;
            in
            if mm == null || (B.elemAt mm 1 == "" && (B.elemAt mm 3 == null || B.elemAt mm 3 == "")) then
                Err "invalid float literal"
            else
                let
                    g =
                        i:
                        let
                            x = B.elemAt mm i;
                        in
                        if x == null || x == "" then null else x;
                    int =
                        let
                            d = B.match "0*([0-9]+)" (if g 1 == null then "0" else g 1);
                        in
                        B.head d;
                    json =
                        (if g 0 == "-" then "-" else "")
                        + int
                        + "."
                        + (if g 3 == null then "0" else g 3)
                        + "e"
                        + (if g 5 == null then "0" else g 5);
                in
                Ok (B.fromJSON json);
        parseBool =
            s:
            if s == "true" then
                Ok true
            else if s == "false" then
                Ok false
            else
                Err "provided string was not `true` or `false`";
    };
}
