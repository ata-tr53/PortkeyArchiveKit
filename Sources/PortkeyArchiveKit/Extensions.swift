//
//  Extensions.swift
//  PortkeyArchiveKit
//
//  Created by İsmail Ata Bayraktutan on 1.08.2026.
//

import Foundation

public extension URL {
    var isPortkeyArchive: Bool {
        return PortkeyClient.isPortkeyArchive(url: self)
    }
}
