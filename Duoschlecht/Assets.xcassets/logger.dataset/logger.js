(function () {
  let oldLog = console.log;
  console.log = function (message) {
    window.webkit.messageHandlers.consoleLog.postMessage(message);
    oldLog.apply(console, arguments);
  };

  let oldWarn = console.warn;
  console.warn = function (message) {
    window.webkit.messageHandlers.consoleLog.postMessage("Warning: " + message);
    oldWarn.apply(console, arguments);
  };

  let oldError = console.error;
  console.error = function (message) {
    window.webkit.messageHandlers.consoleLog.postMessage("Error: " + message);
    oldError.apply(console, arguments);
  };
})();