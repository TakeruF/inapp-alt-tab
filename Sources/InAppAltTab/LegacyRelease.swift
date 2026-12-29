struct LegacyRelease: Decodable {
    struct Asset: Decodable { let name: String }
    let tag_name: String
    let assets: [Asset]

    var versionWithoutFeed: String? {
        guard ["v1.0.0", "v1.1.0", "v1.1.1", "v1.2.0", "v1.2.1"].contains(tag_name),
              !assets.contains(where: { $0.name == "appcast.xml" }) else { return nil }
        return String(tag_name.dropFirst())
    }
}
