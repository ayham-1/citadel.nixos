{...}: {
  flake.nixosModules.citadel-core-users = {...}: {
    users = {
      # centrally manage users
      mutableUsers = false;

      # group 'wheel' is not used
      allowNoPasswordLogin = true;

      # disable the root account
      users = {
        root = {
          hashedPassword = "!";
        };
      };
    };
  };
}
