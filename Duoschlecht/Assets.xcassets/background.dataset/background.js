(function () {
	if (window.extractedAuthToken && window.extractedUserId) {
		return {
			authToken: window.extractedAuthToken,
			userId: window.extractedUserId
		}
	}

	return null
})()