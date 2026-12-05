# Structured documentation for rstd's public functions.
#
# Direct callable prelude entries live at the top level. Namespace-only additions
# live under `modules`; flattened names are not duplicated there. Signatures use
# curried `a -> b` notation and put the receiver last, just like the functions.
let
    B = builtins;
    doc = module: signature: description: {
        inherit module signature description;
        example = null;
    };
    examples = {
        abs = "(-5) |> abs  # => 5";
        absDiff = "(10 - 3) |> absDiff 0  # => 7";
        add = "5 |> add 3  # => 8";
        all = "[ true true ] |> all (x: x)  # => true";
        allUnique = "[ 1 2 1 ] |> allUnique  # => false";
        and = "Some 1 |> and (Some 2)  # => Some 2";
        andModifyOrInsert = "{ a = 1; } |> andModifyOrInsert \"a\" (x: x + 1) 0  # => { a = 2; }";
        andThen = "Some 1 |> andThen (x: Some (x + 1))  # => Some 2";
        any = "[ 1 2 3 ] |> any (x: x == 2)  # => true";
        append = "[ 1 2 ] |> append [ 3 4 ]  # => [ 1 2 3 4 ]";
        asFloat = "3 |> asFloat  # => 3.0";
        asStr = "42 |> asStr  # => 42";
        asU32 = "\"A\" |> asU32  # => 65";
        assertEq = "5 |> assertEq 5  # => 5";
        assertNe = "5 |> assertNe 6  # => 5";
        binarySearch = "[ 1 2 3 ] |> binarySearch 2  # => Ok 1";
        binarySearchBy = "[ 1 2 3 ] |> binarySearchBy (x: compare x 2)  # => Ok 1";
        bitand = "12 |> bitand 10  # => 8";
        bitor = "12 |> bitor 10  # => 14";
        bitxor = "12 |> bitxor 10  # => 6";
        Break = "Break 1  # => { _type = \"ControlFlow\"; isBreak = true; value = 1; }";
        breakOk = "Break 1 |> breakOk  # => Ok 1";
        breakValue = "Break 1 |> breakValue  # => Some 1";
        bytes = "\"AB\" |> bytes  # => [ 65 66 ]";
        captures = ''"([a-z]+)([0-9]+)" |> re.captures "abc12"  # => Some [ "abc12" "abc" "12" ]'';
        capturesIter = ''"([0-9]+)" |> re.capturesIter "a1b22"  # => [ [ "1" "1" ] [ "22" "22" ] ]'';
        cartesianProduct = "[ 1 2 ] |> cartesianProduct [ \"a\" \"b\" ]  # => [ [ 1 \"a\" ] [ 1 \"b\" ] [ 2 \"a\" ] [ 2 \"b\" ] ]";
        catchUnwind = "catchUnwind (_: throw \"boom\")  # => Err \"panicked\"";
        chain = "[ 1 2 ] |> chain [ 3 4 ]  # => [ 1 2 3 4 ]";
        charIndices = "\"ab\" |> charIndices  # => [ [ 0 \"a\" ] [ 1 \"b\" ] ]";
        chars = "\"ab\" |> chars  # => [ \"a\" \"b\" ]";
        checkedDiv = "7 |> checkedDiv 0  # => None";
        checkedRem = "7 |> checkedRem 0  # => None";
        checkedSub = "7 |> checkedSub 2  # => Some 5";
        chunkBy = "[ 1 1 2 2 3 ] |> chunkBy (a: b: a == b)  # => [ [ 1 1 ] [ 2 2 ] [ 3 ] ]";
        chunks = "[ 1 2 3 ] |> chunks 2  # => [ [ 1 2 ] [ 3 ] ]";
        chunksExact = "[ 1 2 3 ] |> chunksExact 2  # => [ [ 1 2 ] ]";
        clamp = "15 |> clamp 0 10  # => 10";
        clone = "42 |> clone  # => 42";
        cloned = "42 |> cloned  # => 42";
        cmp = "1 |> cmp 2  # => Less";
        collect = "42 |> collect  # => 42";
        collectAttrs = ''collectAttrs [ [ "a" 1 ] [ "b" 2 ] ]  # => { a = 1; b = 2; }'';
        collectResult = "[ (Ok 1) (Ok 2) ] |> collectResult  # => Ok [ 1 2 ]";
        combinations = "[ 1 2 3 ] |> combinations 2  # => [ [ 1 2 ] [ 1 3 ] [ 2 3 ] ]";
        compare = "2 |> compare 1  # => Greater";
        concat = "[ [ 1 2 ] [ 3 ] ] |> concat  # => [ 1 2 3 ]";
        contains = "[ 1 2 3 ] |> contains 2  # => true";
        containsKey = "{ a = 1; } |> containsKey \"a\"  # => true";
        Continue = "Continue 1  # => { _type = \"ControlFlow\"; isBreak = false; value = 1; }";
        continueOk = "Continue 1 |> continueOk  # => Ok 1";
        continueValue = "Continue 1 |> continueValue  # => Some 1";
        copied = "42 |> copied  # => 42";
        count = "[ 1 2 3 ] |> count  # => 3";
        countOnes = "255 |> countOnes  # => 8";
        counts = ''[ "a" "b" "a" ] |> counts  # => { a = 2; b = 1; }'';
        countsBy = "[ 1 2 3 ] |> countsBy (x: rem 2 x)  # => { \"0\" = 1; \"1\" = 2; }";
        dbg = "42 |> dbg  # traces [dbg] 42 and returns 42";
        dedup = "[ 1 1 2 1 ] |> dedup  # => [ 1 2 1 ]";
        dedupByKey = "[ 1 2 4 5 ] |> dedupByKey (x: rem 2 x)  # => [ 1 2 5 ]";
        difference = "[ 1 2 3 ] |> difference [ 2 ]  # => [ 1 3 ]";
        div = "7 |> div 2  # => 3";
        divEuclid = "(-7) |> divEuclid 3  # => -3";
        endsWith = ''"abc" |> endsWith "bc"  # => true'';
        enumerate = "[ \"a\" \"b\" ] |> enumerate  # => [ [ 0 \"a\" ] [ 1 \"b\" ] ]";
        eprintln = "eprintln \"message\" 42  # traces message and returns 42";
        eq = "[ 1 2 ] |> eq [ 1 2 ]  # => true";
        eqIgnoreAsciiCase = ''"aB" |> eqIgnoreAsciiCase "Ab"  # => true'';
        Err = "Err \"bad\"  # => { _type = \"Result\"; isOk = false; error = \"bad\"; }";
        err = "Err \"bad\" |> err  # => Some \"bad\"";
        escapeRegex = ''"a.b" |> escapeRegex  # => "a[.]b"'';
        expect = "Some 1 |> expect \"missing\"  # => 1";
        expectErr = "Err \"bad\" |> expectErr \"not an error\"  # => \"bad\"";
        extend = "[ 1 2 ] |> extend [ 3 4 ]  # => [ 1 2 3 4 ]";
        fill = "[ 1 2 3 ] |> fill 0  # => [ 0 0 0 ]";
        filter = "[ 1 2 3 4 ] |> filter (x: rem 2 x == 0)  # => [ 2 4 ]";
        filterMap = "[ \"1\" \"x\" \"2\" ] |> filterMap (s: s |> parseInt |> ok)  # => [ 1 2 ]";
        find = "[ 1 2 3 ] |> find (x: x > 1)  # => Some 2";
        findIter = ''"[0-9]+" |> re.findIter "a1b22"  # => [ "1" "22" ]'';
        findMap = "[ 1 2 3 ] |> findMap (x: if x > 1 then Some (x * 10) else None)  # => Some 20";
        first = "[ 1 2 3 ] |> first  # => 1";
        firstOpt = "[ 1 2 3 ] |> firstOpt  # => Some 1";
        flatMap = "[ 1 2 ] |> flatMap (x: [ x x ])  # => [ 1 1 2 2 ]";
        flatten = "[ [ 1 ] [ 2 3 ] ] |> flatten  # => [ 1 2 3 ]";
        fold = "[ 1 2 3 ] |> fold 0 (acc: x: acc + x)  # => 6";
        forEach = "[ 1 2 ] |> forEach (x: x + 1)  # => null after forcing results";
        fromBool = "[ true false true ] |> map fromBool  # => [ 1 0 1 ]";
        fromDigit = "fromDigit 10 16  # => Some \"a\"";
        fromFn = "fromFn 3 (i: i * i)  # => [ 0 1 4 ]";
        fromPairs = ''fromPairs [ [ "a" 1 ] [ "b" 2 ] ]  # => { a = 1; b = 2; }'';
        fromStrRadix = ''fromStrRadix 16 "ff"  # => Ok 255'';
        fromU32 = "fromU32 65  # => Some \"A\"";
        fst = "[ 1 2 ] |> fst  # => 1";
        fullMatch = ''"([a-z]+)-([0-9]+)" |> re.fullMatch "abc-12"  # => Some [ "abc" "12" ]'';
        gcd = "gcd 12 18  # => 6";
        ge = "2 |> ge 2  # => true";
        get = "[ 10 20 ] |> get 1  # => Some 20";
        groupBy = "[ 1 2 3 4 ] |> groupBy (x: rem 2 x)  # => { \"0\" = [ 2 4 ]; \"1\" = [ 1 3 ]; }";
        gt = "3 |> gt 2  # => true";
        ilog = "8 |> ilog 2  # => 3";
        ilog10 = "12345 |> ilog10  # => 4";
        ilog2 = "8 |> ilog2  # => 3";
        index = "[ 10 20 ] |> index 1  # => 20";
        indicesWhere = "[ 1 2 3 4 ] |> indicesWhere (x: rem 2 x == 0)  # => [ 1 3 ]";
        insert = "[ 1 3 ] |> insert 1 2  # => [ 1 2 3 ]";
        insertStr = ''"ac" |> insertStr 1 "b"  # => "abc"'';
        inspect = "[ 1 2 ] |> inspect (x: x * 2)  # => [ 1 2 ]";
        intersection = "[ 1 2 3 ] |> intersection [ 2 3 4 ]  # => [ 2 3 ]";
        into = "42 |> into  # => 42";
        intoIter = "Some 1 |> intoIter  # => [ 1 ]";
        intoValue = "Break 7 |> intoValue  # => 7";
        isAlphabetic = ''"a" |> isAlphabetic  # => true'';
        isAlphanumeric = ''"7" |> isAlphanumeric  # => true'';
        isAscii = ''"A" |> isAscii  # => true'';
        isAsciiAlphabetic = ''"a" |> isAsciiAlphabetic  # => true'';
        isAsciiAlphanumeric = ''"7" |> isAsciiAlphanumeric  # => true'';
        isAsciiDigit = ''"5" |> isAsciiDigit  # => true'';
        isAsciiHexdigit = ''"f" |> isAsciiHexdigit  # => true'';
        isAsciiLowercase = ''"a" |> isAsciiLowercase  # => true'';
        isAsciiPunctuation = ''"!" |> isAsciiPunctuation  # => true'';
        isAsciiUppercase = ''"A" |> isAsciiUppercase  # => true'';
        isAsciiWhitespace = ''" " |> isAsciiWhitespace  # => true'';
        isBreak = "Break 1 |> isBreak  # => true";
        isContinue = "Continue 1 |> isContinue  # => true";
        isDigit = "isDigit 16 \"f\"  # => true";
        isDisjoint = "[ 1 2 ] |> isDisjoint [ 3 4 ]  # => true";
        isEmpty = "[ ] |> isEmpty  # => true";
        isEq = "Equal |> isEq  # => true";
        isErr = "Err \"bad\" |> isErr  # => true";
        isErrAnd = "Err \"bad\" |> isErrAnd (e: e == \"bad\")  # => true";
        isGe = "Equal |> isGe  # => true";
        isGt = "Greater |> isGt  # => true";
        isLe = "Equal |> isLe  # => true";
        isLowercase = ''"a" |> isLowercase  # => true'';
        isLt = "Less |> isLt  # => true";
        isMatch = ''"[0-9]+" |> re.isMatch "ab12"  # => true'';
        isNe = "Less |> isNe  # => true";
        isNegative = "(-1) |> isNegative  # => true";
        isNone = "None |> isNone  # => true";
        isNoneOr = "None |> isNoneOr (x: x > 0)  # => true";
        isNumeric = ''"5" |> isNumeric  # => true'';
        isOk = "Ok 1 |> isOk  # => true";
        isOkAnd = "Ok 2 |> isOkAnd (x: x > 1)  # => true";
        isPositive = "1 |> isPositive  # => true";
        isSome = "Some 1 |> isSome  # => true";
        isSomeAnd = "Some 2 |> isSomeAnd (x: x > 1)  # => true";
        isSorted = "[ 1 2 2 3 ] |> isSorted  # => true";
        isSubset = "[ 1 ] |> isSubset [ 1 2 ]  # => true";
        isSuperset = "[ 1 2 ] |> isSuperset [ 1 ]  # => true";
        isUnique = "[ 1 2 3 ] |> isUnique  # => true";
        isUppercase = ''"A" |> isUppercase  # => true'';
        isWhitespace = ''" " |> isWhitespace  # => true'';
        isqrt = "10 |> isqrt  # => 3";
        iter = ''"ab" |> iter  # => [ "a" "b" ]'';
        join = ''[ "a" "b" ] |> join ","  # => "a,b"'';
        keys = ''{ b = 2; a = 1; } |> keys  # => [ "a" "b" ]'';
        last = "[ 1 2 3 ] |> last  # => 3";
        lastOpt = "[ 1 2 3 ] |> lastOpt  # => Some 3";
        lcm = "lcm 4 6  # => 12";
        le = "2 |> le 2  # => true";
        len = ''"héllo" |> len  # => 6 byte length'';
        lines = ''"a\nb\n" |> lines  # => [ "a" "b" ]'';
        lt = "1 |> lt 2  # => true";
        map = "[ 1 2 ] |> map (x: x * 2)  # => [ 2 4 ]";
        mapBreak = "Break 1 |> mapBreak (x: x + 1)  # => Break 2";
        mapContinue = "Continue 1 |> mapContinue (x: x + 1)  # => Continue 2";
        mapErr = "Err \"bad\" |> mapErr (e: e + \"!\")  # => Err \"bad!\"";
        mapOr = "Some 2 |> mapOr 0 (x: x * 10)  # => 20";
        mapOrElse = "Some 2 |> mapOrElse (_: 0) (x: x * 10)  # => 20";
        mapValues = "{ a = 1; b = 2; } |> mapValues (x: x * 10)  # => { a = 10; b = 20; }";
        mapWhile = "[ 1 2 3 ] |> mapWhile (x: if x < 3 then Some (x * 10) else None)  # => [ 10 20 ]";
        match = "Some 1 |> match { Some = x: x + 1; None = 0; }  # => 2";
        matchIndices = ''"aa" |> matchIndices "aaaa"  # => [ [ 0 "aa" ] [ 2 "aa" ] ]'';
        matches = ''"aa" |> matches "aaaa"  # => [ "aa" "aa" ]'';
        max = "[ 3 1 2 ] |> max  # => Some 3";
        maxBy = "[ 3 1 2 ] |> maxBy compare  # => Some 3";
        maxByKey = "[ 1 2 3 ] |> maxByKey (x: -x)  # => Some 1";
        min = "[ 3 1 2 ] |> min  # => Some 1";
        minBy = "[ 3 1 2 ] |> minBy compare  # => Some 1";
        minByKey = "[ 1 2 3 ] |> minByKey (x: -x)  # => Some 3";
        mul = "5 |> mul 3  # => 15";
        ne = "1 |> ne 2  # => true";
        neg = "5 |> neg  # => -5";
        not = "true |> not  # => false";
        nth = "[ 10 20 ] |> nth 1  # => Some 20";
        ok = "Ok 1 |> ok  # => Some 1";
        Ok = "Ok 1  # => { _type = \"Result\"; isOk = true; value = 1; }";
        okOr = "Some 1 |> okOr \"missing\"  # => Ok 1";
        okOrElse = "Some 1 |> okOrElse (_: \"missing\")  # => Ok 1";
        orElse = "None |> orElse (_: Some 2)  # => Some 2";
        orInsert = "{ a = 1; } |> orInsert \"b\" 2  # => { a = 1; b = 2; }";
        or_ = "None |> or_ (Some 2)  # => Some 2";
        panic = "panic \"boom\"  # throws panicked: boom";
        parseBool = ''"true" |> parseBool  # => Ok true'';
        parseFloat = ''"1.5" |> parseFloat  # => Ok 1.5'';
        parseInt = ''"42" |> parseInt  # => Ok 42'';
        partition = "[ 1 2 3 4 ] |> partition (x: rem 2 x == 0)  # => [ [ 2 4 ] [ 1 3 ] ]";
        permutations = "[ 1 2 ] |> permutations 2  # => [ [ 1 2 ] [ 2 1 ] ]";
        pipe = "pipe 1 [ (x: x + 1) (x: x * 2) ]  # => 4";
        position = "[ 1 2 3 ] |> position (x: x > 1)  # => Some 1";
        pow = "2 |> pow 10  # => 1024";
        println = "println \"message\" 42  # traces message and returns 42";
        product = "[ 2 3 4 ] |> product  # => 24";
        push = "[ 1 2 ] |> push 3  # => [ 1 2 3 ]";
        pushStr = ''"ab" |> pushStr "c"  # => "abc"'';
        range = "range 0 3  # => [ 0 1 2 ]";
        rangeInclusive = "rangeInclusive 0 3  # => [ 0 1 2 3 ]";
        rangeStep = "rangeStep 0 6 2  # => [ 0 2 4 ]";
        readToString = "readToString ./flake.nix  # => contents of flake.nix";
        reduce = "[ 1 2 3 ] |> reduce (a: b: a + b)  # => Some 6";
        rem = "(-7) |> rem 3  # => -1";
        remEuclid = "(-7) |> remEuclid 3  # => 2";
        remove = "[ 1 2 3 ] |> remove 1  # => [ 1 3 ]";
        repeat = "3 |> repeat [ 1 2 ]  # => [ 1 2 1 2 1 2 ]";
        repeatN = "repeatN \"x\" 3  # => [ \"x\" \"x\" \"x\" ]";
        replace = ''"a-b-a" |> replace "a" "x"  # => "x-b-x"'';
        replaceAll = ''"([0-9]+)" |> re.replaceAll "N" "a1b22"  # => "aNbN"'';
        replacen = ''"a-a-a" |> replacen "a" "x" 2  # => "x-x-a"'';
        retain = "[ 1 2 3 4 ] |> retain (x: rem 2 x == 0)  # => [ 2 4 ]";
        rev = "[ 1 2 3 ] |> rev  # => [ 3 2 1 ]";
        reverse = "[ 1 2 3 ] |> reverse  # => [ 3 2 1 ]";
        rfind = "[ 1 2 1 ] |> rfind (x: x == 1)  # => Some 1";
        rotateLeft = "[ 1 2 3 ] |> rotateLeft 1  # => [ 2 3 1 ]";
        rotateRight = "[ 1 2 3 ] |> rotateRight 1  # => [ 3 1 2 ]";
        rposition = "[ 1 2 1 ] |> rposition (x: x == 1)  # => Some 2";
        rsplit = ''"a,b,c" |> rsplit ","  # => [ "c" "b" "a" ]'';
        rsplitOnce = ''"a,b,c" |> rsplitOnce ","  # => Some [ "a,b" "c" ]'';
        saturatingSub = "7 |> saturatingSub 2  # => 5";
        scan = "[ 1 2 3 ] |> scan 0 (acc: x: acc + x)  # => [ 1 3 6 ]";
        set = "[ 1 2 3 ] |> set 1 9  # => [ 1 9 3 ]";
        shl = "1 |> shl 3  # => 8";
        shr = "8 |> shr 1  # => 4";
        signum = "(-9) |> signum  # => -1";
        skip = "[ 1 2 3 ] |> skip 1  # => [ 2 3 ]";
        skipWhile = "[ 1 2 3 1 ] |> skipWhile (x: x < 3)  # => [ 3 1 ]";
        slice = "[ 1 2 3 4 ] |> slice 1 3  # => [ 2 3 ]";
        snd = "[ 1 2 ] |> snd  # => 2";
        Some = "Some 1  # => { _type = \"Option\"; isSome = true; value = 1; }";
        sort = "[ 3 1 2 ] |> sort  # => [ 1 2 3 ]";
        sortBy = "[ 3 1 2 ] |> sortBy compare  # => [ 1 2 3 ]";
        sortByCachedKey = "[ 3 1 2 ] |> sortByCachedKey (x: -x)  # => [ 3 2 1 ]";
        sortByKey = "[ 3 1 2 ] |> sortByKey (x: -x)  # => [ 3 2 1 ]";
        sortUnstable = "[ 3 1 2 ] |> sortUnstable  # => [ 1 2 3 ]";
        sortUnstableBy = "[ 3 1 2 ] |> sortUnstableBy compare  # => [ 1 2 3 ]";
        sortUnstableByKey = "[ 3 1 2 ] |> sortUnstableByKey (x: -x)  # => [ 3 2 1 ]";
        split = ''"a,b,c" |> split ","  # => [ "a" "b" "c" ]'';
        splitAsciiWhitespace = ''"a  b" |> splitAsciiWhitespace  # => [ "a" "b" ]'';
        splitAt = "[ 1 2 3 4 ] |> splitAt 2  # => [ [ 1 2 ] [ 3 4 ] ]";
        splitBy = "[ 1 0 2 0 3 ] |> splitBy (x: x == 0)  # => [ [ 1 ] [ 2 ] [ 3 ] ]";
        splitFirst = "[ 1 2 3 ] |> splitFirst  # => Some [ 1 [ 2 3 ] ]";
        splitLast = "[ 1 2 3 ] |> splitLast  # => Some [ 3 [ 1 2 ] ]";
        splitOnce = ''"a,b,c" |> splitOnce ","  # => Some [ "a" "b,c" ]'';
        splitTerminator = ''"a,b," |> splitTerminator ","  # => [ "a" "b" ]'';
        splitWhitespace = ''"a  b\tc" |> splitWhitespace  # => [ "a" "b" "c" ]'';
        splitn = ''"a,b,c" |> splitn 2 ","  # => [ "a" "b,c" ]'';
        startsWith = ''"abc" |> startsWith "ab"  # => true'';
        stepBy = "[ 0 1 2 3 4 5 ] |> stepBy 2  # => [ 0 2 4 ]";
        stripPrefix = ''"abcd" |> stripPrefix "ab"  # => Some "cd"'';
        stripSuffix = ''"abcd" |> stripSuffix "cd"  # => Some "ab"'';
        sub = "5 |> sub 3  # => 2";
        sublist = "[ 1 2 3 4 ] |> sublist 1 2  # => [ 2 3 ]";
        successors = "successors (Some 1) (x: if x < 4 then Some (x + 1) else None)  # => [ 1 2 3 ]";
        sum = "[ 1 2 3 ] |> sum  # => 6";
        swap = "[ 1 2 3 ] |> swap 0 2  # => [ 3 2 1 ]";
        symmetricDifference = "[ 1 2 ] |> symmetricDifference [ 2 3 ]  # => [ 1 3 ]";
        take = "[ 1 2 3 ] |> take 2  # => [ 1 2 ]";
        takeWhile = "[ 1 2 3 1 ] |> takeWhile (x: x < 3)  # => [ 1 2 ]";
        times = "3 |> times (i: i * i)  # => [ 0 1 4 ]";
        thenWith = "Equal |> thenWith (_: Greater)  # => Greater";
        then_ = "Equal |> then_ Less  # => Less";
        toAsciiLowercase = ''"AbC" |> toAsciiLowercase  # => "abc"'';
        toAsciiUppercase = ''"AbC" |> toAsciiUppercase  # => "ABC"'';
        toDigit = "toDigit 16 \"f\"  # => Some 15";
        toList = "Some 1 |> toList  # => [ 1 ]";
        toLowercase = ''"AbC" |> toLowercase  # => "abc"'';
        toOwned = "42 |> toOwned  # => 42";
        toStrRadix = ''255 |> toStrRadix 16  # => "ff"'';
        toUppercase = ''"AbC" |> toUppercase  # => "ABC"'';
        toVec = "42 |> toVec  # => 42";
        todo = "todo  # panics: not yet implemented";
        trailingZeros = "8 |> trailingZeros  # => 3";
        trim = ''"  ab  " |> trim  # => "ab"'';
        trimEnd = ''"  ab  " |> trimEnd  # => "  ab"'';
        trimEndMatches = ''"xab" |> trimEndMatches "ab"  # => "x"'';
        trimMatches = ''"xyx" |> trimMatches "x"  # => "y"'';
        trimStart = ''"  ab  " |> trimStart  # => "ab  "'';
        trimStartMatches = ''"xyx" |> trimStartMatches "x"  # => "yx"'';
        truncate = "[ 1 2 3 ] |> truncate 2  # => [ 1 2 ]";
        tryFold = "[ 1 2 3 ] |> tryFold 0 (acc: x: Continue (acc + x))  # => Continue 6";
        tupleWindows = "[ 1 2 3 ] |> tupleWindows  # => [ [ 1 2 ] [ 2 3 ] ]";
        unimplemented = "unimplemented  # panics: not implemented";
        union = "[ 1 2 ] |> union [ 2 3 ]  # => [ 1 2 3 ]";
        unique = "[ 1 2 1 3 ] |> unique  # => [ 1 2 3 ]";
        unpack = "[ 1 2 ] |> unpack (a: b: a + b)  # => 3";
        unpack3 = "[ 1 2 3 ] |> unpack3 (a: b: c: a + b + c)  # => 6";
        unreachable = "unreachable  # panics: internal error: entered unreachable code";
        unwrap = "Some 1 |> unwrap  # => 1";
        unwrapErr = "Err \"bad\" |> unwrapErr  # => \"bad\"";
        unwrapOr = "None |> unwrapOr 7  # => 7";
        unwrapOrElse = "None |> unwrapOrElse (_: 7)  # => 7";
        unzip = "[ [ 1 \"a\" ] [ 2 \"b\" ] ] |> unzip  # => [ [ 1 2 ] [ \"a\" \"b\" ] ]";
        values = "{ b = 2; a = 1; } |> values  # => [ 1 2 ]";
        windows = "[ 1 2 3 ] |> windows 2  # => [ [ 1 2 ] [ 2 3 ] ]";
        xor = "Some 1 |> xor None  # => Some 1";
        zip = "[ 1 2 ] |> zip [ \"a\" \"b\" ]  # => [ [ 1 \"a\" ] [ 2 \"b\" ] ]";

        modules = {
            core = {
                id = "id 42  # => 42";
                kind = "kind (Some 1)  # => \"Option\"";
                show = "show [ 1 \"a\" ]  # => \"[ 1 \\\"a\\\" ]\"";
                fs = {
                    exists = "core.fs.exists ./flake.nix  # => true";
                    readDir = "core.fs.readDir ./src  # => [ \"api.nix\" \"attrs.nix\" ... ]";
                    readToString = "core.fs.readToString ./flake.nix  # => contents of flake.nix";
                };
            };
            option = {
                fromNullable = "option.fromNullable null  # => None";
                toNullable = "option.toNullable (Some 1)  # => 1";
            };
            result = {
                collect = "result.collect [ (Ok 1) (Ok 2) ]  # => Ok [ 1 2 ]";
                inspectErr = "result.inspectErr (e: e) (Err \"bad\")  # => Err \"bad\"";
            };
            cmp = {
                maxByKey = "cmp.maxByKey (x: x.a) { a = 1; } { a = 2; }  # => { a = 2; }";
                minByKey = "cmp.minByKey (x: x.a) { a = 1; } { a = 2; }  # => { a = 1; }";
            };
            float = {
                abs = "float.abs (-1.5)  # => 1.5";
                asInt = "float.asInt 2.9  # => 2";
                ceil = "float.ceil 2.1  # => 3";
                floor = "float.floor 2.9  # => 2";
                max = "float.max 1.5 2.5  # => 2.5";
                min = "float.min 1.5 2.5  # => 1.5";
                powi = "float.powi 3 2.0  # => 8.0";
                round = "float.round 2.5  # => 3";
                sqrt = "float.sqrt 9.0  # => 3.0";
                trunc = "float.trunc (-2.9)  # => -2";
            };
            iter = {
                from = "iter.from (Some 1)  # => [ 1 ]";
            };
            attrs = {
                toKey = "attrs.toKey [ 1 2 ]  # => \"[1,2]\"";
            };
            char = {
                toLowercase = ''char.toLowercase "AbC"  # => "abc"'';
                toUppercase = ''char.toUppercase "AbC"  # => "ABC"'';
            };
            regex = {
                find = ''re.find "[0-9]+" "ab12cd"  # => Some "12"'';
                split = ''re.split "[,;]" "a,b;c"  # => [ "a" "b" "c" ]'';
            };
        };
    };
    apply =
        examples: attrs:
        B.mapAttrs (
            name: value:
            if B.isAttrs value && value ? signature then
                value // { example = examples.${name}; }
            else
                apply examples.${name} value
        ) attrs;
in
apply examples {
    abs = doc "poly" "abs : number -> number" "Return the absolute value of an integer or float.";
    absDiff =
        doc "int" "absDiff : int -> int -> int"
            "Return the absolute difference between the receiver and another integer.";
    add =
        doc "poly" "add : number -> number -> number"
            "Add another number to the receiver.";
    all =
        doc "iter" "all : (a -> bool) -> [a] -> bool"
            "Return whether every element satisfies the predicate.";
    allUnique = doc "iter" "allUnique : [a] -> bool" "Return whether no element occurs more than once.";
    and =
        doc "poly" "and : Option b -> Option a -> Option b; Result b e -> Result a e -> Result b e"
            "Return the other value for Some/Ok, otherwise preserve None or the original Err.";
    andModifyOrInsert =
        doc "attrs" "andModifyOrInsert : key -> (value -> value) -> value -> attrs -> attrs"
            "Modify an existing entry or insert the default when the converted key is absent.";
    andThen =
        doc "poly"
            "andThen : (a -> Option b) -> Option a -> Option b; (a -> Result b e) -> Result a e -> Result b e"
            "Apply an Option/Result-returning callback to a present value and propagate absence or failure.";
    any =
        doc "iter" "any : (a -> bool) -> [a] -> bool"
            "Return whether at least one element satisfies the predicate.";
    append =
        doc "iter" "append : [a] -> [a] -> [a]"
            "Append another list to the receiver without iterable conversion.";
    asFloat = doc "int" "asFloat : int -> float" "Convert an integer to a float.";
    asStr =
        doc "core" "asStr : a -> a"
            "Return the argument unchanged as an identity compatibility helper.";
    asU32 =
        doc "char" "asU32 : char -> int"
            "Return the code of a supported single-byte character, or panic for unsupported input.";
    assertEq =
        doc "core" "assertEq : a -> a -> a"
            "Return the actual value when it equals the expected value, otherwise panic with both values.";
    assertNe =
        doc "core" "assertNe : a -> a -> a"
            "Return the actual value when it differs from the other value, otherwise panic.";
    binarySearch =
        doc "iter" "binarySearch : a -> [a] -> Result int int"
            "Binary-search a sorted list, returning Ok with a found index or Err with the insertion index.";
    binarySearchBy =
        doc "iter" "binarySearchBy : (a -> Ordering) -> [a] -> Result int int"
            "Binary-search with a unary element comparator, returning Ok with a found index or Err with the insertion index.";
    bitand = doc "int" "bitand : int -> int -> int" "Compute bitwise AND with builtins.bitAnd.";
    bitor = doc "int" "bitor : int -> int -> int" "Compute bitwise OR with builtins.bitOr.";
    bitxor = doc "int" "bitxor : int -> int -> int" "Compute bitwise XOR with builtins.bitXor.";
    Break =
        doc "ControlFlow" "Break : b -> ControlFlow b c"
            "Construct a short-circuiting ControlFlow value carrying the break value.";
    breakOk =
        doc "ControlFlow" "breakOk : ControlFlow b c -> Result b c"
            "Convert Break to Ok and Continue to Err using each variant's value.";
    breakValue =
        doc "ControlFlow" "breakValue : ControlFlow b c -> Option b"
            "Return Some of a Break value, or None for Continue.";
    bytes = doc "str" "bytes : string -> [int]" "Map each one-byte character through char.asU32.";
    captures =
        doc "regex" "captures : regex -> string -> Option captures"
            "Return the first regex match as Some [whole group1 ...], or None when absent.";
    capturesIter =
        doc "regex" "capturesIter : regex -> string -> [captures]"
            "Return every regex match eagerly as [whole group1 ...] lists, with null for unmatched groups.";
    cartesianProduct =
        doc "iter" "cartesianProduct : iterable b -> [a] -> [[a b]]"
            "Produce every receiver/other pair in receiver-major order.";
    catchUnwind =
        doc "result" "catchUnwind : (null -> a) -> Result a string"
            "Evaluate a thunk with null, returning Ok of its value or Err \"panicked\" on evaluation failure.";
    chain =
        doc "iter" "chain : iterable a -> [a] -> [a]"
            "Append another supported iterable after converting it to a list.";
    charIndices =
        doc "str" "charIndices : string -> [[int char]]"
            "Return zero-based byte offsets paired with one-byte characters.";
    chars =
        doc "str" "chars : string -> [char]"
            "Split a string into one-byte substrings, not Unicode codepoints or graphemes.";
    checkedDiv =
        doc "int" "checkedDiv : int -> int -> Option int"
            "Return None for a zero divisor, otherwise Some of the integer quotient.";
    checkedRem =
        doc "int" "checkedRem : int -> int -> Option int"
            "Return None for a zero divisor, otherwise Some of the Rust-style remainder.";
    checkedSub =
        doc "int" "checkedSub : int -> int -> Option int"
            "Return Some of receiver minus other; overflow is not detected.";
    chunkBy =
        doc "iter" "chunkBy : (a -> a -> bool) -> [a] -> [[a]]"
            "Group adjacent elements while the previous/current predicate remains true.";
    chunks =
        doc "iter" "chunks : int -> [a] -> [[a]]"
            "Return consecutive chunks, including a shorter final chunk.";
    chunksExact =
        doc "iter" "chunksExact : int -> [a] -> [[a]]"
            "Return only complete consecutive chunks and drop the remainder.";
    clamp =
        doc "cmp" "clamp : a -> a -> a -> a"
            "Restrict the receiver to the supplied inclusive lower and upper bounds.";
    clone = doc "core" "clone : a -> a" "Return the argument unchanged; Nix values are immutable.";
    cloned =
        doc "core" "cloned : a -> a"
            "Return the argument unchanged as an iterator-style identity helper.";
    cmp =
        doc "cmp" "cmp : a -> a -> Ordering"
            "Compare the receiver with another value, returning Less, Equal, or Greater.";
    collect =
        doc "core" "collect : a -> a"
            "Return the argument unchanged; use collectResult to collect Result values.";
    collectAttrs =
        doc "attrs" "collectAttrs : [[key value]] -> attrs"
            "Build an attrset from pairs, converting keys and letting later duplicates win.";
    collectResult =
        doc "result" "collectResult : [Result a e] -> Result [a] e"
            "Collect all Ok values into Ok, or return the first Err in input order.";
    combinations =
        doc "iter" "combinations : int -> [a] -> [[a]]"
            "Produce all k-element combinations without replacement.";
    compare =
        doc "cmp" "compare : a -> a -> Ordering"
            "Compare two arguments naturally, returning Less when the first is smaller.";
    concat =
        doc "poly" "concat : [[a]] -> [a]; [string] -> string"
            "Concatenate a list of lists or join a list of strings.";
    contains =
        doc "poly" "contains : a -> [a] -> bool; pattern -> string -> bool; a -> Option a -> bool"
            "Test list or Option membership, or whether a string contains a literal/predicate pattern.";
    containsKey =
        doc "attrs" "containsKey : key -> attrs -> bool"
            "Test whether the converted key exists in an attrset.";
    Continue =
        doc "ControlFlow" "Continue : c -> ControlFlow b c"
            "Construct a ControlFlow value that continues with the supplied value.";
    continueOk =
        doc "ControlFlow" "continueOk : ControlFlow b c -> Result c b"
            "Convert Continue to Ok and Break to Err using each variant's value.";
    continueValue =
        doc "ControlFlow" "continueValue : ControlFlow b c -> Option c"
            "Return Some of a Continue value, or None for Break.";
    copied =
        doc "core" "copied : a -> a"
            "Return the argument unchanged as an iterator-style identity helper.";
    count = doc "iter" "count : [a] -> int" "Return the number of list elements.";
    countOnes =
        doc "int" "countOnes : int -> int"
            "Count set bits across the integer's 64 Euclidean binary digits.";
    counts =
        doc "attrs" "counts : [key] -> attrs"
            "Count occurrences after converting each element to an attribute key.";
    countsBy =
        doc "attrs" "countsBy : (a -> key) -> [a] -> attrs"
            "Count elements grouped by a computed converted key.";
    dbg = doc "core" "dbg : a -> a" "Trace a formatted value and return it unchanged.";
    dedup = doc "iter" "dedup : [a] -> [a]" "Remove only consecutive duplicate elements.";
    dedupByKey =
        doc "iter" "dedupByKey : (a -> key) -> [a] -> [a]"
            "Remove consecutive elements whose computed keys compare equal.";
    difference =
        doc "iter" "difference : [a] -> [a] -> [a]"
            "Return unique receiver elements absent from the other list.";
    div =
        doc "poly" "div : number -> number -> number"
            "Divide the receiver by the supplied divisor.";
    divEuclid =
        doc "int" "divEuclid : int -> int -> int"
            "Compute the integer quotient corresponding to Euclidean division.";
    endsWith =
        doc "poly" "endsWith : [a] -> [a] -> bool; pattern -> string -> bool"
            "Test a list suffix, literal string suffix, or predicate on the final byte.";
    enumerate =
        doc "iter" "enumerate : [a] -> [[int a]]"
            "Pair every element with its zero-based index.";
    eprintln =
        doc "core" "eprintln : string -> a -> a"
            "Trace the supplied message and return the second argument.";
    eq =
        doc "iter" "eq : [a] -> [a] -> bool"
            "Compare the receiver and another list for structural equality.";
    eqIgnoreAsciiCase =
        doc "char" "eqIgnoreAsciiCase : string -> string -> bool"
            "Compare two strings after ASCII lowercasing.";
    err =
        doc "result" "err : Result a e -> Option e"
            "Convert Err to Some of its error and Ok to None.";
    escapeRegex =
        doc "str" "escapeRegex : string -> string"
            "Escape POSIX regex metacharacters so text can be embedded literally.";
    expect =
        doc "poly" "expect : string -> Option a -> a; string -> Result a e -> a"
            "Return a present value or panic with the supplied message.";
    expectErr =
        doc "result" "expectErr : string -> Result a e -> e"
            "Return an Err error or panic with the supplied message and formatted Ok value.";
    extend =
        doc "poly" "extend : iterable a -> [a] -> [a]; attrsOrPairs -> attrs -> attrs"
            "Extend a list from an iterable, or merge an attrset or key-value pairs into an attrset.";
    fill =
        doc "iter" "fill : a -> [b] -> [a]"
            "Replace every element with a value while preserving list length.";
    filter =
        doc "poly" "filter : (a -> bool) -> [a] -> [a]; (a -> bool) -> Option a -> Option a"
            "Keep matching list elements, or keep Some only when its value matches.";
    filterMap =
        doc "iter" "filterMap : (a -> Option b) -> [a] -> [b]"
            "Map through an Option-returning callback and keep values inside Some.";
    find =
        doc "poly" "find : (a -> bool) -> [a] -> Option a; pattern -> string -> Option int"
            "Find the first matching list element or the first matching string byte offset.";
    findIter =
        doc "regex" "findIter : regex -> string -> [string]"
            "Return the whole-match string from every regex match.";
    findMap =
        doc "iter" "findMap : (a -> Option b) -> [a] -> Option b"
            "Return the first mapped result that is not None.";
    first = doc "iter" "first : [a] -> a" "Return the first element, or panic on an empty list.";
    firstOpt =
        doc "iter" "firstOpt : [a] -> Option a"
            "Return the first element or None for an empty list.";
    flatMap =
        doc "iter" "flatMap : (a -> iterable b) -> [a] -> [b]"
            "Map each element to an iterable and concatenate the converted results.";
    flatten =
        doc "poly"
            "flatten : [iterable a] -> [a]; Option (Option a) -> Option a; Result (Result a e) e -> Result a e"
            "Concatenate iterable list elements or remove one Option/Result wrapper.";
    fold =
        doc "iter" "fold : b -> (b -> a -> b) -> [a] -> b"
            "Left-fold using the supplied initial value and accumulator callback.";
    forEach =
        doc "iter" "forEach : (a -> b) -> [a] -> null"
            "Deeply force every callback result and return null.";
    fromBool = doc "int" "fromBool : bool -> int" "Convert false to 0 and true to 1.";
    fromDigit =
        doc "char" "fromDigit : int -> int -> Option char"
            "Convert a digit value and radix to a lowercase character, with digit before radix.";
    fromFn =
        doc "iter" "fromFn : int -> (int -> a) -> [a]"
            "Generate n elements by calling the callback with each zero-based index.";
    fromPairs =
        doc "attrs" "fromPairs : [[key value]] -> attrs"
            "Build an attrset from pairs; this is an alias of collectAttrs.";
    fromStrRadix =
        doc "int" "fromStrRadix : int -> string -> Result int string"
            "Parse an optionally signed integer in the given radix, returning Err for invalid input.";
    fromU32 =
        doc "char" "fromU32 : int -> Option char"
            "Return a supported character for its code, or None for unsupported codes.";
    fst = doc "core" "fst : [a b] -> a" "Return the first element of a two-element list.";
    fullMatch =
        doc "regex" "fullMatch : regex -> string -> Option [stringOrNull]"
            "Match the entire string and return only capture groups, excluding the whole match.";
    gcd =
        doc "int" "gcd : int -> int -> int"
            "Compute the nonnegative greatest common divisor using Euclid's algorithm.";
    ge =
        doc "cmp" "ge : a -> a -> bool"
            "Test whether the receiver is greater than or equal to another value.";
    get =
        doc "poly" "get : int -> [a] -> Option a; int -> string -> Option char; key -> attrs -> Option a"
            "Look up a list index, string byte, or map key, returning None when absent.";
    groupBy =
        doc "attrs" "groupBy : (a -> key) -> [a] -> attrs"
            "Group elements into lists by a computed converted key.";
    gt =
        doc "cmp" "gt : a -> a -> bool"
            "Test whether the receiver is greater than another value.";
    ilog =
        doc "int" "ilog : int -> int -> int"
            "Compute the floor logarithm of a positive receiver in the supplied base.";
    ilog10 =
        doc "int" "ilog10 : int -> int"
            "Compute the base-10 floor logarithm of a positive receiver.";
    ilog2 = doc "int" "ilog2 : int -> int" "Compute the base-2 floor logarithm of a positive receiver.";
    index =
        doc "poly" "index : int -> [a] -> a; int -> string -> char; key -> attrs -> a"
            "Return an element directly, panicking on an invalid list/string index or map key.";
    indicesWhere =
        doc "iter" "indicesWhere : (a -> bool) -> [a] -> [int]"
            "Return every index whose element satisfies the predicate.";
    insert =
        doc "poly" "insert : int -> a -> [a] -> [a]; key -> value -> attrs -> attrs"
            "Insert before a list index or insert/replace an attrset key.";
    insertStr =
        doc "str" "insertStr : int -> string -> string -> string"
            "Insert text at a zero-based byte index and return the new string.";
    inspect =
        doc "poly"
            "inspect : (a -> b) -> [a] -> [a]; (a -> b) -> Option a -> Option a; (a -> b) -> Result a e -> Result a e"
            "Force a callback for present values and return the original receiver.";
    intersection =
        doc "iter" "intersection : [a] -> [a] -> [a]"
            "Return unique receiver elements also present in the other list.";
    into =
        doc "core" "into : a -> a"
            "Return the argument unchanged as a conversion-style identity helper.";
    intoIter =
        doc "poly" "intoIter : iterable a -> [a]"
            "Convert a supported iterable to an eager list; this is the function-valued alias of iter.";
    intoValue =
        doc "ControlFlow" "intoValue : ControlFlow a a -> a"
            "Extract the shared value from either Break or Continue.";
    isAlphabetic = doc "char" "isAlphabetic : char -> bool" "Test for an ASCII letter.";
    isAlphanumeric = doc "char" "isAlphanumeric : char -> bool" "Test for an ASCII letter or digit.";
    isAscii =
        doc "char" "isAscii : char -> bool"
            "Test membership in the supported printable-ASCII and tab/LF/CR character table.";
    isAsciiAlphabetic =
        doc "char" "isAsciiAlphabetic : char -> bool"
            "Test for an ASCII letter; this is an alias of isAlphabetic.";
    isAsciiAlphanumeric =
        doc "char" "isAsciiAlphanumeric : char -> bool"
            "Test for an ASCII letter or digit; this is an alias of isAlphanumeric.";
    isAsciiDigit = doc "char" "isAsciiDigit : char -> bool" "Test for an ASCII digit from 0 through 9.";
    isAsciiHexdigit =
        doc "char" "isAsciiHexdigit : char -> bool"
            "Test for an ASCII hexadecimal digit.";
    isAsciiLowercase =
        doc "char" "isAsciiLowercase : char -> bool"
            "Test for an ASCII lowercase letter; this is an alias of isLowercase.";
    isAsciiPunctuation =
        doc "char" "isAsciiPunctuation : char -> bool"
            "Test for an ASCII punctuation character.";
    isAsciiUppercase =
        doc "char" "isAsciiUppercase : char -> bool"
            "Test for an ASCII uppercase letter; this is an alias of isUppercase.";
    isAsciiWhitespace =
        doc "char" "isAsciiWhitespace : char -> bool"
            "Test for POSIX whitespace; this is an alias of isWhitespace.";
    isBreak =
        doc "ControlFlow" "isBreak : ControlFlow b c -> bool"
            "Test whether a ControlFlow is the Break variant.";
    isContinue =
        doc "ControlFlow" "isContinue : ControlFlow b c -> bool"
            "Test whether a ControlFlow is the Continue variant.";
    isDigit =
        doc "char" "isDigit : int -> char -> bool"
            "Test whether toDigit accepts the character in the supplied radix.";
    isDisjoint =
        doc "iter" "isDisjoint : [a] -> [a] -> bool"
            "Return whether the receiver and other list share no elements.";
    isEmpty =
        doc "poly" "isEmpty : [a] -> bool; string -> bool; attrs -> bool"
            "Test whether a list, string, or attrset is empty.";
    isEq = doc "cmp" "isEq : Ordering -> bool" "Test whether an Ordering is Equal.";
    isErr = doc "result" "isErr : Result a e -> bool" "Test whether a Result is Err.";
    isErrAnd =
        doc "result" "isErrAnd : (e -> bool) -> Result a e -> bool"
            "Return true only for Err whose error satisfies the predicate.";
    isGe =
        doc "cmp" "isGe : Ordering -> bool"
            "Test whether an Ordering is greater than or equal to Equal.";
    isGt = doc "cmp" "isGt : Ordering -> bool" "Test whether an Ordering is Greater.";
    isLe =
        doc "cmp" "isLe : Ordering -> bool"
            "Test whether an Ordering is less than or equal to Equal.";
    isLowercase = doc "char" "isLowercase : char -> bool" "Test for an ASCII lowercase letter.";
    isLt = doc "cmp" "isLt : Ordering -> bool" "Test whether an Ordering is Less.";
    isMatch =
        doc "regex" "isMatch : regex -> string -> bool"
            "Test whether the regex occurs anywhere in the string.";
    isNe = doc "cmp" "isNe : Ordering -> bool" "Test whether an Ordering is not Equal.";
    isNegative = doc "int" "isNegative : int -> bool" "Test whether the receiver is less than zero.";
    isNone = doc "option" "isNone : Option a -> bool" "Test whether an Option is None.";
    isNoneOr =
        doc "option" "isNoneOr : (a -> bool) -> Option a -> bool"
            "Return true for None or for Some whose value satisfies the predicate.";
    isNumeric =
        doc "char" "isNumeric : char -> bool"
            "Test for an ASCII digit; this is an alias of isAsciiDigit.";
    isOk = doc "result" "isOk : Result a e -> bool" "Test whether a Result is Ok.";
    isOkAnd =
        doc "result" "isOkAnd : (a -> bool) -> Result a e -> bool"
            "Return true only for Ok whose value satisfies the predicate.";
    isPositive = doc "int" "isPositive : int -> bool" "Test whether the receiver is greater than zero.";
    isSome = doc "option" "isSome : Option a -> bool" "Test whether an Option is Some.";
    isSomeAnd =
        doc "option" "isSomeAnd : (a -> bool) -> Option a -> bool"
            "Return true only for Some whose value satisfies the predicate.";
    isSorted =
        doc "iter" "isSorted : [a] -> bool"
            "Test whether adjacent elements are in nondecreasing natural order.";
    isSubset =
        doc "iter" "isSubset : [a] -> [a] -> bool"
            "Test whether the receiver is a subset of the supplied other list.";
    isSuperset =
        doc "iter" "isSuperset : [a] -> [a] -> bool"
            "Test whether the supplied other list is a subset of the receiver.";
    isUnique =
        doc "iter" "isUnique : [a] -> bool"
            "Test whether all elements are unique; this is an alias of allUnique.";
    isUppercase = doc "char" "isUppercase : char -> bool" "Test for an ASCII uppercase letter.";
    isWhitespace =
        doc "char" "isWhitespace : char -> bool"
            "Test a one-byte character against POSIX whitespace.";
    isqrt =
        doc "int" "isqrt : int -> int"
            "Compute the floor of the integer square root, panicking for negative input.";
    iter =
        doc "poly" "iter : iterable a -> [a]"
            "Convert a supported iterable to an eager list; this name is also the iterator namespace.";
    join =
        doc "poly" "join : string -> [string] -> string; [a] -> [[a]] -> [a]"
            "Join strings with a string separator or lists with a list separator.";
    keys = doc "attrs" "keys : attrs -> [string]" "Return attribute names in sorted order.";
    last = doc "iter" "last : [a] -> a" "Return the last element, or panic on an empty list.";
    lastOpt =
        doc "iter" "lastOpt : [a] -> Option a"
            "Return the last element or None for an empty list.";
    lcm =
        doc "int" "lcm : int -> int -> int"
            "Return the nonnegative least common multiple, or zero if either input is zero.";
    le =
        doc "cmp" "le : a -> a -> bool"
            "Test whether the receiver is less than or equal to another value.";
    len =
        doc "poly" "len : [a] -> int; string -> int; attrs -> int"
            "Return list length, string byte length, or attrset entry count.";
    lines =
        doc "str" "lines : string -> [string]"
            "Split lines, remove carriage returns, and drop the final empty field after a trailing newline.";
    lt =
        doc "cmp" "lt : a -> a -> bool"
            "Test whether the receiver is less than another value.";
    map =
        doc "poly"
            "map : (a -> b) -> [a] -> [b]; (a -> b) -> Option a -> Option b; (a -> b) -> Result a e -> Result b e"
            "Map list elements or a present Some/Ok value while preserving the wrapper.";
    mapBreak =
        doc "ControlFlow" "mapBreak : (b -> d) -> ControlFlow b c -> ControlFlow d c"
            "Apply a function to a Break value and leave Continue unchanged.";
    mapContinue =
        doc "ControlFlow" "mapContinue : (c -> d) -> ControlFlow b c -> ControlFlow b d"
            "Apply a function to a Continue value and leave Break unchanged.";
    mapErr =
        doc "result" "mapErr : (e -> f) -> Result a e -> Result a f"
            "Transform only an Err error, leaving Ok unchanged.";
    mapOr =
        doc "poly" "mapOr : b -> (a -> b) -> Option a -> b; b -> (a -> b) -> Result a e -> b"
            "Map a present value or return the supplied default.";
    mapOrElse =
        doc "poly"
            "mapOrElse : (null -> b) -> (a -> b) -> Option a -> b; (e -> b) -> (a -> b) -> Result a e -> b"
            "Map a present value or lazily compute a default from null or the error.";
    mapValues =
        doc "attrs" "mapValues : (a -> b) -> attrs -> attrs"
            "Map every attrset value with a unary callback that does not receive its key.";
    mapWhile =
        doc "iter" "mapWhile : (a -> Option b) -> [a] -> [b]"
            "Emit unwrapped Some results and stop at the first None.";
    match =
        doc "poly" "match : arms -> Option a -> b; arms -> Result a e -> b"
            "Select the Some/None or Ok/Err arm; Option's None arm is a value while other arms are functions.";
    matchIndices =
        doc "str" "matchIndices : string -> string -> [[int string]]"
            "Return byte offsets and text for non-overlapping literal matches.";
    matches =
        doc "str" "matches : pattern -> string -> [string]"
            "Return non-overlapping literal matches or predicate-matching one-byte characters.";
    max =
        doc "poly" "max : [a] -> Option a; a -> a -> a"
            "Return the maximum list element as an Option, or the larger of two scalar arguments.";
    maxBy =
        doc "iter" "maxBy : (a -> a -> Ordering) -> [a] -> Option a"
            "Return the comparator-maximum element, or None for an empty list.";
    maxByKey =
        doc "iter" "maxByKey : (a -> key) -> [a] -> Option a"
            "Return the element with the largest computed key, or None for an empty list.";
    min =
        doc "poly" "min : [a] -> Option a; a -> a -> a"
            "Return the minimum list element as an Option, or the smaller of two scalar arguments.";
    minBy =
        doc "iter" "minBy : (a -> a -> Ordering) -> [a] -> Option a"
            "Return the comparator-minimum element, or None for an empty list.";
    minByKey =
        doc "iter" "minByKey : (a -> key) -> [a] -> Option a"
            "Return the element with the smallest computed key, or None for an empty list.";
    mul =
        doc "poly" "mul : number -> number -> number"
            "Multiply the receiver by another number.";
    ne =
        doc "iter" "ne : a -> a -> bool"
            "Compare the receiver and another value for inequality.";
    neg =
        doc "poly" "neg : number -> number"
            "Negate an integer or float, applying unary minus.";
    not =
        doc "core" "not : bool -> bool"
            "Return the logical negation of a boolean.";
    nth =
        doc "poly" "nth : int -> [a] -> Option a; int -> string -> Option char"
            "Safely look up a list element or string byte; this is the list/string-only form of get.";
    ok = doc "result" "ok : Result a e -> Option a" "Convert Ok to Some of its value and Err to None.";
    okOr =
        doc "option" "okOr : e -> Option a -> Result a e"
            "Convert Some to Ok and None to Err with the supplied error.";
    okOrElse =
        doc "option" "okOrElse : (null -> e) -> Option a -> Result a e"
            "Convert Some to Ok and lazily obtain an Err error for None.";
    orElse =
        doc "poly"
            "orElse : (null -> Option a) -> Option a -> Option a; (e -> Result a e) -> Result a e -> Result a e"
            "Return a present receiver or lazily compute an alternative from null or the error.";
    orInsert =
        doc "attrs" "orInsert : key -> value -> attrs -> attrs"
            "Insert the default only when the converted key is absent.";
    or_ =
        doc "poly" "or_ : Option a -> Option a -> Option a; Result a e -> Result a e -> Result a e"
            "Return the receiver for Some/Ok, otherwise return the other Option/Result.";
    panic =
        doc "core" "panic : string -> a"
            "Throw a rstd panic message instead of returning a normal value.";
    parseBool =
        doc "str" "parseBool : string -> Result bool string"
            "Parse exactly \"true\" or \"false\", returning Err for every other string.";
    parseFloat =
        doc "str" "parseFloat : string -> Result float string"
            "Parse a whole-string decimal float with optional sign, decimal point, and exponent.";
    parseInt =
        doc "str" "parseInt : string -> Result int string"
            "Parse a whole-string signed decimal integer with optional leading zeroes.";
    partition =
        doc "iter" "partition : (a -> bool) -> [a] -> [[a] [a]]"
            "Return [matching nonmatching] lists.";
    permutations =
        doc "iter" "permutations : int -> [a] -> [[a]]"
            "Produce all ordered k-element permutations without replacement.";
    pipe =
        doc "core" "pipe : a -> [function] -> b"
            "Apply a list of functions from left to right without using the pipe operator.";
    position =
        doc "poly"
            "position : a -> [a] -> Option int; (a -> bool) -> [a] -> Option int; pattern -> string -> Option int"
            "Return the first list index matching a raw value or predicate, or the string byte offset of a pattern.";
    pow =
        doc "int" "pow : int -> number -> number"
            "Raise the receiver to a nonnegative exponent by exponentiation by squaring.";
    println =
        doc "core" "println : string -> a -> a"
            "Trace the supplied message and return the second argument.";
    product =
        doc "iter" "product : [number] -> number"
            "Multiply all elements, returning 1 for an empty list.";
    push =
        doc "poly" "push : a -> [a] -> [a]; string -> string -> string"
            "Append an element to a list or text to a string.";
    pushStr =
        doc "str" "pushStr : string -> string -> string"
            "Append text to the receiver string and return the new string.";
    range =
        doc "iter" "range : int -> int -> [int]"
            "Construct an increasing half-open integer range from start to end.";
    rangeInclusive =
        doc "iter" "rangeInclusive : int -> int -> [int]"
            "Construct an inclusive integer range from start through end.";
    rangeStep =
        doc "iter" "rangeStep : int -> int -> int -> [int]"
            "Construct a half-open stepped range with start, end, and a positive step.";
    readToString =
        doc "core" "readToString : pathLike -> string"
            "Read and return a file's contents with builtins.readFile.";
    reduce =
        doc "iter" "reduce : (a -> a -> a) -> [a] -> Option a"
            "Left-reduce without a separate initial value, returning None for an empty list.";
    rem =
        doc "int" "rem : int -> int -> int"
            "Compute the receiver modulo a divisor with the remainder sign following the dividend.";
    remEuclid =
        doc "int" "remEuclid : int -> int -> int"
            "Compute a Euclidean remainder, adding the divisor's absolute value when needed.";
    remove =
        doc "poly" "remove : int -> [a] -> [a]; key -> attrs -> attrs"
            "Remove a list index or attrset key without mutating the receiver.";
    repeat =
        doc "poly" "repeat : int -> [a] -> [a]; int -> string -> string"
            "Repeat a list or string the supplied number of times.";
    repeatN =
        doc "iter" "repeatN : a -> int -> [a]"
            "Repeat a value n times, with the value before the count.";
    replace =
        doc "str" "replace : string -> string -> string -> string"
            "Replace every non-overlapping occurrence of a literal pattern.";
    replaceAll =
        doc "regex" "replaceAll : regex -> replacement -> string -> string"
            "Replace every regex match with a literal string or a callback receiving its capture list.";
    replacen =
        doc "str" "replacen : string -> string -> int -> string -> string"
            "Replace at most the first n occurrences of a literal pattern.";
    retain =
        doc "poly" "retain : (a -> bool) -> [a] -> [a]; (string -> value -> bool) -> attrs -> attrs"
            "Keep matching list elements or attrset entries whose key-then-value predicate succeeds.";
    rev =
        doc "poly" "rev : [a] -> [a]; string -> string"
            "Reverse list elements or the one-byte units of a string.";
    reverse =
        doc "poly" "reverse : [a] -> [a]; string -> string; Ordering -> Ordering"
            "Reverse a list or string, or negate an Ordering to swap Less and Greater.";
    rfind =
        doc "poly" "rfind : (a -> bool) -> [a] -> Option a; pattern -> string -> Option int"
            "Find the last matching list element or rightmost matching string byte offset.";
    rotateLeft =
        doc "iter" "rotateLeft : int -> [a] -> [a]"
            "Rotate elements left by the supplied amount.";
    rotateRight =
        doc "iter" "rotateRight : int -> [a] -> [a]"
            "Rotate elements right by the supplied amount.";
    rposition =
        doc "iter" "rposition : (a -> bool) -> [a] -> Option int"
            "Return the original index of the last matching element.";
    rsplit =
        doc "str" "rsplit : pattern -> string -> [string]"
            "Split normally and reverse the resulting field list.";
    rsplitOnce =
        doc "str" "rsplitOnce : pattern -> string -> Option [string string]"
            "Split at the last literal delimiter or predicate-matching byte.";
    saturatingSub =
        doc "int" "saturatingSub : int -> int -> int"
            "Subtract another integer; currently this performs plain subtraction without saturation.";
    scan =
        doc "iter" "scan : b -> (b -> a -> b) -> [a] -> [b]"
            "Return every intermediate fold state after each input element, excluding the initial state.";
    set =
        doc "iter" "set : int -> a -> [a] -> [a]"
            "Return a copy with the supplied index replaced by the value.";
    shl =
        doc "int" "shl : int -> int -> int"
            "Shift the receiver left by multiplying it by 2 raised to the supplied count.";
    shr =
        doc "int" "shr : int -> int -> int"
            "Shift the receiver right by Euclidean division by 2 raised to the supplied count.";
    signum = doc "int" "signum : int -> int" "Return 1, -1, or 0 according to the receiver's sign.";
    skip =
        doc "poly" "skip : int -> [a] -> [a]; int -> string -> string"
            "Drop up to the first n elements or bytes.";
    skipWhile =
        doc "iter" "skipWhile : (a -> bool) -> [a] -> [a]"
            "Drop the longest predicate-satisfying prefix and return the remainder.";
    slice =
        doc "poly" "slice : int -> int -> [a] -> [a]; int -> int -> string -> string"
            "Return a half-open range from a list or byte-indexed string.";
    snd = doc "core" "snd : [a b] -> b" "Return the second element of a two-element list.";
    Some = doc "option" "Some : a -> Option a" "Construct an Option containing the supplied value.";
    Ok =
        doc "result" "Ok : a -> Result a e"
            "Construct a successful Result containing the supplied value.";
    Err =
        doc "result" "Err : e -> Result a e"
            "Construct a failed Result containing the supplied error.";
    sort = doc "iter" "sort : [a] -> [a]" "Sort using Nix's natural ordering.";
    sortBy =
        doc "iter" "sortBy : (a -> a -> Ordering) -> [a] -> [a]"
            "Sort using a two-argument Ordering comparator.";
    sortByCachedKey =
        doc "iter" "sortByCachedKey : (a -> key) -> [a] -> [a]"
            "Sort by a computed key; this is an alias of sortByKey.";
    sortByKey =
        doc "iter" "sortByKey : (a -> key) -> [a] -> [a]"
            "Sort by a computed ordered key using decorate-sort-undecorate.";
    sortUnstable = doc "iter" "sortUnstable : [a] -> [a]" "Sort naturally; this is an alias of sort.";
    sortUnstableBy =
        doc "iter" "sortUnstableBy : (a -> a -> Ordering) -> [a] -> [a]"
            "Sort with a comparator; this is an alias of sortBy.";
    sortUnstableByKey =
        doc "iter" "sortUnstableByKey : (a -> key) -> [a] -> [a]"
            "Sort by key; this is an alias of sortByKey.";
    split =
        doc "poly" "split : (a -> bool) -> [a] -> [[a]]; pattern -> string -> [string]"
            "Split lists on a predicate or strings on a literal/predicate pattern.";
    splitAsciiWhitespace =
        doc "str" "splitAsciiWhitespace : string -> [string]"
            "Split on runs of POSIX whitespace; this is an alias of splitWhitespace.";
    splitAt =
        doc "iter" "splitAt : int -> [a] -> [[a] [a]]"
            "Return [prefix suffix] split at the supplied index.";
    splitBy =
        doc "iter" "splitBy : (a -> bool) -> [a] -> [[a]]"
            "Split around matching separators, remove them, and preserve empty fields.";
    splitFirst =
        doc "iter" "splitFirst : [a] -> Option [a [a]]"
            "Return [first rest], or None for an empty list.";
    splitLast =
        doc "iter" "splitLast : [a] -> Option [a [a]]"
            "Return [last init] in that order, or None for an empty list.";
    splitOnce =
        doc "str" "splitOnce : pattern -> string -> Option [string string]"
            "Split at the first literal delimiter or predicate-matching byte.";
    splitTerminator =
        doc "str" "splitTerminator : pattern -> string -> [string]"
            "Split like split and remove one final empty field so trailing delimiters act as terminators.";
    splitWhitespace =
        doc "str" "splitWhitespace : string -> [string]"
            "Split on runs of POSIX whitespace and remove empty fields.";
    splitn =
        doc "str" "splitn : int -> string -> string -> [string]"
            "Split a literal delimiter into at most n fields, preserving the unsplit remainder last.";
    startsWith =
        doc "poly" "startsWith : [a] -> [a] -> bool; pattern -> string -> bool"
            "Test a list prefix, literal string prefix, or predicate on the first byte.";
    stepBy = doc "iter" "stepBy : int -> [a] -> [a]" "Keep every nth element starting at index zero.";
    stripPrefix =
        doc "str" "stripPrefix : string -> string -> Option string"
            "Remove a literal prefix and return Some remainder, or None when absent.";
    stripSuffix =
        doc "str" "stripSuffix : string -> string -> Option string"
            "Remove a literal suffix and return Some remainder, or None when absent.";
    sub =
        doc "poly" "sub : number -> number -> number"
            "Subtract another number from the receiver.";
    sublist =
        doc "iter" "sublist : int -> int -> [a] -> [a]"
            "Take up to the requested count from a clamped start position.";
    successors =
        doc "iter" "successors : Option a -> (a -> Option a) -> [a]"
            "Include the initial Some value and append generated Some values until None.";
    sum = doc "iter" "sum : [number] -> number" "Add all elements, returning 0 for an empty list.";
    swap =
        doc "iter" "swap : int -> int -> [a] -> [a]"
            "Return a copy with the two supplied indices swapped.";
    symmetricDifference =
        doc "iter" "symmetricDifference : [a] -> [a] -> [a]"
            "Return elements occurring in exactly one of the two lists.";
    take =
        doc "poly" "take : int -> [a] -> [a]; int -> string -> string"
            "Return at most the first n elements or bytes.";
    takeWhile =
        doc "iter" "takeWhile : (a -> bool) -> [a] -> [a]"
            "Return the longest prefix whose elements all satisfy the predicate.";
    times =
        doc "iter" "times : (int -> a) -> int -> [a]"
            "Call the function with each index from 0 through n-1 and collect the results, like Ruby's Integer#times.";
    thenWith =
        doc "cmp" "thenWith : (null -> Ordering) -> Ordering -> Ordering"
            "Lazily compute another Ordering when the receiver is Equal, otherwise preserve the receiver.";
    then_ =
        doc "cmp" "then_ : Ordering -> Ordering -> Ordering"
            "Return the other Ordering when the receiver is Equal, otherwise preserve the receiver.";
    toAsciiLowercase =
        doc "char" "toAsciiLowercase : string -> string"
            "Convert ASCII uppercase letters to lowercase and leave other bytes unchanged.";
    toAsciiUppercase =
        doc "char" "toAsciiUppercase : string -> string"
            "Convert ASCII lowercase letters to uppercase and leave other bytes unchanged.";
    toDigit =
        doc "char" "toDigit : int -> char -> Option int"
            "Convert an ASCII digit or letter to its value below the supplied radix.";
    toList =
        doc "iter" "toList : iterable a -> [a]"
            "Convert a list, string, Option, Result, or attrset to its eager list representation.";
    toLowercase =
        doc "str" "toLowercase : string -> string"
            "Convert ASCII uppercase letters to lowercase and leave other bytes unchanged.";
    toOwned =
        doc "core" "toOwned : a -> a"
            "Return the argument unchanged as an ownership-style identity helper.";
    toStrRadix =
        doc "int" "toStrRadix : int -> int -> string"
            "Format an integer in the given radix from 2 through 36, using lowercase digits and a leading minus sign for negatives.";
    toUppercase =
        doc "str" "toUppercase : string -> string"
            "Convert ASCII lowercase letters to uppercase and leave other bytes unchanged.";
    toVec =
        doc "core" "toVec : a -> a"
            "Return the argument unchanged as a collection-style identity helper.";
    todo = doc "core" "todo : a" "Panic with \"not yet implemented\" when evaluated.";
    trailingZeros =
        doc "int" "trailingZeros : int -> int"
            "Count trailing binary zeroes, returning 64 for zero.";
    trim = doc "str" "trim : string -> string" "Remove leading and trailing POSIX whitespace.";
    trimEnd = doc "str" "trimEnd : string -> string" "Remove trailing POSIX whitespace.";
    trimEndMatches =
        doc "str" "trimEndMatches : pattern -> string -> string"
            "Repeatedly remove a literal suffix or all trailing predicate-matching bytes.";
    trimMatches =
        doc "str" "trimMatches : pattern -> string -> string"
            "Remove matching literal/predicate runs from both ends.";
    trimStart = doc "str" "trimStart : string -> string" "Remove leading POSIX whitespace.";
    trimStartMatches =
        doc "str" "trimStartMatches : pattern -> string -> string"
            "Repeatedly remove a literal prefix or all leading predicate-matching bytes.";
    truncate =
        doc "iter" "truncate : int -> [a] -> [a]"
            "Return at most the first n elements; this is an alias of take.";
    tryFold =
        doc "iter" "tryFold : b -> (b -> a -> Try) -> [a] -> Try"
            "Fold with a callback returning Option, Result, or ControlFlow, stopping early on None/Err/Break; an empty list returns Continue init.";
    tupleWindows = doc "iter" "tupleWindows : [a] -> [[a a]]" "Return overlapping two-element windows.";
    unimplemented = doc "core" "unimplemented : a" "Panic with \"not implemented\" when evaluated.";
    union =
        doc "iter" "union : [a] -> [a] -> [a]"
            "Return the ordered unique union, beginning with receiver elements.";
    unique =
        doc "iter" "unique : [a] -> [a]"
            "Remove all duplicates while preserving each element's first occurrence.";
    unpack =
        doc "core" "unpack : (a -> b -> c) -> [a b] -> c"
            "Apply a curried two-argument function to a two-element list.";
    unpack3 =
        doc "core" "unpack3 : (a -> b -> c -> d) -> [a b c] -> d"
            "Apply a curried three-argument function to a three-element list.";
    unreachable = doc "core" "unreachable : a" "Panic with an internal-error message when evaluated.";
    unwrap =
        doc "poly" "unwrap : Option a -> a; Result a e -> a"
            "Return a Some/Ok value and panic on None or Err.";
    unwrapErr =
        doc "result" "unwrapErr : Result a e -> e"
            "Return an Err error or panic with the formatted Ok value.";
    unwrapOr =
        doc "poly" "unwrapOr : a -> Option a -> a; a -> Result a e -> a"
            "Return a present value or the supplied default for None/Err.";
    unwrapOrElse =
        doc "poly" "unwrapOrElse : (null -> a) -> Option a -> a; (e -> a) -> Result a e -> a"
            "Return a present value or lazily compute a default from null or the error.";
    unzip = doc "iter" "unzip : [[a b]] -> [[a] [b]]" "Split pairs into [leftElements rightElements].";
    values = doc "attrs" "values : attrs -> [a]" "Return values in corresponding sorted-key order.";
    windows =
        doc "iter" "windows : int -> [a] -> [[a]]"
            "Return every overlapping window of the requested size.";
    xor =
        doc "option" "xor : Option a -> Option a -> Option a"
            "Return the sole Some when exactly one Option is present, otherwise None.";
    zip =
        doc "poly" "zip : iterable b -> [a] -> [[a b]]; Option b -> Option a -> Option [a b]"
            "Pair list elements up to the shorter input, or pair two Some values.";

    # Public namespace functions that do not have a distinct flattened prelude
    # entry. Documentation for their flattened siblings is above.
    modules = {
        core = {
            id = doc "core" "id : a -> a" "Return the argument unchanged.";
            kind =
                doc "core" "kind : a -> string"
                    "Return the Nix runtime kind, using _type to distinguish Option and Result attrsets.";
            show = doc "core" "show : a -> string" "Render a value for debugging and panic messages.";
            fs = {
                exists = doc "core" "exists : pathLike -> bool" "Test whether a filesystem path exists.";
                readDir =
                    doc "core" "readDir : pathLike -> [string]"
                        "Return directory entry names in sorted order.";
                readToString =
                    doc "core" "readToString : pathLike -> string"
                        "Read and return a file's contents with builtins.readFile.";
            };
        };
        option = {
            fromNullable =
                doc "option" "fromNullable : a -> Option a"
                    "Convert null to None and every other value to Some.";
            toNullable =
                doc "option" "toNullable : Option a -> aOrNull"
                    "Convert Some to its value and None to null.";
        };
        result = {
            collect =
                doc "result" "collect : [Result a e] -> Result [a] e"
                    "Collect Ok values or return the first Err; collectResult is the flattened alias.";
            inspectErr =
                doc "result" "inspectErr : (e -> b) -> Result a e -> Result a e"
                    "Force a callback for an Err error and return the original Result.";
        };
        cmp = {
            maxByKey =
                doc "cmp" "maxByKey : (a -> key) -> a -> a -> a"
                    "Return the argument with the larger computed key, preferring the first on ties.";
            minByKey =
                doc "cmp" "minByKey : (a -> key) -> a -> a -> a"
                    "Return the argument with the smaller computed key, preferring the first on ties.";
        };
        float = {
            abs = doc "float" "abs : float -> float" "Return the absolute value of a float.";
            asInt =
                doc "float" "asInt : float -> int"
                    "Convert a float to an integer by truncating toward zero.";
            ceil = doc "float" "ceil : float -> int" "Round a float upward to an integer.";
            floor = doc "float" "floor : float -> int" "Round a float downward to an integer.";
            max = doc "float" "max : float -> float -> float" "Return the larger of two floats.";
            min = doc "float" "min : float -> float -> float" "Return the smaller of two floats.";
            powi =
                doc "float" "powi : int -> float -> float"
                    "Raise a float to a nonnegative integer exponent.";
            round =
                doc "float" "round : float -> int"
                    "Round a float to the nearest integer, with halves away from zero.";
            sqrt = doc "float" "sqrt : float -> float" "Compute the square root, panicking for negative input.";
            trunc = doc "float" "trunc : float -> int" "Truncate a float toward zero.";
        };
        iter = {
            from =
                doc "iter" "from : iterable a -> [a]"
                    "Convert a supported iterable to a list; this is an alias of toList.";
        };
        attrs = {
            toKey =
                doc "attrs" "toKey : key -> string"
                    "Convert strings unchanged, integers to decimal text, and other keys to JSON.";
        };
        char = {
            toLowercase =
                doc "char" "toLowercase : string -> string"
                    "Convert ASCII uppercase letters to lowercase and leave other bytes unchanged.";
            toUppercase =
                doc "char" "toUppercase : string -> string"
                    "Convert ASCII lowercase letters to uppercase and leave other bytes unchanged.";
        };
        regex = {
            find =
                doc "regex" "find : regex -> string -> Option string"
                    "Return the first whole regex match, or None when absent.";
            split =
                doc "regex" "split : regex -> string -> [string]"
                    "Split on a regex and discard delimiter and capture-list items.";
        };
    };
}
