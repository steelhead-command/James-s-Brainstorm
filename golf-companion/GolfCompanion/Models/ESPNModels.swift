import Foundation

// MARK: - ESPN API Response Models

/// Top-level scoreboard response from ESPN's golf API
struct ESPNScoreboard: Decodable {
    let events: [ESPNEvent]
    let leagues: [ESPNLeague]?
}

struct ESPNLeague: Decodable {
    let id: String?
    let name: String?
    let slug: String?
}

struct ESPNEvent: Decodable, Identifiable {
    let id: String
    let name: String
    let shortName: String?
    let status: ESPNEventStatus
    let competitions: [ESPNCompetition]?
    let season: ESPNSeason?

    struct ESPNSeason: Decodable {
        let year: Int?
        let displayName: String?
    }
}

struct ESPNEventStatus: Decodable {
    let type: ESPNStatusType

    struct ESPNStatusType: Decodable {
        let id: String?
        let description: String?
        let detail: String?
        let state: String? // "pre", "in", "post"
        let completed: Bool?
    }
}

struct ESPNCompetition: Decodable {
    let id: String
    let competitors: [ESPNCompetitor]?
    let venue: ESPNVenue?
    let status: ESPNEventStatus?
    let startDate: String?

    struct ESPNVenue: Decodable {
        let fullName: String?
        let address: ESPNAddress?

        struct ESPNAddress: Decodable {
            let city: String?
            let state: String?
            let country: String?
        }
    }
}

struct ESPNCompetitor: Decodable, Identifiable {
    let id: String
    let athlete: ESPNAthlete?
    let score: String?
    let linescores: [ESPNLinescore]?
    let statistics: [ESPNStatistic]?
    let order: Int?

    struct ESPNAthlete: Decodable {
        let id: String?
        let displayName: String?
        let shortName: String?
        let flag: ESPNFlag?
        let headshot: ESPNHeadshot?

        struct ESPNFlag: Decodable {
            let alt: String?
            let href: String?
        }

        struct ESPNHeadshot: Decodable {
            let href: String?
        }
    }
}

struct ESPNLinescore: Decodable {
    let value: Double?
    let displayValue: String?
    let period: Int?
    let linescores: [ESPNHoleScore]?
    let statistics: ESPNRoundStatistics?

    struct ESPNHoleScore: Decodable {
        let value: Double?
        let displayValue: String?
        let period: Int? // hole number
        let scoreType: ESPNScoreType?

        struct ESPNScoreType: Decodable {
            let displayValue: String? // "E", "-1", "+1" etc.
        }
    }

    struct ESPNRoundStatistics: Decodable {
        let categories: [ESPNStatCategory]?

        struct ESPNStatCategory: Decodable {
            let stats: [ESPNStat]?

            struct ESPNStat: Decodable {
                let value: Double?
                let displayValue: String?
            }
        }
    }
}

struct ESPNStatistic: Decodable {
    let name: String?
    let displayName: String?
    let value: String?
}

// MARK: - ESPN to Domain Model Mapping

extension ESPNEvent {
    /// Convert an ESPN event into the app's Tournament model.
    func toDomainTournament(tour: GolfTour) -> Tournament {
        let comp = competitions?.first
        let venue = comp?.venue

        // Parse ESPN date format: "2026-03-12T08:40:00Z" or status detail
        let startStr = comp?.startDate
        let endStr: String? = nil // ESPN doesn't provide end date directly

        return Tournament(
            TournamentID: Int(id) ?? id.hashValue,
            Name: name,
            Season: season?.year ?? Calendar.current.component(.year, from: Date()),
            StartDate: startStr,
            EndDate: endStr,
            Venue: venue?.fullName,
            Location: [venue?.address?.city, venue?.address?.state, venue?.address?.country]
                .compactMap { $0 }
                .joined(separator: ", "),
            Par: nil,
            Yards: nil,
            Purse: nil,
            City: venue?.address?.city,
            State: venue?.address?.state,
            ZipCode: nil,
            Country: venue?.address?.country,
            TimeZone: nil,
            Format: nil
        )
    }

    /// Event status as a simple enum for UI
    var eventState: EventState {
        switch status.type.state {
        case "in": return .live
        case "post": return .completed
        default: return .upcoming
        }
    }
}

enum EventState: String {
    case live
    case completed
    case upcoming

    var displayLabel: String {
        switch self {
        case .live: return "Live"
        case .completed: return "Final"
        case .upcoming: return "Upcoming"
        }
    }
}

extension ESPNCompetitor {
    /// Convert an ESPN competitor into a PlayerTournament for the leaderboard.
    func toDomainPlayer(tournamentID: Int) -> PlayerTournament {
        let parsedScore = parseScore(score)
        let roundCount = linescores?.count ?? 0

        // Extract stats from linescores
        var totalBirdies: Double = 0
        var totalBogeys: Double = 0
        var totalPars: Double = 0
        var totalEagles: Double = 0
        var rounds: [PlayerRound] = []

        for (index, linescore) in (linescores ?? []).enumerated() {
            let roundStats = linescore.statistics?.categories?.first?.stats ?? []
            let birdies = roundStats.count > 0 ? (roundStats[0].value ?? 0) : 0
            let bogeys = roundStats.count > 1 ? (roundStats[1].value ?? 0) : 0
            let eagles = roundStats.count > 4 ? (roundStats[4].value ?? 0) : 0
            let pars = roundStats.count > 5 ? (roundStats[5].value ?? 0) : 0

            totalBirdies += birdies
            totalBogeys += bogeys
            totalPars += pars
            totalEagles += eagles

            // Build PlayerHole from linescore's hole-by-hole data
            let holes: [PlayerHole] = (linescore.linescores ?? []).map { holeScore in
                let holePar = estimateHolePar(score: holeScore.value, toPar: holeScore.scoreType?.displayValue)
                let scoreToPar = parseScoreToPar(holeScore.scoreType?.displayValue)
                return PlayerHole(
                    PlayerRoundID: index + 1,
                    Number: holeScore.period ?? 0,
                    Par: holePar,
                    Score: Int(holeScore.value ?? 0),
                    ToPar: scoreToPar,
                    HoleInOne: false,
                    DoubleEagle: false,
                    Eagle: scoreToPar <= -2,
                    Birdie: scoreToPar == -1,
                    IsPar: scoreToPar == 0,
                    Bogey: scoreToPar == 1,
                    DoubleBogey: scoreToPar == 2,
                    WorseThanDoubleBogey: scoreToPar > 2
                )
            }

            rounds.append(PlayerRound(
                PlayerRoundID: index + 1,
                PlayerTournamentID: Int(id) ?? 0,
                Number: index + 1,
                Day: nil,
                Par: 72,
                Score: Int(linescore.value ?? 0),
                BogeyFree: bogeys == 0,
                Birdies: Int(birdies),
                Pars: Int(pars),
                Bogeys: Int(bogeys),
                DoubleBogeys: 0,
                Eagles: Int(eagles),
                DoubleEagles: 0,
                HoleInOnes: 0,
                WorseThanDoubleBogey: 0,
                TripleBogeys: 0,
                Holes: holes,
                TeeTime: nil,
                BackNineStart: false
            ))
        }

        let playerIDInt = Int(athlete?.id ?? id) ?? id.hashValue

        return PlayerTournament(
            PlayerTournamentID: playerIDInt,
            PlayerID: playerIDInt,
            TournamentID: tournamentID,
            Name: athlete?.displayName,
            Rank: order,
            Country: athlete?.flag?.alt,
            TotalScore: parsedScore,
            TotalStrokes: nil,
            TotalThrough: nil,
            Earnings: nil,
            FedExPoints: nil,
            DoubleEagles: 0,
            Eagles: totalEagles,
            Birdies: totalBirdies,
            Pars: totalPars,
            Bogeys: totalBogeys,
            DoubleBogeys: 0,
            WorseThanDoubleBogey: 0,
            HoleInOnes: 0,
            MadeCut: roundCount >= 2 ? 1 : nil,
            Win: nil,
            TournamentStatus: nil,
            IsAlternate: false,
            IsWithdrawn: false,
            MadeCutDidNotFinish: false,
            Rounds: rounds,
            TeeTime: nil,
            OddsToWin: nil
        )
    }

    private func parseScore(_ score: String?) -> Double? {
        guard let score else { return nil }
        if score == "E" { return 0 }
        return Double(score)
    }

    private func parseScoreToPar(_ toPar: String?) -> Int {
        guard let toPar else { return 0 }
        if toPar == "E" { return 0 }
        return Int(toPar) ?? 0
    }

    private func estimateHolePar(score: Double?, toPar: String?) -> Int {
        guard let score = score.map({ Int($0) }) else { return 4 }
        let scoreToPar = parseScoreToPar(toPar)
        return score - scoreToPar
    }
}
