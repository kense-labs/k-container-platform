import std;
import container_platform from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let arch = ["amd64", "arm64", "arm", "arm"];
    let extra = ["", "", " ,\"variant\":\"v6\"", " ,\"variant\":\"v7\""];
    let variants = ["", "", "v6", "v7"];
    var n = 0;
    for a in 4 { for b in 4 { for t in 4 { for fault in 4 {
        var doc = str("{\"schemaVersion\":2,\"manifests\":[");
        for j in 2 {
            if j > 0 { doc.push(44); }
            let i = if j == 0 { a } else { b }; let os_name = if fault == 1 && j == 0 { "windows" } else { "linux" };
            let size = if fault == 2 && j == 1 { -1 } else { j + 1 };
            doc.append(str("{\"mediaType\":\"application/vnd.oci.image.manifest.v1+json\",\"digest\":\"sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef\",\"size\":", size, ",\"platform\":{\"os\":\"", os_name, "\",\"architecture\":\"", arch[i], "\"", extra[i], "}}"));
        }
        doc.append("]}"); if fault == 3 { doc.pop(); }
        let first = if a == t && fault != 1 { 0 } else { if b == t { 1 } else { -1 } };
        let want = first >= 0 && fault < 2; var out = container_platform::Choice { .. }; out.index = 77;
        let rc = container_platform::select_platform(doc, "linux", arch[t], variants[t], out);
        law(n, want, rc == 0, if want { out.index == first && out.size == first + 1 && out.digest.len == 71 } else { out.index == 77 && out.digest.len == 0 }); n += 1;
    } } } }
}
