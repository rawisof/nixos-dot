{
  config,
  pkgs,
  lib,
  ...
}: {
  programs.obsidian = {
    enable = true;

    vaults.notes.target = "Documents/Obsidian";

    defaultSettings = {
      app = {
        alwaysUpdateLinks = true;
        spellcheck = true;
      };
      corePlugins = [
        "backlink"
        "bookmarks"
        "daily-notes"
        "file-explorer"
        "global-search"
        "templates"
      ];
    };
  };
}
