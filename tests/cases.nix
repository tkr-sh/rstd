# Evaluated with the prelude in scope via `run` (see tests/run.sh).
# Each case: [ got want ]
{
    # --- Option / Result ---
    optMap = [
        (Some 2 |> map (x: x * 10) |> unwrap)
        20
    ];
    optNone = [
        (None |> map (x: x * 10) |> unwrapOr 7)
        7
    ];
    optAndThen = [
        (Some 4 |> andThen (x: if x > 3 then Some x else None) |> isSome)
        true
    ];
    optMatch = [
        (
            Some 3
            |> match {
                Some = v: "got ${toString v}";
                None = "nothing";
            }
        )
        "got 3"
    ];
    optOkOr = [
        (None |> okOr "boom" |> unwrapErr)
        "boom"
    ];
    optZip = [
        (Some 1 |> zip (Some "a"))
        (Some [
            1
            "a"
        ])
    ];
    resMap = [
        ("12" |> parseInt |> map (x: x + 1))
        (Ok 13)
    ];
    resErr = [
        ("1x" |> parseInt |> isErr)
        true
    ];
    resMapErr = [
        (
            "x"
            |> parseInt
            |> mapErr (_: "bad")
            |> err
        )
        (Some "bad")
    ];
    resCollect = [
        (
            [
                "1"
                "2"
                "3"
            ]
            |> map parseInt
            |> collectResult
        )
        (Ok [
            1
            2
            3
        ])
    ];
    resCollectErr = [
        (
            [
                "1"
                "z"
            ]
            |> map parseInt
            |> collectResult
            |> isErr
        )
        true
    ];
    catch = [
        (catchUnwind (_: None |> unwrap) |> isErr)
        true
    ];

    # --- ControlFlow ---
    controlFlowVariants = [
        [
            (Continue 1 |> isContinue)
            (Break 2 |> isBreak)
            (Continue 1 |> isBreak)
        ]
        [
            true
            true
            false
        ]
    ];
    controlFlowValues = [
        [
            (Continue 3 |> breakValue)
            (Break 4 |> breakValue)
            (Continue 3 |> continueValue)
            (Break 4 |> continueValue)
        ]
        [
            None
            (Some 4)
            (Some 3)
            None
        ]
    ];
    controlFlowResults = [
        [
            (Continue 3 |> breakOk)
            (Break 4 |> breakOk)
            (Continue 3 |> continueOk)
            (Break 4 |> continueOk)
        ]
        [
            (Err 3)
            (Ok 4)
            (Ok 3)
            (Err 4)
        ]
    ];
    controlFlowMap = [
        [
            (Break 2 |> mapBreak (x: x * 10))
            (Continue 3 |> mapBreak (x: x * 10))
            (Continue 3 |> mapContinue (x: x * 10))
            (Break 2 |> mapContinue (x: x * 10))
        ]
        [
            (Break 20)
            (Continue 3)
            (Continue 30)
            (Break 2)
        ]
    ];
    controlFlowIntoValue = [
        [
            (Break 7 |> intoValue)
            (Continue 8 |> intoValue)
        ]
        [
            7
            8
        ]
    ];

    # --- parseInt / parseFloat ---
    parseNeg = [
        ("-042" |> parseInt |> unwrap)
        (-42)
    ];
    parsePlus = [
        ("+7" |> parseInt |> unwrap)
        7
    ];
    parseZero = [
        ("000" |> parseInt |> unwrap)
        0
    ];
    parseWs = [
        (" 1" |> parseInt |> isErr)
        true
    ];
    parseFloat = [
        ("-1.5e2" |> parseFloat |> unwrap)
        (-150.0)
    ];
    parseFloatDot = [
        (".5" |> parseFloat |> unwrap)
        0.5
    ];
    radixBin = [
        ("1011" |> fromStrRadix 2 |> unwrap)
        11
    ];
    radixOct = [
        ("377" |> fromStrRadix 8 |> unwrap)
        255
    ];
    radixHex = [
        ("ff" |> fromStrRadix 16 |> unwrap)
        255
    ];
    toStrRadixBin = [
        (45 |> toStrRadix 2)
        "101101"
    ];
    toStrRadixOct = [
        (255 |> toStrRadix 8)
        "377"
    ];
    toStrRadixHex = [
        (255 |> toStrRadix 16)
        "ff"
    ];
    toStrRadixHexBig = [
        (3735928559 |> toStrRadix 16)
        "deadbeef"
    ];
    toStrRadixNegBin = [
        ((-10) |> toStrRadix 2)
        "-1010"
    ];
    toStrRadixNegOct = [
        ((-8) |> toStrRadix 8)
        "-10"
    ];
    toStrRadixNegHex = [
        ((-255) |> toStrRadix 16)
        "-ff"
    ];
    toStrRadixZero = [
        (0 |> toStrRadix 2)
        "0"
    ];
    toStrRadixBase36 = [
        (35 |> toStrRadix 36)
        "z"
    ];
    toStrRadixRoundTrip = [
        ("deadbeef" |> fromStrRadix 16 |> map (toStrRadix 16) |> unwrap)
        "deadbeef"
    ];

    # --- str ---
    lines = [
        ("a\nb\r\nc\n" |> lines)
        [
            "a"
            "b"
            "c"
        ]
    ];
    linesEmpty = [
        ("" |> lines)
        [ ]
    ];
    split = [
        ("a,b,,c" |> split ",")
        [
            "a"
            "b"
            ""
            "c"
        ]
    ];
    splitRegexChars = [
        ("1.2.3" |> split ".")
        [
            "1"
            "2"
            "3"
        ]
    ];
    splitPred = [
        ("a1b22c" |> split isAsciiDigit)
        [
            "a"
            "b"
            ""
            "c"
        ]
    ];
    splitWs = [
        ("  12   34\n5 " |> splitWhitespace)
        [
            "12"
            "34"
            "5"
        ]
    ];
    splitOnce = [
        ("key: value: x" |> splitOnce ": ")
        (Some [
            "key"
            "value: x"
        ])
    ];
    rsplitOnce = [
        ("a.b.c" |> rsplitOnce ".")
        (Some [
            "a.b"
            "c"
        ])
    ];
    splitOnceNone = [
        ("abc" |> splitOnce ",")
        None
    ];
    splitn = [
        ("a b c d" |> splitn 2 " ")
        [
            "a"
            "b c d"
        ]
    ];
    trim = [
        ("  hi there \n" |> trim)
        "hi there"
    ];
    trimStart = [
        ("  x " |> trimStart)
        "x "
    ];
    trimMatches = [
        ("xxhixx" |> trimMatches "x")
        "hi"
    ];
    stripPrefix = [
        ("Game 12" |> stripPrefix "Game " |> unwrap)
        "12"
    ];
    findStr = [
        ("hello" |> find "ll")
        (Some 2)
    ];
    rfindStr = [
        ("abcabc" |> rfind "bc")
        (Some 4)
    ];
    findNone = [
        ("hello" |> find "z")
        None
    ];
    containsStr = [
        ("hello" |> contains "ell")
        true
    ];
    chars = [
        ("abc" |> chars)
        [
            "a"
            "b"
            "c"
        ]
    ];
    revStr = [
        ("abc" |> rev)
        "cba"
    ];
    upper = [
        ("aBc" |> toUppercase)
        "ABC"
    ];
    replace = [
        ("a-b-c" |> replace "-" "+")
        "a+b+c"
    ];
    replacen = [
        ("a-b-c-d" |> replacen "-" "+" 2)
        "a+b+c-d"
    ];
    repeatStr = [
        ("ab" |> repeat 3)
        "ababab"
    ];
    matches = [
        ("abababa" |> matches "aba" |> count)
        2
    ];
    matchIndices = [
        ("a,b,c" |> matchIndices ",")
        [
            [
                1
                ","
            ]
            [
                3
                ","
            ]
        ]
    ];
    strGet = [
        ("abc" |> get 1)
        (Some "b")
    ];
    strSlice = [
        ("hello" |> slice 1 3)
        "el"
    ];
    strTake = [
        ("hello" |> take 2)
        "he"
    ];
    strTakeBig = [
        ("hello" |> take 30)
        "hello"
    ];
    strSkip = [
        ("hello" |> skip 2)
        "llo"
    ];
    strSkipBig = [
        ("hello" |> skip 30)
        ""
    ];
    lenStr = [
        ("héllo" |> len)
        6
    ]; # bytes, like Rust
    bytes = [
        ("AZ" |> bytes)
        [
            65
            90
        ]
    ];

    # --- char ---
    toDigit = [
        ("7" |> toDigit 10)
        (Some 7)
    ];
    toDigitHex = [
        ("F" |> toDigit 16)
        (Some 15)
    ];
    toDigitNone = [
        ("z" |> toDigit 10)
        None
    ];
    asU32 = [
        ("a" |> asU32)
        97
    ];
    fromU32 = [
        (fromU32 65)
        (Some "A")
    ];
    isAlpha = [
        (
            [
                "a"
                "1"
                " "
                "Z"
            ]
            |> map isAlphabetic
        )
        [
            true
            false
            false
            true
        ]
    ];

    # --- iter ---
    range = [
        (range 0 5)
        [
            0
            1
            2
            3
            4
        ]
    ];
    rangeInc = [
        (rangeInclusive 1 3)
        [
            1
            2
            3
        ]
    ];
    rangeStep = [
        (rangeStep 0 10 3)
        [
            0
            3
            6
            9
        ]
    ];
    sum = [
        (range 1 101 |> sum)
        5050
    ];
    product = [
        (
            [
                1
                2
                3
                4
            ]
            |> product
        )
        24
    ];
    fold = [
        (
            [
                1
                2
                3
            ]
            |> fold 10 (acc: x: acc + x)
        )
        16
    ];
    tryFoldBreak = [
        (
            [
                1
                2
                3
                4
            ]
            |> tryFold 0 (acc: x: if x == 3 then Break acc else Continue (acc + x))
        )
        (Break 3)
    ];
    tryFoldContinue = [
        (
            [
                1
                2
                3
            ]
            |> tryFold 0 (acc: x: Continue (acc + x))
        )
        (Continue 6)
    ];
    tryFoldEmpty = [
        ([ ] |> tryFold 0 (acc: x: Continue (acc + x)))
        (Continue 0)
    ];
    tryFoldOption = [
        (
            [
                1
                2
                3
            ]
            |> tryFold 0 (acc: x: if x == 2 then None else Some (acc + x))
        )
        None
    ];
    tryFoldResult = [
        (
            [
                1
                2
                3
            ]
            |> tryFold 0 (acc: x: if x == 2 then Err "boom" else Ok (acc + x))
        )
        (Err "boom")
    ];
    tryFoldResultOk = [
        (
            [
                1
                2
                3
            ]
            |> tryFold 0 (acc: x: Ok (acc + x))
        )
        (Ok 6)
    ];
    reduce = [
        (
            [
                3
                1
                2
            ]
            |> reduce (a: b: a * b)
        )
        (Some 6)
    ];
    minIter = [
        (
            [
                3
                1
                2
            ]
            |> min
        )
        (Some 1)
    ];
    maxIter = [
        ([ ] |> max)
        None
    ];
    minCmp = [
        (min 3 8)
        3
    ];
    maxCmp = [
        (max 3 8)
        8
    ];
    maxByKey = [
        (
            [
                "a"
                "ccc"
                "bb"
            ]
            |> maxByKey len
        )
        (Some "ccc")
    ];
    minBy = [
        (
            [
                5
                3
                9
            ]
            |> minBy (a: b: b |> cmp a)
        )
        (Some 9)
    ];
    filterMap = [
        (
            [
                "1"
                "x"
                "3"
            ]
            |> filterMap (s: s |> parseInt |> ok)
        )
        [
            1
            3
        ]
    ];
    flatMap = [
        (
            [
                1
                2
            ]
            |> flatMap (x: [
                x
                x
            ])
        )
        [
            1
            1
            2
            2
        ]
    ];
    flattenOpt = [
        (
            [
                (Some 1)
                None
                (Some 3)
            ]
            |> flatten
        )
        [
            1
            3
        ]
    ];
    enumerate = [
        (
            [
                "a"
                "b"
            ]
            |> enumerate
            |> map (unpack (i: c: "${toString i}${c}"))
        )
        [
            "0a"
            "1b"
        ]
    ];
    zip = [
        (
            [
                1
                2
                3
            ]
            |> zip [
                "a"
                "b"
            ]
        )
        [
            [
                1
                "a"
            ]
            [
                2
                "b"
            ]
        ]
    ];
    unzip = [
        (
            [
                [
                    1
                    "a"
                ]
                [
                    2
                    "b"
                ]
            ]
            |> unzip
        )
        [
            [
                1
                2
            ]
            [
                "a"
                "b"
            ]
        ]
    ];
    windows = [
        (
            [
                1
                2
                3
                4
            ]
            |> windows 2
        )
        [
            [
                1
                2
            ]
            [
                2
                3
            ]
            [
                3
                4
            ]
        ]
    ];
    chunks = [
        (
            [
                1
                2
                3
                4
                5
            ]
            |> chunks 2
        )
        [
            [
                1
                2
            ]
            [
                3
                4
            ]
            [ 5 ]
        ]
    ];
    take = [
        (range 0 10 |> take 3)
        [
            0
            1
            2
        ]
    ];
    skip = [
        (range 0 5 |> skip 3)
        [
            3
            4
        ]
    ];
    skipBig = [
        (range 0 5 |> skip 30)
        [ ]
    ];
    takeWhile = [
        (
            [
                1
                2
                5
                1
            ]
            |> takeWhile (x: x < 3)
        )
        [
            1
            2
        ]
    ];
    skipWhile = [
        (
            [
                1
                2
                5
                1
            ]
            |> skipWhile (x: x < 3)
        )
        [
            5
            1
        ]
    ];
    stepBy = [
        (range 0 7 |> stepBy 3)
        [
            0
            3
            6
        ]
    ];
    chain = [
        (
            [ 1 ]
            |> chain [
                2
                3
            ]
        )
        [
            1
            2
            3
        ]
    ];
    position = [
        (
            [
                5
                6
                7
            ]
            |> position (x: x == 7)
        )
        (Some 2)
    ];
    positionNone = [
        (
            [
                5
                6
                7
            ]
            |> position (x: x == 9)
        )
        None
    ];
    positionValue = [
        (
            [
                5
                6
                7
            ]
            |> position 6
        )
        (Some 1)
    ];
    positionValueNone = [
        (
            [
                5
                6
                7
            ]
            |> position 9
        )
        None
    ];
    positionStr = [
        ("abcabc" |> position "bc")
        (Some 1)
    ];
    positionStrPredicate = [
        ("abc" |> position (c: c == "b"))
        (Some 1)
    ];
    findList = [
        (
            [
                5
                6
                7
            ]
            |> find (x: x > 5)
        )
        (Some 6)
    ];
    findMap = [
        (
            [
                "a"
                "4"
                "5"
            ]
            |> findMap (s: s |> parseInt |> ok)
        )
        (Some 4)
    ];
    anyAll = [
        [
            (
                [
                    1
                    2
                ]
                |> any (x: x > 1)
            )
            (
                [
                    1
                    2
                ]
                |> all (x: x > 1)
            )
        ]
        [
            true
            false
        ]
    ];
    count = [
        (range 0 10 |> filter (x: rem 2 x == 0) |> count)
        5
    ];
    partition = [
        (range 0 6 |> partition (x: rem 2 x == 0))
        [
            [
                0
                2
                4
            ]
            [
                1
                3
                5
            ]
        ]
    ];
    sort = [
        (
            [
                3
                1
                2
            ]
            |> sort
        )
        [
            1
            2
            3
        ]
    ];
    sortByKey = [
        (
            [
                "ccc"
                "a"
                "bb"
            ]
            |> sortByKey len
        )
        [
            "a"
            "bb"
            "ccc"
        ]
    ];
    sortByDesc = [
        (
            [
                3
                1
                2
            ]
            |> sortBy (a: b: a |> cmp b |> reverse)
        )
        [
            3
            2
            1
        ]
    ];
    sortTuples = [
        (
            [
                [
                    2
                    "a"
                ]
                [
                    1
                    "z"
                ]
                [
                    1
                    "b"
                ]
            ]
            |> sort
        )
        [
            [
                1
                "b"
            ]
            [
                1
                "z"
            ]
            [
                2
                "a"
            ]
        ]
    ];
    thenWith = [
        (
            [
                [
                    1
                    2
                ]
                [
                    1
                    1
                ]
                [
                    0
                    9
                ]
            ]
            |> sortBy (a: b: (fst a |> cmp (fst b)) |> thenWith (_: snd b |> cmp (snd a)))
        )
        [
            [
                0
                9
            ]
            [
                1
                2
            ]
            [
                1
                1
            ]
        ]
    ];
    dedup = [
        (
            [
                1
                1
                2
                2
                1
            ]
            |> dedup
        )
        [
            1
            2
            1
        ]
    ];
    revList = [
        (
            [
                1
                2
                3
            ]
            |> rev
        )
        [
            3
            2
            1
        ]
    ];
    firstLast = [
        [
            (
                [
                    1
                    2
                    3
                ]
                |> first
            )
            (
                [
                    1
                    2
                    3
                ]
                |> last
            )
        ]
        [
            1
            3
        ]
    ];
    firstLastOpt = [
        [
            (
                [
                    1
                    2
                    3
                ]
                |> firstOpt
            )
            (
                [
                    1
                    2
                    3
                ]
                |> lastOpt
            )
            ([ ] |> firstOpt)
            ([ ] |> lastOpt)
        ]
        [
            (Some 1)
            (Some 3)
            None
            None
        ]
    ];
    firstEmptyPanics = [
        (catchUnwind (_: [ ] |> first) |> isErr)
        true
    ];
    getList = [
        [
            (
                [
                    1
                    2
                    3
                ]
                |> get 1
            )
            (
                [
                    1
                    2
                    3
                ]
                |> get 5
            )
        ]
        [
            (Some 2)
            None
        ]
    ];
    containsList = [
        (
            [
                1
                2
                3
            ]
            |> contains 2
        )
        true
    ];
    join = [
        (
            [
                "a"
                "b"
            ]
            |> join ", "
        )
        "a, b"
    ];
    concat = [
        (
            [
                [ 1 ]
                [
                    2
                    3
                ]
            ]
            |> concat
        )
        [
            1
            2
            3
        ]
    ];
    concatStr = [
        (
            [
                "a"
                "b"
            ]
            |> concat
        )
        "ab"
    ];
    splitList = [
        (
            [
                1
                0
                2
                3
                0
                4
            ]
            |> split (x: x == 0)
        )
        [
            [ 1 ]
            [
                2
                3
            ]
            [ 4 ]
        ]
    ];
    chunkBy = [
        (
            [
                1
                1
                2
                3
                3
                3
            ]
            |> chunkBy (a: b: a == b)
        )
        [
            [
                1
                1
            ]
            [ 2 ]
            [
                3
                3
                3
            ]
        ]
    ];
    rotate = [
        (
            [
                1
                2
                3
                4
            ]
            |> rotateLeft 1
        )
        [
            2
            3
            4
            1
        ]
    ];
    rotateR = [
        (
            [
                1
                2
                3
                4
            ]
            |> rotateRight 1
        )
        [
            4
            1
            2
            3
        ]
    ];
    swap = [
        (
            [
                1
                2
                3
            ]
            |> swap 0 2
        )
        [
            3
            2
            1
        ]
    ];
    insertVec = [
        (
            [
                1
                3
            ]
            |> insert 1 2
        )
        [
            1
            2
            3
        ]
    ];
    removeVec = [
        (
            [
                1
                2
                3
            ]
            |> remove 1
        )
        [
            1
            3
        ]
    ];
    push = [
        ([ 1 ] |> push 2)
        [
            1
            2
        ]
    ];
    binarySearch = [
        [
            (
                [
                    1
                    3
                    5
                ]
                |> binarySearch 3
            )
            (
                [
                    1
                    3
                    5
                ]
                |> binarySearch 4
            )
        ]
        [
            (Ok 1)
            (Err 2)
        ]
    ];
    scan = [
        (
            [
                1
                2
                3
            ]
            |> scan 0 (a: b: a + b)
        )
        [
            1
            3
            6
        ]
    ];
    successors = [
        (successors (Some 1) (x: if x < 100 then Some (x * 3) else None))
        [
            1
            3
            9
            27
            81
            243
        ]
    ];
    successorsDeep = [
        (successors (Some 0) (x: if x < 100000 then Some (x + 1) else None) |> len)
        100001
    ];
    mapWhile = [
        (
            [
                "1"
                "2"
                "x"
                "3"
            ]
            |> mapWhile (s: s |> parseInt |> ok)
        )
        [
            1
            2
        ]
    ];
    repeatN = [
        (repeatN "x" 3)
        [
            "x"
            "x"
            "x"
        ]
    ];
    times = [
        (3 |> times (i: i * i))
        [
            0
            1
            4
        ]
    ];
    timesNonPositive = [
        [
            ((-2) |> times (i: i))
            (0 |> times (i: i))
        ]
        [
            [ ]
            [ ]
        ]
    ];

    # --- num ---
    rem = [
        [
            (rem 3 (-7))
            (remEuclid 3 (-7))
            (divEuclid 3 (-7))
        ]
        [
            (-1)
            2
            (-3)
        ]
    ];
    pow = [
        (2 |> pow 10)
        1024
    ];
    abs = [
        (abs (-5))
        5
    ];
    neg = [
        [
            (5 |> neg)
            ((-5) |> neg)
        ]
        [
            (-5)
            5
        ]
    ];
    arithmetic = [
        [
            (5 |> add 3)
            (5 |> sub 3)
            (5 |> mul 3)
            (7 |> div 2)
        ]
        [
            8
            2
            15
            3
        ]
    ];
    arithmeticFloat = [
        (7.5 |> div 2.5)
        3.0
    ];
    comparisonOps = [
        [
            (1 |> lt 2)
            (2 |> le 2)
            (3 |> gt 2)
            (2 |> ge 2)
            (1 |> ne 2)
            (1 |> eq 1)
        ]
        [
            true
            true
            true
            true
            true
            true
        ]
    ];
    logicalNot = [
        [
            (true |> not)
            (false |> not)
        ]
        [
            false
            true
        ]
    ];
    absDiff = [
        (3 |> absDiff 10)
        7
    ];
    fromBool = [
        (
            [
                true
                false
                true
            ]
            |> map fromBool
        )
        [
            1
            0
            1
        ]
    ];
    gcdLcm = [
        [
            (gcd 12 18)
            (lcm 4 6)
        ]
        [
            6
            12
        ]
    ];
    isqrt = [
        [
            (isqrt 99)
            (isqrt 100)
        ]
        [
            9
            10
        ]
    ];
    ilog10 = [
        (ilog10 12345)
        4
    ];
    signum = [
        (signum (-9))
        (-1)
    ];
    clamp = [
        (15 |> clamp 0 10)
        10
    ];
    bits = [
        [
            (bitand 12 10)
            (bitxor 12 10)
            (shl 3 1)
            (shr 1 (-5))
            (countOnes 255)
        ]
        [
            8
            6
            8
            (-3)
            8
        ]
    ];
    intmax = [
        int.MAX
        9223372036854775807
    ];
    float = [
        [
            (float.sqrt 2.0 > 1.414)
            (float.floor 2.7)
            (float.round (-2.5))
        ]
        [
            true
            2
            (-3)
        ]
    ];
    cmp = [
        [
            (1 |> cmp 2)
            (2 |> cmp 2)
            (3 |> cmp 2)
        ]
        [
            Less
            Equal
            Greater
        ]
    ];

    # --- attrsets as maps ---
    attrsGet = [
        ({ a = 1; } |> get "a")
        (Some 1)
    ];
    # nixpkgs tags attrsets with its own `_type`s ("pkgs", "option", ...): still maps
    attrsForeignType = [
        [
            ({ _type = "pkgs"; jq = 1; } |> get "jq")
            ({ _type = "option"; } |> len)
        ]
        [
            (Some 1)
            1
        ]
    ];
    attrsGetMissing = [
        ({ a = 1; } |> get "b")
        None
    ];
    attrsInsert = [
        ({ } |> insert "a" 1 |> insert "b" 2)
        {
            a = 1;
            b = 2;
        }
    ];
    attrsIntKey = [
        ({ } |> insert 5 "x" |> get 5)
        (Some "x")
    ];
    attrsTupleKey = [
        (
            collectAttrs [
                [
                    [
                        0
                        0
                    ]
                    "x"
                ]
                [
                    [
                        1
                        2
                    ]
                    "y"
                ]
            ]
            |> get [
                1
                2
            ]
        )
        (Some "y")
    ];
    attrsTupleIsPlain = [
        (collectAttrs [
            [
                [
                    1
                    2
                ]
                "y"
            ]
        ])
        { "[1,2]" = "y"; }
    ];
    attrsLastWins = [
        (
            collectAttrs [
                [
                    "k"
                    1
                ]
                [
                    "k"
                    2
                ]
            ]
            |> get "k"
        )
        (Some 2)
    ];
    attrsLen = [
        (
            {
                a = 1;
                b = 2;
            }
            |> len
        )
        2
    ];
    attrsRemove = [
        ({ a = 1; } |> remove "a" |> isEmpty)
        true
    ];
    attrsModify = [
        ({ } |> andModifyOrInsert "x" (n: n + 1) 1 |> andModifyOrInsert "x" (n: n + 1) 1)
        { x = 2; }
    ];
    attrsOrInsert = [
        ({ x = 5; } |> orInsert "x" 0 |> orInsert "y" 0)
        {
            x = 5;
            y = 0;
        }
    ];
    attrsIter = [
        (
            {
                b = 2;
                a = 1;
            }
            |> iter
        )
        [
            [
                "a"
                1
            ]
            [
                "b"
                2
            ]
        ]
    ];
    attrsContainsKey = [
        ({ a = 1; } |> containsKey "a")
        true
    ];
    attrsValues = [
        (
            {
                x = 5;
                y = 6;
            }
            |> values
            |> sum
        )
        11
    ];
    attrsRetain = [
        (
            {
                a = 1;
                b = 2;
            }
            |> retain (k: v: v > 1)
        )
        { b = 2; }
    ];
    attrsExtend = [
        (
            {
                a = 1;
            }
            |> extend { b = 2; }
            |> extend [
                [
                    "c"
                    3
                ]
            ]
        )
        {
            a = 1;
            b = 2;
            c = 3;
        }
    ];
    attrsMapValues = [
        ({ a = 1; } |> mapValues (v: v * 10))
        { a = 10; }
    ];
    attrsNamespaced = [
        ({ a = 1; } |> attrs.get "a" |> unwrap)
        1
    ];
    groupBy = [
        (range 0 6 |> groupBy (x: rem 3 x))
        {
            "0" = [
                0
                3
            ];
            "1" = [
                1
                4
            ];
            "2" = [
                2
                5
            ];
        }
    ];

    # --- set operations on lists ---
    allUnique = [
        [
            (
                [
                    1
                    2
                    3
                ]
                |> allUnique
            )
            (
                [
                    1
                    2
                    1
                ]
                |> isUnique
            )
        ]
        [
            true
            false
        ]
    ];
    setOps = [
        (
            let
                a = [
                    1
                    2
                    3
                ];
                b = [
                    2
                    3
                    4
                ];
            in
            [
                (a |> intersection b)
                (a |> difference b)
                (a |> union b)
                (a |> symmetricDifference b)
            ]
        )
        [
            [
                2
                3
            ]
            [ 1 ]
            [
                1
                2
                3
                4
            ]
            [
                1
                4
            ]
        ]
    ];
    isSubset = [
        [
            (
                [ 1 ]
                |> isSubset [
                    1
                    2
                ]
            )
            (
                [
                    1
                    2
                ]
                |> isSuperset [ 2 ]
            )
            ([ 1 ] |> isDisjoint [ 2 ])
        ]
        [
            true
            true
            true
        ]
    ];
    uniqueTuples = [
        (
            [
                [
                    0
                    1
                ]
                [
                    0
                    1
                ]
                [
                    1
                    0
                ]
            ]
            |> unique
        )
        [
            [
                0
                1
            ]
            [
                1
                0
            ]
        ]
    ];

    # --- regex ---
    reCaps = [
        ("mul(2,4)xmul(3,7)" |> capturesIter "mul\\(([0-9]+),([0-9]+)\\)")
        [
            [
                "mul(2,4)"
                "2"
                "4"
            ]
            [
                "mul(3,7)"
                "3"
                "7"
            ]
        ]
    ];
    reFind = [
        ("ab12cd" |> re.find "[0-9]+")
        (Some "12")
    ];
    reIsMatch = [
        ("abc" |> isMatch "b.")
        true
    ];
    reReplace = [
        ("a1b22" |> replaceAll "[0-9]+" "#")
        "a#b#"
    ];

    # --- itertools-style ---
    combinations = [
        (
            [
                1
                2
                3
            ]
            |> combinations 2
        )
        [
            [
                1
                2
            ]
            [
                1
                3
            ]
            [
                2
                3
            ]
        ]
    ];
    permutations = [
        (
            [
                1
                2
                3
            ]
            |> permutations 3
            |> len
        )
        6
    ];
    cartesian = [
        (
            [
                1
                2
            ]
            |> cartesianProduct [
                "a"
                "b"
            ]
        )
        [
            [
                1
                "a"
            ]
            [
                1
                "b"
            ]
            [
                2
                "a"
            ]
            [
                2
                "b"
            ]
        ]
    ];
    tupleWindows = [
        (
            [
                1
                2
                3
            ]
            |> tupleWindows
        )
        [
            [
                1
                2
            ]
            [
                2
                3
            ]
        ]
    ];

    # --- pipe helper & prelude namespaces ---
    pipe = [
        (pipe "1 2 3" [
            splitWhitespace
            (map parseInt)
            (map unwrap)
            sum
        ])
        6
    ];

    # --- __mul operator hook: function composition via `*` ---
    mulCompose = [
        (((x: x + 1) * (x: x * 2)) 5)
        12
    ];
    mulComposeChain = [
        (((x: x + 1) * (x: x * 2) * (x: x - 3)) 5)
        9
    ];
    mulNumbers = [
        (4 * 2)
        8
    ];
    # --- __sub operator hook: unary `-` unwraps ---
    subUnwrap = [
        ((-parseInt) "42")
        42
    ];
    subUnwrapPipe = [
        ("42" |> (-parseInt))
        42
    ];
    subUnwrapCompose = [
        (((-parseInt) * (x: x + 1)) "41")
        42
    ];
    subNumbers = [
        (4 - 2)
        2
    ];
    subUnaryNumber = [
        (-4)
        (-4)
    ];
    subTwoFunctionsPanic = [
        (builtins.tryEval ((x: x) - (y: y))).success
        false
    ];
    subMixedPanic = [
        (builtins.tryEval (5 - (x: x))).success
        false
    ];
    iterModuleFn = [
        [
            (
                [
                    1
                    2
                ]
                |> iter
            )
            ({ a = 1; } |> iter)
            ("ab" |> iter)
            (iter.filterMap (x: x) [
                (Some 1)
                None
            ])
        ]
        [
            [
                1
                2
            ]
            [
                [
                    "a"
                    1
                ]
            ]
            [
                "a"
                "b"
            ]
            [ 1 ]
        ]
    ];
    namespaced = [
        (
            iter.len [
                1
                2
            ]
            + str.len "abc"
            + (Option.unwrap (Some 1))
        )
        6
    ];
    assertOk = [
        (5 |> assertEq 5)
        5
    ];
}
