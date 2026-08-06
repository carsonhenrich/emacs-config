{ inputs, lib, ... }: {
  features.bind = {
    localRegistry = {
      bind = "(bind :fetcher github :repo \"repelliuss/bind\")";
      bind-setup = "(bind-setup :fetcher github :repo \"repelliuss/bind\" :files (\"extensions/bind-setup.el\"))";
    };
    READMEs = [
      ./README.org
    ];
  };
}
