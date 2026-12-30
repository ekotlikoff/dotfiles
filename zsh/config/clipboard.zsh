# Map macOS-style pbcopy/pbpaste to the SSH-forwarded clipboard helpers on Linux.
if [[ "$(uname -s)" == "Linux" ]]; then
  alias pbcopy='clip-copy'
  alias pbpaste='clip-paste'
fi
