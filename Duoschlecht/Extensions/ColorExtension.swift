//
//  ColorExtension.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 01.02.2025.
//

import SwiftUICore

extension Color {
	init(hex: UInt, alpha: Double = 1) {
		self.init(
			.sRGB,
			red: Double((hex >> 16) & 0xff) / 255,
			green: Double((hex >> 08) & 0xff) / 255,
			blue: Double((hex >> 00) & 0xff) / 255,
			opacity: alpha
		)
	}
	
	public static let cardGray: Color = .init(hex: 0x1f1f1f)
	public static let cardStroke: Color = .init(hex: 0x373737)
	public static let duolingo: Color = .init(hex: 0x58CC02)
}
