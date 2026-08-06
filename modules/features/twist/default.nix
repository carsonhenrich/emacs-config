{ __findFile, ... }: {
  features.twist = {
    includes = [
      <features/twist/makeApps>
      <features/twist/READMEs>
      <features/twist/runWithTempDir>
      <features/twist/inputOverrides>
      <features/twist/packageOverrides>
      <features/twist/registries>
      <features/twist/emacsConfigOptions>
    ];
  };
}
