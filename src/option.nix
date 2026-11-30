# std::option::Option
#
# { _type = "Option"; isSome; value? }
self:
let
    inherit (self.core) panic;
    Ok = self.result.Ok;
    Err = self.result.Err;
in
rec {
    Some = value: {
        _type = "Option";
        isSome = true;
        inherit value;
    };
    None = {
        _type = "Option";
        isSome = false;
    };

    # null -> None, anything else -> Some
    fromNullable = x: if x == null then None else Some x;
    toNullable = o: if o.isSome then o.value else null;

    isSome = o: o.isSome;
    isNone = o: !o.isSome;
    isSomeAnd = f: o: o.isSome && f o.value;
    isNoneOr = f: o: !o.isSome || f o.value;

    unwrap = o: if o.isSome then o.value else panic "called `Option::unwrap()` on a `None` value";
    expect = msg: o: if o.isSome then o.value else panic msg;
    unwrapOr = default: o: if o.isSome then o.value else default;
    # Nix is lazy, so `unwrapOr` is already lazy; this takes `_: value` for familiarity.
    unwrapOrElse = f: o: if o.isSome then o.value else f null;

    map = f: o: if o.isSome then Some (f o.value) else None;
    mapOr =
        default: f: o:
        if o.isSome then f o.value else default;
    mapOrElse =
        defaultF: f: o:
        if o.isSome then f o.value else defaultF null;
    inspect = f: o: if o.isSome then builtins.seq (f o.value) o else o;

    andThen = f: o: if o.isSome then f o.value else None;
    filter = p: o: if o.isSome && p o.value then o else None;
    and = other: o: if o.isSome then other else None;
    or_ = other: o: if o.isSome then o else other;
    orElse = f: o: if o.isSome then o else f null;
    xor =
        other: o:
        if o.isSome && !other.isSome then
            o
        else if !o.isSome && other.isSome then
            other
        else
            None;

    okOr = err: o: if o.isSome then Ok o.value else Err err;
    okOrElse = f: o: if o.isSome then Ok o.value else Err (f null);

    zip =
        other: o:
        if o.isSome && other.isSome then
            Some [
                o.value
                other.value
            ]
        else
            None;
    flatten = o: if o.isSome then o.value else None;
    iter = o: if o.isSome then [ o.value ] else [ ];

    # match { Some = v: ...; None = ...; } opt
    match = arms: o: if o.isSome then arms.Some o.value else arms.None;
}
