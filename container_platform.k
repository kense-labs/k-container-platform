namespace container_platform;
import std;
import .internal.platform_val;
struct Choice { index: i64 = -1, digest: u8[..71] = "", size: i64 = 0 }
inline fn platform_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "invalid target"; } if rc == 2 { return "invalid image index"; } if rc == 3 { return "malformed manifest descriptor"; } return "no matching platform";
}
inline fn token(s: const u8[:]) -> bool {
    if s.len == 0 || s.len > 64 { return false; }
    for c in s { if !(c >= 97 && c <= 122) && !(c >= 48 && c <= 57) && c != 95 && c != 45 && c != 46 { return false; } } return true;
}
inline fn digest_ok(s: const u8[:]) -> bool {
    if s.len != 71 || !starts_with(s, "sha256:") { return false; }
    for b in s[7..] { if !(b >= 97 && b <= 102) && !(b >= 48 && b <= 57) { return false; } } return true;
}
inline fn compatible(arch: const u8[:], wanted: const u8[:], actual: const u8[:]) -> bool {
    if wanted == actual { return true; }
    if arch == "arm64" { return (wanted == "" && actual == "v8") || (wanted == "v8" && actual == ""); }
    if arch == "amd64" { return (wanted == "" && actual == "v1") || (wanted == "v1" && actual == ""); }
    return false;
}
fn select_platform(data: const u8[:], os_name: const u8[:], arch: const u8[:], variant: const u8[:], out: Choice&) -> i64 {
    if !token(os_name) || !token(arch) || (variant.len > 0 && !token(variant)) { return 1; }
    if data.len > 1048576 { return 2; }
    var p = platform_val::Pool { .. }; let root, err = platform_val::parse_json(p, data);
    if err.len != 0 || root < 0 || p.vals[root].kind != platform_val::KIND_OBJ { return 2; }
    let schema = platform_val::obj_get(p, root, "schemaVersion");
    if schema < 0 || p.vals[schema].kind != platform_val::KIND_INT || p.vals[schema].ival != 2 { return 2; }
    let media = platform_val::obj_get(p, root, "mediaType");
    if media >= 0 && platform_val::as_str(p, media) != "application/vnd.oci.image.index.v1+json" && platform_val::as_str(p, media) != "application/vnd.docker.distribution.manifest.list.v2+json" { return 2; }
    let arr = platform_val::obj_get(p, root, "manifests");
    if arr < 0 || p.vals[arr].kind != platform_val::KIND_ARR || platform_val::arr_len(p, arr) > 256 { return 2; }
    var result = Choice { .. };
    for i in platform_val::arr_len(p, arr) {
        let d = platform_val::arr_get(p, arr, i); if d < 0 || p.vals[d].kind != platform_val::KIND_OBJ { return 3; }
        let kind = platform_val::obj_get_str(p, d, "mediaType");
        if kind.len == 0 { return 3; }
        if kind != "application/vnd.oci.image.manifest.v1+json" && kind != "application/vnd.docker.distribution.manifest.v2+json" { continue; }
        let digest = platform_val::obj_get_str(p, d, "digest"); let size = platform_val::obj_get(p, d, "size");
        if !digest_ok(digest) || size < 0 || p.vals[size].kind != platform_val::KIND_INT || p.vals[size].ival < 0 { return 3; }
        let target = platform_val::obj_get(p, d, "platform"); if target < 0 { continue; }
        if p.vals[target].kind != platform_val::KIND_OBJ { return 3; }
        let system = platform_val::obj_get_str(p, target, "os"); let cpu = platform_val::obj_get_str(p, target, "architecture");
        let v = platform_val::obj_get_str(p, target, "variant");
        if !token(system) || !token(cpu) || (platform_val::obj_has(p, target, "variant") && !token(v)) { return 3; }
        if result.index < 0 && system == os_name && cpu == arch && compatible(arch, variant, v) {
            result = Choice { i, digest, p.vals[size].ival };
        }
    }
    if result.index < 0 { return 4; } out = result; return 0;
}
