# If no Bitwarden CLI session is present, unlock the desktop vault and capture the session token.
_bw_ensure_session() {
  if [ -z "${BW_SESSION:-}" ]; then
    export BW_SESSION="$(bw unlock --raw 2>/dev/null || true)"
  fi
}

# Return the value of a custom field from a Bitwarden item by its name.
bw_field() {
  _bw_ensure_session
  local item_name="$1" field_name="$2"
  bw get item "$item_name" \
    | jq -r --arg f "$field_name" '
        (.fields // [])[] | select(.name == $f) | .value // empty
      '
}
