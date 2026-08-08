#!/bin/bash
set -e
cd /var/www/html/cacti/plugins/weathermap/configs/
cp iis-network.conf iis-network.conf.bak2

# ── 1. Limpar globais ──
sed -i '/^REFRESH 300$/d' iis-network.conf
sed -i '/^SCALE DEFAULT/d' iis-network.conf
sed -i 's/^KEYPOS DEFAULT 10 50 Utilizacao$/KEYPOS trafego 10 50 Trafego/' iis-network.conf
sed -i '/^NODE DEFAULT$/i\
SCALE trafego 0 0 255 0 0 Sem trafego\
SCALE trafego 1 1T 0 200 0 Com trafego\
' iis-network.conf
sed -i '/^LINK DEFAULT$/a\
    USESCALE trafego absolute' iis-network.conf

# ── 2. Limpar keywords de LINK sem equivalente / com sintaxe errada ──
sed -i '/^    OUTPERCENT 75$/d; /^    INPERCENT 25$/d' iis-network.conf
sed -i '/^    STYLE dashed$/d' iis-network.conf
sed -i 's/^    COMMENT standby$/    OUTCOMMENT standby/' iis-network.conf

# ── 3. Ícones por NODE: ICON + TARGET cactihost:<id> + USESCALE none ──
fix_node() {
  local node="$1" icon="$2" hostid="$3"
  sed -i "/^NODE ${node}\$/,/^\$/{
    s|ICON images/[A-Za-z]*\.png|ICON images/objects/${icon}_{node:this:state}.png|
    /^    ICON images\/objects/a\\
    TARGET cactihost:${hostid}\\
    USESCALE none
  }" iis-network.conf
}

fix_node "PA-Active"    "shield-alt"      2
fix_node "PA-Passive"   "shield-alt"      17
fix_node "Aruba-2930M"  "ethernet"        1
fix_node "AP-Master"    "broadcast-tower" 3
fix_node "IIS-AP-01"    "broadcast-tower" 7
fix_node "IIS-AP-02"    "broadcast-tower" 6
fix_node "IIS-AP-03"    "broadcast-tower" 5
fix_node "IIS-AP-04"    "broadcast-tower" 4
fix_node "Docker-01"    "server"          18
fix_node "OpManager"    "server"          13
fix_node "CCTV-1"       "video"           19
fix_node "CCTV-2"       "video"           20
fix_node "CCTV-3"       "video"           21
fix_node "CCTV-4"       "video"           22

echo "=== done ==="
