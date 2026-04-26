{ lib, ... }:
{
  options.flake.emacsConfigurations = lib.mkOption {
    default = { };
    defaultText = lib.literalExpression "{ }";
    type = lib.types.submodule {
      freeformType = lib.types.lazyAttrsOf lib.types.unspecified;
    };
  };
}
