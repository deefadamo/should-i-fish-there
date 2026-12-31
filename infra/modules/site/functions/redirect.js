// Terraform template: apex_domain is filled in by templatefile().
// Redirects www to the apex, keeping the path and query string. The target host
// is fixed, so a request cannot steer the redirect to another site.
var APEX = "${apex_domain}";

function handler(event) {
  var request = event.request;
  var host = request.headers.host ? request.headers.host.value.toLowerCase() : "";

  if (host !== "www." + APEX) {
    return request;
  }

  // undefined without a "?", and "" for a bare "?".
  var query = request.rawQueryString();
  var location = "https://" + APEX + request.uri;
  if (typeof query === "string" && query !== "") {
    location += "?" + query;
  }

  return {
    statusCode: 301,
    statusDescription: "Moved Permanently",
    headers: {
      location: { value: location },
      // AWS does not document whether the response headers policy covers
      // responses generated here. Same value as the managed policy.
      "strict-transport-security": { value: "max-age=31536000" },
    },
  };
}
