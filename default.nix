# rstd -- Rust's std, in Nix.
#
# Every function lives in a module (str.splitOnce, iter.filterMap, attrs.containsKey, ...)
# and the prelude flattens them, so with `run` / `prelude` you just write `splitOnce`.
#
# Convention: the receiver (`self`) is always the LAST argument, so that
#   v.iter().map(f).sum()   ==   v |> map f |> sum
#   s.split_once(",")       ==   s |> splitOnce ","
let
    self = {
        api = import ./src/api.nix;
        core = import ./src/core.nix self;
        option = import ./src/option.nix self;
        result = import ./src/result.nix self;
        controlFlow = import ./src/controlflow.nix self;
        cmp = import ./src/cmp.nix self;
        num = import ./src/num.nix self;
        iter = import ./src/iter.nix self;
        inherit (import ./src/str.nix self) str char;
        attrs = import ./src/attrs.nix self;
        regex = import ./src/regex.nix self;
    };

    B = builtins;
    inherit (self.core) kind panic;
    O = self.option;
    R = self.result;
    V = self.iter;
    S = self.str;
    A = self.attrs;

    # Method dispatch on the receiver's type, with a Rust-like error.
    dispatch =
        name: table: x:
        let
            k = kind x;
        in
        if table ? ${k} then
            table.${k} x
        else
            panic "no method named `${name}` found for `${k}` (it has one for: ${B.concatStringsSep ", " (B.attrNames table)})";

    # ---------------------------------------------------------------------------
    # Polymorphic methods: one name, dispatched on the receiver like a trait.
    # "set" = a plain attrset used as a map.
    poly = {
        len = dispatch "len" {
            list = V.len;
            string = S.len;
            set = A.len;
        };
        isEmpty = dispatch "isEmpty" {
            list = V.isEmpty;
            string = S.isEmpty;
            set = A.isEmpty;
        };
        get =
            i:
            dispatch "get" {
                list = V.get i;
                string = S.get i;
                set = A.get i;
            };
        nth =
            i:
            dispatch "nth" {
                list = V.get i;
                string = S.get i;
            };
        index =
            i:
            dispatch "index" {
                list = V.index i;
                set = A.index i;
                string = s: (S.get i s).value;
            };
        contains =
            x:
            dispatch "contains" {
                list = V.contains x;
                string = S.contains x;
                Option = o: o.isSome && o.value == x;
            };
        slice =
            a: b:
            dispatch "slice" {
                list = V.slice a b;
                string = S.slice a b;
            };
        take =
            n:
            dispatch "take" {
                list = V.take n;
                string = S.take n;
            };
        skip =
            n:
            dispatch "skip" {
                list = V.skip n;
                string = S.skip n;
            };

        iter = dispatch "iter" {
            list = x: x;
            string = S.chars;
            Option = O.iter;
            Result = R.iter;
            set = A.iter;
        };
        intoIter = poly.iter;

        map =
            f:
            dispatch "map" {
                list = B.map f;
                Option = O.map f;
                Result = R.map f;
            };
        filter =
            p:
            dispatch "filter" {
                list = B.filter p;
                Option = O.filter p;
            };
        andThen =
            f:
            dispatch "andThen" {
                Option = O.andThen f;
                Result = R.andThen f;
            };
        flatten = dispatch "flatten" {
            list = V.flatten;
            Option = O.flatten;
            Result = R.flatten;
        };
        zip =
            other:
            dispatch "zip" {
                list = V.zip other;
                Option = O.zip other;
            };
        inspect =
            f:
            dispatch "inspect" {
                list = V.inspect f;
                Option = O.inspect f;
                Result = R.inspect f;
            };

        unwrap = dispatch "unwrap" {
            Option = O.unwrap;
            Result = R.unwrap;
        };
        expect =
            msg:
            dispatch "expect" {
                Option = O.expect msg;
                Result = R.expect msg;
            };
        unwrapOr =
            d:
            dispatch "unwrapOr" {
                Option = O.unwrapOr d;
                Result = R.unwrapOr d;
            };
        unwrapOrElse =
            f:
            dispatch "unwrapOrElse" {
                Option = O.unwrapOrElse f;
                Result = R.unwrapOrElse f;
            };
        mapOr =
            d: f:
            dispatch "mapOr" {
                Option = O.mapOr d f;
                Result = R.mapOr d f;
            };
        mapOrElse =
            d: f:
            dispatch "mapOrElse" {
                Option = O.mapOrElse d f;
                Result = R.mapOrElse d f;
            };
        and =
            other:
            dispatch "and" {
                Option = O.and other;
                Result = R.and other;
            };
        or_ =
            other:
            dispatch "or_" {
                Option = O.or_ other;
                Result = R.or_ other;
            };
        orElse =
            f:
            dispatch "orElse" {
                Option = O.orElse f;
                Result = R.orElse f;
            };
        match =
            arms:
            dispatch "match" {
                Option = O.match arms;
                Result = R.match arms;
            };

        find =
            p:
            dispatch "find" {
                list = V.find p;
                string = S.find p;
            };
        rfind =
            p:
            dispatch "rfind" {
                string = S.rfind p;
                list = xs: V.find p (V.rev xs);
            };
        position =
            p:
            let
                pred = if B.isFunction p then p else x: x == p;
            in
            dispatch "position" {
                list = V.position pred;
                string = S.find p;
            };
        split =
            p:
            dispatch "split" {
                string = S.split p;
                list = V.split p;
            };
        startsWith =
            p:
            dispatch "startsWith" {
                string = S.startsWith p;
                list = V.startsWith p;
            };
        endsWith =
            p:
            dispatch "endsWith" {
                string = S.endsWith p;
                list = V.endsWith p;
            };
        repeat =
            n:
            dispatch "repeat" {
                string = S.repeat n;
                list = V.repeat n;
            };
        rev = dispatch "rev" {
            list = V.rev;
            string = S.rev;
        };
        reverse = dispatch "reverse" {
            list = V.rev;
            string = S.rev;
            int = self.cmp.reverse;
        };
        push =
            x:
            dispatch "push" {
                list = V.push x;
                string = S.push x;
            };
        concat = dispatch "concat" { list = V.concat; };
        join = sep: dispatch "join" { list = V.join sep; };

        # Vec::insert(i, x) and HashMap::insert(k, v): both 3-arg, dispatched on the receiver.
        insert =
            a: b:
            dispatch "insert" {
                set = A.insert a b;
                list = V.insert a b;
            };
        remove =
            x:
            dispatch "remove" {
                set = A.remove x;
                list = V.remove x;
            };
        extend =
            xs:
            dispatch "extend" {
                list = V.extend xs;
                set = A.extend xs;
            };
        retain =
            f:
            dispatch "retain" {
                list = B.filter f;
                set = A.retain f;
            };

        # iter.min() / iter.max() on a list (-> Option), cmp::min(a, b) / cmp::max(a, b) otherwise
        min = a: if B.isList a then V.min a else b: self.cmp.min a b;
        max = a: if B.isList a then V.max a else b: self.cmp.max a b;

        abs = x: if x < 0 then 0 - x else x;
        neg = x: 0 - x;
    };

    # Flat prelude: everything you'd write without a `::`
    prelude =
        B.removeAttrs self.core [
            "kind"
            "show"
            "id"
        ]
        // B.removeAttrs V [
            "new"
            "from"
        ]
        // B.removeAttrs S [ "new" ]
        // self.controlFlow
        // B.removeAttrs self.char [
            "toUppercase"
            "toLowercase"
        ]
        // B.removeAttrs self.num.int [
            "MAX"
            "MIN"
            "BITS"
        ]
        // B.removeAttrs self.cmp [
            "min"
            "max"
            "reverse"
            "minByKey"
            "maxByKey"
        ]
        // B.removeAttrs A [
            "new"
            "toKey"
        ]
        // {
            inherit (O)
                Some
                None
                isSome
                isNone
                isSomeAnd
                isNoneOr
                okOr
                okOrElse
                xor
                ;
            inherit (R)
                Ok
                Err
                isOk
                isErr
                isOkAnd
                isErrAnd
                ok
                err
                mapErr
                unwrapErr
                expectErr
                catchUnwind
                ;
            collectResult = R.collect;
            re = self.regex;
            inherit (self.regex)
                captures
                capturesIter
                findIter
                isMatch
                replaceAll
                fullMatch
                ;
        }
        // poly
        // {
            # Hidden Nix operator hook: `*` composes functions left-to-right.
            # `(f * g) x` == `g (f x)`, and `f * g * h` chains further.
            __mul =
                a: b:
                if B.isFunction a && B.isFunction b then
                    x: b (a x)
                else if B.isFunction a || B.isFunction b then
                    panic "cannot multiply a function and a non-function"
                else
                    B.mul a b;

            # Hidden Nix operator hook: unary `-` unwraps a function's result.
            # Nix desugars the unary operator (`-x`) to `__sub 0 x`, so only
            # that shape triggers the hook; numeric subtraction is unchanged.
            __sub =
                a: b:
                if B.isFunction b && !B.isFunction a && a == 0 then
                    x: poly.unwrap (b x)
                else if B.isFunction a && B.isFunction b then
                    panic "cannot subtract two functions; unary `-` only unwraps a function"
                else if B.isFunction a || B.isFunction b then
                    panic "cannot subtract a function and a non-function"
                else
                    B.sub a b;

            # namespaces, for the `Type::function` style and for disambiguation
            Option = O;
            Result = R;
            ControlFlow = self.controlFlow;
            # `iter` is both the module (iter.filterMap f) and the method (xs |> iter)
            iter = V // {
                __functor = _: poly.iter;
            };
            inherit (self)
                str
                char
                attrs
                regex
                ;
            inherit (self.num) int float;
            inherit (self.core) fs;
            std = self;
            Ordering = { inherit (self.cmp) Less Equal Greater; };
        };

    run = path: B.scopedImport prelude path;

    # NixOS / home-manager / any evalModules: give the rstd prelude to every module
    # file under `root`, including everything they `imports`, recursively.
    #   modules = rstd.lib.preludeModules ./. [ ./configuration.nix ];
    # A plain `import ./utils` from those files gets the prelude too.
    # Files outside `root` (nixpkgs, other flakes) are left untouched.
    preludeModules =
        root: modules:
        let
            rootStr = toString root;
            isUnderRoot =
                p:
                let
                    s = toString p;
                in
                s == rootStr || B.substring 0 (B.stringLength rootStr + 1) s == rootStr + "/";

            isFn = m: B.isFunction m || (B.isAttrs m && m ? __functor);

            # rewrite a module's own `imports`
            fixAttrs = m: if B.isAttrs m && m ? imports then m // { imports = B.map wrap m.imports; } else m;

            # keep the formals visible (the module system reads them to pass pkgs, config...)
            wrapFn = f: {
                __functionArgs = f.__functionArgs or (B.functionArgs (if B.isFunction f then f else f.__functor f));
                __functor = _: args: fixAttrs (f args);
            };

            # the prelude, plus an `import` that passes it on to files under `root`
            rootPrelude = prelude // {
                import = p: if B.isPath p && isUnderRoot p then runRoot p else B.import p;
            };
            runRoot = p: B.scopedImport rootPrelude p;

            loadPath = p: {
                _file = toString p;
                key = toString p;
                imports = [ (wrap (runRoot p)) ];
            };

            wrap =
                m:
                if B.isPath m then
                    (if isUnderRoot m then loadPath m else m)
                else if isFn m then
                    wrapFn m
                else
                    fixAttrs m;
        in
        B.map wrap modules;
in
self
// {
    inherit prelude run dispatch preludeModules;
    ControlFlow = self.controlFlow;
    lib = self;
}
