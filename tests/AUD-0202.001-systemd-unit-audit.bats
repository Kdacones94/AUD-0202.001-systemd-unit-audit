#!/usr/bin/env bats

SCRIPT="${BATS_TEST_DIRNAME}/../bin/AUD-0202.001-systemd-unit-audit.sh"

setup() {
    TEST_TMP="$(mktemp -d)"
    SHIM_BIN="${TEST_TMP}/bin"
    mkdir -p "${SHIM_BIN}"
    export CALLS_LOG="${TEST_TMP}/calls.log"
    : > "${CALLS_LOG}"

    cat <<'SHIM' > "${SHIM_BIN}/logger"
#!/usr/bin/env bash
printf 'logger %s
' "$*" >> "${CALLS_LOG}"
exit 0
SHIM
    chmod +x "${SHIM_BIN}/logger"

    export LOG_FILE="${TEST_TMP}/logs/automation.log"
    export STATE_DIR="${TEST_TMP}/state"
}

teardown() {
    rm -rf "${TEST_TMP}"
}

@test "script exists, is executable, and passes bash syntax check" {
    [ -f "${SCRIPT}" ]
    [ -x "${SCRIPT}" ]
    run bash -n "${SCRIPT}"
    [ "${status}" -eq 0 ]
}

@test "--help prints usage and exits 0" {
    run "${SCRIPT}" --help
    [ "${status}" -eq 0 ]
    [[ "${output}" == *"Usage:"* ]]
}

@test "unknown option exits non-zero with error message" {
    run "${SCRIPT}" --unknown-flag
    [ "${status}" -ne 0 ]
    [[ "${output}" == *"Unknown option"* ]]
}

@test "non-root execution is rejected with exit code 1" {
    if [[ "${EUID}" -eq 0 ]]; then
        skip "test runner is already root"
    fi
    run "${SCRIPT}" --dry-run
    [ "${status}" -eq 1 ]
    [[ "${output}" == *"must run as root"* ]]
}

@test "--dry-run returns 0 (OK) when monitored unit is active and makes no filesystem changes" {
    cat <<'SHIM' > "${SHIM_BIN}/systemctl"
#!/usr/bin/env bash
printf 'systemctl %s
' "$*" >> "${CALLS_LOG}"
exit 0
SHIM
    chmod +x "${SHIM_BIN}/systemctl"

    run env PATH="${SHIM_BIN}:${PATH}" MONITOR_UNITS="systemd-journald.service" fakeroot "${SCRIPT}" --dry-run
    [ "${status}" -eq 0 ]
    [ ! -d "${STATE_DIR}" ]
    [ ! -f "${LOG_FILE}" ]
    grep -q "systemctl is-active --quiet systemd-journald.service" "${CALLS_LOG}"
}

@test "returns 1 (Warning) when monitored unit is inactive" {
    cat <<'SHIM' > "${SHIM_BIN}/systemctl"
#!/usr/bin/env bash
printf 'systemctl %s
' "$*" >> "${CALLS_LOG}"
exit 3
SHIM
    chmod +x "${SHIM_BIN}/systemctl"

    run env PATH="${SHIM_BIN}:${PATH}" MONITOR_UNITS="fake-down.service" fakeroot "${SCRIPT}" --dry-run
    [ "${status}" -eq 1 ]
    [[ "${output}" == *"Unit fake-down.service is not active."* ]]
}
