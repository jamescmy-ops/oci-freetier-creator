#!/usr/bin/env bash
set +x  # Prevent trace-mode from leaking secrets
set -euo pipefail

TOOL_DIR="/tmp/oci-tool"

setup_config() {
    # Write OCI config file
    cat > "${TOOL_DIR}/oci_config" <<EOF
[DEFAULT]
user=${OCI_USER_OCID}
fingerprint=${OCI_FINGERPRINT}
tenancy=${OCI_TENANCY_OCID}
region=${OCI_REGION}
key_file=${TOOL_DIR}/oci_api_private_key.pem
EOF

    # Write API private key
    printf '%s\n' "${OCI_API_PRIVATE_KEY}" > "${TOOL_DIR}/oci_api_private_key.pem"
    chmod 600 "${TOOL_DIR}/oci_api_private_key.pem"

    # Write SSH public key
    printf '%s\n' "${SSH_PUBLIC_KEY}" > "${TOOL_DIR}/id_rsa.pub"
}

write_env() {
    local display_name="${DISPLAY_NAME:-my-arm-ubuntu-instance}"

    cat > "${TOOL_DIR}/oci.env" <<EOF
OCI_CONFIG=${TOOL_DIR}/oci_config
OCT_FREE_AD=${OCT_FREE_AD}
DISPLAY_NAME=${display_name}
OCI_COMPUTE_SHAPE=VM.Standard.A1.Flex
SECOND_MICRO_INSTANCE=False
REQUEST_WAIT_TIME_SECS=60
SSH_AUTHORIZED_KEYS_FILE=${TOOL_DIR}/id_rsa.pub
OCI_SUBNET_ID=
OCI_IMAGE_ID=
OPERATING_SYSTEM=Canonical Ubuntu
OS_VERSION=22.04
ASSIGN_PUBLIC_IP=true
BOOT_VOLUME_SIZE=50
NOTIFY_EMAIL=False
EMAIL=
EMAIL_PASSWORD=
DISCORD_WEBHOOK=
EOF
}

case "${1:-}" in
    setup)
        setup_config
        ;;
    write-env)
        write_env
        ;;
    all)
        setup_config
        write_env
        ;;
    *)
        echo "Usage: $0 {setup|write-env|all}"
        exit 1
        ;;
esac
