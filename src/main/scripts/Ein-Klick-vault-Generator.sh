cd /workspaces/infrastructure/src/main/ansible
VAULT_FILE="inventory/home/group_vars/all/vault.yml"

cat <<EOF > "${VAULT_FILE}"
---
# Automatisch generierte Ansible Vault Secrets ($(date -I))

# --- 1. PKI & Step-CA ---
vault_step_ca_password: "$(openssl rand -hex 24)"
vault_step_ca_provisioner_password: "$(openssl rand -hex 24)"

# --- 2. Vaultwarden ---
vault_vaultwarden_admin_token: "$(openssl rand -hex 32)"
vault_vaultwarden_smtp_user: "vault@dacomb.org"
vault_vaultwarden_smtp_pass: "$(openssl rand -hex 24)"

# --- 3. Mailcow ---
vault_mailcow_db_pass: "$(openssl rand -hex 24)"
vault_mailcow_db_root_pass: "$(openssl rand -hex 24)"
vault_mailcow_redis_pass: "$(openssl rand -hex 24)"
vault_mailcow_noreply_pass: "$(openssl rand -hex 24)"
vault_mailcow_api_key: "$(openssl rand -hex 24)"

# --- 4. Nextcloud & OnlyOffice / Euro-Office ---
vault_nextcloud_admin_pass: "$(openssl rand -hex 24)"
vault_nextcloud_db_pass: "$(openssl rand -hex 24)"
vault_nextcloud_redis_pass: "$(openssl rand -hex 24)"
vault_euro_office_jwt_secret: "$(openssl rand -hex 24)"

# --- 5. Paperless-ngx ---
vault_paperless_admin_user: "admin"
vault_paperless_admin_pass: "$(openssl rand -hex 24)"
vault_paperless_db_pass: "$(openssl rand -hex 24)"
vault_paperless_secret_key: "$(openssl rand -hex 32)"

# --- 6. Immich ---
vault_immich_db_pass: "$(openssl rand -hex 24)"
vault_immich_jwt_secret: "$(openssl rand -hex 32)"

# --- 7. CI/CD, Automation & Doku ---
vault_gitea_admin_pass: "$(openssl rand -hex 24)"
vault_gitea_db_pass: "$(openssl rand -hex 24)"
vault_gitea_secret_key: "$(openssl rand -hex 32)"
vault_jenkins_admin_pass: "$(openssl rand -hex 24)"
vault_n8n_encryption_key: "$(openssl rand -hex 24)"
vault_n8n_db_pass: "$(openssl rand -hex 24)"
vault_xwiki_db_pass: "$(openssl rand -hex 24)"

# --- 8. Backup & Off-Site S3 ---
vault_pbs_admin_pass: "$(openssl rand -hex 24)"
vault_pbs_s3_access_key: "BITTE_ERGÄNZEN"
vault_pbs_s3_secret_key: "BITTE_ERGÄNZEN"
vault_pbs_encryption_password: "$(openssl rand -hex 32)"
EOF

chmod 0600 "${VAULT_FILE}"
ansible-vault encrypt "${VAULT_FILE}"
