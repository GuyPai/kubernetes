provider "proxmox" {
  endpoint = var.proxmox_endpoint

  # API token authentication (recommended). The token ID and secret can be
  # provided either via terraform.tfvars (gitignored) or via the provider's
  # native environment variables (PROXMOX_VE_API_TOKEN, PROXMOX_VE_USERNAME +
  # PROXMOX_VE_PASSWORD). When the token variables below are empty, the
  # provider falls back to those environment variables.
  api_token = (
    var.proxmox_token_id != "" && var.proxmox_token_secret != ""
    ? "${var.proxmox_token_id}=${var.proxmox_token_secret}"
    : null
  )

  # Skip TLS verification for the self-signed Proxmox certificate.
  # Set proxmox_insecure = false once a valid certificate is installed.
  insecure = var.proxmox_insecure
}