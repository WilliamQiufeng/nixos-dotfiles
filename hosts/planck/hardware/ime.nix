{ pkgs, ... }:
{
  # 中文输入法（fcitx5）。设置改编自 nixos-dotfiles 的 packages/ime.nix：
  # 去掉 mozc 与日语分组，只保留拼音；触发键从 "Tools" 改回 fcitx5 默认的 Control+Space，
  # 因为 MateBook E 的键盘上没有 Tools 键。不设 ignoreUserConfig，这样用户词库能正常保存。
  environment.systemPackages = [ pkgs.gnomeExtensions.kimpanel ];
  programs.dconf.profiles.user.databases = [
    {
      settings."org/gnome/shell".enabled-extensions = [ pkgs.gnomeExtensions.kimpanel.extensionUuid ];
    }
  ];

  i18n.inputMethod = {
    type = "fcitx5";
    enable = true;

    fcitx5 = {
      addons = with pkgs; [
        qt6Packages.fcitx5-chinese-addons
        fcitx5-nord
      ];

      settings = {
        globalOptions = {
          "Hotkey/TriggerKeys" = {
            "0" = "Control+Space";
          };
        };

        inputMethod = {
          GroupOrder = {
            "0" = "Default";
          };

          "Groups/0" = {
            Name = "Default";
            "Default Layout" = "us";
            DefaultIM = "pinyin";
          };

          "Groups/0/Items/0" = {
            Name = "keyboard-us";
            Layout = "";
          };

          "Groups/0/Items/1" = {
            Name = "pinyin";
            Layout = "";
          };
        };

        addons.pinyin = {
          globalSection = {
            ShuangpinProfile = "Ziranma";
            ShowShuangpinMode = "False";
            PageSize = "7";
            SpellEnabled = "True";
            SymbolsEnabled = "True";
            ChaiziEnabled = "True";
            ExtBEnabled = "True";
            StrokeCandidateEnabled = "True";
            CloudPinyinEnabled = "False";
            CloudPinyinIndex = "2";
            CloudPinyinAnimation = "True";
            KeepCloudPinyinPlaceHolder = "False";
            PreeditMode = "Composing pinyin";
            PreeditCursorPositionAtBeginning = "True";
            PinyinInPreedit = "False";
            Prediction = "False";
            PredictionSize = "49";
            BackspaceBehaviorOnPrediction = "Backspace when not using on-screen keyboard";
            SwitchInputMethodBehavior = "Commit current preedit";
            UseKeypadAsSelection = "False";
            BackSpaceToUnselect = "True";
            "Number of sentence" = "2";
            WordCandidateLimit = "15";
            LongWordLengthLimit = "4";
            QuickPhraseKey = "semicolon";
            VAsQuickphrase = "True";
            FirstRun = "False";
          };

          sections = {
            ForgetWord."0" = "Control+7";

            PrevPage = {
              "0" = "minus";
              "1" = "Up";
              "2" = "KP_Up";
              "3" = "Page_Up";
            };

            NextPage = {
              "0" = "equal";
              "1" = "Down";
              "2" = "KP_Down";
              "3" = "Page_Down";
            };

            PrevCandidate."0" = "Shift+Tab";
            NextCandidate."0" = "Tab";

            CurrentCandidate = {
              "0" = "space";
              "1" = "KP_Space";
            };

            CommitRawInput = {
              "0" = "Return";
              "1" = "KP_Enter";
              "2" = "Control+Return";
              "3" = "Control+KP_Enter";
              "4" = "Control+Shift+Return";
              "5" = "Shift+Return";
              "6" = "Control+Shift+KP_Enter";
            };

            ChooseCharFromPhrase = {
              "0" = "bracketleft";
              "1" = "bracketright";
            };

            FilterByStroke."0" = "grave";

            QuickPhraseTriggerRegex = {
              "0" = ".(/|@)$";
              "1" = "^(www|bbs|forum|mail|bbs)\\.";
              "2" = "^(http|https|ftp|telnet|mailto):";
            };

            Fuzzy = {
              VE_UE = "True";
              NG_GN = "True";
              Inner = "True";
              InnerShort = "True";
              PartialFinal = "True";
              PartialSp = "False";
              V_U = "True";
              AN_ANG = "True";
              EN_ENG = "True";
              IAN_IANG = "True";
              IN_ING = "True";
              U_OU = "False";
              UAN_UANG = "False";
              C_CH = "False";
              F_H = "False";
              L_N = "False";
              L_R = "False";
              S_SH = "False";
              Z_ZH = "False";
              Correction = "None";
            };
          };
        };
      };
    };
  };
}
