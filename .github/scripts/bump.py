# Points Formula/swirc.rb at a swirc release: the source tarball and the prebuilt binaries.
# Usage: bump.py TAG SOURCE_SHA256 MACOS_SHA256 LINUX_X86_64_SHA256 LINUX_AARCH64_SHA256
import re, sys
tag, src_sha, mac_sha, x86_sha, arm_sha = sys.argv[1:]
gh = "https://github.com/derekelewis/swirc"
path = "Formula/swirc.rb"
text = open(path).read()

def repoint(text, url_pattern, url, sha):
    rx = re.compile(r'^( *)url "' + url_pattern + r'"\n( *)sha256 "[^"]*"$', re.M)
    text, n = rx.subn(lambda m: f'{m.group(1)}url "{url}"\n{m.group(2)}sha256 "{sha}"', text)
    if n != 1:
        sys.exit(f"expected one url matching {url_pattern}, found {n}")
    return text

text = repoint(text, re.escape(gh) + r'/archive/refs/tags/[^"]+', f"{gh}/archive/refs/tags/{tag}.tar.gz", src_sha)
for target, sha in (("macos-universal", mac_sha), ("linux-x86_64", x86_sha), ("linux-aarch64", arm_sha)):
    asset = f"swirc-{target}.tar.gz"
    text = repoint(text, re.escape(gh) + r'/releases/download/[^/"]+/' + re.escape(asset), f"{gh}/releases/download/{tag}/{asset}", sha)
open(path, "w").write(text)
