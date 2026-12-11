# preludeModules fixture: a directory module with a nested import.
{ ... }:
{
    imports = [ ./c.nix ];
    value3 = [ "1" "2" ] |> map (-parseInt) |> sum;
} 
