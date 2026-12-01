rstd:
let
    B = builtins;

    directDocs = B.removeAttrs rstd.api [ "modules" ];
    directNames = B.attrNames directDocs;

    isFunction =
        value:
        let
            result = B.tryEval (B.isFunction value);
        in
        result.success && result.value;

    directFunctions =
        B.filter (name: name != "__mul" && name != "__sub" && isFunction rstd.prelude.${name}) (B.attrNames rstd.prelude)
        ++ [
            "iter"
            "todo"
            "unimplemented"
            "unreachable"
        ];

    isDocShape = value: B.isAttrs value && value ? signature;

    isDoc =
        value:
        isDocShape value
        && value ? module
        && B.isString value.module
        && B.isString value.signature
        && value ? description
        && B.isString value.description
        && value ? example
        && B.isString value.example
        && value.example != "";

    missingDirect = B.filter (name: !(directDocs ? ${name})) directFunctions;
    staleDirect = B.filter (name: !(rstd.prelude ? ${name})) directNames;
    invalidDirect = B.filter (name: !isDoc directDocs.${name}) directNames;

    sources = {
        inherit (rstd)
            core
            option
            result
            cmp
            iter
            str
            char
            attrs
            regex
            ;
        int = rstd.num.int;
        float = rstd.num.float;
        "core.fs" = rstd.core.fs;
    };

    namespaceDocs =
        let
            flatten =
                path: set:
                B.concatLists (
                    B.map (
                        name:
                        let
                            value = set.${name};
                            newPath = path ++ [ name ];
                        in
                        if isDocShape value then
                            [ { path = newPath; } ]
                        else if B.isAttrs value then
                            flatten newPath value
                        else
                            [ ]
                    ) (B.attrNames set)
                );
        in
        flatten [ ] rstd.api.modules;

    namespaceDocNames = B.listToAttrs (
        B.map (entry: {
            name = B.concatStringsSep "." entry.path;
            value = true;
        }) namespaceDocs
    );

    missingNamespace = B.concatLists (
        B.map (
            module:
            let
                source = sources.${module};
                names = B.filter (name: isFunction source.${name}) (B.attrNames source);
            in
            B.map (name: "${module}.${name}") (
                B.filter (name: !(directDocs ? ${name}) && !(namespaceDocNames ? "${module}.${name}")) names
            )
        ) (B.attrNames sources)
    );

    getPath = path: set: B.foldl' (value: name: value.${name}) set path;

    invalidNamespace = B.map (entry: B.concatStringsSep "." entry.path) (
        B.filter (
            entry:
            let
                result = B.tryEval (getPath entry.path sources);
            in
            !(result.success && isFunction result.value)
        ) namespaceDocs
    );

    invalidNamespaceDocs = B.map (entry: B.concatStringsSep "." entry.path) (
        B.filter (entry: !isDoc (getPath entry.path rstd.api.modules)) namespaceDocs
    );

    describe = kind: names: B.map (name: "API ${kind}: ${name}") names;
in
describe "missing direct documentation" missingDirect
++ describe "stale direct documentation" staleDirect
++ describe "invalid direct metadata" invalidDirect
++ describe "missing namespace documentation" missingNamespace
++ describe "invalid namespace documentation" invalidNamespace
++ describe "invalid namespace metadata" invalidNamespaceDocs
