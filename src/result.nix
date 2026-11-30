# std::result::Result
#
# { _type = "Result"; isOk; value? error? }
self:
let
    inherit (self.core) panic;
    fmt = self.core.show;
    inherit (self.option) Some None;
in
rec {
    Ok = value: {
        _type = "Result";
        isOk = true;
        inherit value;
    };
    Err = error: {
        _type = "Result";
        isOk = false;
        inherit error;
    };

    isOk = r: r.isOk;
    isErr = r: !r.isOk;
    isOkAnd = f: r: r.isOk && f r.value;
    isErrAnd = f: r: !r.isOk && f r.error;

    ok = r: if r.isOk then Some r.value else None;
    err = r: if r.isOk then None else Some r.error;

    unwrap =
        r: if r.isOk then r.value else panic "called `Result::unwrap()` on an `Err` value: ${fmt r.error}";
    expect = msg: r: if r.isOk then r.value else panic "${msg}: ${fmt r.error}";
    unwrapErr =
        r:
        if r.isOk then panic "called `Result::unwrapErr()` on an `Ok` value: ${fmt r.value}" else r.error;
    expectErr = msg: r: if r.isOk then panic "${msg}: ${fmt r.value}" else r.error;
    unwrapOr = default: r: if r.isOk then r.value else default;
    unwrapOrElse = f: r: if r.isOk then r.value else f r.error;

    map = f: r: if r.isOk then Ok (f r.value) else r;
    mapErr = f: r: if r.isOk then r else Err (f r.error);
    mapOr =
        default: f: r:
        if r.isOk then f r.value else default;
    mapOrElse =
        defaultF: f: r:
        if r.isOk then f r.value else defaultF r.error;
    inspect = f: r: if r.isOk then builtins.seq (f r.value) r else r;
    inspectErr = f: r: if r.isOk then r else builtins.seq (f r.error) r;

    andThen = f: r: if r.isOk then f r.value else r;
    and = other: r: if r.isOk then other else r;
    or_ = other: r: if r.isOk then r else other;
    orElse = f: r: if r.isOk then r else f r.error;

    flatten = r: if r.isOk then r.value else r;
    iter = r: if r.isOk then [ r.value ] else [ ];

    # match { Ok = v: ...; Err = e: ...; } res
    match = arms: r: if r.isOk then arms.Ok r.value else arms.Err r.error;

    # [Result] -> Result [..]   (like `.collect::<Result<Vec<_>, _>>()`)
    collect =
        rs:
        let
            bad = builtins.filter (r: !r.isOk) rs;
        in
        if bad == [ ] then Ok (builtins.map (r: r.value) rs) else builtins.head bad;

    # Run a thunk, turning a panic/throw into Err. (Nix can't recover the message.)
    catchUnwind =
        f:
        let
            t = builtins.tryEval (f null);
        in
        if t.success then Ok t.value else Err "panicked";
}
