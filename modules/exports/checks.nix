{
  perSystem = { config, ... }: {
    checks = {
      inherit (config.packages) shell generated;
    };
  };
}
