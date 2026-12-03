module diagnostics;

import std.format : format;
import std.json : JSONType, JSONValue;
import std.regex : ctRegex, matchFirst;
import std.uuid : randomUUID;

string diagnosticId(string candidate) {
    // Only use canonical randomly generated UUIDs for correlation.
    if (!candidate.matchFirst(ctRegex!r"^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$").empty) {
        return candidate;
    }
    return randomUUID().toString();
}

string fieldShape(ref const JSONValue json, string key) {
    if (json.type != JSONType.object || key !in json) {
        return key ~ "=absent";
    }
    auto value = json[key];
    if (value.type != JSONType.string) {
        return key ~ "=other";
    }
    return format!"%s=string:%s"(key, value.str.length);
}

unittest {
    import std.json : parseJSON;
    auto data = parseJSON(q{{"identifier":"fake-private-value","adi_pb":8,"fake-key":"fake-apple-password"}});
    assert(fieldShape(data, "identifier") == "identifier=string:18");
    assert(fieldShape(data, "adi_pb") == "adi_pb=other");
    assert(fieldShape(data, "spim") == "spim=absent");
    const id = "2e75aa04-2195-41d8-92ed-fbf5c94da31c";
    assert(diagnosticId(id) == id);
    assert(diagnosticId("fake-apple-password").length == 36);
}
