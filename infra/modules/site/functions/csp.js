// Same-origin static files only. Inline scripts and styles are blocked.
var CSP = [
  "default-src 'none'",
  "script-src 'self'",
  "style-src 'self'",
  "img-src 'self'",
  "font-src 'self'",
  "connect-src 'self'",
  "manifest-src 'self'",
  "base-uri 'none'",
  "form-action 'none'",
  "frame-ancestors 'none'",
].join("; ");

function handler(event) {
  var response = event.response;
  response.headers["content-security-policy"] = { value: CSP };
  return response;
}
