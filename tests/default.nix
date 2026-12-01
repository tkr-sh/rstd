# nix-instantiate --extra-experimental-features pipe-operators --eval --strict tests
let
    rstd = import ../.;
    cases = rstd.run ./cases.nix;
    names = builtins.attrNames cases;
    check =
        n:
        let
            c = cases.${n};
            got = builtins.elemAt c 0;
            want = builtins.elemAt c 1;
        in
        if got == want then [ ] else [ "${n}: got ${rstd.core.show got}, want ${rstd.core.show want}" ];

    # `with rstd.prelude;` cannot override built-ins, so document and guard the
    # explicit `__mul` binding that restores `*` function composition.
    withMulCompose =
        (let inherit (rstd.prelude) __mul; in
        with rstd.prelude;
        (((x: x + 1) * (x: x * 2)) 5)) == 12;
    withMulFailures = if withMulCompose then [ ] else [ "with-prelude: __mul composition failed" ];
    failures = builtins.concatMap check names ++ withMulFailures ++ import ./api.nix rstd;
in
if failures == [ ] then
    "all ${toString (builtins.length names)} tests passed"
else
    throw "\n${builtins.concatStringsSep "\n" failures}\n${toString (builtins.length failures)} failed"
