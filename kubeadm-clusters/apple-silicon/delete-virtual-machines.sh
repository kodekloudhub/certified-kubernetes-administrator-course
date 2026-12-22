#!/usr/bin/env bash

set -eo pipefail

NUM_WORKER_NODES=2
MEM_GB=$(( $(sysctl hw.memsize | cut -d ' ' -f 2) /  1073741824 ))

[ $MEM_GB -lt 16 ] && NUM_WORKER_NODES=1

workers=$(for n in $(seq 1 $NUM_WORKER_NODES) ; do echo -n "node0$n " ; done)

for n in $workers controlplane
do
    multipass stop $n
    multipass delete --purge $n
done

# macOS keeps the DHCP leases of deleted VMs. Offer to remove them.
LEASE_FILE=/var/db/dhcpd_leases
vm_names="$workers controlplane"

# Reads the lease file and prints the lease blocks for this lab's VMs (mode=show),
# or everything except those blocks (mode=remove). Names must match exactly.
filter_leases() {
    awk -v mode="$1" -v names="$vm_names" '
        BEGIN { count = split(names, list, " "); for (i = 1; i <= count; i++) ours[list[i]] = 1 }
        !in_block && /^[ \t]*\{/ { in_block = 1; block = ""; match_found = 0 }
        !in_block { if (mode == "remove") print; next }
        {
            block = block $0 "\n"
            line = $0
            gsub(/^[ \t]+|[ \t\r]+$/, "", line)
            if (line ~ /^name=/ && (substr(line, 6) in ours)) match_found = 1
            if (line == "}") {
                if ((mode == "show") == match_found) printf "%s", block
                in_block = 0
            }
        }
        # Never drop a block that has no closing brace
        END { if (in_block && mode == "remove") printf "%s", block }
    ' "$LEASE_FILE"
}

print_manual_instructions() {
    echo
    echo "You should now remove all the following lines from $LEASE_FILE"
    echo
    echo "$leases"
    echo
    cat <<EOF
Use the following command to do this

  sudo vi $LEASE_FILE

EOF
}

remove_leases() {
    local new_leases
    new_leases=$(mktemp) || return 1

    # The original is kept as a backup. Copying over the file keeps its owner and permissions.
    if sudo -v \
        && filter_leases remove > "$new_leases" \
        && sudo cp -p "$LEASE_FILE" "$LEASE_FILE.bak" \
        && sudo cp "$new_leases" "$LEASE_FILE"
    then
        rm -f "$new_leases"
        return 0
    fi

    rm -f "$new_leases"
    return 1
}

if [ ! -f "$LEASE_FILE" ]
then
    exit 0
fi

if ! command -v awk > /dev/null
then
    leases=$(egrep -A 5 -B 1 'name=(controlplane|node01|node02)$' "$LEASE_FILE" || true)
    print_manual_instructions
    exit 0
fi

leases=$(filter_leases show)

if [ -z "$leases" ]
then
    echo "No DHCP leases to clean up."
    exit 0
fi

# Only offer if we can ask the question and have the tools to do it
if [ ! -t 0 ] || ! command -v sudo > /dev/null || ! command -v mktemp > /dev/null
then
    print_manual_instructions
    exit 0
fi

echo
echo "The deleted VMs have left these DHCP leases in $LEASE_FILE"
echo
echo "$leases"
echo
read -r -p "Remove them now? You may be asked for your Mac password (y/n)? " ans || ans=n

if [ "$ans" != 'y' ]
then
    print_manual_instructions
elif remove_leases
then
    echo "DHCP leases removed. The previous file was saved as $LEASE_FILE.bak"
else
    echo "Could not update $LEASE_FILE"
    print_manual_instructions
fi
