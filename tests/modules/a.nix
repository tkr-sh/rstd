# preludeModules fixture: a function module that imports a file and a directory.
{ x, ... }:
{
    imports = [
        ./b.nix
        ./sub
    ];
    value = x |> splitOnce "," |> unwrap |> fst;
    imported = (import ./utils.nix).shout "hi";
    importedNested = ((import ./utils.nix).nested { }).value4;
}
