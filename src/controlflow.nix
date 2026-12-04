# std::ops::ControlFlow
#
# { _type = "ControlFlow"; isBreak; value }
self:
let
    inherit (self.option) Some None;
    inherit (self.result) Ok Err;
in
rec {
    Continue = value: {
        _type = "ControlFlow";
        isBreak = false;
        inherit value;
    };
    Break = value: {
        _type = "ControlFlow";
        isBreak = true;
        inherit value;
    };

    isBreak = cf: cf.isBreak;
    isContinue = cf: !cf.isBreak;

    breakValue = cf: if cf.isBreak then Some cf.value else None;
    continueValue = cf: if cf.isBreak then None else Some cf.value;

    breakOk = cf: if cf.isBreak then Ok cf.value else Err cf.value;
    continueOk = cf: if cf.isBreak then Err cf.value else Ok cf.value;

    mapBreak = f: cf: if cf.isBreak then Break (f cf.value) else cf;
    mapContinue = f: cf: if cf.isBreak then cf else Continue (f cf.value);

    intoValue = cf: cf.value;
}
