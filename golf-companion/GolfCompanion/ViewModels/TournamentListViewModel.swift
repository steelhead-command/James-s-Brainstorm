import Foundation
import os.log

private let logger = Logger(subsystem: "com.jamesbrainstorms.golfcompanion", category: "TournamentListVM")

/// Represents a tournament with its ESPN event data and derived state.
struct TournamentItem: Identifiable {
    let id: String
    let name: String
    let venue: String?
    let state: EventState
    let statusDetail: String?
    let tour: GolfTour
    let espnEvent: ESPNEvent

    var tournament: Tournament {
        espnEvent.toDomainTournament(tour: tour)
    }
}

@MainActor
class TournamentListViewModel: ObservableObject {
    @Published var selectedTour: GolfTour = .pga
    @Published var tournaments: [TournamentItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let espnRepository: ESPNRepositoryProtocol
    private var loadedTours: Set<GolfTour> = []
    private var tourCache: [GolfTour: [TournamentItem]] = [:]

    init(espnRepository: ESPNRepositoryProtocol) {
        self.espnRepository = espnRepository
    }

    func loadTournaments() async {
        await loadTournaments(for: selectedTour)
    }

    func selectTour(_ tour: GolfTour) async {
        selectedTour = tour

        if let cached = tourCache[tour] {
            tournaments = cached
            return
        }

        await loadTournaments(for: tour)
    }

    private func loadTournaments(for tour: GolfTour) async {
        isLoading = true
        errorMessage = nil

        do {
            let events = try await espnRepository.fetchTournaments(tour: tour)
            let items = events.map { event in
                TournamentItem(
                    id: event.id,
                    name: event.name,
                    venue: event.competitions?.first?.venue?.fullName,
                    state: event.eventState,
                    statusDetail: event.status.type.detail,
                    tour: tour,
                    espnEvent: event
                )
            }

            // Sort: live first, then upcoming, then completed (most recent first)
            let sorted = items.sorted { lhs, rhs in
                let order: [EventState] = [.live, .upcoming, .completed]
                let lhsOrder = order.firstIndex(of: lhs.state) ?? 2
                let rhsOrder = order.firstIndex(of: rhs.state) ?? 2
                return lhsOrder < rhsOrder
            }

            tourCache[tour] = sorted
            tournaments = sorted
            loadedTours.insert(tour)
            logger.debug("Loaded \(sorted.count) tournaments for \(tour.displayName)")
        } catch {
            logger.error("Failed to load tournaments for \(tour.displayName): \(error.localizedDescription)")
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func refresh() async {
        tourCache.removeValue(forKey: selectedTour)
        loadedTours.remove(selectedTour)
        await loadTournaments(for: selectedTour)
    }
}
