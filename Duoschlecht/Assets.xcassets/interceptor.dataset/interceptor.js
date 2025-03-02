(function () {
  const KNOWN_URL = /duolingo.com\/2017-06-30\/users\/\d+/

  window.extractedAuthToken = null;
  window.extractedUserId = null;

  function extractAuthHeader(headers) {
    try {
      if (headers) {
        let authHeader = headers["Authorization"];
        if (authHeader) {
          window.extractedAuthToken = authHeader;
          console.log("Captured Token:", authHeader);
        }
      }
    } catch (e) {}
  }

  function extractUserId(url) {
    try {
      if (url.match(KNOWN_URL)) {
        window.extractedUserId = url.split("/")[5].split("?")[0]
      }
    } catch(e){}
  }

  // Hook into Fetch API
  let originalFetch = window.fetch;
  window.fetch = function (input, init) {
    let url = (typeof input === "string") ? input : input.url;
    if (url) { extractUserId(url) }

    extractAuthHeader(init.headers);
    return originalFetch(input, init)
  };
})()