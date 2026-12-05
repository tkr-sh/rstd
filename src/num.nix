# int / float
#
# Convention: `x.pow(e)`  ==  `x |> pow e`  ==  `pow e x`
self:
let
    B = builtins;
    inherit (self.option) Some None;
    inherit (self.result) Ok Err;

    abs = x: if x < 0 then 0 - x else x;
    neg = x: 0 - x;
    add = y: x: x + y;
    sub = y: x: x - y;
    mul = y: x: x * y;
    div = d: x: x / d;
    # Rust `%` (sign follows the dividend). Nix has no `%` operator!
    rem = m: x: x - m * (x / m);
    remEuclid =
        m: x:
        let
            r = rem m x;
        in
        if r < 0 then r + abs m else r;
    divEuclid =
        m: x:
        let
            q = x / m;
            r = rem m x;
        in
        if r < 0 then (if m > 0 then q - 1 else q + 1) else q;
    pow =
        e: x:
        if e < 0 then
            self.core.panic "pow: negative exponent"
        else if e == 0 then
            1
        else
            let
                h = pow (e / 2) x;
            in
            if rem 2 e == 0 then h * h else h * h * x;
    gcd = a: b: if b == 0 then abs a else gcd b (rem b a);
    isqrt =
        n:
        if n < 0 then
            self.core.panic "isqrt: negative argument"
        else if n < 2 then
            n
        else
            let
                go =
                    x:
                    let
                        y = (x + n / x) / 2;
                    in
                    if y >= x then x else go y;
            in
            go n;
    ilog =
        base: x:
        if x <= 0 then
            self.core.panic "ilog: argument must be positive"
        else if x < base then
            0
        else
            1 + ilog base (x / base);

    digitValue =
        c:
        let
            i = B.match "[0-9]" c;
            l = self.char.asU32 (self.str.toLowercase c);
        in
        if i != null then
            self.char.asU32 c - 48
        else if l >= 97 && l <= 122 then
            l - 87
        else
            99;

    fromStrRadix =
        radix: s:
        let
            neg = B.substring 0 1 s == "-";
            body = if neg || B.substring 0 1 s == "+" then B.substring 1 (B.stringLength s) s else s;
            ds = B.map digitValue (self.str.chars body);
        in
        if body == "" then
            Err "cannot parse integer from empty string"
        else if B.any (d: d >= radix) ds then
            Err "invalid digit found in string"
        else
            let
                v = B.foldl' (acc: d: acc * radix + d) 0 ds;
            in
            Ok (if neg then 0 - v else v);

    toStrRadix =
        radix: x:
        if radix < 2 || radix > 36 then
            self.core.panic "toStrRadix: radix must be in 2..=36"
        else
            let
                neg = x < 0;
                go =
                    n:
                    if n == 0 then
                        ""
                    else
                        go (n / radix) + (self.char.fromDigit (remEuclid radix n) radix).value;
            in
            (if neg then "-" else "") + (if x == 0 then "0" else go (if neg then 0 - x else x));

    fsqrt =
        x:
        if x < 0 then
            self.core.panic "sqrt of negative number"
        else if x == 0 then
            0.0
        else
            let
                go =
                    n: g:
                    let
                        g2 = (g + x / g) / 2.0;
                    in
                    if n == 0 || g2 == g then g2 else go (n - 1) g2;
            in
            go 100 (x * 1.0 + 1.0);
in
{
    int = {
        MAX = 9223372036854775807;
        MIN = (0 - 9223372036854775807) - 1;
        BITS = 64;

        inherit
            abs
            neg
            add
            sub
            mul
            div
            rem
            remEuclid
            divEuclid
            pow
            gcd
            isqrt
            ilog
            fromStrRadix
            toStrRadix
            ;
        fromBool = b: if b then 1 else 0;
        lcm = a: b: if a == 0 || b == 0 then 0 else abs (a / (gcd a b) * b);
        ilog2 = ilog 2;
        ilog10 = ilog 10;
        signum =
            x:
            if x > 0 then
                1
            else if x < 0 then
                -1
            else
                0;
        isPositive = x: x > 0;
        isNegative = x: x < 0;
        absDiff = other: x: abs (x - other);
        checkedDiv = d: x: if d == 0 then None else Some (x / d);
        checkedRem = d: x: if d == 0 then None else Some (rem d x);
        checkedSub = o: x: Some (x - o);
        saturatingSub = o: x: x - o;

        # bit ops (BitAnd::bitand etc.)
        bitand = B.bitAnd;
        bitor = B.bitOr;
        bitxor = B.bitXor;
        shl = n: x: x * pow n 2;
        shr = n: x: divEuclid (pow n 2) x;
        countOnes =
            x:
            let
                go =
                    n: acc: i:
                    if i == 64 then acc else go (divEuclid 2 n) (acc + remEuclid 2 n) (i + 1);
            in
            go x 0 0;
        trailingZeros =
            x:
            if x == 0 then
                64
            else
                let
                    go = n: i: if remEuclid 2 n == 1 then i else go (divEuclid 2 n) (i + 1);
                in
                go x 0;

        asFloat = x: x * 1.0;
    };

    float = {
        floor = B.floor;
        ceil = B.ceil;
        round = x: if x < 0 then 0 - B.floor (0.5 - x) else B.floor (x + 0.5);
        trunc = x: if x < 0 then B.ceil x else B.floor x;
        sqrt = fsqrt;
        abs = x: if x < 0 then 0 - x else x;
        neg = neg;
        inherit
            add
            sub
            mul
            div
            ;
        powi = e: x: B.foldl' (acc: _: acc * x) 1.0 (B.genList (i: i) e);
        asInt = x: if x < 0 then B.ceil x else B.floor x;
        max = a: b: if b < a then a else b;
        min = a: b: if b < a then b else a;
        EPSILON = 2.220446049250313e-16;
    };
}
