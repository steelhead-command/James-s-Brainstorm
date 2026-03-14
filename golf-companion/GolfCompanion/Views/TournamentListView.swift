import SwiftUI

struct TournamentListView: View {
    @ObservedObject var viewModel: TournamentListViewModel

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                tourSelector
                divider
                tournamentList
            }
            .background(Color.white.ignoresSafeArea())
            .navigationTitle("Golf Companion")
            .navigationBarTitleDisplayMode(.inline)
        }
        .task {
            await viewModel.loadTournaments()
        }
    }

    // MARK: - Tour Selector Tabs

    private var tourSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(GolfTour.allCases) { tour in
                    tourPill(tour)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 10)
        }
    }

    private func tourPill(_ tour: GolfTour) -> some View {
        let isSelected = viewModel.selectedTour == tour
        return Button {
            Task { await viewModel.selectTour(tour) }
        } label: {
            Text(tour.shortName)
                .font(.system(size: 14, weight: isSelected ? .semibold : .medium))
                .foregroundColor(isSelected ? .white : Color(hex: 0x6B6B70))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color(hex: 0x059669) : Color(hex: 0xF3F3F5))
                .cornerRadius(16)
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(Color(hex: 0xEBEBED))
            .frame(height: 1)
    }

    // MARK: - Tournament List

    private var tournamentList: some View {
        Group {
            if viewModel.isLoading && viewModel.tournaments.isEmpty {
                ProgressView("Loading tournaments...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = viewModel.errorMessage, viewModel.tournaments.isEmpty {
                errorView(error)
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(viewModel.tournaments) { item in
                            NavigationLink {
                                LeaderboardView(
                                    viewModel: DependencyContainer.shared.espnLeaderboardViewModel(
                                        tour: item.tour,
                                        eventId: item.id,
                                        tournament: item.tournament
                                    )
                                )
                            } label: {
                                tournamentRow(item)
                            }
                            .buttonStyle(.plain)

                            divider
                        }
                    }
                }
                .refreshable {
                    await viewModel.refresh()
                }
            }
        }
    }

    // MARK: - Tournament Row

    private func tournamentRow(_ item: TournamentItem) -> some View {
        HStack(spacing: 12) {
            // Status indicator
            statusDot(item.state)

            // Tournament info
            VStack(alignment: .leading, spacing: 3) {
                Text(item.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color(hex: 0x0B0B0E))
                    .lineLimit(1)

                if let venue = item.venue {
                    Text(venue)
                        .font(.system(size: 13))
                        .foregroundColor(Color(hex: 0xA0A0A5))
                        .lineLimit(1)
                }
            }

            Spacer()

            // Status badge
            statusBadge(item.state, detail: item.statusDetail)

            // Chevron
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: 0xD1D1D6))
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 14)
    }

    private func statusDot(_ state: EventState) -> some View {
        Circle()
            .fill(state == .live ? Color(hex: 0x059669) : state == .completed ? Color(hex: 0xD1D1D6) : Color(hex: 0xF59E0B))
            .frame(width: 8, height: 8)
    }

    private func statusBadge(_ state: EventState, detail: String?) -> some View {
        Group {
            switch state {
            case .live:
                Text("LIVE")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color(hex: 0x059669))
                    .cornerRadius(4)
            case .completed:
                Text("FINAL")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(Color(hex: 0xA0A0A5))
            case .upcoming:
                Text(detail ?? "Upcoming")
                    .font(.system(size: 11))
                    .foregroundColor(Color(hex: 0x6B6B70))
                    .lineLimit(1)
            }
        }
    }

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundColor(.orange)
            Text(message)
                .font(.system(size: 14))
                .foregroundColor(Color(hex: 0x6B6B70))
                .multilineTextAlignment(.center)
            Button("Retry") {
                Task { await viewModel.refresh() }
            }
            .foregroundColor(Color(hex: 0x059669))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
    }
}
