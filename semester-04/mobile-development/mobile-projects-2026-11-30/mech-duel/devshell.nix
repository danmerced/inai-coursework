{pkgs}:
with pkgs; let
  conditionalPackages =
    if pkgs.system != "aarch64-darwin"
    then [android-studio]
    else [];
in
  devshell.mkShell {
    name = "android-project";
    motd = ''
      Entered the Android/Flutter dev environment.
      Run 'phone' to start scrcpy with dev-friendly flags.
    '';
    env = [
      {
        name = "ANDROID_HOME";
        eval = "$HOME/Android/Sdk";
      }
      {
        name = "ANDROID_SDK_ROOT";
        eval = "$HOME/Android/Sdk";
      }
      {
        name = "JAVA_HOME";
        value = jdk.home;
      }
      # {
      #   name = "GRADLE_OPTS";
      #   value = "-Dorg.gradle.project.android.aapt2FromMavenOverride=${android-sdk}/share/android-sdk/build-tools/36.0.0/aapt2";
      # }
    ];
    packages =
      [
        android-sdk
        gradle
        jdk
        flutter
        scrcpy
      ]
      ++ conditionalPackages;

    commands = [
      {
        name = "phone";
        help = "Run srccpy for phone";
        command = ''
          scrcpy --stay-awake --turn-screen-off --max-size=1080 --no-audio "$@"
        '';
      }
    ];
  }
