{
  fetchurl,
  kernel,
  kernelModuleMakeFlags,
  lib,
  stdenv,
}:

stdenv.mkDerivation {
  pname = "surface-laptop-go-registry";
  version = kernel.modDirVersion;

  src = kernel.src;
  surfacePatch = fetchurl {
    url = "https://github.com/linux-surface/kernel/commit/057ae1f37e02537e6ee9358ea376aaf77e7772ae.patch";
    hash = "sha256-ADHrU6bLm73/QM5rE9ohg3385fGxGeglZyc3fW6Amug=";
  };

  nativeBuildInputs = kernel.moduleBuildDependencies;

  postPatch = ''
    registry=drivers/platform/surface/surface_aggregator_registry.c
    # The linux-surface branch has different battery entries in this group.
    # Apply the two additions only inside the Laptop Go group.
    additions=$(sed -n 's/^+\([[:space:]]*\&ssam_node_.*,$\)/\1/p' "$surfacePatch")
    test "$(printf '%s\n' "$additions" | wc -l)" -eq 2
    awk -v additions="$additions" '
      /ssam_node_group_slg1\[\] = \{/ { in_group = 1 }
      in_group && /&ssam_node_(tmp_sensors|fan_speed),/ { already_present = 1 }
      in_group && /^[[:space:]]*NULL,/ {
        if (already_present) exit 1
        print additions
        inserted++
      }
      { print }
      in_group && /^};/ { in_group = 0 }
      END { if (inserted != 1) exit 1 }
    ' "$registry" > "$registry.patched"
    mv "$registry.patched" "$registry"
  '';

  buildPhase = ''
    runHook preBuild

    mkdir external-module
    cp drivers/platform/surface/surface_aggregator_registry.c external-module/
    printf '%s\n' 'obj-m := surface_aggregator_registry.o' > external-module/Kbuild

    make -C "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build" \
      M="$PWD/external-module" ${lib.escapeShellArgs kernelModuleMakeFlags} modules

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm644 external-module/surface_aggregator_registry.ko \
      "$out/lib/modules/${kernel.modDirVersion}/updates/surface_aggregator_registry.ko"

    runHook postInstall
  '';
}
