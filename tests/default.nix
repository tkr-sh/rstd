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
    failures = builtins.concatMap check names ++ import ./api.nix rstd;
in
if failures == [ ] then
    "all ${toString (builtins.length names)} tests passed"
else
    throw "\n${builtins.concatStringsSep "\n" failures}\n${toString (builtins.length failures)} failed"
