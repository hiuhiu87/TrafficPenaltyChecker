//
//  SearchViewModel.swift
//  TrafficPenaltyChecker
//
//  Created by Nguyen Minh Hieu on 17/10/25.
//

internal import Combine
import Foundation

class SearchViewModel: ObservableObject {

    @Published var searchText: String = ""
    @Published var debouncedSearchText: String = ""
    @Published var isValidLicensePlate: Bool = false

    private var cancellables = Set<AnyCancellable>()

    init() {
        $searchText
            .debounce(for: .seconds(0.5), scheduler: DispatchQueue.main)
            .assign(to: \.debouncedSearchText, on: self)
            .store(in: &cancellables)
        
        $searchText
            .map { text in
                self.validateLicensePlate(text)
            }
            .assign(to: \.isValidLicensePlate, on: self)
            .store(in: &cancellables)
    }
    
    private func validateLicensePlate(_ plate: String) -> Bool {
        // Basic validation for Vietnamese license plates
        let trimmed = plate.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.count >= 7 && trimmed.count <= 10 && !trimmed.isEmpty
    }
    
    func formatLicensePlate(_ input: String) -> String {
        // Remove spaces and convert to uppercase
        return input.replacingOccurrences(of: " ", with: "").uppercased()
    }

}
