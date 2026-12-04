{self, ...}: {
  flake.nixosModules.citadel-users-ayham = {
    imports = [
      self.nixosModules.citadel-user-options
      (self.factory.desktop-user {
        username = "ayham";
      })
    ];

    config = {
      citadel.users.ayham = {
        description = "ayham's account";
        git = {
          enable = true;
          name = "ayham-1";
          email = "me@ayham.xyz";
          key = "8C38DD3A3030F8AEB8A9A2BC783F6DE277DA7BFF";
        };
      };
    };
  };
}
