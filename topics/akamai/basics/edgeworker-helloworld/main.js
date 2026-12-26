// An EdgeWorker runs on Akamai's edge servers, between the user and your origin.
export function onClientRequest(request) {
  // Answer health checks at the edge, without contacting the origin.
  if (request.path === '/edge-health') {
    request.respondWith(200, { 'Content-Type': ['text/plain'] }, 'ok from the edge\n');
  }
}

export function onClientResponse(request, response) {
  // Add a security header to every response on the way back to the user.
  response.setHeader('X-Content-Type-Options', 'nosniff');
}
