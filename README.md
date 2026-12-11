<h1 style="text-align: center" align="center"><code>rstd</code></h1>

<h3 align="center">
Rust's <code>std</code>, in Nix 🦀❄️
</h3>

Rust's standard-library vocabulary in Nix: Nix's own camelCase style and plain data (lists, attrsets, strings), built for the `|>` pipe operator.

```nix
let
  input = readToString ./input.txt;
  columns = input
    |> lines
    |> map (l: l |> splitWhitespace |> map (parseInt * unwrap))
    |> unzip;
  left = columns |> first |> sort;
  right = columns |> last |> sort;
  freq = right |> counts;                 # a plain attrset: { "3" = 3; "4" = 1; ... }
in {
  part1 = left |> zip right |> map (unpack (a: b: a |> absDiff b)) |> sum;
  part2 = left |> map (x: x * (freq |> get x |> unwrapOr 0)) |> sum;
}
```

## Setup

Pipes are still experimental, so turn them on in `~/.config/nix/nix.conf`:

```
experimental-features = nix-command flakes pipe-operators
```

```sh
nix-instantiate --eval --strict -E '(import ./rstd).run ./day01.nix'
# or, with the flake:
nix eval --impure --expr '(builtins.getFlake "path:/abs/path/rstd").lib.run ./day01.nix'
```

## Modules and the prelude

Every function lives in a module, and the prelude flattens them all:

| Module | Example | With `run` / `prelude` |
|---|---|---|
| `str` | `str.splitOnce ","` | `splitOnce ","` |
| `iter` (lists, slices, iterators) | `iter.filterMap f` | `filterMap f` |
| `attrs` (HashMap API on attrsets) | `attrs.containsKey "k"` | `containsKey "k"` |
| `Option` / `Result` | `Option.unwrapOr 0` | `unwrapOr 0` |
| `ControlFlow` | `ControlFlow.continueValue cf` | `continueValue cf` |
| `char` | `char.toDigit 10` | `toDigit 10` |
| `int` / `float` | `int.remEuclid 7` | `remEuclid 7` |
| `re` (regex) | `re.capturesIter "..."` | `capturesIter "..."` |

There are two ways to get the prelude:

- **`rstd.run ./day01.nix`** (recommended). It uses `scopedImport`, so the file sees every name directly.
- **`with rstd.prelude; ...`** works too. Nix's `with` can't shadow built-ins, though, so `map` stays `builtins.map` there. That's fine for lists; for Options, use `Option.map`. The operator hooks below (`*` and unary `-`) are built-in operators, so they also need lexical bindings — add one line:
  ```nix
  let inherit (rstd.prelude) __mul __sub; in
  with rstd.prelude;
  ...
  ```

Modules stay reachable from the prelude (`str.find`, `iter.len`, `attrs.get`…) for when you want to be explicit. `iter` works both as the module and as the method: `iter.filterMap f xs` and `xs |> iter` are both valid.

## In a flake, NixOS or home-manager

For a flake, either load a file with `run` (`outputs = inputs: inputs.rstd.lib.run ./outputs.nix inputs;`) or write everything inline after `let inherit (rstd.lib.prelude) map __sub __mul; in with rstd.lib.prelude;`. Add `nixConfig.extra-experimental-features = [ "pipe-operators" ];` so people without pipes enabled can still evaluate it.

For a NixOS configuration, `preludeModules` gives the prelude to every module file at once:

```nix
nixosConfigurations.box = nixpkgs.lib.nixosSystem {
  system = "x86_64-linux";
  modules = rstd.lib.preludeModules ./. [ ./configuration.nix ];
};
```

`configuration.nix`, and every file it `imports` at any depth (plain files, directories, attrset modules), can then use rstd names directly, with nothing to add to each file. Helper files loaded with a plain `import ./utils` (inside a `let`, say) get the prelude too, as do their own imports. It works the same for home-manager, nix-darwin or any other `evalModules`. Only files under the root you pass (`./.`) are affected: modules from nixpkgs or other flakes load as usual. Imports must be paths (`./foo.nix`); a string like `"${./foo.nix}"` loads without the prelude.

## Structured API documentation

`rstd.api` documents every public callable prelude entry with its module, curried signature, description, and example:

```nix
(import ./rstd).api.parseInt
# {
#   module = "str";
#   signature = "parseInt : string -> Result int string";
#   description = "Parse a whole-string signed decimal integer with optional leading zeroes.";
#   example = ''"42" |> parseInt  # => Ok 42'';
# }
```

Namespace-only additions live under `rstd.api.modules`, such as `rstd.api.modules.regex.find` and `rstd.api.modules.float.sqrt`. Every function has an example, and the test suite checks that public functions cannot be added or renamed without updating this reference.

## The one rule: `self` goes last

Every method takes its receiver as the **last** argument, so pipes read like Rust method chains:

| Rust | rstd |
|---|---|
| `v.iter().map(f).sum()` | `v \|> map f \|> sum` |
| `s.split_once(", ")` | `s \|> splitOnce ", "` |
| `x.pow(2)` | `x \|> pow 2` |
| `-x` | `x \|> neg` |
| `a.cmp(&b)` | `a \|> cmp b` |
| `m.get(&k).copied().unwrap_or(0)` | `m \|> get k \|> unwrapOr 0` |
| `*m.entry(k).or_insert(0) += 1` | `m \|> andModifyOrInsert k (n: n + 1) 1` |
| `v.windows(2)` | `v \|> windows 2` |
| `x % m` (Nix has no `%`!) | `x \|> rem m` |
| `&s[a..b]` | `s \|> slice a b` |
| `(0..n)` / `(a..=b)` | `range 0 n` / `rangeInclusive a b` |
| `vec![x; n]` | `repeatN x n` |
| `\|(i, x)\| ...` | `unpack (i: x: ...)` (tuples are 2-element lists) |
| `dbg!(x)` | `x \|> dbg` |
| `assert_eq!(x, 5)` | `x \|> assertEq 5` (returns `x`) |
| `panic!` / `todo!` / `unreachable!` | `panic "msg"` / `todo` / `unreachable` |
| `Ordering::Less` | `Less` (Orderings are the ints -1/0/1) |
| `.collect::<Result<Vec<_>,_>>()` | `collectResult` |
| `.collect::<HashMap<_,_>>()` | `collectAttrs` (from `[k v]` pairs) |

For strings, use Nix itself: `"${toString x} items"` and `toString`.

Functions also compose with `*`, using Nix's hidden `__mul` hook: `(parseInt * unwrap) "42"` is `unwrap (parseInt "42")`, and it chains left-to-right: `(parseInt * unwrap * (x: x + 1)) "41"`. So `map (parseInt * unwrap)` works. Numeric `*` is unchanged; mixing a function with a non-function panics. This needs `__mul` in lexical scope, so use `run`, or the `let inherit (rstd.prelude) __mul; in` line shown above when using `with`.

Unary `-` unwraps through the hidden `__sub` hook: `(-parseInt) "42"` is `unwrap (parseInt "42")`, and it works in a pipe (`"42" |> (-parseInt)`) or alongside `*` (`((-parseInt) * (x: x + 1)) "41"`). Keep the parentheses: `-parseInt "42"` parses as `-(parseInt "42")`. Numeric `-` is unchanged; subtracting two functions, or mixing a function with a non-function, panics. Like `__mul`, this needs `__sub` in lexical scope.

Names are **polymorphic** where Rust has the same name on several types. They dispatch on the receiver, like a trait: `len`, `isEmpty`, `get`, `contains`, `iter`, `map`, `filter`, `flatten`, `andThen`, `unwrap`, `unwrapOr`, `find`, `split`, `startsWith`, `take`, `skip`, `rev`, `insert`, `remove`, `extend`, `retain`, `concat`, `join`, and `min`/`max`. On the wrong type you get:

```
panicked: no method named `len` found for `Option` (it has one for: list, set, string)
```

## Maps are just attrsets

There's no HashMap type: `get`, `insert`, `remove`, `containsKey`, `keys`, `values`, `iter`, `extend`, `retain`, `andModifyOrInsert`, `orInsert` and `mapValues` work on ordinary attrsets, so `.`, `?`, `//` and `mapAttrs` all keep working too.

Keys are converted for you: strings stay as they are, ints become `"12"`, and anything else becomes its JSON. So positions work as keys:

```nix
m = collectAttrs [ [ [ 0 0 ] "a" ] [ [ 1 1 ] "d" ] ];   # { "[0,0]" = "a"; "[1,1]" = "d"; }
m |> get [ 1 1 ]                                       # Some "d"
m |> containsKey [ 2 2 ]                               # false
```

Bulk builders: `collectAttrs` (from `[k v]` pairs), `counts`, `countsBy f`, `groupBy f`.

## Sets are just lists

There's no HashSet type either. These functions treat lists as sets; each runs in O(n log n) and keeps the original order: `unique`, `allUnique` (alias `isUnique`), `union`, `intersection`, `difference`, `symmetricDifference`, `isSubset`, `isSuperset`, `isDisjoint`, plus `contains`. For repeated O(1) membership checks, use `keySet xs`, which returns an attrset you test with `?`.

## What's in it

- **Option / Result**: `Some`, `None`, `Ok`, `Err`, `isSome(And)`, `unwrap`, `expect`, `unwrapOr(Else)`, `map`, `mapOr`, `mapErr`, `andThen`, `or_`, `orElse` (`or` is reserved in Nix), `ok`, `err`, `okOr`, `filter`, `zip`, `xor`, `flatten`, `match { Some = v: …; None = …; }`, `catchUnwind`.
- **ControlFlow**: `Break`, `Continue`, `isBreak`, `isContinue`, `breakValue`, `continueValue`, `breakOk`, `continueOk`, `mapBreak`, `mapContinue`, `intoValue`.
- **Iterator / slice / Vec** (on lists): `map filter filterMap flatMap flatten enumerate zip unzip chain take skip takeWhile skipWhile mapWhile stepBy scan successors fold tryFold reduce sum product count min max minBy(Key) maxBy(Key) position rposition find findMap any all partition windows chunks chunksExact chunkBy split splitAt splitFirst splitLast first firstOpt last lastOpt get contains startsWith endsWith join concat repeat rev sort sortBy sortByKey dedup dedupByKey binarySearch isSorted rotateLeft rotateRight swap push insert remove extend retain truncate times`, plus `set i x` for `v[i] = x`. There are also itertools-style `combinations`, `permutations`, `cartesianProduct` and `tupleWindows`.
- **str**: `lines split splitWhitespace splitOnce rsplitOnce splitn splitTerminator trim trimStart trimEnd trimMatches stripPrefix stripSuffix find rfind contains startsWith endsWith take skip replace replacen chars charIndices bytes matches matchIndices toUppercase toLowercase repeat len parseInt parseFloat parseBool`. Patterns are literal strings or char predicates (`split isAsciiDigit`), like Rust.
- **char** (1-character strings): `isAsciiDigit isAlphabetic isAlphanumeric isWhitespace isUppercase isLowercase isAsciiPunctuation toDigit fromDigit asU32 fromU32`.
- **int / float**: `abs neg add sub mul div pow rem remEuclid divEuclid absDiff signum isqrt ilog ilog2 ilog10 gcd lcm checkedDiv clamp bitand bitor bitxor shl shr countOnes trailingZeros fromBool fromStrRadix toStrRadix`, plus `int.MAX`, `int.MIN`, `float.sqrt`, `float.floor`, `float.round`.
- **regex** (regex-crate style): `capturesIter captures findIter isMatch replaceAll`, plus `re.find` and `re.split`.

## Nix-isms to know

- **No mutation.** "Mutating" functions (`push`, `insert`, `sort`, etc.) return a new value.
- **Inserting one at a time is O(n).** Attrsets copy on update, so a loop inserting one key at a time is O(n²). Build in bulk instead (`collectAttrs`, `counts`, `groupBy`). For graph search, `builtins.genericClosure` is the fast, recursion-free tool.
- **Recursion depth.** Use `fold` or `successors` for long loops. They don't recurse.
- **Laziness is free.** `unwrapOr expensive` only evaluates `expensive` when it's needed.
- **Lists are not lazy iterators.** Infinite iterators (`cycle`, unbounded `successors`) don't terminate.

## Tests

```sh
nix-instantiate --eval --strict tests      # "all 203 tests passed"
```
