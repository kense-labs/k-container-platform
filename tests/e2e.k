import std;
import container_platform from "..";
import container_platform.internal.platform_val;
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
    exercise_val_branches();
    assert(!container_platform::compatible("s390x", "v1", "v2"));
    print("E2E OK");
}
fn exercise_val_branches() {
    var vp = platform_val::Pool { .. };
    let rich = "{\"a\":null,\"b\":true,\"c\":false,\"d\":-7,\"e\":1.5,\"f\":1.0,\"g\":[],\"h\":[1,2],\"i\":{},\"s\":\"\\\"\\\\\\/\\b\\f\\n\\r\\t\\u0041\\u00e9\\u4e2d\\uD83D\\uDE00\"}";
    let rid, rerr = platform_val::parse_json(vp, rich);
    assert(rid >= 0 && rerr.len == 0);
    let bads = ["", "\"", "\"\\", "\"\\x\"", "\"\\u12\"", "\"\\uGGGG\"", "\"\x01\"", "{1}", "{\"a\"1}", "{\"a\":1", "{\"a\":1 2}", "{\"a\":@}", "[1", "[1 2]", "[@]", "-", "@", "1 2"];
    for b in bads { let bid, berr = platform_val::parse_json(vp, b); assert(bid < 0 && berr.len > 0); }
    let dup_id, dup_err = platform_val::parse_json(vp, "{\"a\":1,\"a\":2}"); assert(dup_id >= 0 && dup_err.len == 0);
    let empty_sp = platform_val::intern(vp, ""); assert(empty_sp.len == 0);
    assert(platform_val::as_str(vp, rid).len == 0 && platform_val::as_str(vp, -1).len == 0);
    let harr = platform_val::obj_get(vp, rid, "h");
    assert(platform_val::arr_get(vp, harr, 1) >= 0 && platform_val::arr_get(vp, harr, 99) == -1 && platform_val::arr_get(vp, -1, 0) == -1);
    assert(platform_val::obj_get(vp, -1, "a") == -1);
}
