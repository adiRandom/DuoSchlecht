
//
//  conten.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 25.02.2025.
//
(function() {
	const TARGET_PATH = "/learn"; // Change this to the path you want
	const REDIRECT_URL = "https://www.duolingo.com/practice-hub/words"; // Change this to your desired redirect URL

	function createBottomSheet() {
		// Create container
		const sheet = document.createElement("div");
		sheet.id = "duoslecht-extension-bottom-sheet";
		sheet.style.position = "fixed";
		sheet.style.bottom = "0";
		sheet.style.left = "0";
		sheet.style.width = "100%";
		sheet.style.borderTopLeftRadius = "8px"
		sheet.style.borderTopRightRadius = "8px"
		sheet.style.backgroundColor = "rgba(0, 0, 0, 0.9)";
		sheet.style.color = "#fff";
		sheet.style.padding = "16px";
		sheet.style.textAlign = "center";
		sheet.style.fontSize = "16px";
		sheet.style.boxShadow = "0px -4px 10px rgba(0,0,0,0.3)";
		sheet.style.transition = "transform 0.3s ease-in-out";
		sheet.style.transform = "translateY(100%)"; // Initially hidden

		// Message
		const message = document.createElement("p");
		message.innerText = "Go to the known words page to sync DuoSchlecht!";
		message.style.margin = "0 0 10px 0";

		// Redirect button
		const button = document.createElement("button");
		button.innerText = "Go to Page";
		button.style.backgroundColor = "#ff9800";
		button.style.color = "#fff";
		button.style.border = "none";
		button.style.padding = "10px 16px";
		button.style.borderRadius = "4px";
		button.style.cursor = "pointer";
		button.style.fontSize = "14px";
		button.onclick = function() {
			window.location.href = REDIRECT_URL;
		};

		// Close button
		const closeBtn = document.createElement("span");
		closeBtn.innerText = "×";
		closeBtn.style.position = "absolute";
		closeBtn.style.right = "16px";
		closeBtn.style.top = "10px";
		closeBtn.style.fontSize = "20px";
		closeBtn.style.cursor = "pointer";
		closeBtn.onclick = function() {
			sheet.style.transform = "translateY(100%)";
			setTimeout(() => sheet.remove(), 300);
		};

		sheet.appendChild(closeBtn);
		sheet.appendChild(message);
		sheet.appendChild(button);
		document.body.appendChild(sheet);

		// Show the sheet
		setTimeout(() => {
			sheet.style.transform = "translateY(0)";
		}, 100);
	}

	function checkPath() {
		if (window.location.pathname === TARGET_PATH) {
			createBottomSheet();
		}
	}

	document.addEventListener("DOMContentLoaded", checkPath);
})();
