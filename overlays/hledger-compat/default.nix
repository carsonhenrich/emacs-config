prev: final:
{
  # Allows for ledger-mode commands to be translated from the ledger cli to the hledger cli
  hledger-compat = final.writeShellApplication
    {
      name = "hledger-compat";
      text = builtins.readFile ./script.sh;
      runtimeInputs = with final; [ hledger ];
      meta = {
        mainProgram = "hledger-compat";
      };
      # inheritPath = true;
    };
}
