.PHONY: help init plan apply destroy fmt validate inventory deploy verify clean

help: ## Show available targets
	@awk 'BEGIN {FS = ":.*##"; printf "Usage:\n  make \033[36m<target>\033[0m\n"} /^[a-zA-Z_-]+:.*?##/ { printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

init: ## terraform init
	terraform -chdir=terraform init

plan: ## terraform plan
	terraform -chdir=terraform plan

apply: ## Create the Proxmox VMs
	terraform -chdir=terraform apply

destroy: ## Destroy the Proxmox VMs
	terraform -chdir=terraform destroy

fmt: ## Format terraform files
	terraform -chdir=terraform fmt -recursive

validate: ## Validate terraform configuration (requires init)
	terraform -chdir=terraform validate

inventory: ## Generate ansible inventory from terraform output
	python3 scripts/gen_inventory.py

deploy: inventory ## Full cluster deployment (ansible)
	cd ansible && ansible-playbook playbooks/cluster.yml

verify: ## Run only the verification playbook
	cd ansible && ansible-playbook playbooks/verify.yml

clean: ## Remove downloaded provider plugins (keeps .terraform.lock.hcl)
	rm -rf terraform/.terraform