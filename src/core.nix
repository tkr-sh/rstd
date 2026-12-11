# core
#
# type tags, panics, debugging, small helpers
self:
let
    B = builtins;

    # "type of" used for method dispatch: Option / Result / list / string / set / int ...
    kind =
        x:
        let
            t = B.typeOf x;
        in
        if t == "set" then (ownTypes.${x._type or ""} or "set") else t;

    # Only rstd's own tags change the kind. Other `_type`s (nixpkgs uses "pkgs",
    # "option", "flake", ...) are still plain attrsets.
    ownTypes = {
        Option = "Option";
        Result = "Result";
        ControlFlow = "ControlFlow";
    };

    panic = msg: throw "panicked: ${msg}";

    # Human-readable representation, used by `dbg` and panic messages.
    show =
        x:
        let
            k = kind x;
        in
        if k == "Option" then
            (if x.isSome then "Some ${show x.value}" else "None")
        else if k == "Result" then
            (if x.isOk then "Ok ${show x.value}" else "Err ${show x.error}")
        else if k == "ControlFlow" then
            (if x.isBreak then "Break ${show x.value}" else "Continue ${show x.value}")
        else if k == "string" then
            B.toJSON x
        else if k == "list" then
            "[ " + B.concatStringsSep " " (B.map show x) + " ]"
        else if k == "set" then
            "{ " + B.concatStringsSep " " (B.map (n: "${n} = ${show x.${n}};") (B.attrNames x)) + " }"
        else if k == "lambda" then
            "<lambda>"
        else if k == "null" then
            "null"
        else if k == "bool" then
            (if x then "true" else "false")
        else
            toString x;

    id = x: x;
in
{
    inherit
        kind
        panic
        show
        id
        ;

    not = b: !b;
    todo = panic "not yet implemented";
    unimplemented = panic "not implemented";
    unreachable = panic "internal error: entered unreachable code";

    # `x |> dbg |> ...` : prints `[dbg] <value>` and passes x through.
    dbg = x: B.trace "[dbg] ${show x}" x;
    # `println "x is ${toString x}" value` : prints, then evaluates to `value`.
    println = msg: B.trace msg;
    eprintln = msg: B.trace msg;

    # `x |> assertEq expected` : returns x, or panics.
    assertEq =
        expected: actual:
        if expected == actual then
            actual
        else
            panic "assertion `left == right` failed\n  left: ${show expected}\n right: ${show actual}";
    assertNe =
        other: actual:
        if other != actual then
            actual
        else
            panic "assertion `left != right` failed\n  left: ${show other}\n right: ${show actual}";

    # pipe x [ f g h ]  ==  h (g (f x))   (for when `|>` isn't enabled)
    pipe = x: fs: B.foldl' (acc: f: f acc) x fs;

    # identity "methods" so Rust muscle memory keeps working
    clone = id;
    toOwned = id;
    asStr = id;
    into = id;
    cloned = id;
    copied = id;
    collect = id;
    toVec = id;

    # tuples are 2-element lists: `enumerate |> map (unpack (i: x: ...))`
    fst = t: B.elemAt t 0;
    snd = t: B.elemAt t 1;
    unpack = f: t: f (B.elemAt t 0) (B.elemAt t 1);
    unpack3 = f: t: f (B.elemAt t 0) (B.elemAt t 1) (B.elemAt t 2);

    # std::fs
    fs = {
        readToString = B.readFile;
        exists = B.pathExists;
        readDir = path: B.attrNames (B.readDir path);
    };
    readToString = B.readFile;
}
