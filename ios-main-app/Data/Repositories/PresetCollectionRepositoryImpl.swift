//
//  PresetCollectionRepositoryImpl.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import Foundation

class PresetCollectionRepositoryImpl: PresetCollectionRepository {
    private let humieDataSource: HumiePresetLocalDataSource
    private let localDataSource: PresetCollectionLocalDataSource

    init(humieDataSource: HumiePresetLocalDataSource, localDataSource: PresetCollectionLocalDataSource) {
        self.humieDataSource = humieDataSource
        self.localDataSource = localDataSource
    }

    // TODO: Read and write the user's collections through the API once the
    // backend has a collection endpoint. Until then they live on the device.

    func getAll() async -> ProcessResultData<[PresetCollection]> {
        ProcessResultData(
            message: "Collections Fetched Succesfully!",
            data: [humieDataSource.collection()] + localDataSource.load().map { $0.toDomain() }
        )
    }

    func create(name: String, color: PresetCollectionColor) async -> ProcessResultData<PresetCollection> {
        let collection = PresetCollection(name: name, color: color, origin: .user)
        localDataSource.save(localDataSource.load() + [PresetCollectionDTO(collection)])
        return ProcessResultData(message: "Collection Created Successfully!", data: collection)
    }

    func update(_ collection: PresetCollection) async -> ProcessResultData<Void> {
        var stored = localDataSource.load()
        guard let index = stored.firstIndex(where: { $0.id == collection.id }) else {
            return .emptyObject(success: false, message: "This collection no longer exists.")
        }
        stored[index] = PresetCollectionDTO(collection)
        localDataSource.save(stored)
        return ProcessResultData(message: "Collection Updated Successfully!")
    }

    func delete(id: PresetCollection.ID) async -> ProcessResultData<Void> {
        localDataSource.save(localDataSource.load().filter { $0.id != id })
        return ProcessResultData(message: "Collection Deleted Successfully!")
    }
}
