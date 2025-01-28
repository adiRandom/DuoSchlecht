const DUOLINGO_URL = "https://www.duolingo.com/*"
const AUTH_HEADER_NAME = "Authorization"
const KNOWN_URL = /duolingo.com\/2017-06-30\/users\/\d+/
const LEARNT_LEXEMS_SEGMENT = "/courses/de/en/learned-lexemes?limit=50&sortBy=LEARNED_DATE&startIndex="
const CHANGE_LANGUGE_SEGMENT = "?fields=courses,currentCourse,fromLanguage,learningLanguage"
const CURRENT_COURSE_SEGMENT = "?fields=currentCourse"
const GERMAN_COURSE = "de"
const BASE_URL = "https://www.duolingo.com/2017-06-30/users/"

const DELTA = 1000 * 30
let lastRequestTime = 0;

let authToken = null;
// https://www.duolingo.com/2017-06-30/users/{user_id}
let userId = null;

// TODO: Extract this from page
let lastKnownLexems = 0;


function sendMessageToNative(message){
	browser.runtime.sendNativeMessage("app.randomsoft.Duoschlecht", message, ()=>{});
}

function extractRequestInfo(requestDetails){
	console.log(requestDetails)
	
	userId = requestDetails.url.split("/")[5].split("?")[0]
	authToken = requestDetails.requestHeaders.find(header => header.name = AUTH_HEADER_NAME).value
}


console.log("Hello")

browser.webRequest.onBeforeSendHeaders.addListener(async details => {
	console.log("Here", details.url)
	if(details.url.search(KNOWN_URL) !== -1){
		console.log("found it")
		
		const now = Date.now()
		const elapsedTime = now - lastRequestTime;
		if(elapsedTime < DELTA){
			return;
		}
		lastRequestTime = now;
		
		// Found the known url
		extractRequestInfo(details)
		
		sendMessageToNative(JSON.stringify({
			userId,
			authToken
		}))
	}
}, { urls: [DUOLINGO_URL] });
