{
  ...
}:
{
  services.keyd = {
    enable = true;

    keyboards.default = {
      ids = [ "*" ];
      settings.main = {
        capslock = "f13";
      };
      settings.shift.capslock = "capslock";
    };
  };
}
