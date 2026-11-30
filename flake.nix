{
    description = "rstd — Rust's std, in Nix";

    outputs = { self }: {
        lib = import ./.;
    };
}
