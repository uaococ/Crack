//
//  GestaltManager.swift
//  Gestalt
//
//  Created by lunginspector on 8/24/26.
//

import Foundation
import Combine

final class GestaltManager: ObservableObject {
    static let shared = GestaltManager()
    @Published var shouldRespring = false
    
    init() {}
}
