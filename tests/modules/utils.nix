# preludeModules fixture: a helper file loaded with a plain `import`.
{
    shout = s: s |> toUppercase;
    nested = import ./sub/c.nix;
}
