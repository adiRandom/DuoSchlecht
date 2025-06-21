//
//  Chip.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 21.06.2025.
//

import SwiftUI

struct Chip: View{
    var text: String
    var onClick: () -> Void
    
    var body: some View{
        Button(action: onClick){
            Text(text)
                .foregroundStyle(.accent)
                .font(.system(size: 14, weight: .medium))
        }
        .frame(minWidth: 32)
        .padding([.top, .bottom], 8)
        .padding([.trailing, .leading], 12)
        .overlay(
                Capsule()
                    .stroke(.accent, lineWidth: 3)
            )
        .clipShape(.capsule)
    }
}

#Preview {
    Chip(text: "50", onClick: {})
}
