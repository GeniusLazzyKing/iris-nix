# I.R.I.S NIX — X870E HERO 板载 MT7927 蓝牙
{ pkgs, ... }:
let
  # linux-firmware 20261124 只带这张卡的 Wi-Fi 固件。上游补齐蓝牙文件并
  # 通过冷启动验证后，移除本模块。仅提取华硕包内的 MT6639 固件。
  archive = pkgs.fetchurl {
    name = "asus-mt7927-bt.zip";
    url = "https://dlcdnets.asus.com/pub/ASUS/mb/02BT/DRV_Bluetooth_MTK_MT7925_27_TP_W11_64_V111470610_20260706R.zip";
    hash = "sha256-/AiJZvI1evZfFvSBeOBH+lU+1eq600vPDHq0ziAzQ1o=";
  };
  firmware = pkgs.runCommand "mt7927-bluetooth-firmware-20260611" { } ''
    ${pkgs.unzip}/bin/unzip -p ${archive} BT/mtkbt_v2.dat > mtkbt.dat
    # 固定版本容器首条记录标明了文件偏移量和长度，提取后再次核对。
    dd if=mtkbt.dat of=bt.bin iflag=skip_bytes,count_bytes skip=624 count=571349
    echo '2135f2c4220cfa6e8eb9fdf430517098c13b862a95844bbff0153240a768efa8  bt.bin' | sha256sum -c -
    install -Dm444 bt.bin "$out/lib/firmware/mediatek/mt7927/BT_RAM_CODE_MT6639_2_1_hdr.bin"
  '';
in
{
  hardware.firmware = [ firmware ];
}
