# preludeModules, checked without nixpkgs by unwrapping modules the way
# lib.evalModules would: paths become { _file; key; imports = [ module ]; }.
rstd:
let
    B = builtins;
    unwrapPath = m: B.head m.imports;
    call = m: args: if B.isAttrs m && m ? __functor then m args else m;

    root = ./modules;
    a = B.head (rstd.preludeModules root [ ./modules/a.nix ]);
    aFn = unwrapPath a;
    aRes = call aFn { x = "p,q"; };
    b = unwrapPath (B.elemAt aRes.imports 0);
    sub = call (unwrapPath (B.elemAt aRes.imports 1)) { };
    c = call (unwrapPath (B.head sub.imports)) { };

    outside = rstd.preludeModules ./modules/sub [ ./modules/a.nix ];
    inline = B.head (rstd.preludeModules root [ { imports = [ ./modules/b.nix ]; } ]);

    checks = {
        "key is the file path" = a.key == toString ./modules/a.nix && a._file == toString ./modules/a.nix;
        "formals are kept" = aFn.__functionArgs == { x = false; };
        "prelude in the entry module" = aRes.value == "p";
        "prelude in an imported attrset module" = b.value2 == 3;
        "prelude in an imported directory" = sub.value3 == 3;
        "prelude two levels down" = c.value4 == "DEEP";
        "files outside root are untouched" = outside == [ ./modules/a.nix ];
        "inline modules get their imports wrapped" = (unwrapPath (B.head inline.imports)).value2 == 3;
        "plain import gets the prelude" = aRes.imported == "HI";
        "nested plain import gets the prelude" = aRes.importedNested == "DEEP";
    };
in
B.map (n: "preludeModules: ${n}") (B.filter (n: !checks.${n}) (B.attrNames checks))
