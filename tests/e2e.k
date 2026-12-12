import std;
import container_platform from "..";
fn main() {
    let index = """
    {"schemaVersion":2,"manifests":[
    {"mediaType":"application/vnd.oci.image.manifest.v1+json","digest":"sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef","size":542,"platform":{"os":"linux","architecture":"amd64"}},
    {"mediaType":"application/vnd.oci.image.manifest.v1+json","digest":"sha256:123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef0","size":600,"platform":{"os":"linux","architecture":"arm64","variant":"v8"}}]}
    """;
    var a = container_platform::Choice { .. }; var b = container_platform::Choice { .. };
    assert(container_platform::select_platform(index, "linux", "arm64", "", a) == 0 && a.index == 1 && a.size == 600);
    assert(container_platform::select_platform(index, "linux", "amd64", "v1", b) == 0 && b.index == 0 && b.digest[..] != a.digest[..]);
    assert(container_platform::select_platform(index, "linux", "arm64", "v9", a) == 4 && a.index == 1);
    var broken = str(index); let pos = find(broken, "sha256:123"); assert(pos > 0); broken[pos + 7] = 90;
    assert(container_platform::select_platform(broken, "linux", "amd64", "", a) == 3 && a.index == 1);
    assert(container_platform::select_platform(index, "linux", "amd64", "", a) == 0 && a.digest[..] == b.digest[..]);
    print("E2E OK");
}
