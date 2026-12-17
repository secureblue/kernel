# shellcheck shell=bash
list-selects symbol:
    #!/usr/bin/env bash
    set -euo pipefail
    fedora_version='f45'
    fedora_spec_repo=https://src.fedoraproject.org/rpms/kernel
    fedora_spec_checkout_path="fedora_spec_tree${fedora_version}"
    if [[ ! -d "${fedora_spec_checkout_path}" ]]; then
        git clone --depth 1 -b "${fedora_version}" "${fedora_spec_repo}" "${fedora_spec_checkout_path}"
    fi
    git -C "${fedora_spec_checkout_path}" pull -q
    linux_version=$(sed -n 's/^%define specrpmversion //p' "${fedora_spec_checkout_path}/kernel.spec")
    kconftree_dir="kconftree${linux_version}"
    linux_repo=https://github.com/gregkh/linux
    if [[ ! -d "${kconftree_dir}" ]]; then
        git clone --depth 1 --filter=blob:none --sparse -b "v${linux_version}" "${linux_repo}" "${kconftree_dir}"
        git -C "${kconftree_dir}" sparse-checkout set --no-cone 'Kconfig*'
    fi
    symbol='{{ trim_start_match(symbol, "CONFIG_") }}'
    grep -rwI -e config -e menuconfig -e "select ${symbol}" "${kconftree_dir}" | grep -B1 -w "select ${symbol}" || echo "nothing selects CONFIG_${symbol}"
