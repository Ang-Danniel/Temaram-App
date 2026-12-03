//
//  HomeSyncSelection.swift
//  ios-main-app
//
//  Created by Danniel on 16/11/26.
//

import Foundation

/// Which rooms are picked in the Home Sync sheet.
///
/// The "All Room" switch is derived from the selection, so turning it on
/// picks every room and deselecting any room turns it off again.
struct HomeSyncSelection: Equatable {
    let roomIDs: Set<HomeSyncRoom.ID>
    private(set) var selectedRoomIDs: Set<HomeSyncRoom.ID>

    init(roomIDs: some Sequence<HomeSyncRoom.ID>, selectedRoomIDs: Set<HomeSyncRoom.ID>) {
        let roomIDs = Set(roomIDs)
        self.roomIDs = roomIDs
        self.selectedRoomIDs = selectedRoomIDs.intersection(roomIDs)
    }

    var isAllRoomsSelected: Bool {
        get { !roomIDs.isEmpty && selectedRoomIDs == roomIDs }
        set { selectedRoomIDs = newValue ? roomIDs : [] }
    }

    func isSelected(_ id: HomeSyncRoom.ID) -> Bool {
        selectedRoomIDs.contains(id)
    }

    mutating func toggle(_ id: HomeSyncRoom.ID) {
        guard roomIDs.contains(id) else { return }
        if selectedRoomIDs.remove(id) == nil {
            selectedRoomIDs.insert(id)
        }
    }
}
