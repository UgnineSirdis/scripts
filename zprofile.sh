PATH="$SCRIPTS_DIR:$HOME/.local/bin:$PATH"
go env GOPATH && PATH="$PATH:$(go env GOPATH)/bin" || echo "GOPATH is not set"

alias jump-test="tsh kube login --proxy=bastion.man.nebiusinfra.net:443 man-common-testing && kubectl exec -it ydb-jump-host-0 -n ydb-global -- env YDB_TOKEN=\$(npc --profile testing iam get-access-token) bash"
alias jump-test-man-disks-ext="tsh kube login --proxy=bastion.man.nebiusinfra.net:443 man-compute-testing && kubectl exec -it ydb-jump-host-0 -n ydb-disks-ext -- env YDB_TOKEN=\$(npc --profile testing iam get-access-token) bash"
alias jump-test-man-disks-int="tsh kube login --proxy=bastion.man.nebiusinfra.net:443 man-common-testing && kubectl exec -it ydb-jump-host-0 -n ydb-global -- env YDB_TOKEN=\$(npc --profile testing iam get-access-token) bash"
alias jump-test-man-s3="tsh kube login --proxy=bastion.man.nebiusinfra.net:443 man-common-testing && kubectl exec -it ydb-jump-host-0 -n ydb-global -- env YDB_TOKEN=\$(npc --profile testing iam get-access-token) bash"
alias jump-test-man-s3-beta="tsh kube login --proxy=bastion.man.nebiusinfra.net:443 man-common-testing && kubectl exec -it ydb-jump-host-0 -n ydb-global -- env YDB_TOKEN=\$(npc --profile testing iam get-access-token) bash"
alias jump-test-kcs="tsh kube login --proxy=bastion.kcs.nebiusinfra.net:443 kcs-common-testing && kubectl exec -it ydb-jump-host-0 -n ydb-global -- env YDB_TOKEN=\$(npc --profile testing iam get-access-token) bash"
alias jump-test-kcs-disks-ext="tsh kube login --proxy=bastion.kcs.nebiusinfra.net:443 kcs-compute-testing && kubectl exec -it ydb-jump-host-0 -n ydb-disks-ext -- env YDB_TOKEN=\$(npc --profile testing iam get-access-token) bash"
alias jump-test-kcs-disks-int="tsh kube login --proxy=bastion.kcs.nebiusinfra.net:443 kcs-common-testing && kubectl exec -it ydb-jump-host-0 -n ydb-global -- env YDB_TOKEN=\$(npc --profile testing iam get-access-token) bash"
alias jump-dev="tsh kube login --proxy=bastion.man.nebiusinfra.net:443 man-ydb-dev && kubectl exec -it ydb-jump-host-0 -n ydb-dev -- env YDB_TOKEN=\$(npc --profile testing iam get-access-token) bash"
alias jump-slice="tsh kube login --proxy=bastion.man.nebiusinfra.net:443 man-ydb-dev && kubectl exec -it ydb-jump-host-0 -n ydb-dev -- env YDB_TOKEN=\$(npc --profile testing iam get-access-token) bash"
alias jump-dev-disks="tsh kube login --proxy=bastion.man.nebiusinfra.net:443 man-ydb-dev && kubectl exec -it ydb-jump-host-0 -n ydb-dev -- env YDB_TOKEN=\$(npc --profile testing iam get-access-token) bash"
alias jump-dev-s3="tsh kube login --proxy=bastion.man.nebiusinfra.net:443 man-ydb-dev && kubectl exec -it ydb-jump-host-0 -n ydb-dev -- env YDB_TOKEN=\$(npc --profile testing iam get-access-token) bash"
alias jump-dev-fullflash="tsh kube login --proxy=bastion.man.nebiusinfra.net:443 man-ydb-dev && kubectl exec -it ydb-jump-host-0 -n ydb-dev -- env YDB_TOKEN=\$(npc --profile testing iam get-access-token) bash"
alias jump-dev-fullflash-perf="tsh kube login --proxy=bastion.man.nebiusinfra.net:443 man-ydb-dev && kubectl exec -it ydb-jump-host-0 -n ydb-dev -- env YDB_TOKEN=\$(npc --profile testing iam get-access-token) bash"
alias jump-dev-fullflash-s1="tsh kube login --proxy=bastion.man.nebiusinfra.net:443 man-ydb-dev && kubectl exec -it ydb-jump-host-0 -n ydb-dev -- env YDB_TOKEN=\$(npc --profile testing iam get-access-token) bash"
alias jump-dev-fullflash-storage="tsh kube login --proxy=bastion.man.nebiusinfra.net:443 man-ydb-dev && kubectl exec -it ydb-jump-host-0 -n ydb-dev -- env YDB_TOKEN=\$(npc --profile testing iam get-access-token) bash"
alias jump-preprod-man-disks-ext="tsh kube login --proxy=bastion.man.nebiusinfra.net:443 man-compute-preprod && kubectl exec -it ydb-jump-host-0 -n ydb -- env YDB_TOKEN=\$(npc --profile testing iam get-access-token) bash"

alias jump-prod-bic="tsh kube login --proxy=bastion.bic.nebiusinfra.net:443 bic-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-bic-disks-ext="tsh kube login --proxy=bastion.bic.nebiusinfra.net:443 bic-compute-prod && kubectl exec -it ydb-jump-host-0 -n ydb-disks-ext-a -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-bic-disks-int="tsh kube login --proxy=bastion.bic.nebiusinfra.net:443 bic-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-bst="tsh kube login --proxy=bastion.bst.nebiusinfra.net:443 bst-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-bst-disks-ext="tsh kube login --proxy=bastion.bst.nebiusinfra.net:443 bst-compute-prod && kubectl exec -it ydb-jump-host-0 -n ydb-disks-ext-a -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-bst-disks-int="tsh kube login --proxy=bastion.bst.nebiusinfra.net:443 bst-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-eee="tsh kube login --proxy=bastion.eee.nebiusinfra.net:443 eee-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-eee-disks-ext="tsh kube login --proxy=bastion.eee.nebiusinfra.net:443 eee-compute-prod && kubectl exec -it ydb-jump-host-0 -n ydb-disks-ext-a -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-eee-disks-int="tsh kube login --proxy=bastion.eee.nebiusinfra.net:443 eee-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-irg="tsh kube login --proxy=bastion.irg.nebiusinfra.net:443 irg-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-irg-disks-ext="tsh kube login --proxy=bastion.irg.nebiusinfra.net:443 irg-compute-prod && kubectl exec -it ydb-jump-host-0 -n ydb-disks-ext-a -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-irg-disks-int="tsh kube login --proxy=bastion.irg.nebiusinfra.net:443 irg-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-irg-s3="tsh kube login --proxy=bastion.irg.nebiusinfra.net:443 irg-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-kao="tsh kube login --proxy=bastion.kao.nebiusinfra.net:443 kao-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-kao-disks-ext="tsh kube login --proxy=bastion.kao.nebiusinfra.net:443 kao-compute-prod && kubectl exec -it ydb-jump-host-0 -n ydb-disks-ext-a -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-kao-disks-int="tsh kube login --proxy=bastion.kao.nebiusinfra.net:443 kao-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-kcs="tsh kube login --proxy=bastion.kcs.nebiusinfra.net:443 kcs-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-kcs-disks-ext="tsh kube login --proxy=bastion.kcs.nebiusinfra.net:443 kcs-compute-prod && kubectl exec -it ydb-jump-host-0 -n ydb-disks-ext-a -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-kcs-disks-int="tsh kube login --proxy=bastion.kcs.nebiusinfra.net:443 kcs-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-kcs-s3="tsh kube login --proxy=bastion.kcs.nebiusinfra.net:443 kcs-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-kef="tsh kube login --proxy=bastion.kef.nebiusinfra.net:443 kef-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-kef-disks-ext="tsh kube login --proxy=bastion.kef.nebiusinfra.net:443 kef-compute-prod && kubectl exec -it ydb-jump-host-0 -n ydb-disks-ext-a -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-kef-disks-int="tsh kube login --proxy=bastion.kef.nebiusinfra.net:443 kef-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-kef-s3="tsh kube login --proxy=bastion.kef.nebiusinfra.net:443 kef-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-lcp="tsh kube login --proxy=bastion.lcp.nebiusinfra.net:443 lcp-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-lcp-disks-ext="tsh kube login --proxy=bastion.lcp.nebiusinfra.net:443 lcp-compute-prod && kubectl exec -it ydb-jump-host-0 -n ydb-disks-ext-a -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-lcp-disks-int="tsh kube login --proxy=bastion.lcp.nebiusinfra.net:443 lcp-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-lcp-s3="tsh kube login --proxy=bastion.lcp.nebiusinfra.net:443 lcp-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-lne="tsh kube login --proxy=bastion.lne.nebiusinfra.net:443 lne-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-lne-disks-ext="tsh kube login --proxy=bastion.lne.nebiusinfra.net:443 lne-compute-prod && kubectl exec -it ydb-jump-host-0 -n ydb-disks-ext-a -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-lne-disks-int="tsh kube login --proxy=bastion.lne.nebiusinfra.net:443 lne-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-mad="tsh kube login --proxy=bastion.mad.nebiusinfra.net:443 mad-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-mad-disks-ext="tsh kube login --proxy=bastion.mad.nebiusinfra.net:443 mad-compute-prod && kubectl exec -it ydb-jump-host-0 -n ydb-disks-ext-a -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-mad-disks-int="tsh kube login --proxy=bastion.mad.nebiusinfra.net:443 mad-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-man="tsh kube login --proxy=bastion.man.nebiusinfra.net:443 man-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-man-disks-ext="tsh kube login --proxy=bastion.man.nebiusinfra.net:443 man-compute-prod && kubectl exec -it ydb-jump-host-0 -n ydb-disks-ext-a -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-man-disks-int="tsh kube login --proxy=bastion.man.nebiusinfra.net:443 man-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-man-s3="tsh kube login --proxy=bastion.man.nebiusinfra.net:443 man-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-mas="tsh kube login --proxy=bastion.mas.nebiusinfra.net:443 mas-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-mas-disks-ext="tsh kube login --proxy=bastion.mas.nebiusinfra.net:443 mas-compute-prod && kubectl exec -it ydb-jump-host-0 -n ydb-disks-ext-a -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-mas-disks-int="tsh kube login --proxy=bastion.mas.nebiusinfra.net:443 mas-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-mas-s3="tsh kube login --proxy=bastion.mas.nebiusinfra.net:443 mas-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-mdc="tsh kube login --proxy=bastion.mdc.nebiusinfra.net:443 mdc-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-mdc-disks-ext="tsh kube login --proxy=bastion.mdc.nebiusinfra.net:443 mdc-compute-prod && kubectl exec -it ydb-jump-host-0 -n ydb-disks-ext-a -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-mdc-disks-int="tsh kube login --proxy=bastion.mdc.nebiusinfra.net:443 mdc-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-mdc-s3="tsh kube login --proxy=bastion.mdc.nebiusinfra.net:443 mdc-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-mdc-s3-test="tsh kube login --proxy=bastion.mdc.nebiusinfra.net:443 mdc-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-pa10="tsh kube login --proxy=bastion.pa10.nebiusinfra.net:443 pa10-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-pa10-disks-ext="tsh kube login --proxy=bastion.pa10.nebiusinfra.net:443 pa10-compute-prod && kubectl exec -it ydb-jump-host-0 -n ydb-disks-ext-a -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-pa10-disks-int="tsh kube login --proxy=bastion.pa10.nebiusinfra.net:443 pa10-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"
alias jump-prod-pa10-s3="tsh kube login --proxy=bastion.pa10.nebiusinfra.net:443 pa10-common-prod && kubectl exec -it ydb-jump-host-0 -n ydb-common -- env YDB_TOKEN=\$(npc --profile prod iam get-access-token) bash"

# How to find the cluster's context:
#   tsh kube login
# then:
#   kubectl config current-context
alias k9s-test='kubectl config use-context bastion-man-man-common-testing && k9s -n ydb-global'
alias k9s-test-man-disks-ext='kubectl config use-context bastion-man-man-compute-testing && k9s -n ydb-disks-ext'
alias k9s-test-man-disks-int='kubectl config use-context bastion-man-man-common-testing && k9s -n ydb-disks-int'
alias k9s-test-man-s3='kubectl config use-context bastion-man-man-common-testing && k9s -n ydb-s3-pre'
alias k9s-test-man-s3-beta='kubectl config use-context bastion-man-man-common-testing && k9s -n ydb-s3'
alias k9s-test-kcs='kubectl config use-context bastion-kcs-kcs-common-testing && k9s -n ydb-global'
alias k9s-test-kcs-disks-ext='kubectl config use-context bastion-kcs-kcs-compute-testing && k9s -n ydb-disks-ext'
alias k9s-test-kcs-disks-int='kubectl config use-context bastion-kcs-kcs-common-testing && k9s -n ydb-disks-int'
alias k9s-dev='kubectl config use-context bastion-man-man-ydb-dev && k9s -n ydb-dev'
alias k9s-slice='kubectl config use-context bastion-man-man-ydb-dev && k9s -n ydb-slice-1'
alias k9s-dev-disks='kubectl config use-context bastion-man-man-ydb-dev && k9s -n ydb-disks-dev'
alias k9s-dev-s3='kubectl config use-context bastion-man-man-ydb-dev && k9s -n ydb-s3-dev'
alias k9s-dev-fullflash='kubectl config use-context bastion-man-man-ydb-dev && k9s -n ydb-fullflash-dev'
alias k9s-dev-fullflash-perf='kubectl config use-context bastion-man-man-ydb-dev && k9s -n ydb-fullflash-env-perf'
alias k9s-dev-fullflash-s1='kubectl config use-context bastion-man-man-ydb-dev && k9s -n ydb-fullflash-env-s1'
alias k9s-dev-fullflash-storage='kubectl config use-context bastion-man-man-ydb-dev && k9s -n ydb-fullflash-env-storage'
alias k9s-preprod-man-disks-ext='kubectl config use-context bastion-man-man-compute-preprod && k9s -n ydb-disks-ext'

alias k9s-prod-bic='kubectl config use-context bastion-bic-bic-common-prod && k9s -n ydb-common'
alias k9s-prod-bic-disks-ext='kubectl config use-context bastion-bic-bic-compute-prod && k9s -n ydb-disks-ext-a'
alias k9s-prod-bic-disks-int='kubectl config use-context bastion-bic-bic-common-prod && k9s -n ydb-disks-int-a'
alias k9s-prod-bst='kubectl config use-context bastion-bst-bst-common-prod && k9s -n ydb-common'
alias k9s-prod-bst-disks-ext='kubectl config use-context bastion-bst-bst-compute-prod && k9s -n ydb-disks-ext-a'
alias k9s-prod-bst-disks-int='kubectl config use-context bastion-bst-bst-common-prod && k9s -n ydb-disks-int-a'
alias k9s-prod-eee='kubectl config use-context bastion-eee-eee-common-prod && k9s -n ydb-common'
alias k9s-prod-eee-disks-ext='kubectl config use-context bastion-eee-eee-compute-prod && k9s -n ydb-disks-ext-a'
alias k9s-prod-eee-disks-int='kubectl config use-context bastion-eee-eee-common-prod && k9s -n ydb-disks-int-a'
alias k9s-prod-irg='kubectl config use-context bastion-irg-irg-common-prod && k9s -n ydb-common'
alias k9s-prod-irg-disks-ext='kubectl config use-context bastion-irg-irg-compute-prod && k9s -n ydb-disks-ext-a'
alias k9s-prod-irg-disks-int='kubectl config use-context bastion-irg-irg-common-prod && k9s -n ydb-disks-int-a'
alias k9s-prod-irg-s3='kubectl config use-context bastion-irg-irg-common-prod && k9s -n ydb-s3'
alias k9s-prod-kao='kubectl config use-context bastion-kao-kao-common-prod && k9s -n ydb-common'
alias k9s-prod-kao-disks-ext='kubectl config use-context bastion-kao-kao-compute-prod && k9s -n ydb-disks-ext-a'
alias k9s-prod-kao-disks-int='kubectl config use-context bastion-kao-kao-common-prod && k9s -n ydb-disks-int-a'
alias k9s-prod-kcs='kubectl config use-context bastion-kcs-kcs-common-prod && k9s -n ydb-common'
alias k9s-prod-kcs-disks-ext='kubectl config use-context bastion-kcs-kcs-compute-prod && k9s -n ydb-disks-ext-a'
alias k9s-prod-kcs-disks-int='kubectl config use-context bastion-kcs-kcs-common-prod && k9s -n ydb-disks-int-a'
alias k9s-prod-kcs-s3='kubectl config use-context bastion-kcs-kcs-common-prod && k9s -n ydb-s3'
alias k9s-prod-kef='kubectl config use-context bastion-kef-kef-common-prod && k9s -n ydb-common'
alias k9s-prod-kef-disks-ext='kubectl config use-context bastion-kef-kef-compute-prod && k9s -n ydb-disks-ext-a'
alias k9s-prod-kef-disks-int='kubectl config use-context bastion-kef-kef-common-prod && k9s -n ydb-disks-int-a'
alias k9s-prod-kef-s3='kubectl config use-context bastion-kef-kef-common-prod && k9s -n ydb-s3'
alias k9s-prod-lcp='kubectl config use-context bastion-lcp-lcp-common-prod && k9s -n ydb-common'
alias k9s-prod-lcp-disks-ext='kubectl config use-context bastion-lcp-lcp-compute-prod && k9s -n ydb-disks-ext-a'
alias k9s-prod-lcp-disks-int='kubectl config use-context bastion-lcp-lcp-common-prod && k9s -n ydb-disks-int-a'
alias k9s-prod-lcp-s3='kubectl config use-context bastion-lcp-lcp-common-prod && k9s -n ydb-s3-ff'
alias k9s-prod-lne='kubectl config use-context bastion-lne-lne-common-prod && k9s -n ydb-common'
alias k9s-prod-lne-disks-ext='kubectl config use-context bastion-lne-lne-compute-prod && k9s -n ydb-disks-ext-a'
alias k9s-prod-lne-disks-int='kubectl config use-context bastion-lne-lne-common-prod && k9s -n ydb-disks-int-a'
alias k9s-prod-mad='kubectl config use-context bastion-mad-mad-common-prod && k9s -n ydb-common'
alias k9s-prod-mad-disks-ext='kubectl config use-context bastion-mad-mad-compute-prod && k9s -n ydb-disks-ext-a'
alias k9s-prod-mad-disks-int='kubectl config use-context bastion-mad-mad-common-prod && k9s -n ydb-disks-int-a'
alias k9s-prod-man='kubectl config use-context bastion-man-man-common-prod && k9s -n ydb-common'
alias k9s-prod-man-disks-ext='kubectl config use-context bastion-man-man-compute-prod && k9s -n ydb-disks-ext-a'
alias k9s-prod-man-disks-int='kubectl config use-context bastion-man-man-common-prod && k9s -n ydb-disks-int-a'
alias k9s-prod-man-s3='kubectl config use-context bastion-man-man-common-prod && k9s -n ydb-s3'
alias k9s-prod-mas='kubectl config use-context bastion-mas-mas-common-prod && k9s -n ydb-common'
alias k9s-prod-mas-disks-ext='kubectl config use-context bastion-mas-mas-compute-prod && k9s -n ydb-disks-ext-a'
alias k9s-prod-mas-disks-int='kubectl config use-context bastion-mas-mas-common-prod && k9s -n ydb-disks-int-a'
alias k9s-prod-mas-s3='kubectl config use-context bastion-mas-mas-common-prod && k9s -n ydb-s3'
alias k9s-prod-mdc='kubectl config use-context bastion-mdc-mdc-common-prod && k9s -n ydb-common'
alias k9s-prod-mdc-disks-ext='kubectl config use-context bastion-mdc-mdc-compute-prod && k9s -n ydb-disks-ext-a'
alias k9s-prod-mdc-disks-int='kubectl config use-context bastion-mdc-mdc-common-prod && k9s -n ydb-disks-int-a'
alias k9s-prod-mdc-s3='kubectl config use-context bastion-mdc-mdc-common-prod && k9s -n ydb-s3'
alias k9s-prod-mdc-s3-test='kubectl config use-context bastion-mdc-mdc-common-prod && k9s -n ydb-fullflash-dev'
alias k9s-prod-pa10='kubectl config use-context bastion-pa10-pa10-common-prod && k9s -n ydb-common'
alias k9s-prod-pa10-disks-ext='kubectl config use-context bastion-pa10-pa10-compute-prod && k9s -n ydb-disks-ext-a'
alias k9s-prod-pa10-disks-int='kubectl config use-context bastion-pa10-pa10-common-prod && k9s -n ydb-disks-int-a'
alias k9s-prod-pa10-s3='kubectl config use-context bastion-pa10-pa10-common-prod && k9s -n ydb-s3'
