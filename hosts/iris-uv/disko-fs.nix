# I.R.I.S NIX — iris-uv 分区。安装入口校验两块盘后提供 /run/iris-uv 下的临时链接。
# 系统运行时只使用 GPT 分区标签，不依赖临时链接。改编自 idols-ai/disko-fs.nix。
{
  # Ephemeral root; preservation mounts /persistent for state.
  fileSystems."/persistent".neededForBoot = true;

  disko.devices = {
    # Ephemeral root; relatime and mode=755 so systemd does not set 777.
    nodev."/" = {
      fsType = "tmpfs";
      mountOptions = [
        "nosuid" # Ignore setuid bit; no suid binaries live on the root tmpfs
        "nodev" # Ignore device files; nothing here needs to be a device node
        "size=4G"
        "relatime" # Update inode access times relative to modify/change time
        "mode=755"
      ];
    };

    disk.nixos-uv = {
      type = "disk";
      device = "/run/iris-uv/system";
      content = {
        type = "gpt";
        partitions = {
          # EFI system partition; must stay unencrypted for UEFI to load the bootloader.
          ESP = {
            priority = 1;
            name = "iris-uv-esp";
            start = "1M";
            end = "600M";
            type = "EF00"; # EF00 = ESP in GPT
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [
                "fmask=0177" # File mask: 777-177=600 (owner rw-, group/others ---)
                "dmask=0077" # Directory mask: 777-077=700 (owner rwx, group/others ---)
                "noexec,nosuid,nodev" # Security: no execution, ignore setuid, no device nodes
              ];
            };
          };
          # 主分区直接使用 Btrfs，启动时无需输入磁盘口令。
          root = {
            size = "100%";
            content = {
              type = "btrfs";
              extraArgs = [ "-f" ]; # Force overwrite if filesystem already exists
              subvolumes = {
                # Top-level subvolume (id 5); used for btrfs send/receive and snapshots
                "/" = {
                  mountpoint = "/btr_pool";
                  mountOptions = [ "subvolid=5" ];
                };
                "@nix" = {
                  mountpoint = "/nix";
                  mountOptions = [
                    "compress-force=zstd:1" # Save space and reduce I/O on SSD
                    "noatime"
                  ];
                };
                "@persistent" = {
                  mountpoint = "/persistent";
                  mountOptions = [
                    "compress-force=zstd:1"
                  ];
                };
                "@snapshots" = {
                  mountpoint = "/snapshots";
                  mountOptions = [
                    "nosuid"
                    "nodev"
                    "compress-force=zstd:1"
                  ];
                };
                "@tmp" = {
                  mountpoint = "/tmp";
                  mountOptions = [
                    "nosuid"
                    "nodev"
                    "noatime" # Temp files don't need access times; saves btrfs metadata writes
                    "compress-force=zstd:1"
                  ];
                };
                # Separate swap subvolume; disko creates swapfile and adds swapDevices.
                # The swapfile is preallocated and never compressed (btrfs swapfile
                # requirements), so it consumes its full size on the pool.
                "@swap" = {
                  mountpoint = "/swap";
                  swap.swapfile.size = "32G";
                };
              };
            };
          };
        };
      };
    };

    # 机械盘单独挂载，所有数据共用剩余空间。
    disk.data-uv = {
      type = "disk";
      device = "/run/iris-uv/data";
      content = {
        type = "gpt";
        partitions.data = {
          size = "100%";
          content = {
            type = "btrfs";
            extraArgs = [ "-f" ];
            subvolumes."@data" = {
              mountpoint = "/data";
              mountOptions = [
                "nosuid"
                "nodev"
                "noatime"
                "compress-force=zstd:1"
              ];
            };
          };
        };
      };
    };
  };
}
