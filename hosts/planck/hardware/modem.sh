set -euo pipefail
[[ $(uname -r) == 7.3.11-planck4 ]] || exit 78
umask 077
modprobe phy_qcom_qmp_ufs
modprobe ufs_qcom
dir=$(mktemp -d /run/planck-mss.XXXXXX)
declare -A parts=()
for ((try=0;try<40;try++)); do
  for part in /sys/class/block/ufro*[0-9]; do
    [[ -f $part/partition ]] || continue
    disk=$(dirname "$(readlink -f "$part")")
    [[ $(cat "$disk/ro") == 1 && $(cat "$part/ro") == 1 ]] || { echo 'UFS not read-only, abort'; exit 78; }
    label=$(sed -n 's/^PARTNAME=//p' "$part/uevent")
    case ${label,,} in
      modemst1) key=modem_fs1 ;;
      modemst2) key=modem_fs2 ;;
      fsc) key=modem_fsc ;;
      fsg) key=modem_fsg ;;
      *) continue ;;
    esac
    dev=/dev/${part##*/}
    [[ -b $dev ]] || continue
    sectors=$(cat "$part/size")
    (( sectors > 0 && sectors <= 131072 )) || { echo "Unexpected size for $key"; exit 78; }
    [[ ${parts[$key]:-$dev} == "$dev" ]] || { echo "Duplicate $key"; exit 78; }
    parts[$key]=$dev
  done
  [[ -n ${parts[modem_fs1]:-} && -n ${parts[modem_fs2]:-} && -n ${parts[modem_fsg]:-} && -n ${parts[modem_fsc]:-} ]] && break
  sleep 0.5
done
for key in "${!parts[@]}"; do
  ln -s "${parts[$key]}" "$dir/$key"
  echo "Read-only modem partition $key ready"
done
if [[ -z ${parts[modem_fs1]:-} || -z ${parts[modem_fs2]:-} ]]; then
  echo 'Missing modemst1 or modemst2, leaving modem off'
  exit 78
fi
exec rmtfs -r -s -o "$dir"
