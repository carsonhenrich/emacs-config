{ self, lib, ... }:
{
  perSystem = _: {
    # TODO: This should be done for all defined emacs configs
    apps =
      with lib;
      listToAttrs (
        concatMap (
          emacsConfig:
          map
            (app: {
              inherit (app) value;
              name = "emacsConfig_${emacsConfig.name}-${app.name}";
            })
            (
              attrsToList (
                emacsConfig.value.makeApps { lockDirName = "./modules/emacs/${emacsConfig.name}/_lock"; }
              )
            )
        ) (attrsToList self.emacsConfigurations)
      );
  };
}
